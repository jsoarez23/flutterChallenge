import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_animations.dart';

/// Progress indicator showing step progress
class ProgressIndicatorBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final double progress;

  const ProgressIndicatorBar({
    super.key,
    required this.currentStep,
    required this.totalSteps,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.space16,
        vertical: AppDimensions.space12,
      ),
      child: Row(
        children: [
          // Progress bar
          Expanded(
            child: AnimatedContainer(
              duration: AppAnimations.progressBar,
              curve: Curves.easeOut,
              height: AppDimensions.progressBarHeight,
              decoration: BoxDecoration(
                color: AppColors.gray200,
                borderRadius: BorderRadius.circular(AppDimensions.radiusXS),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      AnimatedContainer(
                        duration: AppAnimations.progressBar,
                        curve: Curves.easeOut,
                        width: constraints.maxWidth * progress.clamp(0.0, 1.0),
                        decoration: BoxDecoration(
                          color: AppColors.primaryPurple,
                          borderRadius: BorderRadius.circular(AppDimensions.radiusXS),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.space12),
          // Step counter
          Text(
            '$currentStep / $totalSteps',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
