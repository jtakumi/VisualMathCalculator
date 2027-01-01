import 'package:material_ui/material_ui.dart';

import '../presentation/neuron.dart';
import '../presentation/numbers.dart';

const _positive = Color(0xff3436c7);
const _negative = Color(0xffb33716);
const _zero = Color(0xff676979);

Color _weightColor(double weight) {
  if (weight == 0) return _zero;
  return weight > 0 ? _positive : _negative;
}

class NeuronDiagram extends StatelessWidget {
  const NeuronDiagram({super.key, required this.result});

  final NeuronResult result;

  @override
  Widget build(BuildContext context) {
    final input = result.input;
    final count = input.x.length;
    final heading = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.bold);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('入力から出力へ', style: heading),
        const SizedBox(height: 16),
        SizedBox(
          height: count * 90.0 + 80,
          child: CustomPaint(
            painter: _Connections(input.w),
            child: Row(
              children: [
                Expanded(
                  flex: 4,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      for (var i = 0; i < count; i++)
                        _Node(
                          title: 'x${i + 1} = ${displayNumber(input.x[i])}',
                          value: 'w${i + 1} = ${displayNumber(input.w[i])}',
                          color: _weightColor(input.w[i]),
                        ),
                    ],
                  ),
                ),
                const Spacer(flex: 2),
                Expanded(
                  flex: 3,
                  child: _Node(
                    title: 'b = ${displayNumber(input.bias)}',
                    value: 'z = ${displayNumber(result.z)}',
                  ),
                ),
                const Spacer(),
                Expanded(
                  flex: 3,
                  child: _Node(
                    title: input.activation.label,
                    value: 'y = ${displayNumber(result.y, fixed: true)}',
                    color: _positive,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Wrap(
          spacing: 24,
          runSpacing: 8,
          children: [
            Text('＋ 正の重み', style: TextStyle(color: _positive)),
            Text('− 負の重み', style: TextStyle(color: _negative)),
            Text('0 ゼロ', style: TextStyle(color: _zero)),
          ],
        ),
        const SizedBox(height: 8),
        const Text('線が太いほど、重みの絶対値が大きくなります。'),
      ],
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({required this.title, required this.value, this.color = _zero});

  final String title;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(child: Text(title)),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(
              value,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _Connections extends CustomPainter {
  const _Connections(this.weights);

  final List<double> weights;

  @override
  void paint(Canvas canvas, Size size) {
    // Node centers follow the Row's 4:2:3:1:3 flex layout.
    final unit = size.width / 13;
    final sum = Offset(7.5 * unit, size.height / 2);
    final maxWeight = weights
        .map((w) => w.abs())
        .reduce((a, b) => a > b ? a : b);
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (final (i, weight) in weights.indexed) {
      final start = Offset(4 * unit, (i + 0.5) * size.height / weights.length);
      final strength = maxWeight == 0 ? 0.0 : weight.abs() / maxWeight;
      canvas.drawLine(
        start,
        Offset(6 * unit, sum.dy),
        paint
          ..color = _weightColor(weight)
          ..strokeWidth = 1 + 7 * strength,
      );
    }
    canvas.drawLine(
      sum,
      Offset(11.5 * unit, sum.dy),
      paint
        ..color = _zero
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_Connections oldDelegate) =>
      weights != oldDelegate.weights;
}
