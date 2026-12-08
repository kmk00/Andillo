import 'package:andillo/app/l10n/generated/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Consistent escape hatch back to the main menu for top-level screens.
class HomeButton extends StatelessWidget {
  const HomeButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: AppLocalizations.of(context).navHome,
      onPressed: () => context.go('/'),
      icon: const Icon(Icons.home_outlined),
    );
  }
}
