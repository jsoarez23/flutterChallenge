import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../data/models/step.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_animations.dart';
import '../../../core/utils/language_manager.dart';
import '../common/primary_button.dart';

/// Renderer for transition steps (English journey screen)
class TransitionStepRenderer extends StatefulWidget {
  final TransitionStep step;
  final LanguageManager languageManager;
  final String ctaText;
  final VoidCallback onContinue;

  const TransitionStepRenderer({
    super.key,
    required this.step,
    required this.languageManager,
    required this.ctaText,
    required this.onContinue,
  });

  @override
  State<TransitionStepRenderer> createState() => _TransitionStepRendererState();
}

class _TransitionStepRendererState extends State<TransitionStepRenderer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.elementEntrance,
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getLevelColor(String levelTitle) {
    final lowerLevel = levelTitle.toLowerCase();
    if (lowerLevel.contains('beginner') || lowerLevel.contains('principiante')) {
      return AppColors.levelBeginner;
    } else if (lowerLevel.contains('elementary') || lowerLevel.contains('elemental')) {
      return AppColors.levelElementary;
    } else if (lowerLevel.contains('intermediate') || lowerLevel.contains('intermedio')) {
      return AppColors.levelIntermediate;
    } else if (lowerLevel.contains('advanced') || lowerLevel.contains('avanzado')) {
      return AppColors.levelAdvanced;
    }
    return AppColors.primaryPurple;
  }

  @override
  Widget build(BuildContext context) {
    final levelTitle = widget.languageManager.getContentText(
      widget.step.content,
      'text1',
    );
    final description = widget.languageManager.getContentText(
      widget.step.content,
      'text2',
    );
    final journeyTitle = widget.languageManager.getContentText(
      widget.step.content,
      'text3',
    );
    final milestone1 = widget.languageManager.getContentText(
      widget.step.content,
      'text4',
    );
    final milestone2 = widget.languageManager.getContentText(
      widget.step.content,
      'text5',
    );
    final milestone3 = widget.languageManager.getContentText(
      widget.step.content,
      'text6',
    );
    final timelineStart = widget.languageManager.getContentText(
      widget.step.content,
      'text7',
    );
    final timelineEnd = widget.languageManager.getContentText(
      widget.step.content,
      'text8',
    );
    final imageUrl = widget.step.assets['image1'] ?? '';

    return Column(
      children: [
        // Scrollable content
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.space24,
            ),
            child: Column(
              children: [
                const SizedBox(height: AppDimensions.space40),

                // Level badge
                FadeTransition(
                  opacity: _animationController,
                  child: _buildLevelBadge(levelTitle),
                ),

                const SizedBox(height: AppDimensions.space16),

                // Description with bold text
                SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.1),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: _animationController,
                    curve: const Interval(0.2, 1.0, curve: Curves.easeOut),
                  )),
                  child: FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _animationController,
                      curve: const Interval(0.2, 1.0),
                    ),
                    child: _buildDescription(description),
                  ),
                ),

                const SizedBox(height: AppDimensions.space32),

                // Journey graph
                if (imageUrl.isNotEmpty)
                  FadeTransition(
                    opacity: CurvedAnimation(
                      parent: _animationController,
                      curve: const Interval(0.4, 1.0),
                    ),
                    child: _buildJourneyGraph(imageUrl),
                  ),

                const SizedBox(height: AppDimensions.space24),

                // Journey title and milestones
                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _animationController,
                    curve: const Interval(0.6, 1.0),
                  ),
                  child: _buildMilestones(
                    journeyTitle,
                    milestone1,
                    milestone2,
                    milestone3,
                  ),
                ),

                const SizedBox(height: AppDimensions.space24),

                // Timeline
                FadeTransition(
                  opacity: CurvedAnimation(
                    parent: _animationController,
                    curve: const Interval(0.7, 1.0),
                  ),
                  child: _buildTimeline(timelineStart, timelineEnd),
                ),

                const SizedBox(height: AppDimensions.space96),
              ],
            ),
          ),
        ),

        // Bottom button
        _buildBottomButton(),
      ],
    );
  }

  Widget _buildLevelBadge(String levelTitle) {
    final badgeColor = _getLevelColor(levelTitle);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.space16,
        vertical: AppDimensions.space8,
      ),
      decoration: BoxDecoration(
        color: badgeColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusS),
      ),
      child: Text(
        levelTitle,
        style: AppTextStyles.labelMedium.copyWith(
          color: AppColors.white,
        ),
      ),
    );
  }

  Widget _buildDescription(String description) {
    // Parse markdown-style bold text
    final spans = widget.languageManager.parseMarkdownBold(
      description,
      AppTextStyles.bodyLarge,
      AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.w600),
    );

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(children: spans),
    );
  }

  Widget _buildJourneyGraph(String imageUrl) {
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.9,
        maxHeight: 200,
      ),
      child: SvgPicture.network(
        imageUrl,
        fit: BoxFit.contain,
        placeholderBuilder: (context) => const SizedBox(
          height: 200,
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
    );
  }

  Widget _buildMilestones(
    String title,
    String milestone1,
    String milestone2,
    String milestone3,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Text(
          title,
          style: AppTextStyles.titleMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppDimensions.space12),
        // Milestones
        _buildMilestone(milestone1),
        const SizedBox(height: AppDimensions.space8),
        _buildMilestone(milestone2),
        const SizedBox(height: AppDimensions.space8),
        _buildMilestone(milestone3),
      ],
    );
  }

  Widget _buildMilestone(String text) {
    return Row(
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppColors.primaryPurple,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppDimensions.space8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.overline.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeline(String start, String end) {
    return Row(
      children: [
        Text(
          start,
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.symmetric(
              horizontal: AppDimensions.space16,
            ),
            decoration: BoxDecoration(
              color: AppColors.gray300,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ),
        Text(
          end,
          style: AppTextStyles.bodySmall.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.space24),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: PrimaryButton(
          text: widget.ctaText,
          onPressed: widget.onContinue,
        ),
      ),
    );
  }
}
