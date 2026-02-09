/// Navigation rule for conditional step routing
class NavigationRule {
  final String id;
  final List<Condition> conditions;
  final String nextStepId;

  NavigationRule({
    required this.id,
    required this.conditions,
    required this.nextStepId,
  });

  factory NavigationRule.fromJson(Map<String, dynamic> json) {
    return NavigationRule(
      id: json['_id'] as String,
      conditions: (json['conditions'] as List)
          .map((condition) => Condition.fromJson(condition as Map<String, dynamic>))
          .toList(),
      nextStepId: json['nextStepId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'conditions': conditions.map((c) => c.toJson()).toList(),
      'nextStepId': nextStepId,
    };
  }

  /// Check if this rule matches the given answers
  bool matches(Map<String, List<String>> answers) {
    if (conditions.isEmpty) return true; // No conditions = always match
    
    // All conditions must match (AND logic)
    for (final condition in conditions) {
      final selectedOptions = answers[condition.stepId];
      if (selectedOptions == null || !selectedOptions.contains(condition.optionId)) {
        return false;
      }
    }
    return true;
  }
}

/// Condition for navigation rule
class Condition {
  final String id;
  final String stepId;
  final String optionId;

  Condition({
    required this.id,
    required this.stepId,
    required this.optionId,
  });

  factory Condition.fromJson(Map<String, dynamic> json) {
    return Condition(
      id: json['_id'] as String,
      stepId: json['stepId'] as String,
      optionId: json['optionId'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'stepId': stepId,
      'optionId': optionId,
    };
  }
}
