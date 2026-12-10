import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/ai/data/ai_client.dart';
import 'package:andillo/features/ai/data/ai_conversation_repository.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/data/ai_prompt_preset_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:andillo/shared/widgets/home_button.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AiSettingsScreen extends ConsumerStatefulWidget {
  const AiSettingsScreen({super.key});

  @override
  ConsumerState<AiSettingsScreen> createState() => _AiSettingsScreenState();
}

class _AiSettingsScreenState extends ConsumerState<AiSettingsScreen> {
  List<AiProfile> _profiles = const [];
  Map<String, bool> _hasKey = const {};
  String? _activeId;
  var _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _reload() async {
    final repository = ref.read(aiProfileRepositoryProvider);
    final profiles = await repository.list();
    final active = await repository.activeProfile();
    final hasKey = <String, bool>{};
    for (final profile in profiles) {
      hasKey[profile.id] = await repository.hasKey(profile);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _profiles = profiles;
      _activeId = active?.id;
      _hasKey = hasKey;
      _loading = false;
    });
  }

  Future<void> _addProfile() async {
    final saved = await showDialog<AiProfile>(
      context: context,
      builder: (context) => const AiProfileDialog(),
    );
    if (saved != null) {
      await _reload();
    }
  }

  Future<void> _editProfile(AiProfile profile) async {
    final saved = await showDialog<AiProfile>(
      context: context,
      builder: (context) => AiProfileDialog(profile: profile),
    );
    if (saved != null) {
      await _reload();
    }
  }

  Future<void> _deleteProfile(AiProfile profile) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.aiDeleteProfile),
        content: Text(l10n.aiDeleteConfirm(profile.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await ref.read(aiProfileRepositoryProvider).delete(profile.id);
    await _reload();
  }

  Future<void> _fetchModels(AiProfile profile) async {
    final l10n = AppLocalizations.of(context);
    try {
      final models = await ref.read(aiClientProvider).fetchModels(profile);
      if (!mounted) {
        return;
      }
      if (models.isEmpty) {
        _message(l10n.aiNoModels);
        return;
      }
      final selected = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(l10n.aiModels),
          children: [
            for (final model in models)
              SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(model),
                child: Text(model),
              ),
          ],
        ),
      );
      if (selected != null) {
        await ref
            .read(aiProfileRepositoryProvider)
            .save(
              id: profile.id,
              name: profile.name,
              provider: profile.provider,
              baseUrl: profile.baseUrl,
              model: selected,
              params: profile.params,
              enabled: profile.enabled,
            );
        await _reload();
      }
    } on AiFailure catch (error) {
      if (mounted) {
        _message('${l10n.aiConnectionFailed}: ${error.message}');
      }
    }
  }

  void _message(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);

    return BannerScaffold(
      appBar: AppBar(
        title: Text(l10n.aiSettings),
        actions: [
          const HomeButton(),
          TextButton(
            onPressed: () async {
              await ref.read(aiConversationRepositoryProvider).clearCache();
              if (mounted) {
                _message(l10n.aiClearCache);
              }
            },
            child: Text(l10n.aiClearCache),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(aiConversationRepositoryProvider).clearHistory();
              if (mounted) {
                _message(l10n.aiClearHistory);
              }
            },
            child: Text(l10n.aiClearHistory),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              onPressed: _addProfile,
              icon: const Icon(Icons.add, size: 18),
              label: Text(l10n.aiAddProfile),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 980),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l10n.aiProfiles,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (_profiles.isEmpty)
                          _EmptyProfiles(
                            text: l10n.aiNoProfiles,
                            onAdd: _addProfile,
                            l10n: l10n,
                          )
                        else
                          for (final profile in _profiles)
                            _ProfileCard(
                              profile: profile,
                              active: profile.id == _activeId,
                              hasKey: _hasKey[profile.id] ?? false,
                              l10n: l10n,
                              onActivate: () async {
                                await ref
                                    .read(aiProfileRepositoryProvider)
                                    .setActive(profile.id);
                                await _reload();
                              },
                              onEdit: () => _editProfile(profile),
                              onFetch: () => _fetchModels(profile),
                              onDelete: () => _deleteProfile(profile),
                            ),
                        const SizedBox(height: 20),
                        _PromptPresetPanel(l10n: l10n),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.surface.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(
                              AndilloRadii.md,
                            ),
                            border: Border.all(color: colors.border),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.lock_outline,
                                size: 18,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  l10n.aiPrivacy,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class AiProfileDialog extends ConsumerStatefulWidget {
  const AiProfileDialog({this.profile, super.key});

  final AiProfile? profile;

  @override
  ConsumerState<AiProfileDialog> createState() => _AiProfileDialogState();
}

class _AiProfileDialogState extends ConsumerState<AiProfileDialog> {
  late final TextEditingController _name;
  late final TextEditingController _baseUrl;
  late final TextEditingController _model;
  final _key = TextEditingController();
  late final TextEditingController _maxTokensController;
  late final TextEditingController _customInstruction;
  late final TextEditingController _promptCost;
  late final TextEditingController _completionCost;
  late final TextEditingController _requestTimeout;
  late AiProvider _provider;
  var _temperature = 0.3;
  var _reasoningEffort = '';
  AiCostPreset _preset = AiCostPreset.balanced;
  int _maxTokens = defaultAiMaxTokens;
  var _saving = false;
  var _obscure = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final profile = widget.profile;
    _name = TextEditingController(text: profile?.name ?? '');
    _provider = profile?.provider ?? AiProvider.opencodeGo;
    _baseUrl = TextEditingController(
      text: profile?.baseUrl ?? _provider.defaultBaseUrl,
    );
    _model = TextEditingController(text: profile?.model ?? '');
    _temperature = profile?.temperature ?? 0.3;
    _reasoningEffort = profile?.reasoningEffort ?? '';
    _preset = profile?.costPreset ?? AiCostPreset.balanced;
    _maxTokens = profile?.maxTokens ?? _preset.maxTokens;
    _maxTokensController = TextEditingController(text: '$_maxTokens');
    _customInstruction = TextEditingController(
      text: profile?.customInstruction ?? '',
    );
    _promptCost = TextEditingController(
      text: profile?.promptCostPer1k?.toString() ?? '',
    );
    _completionCost = TextEditingController(
      text: profile?.completionCostPer1k?.toString() ?? '',
    );
    _requestTimeout = TextEditingController(
      text: profile?.requestTimeoutSeconds?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _baseUrl.dispose();
    _model.dispose();
    _key.dispose();
    _maxTokensController.dispose();
    _customInstruction.dispose();
    _promptCost.dispose();
    _completionCost.dispose();
    _requestTimeout.dispose();
    super.dispose();
  }

  Map<String, dynamic> _params() {
    final requestTimeout = int.tryParse(_requestTimeout.text.trim());
    return {
      'temperature': _temperature,
      'max_tokens': _maxTokens,
      'preset': _preset.value,
      if (_reasoningEffort.isNotEmpty) 'reasoning_effort': _reasoningEffort,
      if (requestTimeout != null && requestTimeout > 0)
        'request_timeout_seconds': requestTimeout,
      if (_customInstruction.text.trim().isNotEmpty)
        'custom_instruction': _customInstruction.text.trim(),
      if (double.tryParse(_promptCost.text.trim()) != null)
        'prompt_cost_per_1k': double.parse(_promptCost.text.trim()),
      if (double.tryParse(_completionCost.text.trim()) != null)
        'completion_cost_per_1k': double.parse(_completionCost.text.trim()),
    };
  }

  Future<void> _fetchModels() async {
    final l10n = AppLocalizations.of(context);
    final name = _name.text.trim();
    final base = _baseUrl.text.trim();
    final model = _model.text.trim();
    if (name.isEmpty || base.isEmpty) {
      setState(() => _error = l10n.miningRequired);
      return;
    }
    setState(() => _error = null);
    final key = _key.text.trim();
    try {
      // Fetching models must never persist anything: build a transient profile
      // so cancelling the dialog (or the model picker) cannot leave an orphan.
      // The profile is only written by [_save].
      final profile = AiProfile(
        id: widget.profile?.id ?? 'draft',
        name: name,
        provider: _provider,
        baseUrl: base,
        model: model.isEmpty ? '(not selected)' : model,
        keyRef: widget.profile?.keyRef,
        params: _params(),
        enabled: widget.profile?.enabled ?? true,
        createdAt: widget.profile?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final models = await ref
          .read(aiClientProvider)
          .fetchModels(profile, keyOverride: key.isEmpty ? null : key);
      if (!mounted) {
        return;
      }
      if (models.isEmpty) {
        _message(l10n.aiNoModels);
        return;
      }
      final selected = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(l10n.aiModels),
          children: [
            for (final item in models)
              SimpleDialogOption(
                onPressed: () => Navigator.of(context).pop(item),
                child: Text(item),
              ),
          ],
        ),
      );
      if (selected != null) {
        setState(() => _model.text = selected);
      }
    } on AiFailure catch (error) {
      if (mounted) {
        setState(() => _error = '${l10n.aiConnectionFailed}: ${error.message}');
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() => _error = '$error');
      }
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final profile = await ref
          .read(aiProfileRepositoryProvider)
          .save(
            id: widget.profile?.id,
            name: _name.text,
            provider: _provider,
            baseUrl: _baseUrl.text,
            model: _model.text,
            params: _params(),
          );
      final key = _key.text.trim();
      if (key.isNotEmpty) {
        await ref.read(aiProfileRepositoryProvider).saveKey(profile, key);
      }
      if (mounted) {
        Navigator.of(context).pop(profile);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = '$error';
        });
      }
    }
  }

  void _message(String message) {
    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 800),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.profile == null ? l10n.aiAddProfile : l10n.aiEditProfile,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _name,
                decoration: InputDecoration(
                  labelText: l10n.aiProfileName,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<AiProvider>(
                initialValue: _provider,
                decoration: InputDecoration(
                  labelText: l10n.aiProvider,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final provider in AiProvider.values)
                    DropdownMenuItem(
                      value: provider,
                      child: Text(provider.label),
                    ),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    _provider = value;
                    if (_baseUrl.text.isEmpty ||
                        AiProvider.values.any(
                          (provider) =>
                              provider.defaultBaseUrl == _baseUrl.text,
                        )) {
                      _baseUrl.text = value.defaultBaseUrl;
                    }
                  });
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _baseUrl,
                decoration: InputDecoration(
                  labelText: l10n.aiBaseUrl,
                  helperText: _provider == AiProvider.ollama
                      ? l10n.aiLocalHint
                      : null,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _model,
                      decoration: InputDecoration(
                        labelText: l10n.aiModel,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: _fetchModels,
                    tooltip: l10n.aiFetchModels,
                    icon: const Icon(Icons.cloud_download_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _key,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: l10n.aiApiKey,
                  helperText: l10n.aiApiKeyHint,
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: l10n.aiApiKey,
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure ? Icons.visibility : Icons.visibility_off,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<AiCostPreset>(
                initialValue: _preset,
                decoration: InputDecoration(
                  labelText: l10n.aiCostPreset,
                  helperText: _preset.description,
                  helperMaxLines: 2,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  for (final preset in AiCostPreset.values)
                    DropdownMenuItem(value: preset, child: Text(preset.label)),
                ],
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }
                  setState(() {
                    _preset = value;
                    _temperature = value.temperature;
                    _maxTokens = value.maxTokens;
                    _maxTokensController.text = '$_maxTokens';
                  });
                },
              ),
              const SizedBox(height: 12),
              Text(
                '${l10n.aiTemperature}: ${_temperature.toStringAsFixed(1)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Slider(
                min: 0,
                max: 1.5,
                divisions: 15,
                value: _temperature,
                onChanged: (value) => setState(() => _temperature = value),
              ),
              DropdownButtonFormField<String>(
                initialValue: _reasoningEffort,
                decoration: InputDecoration(
                  labelText: l10n.aiThinkingEffort,
                  helperText: l10n.aiThinkingEffortHint,
                  helperMaxLines: 3,
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(
                    value: '',
                    child: Text(l10n.aiThinkingDefault),
                  ),
                  DropdownMenuItem(
                    value: 'none',
                    child: Text(l10n.aiThinkingNone),
                  ),
                  DropdownMenuItem(
                    value: 'low',
                    child: Text(l10n.aiThinkingLow),
                  ),
                  DropdownMenuItem(
                    value: 'medium',
                    child: Text(l10n.aiThinkingMedium),
                  ),
                  DropdownMenuItem(
                    value: 'high',
                    child: Text(l10n.aiThinkingHigh),
                  ),
                  DropdownMenuItem(
                    value: 'max',
                    child: Text(l10n.aiThinkingMax),
                  ),
                ],
                onChanged: (value) =>
                    setState(() => _reasoningEffort = value ?? ''),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _maxTokensController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.aiMaxTokens,
                        helperText: l10n.aiMaxTokensHint,
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (value) =>
                          _maxTokens = int.tryParse(value) ?? _maxTokens,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _requestTimeout,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: l10n.aiRequestTimeout,
                        helperText: l10n.aiRequestTimeoutHint,
                        helperMaxLines: 2,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _customInstruction,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l10n.aiCustomInstruction,
                  helperText: l10n.aiCustomInstructionHint,
                  helperMaxLines: 2,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _promptCost,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.aiPromptCost,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _completionCost,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: l10n.aiCompletionCost,
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                l10n.aiPricingHint,
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: colors.textFaint),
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
                    onPressed: _saving ? null : _save,
                    child: Text(l10n.commonSave),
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

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({
    required this.profile,
    required this.active,
    required this.hasKey,
    required this.l10n,
    required this.onActivate,
    required this.onEdit,
    required this.onFetch,
    required this.onDelete,
  });

  final AiProfile profile;
  final bool active;
  final bool hasKey;
  final AppLocalizations l10n;
  final VoidCallback onActivate;
  final VoidCallback onEdit;
  final VoidCallback onFetch;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(
          color: active ? colors.primary.withValues(alpha: 0.5) : colors.border,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: (active ? colors.primary : colors.textMuted).withValues(
                alpha: 0.14,
              ),
              borderRadius: BorderRadius.circular(AndilloRadii.md),
            ),
            child: Icon(
              Icons.auto_awesome,
              color: active ? colors.primary : colors.textMuted,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(profile.name, style: theme.textTheme.titleSmall),
                    if (active) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(
                            AndilloRadii.pill,
                          ),
                        ),
                        child: Text(
                          l10n.aiActive,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                Text(
                  '${profile.provider.label} · ${profile.model}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.textMuted,
                  ),
                ),
                Text(
                  profile.baseUrl,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.textFaint,
                  ),
                ),
                if (profile.requiresKey && !hasKey)
                  Text(
                    l10n.aiNoKey,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colors.coral,
                    ),
                  ),
              ],
            ),
          ),
          if (!active)
            TextButton(onPressed: onActivate, child: Text(l10n.aiSetActive)),
          IconButton(
            onPressed: onFetch,
            tooltip: l10n.aiFetchModels,
            icon: const Icon(Icons.cloud_download_outlined),
          ),
          IconButton(
            onPressed: onEdit,
            tooltip: l10n.aiEditProfile,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            onPressed: onDelete,
            tooltip: l10n.aiDeleteProfile,
            icon: const Icon(Icons.delete_outline),
            color: colors.coral,
          ),
        ],
      ),
    );
  }
}

class _PromptPresetPanel extends ConsumerStatefulWidget {
  const _PromptPresetPanel({required this.l10n});

  final AppLocalizations l10n;

  @override
  ConsumerState<_PromptPresetPanel> createState() => _PromptPresetPanelState();
}

class _PromptPresetPanelState extends ConsumerState<_PromptPresetPanel> {
  List<AiPromptPreset> _presets = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final presets = await ref.read(aiPromptPresetRepositoryProvider).list();
    if (mounted) {
      setState(() => _presets = presets);
    }
  }

  Future<void> _add() async {
    final l10n = widget.l10n;
    final name = TextEditingController();
    final instruction = TextEditingController();
    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.aiPromptPresetAdd),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.aiPromptPresetName,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: instruction,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.aiPromptPresetInstruction,
                border: const OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (saved == true) {
      await ref
          .read(aiPromptPresetRepositoryProvider)
          .save(name: name.text, instruction: instruction.text);
      await _load();
    }
    name.dispose();
    instruction.dispose();
  }

  Future<void> _delete(AiPromptPreset preset) async {
    await ref.read(aiPromptPresetRepositoryProvider).delete(preset.id);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.l10n;
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.tune, size: 18, color: colors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.aiPromptPresets,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              TextButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add, size: 16),
                label: Text(l10n.aiPromptPresetAdd),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final preset in _presets)
                InputChip(
                  label: Text(preset.name),
                  avatar: preset.id.startsWith('builtin-')
                      ? Icon(
                          Icons.lock_outline,
                          size: 14,
                          color: colors.textFaint,
                        )
                      : null,
                  onDeleted: preset.id.startsWith('builtin-')
                      ? null
                      : () => _delete(preset),
                  tooltip: preset.instruction,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyProfiles extends StatelessWidget {
  const _EmptyProfiles({
    required this.text,
    required this.onAdd,
    required this.l10n,
  });

  final String text;
  final VoidCallback onAdd;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AndilloRadii.lg),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        children: [
          Icon(Icons.auto_awesome_outlined, size: 44, color: colors.primary),
          const SizedBox(height: 10),
          Text(text),
          const SizedBox(height: 12),
          FilledButton(onPressed: onAdd, child: Text(l10n.aiAddProfile)),
        ],
      ),
    );
  }
}
