class Budget {
  const Budget({required this.category, required this.limit});

  final String category;
  final double limit;

  Budget copyWith({double? limit}) {
    return Budget(category: category, limit: limit ?? this.limit);
  }

  Map<String, Object?> toJson() => {'category': category, 'limit': limit};

  factory Budget.fromJson(Map<String, Object?> json) {
    return Budget(
      category: json['category'] as String,
      limit: (json['limit'] as num).toDouble(),
    );
  }
}
