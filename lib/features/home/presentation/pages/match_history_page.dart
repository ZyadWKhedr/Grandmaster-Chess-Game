import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/core/widgets/responsive_scaffold_body.dart';
import 'package:grandmaster_chess/features/home/domain/entities/match_history_entry.dart';
import 'package:grandmaster_chess/features/home/presentation/pages/match_replay_page.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/home_stats_provider.dart';
import 'package:grandmaster_chess/features/home/presentation/providers/match_history_provider.dart';
import 'package:grandmaster_chess/features/home/presentation/widgets/home_ad_dock.dart';

class MatchHistoryPage extends ConsumerStatefulWidget {
  const MatchHistoryPage({super.key});

  @override
  ConsumerState<MatchHistoryPage> createState() => _MatchHistoryPageState();
}

class _MatchHistoryPageState extends ConsumerState<MatchHistoryPage> {
  MatchResultType? _filter;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final stats = ref.watch(homeStatsProvider);
    final entries = ref.watch(matchHistoryProvider);
    final filtered = _filter == null
        ? entries
        : entries.where((e) => e.result == _filter).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: colors.backgroundPrimary,
          elevation: 0,
          foregroundColor: colors.textPrimary,
          title: Text(
            'match_history'.tr(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            if (entries.isNotEmpty)
              IconButton(
                icon: Icon(Icons.delete_outline_rounded, color: colors.danger),
                onPressed: () =>
                    ref.read(matchHistoryProvider.notifier).clearHistory(),
              ),
          ],
        ),
        body: ResponsiveScaffoldBody(
          child: Column(
            children: [
              _StatsSummaryCard(stats: stats),
              _FilterChipsRow(
                selected: _filter,
                onSelect: (f) => setState(() => _filter = f),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          'no_matches_yet'.tr(),
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: colors.textSecondary,
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => SizedBox(height: 8.h),
                        itemBuilder: (_, i) => _HistoryRow(entry: filtered[i]),
                      ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const HomeAdDock(),
      ),
    );
  }
}

class _StatsSummaryCard extends StatelessWidget {
  final HomeStats stats;
  const _StatsSummaryCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 10.h),
      padding: EdgeInsets.symmetric(vertical: 14.h),
      decoration: BoxDecoration(
        color: colors.surfaceElevated,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: colors.borderHairline),
      ),
      child: Row(
        children: [
          _Metric(label: 'wins'.tr(), value: stats.wins, color: colors.primaryCta),
          _Metric(label: 'draws'.tr(), value: stats.draws, color: colors.accentGold),
          _Metric(label: 'losses'.tr(), value: stats.losses, color: colors.danger),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _Metric({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            label,
            style: TextStyle(fontSize: 11.5.sp, color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _FilterChipsRow extends StatelessWidget {
  final MatchResultType? selected;
  final ValueChanged<MatchResultType?> onSelect;
  const _FilterChipsRow({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final items = <(MatchResultType?, String)>[
      (null, 'all'.tr()),
      (MatchResultType.win, 'wins'.tr()),
      (MatchResultType.draw, 'draws'.tr()),
      (MatchResultType.loss, 'losses'.tr()),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: items.map((item) {
          final active = selected == item.$1;
          return Padding(
            padding: EdgeInsets.only(right: 8.w),
            child: ChoiceChip(
              label: Text(item.$2),
              selected: active,
              onSelected: (_) => onSelect(item.$1),
              selectedColor: colors.primaryCta,
              backgroundColor: colors.surfaceElevated,
              labelStyle: TextStyle(
                color: active ? colors.textOnPrimary : colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  final MatchHistoryEntry entry;
  const _HistoryRow({required this.entry});

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (badge, color) = switch (entry.result) {
      MatchResultType.win => ('W', colors.primaryCta),
      MatchResultType.draw => ('D', colors.accentGold),
      MatchResultType.loss => ('L', colors.danger),
    };
    final dt = DateTime.fromMillisecondsSinceEpoch(entry.timestampMs);
    final dateStr =
        '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

    return Material(
      color: colors.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.r),
        side: BorderSide(color: colors.borderHairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => MatchReplayPage(entry: entry)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
          child: Row(
            children: [
          Container(
            width: 34.w,
            height: 34.w,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Text(
              badge,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.opponentName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  entry.reason,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.sp, color: colors.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            dateStr,
            style: TextStyle(fontSize: 11.5.sp, color: colors.textSecondary),
          ),
          SizedBox(width: 4.w),
          Icon(
            Icons.chevron_right_rounded,
            size: 18.sp,
            color: colors.textSecondary,
          ),
        ],
      ),
    ),
    ),
    );
  }
}
