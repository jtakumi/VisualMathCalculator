import 'package:flutter_test/flutter_test.dart';
import 'package:visual_math_calculator/domain/calculator.dart';
import 'package:visual_math_calculator/domain/neuron.dart';
import 'package:visual_math_calculator/presentation/neuron.dart';
import 'package:visual_math_calculator/presentation/numbers.dart';

void main() {
  test('sample preserves double precision through every step', () {
    final result = NeuronResult(NeuronInput.example);
    final products = result.steps.first.result;
    expect((products.rows, products.cols), (1, 2));
    expect(products.values, [0.5, -0.5]);
    expect(result.z, closeTo(0.1, 1e-15));
    expect(result.y, closeTo(0.52497918747894, 1e-14));
    expect(displayNumber(result.y, fixed: true), '0.5250');
    expect(result.steps[1].substituted, 'z = 0.5 + (-0.5) + 0.1');
    expect(result.steps.last.substituted, r'y = \frac{1}{1 + e^{-0.1}}');
  });

  test('rounds only for display and suppresses negative zero', () {
    final result = NeuronResult(
      NeuronInput([0.00004], [2], -0.00001, Activation.relu),
    );
    expect(result.y, closeTo(0.00007, 1e-15));
    expect(displayNumber(result.y), '0.0001');
    expect(displayNumber(-0.00001), '0');
    expect(displayNumber(10), '10');
    expect(
      matrixTex(Matrix(2, 2, [1, 2, 3, 4])),
      r'\begin{bmatrix}1 & 2\\3 & 4\end{bmatrix}',
    );
  });

  test('activations handle both signs, small values and saturation', () {
    expect(Activation.sigmoid.apply(-1000), 0);
    expect(Activation.sigmoid.apply(1000), 1);
    expect(Activation.relu.apply(-1), 0);
    expect(Activation.relu.apply(2), 2);
    expect(Activation.tanh.apply(-1), closeTo(-0.761594155955765, 1e-14));
    expect(Activation.tanh.apply(1e-15), closeTo(1e-15, 1e-24));
    expect(Activation.tanh.apply(1000), 1);
    expect(Activation.tanh.apply(-1000), -1);
  });

  test('rejects invalid fields, dimensions and overflow', () {
    for (final value in ['', ' ', 'hello', 'NaN', '-Infinity', '1e999']) {
      expect(validateNumber(value), isNotNull);
    }
    expect(validateNumber(' -0.5 '), isNull);
    for (final x in <List<double>>[
      [],
      [1, 2],
      [double.nan],
      [double.infinity],
    ]) {
      expect(
        () => NeuronInput(x, [1], 0, Activation.relu),
        throwsArgumentError,
      );
    }
    final oversized = List.filled(5, 1.0);
    expect(
      () => NeuronInput(oversized, oversized, 0, Activation.relu),
      throwsArgumentError,
    );
    expect(() => Matrix(2, 2, [1, 2]), throwsArgumentError);
    expect(
      () => NeuronResult(NeuronInput([1e308], [2], 0, Activation.relu)),
      throwsArgumentError,
    );
  });
}
