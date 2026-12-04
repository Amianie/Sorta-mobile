import '../models/sorta_models.dart';

abstract interface class PlasticClassifier {
  Future<List<PlasticDetection>> classify(String imagePath);
}

/// Replace this demo implementation with a local TFLite/LiteRT detector.
class DemoPlasticClassifier implements PlasticClassifier {
  @override
  Future<List<PlasticDetection>> classify(String imagePath) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return const [
      PlasticDetection(
        object: 'Bottle',
        material: 'PET',
        count: 1,
        confidence: 0.99,
      ),
    ];
  }
}
