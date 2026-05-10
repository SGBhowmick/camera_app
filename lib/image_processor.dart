import 'dart:io';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class ImageProcessor {
  /// Processes an image from a given path, applies a greyscale filter,
  /// and saves it to a new file.
  static Future<String> processImageToGreyscale(String inputPath) async {
    final bytes = await File(inputPath).readAsBytes();
    final image = img.decodeImage(bytes);

    if (image == null) {
      throw Exception("Could not decode image");
    }

    // Apply the greyscale filter
    final processedImage = img.grayscale(image);

    // Get a new path to save the processed image
    final dir = await getTemporaryDirectory();
    final outputPath = p.join(
      dir.path,
      'processed-${DateTime.now().millisecondsSinceEpoch}.jpg',
    );

    // Save the new image
    await File(outputPath).writeAsBytes(img.encodeJpg(processedImage));

    return outputPath;
  }
}
