class WaterIntake {
  final DateTime date;
  final int amount;
  final int dailyGoal;

  WaterIntake({
    required this.date,
    required this.amount,
    this.dailyGoal = 2000,
  });

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'amount': amount,
    'dailyGoal': dailyGoal,
  };

  factory WaterIntake.fromJson(Map<String, dynamic> json) => WaterIntake(
    date: DateTime.parse(json['date']),
    amount: json['amount'],
    dailyGoal: json['dailyGoal'] ?? 2000,
  );

  WaterIntake copyWith({
    DateTime? date,
    int? amount,
    int? dailyGoal,
  }) {
    return WaterIntake(
      date: date ?? this.date,
      amount: amount ?? this.amount,
      dailyGoal: dailyGoal ?? this.dailyGoal,
    );
  }
}