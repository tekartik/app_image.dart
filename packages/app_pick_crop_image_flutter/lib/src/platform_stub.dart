import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'package:image_picker/image_picker.dart' as image_picker;

import 'picked_file.dart';

/// Pick image.
Future<TkPickedFile?> pickImage({
  required image_picker.ImageSource source,
  image_picker.CameraDevice preferredCameraDevice =
      image_picker.CameraDevice.rear,
}) => throw UnsupportedError('Web or io supported');

/// Read a file.
Future<Uint8List> readFile(String path) => throw UnsupportedError('io only');

/// True if canvas kit.
const isCanvasKit = true;

/// Live camera page, web only: throws [UnsupportedError].
Future<Uint8List?> takeCameraPicture(
  BuildContext context, {
  required bool front,
}) => throw UnsupportedError('live camera on the web only');
