import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'screens/dashboard_screen.dart';
import 'screens/my_designs_screen.dart';
import 'screens/walkin_sales_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/customers_screen.dart';
import 'screens/staff_screen.dart';
import 'screens/reminders_screen.dart';
import 'screens/products_screen.dart';
import 'screens/scheduler_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/barcode_screen.dart';
import 'l10n/app_localizations.dart';

void main() {
  runApp(const FlorapriseGoApp());
}

class FlorapriseGoApp extends StatefulWidget {
  const FlorapriseGoApp({super.key});

  @override
  State<FlorapriseGoApp> createState() => _FlorapriseGoAppState();
}

class _FlorapriseGoAppState extends State<FlorapriseGoApp> {
  Locale _locale = const Locale('en');

  void setLocale(Locale locale) {
    setState(() {
      _locale = locale;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Floraprise Go',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('hi'),
        Locale('gu'),
      ],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2E7D32),
          brightness: Brightness.light,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: ZoomPageTransitionsBuilder(),
            TargetPlatform.iOS: ZoomPageTransitionsBuilder(),
            TargetPlatform.macOS: ZoomPageTransitionsBuilder(),
            TargetPlatform.windows: ZoomPageTransitionsBuilder(),
            TargetPlatform.linux: ZoomPageTransitionsBuilder(),
          },
        ),
        splashFactory: InkRipple.splashFactory,
        visualDensity: VisualDensity.standard,
        materialTapTargetSize: MaterialTapTargetSize.padded,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
        bottomSheetTheme: const BottomSheetThemeData(
          showDragHandle: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      home: DashboardScreen(setLocale: setLocale),
      routes: {
        '/dashboard': (context) => DashboardScreen(setLocale: setLocale),
        '/my-designs': (context) => const MyDesignsScreen(),
        '/walkin-sales': (context) => const WalkinSalesScreen(),
        '/orders': (context) => const OrdersScreen(),
        '/customers': (context) => const CustomersScreen(),
        '/staff': (context) => const StaffScreen(),
        '/reminders': (context) => const RemindersScreen(),
        '/products': (context) => const ProductsScreen(),
        '/scheduler': (context) => const SchedulerScreen(),
        '/settings': (context) => SettingsScreen(setLocale: setLocale),
        '/inventory': (context) => const InventoryScreen(),
        '/barcode': (context) => const BarcodeScreen(),
      },
    );
  }
}
