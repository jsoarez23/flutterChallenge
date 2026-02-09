import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/step.dart';
import '../../data/models/onboarding_response.dart';
import '../../data/repositories/onboarding_repository.dart';
import 'onboarding_event.dart';
import 'onboarding_state.dart';

/// BLoC for managing onboarding flow
class OnboardingBloc extends Bloc<OnboardingEvent, OnboardingState> {
  final OnboardingRepository repository;
  
  // State management
  OnboardingResponse? _response;
  final List<Step> _stepHistory = [];
  final Map<String, List<String>> _answers = {};
  int _currentStepIndex = 0;

  OnboardingBloc({required this.repository}) : super(OnboardingInitial()) {
    on<LoadOnboardingEvent>(_onLoadOnboarding);
    on<SelectOptionEvent>(_onSelectOption);
    on<NavigateNextEvent>(_onNavigateNext);
    on<NavigateBackEvent>(_onNavigateBack);
  }

  /// Load onboarding configuration
  Future<void> _onLoadOnboarding(
    LoadOnboardingEvent event,
    Emitter<OnboardingState> emit,
  ) async {
    emit(OnboardingLoading());

    try {
      // Load configuration
      _response = await repository.loadConfig();

      // Get first step
      final firstStep = _response!.onboardingFlow.firstStep;
      if (firstStep == null) {
        emit(const OnboardingError(message: 'No steps found in configuration'));
        return;
      }

      // Initialize step history
      _stepHistory.clear();
      _stepHistory.add(firstStep);
      _currentStepIndex = 0;

      // Emit display state
      emit(OnboardingStepDisplay(
        currentStep: firstStep,
        currentStepIndex: 1,
        totalSteps: _response!.onboardingFlow.steps.length,
        canGoBack: false,
        progress: 0.0,
      ));
    } catch (e) {
      emit(OnboardingError(message: 'Failed to load onboarding: $e'));
    }
  }

  /// Handle option selection and navigation
  Future<void> _onSelectOption(
    SelectOptionEvent event,
    Emitter<OnboardingState> emit,
  ) async {
    if (_response == null) return;

    try {
      // Save answer
      _answers[event.stepId] = event.selectedOptionIds;

      // Get current step
      final currentStep = _stepHistory[_currentStepIndex];

      // Evaluate next step
      final nextStep = _evaluateNextStep(currentStep);

      if (nextStep == null) {
        // Onboarding completed
        emit(OnboardingCompleted(allAnswers: _answers));
        return;
      }

      // Add to history and navigate
      _stepHistory.add(nextStep);
      _currentStepIndex++;

      emit(OnboardingStepDisplay(
        currentStep: nextStep,
        currentStepIndex: _currentStepIndex + 1,
        totalSteps: _response!.onboardingFlow.steps.length,
        canGoBack: _currentStepIndex > 0,
        progress: (_currentStepIndex + 1) / _response!.onboardingFlow.steps.length,
      ));
    } catch (e) {
      emit(OnboardingError(message: 'Navigation failed: $e'));
    }
  }

  /// Navigate to next step (for transition steps without options)
  Future<void> _onNavigateNext(
    NavigateNextEvent event,
    Emitter<OnboardingState> emit,
  ) async {
    if (_response == null) return;

    try {
      final currentStep = _stepHistory[_currentStepIndex];

      // For transition steps, just move to next step
      final nextStep = _evaluateNextStep(currentStep);

      if (nextStep == null) {
        // Onboarding completed
        emit(OnboardingCompleted(allAnswers: _answers));
        return;
      }

      // Add to history and navigate
      _stepHistory.add(nextStep);
      _currentStepIndex++;

      emit(OnboardingStepDisplay(
        currentStep: nextStep,
        currentStepIndex: _currentStepIndex + 1,
        totalSteps: _response!.onboardingFlow.steps.length,
        canGoBack: _currentStepIndex > 0,
        progress: (_currentStepIndex + 1) / _response!.onboardingFlow.steps.length,
      ));
    } catch (e) {
      emit(OnboardingError(message: 'Navigation failed: $e'));
    }
  }

  /// Navigate to previous step
  Future<void> _onNavigateBack(
    NavigateBackEvent event,
    Emitter<OnboardingState> emit,
  ) async {
    if (_currentStepIndex > 0 && _response != null) {
      _currentStepIndex--;
      final previousStep = _stepHistory[_currentStepIndex];

      emit(OnboardingStepDisplay(
        currentStep: previousStep,
        currentStepIndex: _currentStepIndex + 1,
        totalSteps: _response!.onboardingFlow.steps.length,
        canGoBack: _currentStepIndex > 0,
        progress: (_currentStepIndex + 1) / _response!.onboardingFlow.steps.length,
      ));
    }
  }

  /// Evaluate next step based on current step and answers
  Step? _evaluateNextStep(Step currentStep) {
    if (_response == null) return null;

    // Check navigation rules
    for (final rule in currentStep.nextSteps) {
      if (rule.matches(_answers)) {
        return _response!.onboardingFlow.getStepById(rule.nextStepId);
      }
    }

    // No matching rule found
    return null;
  }
}
