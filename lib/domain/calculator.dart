class Matrix {
  Matrix(this.rows, this.cols, List<double> values)
    : values = List.unmodifiable(values) {
    if (rows < 1 || cols < 1 || values.length != rows * cols) {
      throw ArgumentError('行列のサイズと要素数を確認してください');
    }
    if (values.any((value) => !value.isFinite)) {
      throw ArgumentError('計算結果が扱える数値の範囲を超えました');
    }
  }

  Matrix.scalar(double value) : this(1, 1, [value]);

  final int rows;
  final int cols;
  final List<double> values;
}

class CalcStep {
  const CalcStep({
    required this.title,
    required this.formula,
    required this.substituted,
    required this.result,
  });

  final String title;
  final String formula;
  final String substituted;
  final Matrix result;
}

abstract interface class Calculator<I> {
  List<CalcStep> calculate(I input);
}
