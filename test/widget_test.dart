import 'dart:io';

import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_math_calculator/main.dart';
import 'package:visual_math_calculator/ui/calc_step_view.dart';
import 'package:visual_math_calculator/ui/neuron_diagram.dart';

Future<void> tapText(WidgetTester tester, String text) async {
  final target = find.text(text);
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> openInput(WidgetTester tester) async {
  await tester.pumpWidget(const VisualMathCalculatorApp());
  expect(find.text('数式が見える計算アプリ'), findsOneWidget);
  await tapText(tester, '入力へ進む');
}

void expectValidTex(WidgetTester tester) {
  final equations = tester.widgetList<Math>(find.byType(Math));
  expect(equations, isNotEmpty);
  for (final equation in equations) {
    expect(equation.parseError, isNull);
  }
}

void main() {
  testWidgets(
    'sample and all result tabs work offline and preserve inputs on return',
    (tester) async {
      final previousOverrides = HttpOverrides.current;
      HttpOverrides.global = _Offline();
      addTearDown(() => HttpOverrides.global = previousOverrides);
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await openInput(tester);
      await tapText(tester, '例を読み込む');
      await tapText(tester, '計算する');
      expect(find.text('y = 0.5250'), findsOneWidget);
      expectValidTex(tester);
      await tapText(tester, '途中計算');
      expect(find.byType(CalcStepView), findsWidgets);
      await tester.scrollUntilVisible(
        find.text('活性化（シグモイド）'),
        180,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      expectValidTex(tester);
      await tapText(tester, '図');
      expect(find.byType(NeuronDiagram), findsOneWidget);
      expect(find.text('w1 = 0.5'), findsOneWidget);
      expect(find.text('w2 = -0.25'), findsOneWidget);
      expect(find.text('z = 0.1'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('-0.25'), findsOneWidget);
      await tapText(tester, 'tanh');
      await tapText(tester, '計算する');
      expect(find.text('y = 0.0997'), findsOneWidget);
      expectValidTex(tester);
    },
  );

  testWidgets('invalid fields and overflow are recoverable', (tester) async {
    await openInput(tester);
    await tapText(tester, '1組');
    await tapText(tester, '計算する');
    expect(find.text('入力してください'), findsNWidgets(3));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'NaN');
    await tester.enterText(fields.at(1), '2');
    await tester.enterText(fields.last, '-1');
    await tapText(tester, '計算する');
    expect(find.text('数値を確認してください'), findsOneWidget);
    await tester.enterText(fields.first, '1e308');
    await tapText(tester, '計算する');
    expect(find.textContaining('範囲を超えました'), findsOneWidget);
    await tester.enterText(fields.first, '-2');
    await tapText(tester, 'ReLU');
    await tapText(tester, '計算する');
    expect(find.text('y = 0.0000'), findsOneWidget);
    expectValidTex(tester);
  });

  testWidgets('four inputs fit a small screen and long substitutions scroll', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await openInput(tester);
    await tapText(tester, '4組');
    final fields = find.byType(TextFormField);
    expect(fields, findsNWidgets(9));
    for (var i = 0; i < 9; i++) {
      await tester.enterText(fields.at(i), i.isEven ? '123.4567' : '0');
    }
    await tapText(tester, '計算する');
    await tapText(tester, '途中計算');
    expectValidTex(tester);
    final scrolls = tester.stateList<ScrollableState>(
      find.descendant(
        of: find.byType(CalcStepView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrolls.any((state) => state.position.maxScrollExtent > 0), isTrue);
    await tapText(tester, '図');
    expect(find.text('w4 = 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _Offline extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    throw StateError('Unexpected HTTP client during offline calculation');
  }
}
