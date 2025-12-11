import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'services/firebase_service.dart';
import 'services/analytics_service.dart';
import 'services/crashlytics_service.dart';
import 'services/auth_service.dart';
import 'providers/transaction_provider.dart';
import 'repositories/transaction_repository.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await FirebaseService.initialize();

    CrashlyticsService.initialize();

    await AnalyticsService.logEvent(name: 'app_start');
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  runApp(const ExpenseTrackerApp());
}

class ExpenseTrackerApp extends StatelessWidget {
  const ExpenseTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) {
        final repository = FirestoreTransactionRepository();
        return TransactionProvider(repository: repository);
      },
      child: MaterialApp(
        title: 'ExpenseTracker',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
          textTheme: GoogleFonts.rubikTextTheme(Theme.of(context).textTheme),
        ),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en', 'US'), Locale('uk', 'UA')],
        navigatorObservers: [AnalyticsService.observer],
        debugShowCheckedModeBanner: false,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: AuthService.getAuthState(),
      builder: (context, snapshot) {
        // Show loading indicator while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;
        if (user != null) {
          // Оновити userId в TransactionProvider при вході користувача
          final provider = Provider.of<TransactionProvider>(
            context,
            listen: false,
          );
          provider.updateUserId(user.uid);
          return const HomeScreen();
        }

        return const LoginScreen();
      },
    );
  }
}
