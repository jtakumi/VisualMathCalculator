import '../domain/calculator.dart';

String? validateNumber(String? input) {
  final text = input?.trim() ?? '';
  if (text.isEmpty) return '入力してください';
  if (double.tryParse(text)?.isFinite != true) return '数値を確認してください';
  return null;
}

String displayNumber(double value, {bool fixed = false}) {
  if (value.abs() >= 1e21) return value.toStringAsExponential(4);
  final rounded = value.toStringAsFixed(4);
  if (rounded == '-0.0000') return fixed ? '0.0000' : '0';
  return fixed ? rounded : rounded.replaceFirst(RegExp(r'\.?0+$'), '');
}

String numberTex(double value) {
  final parts = displayNumber(value).split('e');
  if (parts.length == 1) return parts.first;
  return '${parts.first} \\times 10^{${parts.last}}';
}

String matrixTex(Matrix matrix) {
  if (matrix.values.length == 1) return numberTex(matrix.values.single);
  final rows = List.generate(matrix.rows, (row) {
    final start = row * matrix.cols;
    return matrix.values
        .getRange(start, start + matrix.cols)
        .map(numberTex)
        .join(' & ');
  });
  return r'\begin{bmatrix}' + rows.join(r'\\') + r'\end{bmatrix}';
}
