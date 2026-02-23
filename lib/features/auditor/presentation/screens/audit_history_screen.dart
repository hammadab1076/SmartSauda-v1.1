import 'package:flutter/material.dart';

class AuditHistoryScreen extends StatelessWidget {
  const AuditHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Audit History"),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        titleTextStyle: const TextStyle(
          color: Color(0xFF0D1B2A),
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatCard("Total Audits", "4", null),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard("Success Rate", "94%", const Color(0xFF00C853)),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // History List
            _buildHistoryCard(
              id: "AUD-12345678",
              date: "Dec 4, 2024 10:30 AM",
              cartId: "CART-1234",
              items: "8",
              issues: "0",
              isVerified: true,
            ),
            const SizedBox(height: 16),
             _buildHistoryCard(
              id: "AUD-12345677",
              date: "Dec 4, 2024 09:15 AM",
              cartId: "CART-5678",
              items: "12",
              issues: "1",
              isVerified: false,
            ),
             const SizedBox(height: 16),
             _buildHistoryCard(
              id: "AUD-12345676",
              date: "Dec 3, 2024 4:45 PM",
              cartId: "CART-9012",
              items: "5",
              issues: "0",
              isVerified: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, Color? valueColor) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: valueColor ?? const Color(0xFF0D1B2A),
              fontSize: 20,
              fontWeight: FontWeight.bold
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard({
    required String id,
    required String date,
    required String cartId,
    required String items,
    required String issues,
    required bool isVerified,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isVerified ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isVerified ? Icons.check_circle_outline : Icons.warning_amber_rounded,
                  color: isVerified ? const Color(0xFF00C853) : const Color(0xFFFF6D00),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(id, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0D1B2A))),
                  const SizedBox(height: 4),
                  Text(date, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Details Grid
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildDetailColumn("Cart ID", cartId, null),
              _buildDetailColumn("Items", items, null),
              _buildDetailColumn("Issues", issues, isVerified ? const Color(0xFF00C853) : const Color(0xFFFF6D00)),
            ],
          ),
          const SizedBox(height: 20),

          // Footer
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isVerified ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                     Icon(
                       isVerified ? Icons.check : Icons.warning_amber,
                       size: 16,
                       color: isVerified ? const Color(0xFF00C853) : const Color(0xFFFF6D00),
                     ),
                     const SizedBox(width: 4),
                     Text(
                       isVerified ? "Verified" : "Flagged",
                       style: TextStyle(
                         color: isVerified ? const Color(0xFF00C853) : const Color(0xFFFF6D00),
                         fontWeight: FontWeight.bold,
                         fontSize: 13,
                       ),
                     ),
                  ],
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text("View Details", style: TextStyle(color: Color(0xFFAA00FF), fontWeight: FontWeight.w600)),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildDetailColumn(String label, String value, Color? valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF64748B), fontSize: 13)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? const Color(0xFF0F172A),
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
