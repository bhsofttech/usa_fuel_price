import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

/// A circular avatar that displays an SVG from a network URL.
/// Supports size, background color, border, and placeholders.
class CircleSvgAvatar extends StatelessWidget {
  final String url;
  final String stock;
  final double size;
  final BoxFit fit;

  const CircleSvgAvatar({
    super.key,
    required this.url,
    required this.stock,
    this.size = 48,
    this.fit = BoxFit.contain,
  });

  Widget _buildFallback() {
    final initial = stock.trim().isNotEmpty ? stock.trim()[0].toUpperCase() : '?';
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.withValues(alpha: 0.2),
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: size * 0.45,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return CircleAvatar(
        backgroundColor: Colors.transparent,
        radius: size / 2,
        child: _buildFallback(),
      );
    }

    return CircleAvatar(
      backgroundColor: Colors.transparent,
      radius: size / 2,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size / 2),
        child: SvgPicture.network(
          url,
          width: size,
          height: size,
          fit: fit,
          placeholderBuilder: (context) => _buildFallback(),
          errorBuilder: (context, error, stackTrace) => _buildFallback(),
        ),
      ),
    );
  }
}
