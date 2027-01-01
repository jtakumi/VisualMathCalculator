import 'package:material_ui/material_ui.dart';

import 'ui/home_screen.dart';

void main() => runApp(const VisualMathCalculatorApp());

class VisualMathCalculatorApp extends StatelessWidget {
  const VisualMathCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xff4137dc);
    const surface = Color(0xfff5f6fc);
    return MaterialApp(
      title: 'Visual Math Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: primary).copyWith(
          primary: primary,
          surface: surface,
          onSurface: const Color(0xff181938),
        ),
        scaffoldBackgroundColor: surface,
        appBarTheme: const AppBarThemeData(
          centerTitle: true,
          backgroundColor: surface,
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        inputDecorationTheme: const InputDecorationThemeData(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
