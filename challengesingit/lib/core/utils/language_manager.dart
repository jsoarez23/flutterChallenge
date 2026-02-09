import 'dart:io';
import 'package:flutter/material.dart';

/// Manages language selection and translation retrieval
class LanguageManager {
  late String _currentLanguage;

  LanguageManager() {
    _currentLanguage = _getDeviceLanguage();
  }

  /// Get device language
  String _getDeviceLanguage() {
    try {
      final locale = Platform.localeName;
      // Extract language code (e.g., "en_US" -> "en")
      final languageCode = locale.split('_').first.toLowerCase();
      
      // Supported languages from JSON
      const supportedLanguages = [
        'en', 'es', 'pt', 'ko', 'ar', 'he', 
        'de', 'fr', 'it', 'ru', 'vi', 'az'
      ];
      
      // Return language if supported, otherwise default to English
      return supportedLanguages.contains(languageCode) ? languageCode : 'en';
    } catch (e) {
      return 'en'; // Default to English
    }
  }

  /// Get current language
  String get currentLanguage => _currentLanguage;

  /// Set language
  void setLanguage(String language) {
    _currentLanguage = language;
  }

  /// Get translation from map with fallback
  String getTranslation(Map<String, dynamic> translations) {
    // Try current language
    if (translations.containsKey(_currentLanguage)) {
      return translations[_currentLanguage].toString();
    }

    // Fallback to English
    if (translations.containsKey('en')) {
      return translations['en'].toString();
    }

    // Fallback to first available
    if (translations.isNotEmpty) {
      return translations.values.first.toString();
    }

    return '';
  }

  /// Get text from content map
  String getContentText(Map<String, Map<String, String>> content, String key) {
    // Try current language
    if (content.containsKey(_currentLanguage)) {
      final languageContent = content[_currentLanguage];
      if (languageContent != null && languageContent.containsKey(key)) {
        return languageContent[key]!;
      }
    }

    // Fallback to English
    if (content.containsKey('en')) {
      final englishContent = content['en'];
      if (englishContent != null && englishContent.containsKey(key)) {
        return englishContent[key]!;
      }
    }

    return '';
  }

  /// Parse markdown-style bold (text with *bold*)
  List<TextSpan> parseMarkdownBold(String text, TextStyle normalStyle, TextStyle boldStyle) {
    final List<TextSpan> spans = [];
    final regex = RegExp(r'\*([^*]+)\*');
    
    int lastEnd = 0;
    for (final match in regex.allMatches(text)) {
      // Add normal text before match
      if (match.start > lastEnd) {
        spans.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: normalStyle,
        ));
      }
      
      // Add bold text
      spans.add(TextSpan(
        text: match.group(1),
        style: boldStyle,
      ));
      
      lastEnd = match.end;
    }
    
    // Add remaining text
    if (lastEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastEnd),
        style: normalStyle,
      ));
    }
    
    return spans.isEmpty ? [TextSpan(text: text, style: normalStyle)] : spans;
  }
}
