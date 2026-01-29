class Bill {
  final String id;
  final String description;
  final double amount;
  final DateTime date;
  final String category;

  Bill({
    required this.id,
    required this.description,
    required this.amount,
    required this.date,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'description': description,
        'amount': amount,
        'date': date.toIso8601String(),
        'category': category,
      };

  factory Bill.fromJson(Map<String, dynamic> json) => Bill(
        id: json['id'],
        description: json['description'],
        amount: json['amount'].toDouble(),
        date: DateTime.parse(json['date']),
        category: json['category'],
      );

  Bill copyWith({
    String? id,
    String? description,
    double? amount,
    DateTime? date,
    String? category,
  }) {
    return Bill(
      id: id ?? this.id,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      category: category ?? this.category,
    );
  }
}
