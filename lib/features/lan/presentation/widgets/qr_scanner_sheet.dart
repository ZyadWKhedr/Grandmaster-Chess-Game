import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

typedef ParsedHostAddress = ({String host, int port});

class QrScannerSheet extends StatefulWidget {
  const QrScannerSheet({super.key});

  static Future<ParsedHostAddress?> show(BuildContext context) {
    return showModalBottomSheet<ParsedHostAddress>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const QrScannerSheet(),
    );
  }

  static ParsedHostAddress? parseHostPayload(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith('{')) {
      try {
        final map = jsonDecode(trimmed) as Map<String, dynamic>;
        final ip = (map['ip'] as String?)?.trim() ?? '';
        final port = (map['port'] as num?)?.toInt();
        if (ip.isNotEmpty && port != null && port > 0 && port <= 65535) {
          return (host: ip, port: port);
        }
      } catch (_) {}
    }

    if (trimmed.startsWith('ws://') || trimmed.startsWith('wss://')) {
      final uri = Uri.tryParse(trimmed);
      if (uri != null && uri.host.isNotEmpty && uri.port > 0) {
        return (host: uri.host, port: uri.port);
      }
    }

    final idx = trimmed.lastIndexOf(':');
    if (idx > 0 && idx < trimmed.length - 1) {
      final host = trimmed.substring(0, idx).trim();
      final port = int.tryParse(trimmed.substring(idx + 1).trim());
      if (host.isNotEmpty && port != null && port > 0 && port <= 65535) {
        return (host: host, port: port);
      }
    }
    return null;
  }

  @override
  State<QrScannerSheet> createState() => _QrScannerSheetState();
}

class _QrScannerSheetState extends State<QrScannerSheet> {
  final MobileScannerController _controller = MobileScannerController();
  bool _handled = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw == null) continue;
      final parsed = QrScannerSheet.parseHostPayload(raw);
      if (parsed != null) {
        _handled = true;
        Navigator.of(context).pop(parsed);
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.72,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 20.h),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
        border: Border(top: BorderSide(color: colors.borderHairline, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Container(
              width: 36.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: colors.borderHairline,
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              'Scan Host QR Code',
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Point your camera at the QR code on the host device',
              style: TextStyle(fontSize: 12.sp, color: colors.textSecondary),
            ),
            SizedBox(height: 14.h),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    MobileScanner(
                      controller: _controller,
                      onDetect: _onDetect,
                    ),
                    Container(
                      width: 210.w,
                      height: 210.w,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: colors.primaryCta, width: 3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 14.h),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: colors.surfaceHighlight,
                  foregroundColor: colors.textPrimary,
                  side: BorderSide(color: colors.borderHairline),
                  padding: EdgeInsets.symmetric(vertical: 12.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
