import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';

// Providers
import 'package:final_version/core/providers/language_provider.dart';
import 'package:final_version/features/drone/providers/drone_survey_provider.dart';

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

// ML Analysis Screens
import 'package:final_version/features/ml/screens/ml_home_screen.dart';
import 'package:final_version/features/ml/screens/ml_result_screen.dart';
import 'package:final_version/features/ml/screens/topview_capture_screen.dart';
import 'package:final_version/features/ml/screens/topview_result_screen.dart';

import 'package:final_version/features/onboarding/screens/choose_plan_screen.dart';
import 'package:final_version/features/onboarding/screens/crop_selection_screen.dart';
import 'package:final_version/features/onboarding/screens/farm_details_screen.dart';
import 'package:final_version/features/onboarding/screens/welcome_onboarding_screen.dart';
import 'package:final_version/features/settings/screens/settings_screen.dart';

// Drone Survey Screens
import 'package:final_version/features/drone/screens/drone_home_screen.dart';
import 'package:final_version/features/drone/screens/start_survey_screen.dart';
import 'package:final_version/features/drone/screens/photo_capture_screen.dart';
import 'package:final_version/features/drone/screens/topview_detected_screen.dart';
import 'package:final_version/features/drone/screens/upload_sideview_screen.dart';
import 'package:final_version/features/drone/screens/processing_screen.dart';
import 'package:final_version/features/drone/screens/survey_result_screen.dart';
import 'package:final_version/features/drone/screens/survey_summary_screen.dart';
import 'package:final_version/features/drone/screens/survey_history_screen.dart';
import 'package:final_version/features/drone/screens/survey_history_detail_screen.dart';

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
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: languageProvider),
        ChangeNotifierProvider(create: (_) => DroneSurveyProvider()),
      ],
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
            supportedLocales: const [Locale('en', ''), Locale('kn', '')],

            // Set your starting screen here
            initialRoute: '/login',

            routes: {
              // Authentication
              '/login': (context) => const LoginScreen(),
              '/register': (context) => const RegisterScreen(),
              '/phone-otp': (context) => const PhoneOtpScreen(),

              // Onboarding
              '/welcome': (context) => const WelcomeOnboardingScreen(),
              '/farm-details': (context) => const FarmDetailsScreen(),
              '/choose-plan': (context) => const ChoosePlanScreen(),
              '/crop-selection': (context) => const CropSelectionScreen(),

              // Main Features
              '/dashboard': (context) => const DashboardScreen(),
              '/chat': (context) => const SarvamChatScreen(),
              '/crop-analysis': (context) => const CropAnalysisScreen(),

              // ML Analysis - Sideview Disease Detection
              // Single image analysis (quick check)
              '/ml-capture': (context) => const MlHomeScreen(),
              '/ml-result': (context) => const MlResultScreen(),

              // Topview Tree Detection
              '/topview-capture': (context) => const TopviewCaptureScreen(),
              '/topview-result': (context) => const TopviewResultScreen(),

              // Drone Surveys
              '/drone-home': (context) => const DroneHomeScreen(),
              '/drone-start-survey': (context) => const StartSurveyScreen(),
              '/drone-upload-topview': (context) => const PhotoCaptureScreen(),
              '/drone-topview-detected': (context) =>
                  const TopviewDetectedScreen(),
              '/drone-upload-sideview': (context) =>
                  const UploadSideviewScreen(),
              '/drone-processing': (context) => const ProcessingScreen(),
              '/drone-result': (context) => const SurveyResultScreen(),
              '/drone-summary': (context) => const SurveySummaryScreen(),
              '/drone-history': (context) => const SurveyHistoryScreen(),
              '/drone-history-detail': (context) =>
                  const SurveyHistoryDetailScreen(),

              // Other Features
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
