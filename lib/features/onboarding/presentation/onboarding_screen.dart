import 'dart:async';
import 'dart:io';

import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/core/dictionary/dictionary_repository.dart';
import 'package:andillo/core/dictionary/dictionary_service.dart';
import 'package:andillo/core/dictionary/models.dart';
import 'package:andillo/core/dictionary/yomitan_importer.dart';
import 'package:andillo/core/settings/settings_repository.dart';
import 'package:andillo/features/ai/data/ai_profile_repository.dart';
import 'package:andillo/features/ai/domain/ai_models.dart';
import 'package:andillo/features/library/data/library_import.dart';
import 'package:andillo/features/library/data/library_repository.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:andillo/features/library/presentation/add_show_dialog.dart';
import 'package:andillo/features/library/presentation/import_folder_dialog.dart';
import 'package:andillo/features/onboarding/data/onboarding_repository.dart';
import 'package:andillo/features/onboarding/domain/onboarding_state.dart';
import 'package:andillo/shared/background/banner_backdrop.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  OnboardingStep _step = OnboardingStep.welcome;
  var _loading = true;
  var _importing = false;
  String? _error;
  List<DictionarySource>? _sources;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_load()));
  }

  Future<void> _load() async {
    final repository = ref.read(onboardingRepositoryProvider);
    final progress = await repository.load();
    if (!mounted) {
      return;
    }
    setState(() {
      _step = progress.step;
      _loading = false;
    });
    if (_step == OnboardingStep.dictionary) {
      await _loadSources();
    }
  }

  Future<void> _loadSources() async {
    final sources = await ref.read(dictionaryRepositoryProvider).getSources();
    if (mounted) {
      setState(() => _sources = sources);
    }
  }

  Future<void> _persistStep(OnboardingStep step) async {
    setState(() => _step = step);
    await ref.read(onboardingRepositoryProvider).saveStep(step);
    if (step == OnboardingStep.dictionary && _sources == null) {
      await _loadSources();
    }
  }

  Future<void> _next() async {
    if (_step == OnboardingStep.ready) {
      await _finish();
      return;
    }
    await _persistStep(_step.next);
  }

  Future<void> _previous() async {
    if (_step == OnboardingStep.welcome) {
      return;
    }
    await _persistStep(_step.previous);
  }

  Future<void> _finish() async {
    await ref.read(onboardingRepositoryProvider).markCompleted();
    if (mounted) {
      context.go('/');
    }
  }

  Future<void> _skipSetup() async {
    await ref.read(onboardingRepositoryProvider).markDismissed();
    if (mounted) {
      context.go('/');
    }
  }

  Future<void> _importDictionary() async {
    const typeGroup = XTypeGroup(
      label: 'Yomitan dictionary',
      extensions: ['zip'],
    );
    final file = await openFile(acceptedTypeGroups: [typeGroup]);
    if (file == null || !mounted) {
      return;
    }
    setState(() {
      _importing = true;
      _error = null;
    });
    try {
      final databasePath = ref.read(databaseFilePathProvider);
      if (databasePath == null) {
        await YomitanImporter(ref.read(appDatabaseProvider))
            .importZip(File(file.path));
      } else {
        await YomitanImporter.importInBackground(
          databasePath: databasePath,
          zipPath: file.path,
        );
      }
      final service = await ref.read(dictionaryServiceProvider.future);
      await service.refresh();
      await ref.read(onboardingRepositoryProvider).markDictionaryDone();
      await _loadSources();
      if (mounted) {
        setState(() => _importing = false);
      }
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _importing = false;
          _error = '$error';
        });
      }
    }
  }

  Future<void> _addShow() async {
    final show = await showDialog<Show>(
      context: context,
      builder: (context) => const AddShowDialog(),
    );
    if (show != null) {
      await ref.read(onboardingRepositoryProvider).markLibraryDone();
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _importFolder() async {
    final result = await showDialog<ImportResult>(
      context: context,
      builder: (context) => const ImportFolderDialog(),
    );
    if (result != null) {
      await ref.read(onboardingRepositoryProvider).markLibraryDone();
      if (mounted) {
        setState(() {});
      }
    }
  }

  Future<void> _configureAi() async {
    await context.push('/settings/ai');
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);

    return BannerScaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              color: colors.primary,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                l10n.onboardingTitle,
                                style: theme.textTheme.titleLarge,
                              ),
                            ),
                            const Spacer(),
                            TextButton(
                              onPressed: _skipSetup,
                              child: Text(l10n.onboardingSkipSetup),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        _StepIndicator(step: _step, l10n: l10n),
                        const SizedBox(height: 18),
                        Expanded(
                          child: SingleChildScrollView(
                            child: _stepContent(l10n, colors, theme),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            OutlinedButton(
                              onPressed: _step == OnboardingStep.welcome
                                  ? null
                                  : _previous,
                              child: Text(l10n.onboardingBack),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Wrap(
                                alignment: WrapAlignment.end,
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  TextButton(
                                    onPressed: _next,
                                    child: Text(l10n.onboardingSkipStep),
                                  ),
                                  FilledButton(
                                    onPressed: _next,
                                    child: Text(
                                      _step == OnboardingStep.ready
                                          ? l10n.onboardingFinish
                                          : l10n.onboardingNext,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _stepContent(
    AppLocalizations l10n,
    AndilloColors colors,
    ThemeData theme,
  ) {
    return switch (_step) {
      OnboardingStep.welcome => _card(
        children: [
          _StepHero(
            icon: Icons.waving_hand_outlined,
            title: l10n.onboardingWelcomeTitle,
            body: l10n.onboardingWelcomeBody,
          ),
          const SizedBox(height: 20),
          Text(l10n.onboardingLoopTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _LoopTile(
                icon: Icons.play_circle_outline,
                label: l10n.onboardingLoopWatch,
                color: colors.primary,
              ),
              _LoopTile(
                icon: Icons.ads_click_outlined,
                label: l10n.onboardingLoopHover,
                color: colors.sky,
              ),
              _LoopTile(
                icon: Icons.add_circle_outline,
                label: l10n.onboardingLoopMine,
                color: colors.amber,
              ),
              _LoopTile(
                icon: Icons.refresh_outlined,
                label: l10n.onboardingLoopReview,
                color: colors.secondary,
              ),
            ],
          ),
        ],
      ),
      OnboardingStep.language => _card(
        children: [
          _StepHero(
            icon: Icons.language,
            title: l10n.onboardingLanguageTitle,
            body: l10n.onboardingLanguageBody,
          ),
          const SizedBox(height: 20),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
              ButtonSegment(value: 'pl', label: Text(l10n.languagePolish)),
            ],
            selected: {ref.watch(localeProvider)?.languageCode ?? 'en'},
            onSelectionChanged: (value) =>
                ref.read(localeProvider.notifier).locale = Locale(value.first),
          ),
        ],
      ),
      OnboardingStep.dictionary => _card(
        children: [
          _StepHero(
            icon: Icons.translate_outlined,
            title: l10n.onboardingDictionaryTitle,
            body: l10n.onboardingDictionaryBody,
          ),
          const SizedBox(height: 16),
          _OptionalBadge(label: l10n.onboardingOptional),
          const SizedBox(height: 16),
          if (_sources == null)
            const LinearProgressIndicator(minHeight: 2)
          else
            Text(
              l10n.onboardingDictionarySources(_sources!.length),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.textMuted,
              ),
            ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _importing ? null : _importDictionary,
                icon: _importing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.upload_file, size: 18),
                label: Text(l10n.onboardingDictionaryImport),
              ),
              OutlinedButton(
                onPressed: () => context.push('/dictionary'),
                child: Text(l10n.onboardingOpenDictionary),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: TextStyle(color: colors.coral)),
          ],
        ],
      ),
      OnboardingStep.library => _card(
        children: [
          _StepHero(
            icon: Icons.video_library_outlined,
            title: l10n.onboardingLibraryTitle,
            body: l10n.onboardingLibraryBody,
          ),
          const SizedBox(height: 16),
          _OptionalBadge(label: l10n.onboardingOptional),
          const SizedBox(height: 16),
          FutureBuilder<List<Show>>(
            future: ref.read(libraryRepositoryProvider).getShows(),
            builder: (context, snapshot) {
              final count = snapshot.data?.length;
              return Text(
                count == null
                    ? l10n.onboardingLoading
                    : l10n.onboardingLibraryShows(count),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _importFolder,
                icon: const Icon(Icons.folder_open_outlined, size: 18),
                label: Text(l10n.onboardingLibraryImportFolder),
              ),
              OutlinedButton.icon(
                onPressed: _addShow,
                icon: const Icon(Icons.add, size: 18),
                label: Text(l10n.onboardingLibraryAddShow),
              ),
            ],
          ),
        ],
      ),
      OnboardingStep.ai => _card(
        children: [
          _StepHero(
            icon: Icons.auto_awesome_outlined,
            title: l10n.onboardingAiTitle,
            body: l10n.onboardingAiBody,
          ),
          const SizedBox(height: 16),
          _OptionalBadge(label: l10n.onboardingOptional),
          const SizedBox(height: 16),
          FutureBuilder<AiProfile?>(
            future: ref.read(aiProfileRepositoryProvider).activeProfile(),
            builder: (context, snapshot) {
              final profile = snapshot.data;
              return Text(
                profile == null
                    ? l10n.onboardingAiNotConfigured
                    : l10n.onboardingAiConfigured(profile.name),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: profile == null ? colors.textMuted : colors.primary,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                onPressed: _configureAi,
                icon: const Icon(Icons.settings_outlined, size: 18),
                label: Text(l10n.onboardingAiConfigure),
              ),
              OutlinedButton(
                onPressed: () => context.push('/settings/ai'),
                child: Text(l10n.aiSettings),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            l10n.aiPrivacy,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textFaint),
          ),
        ],
      ),
      OnboardingStep.ready => _card(
        children: [
          _StepHero(
            icon: Icons.check_circle_outline,
            title: l10n.onboardingReadyTitle,
            body: l10n.onboardingReadyBody,
          ),
          const SizedBox(height: 20),
          Text(l10n.onboardingReadyData, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          _DataRow(
            icon: Icons.storage_outlined,
            label: l10n.onboardingDataFolder,
            value: _dataFolder(),
          ),
          _DataRow(
            icon: Icons.archive_outlined,
            label: l10n.onboardingBackupsFolder,
            value: _backupsFolder(),
          ),
          _DataRow(
            icon: Icons.settings_outlined,
            label: l10n.navSettings,
            value: l10n.onboardingSettingsHint,
          ),
          const SizedBox(height: 14),
          Text(
            l10n.onboardingReadyDataHint,
            style: theme.textTheme.bodySmall?.copyWith(color: colors.textMuted),
          ),
        ],
      ),
    };
  }

  Widget _card({required List<Widget> children}) {
    final colors = context.andillo;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: colors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AndilloRadii.xl),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  String _dataFolder() {
    final databasePath = ref.read(databaseFilePathProvider);
    return databasePath == null ? '—' : p.dirname(databasePath);
  }

  String _backupsFolder() {
    final databasePath = ref.read(databaseFilePathProvider);
    return databasePath == null
        ? '—'
        : p.join(p.dirname(databasePath), 'backups');
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step, required this.l10n});

  final OnboardingStep step;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.onboardingStepOf(
            step.stepIndex + 1,
            OnboardingStep.values.length,
          ),
          style: theme.textTheme.labelMedium?.copyWith(color: colors.textFaint),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final value in OnboardingStep.values) ...[
              Expanded(
                child: AnimatedContainer(
                  duration: context.andilloReducedMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 200),
                  height: 5,
                  decoration: BoxDecoration(
                    color: value.stepIndex <= step.stepIndex
                        ? colors.primary
                        : colors.surfaceAlt,
                    borderRadius: BorderRadius.circular(AndilloRadii.pill),
                  ),
                ),
              ),
              if (value != OnboardingStep.values.last) const SizedBox(width: 6),
            ],
          ],
        ),
      ],
    );
  }
}

class _StepHero extends StatelessWidget {
  const _StepHero({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.primary.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(AndilloRadii.md),
          ),
          child: Icon(icon, color: colors.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                body,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.textMuted,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoopTile extends StatelessWidget {
  const _LoopTile({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 190,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AndilloRadii.md),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}

class _OptionalBadge extends StatelessWidget {
  const _OptionalBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colors.surfaceAlt,
        borderRadius: BorderRadius.circular(AndilloRadii.pill),
        border: Border.all(color: colors.border),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: colors.textMuted),
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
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
          Icon(icon, size: 18, color: colors.primary),
          const SizedBox(width: 10),
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textFaint,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
