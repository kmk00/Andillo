import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/media_models.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/library/data/asr_subtitle_service.dart';
import 'package:andillo/features/onboarding/data/onboarding_repository.dart';
import 'package:andillo/features/settings/data/backup_service.dart';
import 'package:andillo/features/settings/data/data_tools.dart';
import 'package:andillo/features/settings/data/diagnostics_service.dart';
import 'package:andillo/features/settings/data/preferences_repository.dart';
import 'package:andillo/features/settings/data/update_service.dart';
import 'package:andillo/features/settings/domain/app_preferences.dart';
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
      ],
    );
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
        Text('${l10n.settingsDailyGoal}: ${prefs.dailyGoal}'),
        Slider(
          min: 10,
          max: 200,
          divisions: 19,
          value: prefs.dailyGoal.clamp(10, 200).toDouble(),
          label: '${prefs.dailyGoal}',
          onChanged: (value) => unawaited(
            _savePreference(
              ref
                  .read(preferencesRepositoryProvider)
                  .setDailyGoal(value.round()),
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
