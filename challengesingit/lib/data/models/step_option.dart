/// Step option for list-type steps
class StepOption {
  final String id;
  final String stepId;
  final String value;
  final String imgUrl;
  final List<String> dependencyOptionsId;
  final Map<String, String> translations;
  final int optionIndex;
  final bool isActive;
  final DateTime created;
  final DateTime lastModified;

  StepOption({
    required this.id,
    required this.stepId,
    required this.value,
    required this.imgUrl,
    required this.dependencyOptionsId,
    required this.translations,
    required this.optionIndex,
    required this.isActive,
    required this.created,
    required this.lastModified,
  });

  factory StepOption.fromJson(Map<String, dynamic> json) {
    return StepOption(
      id: json['_id'] as String,
      stepId: json['stepId'] as String,
      value: json['value'] as String,
      imgUrl: json['imgUrl'] as String,
      dependencyOptionsId: List<String>.from(json['dependencyOptionsId'] as List),
      translations: Map<String, String>.from(json['translations'] as Map),
      optionIndex: json['optionIndex'] as int,
      isActive: json['isActive'] as bool,
      created: DateTime.parse(json['created'] as String),
      lastModified: DateTime.parse(json['lastModified'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'stepId': stepId,
      'value': value,
      'imgUrl': imgUrl,
      'dependencyOptionsId': dependencyOptionsId,
      'translations': translations,
      'optionIndex': optionIndex,
      'isActive': isActive,
      'created': created.toIso8601String(),
      'lastModified': lastModified.toIso8601String(),
    };
  }

  /// Get translation for specific language with fallback to English
  String getTranslation(String language) {
    return translations[language] ?? translations['en'] ?? value;
  }
}
