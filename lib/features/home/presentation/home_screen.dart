import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:andillo/app/locale_provider.dart';
import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.andillo;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AndilloSpacing.xl,
            AndilloSpacing.lg,
            AndilloSpacing.xl,
            AndilloSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    l10n.appTitle,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: colors.sakura,
                    ),
                  ),
                  const SizedBox(width: AndilloSpacing.md),
                  Expanded(
                    child: Text(
                      l10n.appTagline,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.sakura.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AndilloRadii.pill),
                      border: Border.all(
                        color: colors.sakura.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      '日本語',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontFamily: 'NotoSansJP',
                        color: colors.sakuraSoft,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: AndilloSpacing.sm),
                  _LanguageToggle(
                    selected: locale,
                    onChanged: (next) {
                      ref.read(localeProvider.notifier).locale = next;
                    },
                  ),
                ],
              ),
              const SizedBox(height: AndilloSpacing.xl),
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 980),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final compact = constraints.maxWidth < 760;
                        final cards = [
                          _ActionCard(
                            title: l10n.homeImmerseTitle,
                            subtitle: l10n.homeImmerseSubtitle,
                            icon: Icons.play_circle_outline,
                            accent: colors.sakura,
                            onTap: () => context.push('/library'),
                          ),
                          _ActionCard(
                            title: l10n.homeStudyTitle,
                            subtitle: l10n.homeStudySubtitle,
                            icon: Icons.style_outlined,
                            accent: colors.lavender,
                            footer:
                                '${l10n.homeDueLabel(0)} · '
                                '${l10n.homeNewLabel(0)}',
                            onTap: () => context.push('/decks'),
                          ),
                        ];

                        if (compact) {
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(height: 180, child: cards[0]),
                              const SizedBox(height: AndilloSpacing.md),
                              SizedBox(height: 180, child: cards[1]),
                            ],
                          );
                        }

                        return SizedBox(
                          height: 230,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(child: cards[0]),
                              const SizedBox(width: AndilloSpacing.lg),
                              Expanded(child: cards[1]),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AndilloSpacing.md),
              Text(
                l10n.homeFooter,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.textFaint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatefulWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.footer,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
  final String? footer;

  @override
  State<_ActionCard> createState() => _ActionCardState();
}

class _ActionCardState extends State<_ActionCard> {
  var _hovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AndilloRadii.xl);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.surfaceHi, colors.surface],
          ),
          borderRadius: radius,
          border: Border.all(
            color: _hovered
                ? widget.accent.withValues(alpha: 0.75)
                : colors.border,
            width: _hovered ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.accent.withValues(alpha: _hovered ? 0.18 : 0.05),
              blurRadius: _hovered ? 28 : 16,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(AndilloSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: widget.accent.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.accent.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Icon(widget.icon, color: widget.accent, size: 22),
                  ),
                  const Spacer(),
                  Text(
                    widget.title,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: colors.text,
                    ),
                  ),
                  const SizedBox(height: AndilloSpacing.xs),
                  Text(
                    widget.subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.textMuted,
                    ),
                  ),
                  if (widget.footer != null) ...[
                    const SizedBox(height: AndilloSpacing.sm),
                    Text(
                      widget.footer!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: widget.accent,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle({required this.selected, required this.onChanged});

  final Locale selected;
  final ValueChanged<Locale> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;

    return Semantics(
      container: true,
      label: AppLocalizations.of(context).homeLanguageLabel,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(AndilloRadii.pill),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LanguageButton(
              label: 'EN',
              selected: selected.languageCode == 'en',
              onTap: () => onChanged(const Locale('en')),
            ),
            _LanguageButton(
              label: 'PL',
              selected: selected.languageCode == 'pl',
              onTap: () => onChanged(const Locale('pl')),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(AndilloRadii.pill);

    return Material(
      color: selected
          ? colors.sakura.withValues(alpha: 0.16)
          : Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AndilloSpacing.md,
            vertical: AndilloSpacing.xs,
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: selected ? colors.sakura : colors.textMuted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
