import 'package:flutter/foundation.dart';
import '../models/claim.dart';
import '../models/bill.dart';
import '../models/advance.dart';
import '../models/settlement.dart';
import 'package:uuid/uuid.dart';

class ClaimProvider with ChangeNotifier {
  final List<Claim> _claims = [];
  final _uuid = const Uuid();

  List<Claim> get claims => [..._claims];

  void addClaim(String patientName, String patientId) {
    final newClaim = Claim(
      id: _uuid.v4(),
      patientName: patientName,
      patientId: patientId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _claims.add(newClaim);
    notifyListeners();
  }

  void updateClaimStatus(String claimId, ClaimStatus newStatus) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      _claims[index] = _claims[index].copyWith(
        status: newStatus,
        updatedAt: DateTime.now(),
      );
      notifyListeners();
    }
  }

  void addBill(String claimId, String description, double amount, String category) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      final bill = Bill(
        id: _uuid.v4(),
        description: description,
        amount: amount,
        date: DateTime.now(),
        category: category,
      );
      final updatedBills = [..._claims[index].bills, bill];
      _claims[index] = _claims[index].copyWith(
        bills: updatedBills,
        updatedAt: DateTime.now(),
      );
      _autoUpdateStatus(index);
      notifyListeners();
    }
  }

  void updateBill(String claimId, String billId, String description, double amount, String category) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      final billIndex = _claims[index].bills.indexWhere((b) => b.id == billId);
      if (billIndex != -1) {
        _claims[index].bills[billIndex] = _claims[index].bills[billIndex].copyWith(
          description: description,
          amount: amount,
          category: category,
        );
        _claims[index] = _claims[index].copyWith(updatedAt: DateTime.now());
        _autoUpdateStatus(index);
        notifyListeners();
      }
    }
  }

  void addAdvance(String claimId, double amount, String ref) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      final advance = Advance(
        id: _uuid.v4(),
        amount: amount,
        date: DateTime.now(),
        referenceNumber: ref,
      );
      final updatedAdvances = [..._claims[index].advances, advance];
      _claims[index] = _claims[index].copyWith(
        advances: updatedAdvances,
        updatedAt: DateTime.now(),
      );
      _autoUpdateStatus(index);
      notifyListeners();
    }
  }

  void addSettlement(String claimId, double amount, String method, String ref) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      final settlement = Settlement(
        id: _uuid.v4(),
        amount: amount,
        date: DateTime.now(),
        paymentMethod: method,
        referenceNumber: ref,
      );
      final updatedSettlements = [..._claims[index].settlements, settlement];
      _claims[index] = _claims[index].copyWith(
        settlements: updatedSettlements,
        updatedAt: DateTime.now(),
      );
      _autoUpdateStatus(index);
      notifyListeners();
    }
  }

  void _autoUpdateStatus(int index) {
    final claim = _claims[index];
    if (claim.status == ClaimStatus.draft || claim.status == ClaimStatus.rejected) return;

    if (claim.pendingAmount <= 0 && claim.totalBillAmount > 0) {
      _claims[index] = _claims[index].copyWith(status: ClaimStatus.fullySettled);
    } else if (claim.totalSettlementAmount > 0 || claim.totalAdvanceAmount > 0) {
      _claims[index] = _claims[index].copyWith(status: ClaimStatus.partiallySettled);
    } else if (claim.status == ClaimStatus.partiallySettled && claim.totalSettlementAmount == 0 && claim.totalAdvanceAmount == 0) {
      _claims[index] = _claims[index].copyWith(status: ClaimStatus.approved);
    }
  }

  void deleteBill(String claimId, String billId) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      _claims[index].bills.removeWhere((b) => b.id == billId);
      _claims[index] = _claims[index].copyWith(
        updatedAt: DateTime.now(),
      );
      _autoUpdateStatus(index);
      notifyListeners();
    }
  }

  void deleteAdvance(String claimId, String advanceId) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      _claims[index].advances.removeWhere((a) => a.id == advanceId);
      _claims[index] = _claims[index].copyWith(
        updatedAt: DateTime.now(),
      );
      _autoUpdateStatus(index);
      notifyListeners();
    }
  }

  void deleteSettlement(String claimId, String settlementId) {
    final index = _claims.indexWhere((c) => c.id == claimId);
    if (index != -1) {
      _claims[index].settlements.removeWhere((s) => s.id == settlementId);
      _claims[index] = _claims[index].copyWith(
        updatedAt: DateTime.now(),
      );
      _autoUpdateStatus(index);
      notifyListeners();
    }
  }
}
