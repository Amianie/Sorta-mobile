# Sorta

Sorta is a Flutter and Material 3 prototype for community plastic sorting and recycling pickup coordination.

## Run the app

Install Flutter and Android Studio (or Xcode on macOS), then run these commands from this folder:

```sh
flutter create --platforms=android,ios .
flutter pub get
flutter run
```

The camera package currently supports Android SDK 24+ and iOS 13+. If your generated platform project does not already declare them, add `android.permission.CAMERA` to `android/app/src/main/AndroidManifest.xml`, and add `NSCameraUsageDescription` and `NSMicrophoneUsageDescription` entries to `ios/Runner/Info.plist` (audio capture is disabled in Sorta). The camera plugin also requires camera lifecycle handling; the scanner releases the camera when the app backgrounds and reopens it when the app resumes.

The workspace initially contains the Flutter app source and package manifest; `flutter create` generates the native Android/iOS runner projects.

## What works in this prototype

- Create a member or recycling agency account, or sign in with any non-empty email and password.
- Members capture a photo from the live camera preview, review the demo detection, and confirm a scan to receive one token.
- The dashboard tracks scans, token balance, PET/HDPE item totals, and recent scan history.
- Members can list plastic quantities and a pickup area for local recyclers.
- Recycling agencies can search and filter available listings, mark a listing verified, and open a conversation.
- Members can browse sample agency profiles; both sides have a simple messaging interface.

Authentication, listings, messages, and tokens currently live in app memory. The demo accounts and listings reset when the app restarts; there is no deployed backend or real identity verification yet. Agency profiles and listing data are sample content. The camera screen uses a fixed **PET bottle demo result**, not a trained plastic model. Do not use these sample classifications to make recycling decisions.

## Flutter MVVM structure

- `lib/models/` contains account, scan, pickup listing, detection, and chat data types.
- `lib/view_models/` owns app session and token state, authentication choices, listing filters, chat actions, and camera capture/classification flow. View models use `ChangeNotifier`; app, chat, and scan views observe them with `AnimatedBuilder`, while small form/filter selections trigger local view rebuilds.
- `lib/views/` contains the Material screens and widgets.
- `lib/services/` provides the plastic classifier interface and its demo implementation. A trained model can replace the demo behind the same interface.
- `lib/core/` contains the Material 3 theme; `lib/main.dart` wires the app and view models together.

## Adding plastic recognition

### Recommended starting point

Use a custom, quantized **EfficientDet-Lite0 object detector** as a first mobile model to benchmark. Object detection is a better fit than a single-label image classifier when a frame can contain several items and the app needs counts. EfficientDet-Lite0 is the smallest model in Google's mobile EfficientDet-Lite family; the right model still depends on accuracy and speed measured on your target phones. The pretrained model is not a plastic sorter: fine-tune it on photos labelled for your objects and resin types. Google's [object-detection guide](https://www.tensorflow.org/lite/models/modify/model_maker/object_detection) describes transfer learning with Model Maker, and Google's [EfficientDet-Lite overview](https://blog.tensorflow.org/2021/06/easier-object-detection-on-mobile-with-tf-lite.html) compares the model sizes and speed/accuracy trade-offs.

Start with classes such as `PET_bottle`, `PET_cup`, `HDPE_bottle`, `HDPE_container`, `PP_cup`, and `other_plastic`. Use the standard resin abbreviation **HDPE** (high-density polyethylene); "HPD" is likely a typo. Collect varied photos under real lighting, backgrounds, angles, and local packaging designs. Label object bounding boxes, split training/validation/test images by source so near-duplicates do not leak across splits, and test confidence thresholds on phones before awarding a token. An uncertain or unsupported result should let the user retry or choose a material manually.

### Train and export

Prepare labelled training data in a format supported by TensorFlow Lite Model Maker, train an EfficientDet-Lite0 model with transfer learning, evaluate it on held-out local photos, and export a `.tflite` model plus its labels. The pretrained COCO EfficientDet model alone will not recognize PET/HDPE resin codes. For multiple object types, each label should encode both item and material (for example, `PET_bottle`) so the detector can count each class.

Keep the `.tflite` file and labels in `assets/models/`, declare them under `flutter.assets` in `pubspec.yaml`, and add an inference package such as [`tflite_flutter`](https://pub.dev/packages/tflite_flutter) plus an image-preprocessing package. The camera already captures a JPEG in `ScanScreen._scan()`. Replace the fixed demo result with an inference call that:

1. Resizes and normalizes the captured image exactly as expected by the exported model.
2. Runs the detector and decodes its boxes, class IDs, and confidence scores.
3. Discards low-confidence boxes, applies non-maximum suppression, and groups detections by class to calculate counts.
4. Returns one or more `PlasticDetection` values for the review screen. Award the token only after the person confirms the result.

The current camera integration captures a single photo per scan. To detect several items in one frame, have the model return all accepted detections and show the detected classes and counts for review before confirming.

## Production services to add

Replace the in-memory state in `SortaApp` with a backend before public release. A typical Flutter setup is Firebase Authentication for member/agency accounts, Firestore for verified agency profiles, pickup listings and conversations, Cloud Storage for optional scan images, and Firebase Cloud Messaging for new messages and pickup updates. Restrict agency-only verification actions with backend security rules and keep token awards server-validated so a modified client cannot mint tokens. Ask for location only when a member chooses to share a pickup area, and store the least precise location that still supports a collection.

