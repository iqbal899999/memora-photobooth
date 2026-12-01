// Conditional export for cross-platform camera and device helper
export 'camera_helper_stub.dart'
    if (dart.library.html) 'camera_helper_web.dart'
    if (dart.library.io) 'camera_helper_mobile.dart';

