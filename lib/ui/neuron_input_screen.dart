import 'package:material_ui/material_ui.dart';

import '../domain/neuron.dart';
import '../presentation/neuron.dart';
import '../presentation/numbers.dart';
import 'neuron_result_screen.dart';

class NeuronInputScreen extends StatefulWidget {
  const NeuronInputScreen({super.key});

  @override
  State<NeuronInputScreen> createState() => _NeuronInputScreenState();
}

class _NeuronInputScreenState extends State<NeuronInputScreen> {
  final _form = GlobalKey<FormState>();
  final _inputs = List.generate(
    NeuronInput.maxInputs,
    (_) => TextEditingController(),
  );
  final _weights = List.generate(
    NeuronInput.maxInputs,
    (_) => TextEditingController(),
  );
  final _bias = TextEditingController();
  int _count = 2;
  Activation _activation = Activation.sigmoid;
  String? _error;

  @override
  void dispose() {
    for (final controller in [..._inputs, ..._weights, _bias]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _loadExample() {
    FocusScope.of(context).unfocus();
    _form.currentState!.reset();
    final sample = NeuronInput.example;
    for (var i = 0; i < NeuronInput.maxInputs; i++) {
      _inputs[i].text = i < sample.x.length ? displayNumber(sample.x[i]) : '';
      _weights[i].text = i < sample.w.length ? displayNumber(sample.w[i]) : '';
    }
    _bias.text = displayNumber(sample.bias);
    setState(() {
      _error = null;
      _count = sample.x.length;
      _activation = sample.activation;
    });
  }

  void _calculate() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_form.currentState!.validate()) return;
    double read(TextEditingController controller) =>
        double.parse(controller.text.trim());
    try {
      final input = NeuronInput(
        _inputs.take(_count).map(read).toList(),
        _weights.take(_count).map(read).toList(),
        read(_bias),
        _activation,
      );
      final result = NeuronResult(input);
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => NeuronResultScreen(result: result),
        ),
      );
    } on ArgumentError catch (error) {
      setState(() => _error = error.message.toString());
    }
  }

  Widget _field(TextEditingController controller, String label) =>
      TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        textInputAction: controller == _bias
            ? TextInputAction.done
            : TextInputAction.next,
        decoration: InputDecoration(labelText: label, errorMaxLines: 2),
        validator: validateNumber,
        autovalidateMode: AutovalidateMode.onUserInteraction,
      );

  @override
  Widget build(BuildContext context) {
    final heading = Theme.of(context).textTheme.titleMedium
        ?.copyWith(fontWeight: FontWeight.bold);
    return Scaffold(
      appBar: AppBar(title: const Text('ニューロン')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _form,
              onChanged: () {
                if (_error != null) setState(() => _error = null);
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('入力と重み', style: heading),
                        TextButton.icon(
                          onPressed: _loadExample,
                          icon: const Icon(Icons.refresh),
                          label: const Text('例を読み込む'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<int>(
                      segments: [
                        for (var n = 1; n <= NeuronInput.maxInputs; n++)
                          ButtonSegment(value: n, label: Text('$n組')),
                      ],
                      showSelectedIcon: false,
                      selected: {_count},
                      onSelectionChanged: (selection) => setState(() {
                        _count = selection.single;
                        _error = null;
                      }),
                    ),
                    for (var i = 0; i < _count; i++)
                      Padding(
                        padding: const EdgeInsets.only(top: 18),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _field(_inputs[i], '入力 x${i + 1}')),
                            const SizedBox(width: 14),
                            Expanded(
                              child: _field(_weights[i], '重み w${i + 1}'),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 18),
                    _field(_bias, 'バイアス b'),
                    const SizedBox(height: 24),
                    Text('活性化関数', style: heading),
                    const SizedBox(height: 10),
                    SegmentedButton<Activation>(
                      segments: [
                        for (final function in Activation.values)
                          ButtonSegment(
                            value: function,
                            label: Text(function.label),
                          ),
                      ],
                      showSelectedIcon: false,
                      selected: {_activation},
                      onSelectionChanged: (selection) =>
                          setState(() => _activation = selection.single),
                    ),
                    if (_error != null)
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: _calculate,
                      child: const Text('計算する'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
