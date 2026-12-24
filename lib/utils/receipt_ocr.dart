import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// OCR on-device (ML Kit). Dipisah agar layar mudah diuji tanpa plugin.
class ReceiptOcr {
  static Future<String> recognize(String path) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final input = InputImage.fromFilePath(path);
      final result = await recognizer.processImage(input);
      return result.text;
    } finally {
      await recognizer.close();
    }
  }
}
