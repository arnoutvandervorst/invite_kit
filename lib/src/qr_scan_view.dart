import 'package:flutter/widgets.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// A square camera view that looks for a QR code [read] accepts and reports
/// it once through [onFound]. The app supplies the chrome (sheet, title,
/// hint) and the texts.
///
/// [read] turns a scanned value into a result, or null when it is not one
/// of the app's codes; [onForeign] then fires so the app can say so (the
/// camera stays open).
class QrScanView<T extends Object> extends StatefulWidget {
  final T? Function(String raw) read;
  final ValueChanged<T> onFound;
  final VoidCallback? onForeign;

  /// Shown instead of the camera when it fails; [permissionDenied] tells
  /// the app to say how to allow the camera.
  final Widget Function(BuildContext context, {required bool permissionDenied}) errorBuilder;

  const QrScanView({
    super.key,
    required this.read,
    required this.onFound,
    required this.errorBuilder,
    this.onForeign,
  });

  @override
  State<QrScanView<T>> createState() => _QrScanViewState<T>();
}

class _QrScanViewState<T extends Object> extends State<QrScanView<T>> {
  final _controller = MobileScannerController(formats: const [BarcodeFormat.qrCode]);

  //* Once: the camera reports the same code on frame after frame.
  bool _done = false;

  //* The foreign code last reported: the camera sees it on frame after frame.
  String? _foreign;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_done) return;
    for (final barcode in capture.barcodes) {
      final result = widget.read(barcode.rawValue ?? '');
      if (result != null) {
        _done = true;
        widget.onFound(result);
        return;
      }
    }
    if (capture.barcodes.isEmpty) return;
    final seen = capture.barcodes.map((barcode) => barcode.rawValue ?? '').join('\n');
    if (seen == _foreign) return;
    _foreign = seen;
    widget.onForeign?.call();
  }

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: MobileScanner(
      controller: _controller,
      onDetect: _onDetect,
      errorBuilder: (context, error) =>
          widget.errorBuilder(context, permissionDenied: error.errorCode == MobileScannerErrorCode.permissionDenied),
    ),
  );
}
