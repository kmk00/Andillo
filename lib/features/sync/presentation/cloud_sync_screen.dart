import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/sync/data/cloud_sync_service.dart';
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
  CloudSyncStatus? _status;
  var _loading = true;
  var _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  Future<void> _load() async {
    try {
      final status = await ref.read(cloudSyncServiceProvider).status();
      if (!mounted) {
        return;
      }
      setState(() {
        _status = status;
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

  Future<void> _upload() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final result = await ref.read(cloudSyncServiceProvider).upload();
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.syncRestore),
        content: Text(l10n.syncRestoreConfirm),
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
      await ref.read(cloudSyncServiceProvider).stageRestore();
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
    final status = _status;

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
                        l10n.syncDescription,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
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
                            icon: const Icon(
                              Icons.folder_open_outlined,
                              size: 18,
                            ),
                            label: Text(l10n.syncChooseFolder),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: _busy || status?.configured != true
                                ? null
                                : _upload,
                            icon: const Icon(
                              Icons.cloud_upload_outlined,
                              size: 18,
                            ),
                            label: Text(l10n.syncUpload),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: _busy || status?.hasRemote != true
                                ? null
                                : _restore,
                            icon: const Icon(
                              Icons.cloud_download_outlined,
                              size: 18,
                            ),
                            label: Text(l10n.syncRestore),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                GlassSurface(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SyncRow(
                        label: l10n.syncLocalModified,
                        value: _time(status?.localUpdatedAt),
                      ),
                      _SyncRow(
                        label: l10n.syncRemoteModified,
                        value: status?.hasRemote == true
                            ? _time(status?.remoteUpdatedAt)
                            : l10n.syncNoRemote,
                      ),
                      _SyncRow(
                        label: l10n.syncLastUpload,
                        value: _time(status?.lastUploadAt),
                      ),
                      if (status?.hasRemote == true) ...[
                        const SizedBox(height: 10),
                        Text(
                          status!.localIsNewer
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
