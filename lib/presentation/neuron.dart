import '../domain/calculator.dart';
import '../domain/neuron.dart';
import 'numbers.dart';

class NeuronResult {
  NeuronResult(this.input)
    : steps = const NeuronCalculator(format: numberTex).calculate(input);

  final NeuronInput input;
  final List<CalcStep> steps;
  double get z => steps[1].result.values.single;
  double get y => steps.last.result.values.single;
}
