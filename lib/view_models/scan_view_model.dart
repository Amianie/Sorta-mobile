import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/widgets.dart';

import '../models/sorta_models.dart';
import '../services/plastic_classifier.dart';

class ScanViewModel extends ChangeNotifier with WidgetsBindingObserver {
  ScanViewModel({required PlasticClassifier classifier})
    : _classifier = classifier;

  final PlasticClassifier _classifier;
  CameraController? _camera;
  bool _isLoading = true;
  bool _isCapturing = false;
  bool _isDisposed = false;
  bool _isInBackground = false;
  String? _error;
  ScanResult? _result;

  CameraController? get camera => _camera;
  bool get isLoading => _isLoading;
  bool get isCapturing => _isCapturing;
  String? get error => _error;
  ScanResult? get result => _result;
  bool get isCameraReady => _camera?.value.isInitialized ?? false;

  Future<void> initialize() async {
    WidgetsBinding.instance.addObserver(this);
    await _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    _isLoading = true;
    notifyListeners();
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty)
        throw Exception('No camera was found on this device.');
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );
      _camera = controller;
      await controller.initialize();
      if (_isDisposed || _isInBackground) {
        await controller.dispose();
        if (identical(_camera, controller)) _camera = null;
        return;
      }
      _error = null;
    } catch (_) {
      _error = 'Camera could not start. Check camera permission and try again.';
    } finally {
      _isLoading = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  Future<void> capture() async {
    final controller = _camera;
    if (controller == null || !controller.value.isInitialized || _isCapturing) {
      return;
    }

    _isCapturing = true;
    _error = null;
    notifyListeners();
    try {
      final image = await controller.takePicture();
      final detections = await _classifier.classify(image.path);
      if (detections.isEmpty) {
        _result = null;
        _error =
            'No plastic items found. Try another angle or improve the lighting.';
      } else {
        _result = ScanResult(detections);
      }
    } catch (_) {
      _error = 'Could not capture an image. Check camera access and try again.';
    } finally {
      _isCapturing = false;
      if (!_isDisposed) notifyListeners();
    }
  }

  ScanResult? confirmResult() => _result;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _isInBackground = true;
      final controller = _camera;
      _camera = null;
      if (controller != null) unawaited(controller.dispose());
      notifyListeners();
    } else if (state == AppLifecycleState.resumed) {
      _isInBackground = false;
      if (_camera == null) _initializeCamera();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    WidgetsBinding.instance.removeObserver(this);
    _camera?.dispose();
    super.dispose();
  }
}
