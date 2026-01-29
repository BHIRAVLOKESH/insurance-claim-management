import 'bill.dart';
import 'advance.dart';
import 'settlement.dart';

enum ClaimStatus {
  draft,
  submitted,
  approved,
  rejected,
  partiallySettled,
  fullySettled,
}

class Claim {
  final String id;
  final String patientName;
  final String patientId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ClaimStatus status;
  final List<Bill> bills;
  final List<Advance> advances;
  final List<Settlement> settlements;

  Claim({
    required this.id,
    required this.patientName,
    required this.patientId,
    required this.createdAt,
    required this.updatedAt,
    this.status = ClaimStatus.draft,
    this.bills = const [],
    this.advances = const [],
    this.settlements = const [],
  });

  double get totalBillAmount => bills.fold(0, (sum, item) => sum + item.amount);
  double get totalAdvanceAmount => advances.fold(0, (sum, item) => sum + item.amount);
  double get totalSettlementAmount => settlements.fold(0, (sum, item) => sum + item.amount);
  
  double get pendingAmount {
    return totalBillAmount - totalAdvanceAmount - totalSettlementAmount;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'patientName': patientName,
        'patientId': patientId,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'status': status.name,
        'bills': bills.map((x) => x.toJson()).toList(),
        'advances': advances.map((x) => x.toJson()).toList(),
        'settlements': settlements.map((x) => x.toJson()).toList(),
      };

  factory Claim.fromJson(Map<String, dynamic> json) => Claim(
        id: json['id'],
        patientName: json['patientName'],
        patientId: json['patientId'],
        createdAt: DateTime.parse(json['createdAt']),
        updatedAt: DateTime.parse(json['updatedAt']),
        status: ClaimStatus.values.byName(json['status']),
        bills: List<Bill>.from(json['bills'].map((x) => Bill.fromJson(x))),
        advances: List<Advance>.from(json['advances'].map((x) => Advance.fromJson(x))),
        settlements: List<Settlement>.from(json['settlements'].map((x) => Settlement.fromJson(x))),
      );

  Claim copyWith({
    String? id,
    String? patientName,
    String? patientId,
    DateTime? createdAt,
    DateTime? updatedAt,
    ClaimStatus? status,
    List<Bill>? bills,
    List<Advance>? advances,
    List<Settlement>? settlements,
  }) {
    return Claim(
      id: id ?? this.id,
      patientName: patientName ?? this.patientName,
      patientId: patientId ?? this.patientId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      bills: bills ?? this.bills,
      advances: advances ?? this.advances,
      settlements: settlements ?? this.settlements,
    );
  }
}
