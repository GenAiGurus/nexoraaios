import 'dart:ui' as ui;

class ImageFilter {
  static ui.ImageFilter blur({double sigmaX = 0.0, double sigmaY = 0.0}) {
    return ui.ImageFilter.blur(sigmaX: sigmaX, sigmaY: sigmaY);
  }
}
