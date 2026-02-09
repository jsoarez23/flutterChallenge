import 'package:equatable/equatable.dart';
import '../../data/models/step.dart';

/// Onboarding states
abstract class OnboardingState extends Equatable {
  const OnboardingState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class OnboardingInitial extends OnboardingState {}

/// Loading configuration
class OnboardingLoading extends OnboardingState {}

/// Configuration loaded, displaying a step
class OnboardingStepDisplay extends OnboardingState {
  final Step currentStep;
  final int currentStepIndex;
  final int totalSteps;
  final bool canGoBack;
  final double progress;

  const OnboardingStepDisplay({
    required this.currentStep,
    required this.currentStepIndex,
    required this.totalSteps,
    required this.canGoBack,
    required this.progress,
  });

  @override
  List<Object?> get props => [
        currentStep,
        currentStepIndex,
        totalSteps,
        canGoBack,
        progress,
      ];
}

/// Onboarding completed
class OnboardingCompleted extends OnboardingState {
  final Map<String, List<String>> allAnswers;

  const OnboardingCompleted({required this.allAnswers});

  @override
  List<Object?> get props => [allAnswers];
}

/// Error state
class OnboardingError extends OnboardingState {
  final String message;

  const OnboardingError({required this.message});

  @override
  List<Object?> get props => [message];
}
