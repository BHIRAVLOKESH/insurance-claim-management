class Advance {
  final String id;
  final double amount;
  final DateTime date;
  final String referenceNumber;

  Advance({
    required this.id,
    required this.amount,
    required this.date,
    required this.referenceNumber,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'amount': amount,
        'date': date.toIso8601String(),
        'referenceNumber': referenceNumber,
      };

  factory Advance.fromJson(Map<String, dynamic> json) => Advance(
        id: json['id'],
        amount: json['amount'].toDouble(),
        date: DateTime.parse(json['date']),
        referenceNumber: json['referenceNumber'],
      );

  Advance copyWith({
    String? id,
    double? amount,
    DateTime? date,
    String? referenceNumber,
  }) {
    return Advance(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      referenceNumber: referenceNumber ?? this.referenceNumber,
    );
  }
}
