import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/onboarding_response.dart';

/// Repository for loading and managing onboarding configuration
class OnboardingRepository {
  OnboardingResponse? _cachedResponse;

  /// Get cached response (public getter)
  OnboardingResponse? get cachedResponse => _cachedResponse;

  /// Load onboarding configuration from local JSON file
  Future<OnboardingResponse> loadConfig() async {
    // Return cached if available
    if (_cachedResponse != null) {
      return _cachedResponse!;
    }

    try {
      // Load JSON from assets
      final jsonString = await rootBundle.loadString(
        'docs/Assets/InitOnboardingResponse - Truncated.json',
      );

      // Parse JSON
      final jsonData = json.decode(jsonString) as Map<String, dynamic>;

      // Create response object
      final response = OnboardingResponse.fromJson(jsonData);

      // Cache for future use
      _cachedResponse = response;

      return response;
    } catch (e) {
      throw Exception('Failed to load onboarding config: $e');
    }
  }

  /// Clear cached configuration
  void clearCache() {
    _cachedResponse = null;
  }

  /// Get step by ID from cached configuration
  dynamic getStepById(String stepId) {
    if (_cachedResponse == null) {
      throw Exception('Configuration not loaded. Call loadConfig() first.');
    }
    return _cachedResponse!.onboardingFlow.getStepById(stepId);
  }
}
