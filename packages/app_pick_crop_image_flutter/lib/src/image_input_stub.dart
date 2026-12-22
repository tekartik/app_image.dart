import 'picked_image_bytes.dart';

/// No image in the clipboard but on the web.
bool get clipboardImageSupported => false;

/// No image in the clipboard but on the web.
Future<PickedImageBytes?> readClipboardImage() async => null;

/// No paste event but on the web.
Object? listenPastedImages(
  void Function(PickedImageBytes image) onImage, {
  required bool Function() isEnabled,
}) => null;

/// No paste event but on the web.
void cancelPastedImages(Object? subscription) {}
