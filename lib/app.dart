import 'package:flutter/material.dart';
import 'core/themes/app_theme.dart';
import 'presentation/pages/login_page.dart';
import 'presentation/pages/register_page.dart';
import 'presentation/pages/forgot_password_page.dart';
import 'presentation/pages/verify_code_page.dart';
import 'presentation/pages/new_password_page.dart';
import 'presentation/pages/password_changed_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/categories_page.dart';
import 'presentation/pages/search_page.dart';
import 'presentation/pages/women_products_page.dart';
import 'presentation/pages/dresses_page.dart';
import 'presentation/pages/blouses_page.dart';
import 'presentation/pages/pants_page.dart';
import 'presentation/pages/shoes_page.dart';
import 'presentation/pages/accessories_page.dart';
import 'presentation/pages/offers_page.dart';
import 'presentation/pages/product_detail_page.dart';
import 'presentation/pages/cart_page.dart';
import 'presentation/pages/checkout_page.dart';
import 'presentation/pages/order_confirmed_page.dart';
import 'presentation/pages/orders_page.dart';
import 'presentation/pages/order_detail_page.dart';
import 'presentation/pages/profile_page.dart';
import 'presentation/pages/addresses_page.dart';
import 'presentation/pages/notifications_page.dart';
import 'presentation/pages/preferences_page.dart';
import 'presentation/pages/settings_page.dart';
import 'presentation/pages/terms_page.dart';
import 'presentation/pages/support_page.dart';
import 'presentation/pages/favorites_page.dart';
import 'presentation/pages/tracking_page.dart';
import 'presentation/routes/app_routes.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Selenne Boutique',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.login,
      routes: {
        // Auth
        AppRoutes.login: (context) => const LoginPage(),
        AppRoutes.register: (context) => const RegisterPage(),
        AppRoutes.forgotPassword: (context) => const ForgotPasswordPage(),
        AppRoutes.verifyCode: (context) => const VerifyCodePage(),
        AppRoutes.newPassword: (context) => const NewPasswordPage(),
        AppRoutes.passwordChanged: (context) => const PasswordChangedPage(),

        // Main
        AppRoutes.home: (context) => const HomePage(),
        AppRoutes.categories: (context) => const CategoriesPage(),
        AppRoutes.search: (context) => const SearchPage(),

        // Shopping
        AppRoutes.cart: (context) => const CartPage(),
        AppRoutes.checkout: (context) => const CheckoutPage(),
        AppRoutes.orderConfirmed: (context) => const OrderConfirmedPage(),
        AppRoutes.profile: (context) => const ProfilePage(),
        AppRoutes.orders: (context) => const OrdersPage(),
        AppRoutes.favorites: (context) => const FavoritesPage(),
        AppRoutes.shipments: (context) => const TrackingPage(),
        AppRoutes.orderDetail: (context) => const OrderDetailPage(),
        AppRoutes.addresses: (context) => const AddressesPage(),

        // Settings
        AppRoutes.settings: (context) => const SettingsPage(),
        AppRoutes.notifications: (context) => const NotificationsPage(),
        AppRoutes.preferences: (context) => const PreferencesPage(),
        AppRoutes.terms: (context) => const TermsPage(),
        AppRoutes.support: (context) => const SupportPage(),

        // Products
        AppRoutes.productDetail: (context) => const ProductDetailPage(),

        // Categories
        AppRoutes.womenProducts: (context) => const WomenProductsPage(),
        AppRoutes.dresses: (context) => const DressesPage(),
        AppRoutes.blouses: (context) => const BlousesPage(),
        AppRoutes.pants: (context) => const PantsPage(),
        AppRoutes.shoes: (context) => const ShoesPage(),
        AppRoutes.accessories: (context) => const AccessoriesPage(),
        AppRoutes.offers: (context) => const OffersPage(),
      },
    );
  }
}
