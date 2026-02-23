// dart
import 'package:flutter/material.dart';
import 'package:smart_sauda1/features/auth/presentation/screens/role_selection_screen.dart';
import 'package:smart_sauda1/features/admin/presentation/screens/admin_dashboard.dart';
import 'package:smart_sauda1/features/admin/presentation/screens/admin_profile_screen.dart';
import 'package:smart_sauda1/features/admin/presentation/screens/user_management_screen.dart';
import 'package:smart_sauda1/features/admin/presentation/screens/all_invoices_screen.dart';
import 'package:smart_sauda1/features/admin/presentation/screens/sales_analytics_screen.dart';
import 'package:smart_sauda1/features/auditor/presentation/screens/auditor_dashboard.dart';
import 'package:smart_sauda1/features/auditor/presentation/screens/auditor_profile_screen.dart';
import 'package:smart_sauda1/features/auditor/presentation/screens/auditor_qr_pairing_screen.dart';
import 'package:smart_sauda1/features/auditor/presentation/screens/audit_cart_screen.dart';
import 'package:smart_sauda1/features/auditor/presentation/screens/audit_history_screen.dart';
import 'package:smart_sauda1/features/customer/presentation/screens/customer_dashboard.dart';
import 'package:smart_sauda1/features/auth/presentation/screens/login_screen.dart';
import 'package:smart_sauda1/features/auth/presentation/screens/signup_screen.dart';
import 'package:smart_sauda1/features/customer/presentation/screens/customer_profile_screen.dart';
import 'package:smart_sauda1/features/customer/presentation/screens/cart_screen.dart';
import 'package:smart_sauda1/features/customer/presentation/screens/qr_pairing_screen.dart';
import 'package:smart_sauda1/features/customer/presentation/screens/nfc_scan_screen.dart';
import 'package:smart_sauda1/features/customer/presentation/screens/barcode_scan_screen.dart';
import 'package:smart_sauda1/features/customer/presentation/screens/checkout_screen.dart';
import 'package:smart_sauda1/features/customer/presentation/screens/payment_success_screen.dart';
import 'package:smart_sauda1/features/customer/presentation/screens/purchase_history_screen.dart';

class AppRouter {
  static const String roleSelection = '/roleSelection';
  static const String adminDashboard = '/adminDashboard';
  static const String auditorDashboard = '/auditorDashboard';
  static const String customerDashboard = '/customerDashboard';
  static const String customerProfile = '/customerProfile';
  static const String qrPairing = '/qrPairing';
  static const String nfcScan = '/nfcScan';
  static const String barcodeScan = '/barcodeScan';
  static const String cart = '/cart';
  static const String purchaseHistory = '/purchaseHistory';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String checkout = '/checkout';
  static const String paymentSuccess = '/paymentSuccess';
  
  // Admin Routes
  static const String adminProfile = '/adminProfile';
  static const String userManagement = '/userManagement';
  static const String invoices = '/invoices';
  static const String salesAnalytics = '/salesAnalytics';
  
  // Auditor Routes
  static const String auditorProfile = '/auditorProfile';
  static const String auditorQrPair = '/auditorQrPair';
  static const String auditCart = '/auditCart';
  static const String auditHistory = '/auditHistory';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case roleSelection:
        return MaterialPageRoute(builder: (_) => const RoleSelectionScreen());
      case adminDashboard:
        return MaterialPageRoute(builder: (_) => const AdminDashboard());
      case auditorDashboard:
        return MaterialPageRoute(builder: (_) => const AuditorDashboard());
      case customerDashboard:
        return MaterialPageRoute(builder: (_) => const CustomerDashboard());
      case login:
        final args = settings.arguments;
        String? role;
        if (args is Map) {
          role = args['role'] as String?;
        } else if (args is String) {
          role = args;
        }
        return MaterialPageRoute(builder: (_) => LoginScreen(role: role));
      case signup:
        final args = settings.arguments;
        String? role;
        if (args is Map) {
          role = args['role'] as String?;
        } else if (args is String) {
          role = args;
        }
        return MaterialPageRoute(builder: (_) => SignupScreen(role: role));
      case customerProfile:
        return MaterialPageRoute(builder: (_) => const CustomerProfileScreen());
      case cart:
        return MaterialPageRoute(builder: (_) => const CartScreen());
      case qrPairing:
        return MaterialPageRoute(builder: (_) => const QRPairingScreen());
      case nfcScan:
        return MaterialPageRoute(builder: (_) => const NFCScanScreen());
      case barcodeScan:
        return MaterialPageRoute(builder: (_) => const BarcodeScanScreen());
      case purchaseHistory:
        return MaterialPageRoute(builder: (_) => const PurchaseHistoryScreen());
      case checkout:
        final args = settings.arguments as Map<String, dynamic>;
        final dynamicRawItems = args['items'] as List;
        final items = dynamicRawItems.map((e) => Map<String, dynamic>.from(e)).toList();
        
        return MaterialPageRoute(
          builder: (_) => CheckoutScreen(
            items: items,
            totalAmount: (args['totalAmount'] as num).toDouble(),
          ),
        );
      case paymentSuccess:
        return MaterialPageRoute(builder: (_) => const PaymentSuccessScreen());
      
      // Admin Routes
      case adminProfile:
        return MaterialPageRoute(builder: (_) => const AdminProfileScreen());
      case userManagement:
        return MaterialPageRoute(builder: (_) => const UserManagementScreen());
      case invoices:
        return MaterialPageRoute(builder: (_) => const AllInvoicesScreen());
      case salesAnalytics:
        return MaterialPageRoute(builder: (_) => const SalesAnalyticsScreen());
        
      // Auditor Routes
      case auditorProfile:
        return MaterialPageRoute(builder: (_) => const AuditorProfileScreen());
      case auditorQrPair:
        return MaterialPageRoute(builder: (_) => const AuditorQRPairingScreen());
      case auditCart:
        return MaterialPageRoute(builder: (_) => const AuditCartScreen());
      case auditHistory:
        return MaterialPageRoute(builder: (_) => const AuditHistoryScreen());
      
      // Default
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
