import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/sync/data/cloud_sync_service.dart';
import 'package:andillo/features/sync/data/webdav_sync_service.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/glass_surface.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class CloudSyncScreen extends ConsumerStatefulWidget {
  const CloudSyncScreen({super.key});

  @override
  ConsumerState<CloudSyncScreen> createState() => _CloudSyncScreenState();
}

class _CloudSyncScreenState extends ConsumerState<CloudSyncScreen> {
  final _url = TextEditingController();
  final _path = TextEditingController();
  final _username = TextEditingController();
  final _password = TextEditingController();

  CloudSyncStatus? _folderStatus;
  WebDavStatus? _webDavStatus;
  SyncBackend _backend = SyncBackend.folder;
  var _loading = true;
  var _busy = false;
  var _passwordObscure = true;
  var _fieldsLoaded = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  @override
  void dispose() {
    _url.dispose();
    _path.dispose();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final folderService = ref.read(cloudSyncServiceProvider);
      final backend = await folderService.backend();
      final folderStatus = await folderService.status();
      final webDav = ref.read(webDavSyncServiceProvider);
      final config = await webDav.config();
      final webDavStatus = backend == SyncBackend.webdav
          ? await webDav.status()
          : null;
      if (!mounted) {
        return;
      }
      if (!_fieldsLoaded) {
        _fieldsLoaded = true;
        _url.text = config.serverUrl;
        _path.text = config.remotePath;
        _username.text = config.username;
      }
      setState(() {
        _backend = backend;
        _folderStatus = folderStatus;
        _webDavStatus = webDavStatus;
        _loading = false;
        _error = null;
      });
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _loading = false;
          _error = '$error';
        });
      }
    }
  }

  Future<void> _setBackend(SyncBackend backend) async {
    if (_backend == backend) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(cloudSyncServiceProvider).setBackend(backend);
      await _load();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _chooseFolder() async {
    final l10n = AppLocalizations.of(context);
    final path = await getDirectoryPath(
      confirmButtonText: l10n.syncChooseFolder,
    );
    if (path == null) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(cloudSyncServiceProvider).setFolder(path);
      await _load();
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<bool> _saveWebDav({required bool notify}) async {
    final l10n = AppLocalizations.of(context);
    try {
      await ref
          .read(webDavSyncServiceProvider)
          .saveConfig(
            serverUrl: _url.text,
            remotePath: _path.text,
            username: _username.text,
            password: _password.text.isEmpty ? null : _password.text,
          );
      _password.clear();
      await _load();
      if (notify && mounted) {
        _showMessage(l10n.syncWebDavSaved);
      }
      return true;
    } on Object catch (error) {
      if (mounted) {
        _showMessage('$error');
      }
      return false;
    }
  }

  Future<void> _testConnection() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      if (!await _saveWebDav(notify: false)) {
        return;
      }
      final result = await ref.read(webDavSyncServiceProvider).testConnection();
      if (mounted) {
        _showMessage(
          result.pathExists
              ? l10n.syncWebDavTestOk
              : l10n.syncWebDavTestPathMissing,
        );
      }
    } on Object catch (error) {
      if (mounted) {
        _showMessage('${l10n.syncWebDavTestFailed} · $error');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _clearPassword() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref.read(webDavSyncServiceProvider).clearPassword();
      _password.clear();
      await _load();
      if (mounted) {
        _showMessage(l10n.syncWebDavPasswordCleared);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _upload() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final result = _backend == SyncBackend.folder
          ? await ref.read(cloudSyncServiceProvider).upload()
          : await ref.read(webDavSyncServiceProvider).upload();
      await _load();
      if (!mounted) {
        return;
      }
      _showMessage('${l10n.syncUploadDone} · ${result.bytes} B');
    } on Object catch (error) {
      if (mounted) {
        _showMessage('$error');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context);
    final isFolder = _backend == SyncBackend.folder;
    final hasRemote = isFolder
        ? _folderStatus?.hasRemote == true
        : _webDavStatus?.hasRemote == true;
    final localIsNewer = isFolder
        ? _folderStatus?.localIsNewer ?? true
        : _webDavStatus?.localIsNewer ?? true;
    final newerNotice = !hasRemote
        ? null
        : localIsNewer
        ? l10n.syncLocalNewer
        : l10n.syncRemoteNewer;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.syncRestore),
        content: Text(
          newerNotice == null
              ? l10n.syncRestoreConfirm
              : '${l10n.syncRestoreConfirm}\n\n$newerNotice',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.syncRestore),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    setState(() => _busy = true);
    try {
      if (_backend == SyncBackend.folder) {
        await ref.read(cloudSyncServiceProvider).stageRestore();
      } else {
        await ref.read(webDavSyncServiceProvider).stageRestore();
      }
      if (mounted) {
        _showMessage(l10n.syncRestoreStaged);
      }
    } on Object catch (error) {
      if (mounted) {
        _showMessage('$error');
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final folderStatus = _folderStatus;
    final webDavStatus = _webDavStatus;
    final isFolder = _backend == SyncBackend.folder;
    final configured = isFolder
        ? folderStatus?.configured == true
        : webDavStatus?.configured == true;
    final hasRemote = isFolder
        ? folderStatus?.hasRemote == true
        : webDavStatus?.hasRemote == true;
    final localUpdatedAt = isFolder
        ? folderStatus?.localUpdatedAt
        : webDavStatus?.localUpdatedAt;
    final remoteUpdatedAt = isFolder
        ? folderStatus?.remoteUpdatedAt
        : webDavStatus?.remoteUpdatedAt;
    final lastUploadAt = isFolder
        ? folderStatus?.lastUploadAt
        : webDavStatus?.lastUploadAt;
    final localIsNewer = isFolder
        ? folderStatus?.localIsNewer ?? true
        : webDavStatus?.localIsNewer ?? true;
    final remoteSize = isFolder ? null : webDavStatus?.remoteSize;
    final webDavError = isFolder ? null : webDavStatus?.error;

    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.syncTitle),
        actions: const [HomeButton()],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Text(_error!, style: TextStyle(color: colors.coral)),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                GlassSurface(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.syncTitle,
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isFolder
                            ? l10n.syncDescription
                            : l10n.syncDescriptionWebDav,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SegmentedButton<SyncBackend>(
                        segments: [
                          ButtonSegment(
                            value: SyncBackend.folder,
                            icon: const Icon(Icons.folder_outlined, size: 18),
                            label: Text(l10n.syncBackendFolder),
                          ),
                          ButtonSegment(
                            value: SyncBackend.webdav,
                            icon: const Icon(Icons.cloud_outlined, size: 18),
                            label: Text(l10n.syncBackendWebDav),
                          ),
                        ],
                        selected: {_backend},
                        onSelectionChanged: _busy
                            ? null
                            : (selection) =>
                                  unawaited(_setBackend(selection.first)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (isFolder)
                  _folderCard(l10n, theme, colors, folderStatus)
                else
                  _webDavCard(l10n, theme, colors, webDavStatus),
                const SizedBox(height: 12),
                GlassSurface(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SyncRow(
                        label: l10n.syncLocalModified,
                        value: _time(localUpdatedAt),
                      ),
                      _SyncRow(
                        label: l10n.syncRemoteModified,
                        value: hasRemote
                            ? _time(remoteUpdatedAt)
                            : l10n.syncNoRemote,
                      ),
                      if (!isFolder)
                        _SyncRow(
                          label: l10n.syncWebDavRemoteSize,
                          value: remoteSize == null ? '—' : '$remoteSize B',
                        ),
                      _SyncRow(
                        label: l10n.syncLastUpload,
                        value: _time(lastUploadAt),
                      ),
                      if (webDavError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          webDavError,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.coral,
                          ),
                        ),
                      ],
                      if (hasRemote) ...[
                        const SizedBox(height: 10),
                        Text(
                          localIsNewer
                              ? l10n.syncLocalNewer
                              : l10n.syncRemoteNewer,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.amber,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.syncWarning,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                if (configured) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.icon(
                        onPressed: _busy ? null : _upload,
                        icon: const Icon(Icons.cloud_upload_outlined, size: 18),
                        label: Text(l10n.syncUpload),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: _busy || !hasRemote ? null : _restore,
                        icon: const Icon(
                          Icons.cloud_download_outlined,
                          size: 18,
                        ),
                        label: Text(l10n.syncRestore),
                      ),
                    ],
                  ),
                ],
              ],
            ),
    );
  }

  Widget _folderCard(
    AppLocalizations l10n,
    ThemeData theme,
    AndilloColors colors,
    CloudSyncStatus? status,
  ) {
    return GlassSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.syncFolder, style: theme.textTheme.titleMedium),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SelectableText(
                  status?.folderPath ?? l10n.syncNoFolder,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: status?.configured == true
                        ? colors.text
                        : colors.textMuted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _busy ? null : _chooseFolder,
                icon: const Icon(Icons.folder_open_outlined, size: 18),
                label: Text(l10n.syncChooseFolder),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _webDavCard(
    AppLocalizations l10n,
    ThemeData theme,
    AndilloColors colors,
    WebDavStatus? status,
  ) {
    final hasPassword = status?.hasPassword == true;
    return GlassSurface(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.syncBackendWebDav, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _url,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.syncWebDavServerUrl,
              helperText: l10n.syncWebDavServerUrlHint,
              helperMaxLines: 2,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _path,
            decoration: InputDecoration(
              labelText: l10n.syncWebDavRemotePath,
              helperText: l10n.syncWebDavRemotePathHint,
              helperMaxLines: 2,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _username,
                  decoration: InputDecoration(
                    labelText: l10n.syncWebDavUsername,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _password,
                  obscureText: _passwordObscure,
                  decoration: InputDecoration(
                    labelText: l10n.syncWebDavPassword,
                    helperText: hasPassword
                        ? l10n.syncWebDavPasswordStored
                        : l10n.syncWebDavPasswordMissing,
                    helperMaxLines: 2,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: l10n.syncWebDavPassword,
                      onPressed: () =>
                          setState(() => _passwordObscure = !_passwordObscure),
                      icon: Icon(
                        _passwordObscure
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (WebDavSyncService.isInsecureUrl(_url.text)) ...[
            const SizedBox(height: 8),
            Text(
              l10n.syncWebDavHttpWarning,
              style: theme.textTheme.bodySmall?.copyWith(color: colors.amber),
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.icon(
                onPressed: _busy
                    ? null
                    : () => unawaited(_saveWebDav(notify: true)),
                icon: const Icon(Icons.save_outlined, size: 18),
                label: Text(l10n.syncWebDavSave),
              ),
              OutlinedButton.icon(
                onPressed: _busy ? null : _testConnection,
                icon: const Icon(Icons.wifi_tethering, size: 18),
                label: Text(l10n.syncWebDavTest),
              ),
              TextButton.icon(
                onPressed: _busy ? null : _clearPassword,
                icon: const Icon(Icons.key_off_outlined, size: 18),
                label: Text(l10n.syncWebDavClearPassword),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _time(DateTime? value) {
    if (value == null) {
      return '—';
    }
    final local = value.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-'
        '${local.day.toString().padLeft(2, '0')} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}

class _SyncRow extends StatelessWidget {
  const _SyncRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 190,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(value, style: theme.textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}
