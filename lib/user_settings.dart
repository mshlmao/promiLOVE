class UserSettings {
  double? weightKg;
  int? age;
  double? heightCm;
  String? biologicalSex; // 'male' or 'female'

  bool get isComplete =>
      biologicalSex != null &&
      age != null &&
      weightKg != null &&
      heightCm != null;
}

final UserSettings userSettings = UserSettings();