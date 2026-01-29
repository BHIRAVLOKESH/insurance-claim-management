class Settlement {
  final String id;
  final double amount;
  final DateTime date;
  final String paymentMethod;
  final String referenceNumber;

  Settlement({
    required this.id,
    required this.amount,
    required this.date,
    required this.paymentMethod,
    required this.referenceNumber,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'date': date.toIso8601String(),
        'paymentMethod': paymentMethod,
        'referenceNumber': referenceNumber,
      };

  factory Settlement.fromJson(Map<String, dynamic> json) => Settlement(
        id: json['id'],
        amount: json['amount'].toDouble(),
        date: DateTime.parse(json['date']),
        paymentMethod: json['paymentMethod'],
        referenceNumber: json['referenceNumber'],
      );

  Settlement copyWith({
    String? id,
    double? amount,
    DateTime? date,
    String? paymentMethod,
    String? referenceNumber,
  }) {
    return Settlement(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      referenceNumber: referenceNumber ?? this.referenceNumber,
    );
  }
}
