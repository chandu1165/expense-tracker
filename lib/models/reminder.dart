class AppReminder {
  const AppReminder({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.amount,
    required this.note,
    required this.isDone,
  });

  final String id;
  final String title;
  final DateTime dueDate;
  final double amount;
  final String note;
  final bool isDone;

  AppReminder copyWith({
    String? title,
    DateTime? dueDate,
    double? amount,
    String? note,
    bool? isDone,
  }) {
    return AppReminder(
      id: id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'dueDate': dueDate.toIso8601String(),
    'amount': amount,
    'note': note,
    'isDone': isDone,
  };

  factory AppReminder.fromJson(Map<String, Object?> json) {
    return AppReminder(
      id: json['id'] as String,
      title: json['title'] as String,
      dueDate: DateTime.parse(json['dueDate'] as String),
      amount: (json['amount'] as num).toDouble(),
      note: json['note'] as String? ?? '',
      isDone: json['isDone'] as bool? ?? false,
    );
  }
}
