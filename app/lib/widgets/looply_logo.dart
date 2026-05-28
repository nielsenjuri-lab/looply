import 'package:flutter/material.dart';
import '../core/theme.dart';

class LooplyLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const LooplyLogo({super.key, this.size = 32, this.showText = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => AppColors.gradient.createShader(bounds),
          child: Icon(Icons.all_inclusive, color: Colors.white, size: size),
        ),
        if (showText) ...[
          const SizedBox(width: 6),
          ShaderMask(
            shaderCallback: (bounds) => AppColors.gradient.createShader(bounds),
            child: Text(
              'LOOPLY',
              style: TextStyle(
                fontSize: size * 0.7,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
