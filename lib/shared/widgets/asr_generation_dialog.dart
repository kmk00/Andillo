import 'dart:async';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/core/asr/asr_models.dart';
import 'package:material_ui/material_ui.dart';

/// Result of a subtitle generation attempt shown by [AsrGenerationDialog].
class AsrOutcome<T> {
  const AsrOutcome({this.value, this.error, this.cancelled = false});

  final T? value;
  final Object? error;
  final bool cancelled;
}

/// Runs a local ASR job while showing progress and a cancel action.
///
/// The caller owns [run]; the dialog only tracks the job lifecycle and never
/// fabricates progress. The value can be a registered subtitle track or a
/// temporary generated file, depending on the caller.
class AsrGenerationDialog<T> extends StatefulWidget {
  const AsrGenerationDialog({required this.l10n, required this.run, super.key});

  final AppLocalizations l10n;
  final Future<T> Function(
    AsrCancellation cancellation,
    void Function(AsrProgress progress) onProgress,
  )
  run;

  @override
  State<AsrGenerationDialog<T>> createState() => _AsrGenerationDialogState<T>();
}

class _AsrGenerationDialogState<T> extends State<AsrGenerationDialog<T>> {
  final _cancellation = AsrCancellation();
  AsrProgress? _progress;
  var _cancelling = false;

  @override
  void initState() {
    super.initState();
    unawaited(_run());
  }

  Future<void> _run() async {
    try {
      final value = await widget.run(_cancellation, (progress) {
        if (mounted) {
          setState(() => _progress = progress);
        }
      });
      if (mounted) {
        Navigator.of(context).pop(AsrOutcome<T>(value: value));
      }
    } on AsrCancelledException {
      if (mounted) {
        Navigator.of(context).pop(const AsrOutcome<Never>(cancelled: true));
      }
    } on Object catch (error) {
      if (mounted) {
        Navigator.of(context).pop(AsrOutcome<T>(error: error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    return AlertDialog(
      title: Text(widget.l10n.asrGenerating),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LinearProgressIndicator(),
            const SizedBox(height: 12),
            Text(progress?.message ?? widget.l10n.asrGenerating),
            const SizedBox(height: 6),
            Text(
              widget.l10n.asrConfirmBody,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _cancelling
              ? null
              : () {
                  setState(() => _cancelling = true);
                  _cancellation.cancel();
                },
          child: Text(widget.l10n.commonCancel),
        ),
      ],
    );
  }
}
