import 'package:flutter/material.dart';
import 'package:flutter_dashboard/const.dart';

class CustomCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry? padding;
  final bool constrainHeight;

  const CustomCard({
    super.key, 
    this.color,
    this.padding, 
    required this.child,
    this.constrainHeight = false, // New parameter to control constraints
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(
          Radius.circular(8.0),
        ),
        color: color ?? cardBackgroundColor,
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(12.0),
        child: child,
      ),
    );

    // Only apply constraints when explicitly requested
    if (constrainHeight) {
      return ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: 0,
          maxHeight: double.infinity,
        ),
        child: content,
      );
    }

    return content;
  }
}