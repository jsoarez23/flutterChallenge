import 'step.dart';

/// Onboarding flow configuration
class OnboardingFlow {
  final String id;
  final FlowDefaults defaults;
  final LevelConfig levelConfig;
  final List<Step> steps;
  final DateTime created;
  final DateTime lastModified;

  OnboardingFlow({
    required this.id,
    required this.defaults,
    required this.levelConfig,
    required this.steps,
    required this.created,
    required this.lastModified,
  });

  factory OnboardingFlow.fromJson(Map<String, dynamic> json) {
    return OnboardingFlow(
      id: json['_id'] as String,
      defaults: FlowDefaults.fromJson(json['defaults'] as Map<String, dynamic>),
      levelConfig: LevelConfig.fromJson(json['levelConfig'] as Map<String, dynamic>),
      steps: (json['steps'] as List)
          .map((stepJson) => Step.fromJson(stepJson as Map<String, dynamic>))
          .toList(),
      created: DateTime.parse(json['created'] as String),
      lastModified: DateTime.parse(json['lastModified'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'defaults': defaults.toJson(),
      'levelConfig': levelConfig.toJson(),
      'steps': steps.map((step) => step.toJson()).toList(),
      'created': created.toIso8601String(),
      'lastModified': lastModified.toIso8601String(),
    };
  }

  /// Get step by ID
  Step? getStepById(String stepId) {
    try {
      return steps.firstWhere((step) => step.id == stepId);
    } catch (e) {
      return null;
    }
  }

  /// Get first step
  Step? get firstStep => steps.isNotEmpty ? steps.first : null;
}

class FlowDefaults {
  final Map<String, String> ctaText;
  final Map<String, String> skipText;

  FlowDefaults({
    required this.ctaText,
    required this.skipText,
  });

  factory FlowDefaults.fromJson(Map<String, dynamic> json) {
    return FlowDefaults(
      ctaText: Map<String, String>.from(json['ctaText'] as Map),
      skipText: Map<String, String>.from(json['skipText'] as Map),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ctaText': ctaText,
      'skipText': skipText,
    };
  }
}

class LevelConfig {
  final Map<String, int> wordsThreshold;
  final double levelThreshold;

  LevelConfig({
    required this.wordsThreshold,
    required this.levelThreshold,
  });

  factory LevelConfig.fromJson(Map<String, dynamic> json) {
    return LevelConfig(
      wordsThreshold: Map<String, int>.from(json['wordsThreshold'] as Map),
      levelThreshold: (json['levelThreshold'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'wordsThreshold': wordsThreshold,
      'levelThreshold': levelThreshold,
    };
  }
}
