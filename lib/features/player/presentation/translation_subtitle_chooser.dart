import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:material_ui/material_ui.dart';

/// Human-readable label for an embedded subtitle stream.
String embeddedSubtitleLabel(MediaStreamInfo track) {
  final parts = <String>[
    '${track.index}',
    track.language ?? '?',
    track.codec ?? '?',
    if (track.title != null && track.title!.trim().isNotEmpty)
      track.title!.trim(),
  ];
  return parts.join(' · ');
}

/// Chooser shown by the translation subtitle action.
///
/// It offers an external file and the embedded text tracks already detected in
/// the current video. Bitmap tracks are filtered out because the overlay cannot
/// render them. The primary subtitle track cannot also be used as translation.
class TranslationSubtitleChooserDialog extends StatefulWidget {
  const TranslationSubtitleChooserDialog({
    required this.embeddedTracks,
    required this.primaryTrackIndex,
    required this.onPickExternal,
    required this.onSelectEmbedded,
    required this.l10n,
    super.key,
  });

  /// All embedded subtitle streams; this widget filters to text tracks.
  final List<MediaStreamInfo> embeddedTracks;
  final int? primaryTrackIndex;
  final Future<void> Function() onPickExternal;
  final Future<void> Function(MediaStreamInfo track) onSelectEmbedded;
  final AppLocalizations l10n;

  @override
  State<TranslationSubtitleChooserDialog> createState() =>
      _TranslationSubtitleChooserDialogState();
}

class _TranslationSubtitleChooserDialogState
    extends State<TranslationSubtitleChooserDialog> {
  var _busy = false;
  String? _error;

  List<MediaStreamInfo> get _textTracks => widget.embeddedTracks
      .where((track) => track.isTextSubtitle)
      .toList(growable: false);

  Future<void> _pickExternal() async {
    if (_busy) {
      return;
    }
    Navigator.of(context).pop();
    try {
      await widget.onPickExternal();
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = widget.l10n.playerTranslationFailed('$error'));
      }
    }
  }

  Future<void> _selectEmbedded(MediaStreamInfo track) async {
    if (_busy || track.index == widget.primaryTrackIndex) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSelectEmbedded(track);
      if (mounted) {
        Navigator.of(context).pop();
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = widget.l10n.playerTranslationFailed('$error');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final colors = context.andillo;
    final theme = Theme.of(context);
    final tracks = _textTracks;

    return AlertDialog(
      title: Text(l10n.playerTranslationChooserTitle),
      content: SizedBox(
        width: 540,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.folder_open_outlined),
                title: Text(l10n.playerTranslationExternal),
                enabled: !_busy,
                onTap: _busy ? null : _pickExternal,
              ),
              const Divider(height: 1),
              const SizedBox(height: 8),
              if (_busy) ...[
                Text(
                  l10n.playerTranslationExtracting,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
                const LinearProgressIndicator(minHeight: 2),
                const SizedBox(height: 8),
              ],
              if (_error != null) ...[
                Text(
                  _error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.coral,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              if (tracks.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    l10n.playerTranslationNoEmbedded,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.textFaint,
                    ),
                  ),
                )
              else
                for (final track in tracks)
                  _EmbeddedTrackTile(
                    label: embeddedSubtitleLabel(track),
                    isPrimary: track.index == widget.primaryTrackIndex,
                    enabled: !_busy,
                    onTap: () => _selectEmbedded(track),
                  ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}

class _EmbeddedTrackTile extends StatelessWidget {
  const _EmbeddedTrackTile({
    required this.label,
    required this.isPrimary,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool isPrimary;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      enabled: enabled && !isPrimary,
      leading: const Icon(Icons.subtitles_outlined),
      title: Text(label),
      subtitle: isPrimary
          ? Text(
              l10n.playerTranslationPrimaryConflict,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colors.textFaint),
            )
          : null,
      onTap: enabled && !isPrimary ? onTap : null,
    );
  }
}
