import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/library/data/anilist_client.dart';
import 'package:andillo/features/library/data/asr_subtitle_service.dart';
import 'package:andillo/features/library/domain/anilist_models.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/onboarding/data/onboarding_repository.dart';
import 'package:andillo/features/settings/data/background_store.dart';
import 'package:andillo/features/settings/data/backup_service.dart';
import 'package:andillo/features/settings/data/data_tools.dart';
import 'package:andillo/features/settings/data/diagnostics_service.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/data/update_service.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
import 'package:andillo/features/settings/domain/background_playlist_item.dart';
import 'package:andillo/features/settings/domain/shortcuts.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/glass_surface.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:url_launcher/url_launcher.dart';

enum SettingsSection {
  appearance,
  player,
  subtitles,
  playback,
  srs,
  dictionary,
  ai,
  library,
  phone,
  data,
  shortcuts,
  about,
}

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({this.initialSection, super.key});

  static const backgroundSourceKey = ValueKey<String>(
    'settings-background-source',
  );
  static const backgroundPreviewKey = ValueKey<String>(
    'settings-background-preview',
  );
  static const backgroundChooseFileKey = ValueKey<String>(
    'settings-background-choose-file',
  );
  static const backgroundUrlFieldKey = ValueKey<String>(
    'settings-background-url-field',
  );
  static const backgroundDownloadKey = ValueKey<String>(
    'settings-background-download',
  );
  static const backgroundLibraryKey = ValueKey<String>(
    'settings-background-library',
  );
  static const backgroundZoomKey = ValueKey<String>('settings-background-zoom');
  static const backgroundOffsetXKey = ValueKey<String>(
    'settings-background-offset-x',
  );
  static const backgroundOffsetYKey = ValueKey<String>(
    'settings-background-offset-y',
  );
  static const backgroundDimKey = ValueKey<String>('settings-background-dim');
  static const backgroundBlurKey = ValueKey<String>('settings-background-blur');
  static const backgroundResetKey = ValueKey<String>(
    'settings-background-reset',
  );
  static const backgroundMirrorKey = ValueKey<String>(
    'settings-background-mirror',
  );
  static const backgroundPlaylistAddKey = ValueKey<String>(
    'settings-background-playlist-add',
  );
  static const backgroundPlaylistRotateKey = ValueKey<String>(
    'settings-background-playlist-rotate',
  );
  static const backgroundRotationIntervalKey = ValueKey<String>(
    'settings-background-rotation-interval',
  );
  static const backgroundAniListQueryKey = ValueKey<String>(
    'settings-background-anilist-query',
  );
  static const backgroundAniListSearchKey = ValueKey<String>(
    'settings-background-anilist-search',
  );

  static ValueKey<String> backgroundPlaylistRemoveKey(String id) =>
      ValueKey('settings-background-playlist-remove-$id');

  static ValueKey<String> backgroundAniListSetKey(int id) =>
      ValueKey('settings-background-anilist-set-$id');

  static ValueKey<String> backgroundAniListAddKey(int id) =>
      ValueKey('settings-background-anilist-add-$id');

  /// Optional section name from the `?section=` query parameter.
  final String? initialSection;

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  SettingsSection _section = SettingsSection.appearance;
  MediaUsage? _usage;
  UpdateCheckResult? _update;
  var _checkingUpdate = false;
  var _busy = false;
  final _backgroundUrlController = TextEditingController();
  final _backgroundAniListController = TextEditingController();
  var _backgroundDownloading = false;
  double? _backgroundDownloadProgress;
  var _backgroundPlaylistBusy = false;
  var _backgroundAniListSearching = false;
  var _backgroundAniListSearched = false;
  var _backgroundAniListFailed = false;
  var _backgroundAniListBusyId = -1;
  List<AniListMedia> _backgroundAniListResults = const [];

  @override
  void initState() {
    super.initState();
    final section =
        widget.initialSection ??
        Platform.environment['ANDILLO_SETTINGS_SECTION'];
    if (section != null) {
      for (final value in SettingsSection.values) {
        if (value.name == section) {
          _section = value;
          break;
        }
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUsage());
  }

  @override
  void dispose() {
    _backgroundUrlController.dispose();
    _backgroundAniListController.dispose();
    super.dispose();
  }

  Future<void> _loadUsage() async {
    try {
      final usage = await ref.read(dataToolsProvider).mediaUsage();
      if (mounted) {
        setState(() => _usage = usage);
      }
    } on Object {
      // Data tools need a file-backed database; tests may override them.
    }
  }

  Future<void> _savePreference(Future<void> future) async {
    await future;
    ref.invalidate(appPreferencesProvider);
  }

  Future<void> _importFont() async {
    final l10n = AppLocalizations.of(context);
    const typeGroup = XTypeGroup(label: 'Fonts', extensions: ['ttf', 'otf']);
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null) {
      return;
    }
    final dbPath = ref.read(databaseFilePathProvider);
    if (dbPath == null) {
      return;
    }
    final root = Directory(p.join(p.dirname(dbPath), 'fonts'));
    await root.create(recursive: true);
    final target = File(
      p.join(
        root.path,
        '${DateTime.now().millisecondsSinceEpoch}_${p.basename(file.path)}',
      ),
    );
    await File(file.path).copy(target.path);
    final family = 'AndilloUser${DateTime.now().millisecondsSinceEpoch}';
    final bytes = await target.readAsBytes();
    final loader = FontLoader(family)
      ..addFont(
        Future.syncValue(ByteData.view(Uint8List.fromList(bytes).buffer)),
      );
    await loader.load();
    await ref
        .read(preferencesRepositoryProvider)
        .setUserFont(target.path, family);
    ref.invalidate(appPreferencesProvider);
    if (mounted) {
      ScaffoldMessenger.maybeOf(context)
          ?.showSnackBar(SnackBar(content: Text(l10n.settingsFontImported)));
    }
  }

  Future<void> _changeShortcut(ShortcutMap map, ShortcutAction action) async {
    final l10n = AppLocalizations.of(context);
    final binding = await showDialog<String>(
      context: context,
      builder: (context) => _CaptureShortcutDialog(action: action),
    );
    if (binding == null || binding.isEmpty) {
      return;
    }
    final conflict = map.conflict(binding, ignore: action);
    if (conflict != null) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              l10n.settingsShortcutConflict(_actionLabel(l10n, conflict)),
            ),
          ),
        );
      }
      return;
    }
    await ref
        .read(preferencesRepositoryProvider)
        .saveShortcuts(map.withBinding(action, binding));
    ref.invalidate(shortcutMapProvider);
  }

  Future<void> _pickWhisperExecutable() async {
    const typeGroup = XTypeGroup(label: 'Whisper executable');
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null) {
      return;
    }
    await ref
        .read(preferencesRepositoryProvider)
        .setAsrWhisperExecutable(file.path);
    ref.invalidate(appPreferencesProvider);
  }

  Future<void> _pickWhisperModel() async {
    const typeGroup = XTypeGroup(
      label: 'Whisper model',
      extensions: ['bin', 'gguf', 'ggml'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null) {
      return;
    }
    await ref
        .read(preferencesRepositoryProvider)
        .setAsrWhisperModelPath(file.path);
    ref.invalidate(appPreferencesProvider);
  }

  Future<void> _pickBackgroundFile() async {
    final l10n = AppLocalizations.of(context);
    const typeGroup = XTypeGroup(
      label: 'Images',
      extensions: ['jpg', 'jpeg', 'png', 'webp'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null || !mounted) {
      return;
    }
    BackgroundImportResult result;
    try {
      result = await ref
          .read(backgroundStoreProvider)
          .importLocal(File(file.path));
    } on Object {
      result = const BackgroundImportResult.failed(
        BackgroundFailure.unreadableImage,
      );
    }
    if (!mounted) {
      return;
    }
    if (!result.ok) {
      _snack(_backgroundFailureMessage(l10n, result.failure));
      return;
    }
    await _savePreference(
      ref.read(preferencesRepositoryProvider).setCustomBackground(result.path!),
    );
  }

  Future<void> _downloadBackground(String rawUrl) async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _backgroundDownloading = true;
      _backgroundDownloadProgress = null;
    });
    try {
      final result = await ref
          .read(backgroundStoreProvider)
          .downloadFromUrl(
            rawUrl,
            onProgress: (progress) {
              if (mounted) {
                setState(() => _backgroundDownloadProgress = progress);
              }
            },
          );
      if (!mounted) {
        return;
      }
      if (!result.ok) {
        _snack(_backgroundFailureMessage(l10n, result.failure));
        return;
      }
      await _savePreference(
        ref
            .read(preferencesRepositoryProvider)
            .setDownloadedBackground(result.path!, rawUrl.trim()),
      );
      if (mounted) {
        _snack(l10n.settingsBackgroundDownloadDone);
      }
    } on Object {
      if (mounted) {
        _snack(l10n.settingsBackgroundDownloadFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _backgroundDownloading = false);
      }
    }
  }

  Future<void> _selectLibraryBackground(Show show) async {
    final l10n = AppLocalizations.of(context);
    final resolved = await ref
        .read(backgroundStoreProvider)
        .resolveLibrary(show);
    if (!mounted) {
      return;
    }
    if (resolved == null) {
      _snack(l10n.settingsBackgroundLibraryMissing);
      return;
    }
    await _savePreference(
      ref
          .read(preferencesRepositoryProvider)
          .setLibraryBackground(show.id, resolved.path),
    );
    if (mounted) {
      _snack(_libraryBackgroundMessage(l10n, resolved.source));
    }
  }

  Future<void> _resetBackground() async {
    final l10n = AppLocalizations.of(context);
    await _savePreference(
      ref.read(preferencesRepositoryProvider).resetBackground(),
    );
    if (mounted) {
      _snack(l10n.settingsBackgroundResetDone);
    }
  }

  Future<void> _addCurrentBackgroundToPlaylist() async {
    if (_backgroundPlaylistBusy) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final prefs =
        ref.read(appPreferencesProvider).value ?? const AppPreferences();
    final path = prefs.backgroundPath;
    if (prefs.backgroundMode == BackgroundSourceMode.mirror ||
        path == null ||
        !File(path).existsSync()) {
      _snack(l10n.settingsBackgroundPlaylistNeedImage);
      return;
    }
    if (prefs.backgroundPlaylist.any((item) => item.path == path)) {
      _snack(l10n.settingsBackgroundPlaylistDuplicate);
      return;
    }
    var label = p.basename(path);
    if (prefs.backgroundMode == BackgroundSourceMode.library) {
      final shows = ref.read(backgroundLibraryShowsProvider).value;
      for (final show in shows ?? const <Show>[]) {
        if (show.id == prefs.backgroundLibraryShowId) {
          label = show.title;
          break;
        }
      }
    } else if (prefs.backgroundMode == BackgroundSourceMode.url) {
      final url = Uri.tryParse(prefs.backgroundUrl ?? '');
      final name = url == null ? '' : p.basename(url.path);
      if (name.isNotEmpty) {
        label = name;
      }
    }
    final item = BackgroundPlaylistItem(
      id: 'playlist-${DateTime.now().microsecondsSinceEpoch}',
      path: path,
      label: label,
      source: switch (prefs.backgroundMode) {
        BackgroundSourceMode.url => BackgroundPlaylistSource.url,
        BackgroundSourceMode.library => BackgroundPlaylistSource.library,
        _ => BackgroundPlaylistSource.custom,
      },
      originalUrl: prefs.backgroundUrl,
      showId: prefs.backgroundLibraryShowId,
    );
    setState(() => _backgroundPlaylistBusy = true);
    try {
      await _savePreference(
        ref.read(preferencesRepositoryProvider).setBackgroundPlaylist([
          ...prefs.backgroundPlaylist,
          item,
        ]),
      );
      if (mounted) {
        _snack(l10n.settingsBackgroundPlaylistAdded);
      }
    } on Object {
      if (mounted) {
        _snack(l10n.settingsBackgroundPlaylistUpdateFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _backgroundPlaylistBusy = false);
      }
    }
  }

  Future<void> _removePlaylistItem(String id) async {
    final l10n = AppLocalizations.of(context);
    final prefs =
        ref.read(appPreferencesProvider).value ?? const AppPreferences();
    final items = [
      for (final item in prefs.backgroundPlaylist)
        if (item.id != id) item,
    ];
    await _savePreference(
      ref.read(preferencesRepositoryProvider).setBackgroundPlaylist(items),
    );
    if (mounted) {
      _snack(l10n.settingsBackgroundPlaylistRemoved);
    }
  }

  Future<void> _setPlaylistRotation(bool value) => _savePreference(
    ref.read(preferencesRepositoryProvider).setBackgroundPlaylistEnabled(value),
  );

  Future<void> _setRotationSeconds(int seconds) => _savePreference(
    ref
        .read(preferencesRepositoryProvider)
        .setBackgroundRotationSeconds(seconds),
  );

  Future<void> _searchAniList() async {
    if (_backgroundAniListSearching) {
      return;
    }
    final query = _backgroundAniListController.text.trim();
    if (query.isEmpty) {
      return;
    }
    setState(() {
      _backgroundAniListSearching = true;
      _backgroundAniListSearched = true;
      _backgroundAniListFailed = false;
      _backgroundAniListResults = const [];
    });
    try {
      final results = await ref.read(anilistClientProvider).search(query);
      if (!mounted) {
        return;
      }
      setState(() {
        _backgroundAniListSearching = false;
        _backgroundAniListResults = results;
      });
    } on Object {
      if (!mounted) {
        return;
      }
      setState(() {
        _backgroundAniListSearching = false;
        _backgroundAniListFailed = true;
      });
    }
  }

  Future<void> _setAniListBackground(AniListMedia media) async {
    if (_backgroundAniListBusyId != -1) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final url = media.bannerUrl?.trim();
    if (url == null || url.isEmpty) {
      _snack(l10n.settingsBackgroundAniListNoBanner);
      return;
    }
    setState(() => _backgroundAniListBusyId = media.id);
    try {
      final resolved = await ref
          .read(backgroundStoreProvider)
          .downloadAniListBanner(media);
      if (!mounted) {
        return;
      }
      if (resolved == null) {
        _snack(l10n.settingsBackgroundAniListDownloadFailed);
        return;
      }
      await _savePreference(
        ref
            .read(preferencesRepositoryProvider)
            .setDownloadedBackground(resolved.path, url),
      );
      if (mounted) {
        _snack(l10n.settingsBackgroundAniListSetDone);
      }
    } on Object {
      if (mounted) {
        _snack(l10n.settingsBackgroundAniListDownloadFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _backgroundAniListBusyId = -1);
      }
    }
  }

  Future<void> _addAniListToPlaylist(AniListMedia media) async {
    if (_backgroundAniListBusyId != -1) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final url = media.bannerUrl?.trim();
    if (url == null || url.isEmpty) {
      _snack(l10n.settingsBackgroundAniListNoBanner);
      return;
    }
    final prefs =
        ref.read(appPreferencesProvider).value ?? const AppPreferences();
    if (prefs.backgroundPlaylist.any(
      (item) =>
          item.originalUrl == url ||
          (item.source == BackgroundPlaylistSource.anilist &&
              item.showId == '${media.id}'),
    )) {
      _snack(l10n.settingsBackgroundPlaylistDuplicate);
      return;
    }
    setState(() => _backgroundAniListBusyId = media.id);
    try {
      final resolved = await ref
          .read(backgroundStoreProvider)
          .downloadAniListBanner(media);
      if (!mounted) {
        return;
      }
      if (resolved == null) {
        _snack(l10n.settingsBackgroundAniListDownloadFailed);
        return;
      }
      final item = BackgroundPlaylistItem(
        id: 'playlist-${DateTime.now().microsecondsSinceEpoch}',
        path: resolved.path,
        label: media.title,
        source: BackgroundPlaylistSource.anilist,
        originalUrl: url,
        showId: media.id > 0 ? '${media.id}' : null,
      );
      await _savePreference(
        ref.read(preferencesRepositoryProvider).setBackgroundPlaylist([
          ...prefs.backgroundPlaylist,
          item,
        ]),
      );
      if (mounted) {
        _snack(l10n.settingsBackgroundAniListAdded);
      }
    } on Object {
      if (mounted) {
        _snack(l10n.settingsBackgroundAniListDownloadFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _backgroundAniListBusyId = -1);
      }
    }
  }

  String _playlistSourceLabel(
    AppLocalizations l10n,
    BackgroundPlaylistSource source,
  ) {
    return switch (source) {
      BackgroundPlaylistSource.custom =>
        l10n.settingsBackgroundPlaylistSourceCustom,
      BackgroundPlaylistSource.url => l10n.settingsBackgroundPlaylistSourceUrl,
      BackgroundPlaylistSource.library =>
        l10n.settingsBackgroundPlaylistSourceLibrary,
      BackgroundPlaylistSource.anilist =>
        l10n.settingsBackgroundPlaylistSourceAniList,
    };
  }

  String _rotationIntervalLabel(AppLocalizations l10n, int seconds) {
    final totalMinutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    final value = switch ((totalMinutes, remainingSeconds)) {
      (0, final onlySeconds) => '$onlySeconds s',
      (final minutes, 0) => '$minutes min',
      (final minutes, final rest) => '$minutes min $rest s',
    };
    return l10n.settingsBackgroundRotationEvery(value);
  }

  String _backgroundFailureMessage(
    AppLocalizations l10n,
    BackgroundFailure? failure,
  ) {
    return switch (failure) {
      BackgroundFailure.missingFile => l10n.settingsBackgroundMissingFile,
      BackgroundFailure.unsupportedFormat => l10n.settingsBackgroundUnsupported,
      BackgroundFailure.unreadableImage => l10n.settingsBackgroundUnreadable,
      BackgroundFailure.invalidUrl => l10n.settingsBackgroundInvalidUrl,
      BackgroundFailure.downloadFailed => l10n.settingsBackgroundDownloadFailed,
      BackgroundFailure.tooLarge => l10n.settingsBackgroundTooLarge,
      null => l10n.settingsBackgroundDownloadFailed,
    };
  }

  String _libraryBackgroundMessage(
    AppLocalizations l10n,
    BackgroundLibrarySource source,
  ) {
    return switch (source) {
      BackgroundLibrarySource.banner => l10n.settingsBackgroundLibraryBanner,
      BackgroundLibrarySource.cover => l10n.settingsBackgroundLibraryCover,
      BackgroundLibrarySource.anilist => l10n.settingsBackgroundLibraryAnilist,
    };
  }

  Future<void> _detectWhisper(AppPreferences prefs) async {
    final l10n = AppLocalizations.of(context);
    final availability = await ref
        .read(asrServiceProvider)
        .check(
          executable: prefs.asrWhisperExecutable,
          modelPath: prefs.asrWhisperModelPath,
        );
    if (!mounted) {
      return;
    }
    _snack(
      availability.available
          ? l10n.asrReady(availability.label)
          : l10n.asrMissing(availability.label),
    );
  }

  Future<void> _backup() async {
    setState(() => _busy = true);
    try {
      final result = await ref.read(backupServiceProvider).create();
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context).settingsBackupDone}: ${result.file.path}',
            ),
          ),
        );
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _restore() async {
    const typeGroup = XTypeGroup(label: 'Backup', extensions: ['zip']);
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(backupServiceProvider).stageRestore(File(file.path));
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).settingsRestoreStaged),
          ),
        );
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(
              '${AppLocalizations.of(context).settingsRestoreFailed}: $error',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _checkIntegrity() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final report = await ref
          .read(diagnosticsServiceProvider)
          .checkIntegrity();
      if (mounted) {
        _snack(
          report.ok
              ? l10n.settingsIntegrityPassed
              : l10n.settingsIntegrityFailed(
                  report.error ?? report.integrity.join('; '),
                ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _exportDiagnostics() async {
    final l10n = AppLocalizations.of(context);
    const typeGroup = XTypeGroup(label: 'ZIP', extensions: ['zip']);
    final location = await getSaveLocation(
      suggestedName:
          'andillo-diagnostics-${DateTime.now().millisecondsSinceEpoch}.zip',
      acceptedTypeGroups: [typeGroup],
    );
    if (location == null) {
      return;
    }
    setState(() => _busy = true);
    try {
      final file = await ref
          .read(diagnosticsServiceProvider)
          .exportBundle(File(location.path));
      if (mounted) {
        _snack(l10n.settingsDiagnosticsExported(file.path));
      }
    } on Object catch (error) {
      if (mounted) {
        _snack(l10n.settingsDiagnosticsFailed('$error'));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _checkForUpdates() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _checkingUpdate = true);
    try {
      final result = await ref.read(updateServiceProvider).check();
      if (!mounted) {
        return;
      }
      setState(() => _update = result);
      if (result.hasError) {
        _snack(l10n.settingsUpdateFailed(result.error!));
      } else if (result.updateAvailable) {
        _snack(l10n.settingsUpdateAvailable(result.latestVersion!));
      } else {
        _snack(l10n.settingsUpToDate(result.currentVersion));
      }
    } finally {
      if (mounted) {
        setState(() => _checkingUpdate = false);
      }
    }
  }

  Future<void> _openRelease() async {
    final uri = Uri.tryParse(_update?.releaseUrl ?? '');
    if (uri == null) {
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _confirmAndRun({
    required String title,
    required String body,
    required Future<void> Function() action,
    String? success,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(AppLocalizations.of(context).commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(AppLocalizations.of(context).commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    setState(() => _busy = true);
    try {
      await action();
      await _loadUsage();
      if (success != null && mounted) {
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(SnackBar(content: Text(success)));
      }
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(SnackBar(content: Text('$error')));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        actions: const [HomeButton()],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 230,
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final section in SettingsSection.values)
                  _SectionTile(
                    section: section,
                    selected: _section == section,
                    l10n: l10n,
                    onTap: () => setState(() => _section = section),
                  ),
              ],
            ),
          ),
          VerticalDivider(width: 1, color: colors.border),
          Expanded(
            child: FutureBuilder<AppPreferences>(
              future: ref.watch(appPreferencesProvider.future),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final prefs = snapshot.data!;
                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 900),
                        child: _sectionContent(l10n, prefs),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionContent(AppLocalizations l10n, AppPreferences prefs) {
    return switch (_section) {
      SettingsSection.appearance => _appearance(l10n, prefs),
      SettingsSection.player => _player(l10n, prefs),
      SettingsSection.subtitles => _subtitles(l10n, prefs),
      SettingsSection.playback => _playback(l10n, prefs),
      SettingsSection.srs => _srs(l10n, prefs),
      SettingsSection.dictionary => _links(l10n.settingsDictionary, [
        _LinkTile(
          title: l10n.settingsOpenDictionary,
          icon: Icons.translate_outlined,
          onTap: () => context.push('/dictionary'),
        ),
      ]),
      SettingsSection.ai => _ai(l10n, prefs),
      SettingsSection.library => _links(l10n.settingsLibrary, [
        _LinkTile(
          title: l10n.settingsOpenLibrary,
          icon: Icons.video_library_outlined,
          onTap: () => context.push('/library'),
        ),
      ]),
      SettingsSection.phone => _phone(l10n),
      SettingsSection.data => _data(l10n),
      SettingsSection.shortcuts => _shortcuts(l10n),
      SettingsSection.about => _about(l10n),
    };
  }

  Widget _appearance(AppLocalizations l10n, AppPreferences prefs) {
    final locale = ref.watch(localeProvider);
    return _Panel(
      title: l10n.settingsAppearance,
      children: [
        Text(l10n.settingsLanguage),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'en', label: Text('English')),
            ButtonSegment(value: 'pl', label: Text('Polski')),
          ],
          selected: {locale?.languageCode ?? 'en'},
          onSelectionChanged: (value) =>
              ref.read(localeProvider.notifier).locale = Locale(value.first),
        ),
        const SizedBox(height: 14),
        Text(l10n.settingsTheme),
        const SizedBox(height: 4),
        Text(
          l10n.settingsThemeDark,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.andillo.textMuted),
        ),
        const Divider(height: 28),
        Text(l10n.settingsAccessibility),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: prefs.mascotEnabled,
          title: Text(l10n.settingsMascot),
          subtitle: Text(l10n.settingsMascotDesc),
          onChanged: (value) => unawaited(
            _savePreference(
              ref.read(preferencesRepositoryProvider).setMascotEnabled(value),
            ),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: prefs.reducedMotion,
          title: Text(l10n.settingsReducedMotion),
          subtitle: Text(l10n.settingsReducedMotionDesc),
          onChanged: (value) => unawaited(
            _savePreference(
              ref.read(preferencesRepositoryProvider).setReducedMotion(value),
            ),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: prefs.highContrast,
          title: Text(l10n.settingsHighContrast),
          subtitle: Text(l10n.settingsHighContrastDesc),
          onChanged: (value) => unawaited(
            _savePreference(
              ref.read(preferencesRepositoryProvider).setHighContrast(value),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(l10n.settingsTextScale(prefs.uiTextScale.toStringAsFixed(2))),
        Slider(
          min: 0.8,
          max: 1.5,
          divisions: 14,
          value: prefs.uiTextScale.clamp(0.8, 1.5),
          onChanged: (value) => unawaited(
            _savePreference(
              ref.read(preferencesRepositoryProvider).setUiTextScale(value),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.settingsPrivacy,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.andillo.textFaint),
        ),
        const SizedBox(height: 14),
        _LinkTile(
          title: l10n.settingsSetupGuide,
          icon: Icons.rocket_launch_outlined,
          onTap: () async {
            await ref.read(onboardingRepositoryProvider).restart();
            if (mounted) {
              await context.push('/onboarding');
            }
          },
        ),
        const Divider(height: 28),
        ..._backgroundEditor(l10n, prefs),
      ],
    );
  }

  List<Widget> _backgroundEditor(AppLocalizations l10n, AppPreferences prefs) {
    final mode = prefs.backgroundMode;
    final imagePath = prefs.backgroundPath;
    final imageExists = imagePath != null && File(imagePath).existsSync();
    if (prefs.backgroundUrl != null && _backgroundUrlController.text.isEmpty) {
      _backgroundUrlController.text = prefs.backgroundUrl!;
    }
    final mutedStyle = Theme.of(context).textTheme.bodySmall
        ?.copyWith(color: context.andillo.textMuted);
    return [
      Text(
        l10n.settingsBackgroundTitle,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 4),
      Text(l10n.settingsBackgroundDesc, style: mutedStyle),
      const SizedBox(height: 12),
      Text(l10n.settingsBackgroundSource),
      const SizedBox(height: 6),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SegmentedButton<BackgroundSourceMode>(
          key: SettingsScreen.backgroundSourceKey,
          segments: [
            ButtonSegment(
              value: BackgroundSourceMode.mirror,
              label: Text(l10n.settingsBackgroundSourceMirror),
            ),
            ButtonSegment(
              value: BackgroundSourceMode.custom,
              label: Text(l10n.settingsBackgroundSourceCustom),
            ),
            ButtonSegment(
              value: BackgroundSourceMode.url,
              label: Text(l10n.settingsBackgroundSourceUrl),
            ),
            ButtonSegment(
              value: BackgroundSourceMode.library,
              label: Text(l10n.settingsBackgroundSourceLibrary),
            ),
          ],
          selected: {mode},
          onSelectionChanged: (value) => unawaited(
            _savePreference(
              ref
                  .read(preferencesRepositoryProvider)
                  .setBackgroundMode(value.first),
            ),
          ),
        ),
      ),
      const SizedBox(height: 12),
      if (mode == BackgroundSourceMode.custom)
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            key: SettingsScreen.backgroundChooseFileKey,
            onPressed: _pickBackgroundFile,
            icon: const Icon(Icons.upload_file, size: 18),
            label: Text(l10n.settingsBackgroundChooseFile),
          ),
        ),
      if (mode == BackgroundSourceMode.url) ...[
        TextField(
          key: SettingsScreen.backgroundUrlFieldKey,
          controller: _backgroundUrlController,
          decoration: InputDecoration(
            labelText: l10n.settingsBackgroundUrlLabel,
            hintText: 'https://…',
            border: const OutlineInputBorder(),
          ),
          onSubmitted: (value) {
            if (!_backgroundDownloading && value.trim().isNotEmpty) {
              unawaited(_downloadBackground(value));
            }
          },
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            FilledButton.icon(
              key: SettingsScreen.backgroundDownloadKey,
              onPressed: _backgroundDownloading
                  ? null
                  : () => unawaited(
                      _downloadBackground(_backgroundUrlController.text),
                    ),
              icon: _backgroundDownloading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_outlined, size: 18),
              label: Text(l10n.settingsBackgroundDownload),
            ),
            if (_backgroundDownloading) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LinearProgressIndicator(value: _backgroundDownloadProgress),
                    const SizedBox(height: 4),
                    Text(
                      _backgroundDownloadProgress == null
                          ? l10n.settingsBackgroundDownloading
                          : l10n.settingsBackgroundDownloadProgress(
                              (_backgroundDownloadProgress! * 100).round(),
                            ),
                      style: mutedStyle,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
      if (mode == BackgroundSourceMode.library)
        _backgroundLibraryPicker(l10n, prefs),
      if (mode != BackgroundSourceMode.mirror && !imageExists)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            imagePath == null
                ? l10n.settingsBackgroundNoImage
                : l10n.settingsBackgroundMissingImage,
            style: mutedStyle,
          ),
        ),
      if (mode != BackgroundSourceMode.mirror ||
          prefs.backgroundPlaylistEnabled)
        SwitchListTile(
          key: SettingsScreen.backgroundMirrorKey,
          contentPadding: EdgeInsets.zero,
          value: prefs.backgroundMirror,
          title: Text(l10n.settingsBackgroundMirror),
          subtitle: Text(l10n.settingsBackgroundMirrorDesc),
          onChanged: (value) => unawaited(
            _savePreference(
              ref
                  .read(preferencesRepositoryProvider)
                  .setBackgroundMirror(value),
            ),
          ),
        ),
      const SizedBox(height: 14),
      Text(
        l10n.settingsBackgroundPreview,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 6),
      ClipRRect(
        key: SettingsScreen.backgroundPreviewKey,
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        child: const SizedBox(
          height: 150,
          width: double.infinity,
          child: BannerBackdrop(),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        '${l10n.settingsBackgroundZoom}: '
        '${prefs.backgroundScale.toStringAsFixed(2)}×',
      ),
      Slider(
        key: SettingsScreen.backgroundZoomKey,
        min: 1,
        max: 2.5,
        divisions: 30,
        value: prefs.backgroundScale.clamp(1, 2.5),
        onChanged: (value) => unawaited(
          _savePreference(
            ref.read(preferencesRepositoryProvider).setBackgroundScale(value),
          ),
        ),
      ),
      Text(
        '${l10n.settingsBackgroundHorizontal}: '
        '${prefs.backgroundOffsetX.toStringAsFixed(2)}',
      ),
      Slider(
        key: SettingsScreen.backgroundOffsetXKey,
        min: -1,
        max: 1,
        divisions: 20,
        value: prefs.backgroundOffsetX.clamp(-1, 1),
        onChanged: (value) => unawaited(
          _savePreference(
            ref.read(preferencesRepositoryProvider).setBackgroundOffsetX(value),
          ),
        ),
      ),
      Text(
        '${l10n.settingsBackgroundVertical}: '
        '${prefs.backgroundOffsetY.toStringAsFixed(2)}',
      ),
      Slider(
        key: SettingsScreen.backgroundOffsetYKey,
        min: -1,
        max: 1,
        divisions: 20,
        value: prefs.backgroundOffsetY.clamp(-1, 1),
        onChanged: (value) => unawaited(
          _savePreference(
            ref.read(preferencesRepositoryProvider).setBackgroundOffsetY(value),
          ),
        ),
      ),
      Text(
        '${l10n.settingsBackgroundDim}: '
        '${(prefs.backgroundDim * 100).round()}%',
      ),
      Slider(
        key: SettingsScreen.backgroundDimKey,
        min: 0,
        max: 0.85,
        divisions: 17,
        value: prefs.backgroundDim.clamp(0, 0.85),
        onChanged: (value) => unawaited(
          _savePreference(
            ref.read(preferencesRepositoryProvider).setBackgroundDim(value),
          ),
        ),
      ),
      Text(
        '${l10n.settingsBackgroundBlur}: '
        '${prefs.backgroundBlur.toStringAsFixed(1)}',
      ),
      Slider(
        key: SettingsScreen.backgroundBlurKey,
        min: 0,
        max: 20,
        divisions: 40,
        value: prefs.backgroundBlur.clamp(0, 20),
        onChanged: (value) => unawaited(
          _savePreference(
            ref.read(preferencesRepositoryProvider).setBackgroundBlur(value),
          ),
        ),
      ),
      ..._backgroundPlaylistSection(l10n, prefs, mutedStyle),
      ..._backgroundAniListSection(l10n, mutedStyle),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          key: SettingsScreen.backgroundResetKey,
          onPressed: _resetBackground,
          icon: const Icon(Icons.restart_alt, size: 18),
          label: Text(l10n.settingsBackgroundReset),
        ),
      ),
    ];
  }

  List<Widget> _backgroundPlaylistSection(
    AppLocalizations l10n,
    AppPreferences prefs,
    TextStyle? mutedStyle,
  ) {
    final items = prefs.backgroundPlaylist;
    final usable = usablePlaylistItems(prefs).length;
    final interval = prefs.backgroundRotationSeconds.clamp(10, 1800);
    return [
      const Divider(height: 28),
      Text(
        l10n.settingsBackgroundPlaylistTitle,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 4),
      Text(l10n.settingsBackgroundPlaylistDesc, style: mutedStyle),
      const SizedBox(height: 8),
      Align(
        alignment: Alignment.centerLeft,
        child: OutlinedButton.icon(
          key: SettingsScreen.backgroundPlaylistAddKey,
          onPressed: _backgroundPlaylistBusy
              ? null
              : () => unawaited(_addCurrentBackgroundToPlaylist()),
          icon: const Icon(Icons.playlist_add, size: 18),
          label: Text(l10n.settingsBackgroundPlaylistAdd),
        ),
      ),
      if (items.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(l10n.settingsBackgroundPlaylistEmpty, style: mutedStyle),
        )
      else
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 56,
                    height: 38,
                    child: File(item.path).existsSync()
                        ? Image.file(
                            File(item.path),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const _PlaylistThumbnailPlaceholder(),
                          )
                        : const _PlaylistThumbnailPlaceholder(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        _playlistSourceLabel(l10n, item.source),
                        style: mutedStyle,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  key: SettingsScreen.backgroundPlaylistRemoveKey(item.id),
                  tooltip: l10n.settingsBackgroundPlaylistRemove,
                  onPressed: () => unawaited(_removePlaylistItem(item.id)),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ],
            ),
          ),
      SwitchListTile(
        key: SettingsScreen.backgroundPlaylistRotateKey,
        contentPadding: EdgeInsets.zero,
        value: prefs.backgroundPlaylistEnabled,
        title: Text(l10n.settingsBackgroundPlaylistRotate),
        subtitle: Text(l10n.settingsBackgroundPlaylistRotateDesc),
        onChanged: (value) => unawaited(_setPlaylistRotation(value)),
      ),
      Text(_rotationIntervalLabel(l10n, interval)),
      Slider(
        key: SettingsScreen.backgroundRotationIntervalKey,
        min: 10,
        max: 1800,
        divisions: 179,
        value: interval.toDouble(),
        onChanged: (value) => unawaited(_setRotationSeconds(value.round())),
      ),
      if (prefs.backgroundPlaylistEnabled && usable < 2)
        Text(l10n.settingsBackgroundPlaylistNeedTwo, style: mutedStyle),
    ];
  }

  List<Widget> _backgroundAniListSection(
    AppLocalizations l10n,
    TextStyle? mutedStyle,
  ) {
    return [
      const Divider(height: 28),
      Text(
        l10n.settingsBackgroundAniListTitle,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 4),
      Text(l10n.settingsBackgroundAniListDesc, style: mutedStyle),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: TextField(
              key: SettingsScreen.backgroundAniListQueryKey,
              controller: _backgroundAniListController,
              decoration: InputDecoration(
                labelText: l10n.settingsBackgroundAniListQuery,
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onSubmitted: (_) => unawaited(_searchAniList()),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            key: SettingsScreen.backgroundAniListSearchKey,
            onPressed: _backgroundAniListSearching
                ? null
                : () => unawaited(_searchAniList()),
            icon: _backgroundAniListSearching
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search, size: 18),
            label: Text(l10n.settingsBackgroundAniListSearch),
          ),
        ],
      ),
      if (_backgroundAniListFailed)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            l10n.settingsBackgroundAniListFailed,
            style: mutedStyle?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        )
      else if (_backgroundAniListSearched &&
          !_backgroundAniListSearching &&
          _backgroundAniListResults.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(l10n.settingsBackgroundAniListEmpty, style: mutedStyle),
        ),
      for (final media in _backgroundAniListResults)
        _backgroundAniListResult(l10n, media, mutedStyle),
    ];
  }

  Widget _backgroundAniListResult(
    AppLocalizations l10n,
    AniListMedia media,
    TextStyle? mutedStyle,
  ) {
    final thumbnail = media.bannerUrl ?? media.coverUrl;
    final busy = _backgroundAniListBusyId == media.id;
    return Card(
      margin: const EdgeInsets.only(top: 10),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: SizedBox(
                    width: 96,
                    height: 54,
                    child: thumbnail == null
                        ? const _PlaylistThumbnailPlaceholder()
                        : Image.network(
                            thumbnail,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const _PlaylistThumbnailPlaceholder(),
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        media.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (media.subtitle.isNotEmpty)
                        Text(media.subtitle, style: mutedStyle),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonalIcon(
                  key: SettingsScreen.backgroundAniListSetKey(media.id),
                  onPressed: _backgroundAniListBusyId != -1
                      ? null
                      : () => unawaited(_setAniListBackground(media)),
                  icon: busy
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.wallpaper, size: 18),
                  label: Text(l10n.settingsBackgroundAniListSet),
                ),
                OutlinedButton.icon(
                  key: SettingsScreen.backgroundAniListAddKey(media.id),
                  onPressed: _backgroundAniListBusyId != -1
                      ? null
                      : () => unawaited(_addAniListToPlaylist(media)),
                  icon: const Icon(Icons.playlist_add, size: 18),
                  label: Text(l10n.settingsBackgroundAniListAdd),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _backgroundLibraryPicker(AppLocalizations l10n, AppPreferences prefs) {
    return FutureBuilder<List<Show>>(
      future: ref.watch(backgroundLibraryShowsProvider.future),
      builder: (context, snapshot) {
        final shows = snapshot.data ?? const <Show>[];
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: LinearProgressIndicator(),
          );
        }
        if (shows.isEmpty) {
          return Text(
            l10n.settingsBackgroundLibraryEmpty,
            style: Theme.of(context).textTheme.bodySmall,
          );
        }
        Show? selected;
        for (final show in shows) {
          if (show.id == prefs.backgroundLibraryShowId) {
            selected = show;
          }
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.settingsBackgroundLibraryShow,
                border: const OutlineInputBorder(),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  key: SettingsScreen.backgroundLibraryKey,
                  value: selected?.id,
                  isExpanded: true,
                  hint: Text(l10n.settingsBackgroundSourceLibrary),
                  items: [
                    for (final show in shows)
                      DropdownMenuItem(value: show.id, child: Text(show.title)),
                  ],
                  onChanged: (id) {
                    if (id == null || id == selected?.id) {
                      return;
                    }
                    unawaited(
                      _selectLibraryBackground(
                        shows.firstWhere((show) => show.id == id),
                      ),
                    );
                  },
                ),
              ),
            ),
            if (selected != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  _libraryIndicator(l10n, selected),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: context.andillo.textMuted),
                ),
              ),
          ],
        );
      },
    );
  }

  String _libraryIndicator(AppLocalizations l10n, Show show) {
    final banner = show.bannerPath;
    if (banner != null && File(banner).existsSync()) {
      return l10n.settingsBackgroundLibraryBanner;
    }
    final cover = show.coverPath;
    if (cover != null && File(cover).existsSync()) {
      return l10n.settingsBackgroundLibraryCover;
    }
    final anilist = show.metadata['anilist'];
    final url = anilist is Map ? anilist['banner'] : null;
    if (url is String && url.trim().isNotEmpty) {
      return l10n.settingsBackgroundLibraryAnilist;
    }
    return l10n.settingsBackgroundLibraryMissing;
  }

  Widget _player(AppLocalizations l10n, AppPreferences prefs) {
    return _Panel(
      title: l10n.settingsPlayer,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: prefs.showFurigana,
          title: Text(l10n.settingsShowFurigana),
          onChanged: (value) => unawaited(
            _savePreference(
              ref.read(preferencesRepositoryProvider).setShowFurigana(value),
            ),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: prefs.autoPlayAudio,
          title: Text(l10n.settingsAutoplayAudio),
          onChanged: (value) => unawaited(
            _savePreference(
              ref.read(preferencesRepositoryProvider).setAutoPlayAudio(value),
            ),
          ),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: prefs.autoPauseOnLookup,
          title: Text(l10n.settingsAutoPauseOnLookup),
          subtitle: Text(l10n.settingsAutoPauseOnLookupDesc),
          onChanged: (value) => unawaited(
            _savePreference(
              ref
                  .read(preferencesRepositoryProvider)
                  .setAutoPauseOnLookup(value),
            ),
          ),
        ),
      ],
    );
  }

  Widget _subtitles(AppLocalizations l10n, AppPreferences prefs) {
    final families = [
      'NotoSansJP',
      if (prefs.userFontFamily != null) prefs.userFontFamily!,
    ];
    return _Panel(
      title: l10n.settingsSubtitles,
      children: [
        Text('${l10n.settingsSubtitleSize}: ${prefs.subtitleFontSize.round()}'),
        Slider(
          min: 18,
          max: 48,
          divisions: 30,
          value: prefs.subtitleFontSize.clamp(18, 48),
          onChanged: (value) => unawaited(
            _savePreference(
              ref
                  .read(preferencesRepositoryProvider)
                  .setSubtitleFontSize(value),
            ),
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: families.contains(prefs.subtitleFontFamily)
              ? prefs.subtitleFontFamily
              : families.first,
          decoration: InputDecoration(
            labelText: l10n.settingsSubtitleFont,
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final family in families)
              DropdownMenuItem(value: family, child: Text(family)),
          ],
          onChanged: (value) {
            if (value != null) {
              unawaited(
                _savePreference(
                  ref
                      .read(preferencesRepositoryProvider)
                      .setSubtitleFontFamily(value),
                ),
              );
            }
          },
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _importFont,
            icon: const Icon(Icons.upload_file, size: 18),
            label: Text(l10n.settingsImportFont),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: context.andillo.surfaceAlt,
            borderRadius: BorderRadius.circular(AndilloRadii.md),
          ),
          child: Text(
            '昨日は友達と新しい映画を見ました。',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: prefs.subtitleFontFamily,
              fontSize: prefs.subtitleFontSize,
              color: context.andillo.text,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Divider(),
        const SizedBox(height: 8),
        Text(
          l10n.asrSettingsTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        Text(
          l10n.asrSettingsHint,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.andillo.textMuted),
        ),
        const SizedBox(height: 10),
        _AsrPathRow(
          label: l10n.asrWhisperExecutable,
          value: prefs.asrWhisperExecutable,
          button: l10n.asrChooseExecutable,
          onPick: _pickWhisperExecutable,
        ),
        const SizedBox(height: 6),
        _AsrPathRow(
          label: l10n.asrWhisperModel,
          value: prefs.asrWhisperModelPath,
          button: l10n.asrChooseModel,
          onPick: _pickWhisperModel,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => _detectWhisper(prefs),
            icon: const Icon(Icons.mic_none, size: 18),
            label: Text(l10n.asrDetect),
          ),
        ),
      ],
    );
  }

  Widget _playback(AppLocalizations l10n, AppPreferences prefs) {
    return _Panel(
      title: l10n.settingsPlayback,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: prefs.includeVideo,
          title: Text(l10n.miningVideo),
          subtitle: Text(l10n.miningAudioAlways),
          onChanged: (value) => unawaited(
            _savePreference(
              ref.read(preferencesRepositoryProvider).setIncludeVideo(value),
            ),
          ),
        ),
        Row(
          children: [
            Text(l10n.miningVideoHeight),
            const SizedBox(width: 10),
            DropdownButton<int>(
              value: prefs.videoHeight,
              items: [
                for (final height in const [360, 480, 540, 720])
                  DropdownMenuItem(value: height, child: Text('${height}p')),
              ],
              onChanged: (value) {
                if (value != null) {
                  unawaited(
                    _savePreference(
                      ref
                          .read(preferencesRepositoryProvider)
                          .setVideoHeight(value),
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _srs(AppLocalizations l10n, AppPreferences prefs) {
    return _Panel(
      title: l10n.settingsSrs,
      children: [
        Text(
          '${l10n.settingsDayCutover}: ${prefs.dayCutoverHour.toString().padLeft(2, '0')}:00',
        ),
        Slider(
          min: 0,
          max: 12,
          divisions: 12,
          value: prefs.dayCutoverHour.clamp(0, 12).toDouble(),
          label: '${prefs.dayCutoverHour}:00',
          onChanged: (value) => unawaited(
            _savePreference(
              ref
                  .read(preferencesRepositoryProvider)
                  .setDayCutover(value.round()),
            ),
          ),
        ),
        Text(
          l10n.settingsDailyGoal,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final preset in const [0, 10, 20, 50, 100, 200])
              ChoiceChip(
                label: Text(
                  preset == 0 ? l10n.settingsDailyGoalNone : '$preset',
                ),
                selected: prefs.dailyGoal == preset,
                onSelected: (_) => unawaited(
                  _savePreference(
                    ref
                        .read(preferencesRepositoryProvider)
                        .setDailyGoal(preset),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            width: 180,
            child: TextFormField(
              key: ValueKey('settings-daily-goal-${prefs.dailyGoal}'),
              initialValue: '${prefs.dailyGoal}',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: l10n.settingsDailyGoalCustom,
                isDense: true,
                border: const OutlineInputBorder(),
              ),
              onFieldSubmitted: (value) {
                final parsed = int.tryParse(value.trim());
                if (parsed != null) {
                  unawaited(
                    _savePreference(
                      ref
                          .read(preferencesRepositoryProvider)
                          .setDailyGoal(parsed),
                    ),
                  );
                }
              },
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.settingsDailyGoalExplanation,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.andillo.textMuted),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: prefs.enforceDailyGoal,
          title: Text(l10n.settingsEnforceDailyGoal),
          subtitle: Text(l10n.settingsEnforceDailyGoalBody),
          onChanged: (value) => unawaited(
            _savePreference(
              ref
                  .read(preferencesRepositoryProvider)
                  .setEnforceDailyGoal(value),
            ),
          ),
        ),
        _LinkTile(
          title: l10n.navDecks,
          icon: Icons.style_outlined,
          onTap: () => context.push('/decks'),
        ),
        _LinkTile(
          title: l10n.statsTitle,
          icon: Icons.insights_outlined,
          onTap: () => context.push('/stats'),
        ),
      ],
    );
  }

  Widget _ai(AppLocalizations l10n, AppPreferences prefs) {
    return _Panel(
      title: l10n.settingsAi,
      children: [
        _LinkTile(
          title: l10n.settingsOpenAi,
          icon: Icons.auto_awesome,
          onTap: () => context.push('/settings/ai'),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          value: prefs.aiIncludePreviousLines,
          title: Text(l10n.settingsIncludePrevious),
          onChanged: (value) => unawaited(
            _savePreference(
              ref
                  .read(preferencesRepositoryProvider)
                  .setAiIncludePrevious(value),
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 8,
            children: [
              OutlinedButton(
                onPressed: () async {
                  await ref.read(dataToolsProvider).clearAiCache();
                  if (mounted) {
                    _snack(l10n.settingsClearAiCache);
                  }
                },
                child: Text(l10n.settingsClearAiCache),
              ),
              OutlinedButton(
                onPressed: () async {
                  await ref.read(dataToolsProvider).clearAiHistory();
                  if (mounted) {
                    _snack(l10n.settingsClearAiHistory);
                  }
                },
                child: Text(l10n.settingsClearAiHistory),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _links(String title, List<Widget> children) {
    return _Panel(title: title, children: children);
  }

  Widget _phone(AppLocalizations l10n) {
    return _Panel(
      title: l10n.settingsPhone,
      children: [
        Text(
          l10n.mobileServerDescription,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: context.andillo.textMuted),
        ),
        const SizedBox(height: 8),
        _LinkTile(
          title: l10n.mobileServerTitle,
          icon: Icons.phone_iphone_outlined,
          onTap: () => context.push('/settings/phone'),
        ),
        _LinkTile(
          title: l10n.mobileExportTitle,
          icon: Icons.download_outlined,
          onTap: () => context.push('/decks/export'),
        ),
      ],
    );
  }

  Widget _data(AppLocalizations l10n) {
    final usage = _usage;
    return _Panel(
      title: l10n.settingsData,
      children: [
        if (usage != null)
          Text(
            '${l10n.settingsMediaUsage}: ${usage.totalCount} · '
            '${_formatBytes(usage.totalBytes)}'
            '${_usageBreakdown(usage)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () async {
                      final removed = await ref
                          .read(dataToolsProvider)
                          .collectGarbage();
                      await _loadUsage();
                      if (mounted) {
                        _snack(l10n.settingsGarbageDone(removed));
                      }
                    },
              child: Text(l10n.settingsCollectGarbage),
            ),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () async {
                      final missing = await ref
                          .read(dataToolsProvider)
                          .verifyMedia();
                      if (mounted) {
                        _snack(
                          missing.isEmpty
                              ? l10n.settingsVerifyDone
                              : l10n.settingsVerifyMissing(missing.length),
                        );
                      }
                    },
              child: Text(l10n.settingsVerifyMedia),
            ),
            OutlinedButton(
              onPressed: _busy ? null : _checkIntegrity,
              child: Text(l10n.settingsCheckIntegrity),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _exportDiagnostics,
              icon: const Icon(Icons.bug_report_outlined, size: 18),
              label: Text(l10n.settingsExportDiagnostics),
            ),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () async {
                      await ref.read(dataToolsProvider).vacuum();
                      if (mounted) {
                        _snack(l10n.commonDone);
                      }
                    },
              child: Text(l10n.settingsVacuum),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _backup,
              icon: const Icon(Icons.archive_outlined, size: 18),
              label: Text(l10n.settingsBackup),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : _restore,
              icon: const Icon(Icons.unarchive_outlined, size: 18),
              label: Text(l10n.settingsRestore),
            ),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => context.push('/settings/sync'),
              icon: const Icon(Icons.cloud_sync_outlined, size: 18),
              label: Text(l10n.syncTitle),
            ),
            OutlinedButton(
              onPressed: _busy
                  ? null
                  : () => _confirmAndRun(
                      title: l10n.settingsResetData,
                      body: l10n.settingsResetConfirm,
                      action: () => ref.read(dataToolsProvider).resetUserData(),
                      success: l10n.settingsResetDone,
                    ),
              style: OutlinedButton.styleFrom(
                foregroundColor: context.andillo.coral,
              ),
              child: Text(l10n.settingsResetData),
            ),
          ],
        ),
      ],
    );
  }

  Widget _shortcuts(AppLocalizations l10n) {
    return FutureBuilder<ShortcutMap>(
      future: ref.watch(shortcutMapProvider.future),
      builder: (context, snapshot) {
        final map = snapshot.data ?? ShortcutMap.defaults;
        return _Panel(
          title: l10n.settingsShortcuts,
          children: [
            for (final action in ShortcutAction.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(_actionLabel(l10n, action)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: context.andillo.surfaceAlt,
                        borderRadius: BorderRadius.circular(AndilloRadii.sm),
                        border: Border.all(color: context.andillo.border),
                      ),
                      child: Text(
                        map.binding(action),
                        style: const TextStyle(fontFamily: 'monospace'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: () => _changeShortcut(map, action),
                      child: Text(l10n.settingsShortcutChange),
                    ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () async {
                  await ref
                      .read(preferencesRepositoryProvider)
                      .resetShortcuts();
                  ref.invalidate(shortcutMapProvider);
                },
                icon: const Icon(Icons.restart_alt, size: 18),
                label: Text(l10n.settingsShortcutReset),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _about(AppLocalizations l10n) {
    return FutureBuilder<Map<String, String>>(
      future: ref.read(diagnosticsServiceProvider).collect(),
      builder: (context, snapshot) {
        final values = snapshot.data;
        return _Panel(
          title: l10n.settingsAbout,
          children: [
            if (values == null)
              const Center(child: CircularProgressIndicator())
            else
              for (final entry in values.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 150,
                        child: Text(
                          entry.key,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: context.andillo.textFaint),
                        ),
                      ),
                      Expanded(child: SelectableText(entry.value)),
                    ],
                  ),
                ),
            const SizedBox(height: 12),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _checkingUpdate ? null : _checkForUpdates,
                  icon: _checkingUpdate
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.system_update_alt, size: 18),
                  label: Text(l10n.settingsCheckUpdates),
                ),
                if (_update?.latestVersion != null) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _update!.updateAvailable
                          ? l10n.settingsUpdateAvailable(
                              _update!.latestVersion!,
                            )
                          : l10n.settingsUpToDate(_update!.latestVersion!),
                    ),
                  ),
                  if (_update!.updateAvailable && _update!.releaseUrl != null)
                    TextButton(
                      onPressed: _openRelease,
                      child: Text(l10n.settingsOpenRelease),
                    ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () async {
                    final text = await ref
                        .read(diagnosticsServiceProvider)
                        .asText();
                    await Clipboard.setData(ClipboardData(text: text));
                    if (mounted) {
                      _snack(l10n.aiCopied);
                    }
                  },
                  icon: const Icon(Icons.copy_all_outlined, size: 18),
                  label: Text(l10n.settingsCopyDiagnostics),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    final path = values?['data folder'];
                    if (path != null && path != '—') {
                      unawaited(Process.start('xdg-open', [path]));
                    }
                  },
                  icon: const Icon(Icons.folder_open_outlined, size: 18),
                  label: Text(l10n.settingsOpenDataFolder),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _snack(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  static String _formatBytes(int bytes) {
    if (bytes >= 1024 * 1024 * 1024) {
      return '${(bytes / 1024 / 1024 / 1024).toStringAsFixed(1)} GB';
    }
    if (bytes >= 1024 * 1024) {
      return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
    }
    if (bytes >= 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '$bytes B';
  }

  static String _usageBreakdown(MediaUsage usage) {
    final parts = <String>[
      for (final kind in MediaKind.values)
        if ((usage.counts[kind] ?? 0) > 0)
          '${kind.name}: ${usage.counts[kind]}',
    ];
    return parts.isEmpty ? '' : ' (${parts.join(', ')})';
  }

  static String _actionLabel(AppLocalizations l10n, ShortcutAction action) {
    return switch (action) {
      ShortcutAction.reveal => l10n.settingsShortcutReveal,
      ShortcutAction.again => l10n.settingsShortcutAgain,
      ShortcutAction.hard => l10n.settingsShortcutHard,
      ShortcutAction.good => l10n.settingsShortcutGood,
      ShortcutAction.easy => l10n.settingsShortcutEasy,
      ShortcutAction.undo => l10n.settingsShortcutUndo,
    };
  }
}

class _AsrPathRow extends StatelessWidget {
  const _AsrPathRow({
    required this.label,
    required this.value,
    required this.button,
    required this.onPick,
  });

  final String label;
  final String? value;
  final String button;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 170,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: context.andillo.textMuted),
          ),
        ),
        Expanded(
          child: Text(
            value == null || value!.isEmpty ? '—' : value!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(onPressed: onPick, child: Text(button)),
      ],
    );
  }
}

class _SectionTile extends StatelessWidget {
  const _SectionTile({
    required this.section,
    required this.selected,
    required this.l10n,
    required this.onTap,
  });

  final SettingsSection section;
  final bool selected;
  final AppLocalizations l10n;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.14)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(AndilloRadii.md),
      child: ListTile(
        dense: true,
        selected: selected,
        leading: Icon(_icon(section), size: 18),
        title: Text(_label(l10n, section)),
        onTap: onTap,
      ),
    );
  }

  static IconData _icon(SettingsSection section) {
    return switch (section) {
      SettingsSection.appearance => Icons.palette_outlined,
      SettingsSection.player => Icons.play_circle_outline,
      SettingsSection.subtitles => Icons.subtitles_outlined,
      SettingsSection.playback => Icons.settings_input_component_outlined,
      SettingsSection.srs => Icons.schedule,
      SettingsSection.dictionary => Icons.translate_outlined,
      SettingsSection.ai => Icons.auto_awesome,
      SettingsSection.library => Icons.video_library_outlined,
      SettingsSection.phone => Icons.phone_iphone_outlined,
      SettingsSection.data => Icons.storage_outlined,
      SettingsSection.shortcuts => Icons.keyboard_outlined,
      SettingsSection.about => Icons.info_outline,
    };
  }

  static String _label(AppLocalizations l10n, SettingsSection section) {
    return switch (section) {
      SettingsSection.appearance => l10n.settingsAppearance,
      SettingsSection.player => l10n.settingsPlayer,
      SettingsSection.subtitles => l10n.settingsSubtitles,
      SettingsSection.playback => l10n.settingsPlayback,
      SettingsSection.srs => l10n.settingsSrs,
      SettingsSection.dictionary => l10n.settingsDictionary,
      SettingsSection.ai => l10n.settingsAi,
      SettingsSection.library => l10n.settingsLibrary,
      SettingsSection.phone => l10n.settingsPhone,
      SettingsSection.data => l10n.settingsData,
      SettingsSection.shortcuts => l10n.settingsShortcuts,
      SettingsSection.about => l10n.settingsAbout,
    };
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      padding: const EdgeInsets.all(18),
      blurred: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: context.andillo.primary),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _PlaylistThumbnailPlaceholder extends StatelessWidget {
  const _PlaylistThumbnailPlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.andillo.surface,
      child: Icon(
        Icons.image_not_supported_outlined,
        size: 20,
        color: context.andillo.textFaint,
      ),
    );
  }
}

class _CaptureShortcutDialog extends StatefulWidget {
  const _CaptureShortcutDialog({required this.action});

  final ShortcutAction action;

  @override
  State<_CaptureShortcutDialog> createState() => _CaptureShortcutDialogState();
}

class _CaptureShortcutDialogState extends State<_CaptureShortcutDialog> {
  String? _binding;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text('${l10n.settingsShortcutChange}: ${widget.action.label}'),
      content: Focus(
        autofocus: true,
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent) {
            return KeyEventResult.ignored;
          }
          if (event.logicalKey == LogicalKeyboardKey.escape) {
            Navigator.of(context).pop();
            return KeyEventResult.handled;
          }
          if (event.logicalKey == LogicalKeyboardKey.controlLeft ||
              event.logicalKey == LogicalKeyboardKey.shiftLeft ||
              event.logicalKey == LogicalKeyboardKey.altLeft) {
            return KeyEventResult.handled;
          }
          setState(() => _binding = ShortcutMap.capture(event));
          return KeyEventResult.handled;
        },
        child: Container(
          alignment: Alignment.center,
          height: 80,
          child: Text(
            _binding ?? '…',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _binding == null
              ? null
              : () => Navigator.of(context).pop(_binding),
          child: Text(l10n.commonSave),
        ),
      ],
    );
  }
}
