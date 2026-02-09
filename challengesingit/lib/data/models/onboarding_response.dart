import 'onboarding_flow.dart';

/// Root response from onboarding initialization API
class OnboardingResponse {
  final String message;
  final String status;
  final UserDetails userDetails;
  final OnboardingFlow onboardingFlow;
  final ExperimentMetadata experimentMetadata;

  OnboardingResponse({
    required this.message,
    required this.status,
    required this.userDetails,
    required this.onboardingFlow,
    required this.experimentMetadata,
  });

  factory OnboardingResponse.fromJson(Map<String, dynamic> json) {
    return OnboardingResponse(
      message: json['message'] as String,
      status: json['status'] as String,
      userDetails: UserDetails.fromJson(json['userDetails'] as Map<String, dynamic>),
      onboardingFlow: OnboardingFlow.fromJson(json['onboardingFlow'] as Map<String, dynamic>),
      experimentMetadata: ExperimentMetadata.fromJson(json['experimentMetadata'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'status': status,
      'userDetails': userDetails.toJson(),
      'onboardingFlow': onboardingFlow.toJson(),
      'experimentMetadata': experimentMetadata.toJson(),
    };
  }
}

class UserDetails {
  final String userId;
  final String leadInfoId;
  final String systemLanguage;

  UserDetails({
    required this.userId,
    required this.leadInfoId,
    required this.systemLanguage,
  });

  factory UserDetails.fromJson(Map<String, dynamic> json) {
    return UserDetails(
      userId: json['userId'] as String,
      leadInfoId: json['leadInfoId'] as String,
      systemLanguage: json['systemLanguage'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'leadInfoId': leadInfoId,
      'systemLanguage': systemLanguage,
    };
  }
}

class ExperimentMetadata {
  final String experimentName;
  final String groupName;
  final String ruleID;
  final String provider;
  final Map<String, dynamic> parameters;

  ExperimentMetadata({
    required this.experimentName,
    required this.groupName,
    required this.ruleID,
    required this.provider,
    required this.parameters,
  });

  factory ExperimentMetadata.fromJson(Map<String, dynamic> json) {
    return ExperimentMetadata(
      experimentName: json['experimentName'] as String,
      groupName: json['groupName'] as String,
      ruleID: json['ruleID'] as String,
      provider: json['provider'] as String,
      parameters: json['parameters'] as Map<String, dynamic>,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'experimentName': experimentName,
      'groupName': groupName,
      'ruleID': ruleID,
      'provider': provider,
      'parameters': parameters,
    };
  }
}
