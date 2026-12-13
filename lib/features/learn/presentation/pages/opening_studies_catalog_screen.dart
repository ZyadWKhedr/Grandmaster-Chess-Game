import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:grandmaster_chess/core/theme/app_colors.dart';
import 'package:grandmaster_chess/core/widgets/responsive_scaffold_body.dart';
import 'package:grandmaster_chess/features/learn/data/repositories/opening_study_repository.dart';
import 'package:grandmaster_chess/features/learn/domain/entities/opening_study.dart';
import 'package:grandmaster_chess/features/learn/presentation/pages/study_viewer_screen.dart';
import 'package:grandmaster_chess/features/learn/presentation/widgets/opening_study_card.dart';

class OpeningStudiesCatalogScreen extends ConsumerStatefulWidget {
  const OpeningStudiesCatalogScreen({super.key});

  @override
  ConsumerState<OpeningStudiesCatalogScreen> createState() =>
      _OpeningStudiesCatalogScreenState();
}

class _OpeningStudiesCatalogScreenState
    extends ConsumerState<OpeningStudiesCatalogScreen> {
  String _query = '';
  StudyCategory _category = StudyCategory.all;

  List<OpeningStudy> _filter(List<OpeningStudy> all) {
    final q = _query.trim().toLowerCase();
    return all.where((s) {
      if (_category != StudyCategory.all && s.category != _category) {
        return false;
      }
      if (q.isEmpty) return true;
      final title = (s.titleKey.isNotEmpty ? s.titleKey.tr() : s.title)
          .toLowerCase();
      return title.contains(q) ||
          s.eco.toLowerCase().contains(q) ||
          s.movesLine.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final studiesAsync = ref.watch(openingStudiesProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: colors.backgroundPrimary,
        appBar: AppBar(
          backgroundColor: colors.backgroundPrimary,
          elevation: 0,
          foregroundColor: colors.textPrimary,
          title: Text(
            'opening_studies'.tr(),
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18.sp),
          ),
        ),
        body: SafeArea(
          child: ResponsiveScaffoldBody(
            child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: TextStyle(color: colors.textPrimary, fontSize: 14.sp),
                  decoration: InputDecoration(
                    hintText: 'search_openings'.tr(),
                    hintStyle: TextStyle(
                      color: colors.textSecondary,
                      fontSize: 13.sp,
                    ),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: colors.textSecondary,
                      size: 20.sp,
                    ),
                    filled: true,
                    fillColor: colors.surfaceElevated,
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 11.h,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: colors.borderHairline),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.r),
                      borderSide: BorderSide(color: colors.primaryCta),
                    ),
                  ),
                ),
                SizedBox(height: 10.h),
                SizedBox(
                  height: 36.h,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final item in [
                        (StudyCategory.all, 'all'.tr()),
                        (StudyCategory.popular, 'popular'.tr()),
                        (StudyCategory.gambitsAttacks, 'gambits_attacks'.tr()),
                        (StudyCategory.endgames, 'endgames'.tr()),
                      ]) ...[
                        ChoiceChip(
                          label: Text(
                            item.$2,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: _category == item.$1
                                  ? colors.textOnPrimary
                                  : colors.textPrimary,
                            ),
                          ),
                          selected: _category == item.$1,
                          selectedColor: colors.primaryCta,
                          backgroundColor: colors.surfaceElevated,
                          onSelected: (_) =>
                              setState(() => _category = item.$1),
                        ),
                        SizedBox(width: 8.w),
                      ],
                    ],
                  ),
                ),
                SizedBox(height: 12.h),
                Expanded(
                  child: studiesAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (_, __) => Center(
                      child: Text(
                        'no_studies_found'.tr(),
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    ),
                    data: (studies) {
                      final items = _filter(studies);
                      if (items.isEmpty) {
                        return Center(
                          child: Text(
                            'no_studies_found'.tr(),
                            style: TextStyle(color: colors.textSecondary),
                          ),
                        );
                      }
                      return ListView.separated(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.only(bottom: 16.h),
                        itemCount: items.length,
                        separatorBuilder: (_, __) => SizedBox(height: 10.h),
                        itemBuilder: (_, idx) => OpeningStudyCard(
                          study: items[idx],
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  StudyViewerScreen(study: items[idx]),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}
