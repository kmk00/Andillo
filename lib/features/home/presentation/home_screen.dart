import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Andillo',
              style: theme.textTheme.displayMedium?.copyWith(
                color: const Color(0xFFF4A6C0),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Immersion. Mining. SRS.',
              style: theme.textTheme.bodyLarge?.copyWith(
                color: const Color(0xFFB9AFC4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
