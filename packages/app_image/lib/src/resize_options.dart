import 'package:tekartik_app_image/app_image.dart';
import 'package:tekartik_common_utils/size/size.dart' show Rect;

/// Crop rectangle
typedef CropRect = Rect<double>;

/// Resize options.
class ResizeOptions {
  /// Width
  final int? width;

  /// Height
  final int? height;

  /// Crop rectangle
  final CropRect? cropRect;

  /// Encoding
  final ImageEncoding encoding;

  /// The color painted under the image (`0xAARRGGBB`), none by default
  /// (transparent): `0xFFFFFFFF` for a JPEG of an image with transparency,
  /// which comes out black otherwise (JPEG has no alpha).
  final int? backgroundColor;

  /// Resize options
  ResizeOptions({
    required this.width,
    required this.height,
    this.cropRect,
    this.encoding = const ImageEncodingPng(),
    this.backgroundColor,
  });

  @override
  String toString() {
    return {
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (cropRect != null) 'cropRect': cropRect,
      'encoding': encoding,
      if (backgroundColor != null)
        'backgroundColor': '0x${backgroundColor!.toRadixString(16)}',
    }.toString();
  }
}
