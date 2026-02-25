class UserProfile {
  final String name;
  final String gender; // 'male' or 'female'
  final double weight; // in kg
  final String activityLevel; // 'sedentary', 'moderate', 'active'
  final int dailyGoalMl;
  final bool onboardingComplete;

  const UserProfile({
    this.name = 'User',
    this.gender = 'male',
    this.weight = 70,
    this.activityLevel = 'moderate',
    this.dailyGoalMl = 2000,
    this.onboardingComplete = false,
  });

  UserProfile copyWith({
    String? name,
    String? gender,
    double? weight,
    String? activityLevel,
    int? dailyGoalMl,
    bool? onboardingComplete,
  }) {
    return UserProfile(
      name: name ?? this.name,
      gender: gender ?? this.gender,
      weight: weight ?? this.weight,
      activityLevel: activityLevel ?? this.activityLevel,
      dailyGoalMl: dailyGoalMl ?? this.dailyGoalMl,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
    );
  }

  /// Calculate recommended daily water intake in ml
  /// Base: weight × 35ml, adjusted for activity level
  static int calculateRecommendedGoal(double weight, String activityLevel) {
    double base = weight * 35;
    switch (activityLevel) {
      case 'active':
        base *= 1.3;
        break;
      case 'moderate':
        base *= 1.15;
        break;
      case 'sedentary':
      default:
        base *= 1.0;
        break;
    }
    // Round to nearest 100
    return ((base / 100).round() * 100).clamp(1000, 5000);
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'gender': gender,
    'weight': weight,
    'activityLevel': activityLevel,
    'dailyGoalMl': dailyGoalMl,
    'onboardingComplete': onboardingComplete,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    name: json['name'] ?? 'User',
    gender: json['gender'] ?? 'male',
    weight: (json['weight'] ?? 70).toDouble(),
    activityLevel: json['activityLevel'] ?? 'moderate',
    dailyGoalMl: json['dailyGoalMl'] ?? 2000,
    onboardingComplete: json['onboardingComplete'] ?? false,
  );
}
