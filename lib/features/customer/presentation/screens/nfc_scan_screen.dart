import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:smart_sauda1/core/app_colors.dart';
import 'package:smart_sauda1/core/styles.dart';
import '../providers/checkout_provider.dart';

class NFCScanScreen extends StatelessWidget {
  const NFCScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final checkout = context.read<CheckoutProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text("NFC Scan")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 40),
            Icon(Icons.nfc, size: 160, color: AppColors.primary),
            const SizedBox(height: 20),
            Text("Tap Product to NFC Reader", style: AppTextStyles.heading),
            const SizedBox(height: 10),
            Text("Place the product on the cart NFC scanner.", style: AppTextStyles.normal),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () async {
                  // Simulate finding a product (e.g., Milk)
                  // Simulate scanning an NFC Tag
                  await checkout.scanAndAddProduct("NFC_TAG_001");
                  
                  if (context.mounted) {
                    if (checkout.error != null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(checkout.error!),
                          backgroundColor: Colors.red,
                        ),
                      );
                    } else {
                      final productName = checkout.scannedProductName ?? "Item";
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Added to cart: $productName"),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text("Simulate NFC Tap", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
          ],
        ),
      ),
    );
  }
}
