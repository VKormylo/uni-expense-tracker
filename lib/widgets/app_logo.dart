import 'package:flutter/material.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final String? imagePath;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? iconColor;

  const AppLogo({
    super.key,
    this.size = 64,
    this.imagePath,
    this.icon,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.black,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          imagePath!,
          width: 32,
          height: 32, // 80% of container size
          fit: BoxFit.contain, // Keeps aspect ratio
        ),
      ),
    );
  }
}
