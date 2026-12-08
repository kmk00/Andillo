import 'package:andillo/features/home/presentation/home_screen.dart';
import 'package:material_ui/material_ui.dart';

class AndilloApp extends StatelessWidget {
  const AndilloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Andillo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF4A6C0),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF0B0910),
      ),
      home: const HomeScreen(),
    );
  }
}
