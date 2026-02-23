import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:smart_sauda1/domain/repositories/order_repository.dart';
import 'package:smart_sauda1/features/auth/presentation/providers/auth_provider.dart';
import 'package:smart_sauda1/domain/entities/order_entity.dart';

class PurchaseHistoryScreen extends StatefulWidget {
  const PurchaseHistoryScreen({super.key});

  @override
  State<PurchaseHistoryScreen> createState() => _PurchaseHistoryScreenState();
}

class _PurchaseHistoryScreenState extends State<PurchaseHistoryScreen> {
  List<OrderEntity> _orders = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    final user = context.read<AuthProvider>().user;
    if (user == null) {
      setState(() {
        _isLoading = false;
        _error = "User not logged in";
      });
      return;
    }

    try {
      final repository = context.read<OrderRepository>();
      final orders = await repository.getOrders(user.id);
      setState(() {
        _orders = orders;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F9F5),
      appBar: AppBar(
        title: Text(
          "Purchase History",
          style: TextStyle(
            color: const Color(0xFF0D1B2A),
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 20.sp),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator())
          : _error != null 
              ? Center(child: Text("Error: $_error"))
              : _orders.isEmpty
                  ? Center(child: Text("No orders found", style: TextStyle(color: Colors.grey, fontSize: 14.sp)))
                  : _buildContent(),
    );
  }

  Widget _buildContent() {
    final totalSpent = _orders.fold(0.0, (totalSpentValue, item) => totalSpentValue + item.totalAmount);

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.w),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _HistoryStatCard(
                  label: "Total Orders",
                  value: "${_orders.length}",
                  textColor: const Color(0xFF0D1B2A),
                ),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: _HistoryStatCard(
                  label: "Total Spent",
                  value: "Rs. ${totalSpent.toStringAsFixed(0)}",
                  textColor: const Color(0xFF00C853),
                ),
              ),
            ],
          ),
          SizedBox(height: 24.h),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _orders.length,
            separatorBuilder: (_, __) => SizedBox(height: 16.h),
            itemBuilder: (_, i) {
              final item = _orders[i];
              return _OrderCard(
                date: DateFormat('MMM d, yyyy h:mm a').format(item.timestamp),
                id: item.id,
                itemsCount: item.items.length,
                amount: item.totalAmount.toInt(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HistoryStatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color textColor;

  const _HistoryStatCard({
    required this.label,
    required this.value,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: const Color(0xFF6C757D),
              fontSize: 14.sp,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final String date;
  final String id;
  final int itemsCount;
  final int amount;

  const _OrderCard({
    required this.date,
    required this.id,
    required this.itemsCount,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 2,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48.w,
                height: 48.w,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.shopping_bag_outlined, color: const Color(0xFF00C853), size: 24.sp),
              ),
              SizedBox(width: 16.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      date,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0D1B2A),
                        fontSize: 15.sp,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      "Order #...${id.substring(id.length > 5 ? id.length - 5 : 0)}",
                      style: TextStyle(
                        color: const Color(0xFF6C757D),
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Items", style: TextStyle(color: const Color(0xFF6C757D), fontSize: 13.sp)),
                  SizedBox(height: 4.h),
                  Text("$itemsCount", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.sp)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("Amount", style: TextStyle(color: const Color(0xFF6C757D), fontSize: 13.sp)),
                  SizedBox(height: 4.h),
                  Text("Rs. $amount", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16.sp, color: const Color(0xFF00C853))),
                ],
              ),
            ],
          ),
          SizedBox(height: 20.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: OutlinedButton.icon(
              onPressed: () {},
              icon: Icon(Icons.receipt_long_rounded, size: 18.sp),
              label: Text("View Receipt", style: TextStyle(fontSize: 14.sp)),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF00C853),
                side: const BorderSide(color: Color(0xFF00C853)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
