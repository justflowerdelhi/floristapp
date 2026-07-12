import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'data/repositories/customer_repository.dart';
import 'data/repositories/design_repository.dart';
import 'data/repositories/inventory_repository.dart';
import 'data/repositories/job_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/scheduler_repository.dart';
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
import 'managers/customer_manager.dart';
import 'managers/dashboard_manager.dart';
import 'managers/inventory_manager.dart';
import 'managers/language_manager.dart';
import 'managers/order_manager.dart';
import 'managers/pricing_manager.dart';
import 'managers/scheduler_manager.dart';
import 'managers/walk_in_manager.dart';
import 'providers/dashboard_provider.dart';
import 'providers/inventory_provider.dart';
import 'providers/language_provider.dart';
import 'providers/order_provider.dart';
import 'providers/product_provider.dart';
import 'providers/scheduler_provider.dart';
import 'providers/voice_provider.dart';
import 'providers/walk_in_session_provider.dart';
import 'providers/customer_provider.dart';
import 'providers/design_provider.dart';
import 'data/repositories/product_repository.dart';

void main() {
  runApp(const FlorapriseGoApp());
}

class FlorapriseGoApp extends StatefulWidget {
  const FlorapriseGoApp({super.key});

  @override
  State<FlorapriseGoApp> createState() => _FlorapriseGoAppState();
}

class _FlorapriseGoAppState extends State<FlorapriseGoApp> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final customerRepository = CustomerRepository();
    final inventoryRepository = InventoryRepository();
    final designRepository = DesignRepository();
    final orderRepository = OrderRepository();
    final schedulerRepository = SchedulerRepository();
    final jobRepository = JobRepository();
    final schedulerManager = SchedulerManager(schedulerRepository);
    final languageManager = LanguageManager();

    final orderManager = OrderManager(orderRepository, jobRepository);
    final customerManager = CustomerManager(customerRepository);
    final inventoryManager = InventoryManager(inventoryRepository);

    final dashboardManager = DashboardManager(
      orderManager,
      inventoryManager,
      customerManager,
      schedulerRepository,
    );

    final walkInManager = WalkInManager(
      customerManager: customerManager,
      pricingManager: PricingManager(),
      orderManager: orderManager,
      inventoryManager: inventoryManager,
      schedulerManager: schedulerManager,
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LanguageProvider(languageManager),
        ),
        ChangeNotifierProvider(
          create: (_) => VoiceProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => WalkInSessionProvider(walkInManager),
        ),
        ChangeNotifierProvider(
          create: (_) => OrderProvider(orderManager),
        ),
        ChangeNotifierProvider(
          create: (_) => SchedulerProvider(schedulerManager),
        ),
        ChangeNotifierProvider(
          create: (_) => DashboardProvider(dashboardManager),
        ),
        ChangeNotifierProvider(
          create: (_) => InventoryProvider(inventoryManager)..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (_) => CustomerProvider(customerManager),
        ),
        ChangeNotifierProvider(
          create: (_) => DesignProvider(designRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(ProductRepository())..loadProducts(),
        ),
      ],
      child: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return MaterialApp(
            title: 'Floraprise Go',
            debugShowCheckedModeBanner: false,
            locale: languageProvider.currentLocale,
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
            home: const DashboardScreen(),
            routes: {
              '/dashboard': (context) => const DashboardScreen(),
              '/my-designs': (context) => const MyDesignsScreen(),
              '/walkin-sales': (context) => const WalkinSalesScreen(),
              '/orders': (context) => const OrdersScreen(),
              '/customers': (context) => const CustomersScreen(),
              '/staff': (context) => const StaffScreen(),
              '/reminders': (context) => const RemindersScreen(),
              '/products': (context) => const ProductsScreen(),
              '/scheduler': (context) => const SchedulerScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/inventory': (context) => const InventoryScreen(),
              '/barcode': (context) => const BarcodeScreen(),
            },
          );
        },
      ),
    );
  }
}
