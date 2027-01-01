import 'dart:math' as math;

import 'calculator.dart';

enum Activation {
  sigmoid('シグモイド'),
  relu('ReLU'),
  tanh('tanh');

  const Activation(this.label);
  final String label;

  double apply(double z) {
    switch (this) {
      case sigmoid:
        return 1 / (1 + math.exp(-z));
      case relu:
        return math.max(0.0, z);
      case tanh:
        // Keep the exponent non-positive and avoid cancellation near zero.
        if (z.abs() < 1e-8) return z;
        final e = math.exp(-2 * z.abs());
        return z.sign * (1 - e) / (1 + e);
    }
  }

  String expression(String argument) => switch (this) {
    sigmoid => 'y = \\frac{1}{1 + e^{-$argument}}',
    relu => 'y = \\max(0, $argument)',
    tanh => 'y = \\tanh($argument)',
  };
}

class NeuronInput {
  NeuronInput(
    List<double> inputs,
    List<double> weights,
    this.bias,
    this.activation,
  ) : x = List.unmodifiable(inputs),
      w = List.unmodifiable(weights) {
    if (x.isEmpty || x.length > maxInputs || x.length != w.length) {
      throw ArgumentError('入力と重みを同じ数で1〜4組指定してください');
    }
    if (![...x, ...w, bias].every((value) => value.isFinite)) {
      throw ArgumentError('有限の数値を入力してください');
    }
  }

  static const maxInputs = 4;
  static final example = NeuronInput(
    [1, 2],
    [0.5, -0.25],
    0.1,
    Activation.sigmoid,
  );

  final List<double> x;
  final List<double> w;
  final double bias;
  final Activation activation;
}

class NeuronCalculator implements Calculator<NeuronInput> {
  const NeuronCalculator({required this.format});

  final String Function(double) format;

  String _term(double value) =>
      value < 0 ? '(${format(value)})' : format(value);

  @override
  List<CalcStep> calculate(NeuronInput input) {
    final n = input.x.length;
    final products = List.generate(n, (i) => input.w[i] * input.x[i]);
    final sum = products.fold(0.0, (total, product) => total + product);
    final z = sum + input.bias;
    final factors = List.generate(
      n,
      (i) => '${_term(input.w[i])} \\times ${_term(input.x[i])}',
    );
    return [
      CalcStep(
        title: '入力と重みの積',
        formula: r'p_i = w_i \times x_i',
        substituted: 'p = (${factors.join(r",\; ")})',
        result: Matrix(1, n, products),
      ),
      CalcStep(
        title: '重み付き和',
        formula:
            r'z = \sum_{i=1}^{'
            '$n} w_i x_i + b',
        substituted: 'z = ${[...products, input.bias].map(_term).join(" + ")}',
        result: Matrix.scalar(z),
      ),
      CalcStep(
        title: '活性化（${input.activation.label}）',
        formula: input.activation.expression('z'),
        substituted: input.activation.expression(_term(z)),
        result: Matrix.scalar(input.activation.apply(z)),
      ),
    ];
  }
}
