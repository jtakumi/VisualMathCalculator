import 'package:flutter_test/flutter_test.dart';
import 'package:visual_math_calculator/main.dart';

void main() {
  testWidgets('shows the application home screen', (tester) async {
    await tester.pumpWidget(const VisualMathCalculatorApp());
    expect(find.text('数式が見える計算アプリ'), findsOneWidget);
    expect(find.text('計算機能は開発中です'), findsOneWidget);
  });
}
