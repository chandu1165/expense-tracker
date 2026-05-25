enum TransactionType { expense, income }

class MoneyTransaction {
  const MoneyTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.paymentMethod,
    required this.notes,
    required this.type,
  });

  final String id;
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final String paymentMethod;
  final String notes;
  final TransactionType type;

  MoneyTransaction copyWith({
    String? id,
    String? title,
    double? amount,
    String? category,
    DateTime? date,
    String? paymentMethod,
    String? notes,
    TransactionType? type,
  }) {
    return MoneyTransaction(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
      type: type ?? this.type,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'category': category,
    'date': date.toIso8601String(),
    'paymentMethod': paymentMethod,
    'notes': notes,
    'type': type.name,
  };

  factory MoneyTransaction.fromJson(Map<String, Object?> json) {
    return MoneyTransaction(
      id: json['id'] as String,
      title: json['title'] as String,
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      paymentMethod: json['paymentMethod'] as String,
      notes: json['notes'] as String? ?? '',
      type: TransactionType.values.byName(json['type'] as String),
    );
  }
}
