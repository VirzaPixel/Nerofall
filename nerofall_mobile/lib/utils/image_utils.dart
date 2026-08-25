import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

class ImageUtils {
  static const int _inputSize = 640;

  static Future<Float32List> preprocessImage(File imageFile) async {
    final imageBytes = await imageFile.readAsBytes();
    final image = img.decodeImage(imageBytes);
    if (image == null) {
      throw Exception('Failed to decode image');
    }

    final resized = img.copyResize(
      image,
      width: _inputSize,
      height: _inputSize,
    );

    final input = Float32List(_inputSize * _inputSize * 3);
    int idx = 0;
    for (int y = 0; y < _inputSize; y++) {
      for (int x = 0; x < _inputSize; x++) {
        final pixel = resized.getPixel(x, y);
        input[idx++] = pixel.r / 255.0;
        input[idx++] = pixel.g / 255.0;
        input[idx++] = pixel.b / 255.0;
      }
    }

    return input;
  }

  static Future<Uint8List> imageToByteArray(File imageFile) async {
    return imageFile.readAsBytes();
  }
}
