import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

// Providers
import 'package:final_version/core/providers/language_provider.dart';

// Theme
import 'package:final_version/core/theme/app_theme.dart';

// Localization
import 'package:final_version/l10n/app_localizations.dart';

// Screens (Feature-Based Imports)
import 'package:final_version/features/about/screens/about_screen.dart';
import 'package:final_version/features/auth/screens/login_screen.dart';
import 'package:final_version/features/auth/screens/phone_otp_screen.dart';
import 'package:final_version/features/auth/screens/register_screen.dart';
import 'package:final_version/features/chat/screens/sarvam_chat_screen.dart';
import 'package:final_version/features/crop_analysis/screens/crop_analysis_screen.dart';
import 'package:final_version/features/dashboard/screens/dashboard_screen.dart';
import 'package:final_version/features/expert/screens/expert_connect_screen.dart';
import 'package:final_version/features/history/screens/history_screen.dart';
import 'package:final_version/features/ml/screens/ml_capture_screen.dart';
import 'package:final_version/features/ml/screens/ml_result_screen.dart'; // <-- UPDATED
import 'package:final_version/features/onboarding/screens/choose_plan_screen.dart';
import 'package:final_version/features/onboarding/screens/crop_selection_screen.dart';
import 'package:final_version/features/onboarding/screens/farm_details_screen.dart';
import 'package:final_version/features/onboarding/screens/welcome_onboarding_screen.dart';
import 'package:final_version/features/settings/screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }

  final languageProvider = LanguageProvider();
  await languageProvider.loadSavedLanguage();

  runApp(MyApp(languageProvider: languageProvider));
}

class MyApp extends StatelessWidget {
  final LanguageProvider languageProvider;

  const MyApp({super.key, required this.languageProvider});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: languageProvider,
      child: Consumer<LanguageProvider>(
        builder: (context, langProvider, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Farm AI Assistant',
            theme: AppTheme.lightTheme,
            locale: langProvider.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', ''),
              Locale('kn', ''),
            ],

            // Set your starting screen here
            initialRoute: '/dashboard',

            routes: {
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/phone-otp': (context) => const PhoneOtpScreen(),
              '/welcome': (context) => const WelcomeOnboardingScreen(),
              '/farm-details': (context) => const FarmDetailsScreen(),
              '/choose-plan': (context) => const ChoosePlanScreen(),
              '/crop-selection': (context) => const CropSelectionScreen(),
              '/dashboard': (context) => const DashboardScreen(),
              '/chat': (context) => const SarvamChatScreen(),
              '/crop-analysis': (context) => const CropAnalysisScreen(),
              '/ml-capture': (context) => const MlCaptureScreen(),

              // 🔥 UPDATED to use the new C-Version result screen
              '/ml-result': (context) => const MlResultScreen(),

              '/history': (context) => const HistoryScreen(),
              '/settings': (context) => const SettingsScreen(),
              '/about': (context) => const AboutScreen(),
              '/expert-connect': (context) => const ExpertConnectScreen(),
            },
          );
        },
      ),
    );
  }
}
