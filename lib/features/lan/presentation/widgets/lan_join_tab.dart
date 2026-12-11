import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/features/lan/presentation/providers/lan_match_provider.dart';
import 'package:grandmaster_chess/features/lan/presentation/widgets/qr_scanner_sheet.dart';

class LanJoinTab extends ConsumerStatefulWidget {
  const LanJoinTab({super.key});

  @override
  ConsumerState<LanJoinTab> createState() => _LanJoinTabState();
}

class _LanJoinTabState extends ConsumerState<LanJoinTab> {
  final TextEditingController _manualController = TextEditingController();
  bool _showManual = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(lanMatchProvider.notifier).startDiscovery();
    });
  }

  @override
  void dispose() {
    _manualController.dispose();
    super.dispose();
  }

  void _connectManual() {
    final raw = _manualController.text.trim();
    final parts = raw.split(':');
    if (parts.length != 2) return;
    final port = int.tryParse(parts[1]);
    if (port == null || port <= 0) return;
    ref.read(lanMatchProvider.notifier).joinRoom(parts[0], port);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final lanState = ref.watch(lanMatchProvider);
    final notifier = ref.read(lanMatchProvider.notifier);

    return Padding(
      padding: EdgeInsets.all(16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (lanState.errorMessage != null)
            Padding(
              padding: EdgeInsets.only(bottom: 10.h),
              child: Text(
                lanState.errorMessage!,
                style: TextStyle(fontSize: 12.sp, color: colors.danger),
              ),
            ),
          Expanded(
            child: lanState.discoveredHosts.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: colors.primaryCta,
                        ),
                        SizedBox(height: 12.h),
                        Text(
                          'Searching for nearby games on Wi-Fi / Hotspot...',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    itemCount: lanState.discoveredHosts.length,
                    separatorBuilder: (_, __) => SizedBox(height: 8.h),
                    itemBuilder: (_, index) {
                      final host = lanState.discoveredHosts[index];
                      return Container(
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: colors.surfaceElevated,
                          borderRadius: BorderRadius.circular(12.r),
                          border: Border.all(
                            color: colors.borderHairline,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    host.name,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w700,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    'Host: ${host.hostColor.toUpperCase()} • ${host.timeLabel}',
                                    style: TextStyle(
                                      fontSize: 11.sp,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colors.primaryCta,
                                foregroundColor: colors.textOnPrimary,
                                elevation: 0,
                              ),
                              onPressed: () =>
                                  notifier.joinRoom(host.host, host.port),
                              child: const Text('Join'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primaryCta,
                foregroundColor: colors.textOnPrimary,
                elevation: 0,
                padding: EdgeInsets.symmetric(vertical: 12.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              onPressed: () async {
                final parsed = await QrScannerSheet.show(context);
                if (parsed != null) notifier.joinRoom(parsed.host, parsed.port);
              },
              icon: Icon(Icons.qr_code_scanner, size: 20.sp),
              label: const Text('Scan QR Code'),
            ),
          ),
          SizedBox(height: 6.h),
          TextButton.icon(
            onPressed: () => setState(() => _showManual = !_showManual),
            icon: Icon(
              _showManual ? Icons.expand_less : Icons.edit_rounded,
              size: 18.sp,
            ),
            label: const Text('Enter IP Manually'),
          ),
          if (_showManual) ...[
            SizedBox(height: 6.h),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _manualController,
                    decoration: InputDecoration(
                      hintText: '192.168.43.1:54321',
                      isDense: true,
                      filled: true,
                      fillColor: colors.surfaceElevated,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 8.w),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primaryCta,
                    foregroundColor: colors.textOnPrimary,
                  ),
                  onPressed: _connectManual,
                  child: const Text('Connect'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
