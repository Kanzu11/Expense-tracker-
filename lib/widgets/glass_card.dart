import 'dart:ui';
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double borderWidth;
  final List<Color>? gradientColors;
  final Color borderColor;
  final Color backgroundColor;
  final double blurSigma;
  final EdgeInsetsGeometry padding;
  final List<BoxShadow>? shadows;

  const GlassCard({
    Key? key,
    required this.child,
    this.borderRadius = 24.0,
    this.borderWidth = 1.0,
    this.gradientColors,
    this.borderColor = const Color(0x1Fffffff), // 12% white opacity for subtle border
    this.backgroundColor = const Color(0x0Affffff), // 4% white opacity
    this.blurSigma = 16.0,
    this.padding = const EdgeInsets.all(20.0),
    this.shadows,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: shadows ??
            [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(0, 10),
              )
            ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: borderColor,
                width: borderWidth,
              ),
              gradient: gradientColors != null
                  ? LinearGradient(
                      colors: gradientColors!,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : LinearGradient(
                      colors: [
                        backgroundColor.withOpacity(0.08),
                        backgroundColor.withOpacity(0.02),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
