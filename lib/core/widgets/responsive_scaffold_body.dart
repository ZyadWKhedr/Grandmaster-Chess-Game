import 'package:flutter/material.dart';

class ResponsiveScaffoldBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveScaffoldBody({
    super.key,
    required this.child,
    this.maxWidth = 660,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width <= 600) return child;

    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
