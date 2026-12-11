import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class LiveTvPlayerBar extends StatelessWidget {
  final String name;
  final int? rating;
  final String clock;

  const LiveTvPlayerBar({
    super.key,
    required this.name,
    required this.rating,
    required this.clock,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: c.surfaceElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: c.borderHairline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              rating != null ? '$name ($rating)' : name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: c.surfaceHighlight,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              clock,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
