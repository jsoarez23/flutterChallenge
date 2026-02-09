import 'step_option.dart';
import 'navigation_rule.dart';

/// Base step class
abstract class Step {
  final String id;
  final int stepIndex;
  final int trackingOrder;
  final String stepType;
  final String componentType;
  final String optionsSourceType;
  final bool skippable;
  final Map<String, String> assets;
  final Map<String, Map<String, String>> content;
  final List<NavigationRule> nextSteps;
  final Map<String, String> ctaText;
  final DateTime created;
  final DateTime lastModified;

  Step({
    required this.id,
    required this.stepIndex,
    required this.trackingOrder,
    required this.stepType,
    required this.componentType,
    required this.optionsSourceType,
    required this.skippable,
    required this.assets,
    required this.content,
    required this.nextSteps,
    required this.ctaText,
    required this.created,
    required this.lastModified,
  });

  factory Step.fromJson(Map<String, dynamic> json) {
    final componentType = json['componentType'] as String;
    
    // Factory method to create appropriate subtype
    switch (componentType) {
      case 'list':
        return ListStep.fromJson(json);
      case 'englishJourney':
        return TransitionStep.fromJson(json);
      default:
        throw Exception('Unknown component type: $componentType');
    }
  }

  Map<String, dynamic> toJson();

  /// Get content for specific language
  Map<String, String>? getContent(String language) {
    return content[language];
  }

  /// Get text by key and language
  String? getText(String language, String key) {
    return content[language]?[key];
  }
}

/// List step (question with options)
class ListStep extends Step {
  final String? questionTopic;
  final int selectionLimit;
  final List<StepOption> options;

  ListStep({
    required super.id,
    required super.stepIndex,
    required super.trackingOrder,
    required super.stepType,
    required super.componentType,
    required super.optionsSourceType,
    required super.skippable,
    required super.assets,
    required super.content,
    required super.nextSteps,
    required super.ctaText,
    required super.created,
    required super.lastModified,
    this.questionTopic,
    required this.selectionLimit,
    required this.options,
  });

  factory ListStep.fromJson(Map<String, dynamic> json) {
    return ListStep(
      id: json['_id'] as String,
      stepIndex: json['stepIndex'] as int,
      trackingOrder: json['trackingOrder'] as int,
      stepType: json['stepType'] as String,
      componentType: json['componentType'] as String,
      optionsSourceType: json['optionsSourceType'] as String,
      skippable: json['skippable'] as bool,
      assets: Map<String, String>.from(json['assets'] as Map),
      content: (json['content'] as Map).map(
        (key, value) => MapEntry(
          key.toString(),
          Map<String, String>.from(value as Map),
        ),
      ),
      nextSteps: (json['nextSteps'] as List)
          .map((rule) => NavigationRule.fromJson(rule as Map<String, dynamic>))
          .toList(),
      ctaText: json['ctaText'] != null 
          ? Map<String, String>.from(json['ctaText'] as Map)
          : {},
      created: DateTime.parse(json['created'] as String),
      lastModified: DateTime.parse(json['lastModified'] as String),
      questionTopic: json['questionTopic'] as String?,
      selectionLimit: json['selectionLimit'] as int,
      options: (json['options'] as List)
          .map((option) => StepOption.fromJson(option as Map<String, dynamic>))
          .toList(),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'stepIndex': stepIndex,
      'trackingOrder': trackingOrder,
      'stepType': stepType,
      'componentType': componentType,
      'optionsSourceType': optionsSourceType,
      'skippable': skippable,
      'assets': assets,
      'content': content,
      'nextSteps': nextSteps.map((rule) => rule.toJson()).toList(),
      'ctaText': ctaText,
      'created': created.toIso8601String(),
      'lastModified': lastModified.toIso8601String(),
      'questionTopic': questionTopic,
      'selectionLimit': selectionLimit,
      'options': options.map((option) => option.toJson()).toList(),
    };
  }
}

/// Transition step (informational screen)
class TransitionStep extends Step {
  TransitionStep({
    required super.id,
    required super.stepIndex,
    required super.trackingOrder,
    required super.stepType,
    required super.componentType,
    required super.optionsSourceType,
    required super.skippable,
    required super.assets,
    required super.content,
    required super.nextSteps,
    required super.ctaText,
    required super.created,
    required super.lastModified,
  });

  factory TransitionStep.fromJson(Map<String, dynamic> json) {
    return TransitionStep(
      id: json['_id'] as String,
      stepIndex: json['stepIndex'] as int,
      trackingOrder: json['trackingOrder'] as int,
      stepType: json['stepType'] as String,
      componentType: json['componentType'] as String,
      optionsSourceType: json['optionsSourceType'] as String,
      skippable: json['skippable'] as bool,
      assets: Map<String, String>.from(json['assets'] as Map),
      content: (json['content'] as Map).map(
        (key, value) => MapEntry(
          key.toString(),
          Map<String, String>.from(value as Map),
        ),
      ),
      nextSteps: (json['nextSteps'] as List)
          .map((rule) => NavigationRule.fromJson(rule as Map<String, dynamic>))
          .toList(),
      ctaText: json['ctaText'] != null 
          ? Map<String, String>.from(json['ctaText'] as Map)
          : {},
      created: DateTime.parse(json['created'] as String),
      lastModified: DateTime.parse(json['lastModified'] as String),
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'stepIndex': stepIndex,
      'trackingOrder': trackingOrder,
      'stepType': stepType,
      'componentType': componentType,
      'optionsSourceType': optionsSourceType,
      'skippable': skippable,
      'assets': assets,
      'content': content,
      'nextSteps': nextSteps.map((rule) => rule.toJson()).toList(),
      'ctaText': ctaText,
      'created': created.toIso8601String(),
      'lastModified': lastModified.toIso8601String(),
    };
  }
}
