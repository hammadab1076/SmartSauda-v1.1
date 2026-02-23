import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_sauda1/core/app_router.dart';
import 'package:smart_sauda1/core/styles.dart';
import 'package:smart_sauda1/core/widgets/app_button.dart';
import 'package:smart_sauda1/features/auth/presentation/providers/auth_provider.dart';
import '../providers/checkout_provider.dart';
import 'package:smart_sauda1/domain/entities/order_entity.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final double totalAmount;

  const CheckoutScreen({
    super.key,
    required this.items,
    required this.totalAmount,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  
  void _handlePayment() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("User not logged in")));
      return;
    }

    // Convert items map to Entity
    final orderItems = widget.items.map((item) {
      return OrderItemEntity(
        productId: item['id'] ?? 'unknown', // Cart mock needs IDs
        productName: item['name'] ?? 'Unknown',
        quantity: item['qty'] ?? 1,
        price: ((item['price'] ?? 0) as num).toDouble(),
      );
    }).toList();

    final provider = context.read<CheckoutProvider>();
    
    final success = await provider.processPayment(
      userId: user.id,
      totalAmount: widget.totalAmount,
      items: orderItems,
    );

    if (!mounted) return;

    if (success) {
      Navigator.pushReplacementNamed(context, AppRouter.paymentSuccess);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Payment Failed: ${provider.error ?? 'Unknown error'}")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Checkout")),
      body: Padding(
        padding: EdgeInsets.all(18.w),
        child: Column(
          children: [
            SizedBox(height: 30.h),
            Text("Total Bill", style: AppTextStyles.heading.copyWith(fontSize: 24.sp)),
            SizedBox(height: 10.h),
            Text("Rs ${widget.totalAmount.toStringAsFixed(0)}", style: AppTextStyles.subHeading.copyWith(fontSize: 20.sp)),
            
            SizedBox(height: 20.h),
            // Short summary of items
            Expanded(
              child: ListView.builder(
                itemCount: widget.items.length,
                itemBuilder: (context, index) {
                  final item = widget.items[index];
                  return ListTile(
                    title: Text(item['name'] ?? "Unknown", style: TextStyle(fontSize: 16.sp)),
                    trailing: Text("x${item['qty'] ?? 1}", style: TextStyle(fontSize: 14.sp)),
                    subtitle: Text("Rs ${item['price'] ?? 0}", style: TextStyle(color: Colors.grey)),
                  );
                },
              ),
            ),
            
            Consumer<CheckoutProvider>(
              builder: (context, provider, child) {
                return provider.isLoading 
                  ? const CircularProgressIndicator()
                  : AppButton(
                      text: "Pay Now",
                      onTap: _handlePayment,
                    );
              },
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}
