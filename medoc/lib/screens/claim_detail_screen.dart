import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/claim_provider.dart';
import '../models/claim.dart';
import '../models/bill.dart';
import '../models/advance.dart';
import '../models/settlement.dart';
import 'package:intl/intl.dart';

class ClaimDetailScreen extends StatelessWidget {
  final String claimId;

  const ClaimDetailScreen({super.key, required this.claimId});

  @override
  Widget build(BuildContext context) {
    return Consumer<ClaimProvider>(
      builder: (context, provider, child) {
        final claim = provider.claims.firstWhere((c) => c.id == claimId, 
          orElse: () => throw Exception('Claim not found'));
        final currencyFormat = NumberFormat.currency(symbol: '\$');

        return Scaffold(
          backgroundColor: Colors.grey.shade50,
          appBar: AppBar(
            title: const Text('Claim Details'),
            actions: [
              if (claim.status == ClaimStatus.draft)
                TextButton.icon(
                  onPressed: () => provider.updateClaimStatus(claimId, ClaimStatus.submitted),
                  icon: const Icon(Icons.send),
                  label: const Text('Submit'),
                ),
              if (claim.status == ClaimStatus.submitted) ...[
                IconButton(
                  onPressed: () => provider.updateClaimStatus(claimId, ClaimStatus.approved),
                  icon: const Icon(Icons.check_circle, color: Colors.green),
                  tooltip: 'Approve',
                ),
                IconButton(
                  onPressed: () => provider.updateClaimStatus(claimId, ClaimStatus.rejected),
                  icon: const Icon(Icons.cancel, color: Colors.red),
                  tooltip: 'Reject',
                ),
              ],
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoSection(claim, currencyFormat),
                const SizedBox(height: 24),
                _buildSectionTitle('Bills', () => _showAddBillDialog(context, provider)),
                _buildBillList(context, claim, currencyFormat, provider),
                const SizedBox(height: 24),
                _buildSectionTitle('Advances', () => _showAddAdvanceDialog(context, provider)),
                _buildAdvanceList(context, claim, currencyFormat, provider),
                const SizedBox(height: 24),
                _buildSectionTitle('Settlements', () => _showAddSettlementDialog(context, provider)),
                _buildSettlementList(context, claim, currencyFormat, provider),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoSection(Claim claim, NumberFormat format) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFEC4899)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6366F1).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.person, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        claim.patientName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.badge, size: 16, color: Colors.white.withOpacity(0.9)),
                          const SizedBox(width: 6),
                          Text(
                            claim.patientId,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_getStatusIcon(claim.status), color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    claim.status.name.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildSummaryItem('Total Bill', format.format(claim.totalBillAmount), Icons.receipt_long),
                ),
                Expanded(
                  child: _buildSummaryItem('Advances', format.format(claim.totalAdvanceAmount), Icons.account_balance_wallet),
                ),
                Expanded(
                  child: _buildSummaryItem('Pending', format.format(claim.pendingAmount), Icons.pending_actions),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  IconData _getStatusIcon(ClaimStatus status) {
    switch (status) {
      case ClaimStatus.draft: return Icons.edit_note;
      case ClaimStatus.submitted: return Icons.send;
      case ClaimStatus.approved: return Icons.check_circle;
      case ClaimStatus.rejected: return Icons.cancel;
      case ClaimStatus.partiallySettled: return Icons.hourglass_bottom;
      case ClaimStatus.fullySettled: return Icons.done_all;
    }
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white.withOpacity(0.9), size: 20),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 16,
            letterSpacing: -0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, VoidCallback onAdd) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        IconButton(onPressed: onAdd, icon: const Icon(Icons.add_circle_outline)),
      ],
    );
  }

  Widget _buildBillList(BuildContext context, Claim claim, NumberFormat format, ClaimProvider provider) {
    if (claim.bills.isEmpty) return const _EmptyHint(text: 'No bills added yet');
    return Column(
      children: claim.bills.map((bill) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.blue.shade50.withOpacity(0.3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF6366F1).withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.receipt_long, color: Colors.white, size: 20),
          ),
          title: Text(
            bill.description,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6366F1).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    bill.category,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6366F1),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                format.format(bill.amount),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF6366F1),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: Color(0xFF3B82F6), size: 20),
                onPressed: () => _showAddBillDialog(context, provider, bill: bill),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 20),
                onPressed: () => provider.deleteBill(claimId, bill.id),
              ),
            ],
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildAdvanceList(BuildContext context, Claim claim, NumberFormat format, ClaimProvider provider) {
    if (claim.advances.isEmpty) return const _EmptyHint(text: 'No advances');
    return Column(
      children: claim.advances.map((adv) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.orange.shade50.withOpacity(0.3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF59E0B), Color(0xFFFBBF24)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 20),
          ),
          title: Text(
            'Ref: ${adv.referenceNumber}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                const Icon(Icons.calendar_today, size: 12, color: Color(0xFFF59E0B)),
                const SizedBox(width: 4),
                Text(
                  DateFormat.yMMMd().format(adv.date),
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFFF59E0B),
                  ),
                ),
              ],
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                format.format(adv.amount),
                style: const TextStyle(
                  color: Color(0xFFF59E0B),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 20),
                onPressed: () => provider.deleteAdvance(claimId, adv.id),
              ),
            ],
          ),
        ),
      )).toList(),
    );
  }

  Widget _buildSettlementList(BuildContext context, Claim claim, NumberFormat format, ClaimProvider provider) {
    if (claim.settlements.isEmpty) return const _EmptyHint(text: 'No settlements');
    return Column(
      children: claim.settlements.map((set) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.white, Colors.green.shade50.withOpacity(0.3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF10B981).withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF10B981), Color(0xFF34D399)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.payment, color: Colors.white, size: 20),
          ),
          title: Text(
            set.paymentMethod,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                const Icon(Icons.receipt, size: 12, color: Color(0xFF10B981)),
                const SizedBox(width: 4),
                Text(
                  'Ref: ${set.referenceNumber}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                format.format(set.amount),
                style: const TextStyle(
                  color: Color(0xFF10B981),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Color(0xFFEF4444), size: 20),
                onPressed: () => provider.deleteSettlement(claimId, set.id),
              ),
            ],
          ),
        ),
      )).toList(),
    );
  }

  // Dialog methods
  void _showAddBillDialog(BuildContext context, ClaimProvider provider, {Bill? bill}) {
    final desc = TextEditingController(text: bill?.description);
    final amt = TextEditingController(text: bill?.amount.toString());
    String category = bill?.category ?? 'Medical';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(bill == null ? 'Add Bill' : 'Edit Bill'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: desc, decoration: const InputDecoration(labelText: 'Description')),
            TextField(controller: amt, decoration: const InputDecoration(labelText: 'Amount'), keyboardType: TextInputType.number),
            DropdownButtonFormField<String>(
              value: category,
              items: ['Medical', 'Pharmacy', 'Lab', 'Room'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => category = v!,
              decoration: const InputDecoration(labelText: 'Category'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (bill == null) {
                provider.addBill(claimId, desc.text, double.parse(amt.text), category);
              } else {
                provider.updateBill(claimId, bill.id, desc.text, double.parse(amt.text), category);
              }
              Navigator.pop(context);
            },
            child: Text(bill == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
  }

  void _showAddAdvanceDialog(BuildContext context, ClaimProvider provider) {
    final amt = TextEditingController();
    final ref = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Advance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: amt, decoration: const InputDecoration(labelText: 'Amount'), keyboardType: TextInputType.number),
            TextField(controller: ref, decoration: const InputDecoration(labelText: 'Reference Number')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              provider.addAdvance(claimId, double.parse(amt.text), ref.text);
              Navigator.pop(context);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddSettlementDialog(BuildContext context, ClaimProvider provider) {
    final amt = TextEditingController();
    final ref = TextEditingController();
    String method = 'Insurance Pay';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Record Settlement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: amt, decoration: const InputDecoration(labelText: 'Settled Amount'), keyboardType: TextInputType.number),
            TextField(controller: ref, decoration: const InputDecoration(labelText: 'Transaction Ref')),
            DropdownButtonFormField<String>(
              value: method,
              items: ['Insurance Pay', 'Card', 'Bank Transfer'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => method = v!,
              decoration: const InputDecoration(labelText: 'Method'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              provider.addSettlement(claimId, double.parse(amt.text), method, ref.text);
              Navigator.pop(context);
            },
            child: const Text('Record'),
          ),
        ],
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String text;
  const _EmptyHint({required this.text});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(child: Text(text, style: TextStyle(color: Colors.grey.shade400, fontSize: 14))),
    );
  }
}
