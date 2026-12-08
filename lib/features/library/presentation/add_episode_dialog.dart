import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/media/ffmpeg_locator.dart';
import 'package:andillo/core/media/media_probe.dart';
import 'package:andillo/features/library/data/library_import.dart';
import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';

class EpisodeDraft {
  const EpisodeDraft({
    required this.videoPath,
    this.subtitlePath,
    this.number,
    this.title,
    this.duration,
  });

  final String videoPath;
  final String? subtitlePath;
  final double? number;
  final String? title;
  final Duration? duration;
}

class AddEpisodeDialog extends StatefulWidget {
  const AddEpisodeDialog({super.key});

  @override
  State<AddEpisodeDialog> createState() => _AddEpisodeDialogState();
}

class _AddEpisodeDialogState extends State<AddEpisodeDialog> {
  final _number = TextEditingController();
  final _title = TextEditingController();
  String? _video;
  String? _subtitle;
  Duration? _duration;
  var _probing = false;
  String? _error;

  @override
  void dispose() {
    _number.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    const typeGroup = XTypeGroup(
      label: 'Video',
      extensions: ['mkv', 'mp4', 'webm', 'avi', 'm4v', 'mov'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null || !mounted) {
      return;
    }
    final parsed = const LibraryNameParser().parse(file.path);
    setState(() {
      _video = file.path;
      if (_number.text.isEmpty && parsed.episode != null) {
        _number.text = parsed.episode == parsed.episode!.roundToDouble()
            ? '${parsed.episode!.toInt()}'
            : '${parsed.episode}';
      }
      _probing = true;
      _error = null;
    });
    try {
      final info = await MediaProbe(FfmpegLocator()).probe(file.path);
      if (mounted) {
        setState(() {
          _duration = Duration(milliseconds: info.durationMs);
          _probing = false;
        });
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _probing = false;
          _error = '$error';
        });
      }
    }
  }

  Future<void> _pickSubtitle() async {
    const typeGroup = XTypeGroup(
      label: 'Subtitles',
      extensions: ['ass', 'ssa', 'srt', 'vtt'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file != null && mounted) {
      setState(() => _subtitle = file.path);
    }
  }

  void _save() {
    if (_video == null) {
      setState(() => _error = AppLocalizations.of(context).libraryMissing);
      return;
    }
    Navigator.of(context).pop(
      EpisodeDraft(
        videoPath: _video!,
        subtitlePath: _subtitle,
        number: double.tryParse(_number.text.trim()),
        title: _title.text.trim().isEmpty ? null : _title.text.trim(),
        duration: _duration,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.libraryAddEpisode,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              _PathField(
                label: l10n.libraryPlay,
                value: _video,
                onPick: _pickVideo,
                l10n: l10n,
              ),
              if (_probing)
                const Padding(
                  padding: EdgeInsets.only(top: 6),
                  child: LinearProgressIndicator(minHeight: 2),
                ),
              const SizedBox(height: 10),
              _PathField(
                label: l10n.librarySubtitles,
                value: _subtitle,
                onPick: _pickSubtitle,
                l10n: l10n,
                optional: true,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _number,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.libraryEpisodeNumber,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _title,
                      decoration: InputDecoration(
                        labelText: l10n.libraryEpisodeTitle,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                Text(_error!, style: TextStyle(color: colors.coral)),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.commonCancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _video == null ? null : _save,
                    child: Text(l10n.libraryAdd),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PathField extends StatelessWidget {
  const _PathField({
    required this.label,
    required this.value,
    required this.onPick,
    required this.l10n,
    this.optional = false,
  });

  final String label;
  final String? value;
  final VoidCallback onPick;
  final AppLocalizations l10n;
  final bool optional;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Row(
      children: [
        Expanded(
          child: Text(
            value ?? (optional ? '$label (${l10n.libraryNoSubs})' : label),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: value == null ? colors.textFaint : colors.text,
            ),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(onPressed: onPick, child: Text(l10n.libraryChooseFile)),
      ],
    );
  }
}
