import 'package:flutter_test/flutter_test.dart';
import 'package:tekartik_app_pick_crop_image_flutter/pick_crop_image.dart';

void main() {
  test('dummy', () {});

  test('PickCropImageSourceCamera live camera on the web is opt-in', () {
    const rear = PickCropImageSourceCamera();
    expect(rear.preferredCameraDevice, SourceCameraDevice.rear);
    expect(rear.liveCameraOnWeb, isFalse);
    expect(rear.toString(), 'ImageSourceCamera(SourceCameraDevice.rear)');
    const live = PickCropImageSourceCamera(
      preferredCameraDevice: SourceCameraDevice.front,
      liveCameraOnWeb: true,
    );
    expect(live.liveCameraOnWeb, isTrue);
    expect(
      live.toString(),
      'ImageSourceCamera(SourceCameraDevice.front, live on web)',
    );
  });
}
