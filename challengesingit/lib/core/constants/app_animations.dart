import 'package:flutter/animation.dart';

/// App animation constants
class AppAnimations {
  AppAnimations._();

  // Durations
  static const Duration durationFast = Duration(milliseconds: 100);
  static const Duration durationNormal = Duration(milliseconds: 200);
  static const Duration durationMedium = Duration(milliseconds: 400);
  static const Duration durationSlow = Duration(milliseconds: 500);
  static const Duration durationVerySlow = Duration(milliseconds: 1000);

  // Specific animation durations
  static const Duration screenTransition = Duration(milliseconds: 400);
  static const Duration elementEntrance = Duration(milliseconds: 400);
  static const Duration elementExit = Duration(milliseconds: 300);
  static const Duration buttonPress = Duration(milliseconds: 100);
  static const Duration buttonRelease = Duration(milliseconds: 200);
  static const Duration shimmer = Duration(milliseconds: 1500);
  static const Duration progressBar = Duration(milliseconds: 500);

  // Stagger delays
  static const Duration staggerDelay = Duration(milliseconds: 80);
  static const Duration shortDelay = Duration(milliseconds: 50);
  static const Duration mediumDelay = Duration(milliseconds: 100);

  // Curves
  static const Curve defaultCurve = Curves.easeInOutCubic;
  static const Curve entranceCurve = Curves.easeOut;
  static const Curve exitCurve = Curves.easeIn;
  static const Curve bounceCurve = Curves.elasticOut;
  static const Curve snapCurve = Curves.easeOutCubic;

  // Scale values
  static const double scalePressed = 0.98;
  static const double scaleNormal = 1.0;
  static const double scaleEnlarged = 1.02;
}
