import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/features/jlpt/domain/jlpt_exam_models.dart';
import 'package:andillo/features/jlpt/domain/jlpt_models.dart';
import 'package:material_ui/material_ui.dart';

class JlptExamSetupDialog extends StatefulWidget {
  const JlptExamSetupDialog({
    required this.scopeType,
    required this.scopeId,
    this.initialLevel,
    super.key,
  });

  final JlptScopeType scopeType;
  final String scopeId;
  final JlptLevel? initialLevel;

  @override
  State<JlptExamSetupDialog> createState() => _JlptExamSetupDialogState();
}

class _JlptExamSetupDialogState extends State<JlptExamSetupDialog> {
  late JlptLevel _level;
  var _count = 20;
  final _types = <JlptQuestionType>{
    JlptQuestionType.meaning,
    JlptQuestionType.reading,
    JlptQuestionType.cloze,
  };

  @override
  void initState() {
    super.initState();
    _level = widget.initialLevel ?? JlptLevel.n3;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.jlptExamSetupTitle),
      content: SizedBox(
        width: 430,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.scopeType == JlptScopeType.episode
                    ? l10n.jlptEpisode
                    : l10n.jlptShow,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<JlptLevel>(
                initialValue: _level,
                decoration: InputDecoration(
                  labelText: l10n.jlptExamLevel,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final level in JlptLevel.values)
                    DropdownMenuItem(value: level, child: Text(level.label)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _level = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _count,
                decoration: InputDecoration(
                  labelText: l10n.jlptExamCount,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final count in const [10, 20, 30])
                    DropdownMenuItem(value: count, child: Text('$count')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _count = value);
                  }
                },
              ),
              const SizedBox(height: 14),
              Text(
                l10n.jlptExamTypes,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final type in JlptQuestionType.values)
                    FilterChip(
                      label: Text(_typeLabel(l10n, type)),
                      selected: _types.contains(type),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _types.add(type);
                          } else if (_types.length > 1) {
                            _types.remove(type);
                          }
                        });
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _types.isEmpty
              ? null
              : () => Navigator.of(context).pop(
                  JlptExamConfig(
                    scopeType: widget.scopeType,
                    scopeId: widget.scopeId,
                    level: _level,
                    questionCount: _count,
                    types: {..._types},
                  ),
                ),
          child: Text(l10n.jlptExamStart),
        ),
      ],
    );
  }

  static String _typeLabel(AppLocalizations l10n, JlptQuestionType type) {
    return switch (type) {
      JlptQuestionType.meaning => l10n.jlptExamTypeMeaning,
      JlptQuestionType.reading => l10n.jlptExamTypeReading,
      JlptQuestionType.cloze => l10n.jlptExamTypeCloze,
    };
  }
}
