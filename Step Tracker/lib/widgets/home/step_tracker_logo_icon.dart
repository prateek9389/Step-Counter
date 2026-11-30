import 'package:flutter/material.dart';

/// Step Tracker brand logo icon.
/// Displays the vibrant green-to-lime walking figure badge icon
/// placed in front of "StepTracker" in the header and authentication screens.
class StepTrackerLogoIcon extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const StepTrackerLogoIcon({
    super.key,
    this.width = 34,
    this.height = 34,
    this.borderRadius = 9,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00BB3A).withValues(alpha: 0.22),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.asset(
          'assets/images/step_tracker_logo.png',
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildNativeFallback(),
        ),
      ),
    );
  }

  Widget _buildNativeFallback() {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF00BB3A), // Vibrant emerald green
            Color(0xFF6FCF27), // Energetic lime green
          ],
          begin: Alignment.bottomLeft,
          end: Alignment.topRight,
        ),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Center(
        child: Icon(
          Icons.directions_walk_rounded,
          color: Colors.white,
          size: width * 0.72,
        ),
      ),
    );
  }
}
