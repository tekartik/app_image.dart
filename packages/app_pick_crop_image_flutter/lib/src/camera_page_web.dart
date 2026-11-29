import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:ui_web' as ui_web;

import 'package:material_ui/material_ui.dart';
import 'package:tekartik_camera_web/media_devices.dart';
import 'package:tekartik_camera_web/media_devices_web.dart';
import 'package:tekartik_camera_web/video_element_web.dart';
import 'package:web/web.dart' as web;

/// `facingMode` of the front camera.
const _facingModeUser = 'user';

/// Takes a picture with the browser camera (`getUserMedia`): opens the
/// camera ([front] or rear, ideal values a laptop webcam ignores), then a
/// full screen page showing it with a capture button.
///
/// Returns the jpeg bytes of the picture, null when the user closes the
/// page. Throws when no camera can be opened (none, permission refused, not
/// a secure origin), before showing any page, so that the caller can fall
/// back to the file input.
Future<Uint8List?> takeCameraPictureWeb(
  BuildContext context, {
  required bool front,
}) async {
  final stream = await mediaDevicesBrowser.getUserMedia(
    GetUserMediaConstraint(
      video: GetUserMediaVideoConstraint(
        facingMode: front
            ? _facingModeUser
            : mediaVideoConstraintFacingModeEnvironment,
      ),
    ),
  );
  if (!context.mounted) {
    _stop(stream);
    return null;
  }
  return Navigator.of(context).push<Uint8List>(
    PageRouteBuilder(
      pageBuilder: (context, animation1, animation2) =>
          _CameraPage(stream: stream, mirror: front),
      transitionDuration: Duration.zero,
    ),
  );
}

void _stop(MediaStream stream) {
  for (final track in stream.getTracks()) {
    track.stop();
  }
}

/// The live camera with its capture and close buttons; pops the jpeg bytes
/// of the picture, or null.
class _CameraPage extends StatefulWidget {
  /// The opened camera, stopped when the page goes.
  final MediaStream stream;

  /// Whether the preview is mirrored (front camera); the picture is not.
  final bool mirror;

  const _CameraPage({required this.stream, required this.mirror});

  @override
  State<_CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<_CameraPage> {
  static var _id = 0;
  late final String _viewType;
  late final VideoElementWeb _video;
  var _capturing = false;

  @override
  void initState() {
    super.initState();
    _viewType = 'tekartik-pick-crop-camera-${++_id}';
    _video = VideoElementWeb()
      // Needed by iOS Safari to play without going full screen.
      ..allowPlayInline()
      ..autoplay = true
      ..srcObject = widget.stream;
    final native = _video.nativeVideoElement;
    native.style
      ..width = '100%'
      ..height = '100%'
      ..objectFit = 'contain'
      ..backgroundColor = 'black'
      ..transform = widget.mirror ? 'scaleX(-1)' : '';
    ui_web.platformViewRegistry.registerViewFactory(
      _viewType,
      (int viewId) => native,
    );
    // Rejected without a user gesture on some browsers: autoplay covers it.
    unawaited(_video.play().catchError((Object _) {}));
  }

  @override
  void dispose() {
    _stop(widget.stream);
    _video.pause();
    _video.remove();
    super.dispose();
  }

  Future<void> _capture() async {
    if (_capturing || !_video.hasEnoughData) {
      return;
    }
    setState(() {
      _capturing = true;
    });
    try {
      final canvas = web.HTMLCanvasElement()
        ..width = _video.videoWidth
        ..height = _video.videoHeight;
      canvas.context2D.drawImage(_video.nativeVideoElement, 0, 0);
      final completer = Completer<web.Blob?>();
      canvas.toBlob(
        ((web.Blob? blob) {
          completer.complete(blob);
        }).toJS,
        'image/jpeg',
        0.92.toJS,
      );
      final blob = await completer.future;
      if (blob == null) {
        throw StateError('no picture');
      }
      final bytes = (await blob.arrayBuffer().toDart).toDart.asUint8List();
      if (mounted) {
        Navigator.of(context).pop(bytes);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _capturing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(child: HtmlElementView(viewType: _viewType)),
          Positioned(
            top: 8,
            left: 8,
            child: SafeArea(
              child: IconButton(
                color: Colors.white,
                icon: const Icon(Icons.close),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: SafeArea(
              child: Center(
                child: FloatingActionButton.large(
                  onPressed: _capturing ? null : _capture,
                  child: _capturing
                      ? const CircularProgressIndicator()
                      : const Icon(Icons.camera_alt),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
