import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tekartik_app_pick_crop_image_flutter/pick_crop_image.dart';

void main() {
  test('pickedImageMimeType', () {
    expect(pickedImageMimeType(mimeType: 'image/png'), 'image/png');
    expect(pickedImageMimeType(mimeType: 'IMAGE/JPEG'), 'image/jpeg');
    expect(pickedImageMimeType(name: 'photo.JPG'), 'image/jpeg');
    expect(pickedImageMimeType(name: 'a.webp', mimeType: ''), 'image/webp');
    expect(
      pickedImageMimeType(name: 'notes.txt', mimeType: 'text/plain'),
      isNull,
    );
    expect(pickedImageMimeType(name: 'vector.svg'), isNull);
    expect(pickedImageMimeType(), isNull);
  });

  testWidgets('drop target and paste listener build', (tester) async {
    var images = <PickedImageBytes>[];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ImagePasteListener(
          onImage: images.add,
          child: ImageDropTarget(
            onImage: images.add,
            builder: (context, dragging) => Text('dragging: $dragging'),
          ),
        ),
      ),
    );
    expect(find.text('dragging: false'), findsOneWidget);
    // No clipboard image off the web.
    expect(clipboardImageSupported, isFalse);
    expect(await readClipboardImage(), isNull);
    expect(images, isEmpty);
    expect(
      PickedImageBytes(
        bytes: Uint8List(1),
        name: 'a.png',
        mimeType: 'image/png',
      ).name,
      'a.png',
    );
  });
}
