import 'package:material_ui/material_ui.dart';

void main() => runApp(const VisualMathCalculatorApp());

class VisualMathCalculatorApp extends StatelessWidget {
  const VisualMathCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Visual Math Calculator',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.functions, size: 64),
                SizedBox(height: 16),
                Text('数式が見える計算アプリ', style: TextStyle(fontSize: 24)),
                SizedBox(height: 8),
                Text('計算機能は開発中です'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
