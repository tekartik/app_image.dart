import 'package:image/image.dart' as img;
import 'package:tekartik_app_image/app_image.dart';
import 'package:tekartik_app_image/app_image_resize.dart';
import 'package:tekartik_app_image_web/src/resize.dart';
import 'package:test/test.dart';

void main() {
  group('background', () {
    // 16 x 8: its left half opaque red, its right half transparent.
    final source = img.Image(width: 16, height: 8, numChannels: 4);
    img.fillRect(
      source,
      x1: 0,
      y1: 0,
      x2: 7,
      y2: 7,
      color: img.ColorRgba8(255, 0, 0, 255),
    );
    final png = img.encodePng(source);

    Future<img.Image> resize(ImageEncoding encoding, {int? background}) async {
      final result = await resizeTo(
        png,
        options: ResizeOptions(
          width: 16,
          height: 8,
          encoding: encoding,
          backgroundColor: background,
        ),
      );
      expect([result.width, result.height], [16, 8]);
      return img.decodeImage(result.bytes)!;
    }

    test('jpeg on white', () async {
      final image = await resize(
        ImageEncodingJpg(quality: 90),
        background: 0xFFFFFFFF,
      );
      final transparent = image.getPixel(13, 4);
      expect(transparent.r, greaterThan(230));
      expect(transparent.g, greaterThan(230));
      final red = image.getPixel(2, 4);
      expect(red.r, greaterThan(200));
      expect(red.g, lessThan(60));
    });

    // The canvas of a browser encodes a transparent pixel black (on the VM
    // package:image makes it light): what the background is for.
    test('jpeg without a background: black in a browser', () async {
      final image = await resize(ImageEncodingJpg(quality: 90));
      expect(image.getPixel(13, 4).r, lessThan(40));
    }, testOn: 'browser');

    test('png on a color, opaque', () async {
      final image = await resize(
        const ImageEncodingPng(),
        background: 0xFF0000FF,
      );
      final pixel = image.getPixel(13, 4);
      expect([pixel.r, pixel.g, pixel.b, pixel.a], [0, 0, 255, 255]);
      final red = image.getPixel(2, 4);
      expect([red.r, red.g, red.b, red.a], [255, 0, 0, 255]);
    });

    test('png without a background keeps the transparency', () async {
      final image = await resize(const ImageEncodingPng());
      expect(image.getPixel(13, 4).a, 0);
    });
  });
}
