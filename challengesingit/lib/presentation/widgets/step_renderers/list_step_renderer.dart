import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../data/models/step.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/constants/app_animations.dart';
import '../../../core/utils/language_manager.dart';
import '../common/option_card.dart';
import '../common/primary_button.dart';

/// Renderer for list-type steps (questions with options)
class ListStepRenderer extends StatefulWidget {
  final ListStep step;
  final LanguageManager languageManager;
  final String ctaText;
  final Function(List<String>) onContinue;

  const ListStepRenderer({
    super.key,
    required this.step,
    required this.languageManager,
    required this.ctaText,
    required this.onContinue,
  });

  @override
  State<ListStepRenderer> createState() => _ListStepRendererState();
}

class _ListStepRendererState extends State<ListStepRenderer>
    with SingleTickerProviderStateMixin {
  final Set<String> _selectedOptionIds = {};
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

  void _handleOptionTap(String optionId) {
    setState(() {
      if (widget.step.selectionLimit == 1) {
        // Single selection
        _selectedOptionIds.clear();
        _selectedOptionIds.add(optionId);
      } else {
        // Multi selection
        if (_selectedOptionIds.contains(optionId)) {
          _selectedOptionIds.remove(optionId);
        } else {
          if (_selectedOptionIds.length < widget.step.selectionLimit) {
            _selectedOptionIds.add(optionId);
          }
        }
      }
    });
  }

  void _handleContinue() {
    if (_selectedOptionIds.isNotEmpty) {
      widget.onContinue(_selectedOptionIds.toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    final questionText = widget.languageManager.getContentText(
      widget.step.content,
      'text1',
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
                const SizedBox(height: AppDimensions.space32),
                
                // Header image
                if (imageUrl.isNotEmpty) ...[
                  FadeTransition(
                    opacity: _animationController,
                    child: _buildHeaderImage(imageUrl),
                  ),
                  const SizedBox(height: AppDimensions.space24),
                ],

                // Question text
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
                    child: Text(
                      questionText,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.headlineMedium,
                    ),
                  ),
                ),
                
                const SizedBox(height: AppDimensions.space32),

                // Options list (one per row)
                _buildOptionsList(),
                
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

  Widget _buildHeaderImage(String imageUrl) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: AppDimensions.headerImageMaxWidth,
        maxHeight: AppDimensions.headerImageMaxHeight,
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

  Widget _buildOptionsList() {
    return Column(
      children: List.generate(
        widget.step.options.length,
        (index) {
          final option = widget.step.options[index];
          final delay = index * 80;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppDimensions.space12),
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.2),
                end: Offset.zero,
              ).animate(CurvedAnimation(
                parent: _animationController,
                curve: Interval(
                  (0.3 + (delay / 1000)).clamp(0.0, 1.0),
                  1.0,
                  curve: Curves.easeOut,
                ),
              )),
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _animationController,
                  curve: Interval(
                    (0.3 + (delay / 1000)).clamp(0.0, 1.0),
                    1.0,
                  ),
                ),
                child: OptionCard(
                  optionId: option.id,
                  text: option.getTranslation(widget.languageManager.currentLanguage),
                  imageUrl: option.imgUrl,
                  isSelected: _selectedOptionIds.contains(option.id),
                  onTap: () => _handleOptionTap(option.id),
                ),
              ),
            ),
          );
        },
      ),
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
          onPressed: _selectedOptionIds.isNotEmpty ? _handleContinue : null,
          isEnabled: _selectedOptionIds.isNotEmpty,
        ),
      ),
    );
  }
}
