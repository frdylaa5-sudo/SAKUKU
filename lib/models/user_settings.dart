class UserSettings {
  final int? id;
  final String userName;
  final int monthlyBudget; // in Rupiah
  final String? nextAllowanceDate; // YYYY-MM-DD
  final String themeMode; // 'light' or 'dark'

  UserSettings({
    this.id,
    required this.userName,
    required this.monthlyBudget,
    this.nextAllowanceDate,
    required this.themeMode,
  });

  factory UserSettings.fromMap(Map<String, dynamic> map) {
    return UserSettings(
      id: map['id'] as int?,
      userName: map['user_name'] as String,
      monthlyBudget: map['monthly_budget'] as int,
      nextAllowanceDate: map['next_allowance_date'] as String?,
      themeMode: map['theme_mode'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'user_name': userName,
      'monthly_budget': monthlyBudget,
      'next_allowance_date': nextAllowanceDate,
      'theme_mode': themeMode,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }
}
