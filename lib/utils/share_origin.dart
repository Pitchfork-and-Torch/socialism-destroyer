import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Resolves the `sharePositionOrigin` that share_plus requires on iPad.
///
/// UIActivityViewController is presented as a popover on iPad and must be
/// anchored to a non-empty rect inside the Flutter view; without one the
/// plugin rejects the call and the share sheet never appears. When a
/// [BuildContext] for the tapped control is available the popover is anchored
/// to it, otherwise it is anchored to the centre of the main view.
abstract final class ShareOrigin {
  static Rect? of([BuildContext? context]) {
    if (kIsWeb) return null;

    if (context != null) {
      final renderObject = context.findRenderObject();
      if (renderObject is RenderBox &&
          renderObject.attached &&
          renderObject.hasSize) {
        final rect =
            renderObject.localToGlobal(Offset.zero) & renderObject.size;
        if (!rect.isEmpty) return rect;
      }
    }

    final dispatcher = WidgetsBinding.instance.platformDispatcher;
    final view =
        dispatcher.implicitView ??
        (dispatcher.views.isNotEmpty ? dispatcher.views.first : null);
    if (view == null) return null;
    final size = view.physicalSize / view.devicePixelRatio;
    if (size.isEmpty) return null;
    return Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: 1,
      height: 1,
    );
  }
}
