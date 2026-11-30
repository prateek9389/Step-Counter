import 'package:flutter/material.dart';

/// Step Tracker brand logo icon.
/// Displays the neon lime-ring runner badge icon
/// placed to the left of "StepTracker" / "Step Tracker" in headers and screens.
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
            color: const Color(0xFF84CC16).withValues(alpha: 0.28),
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
        color: const Color(0xFF07130D),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: const Color(0xFF84CC16),
          width: 1.2,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.directions_run_rounded,
          color: Colors.white,
          size: width * 0.65,
        ),
      ),
    );
  }
}
