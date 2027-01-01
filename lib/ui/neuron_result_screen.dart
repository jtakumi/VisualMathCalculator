import 'package:material_ui/material_ui.dart';

import '../presentation/neuron.dart';
import '../presentation/numbers.dart';
import 'calc_step_view.dart';
import 'neuron_diagram.dart';

class NeuronResultScreen extends StatelessWidget {
  const NeuronResultScreen({super.key, required this.result});

  final NeuronResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(title: const Text('計算結果')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 20,
                    ),
                    child: FittedBox(
                      child: Text(
                        'y = ${displayNumber(result.y, fixed: true)}',
                        style: theme.textTheme.displaySmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                  const TabBar(
                    tabs: [
                      Tab(text: '式'),
                      Tab(text: '途中計算'),
                      Tab(text: '図'),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      children: [
                        _Overview(result: result),
                        ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            for (final step in result.steps) CalcStepView(step),
                          ],
                        ),
                        SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: NeuronDiagram(result: result),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.result});

  final NeuronResult result;

  @override
  Widget build(BuildContext context) {
    final input = result.input;
    final heading = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.bold);
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('ニューロンの式', style: heading),
        const SizedBox(height: 12),
        const Formula(r'y = f\left(\sum_{i=1}^n w_i x_i + b\right)'),
        const SizedBox(height: 24),
        Text('重み付き和', style: heading),
        Formula(result.steps[1].formula),
        Formula(result.steps[1].substituted),
        Formula('z = ${numberTex(result.z)}'),
        const SizedBox(height: 24),
        Text(input.activation.label, style: heading),
        Formula(result.steps.last.formula),
        Formula(result.steps.last.substituted),
      ],
    );
  }
}
