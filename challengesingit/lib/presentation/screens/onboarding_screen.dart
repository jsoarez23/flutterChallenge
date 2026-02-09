import 'package:flutter/material.dart' hide Step;
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/step.dart';
import '../../data/repositories/onboarding_repository.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/language_manager.dart';
import '../bloc/onboarding_bloc.dart';
import '../bloc/onboarding_event.dart';
import '../bloc/onboarding_state.dart';
import '../widgets/common/progress_indicator_bar.dart';
import '../widgets/step_renderers/list_step_renderer.dart';
import '../widgets/step_renderers/transition_step_renderer.dart';

/// Main onboarding screen
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OnboardingBloc(
        repository: OnboardingRepository(),
      )..add(LoadOnboardingEvent()),
      child: const _OnboardingView(),
    );
  }
}

class _OnboardingView extends StatefulWidget {
  const _OnboardingView();

  @override
  State<_OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<_OnboardingView> {
  final LanguageManager _languageManager = LanguageManager();
  Step? _previousStep;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocConsumer<OnboardingBloc, OnboardingState>(
          listener: (context, state) {
            if (state is OnboardingCompleted) {
              _handleOnboardingCompleted(context, state);
            } else if (state is OnboardingError) {
              _showError(context, state.message);
            }
          },
          builder: (context, state) {
            if (state is OnboardingLoading) {
              return _buildLoading();
            } else if (state is OnboardingStepDisplay) {
              return _buildStepDisplay(context, state);
            } else if (state is OnboardingError) {
              return _buildError(context, state);
            } else if (state is OnboardingCompleted) {
              return _buildCompleted();
            }
            return _buildLoading();
          },
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.primaryPurple,
      ),
    );
  }

  Widget _buildStepDisplay(BuildContext context, OnboardingStepDisplay state) {
    final bloc = context.read<OnboardingBloc>();
    
    // Get CTA text from defaults or step
    String ctaText = 'Continue';
    try {
      final response = bloc.repository.cachedResponse;
      if (response != null) {
        final language = _languageManager.currentLanguage;
        ctaText = response.onboardingFlow.defaults.ctaText[language] 
            ?? response.onboardingFlow.defaults.ctaText['en'] 
            ?? 'Continue';
        
        // Override with step-specific CTA if available
        final stepCta = state.currentStep.ctaText[language] 
            ?? state.currentStep.ctaText['en'];
        if (stepCta != null && stepCta.isNotEmpty) {
          ctaText = stepCta;
        }
      }
    } catch (e) {
      ctaText = 'Continue';
    }

    return Column(
      children: [
        // Progress indicator
        ProgressIndicatorBar(
          currentStep: state.currentStepIndex,
          totalSteps: state.totalSteps,
          progress: state.progress,
        ),

        // Step content with page transition animation
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            transitionBuilder: (child, animation) {
              // Determine slide direction based on navigation
              final isForward = _isForwardNavigation(state.currentStep);
              final slideOffset = isForward 
                  ? const Offset(1.0, 0.0) 
                  : const Offset(-1.0, 0.0);

              return SlideTransition(
                position: Tween<Offset>(
                  begin: slideOffset,
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOutCubic,
                )),
                child: FadeTransition(
                  opacity: animation,
                  child: child,
                ),
              );
            },
            child: _buildStepContent(
              context,
              state.currentStep,
              ctaText,
            ),
          ),
        ),
      ],
    );
  }

  bool _isForwardNavigation(Step currentStep) {
    final isForward = _previousStep == null || 
        currentStep.stepIndex >= _previousStep!.stepIndex;
    _previousStep = currentStep;
    return isForward;
  }

  Widget _buildStepContent(
    BuildContext context,
    Step step,
    String ctaText,
  ) {
    // Use step ID as key to force rebuild when step changes
    final key = ValueKey(step.id);

    if (step is ListStep) {
      return ListStepRenderer(
        key: key,
        step: step,
        languageManager: _languageManager,
        ctaText: ctaText,
        onContinue: (selectedIds) {
          context.read<OnboardingBloc>().add(
                SelectOptionEvent(
                  stepId: step.id,
                  selectedOptionIds: selectedIds,
                ),
              );
        },
      );
    } else if (step is TransitionStep) {
      return TransitionStepRenderer(
        key: key,
        step: step,
        languageManager: _languageManager,
        ctaText: ctaText,
        onContinue: () {
          context.read<OnboardingBloc>().add(NavigateNextEvent());
        },
      );
    }

    return const Center(
      child: Text('Unknown step type'),
    );
  }

  Widget _buildError(BuildContext context, OnboardingError state) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Oops! Something went wrong',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              state.message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                context.read<OnboardingBloc>().add(LoadOnboardingEvent());
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompleted() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.check_circle_outline,
              size: 80,
              color: AppColors.success,
            ),
            const SizedBox(height: 24),
            Text(
              'Onboarding Complete!',
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'You\'re all set to start your English journey.',
              style: Theme.of(context).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _handleOnboardingCompleted(
    BuildContext context,
    OnboardingCompleted state,
  ) {
    // Here you would typically navigate to the next screen
    // or submit data to the backend
    debugPrint('Onboarding completed with answers: ${state.allAnswers}');
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.error,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
