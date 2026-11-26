import 'package:flutter/widgets.dart';
import 'package:qr/qr.dart';

/// [data] as a QR code: dark modules on white with a quiet zone, whatever
/// the app's look, so every phone camera reads it.
class InviteQr extends StatelessWidget {
  final String data;

  /// The side of the code itself, without [quietZone].
  final double size;
  final String semanticsLabel;

  /// White space around the code; scanners need it. 0 when the caller
  /// already puts the code on white.
  final double quietZone;
  final double radius;

  const InviteQr({
    super.key,
    required this.data,
    required this.size,
    required this.semanticsLabel,
    this.quietZone = 12,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    final image = QrImage(QrCode(payload: QrPayload.fromString(data)));
    return Semantics(
      label: semanticsLabel,
      image: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: const Color(0xFFFFFFFF), borderRadius: BorderRadius.circular(radius)),
        child: Padding(
          padding: EdgeInsets.all(quietZone),
          child: SizedBox.square(dimension: size, child: CustomPaint(painter: _QrPainter(image))),
        ),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  final QrImage image;

  const _QrPainter(this.image);

  @override
  void paint(Canvas canvas, Size size) {
    final count = image.moduleCount;
    final cell = size.shortestSide / count;
    final ink = Paint()..color = const Color(0xFF111111);
    for (var row = 0; row < count; row++) {
      for (var col = 0; col < count; col++) {
        if (image.isDark(row, col)) {
          //* A hair wider than a cell, so no seams show between modules.
          canvas.drawRect(Rect.fromLTWH(col * cell, row * cell, cell + 0.5, cell + 0.5), ink);
        }
      }
    }
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.image != image;
}
