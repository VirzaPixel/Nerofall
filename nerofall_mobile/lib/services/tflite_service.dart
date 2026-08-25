import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/services.dart' show rootBundle;
import 'package:tflite_flutter/tflite_flutter.dart';

extension _Reshape on Float32List {
  List<dynamic> reshape(List<int> shape) {
    if (shape.isEmpty) return this;
    return _reshape(this, shape, 0);
  }

  List<dynamic> _reshape(Float32List flat, List<int> dims, int offset) {
    if (dims.length == 1) {
      return flat.sublist(offset, offset + dims[0]);
    }
    final result = <List<dynamic>>[];
    final innerSize = dims.skip(1).fold(1, (a, b) => a * b);
    for (int i = 0; i < dims[0]; i++) {
      result.add(_reshape(flat, dims.sublist(1), offset + i * innerSize));
    }
    return result;
  }
}

List<double> _softmax(List<double> logits) {
  final maxVal = logits.reduce((a, b) => a > b ? a : b);
  final exps = logits.map((x) => exp(x - maxVal)).toList();
  final sumExp = exps.fold(0.0, (a, b) => a + b);
  return exps.map((x) => x / sumExp).toList();
}

class TfliteService {
  static final TfliteService _instance = TfliteService._();
  factory TfliteService() => _instance;
  TfliteService._();

  Interpreter? _interpreter;
  List<String>? _labels;
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  Future<void> loadModel() async {
    if (_isLoaded) return;

    try {
      final options = InterpreterOptions()
        ..threads = 4
        ..useNnApiForAndroid = true;

      _interpreter =
          await Interpreter.fromAsset('assets/model/best.tflite', options: options);

      _labels = await _loadLabels();
      _isLoaded = true;
    } catch (e) {
      throw Exception('Failed to load model: $e');
    }
  }

  Future<List<String>> _loadLabels() async {
    final labelData = await rootBundle.loadString('assets/labels.txt');
    return labelData
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
  }

  List<Map<String, dynamic>> getTopK(Float32List input, {int k = 5}) {
    if (_interpreter == null) {
      throw Exception('Model not loaded');
    }

    final inputShape = _interpreter!.getInputTensor(0).shape;
    final outputShape = _interpreter!.getOutputTensor(0).shape;

    Object shapedInput = input;
    if (inputShape.length == 4) {
      shapedInput = input.reshape(inputShape);
    }

    // output shape model lu [1,11] -> harus kasih [1][11], bukan flat [11]
    Object output;
    if (outputShape.length == 2) {
      output = List.generate(
        outputShape[0],
        (_) => List.filled(outputShape[1], 0.0),
      );
    } else if (outputShape.length == 1) {
      output = List.filled(outputShape[0], 0.0);
    } else {
      final outputSize = outputShape.fold(1, (a, b) => a * b);
      output = Float32List(outputSize);
    }

    _interpreter!.run(shapedInput, output);

    List<double> rawScores;
    if (output is List<List<double>>) {
      rawScores = output[0];
    } else if (output is List<double>) {
      rawScores = output;
    } else if (output is Float32List) {
      rawScores = output.toList();
    } else if (output is List) {
      // fallback flatten untuk shape lain
      rawScores = (output as List)
          .expand((e) => e is List ? (e as List).cast<double>() : [e as double])
          .toList();
    } else {
      rawScores = [];
    }
    final scores = _softmax(rawScores.cast<double>());

    final indices = List.generate(scores.length, (i) => i)
      ..sort((a, b) => scores[b].compareTo(scores[a]));

    final labels = _labels!;

    return indices.take(k).map((i) {
      return {
        'index': i,
        'label': i < labels.length ? labels[i] : 'Unknown',
        'confidence': scores[i],
      };
    }).toList();
  }

  void dispose() {
    _interpreter?.close();
    _isLoaded = false;
  }
}