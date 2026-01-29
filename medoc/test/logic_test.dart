import 'package:flutter_test/flutter_test.dart';
import 'package:insurance_claim_app/providers/claim_provider.dart';
import 'package:insurance_claim_app/models/claim.dart';

void main() {
  group('Insurance Claim Business Logic Tests', () {
    late ClaimProvider provider;

    setUp(() {
      provider = ClaimProvider();
    });

    test('Full Workflow: Draft -> Submitted -> Approved -> Partially Settled', () {
      // 1. Create Claim (Initial Status: Draft)
      provider.addClaim('John Doe', 'P-101');
      var claim = provider.claims.first;
      expect(claim.status, ClaimStatus.draft);
      expect(claim.totalBillAmount, 0);

      // 2. Add Bills
      provider.addBill(claim.id, 'Consultation', 100.0, 'Medical');
      provider.addBill(claim.id, 'Medicine', 50.0, 'Pharmacy');
      claim = provider.claims.first;
      expect(claim.totalBillAmount, 150.0);
      expect(claim.pendingAmount, 150.0);
      expect(claim.status, ClaimStatus.draft); 

      // 3. Submit Claim
      provider.updateClaimStatus(claim.id, ClaimStatus.submitted);
      claim = provider.claims.first;
      expect(claim.status, ClaimStatus.submitted);

      // 4. Approve Claim
      provider.updateClaimStatus(claim.id, ClaimStatus.approved);
      claim = provider.claims.first;
      expect(claim.status, ClaimStatus.approved);

      // 5. Add Advance (Should automatically move to Partially Settled)
      provider.addAdvance(claim.id, 50.0, 'ADV-001');
      claim = provider.claims.first;
      expect(claim.totalAdvanceAmount, 50.0);
      expect(claim.pendingAmount, 100.0);
      expect(claim.status, ClaimStatus.partiallySettled);

      // 6. Record Settlement
      provider.addSettlement(claim.id, 100.0, 'Insurance Pay', 'TXN-99');
      claim = provider.claims.first;
      expect(claim.pendingAmount, 0.0);
      expect(claim.status, ClaimStatus.fullySettled);
    });

    test('Deletion logic updates totals correctly', () {
      provider.addClaim('Jane Smith', 'P-102');
      final id = provider.claims.first.id;
      
      provider.addBill(id, 'Lab Test', 200.0, 'Lab');
      provider.addAdvance(id, 50.0, 'REF-1');
      
      var claim = provider.claims.first;
      expect(claim.pendingAmount, 150.0);

      // Delete the advance
      provider.deleteAdvance(id, claim.advances.first.id);
      claim = provider.claims.first;
      expect(claim.pendingAmount, 200.0);
      expect(claim.totalAdvanceAmount, 0);
    });
  });
}
