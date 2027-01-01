import 'package:flutter_math_fork/flutter_math.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/calculator.dart';
import '../presentation/numbers.dart';

class Formula extends StatelessWidget {
  const Formula(this.tex, {super.key});

  final String tex;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Math.tex(
        tex,
        textStyle: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 19,
        ),
      ),
    );
  }
}

class CalcStepView extends StatelessWidget {
  const CalcStepView(this.step, {super.key});

  final CalcStep step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              step.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            for (final (label, tex) in [
              ('式', step.formula),
              ('代入', step.substituted),
              ('結果', matrixTex(step.result)),
            ])
              Row(
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Formula(tex)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
