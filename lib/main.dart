import 'package:bytebudget/core/constants/routes.dart';
import 'package:bytebudget/data/repositories/ledger_repository.dart';
import 'package:bytebudget/data/repositories/wallet_repository.dart';
import 'package:bytebudget/data/services/fcm_service.dart';
import 'package:bytebudget/data/services/local_notification_service.dart';
import 'package:bytebudget/presentation/controllers/expense_controller.dart';
import 'package:bytebudget/presentation/controllers/profile_controller.dart';
import 'package:bytebudget/presentation/controllers/wallet_controller.dart';
import 'package:bytebudget/presentation/pages/add_transaction.dart';
import 'package:bytebudget/presentation/pages/main_navigation_page.dart';
import 'package:bytebudget/presentation/pages/onboarding_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';

FcmService? fcmService;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  await initLocalNotif();
  fcmService = FcmService(localNotifications: localNotif);
  await fcmService!.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LedgerRepository()),
        Provider(create: (_) => WalletRepository(null)),
        ChangeNotifierProvider(
          create: (context) => ExpenseController(
            repository: context.read<LedgerRepository>(),
          )..loadExpenses(),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              WalletController(repository: context.read<WalletRepository>())
                ..loadWallets(),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ProfileController()
                ..load(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      initialRoute: AppRoutes.onboarding,
      routes: {
        AppRoutes.onboarding: (context) => const OnboardingPage(),
        AppRoutes.home: (context) => const MainNavigationPage(),
        AppRoutes.addExpenses: (context) => const AddExpenses(),
        AppRoutes.expenses: (context) => const MainNavigationPage(initialIndex: 1),
      },
    );
  }
}
