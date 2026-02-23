import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auditor_provider.dart';

class AuditCartScreen extends StatefulWidget {
  const AuditCartScreen({super.key});

  @override
  State<AuditCartScreen> createState() => _AuditCartScreenState();
}

class _AuditCartScreenState extends State<AuditCartScreen> {
  bool _isNfcScan = true;

  @override
  Widget build(BuildContext context) {
    return Consumer<AuditorProvider>(
      builder: (context, auditor, child) {
        final cartId = auditor.activeCartData['id'] ?? 'Not Linked';
        final items = auditor.cartItems;
        final verifiedCount = items.where((i) => i['isVerified'] == true).length;
        final totalCount = items.length;
        final issuesCount = totalCount - verifiedCount;

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Audit Cart",
                  style: TextStyle(
                    color: Color(0xFF0D1B2A),
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
                Text(
                  "Cart ID: $cartId",
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  children: [
                    // Toggle Switch
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isNfcScan = true),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: _isNfcScan ? const Color(0xFFAA00FF) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.nfc, color: _isNfcScan ? Colors.white : Colors.grey),
                                    const SizedBox(width: 8),
                                    Text(
                                      "NFC Scan",
                                      style: TextStyle(
                                        color: _isNfcScan ? Colors.white : Colors.grey,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => setState(() => _isNfcScan = false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  color: !_isNfcScan ? const Color(0xFFAA00FF) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.qr_code_scanner, color: !_isNfcScan ? Colors.white : Colors.grey),
                                    const SizedBox(width: 8),
                                    Text(
                                      "Barcode",
                                      style: TextStyle(
                                        color: !_isNfcScan ? Colors.white : Colors.grey,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Stats Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildSummaryBox(
                            icon: Icons.check_circle_outline,
                            label: "Verified",
                            value: "$verifiedCount",
                            color: const Color(0xFFE8F5E9),
                            textColor: const Color(0xFF00C853),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSummaryBox(
                            icon: Icons.warning_amber_rounded,
                            label: "Issues",
                            value: "$issuesCount",
                            color: const Color(0xFFFFF3E0),
                            textColor: const Color(0xFFFF6D00),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildSummaryBox(
                            icon: Icons.list_alt,
                            label: "Total",
                            value: "$totalCount",
                            color: const Color(0xFFE3F2FD),
                            textColor: const Color(0xFF2962FF),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 10),
              
              // Items to Verify List
              Expanded(
                child: Container(
                  color: const Color(0xFFFAFAFA),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                         padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                         child: Text("Items to Verify", style: TextStyle(fontSize: 16, color: Color(0xFF6A6A8B))),
                      ),
                      Expanded(
                        child: totalCount == 0 
                          ? const Center(child: Text("No items in cart"))
                          : ListView.builder(
                              padding: const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: totalCount,
                              itemBuilder: (context, index) {
                                final item = items[index];
                                return _buildItemCard(
                                  item['name'] ?? 'Unknown Item',
                                  "Rs. ${item['price'] ?? 0}",
                                  item['isVerified'] ?? false,
                                  onTap: () {
                                    if (cartId != 'Not Linked') {
                                      auditor.verifyItem(cartId, item['id']);
                                    }
                                  },
                                );
                              },
                            ),
                      ),

                      // Bottom Buttons
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                             BoxShadow(
                               color: Colors.black.withOpacity(0.05),
                               blurRadius: 10,
                               offset: const Offset(0, -4),
                             ),
                          ],
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: ElevatedButton(
                                onPressed: totalCount > 0 && issuesCount == 0 ? () {
                                  auditor.completeAudit(cartId);
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Audit Completed Successfully")),
                                  );
                                } : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFAA00FF),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: const Text("Generate Audit Bill", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 56,
                              child: OutlinedButton(
                                onPressed: () {
                                  // This could blink the scanner or something
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("Ready to verify items via NFC/Barcode")),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.grey[300]!),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: const Text("Mark as Verified", style: TextStyle(color: Color(0xFF0D1B2A), fontSize: 16, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }
    );
  }

  Widget _buildSummaryBox({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, color: textColor, size: 24),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: textColor, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(color: textColor, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildItemCard(String title, String subtitle, bool isVerified, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: isVerified ? const Color(0xFFC8E6C9) : Colors.grey[200]!),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: isVerified ? const Color(0xFF00C853) : Colors.grey, width: 2),
                  ),
                  child: Icon(Icons.check, size: 16, color: isVerified ? const Color(0xFF00C853) : Colors.transparent),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF0D1B2A))),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
                  ],
                ),
              ],
            ),
            if (isVerified) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.check, size: 14, color: Color(0xFF00C853)),
                    SizedBox(width: 4),
                    Text("Verified", style: TextStyle(color: Color(0xFF00C853), fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
