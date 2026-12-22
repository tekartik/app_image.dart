import 'package:desktop_drop/desktop_drop.dart' as dd;
import 'package:flutter/widgets.dart';

import 'image_input_stub.dart'
    if (dart.library.js_interop) 'image_input_web.dart'
    as platform;
import 'picked_image_bytes.dart';

export 'picked_image_bytes.dart';

/// True when [readClipboardImage] can read an image (the web): show a
/// *Paste* button.
bool get clipboardImageSupported => platform.clipboardImageSupported;

/// The image of the clipboard, null when there is none or the platform
/// cannot read it ([clipboardImageSupported]).
///
/// On the web, `navigator.clipboard.read()`: the browser may ask once for
/// the permission (Chrome) or show its own *Paste* menu (Firefox); call it
/// from a tap.
Future<PickedImageBytes?> readClipboardImage() => platform.readClipboardImage();

/// Calls [onImage] with the first image file dropped on [child] (from the
/// system on the desktops, from the computer on the web; not the folders,
/// not the other files), [builder] given whether a file is dragged over it
/// (to show the zone as active).
class ImageDropTarget extends StatefulWidget {
  /// Called with the image dropped.
  final ValueChanged<PickedImageBytes> onImage;

  /// Called when files are dropped without any image, null to ignore them.
  final VoidCallback? onNoImage;

  /// The zone, [dragging] true while a file is over it.
  final Widget Function(BuildContext context, bool dragging) builder;

  /// False to ignore the drops.
  final bool enable;

  /// A drop zone.
  const ImageDropTarget({
    super.key,
    required this.onImage,
    required this.builder,
    this.onNoImage,
    this.enable = true,
  });

  @override
  State<ImageDropTarget> createState() => _ImageDropTargetState();
}

class _ImageDropTargetState extends State<ImageDropTarget> {
  var _dragging = false;

  void _setDragging(bool dragging) {
    if (mounted && dragging != _dragging) {
      setState(() => _dragging = dragging);
    }
  }

  Future<void> _onDone(dd.DropDoneDetails details) async {
    _setDragging(false);
    for (var file in details.files) {
      if (file is! dd.DropItemFile) {
        continue;
      }
      var mimeType = pickedImageMimeType(
        name: file.name,
        mimeType: file.mimeType,
      );
      if (mimeType == null) {
        continue;
      }
      var bytes = await file.readAsBytes();
      if (mounted) {
        widget.onImage(
          PickedImageBytes(bytes: bytes, name: file.name, mimeType: mimeType),
        );
      }
      return;
    }
    widget.onNoImage?.call();
  }

  @override
  Widget build(BuildContext context) => dd.DropTarget(
    enable: widget.enable,
    onDragEntered: (_) => _setDragging(true),
    onDragExited: (_) => _setDragging(false),
    onDragDone: _onDone,
    child: widget.builder(context, _dragging),
  );
}

/// Calls [onImage] when an image is pasted (Ctrl+V, Cmd+V, the browser's
/// *Paste*) while [child] is shown: the page's `paste` event on the web,
/// its first image file; a paste without image, or of a text with its picture
/// (the cells of a spreadsheet), is left to the text fields. Nothing on the
/// other platforms (Flutter's clipboard reads text only).
class ImagePasteListener extends StatefulWidget {
  /// Called with the image pasted.
  final ValueChanged<PickedImageBytes> onImage;

  /// The child.
  final Widget child;

  /// False to ignore the pastes.
  final bool enable;

  /// A paste listener around [child].
  const ImagePasteListener({
    super.key,
    required this.onImage,
    required this.child,
    this.enable = true,
  });

  @override
  State<ImagePasteListener> createState() => _ImagePasteListenerState();
}

class _ImagePasteListenerState extends State<ImagePasteListener> {
  Object? _subscription;

  @override
  void initState() {
    super.initState();
    bool isEnabled() => mounted && widget.enable;
    _subscription = platform.listenPastedImages((image) {
      // Its bytes read since the paste.
      if (isEnabled()) {
        widget.onImage(image);
      }
    }, isEnabled: isEnabled);
  }

  @override
  void dispose() {
    platform.cancelPastedImages(_subscription);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
