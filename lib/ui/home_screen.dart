import 'package:flutter_math_fork/flutter_math.dart';
import 'package:material_ui/material_ui.dart';

import 'neuron_input_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    void openNeuron() => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const NeuronInputScreen()),
    );

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 36),
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.functions_rounded,
                      color: theme.colorScheme.primary,
                      size: 32,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '数式が見える計算アプリ',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                Text(
                  '計算を選ぶ',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xff25218a),
                        Color(0xff4737e3),
                        Color(0xff305bf2),
                      ],
                    ),
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(26),
                      onTap: openNeuron,
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Center(
                              child: SizedBox(
                                width: 240,
                                height: 152,
                                child: CustomPaint(painter: _NeuronPreview()),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'ニューロン',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 10),
                            FittedBox(
                              child: Math.tex(
                                r'y = f\left(\sum_i w_i x_i + b\right)',
                                textStyle: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 21,
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: theme.colorScheme.primary,
                                ),
                                onPressed: openNeuron,
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(child: Text('入力へ進む')),
                                    SizedBox(width: 12),
                                    Icon(Icons.arrow_forward_rounded),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const ListTile(
                  tileColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  leading: Icon(Icons.grid_on_rounded),
                  title: Text('Self-Attention'),
                  trailing: Text('準備中'),
                  enabled: false,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NeuronPreview extends CustomPainter {
  const _NeuronPreview();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(const Offset(18, 0));
    final output = Offset(size.width - 14, center.dy);
    final paint = Paint()..color = Colors.white;
    canvas.drawLine(center, output, paint..strokeWidth = 3);
    canvas.drawCircle(output, 11, paint);
    for (final (i, color) in const [
      Color(0xff76f7ec),
      Color(0xffffb79d),
      Colors.white,
    ].indexed) {
      final point = Offset(16, 18 + 58.0 * i);
      paint.color = color;
      canvas.drawLine(point, center, paint..strokeWidth = 5.0 - i * 1.5);
      canvas.drawCircle(point, 12, paint);
    }
    canvas.drawCircle(center, 35, paint..color = Colors.white24);
    canvas.drawCircle(center, 28, paint..color = Colors.white);
    final sigma = TextPainter(
      text: const TextSpan(
        text: 'Σ',
        style: TextStyle(
          fontSize: 31,
          fontWeight: FontWeight.bold,
          color: Color(0xff4137dc),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    sigma.paint(canvas, center - sigma.size.center(Offset.zero));
    sigma.dispose();
  }

  @override
  bool shouldRepaint(_NeuronPreview oldDelegate) => false;
}
