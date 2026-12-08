import 'dart:convert';

import 'package:andillo/core/settings/settings_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

const _presetsKey = 'ai.promptPresets';

class AiPromptPreset {
  const AiPromptPreset({
    required this.id,
    required this.name,
    required this.instruction,
  });

  final String id;
  final String name;
  final String instruction;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'instruction': instruction,
  };

  static AiPromptPreset? fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final instruction = json['instruction'];
    if (id is! String ||
        name is! String ||
        instruction is! String ||
        name.trim().isEmpty ||
        instruction.trim().isEmpty) {
      return null;
    }
    return AiPromptPreset(
      id: id,
      name: name.trim(),
      instruction: instruction.trim(),
    );
  }

  static const defaults = [
    AiPromptPreset(
      id: 'builtin-simple',
      name: 'Plain and simple',
      instruction:
          'Explain in plain language. Avoid jargon and keep the answer short. '
          'Use one concrete example.',
    ),
    AiPromptPreset(
      id: 'builtin-grammar',
      name: 'Grammar deep dive',
      instruction:
          'Focus on grammar. Label the forms and particles, show the structure, '
          'and add one contrast with a similar pattern.',
    ),
    AiPromptPreset(
      id: 'builtin-n1',
      name: 'N+1 examples',
      instruction:
          'Give only examples that are one step above the current line. Keep '
          'them short and include readings and translations.',
    ),
  ];
}

final Provider<AiPromptPresetRepository> aiPromptPresetRepositoryProvider =
    Provider<AiPromptPresetRepository>(
      (ref) => AiPromptPresetRepository(ref.watch(settingsRepositoryProvider)),
    );

class AiPromptPresetRepository {
  AiPromptPresetRepository(this._settings, {Uuid? uuid})
    : _uuid = uuid ?? const Uuid();

  final SettingsRepository _settings;
  final Uuid _uuid;

  Future<List<AiPromptPreset>> list() async {
    final saved = await _saved();
    return [...AiPromptPreset.defaults, ...saved];
  }

  Future<List<AiPromptPreset>> _saved() async {
    final raw = await _settings.getString(_presetsKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(AiPromptPreset.fromJson)
          .whereType<AiPromptPreset>()
          .toList(growable: false);
    } on FormatException {
      return const [];
    }
  }

  Future<AiPromptPreset> save({
    required String name,
    required String instruction,
  }) async {
    final cleanName = name.trim();
    final cleanInstruction = instruction.trim();
    if (cleanName.isEmpty || cleanInstruction.isEmpty) {
      throw ArgumentError('Preset name and instruction are required');
    }
    final preset = AiPromptPreset(
      id: _uuid.v4(),
      name: cleanName,
      instruction: cleanInstruction,
    );
    final saved = [...await _saved(), preset];
    await _persist(saved);
    return preset;
  }

  Future<void> delete(String id) async {
    final saved = await _saved();
    await _persist(saved.where((preset) => preset.id != id).toList());
  }

  Future<void> _persist(List<AiPromptPreset> presets) {
    return _settings.setString(
      _presetsKey,
      jsonEncode(presets.map((preset) => preset.toJson()).toList()),
    );
  }
}
