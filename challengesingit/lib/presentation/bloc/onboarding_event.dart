import 'package:equatable/equatable.dart';

/// Onboarding events
abstract class OnboardingEvent extends Equatable {
  const OnboardingEvent();

  @override
  List<Object?> get props => [];
}

/// Load onboarding configuration
class LoadOnboardingEvent extends OnboardingEvent {}

/// Select option(s) and navigate to next step
class SelectOptionEvent extends OnboardingEvent {
  final String stepId;
  final List<String> selectedOptionIds;

  const SelectOptionEvent({
    required this.stepId,
    required this.selectedOptionIds,
  });

  @override
  List<Object?> get props => [stepId, selectedOptionIds];
}

/// Navigate to next step (for transition steps)
class NavigateNextEvent extends OnboardingEvent {}

/// Navigate to previous step
class NavigateBackEvent extends OnboardingEvent {}
