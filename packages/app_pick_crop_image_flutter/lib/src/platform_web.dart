// ignore_for_file: unsafe_html, avoid_web_libraries_in_flutter
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tekartik_app_pick_crop_image_flutter/src/camera_page_web.dart';
import 'package:tekartik_app_pick_crop_image_flutter/src/pick_image_web.dart';
import 'package:tekartik_app_pick_crop_image_flutter/src/picked_file.dart';

final _picker = ImagePicker();

/// Pick image.
Future<TkPickedFile?> pickImage({
  required ImageSource source,
  CameraDevice preferredCameraDevice = CameraDevice.rear,
}) async {
  var file = await _picker.pickImage(
    source: source,
    preferredCameraDevice: preferredCameraDevice,
  );

  if (file == null) {
    return null;
  }
  return TkPickedFileImage(file);
}

/// Pick image experimental.
Future<XFile?> pickImageExp({
  required ImageSource source,
  CameraDevice preferredCameraDevice = CameraDevice.rear,
}) =>
    pickImageWeb(source: source, preferredCameraDevice: preferredCameraDevice);

/// Read a file.
Future<Uint8List> readFile(String path) => throw UnsupportedError('io only');

/// True if canvas kit.
final isCanvasKit = globalContext.has('flutterCanvasKit');

/// Takes a picture in a live camera page (`getUserMedia`), see
/// [takeCameraPictureWeb]: jpeg bytes, null when closed; throws when no
/// camera can be opened.
Future<Uint8List?> takeCameraPicture(
  BuildContext context, {
  required bool front,
}) => takeCameraPictureWeb(context, front: front);
