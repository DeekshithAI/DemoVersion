import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_kn.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('kn')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Farm AI Assistant'**
  String get appTitle;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// No description provided for @loginToContinue.
  ///
  /// In en, this message translates to:
  /// **'Login to continue'**
  String get loginToContinue;

  /// No description provided for @welcomeBackLogin.
  ///
  /// In en, this message translates to:
  /// **'Welcome back! Please login to continue'**
  String get welcomeBackLogin;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get or;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @sendOTP.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOTP;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get dontHaveAccount;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @chatPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Type your message here...'**
  String get chatPlaceholder;

  /// No description provided for @sendButton.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get sendButton;

  /// No description provided for @languageSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Language Settings'**
  String get languageSettingsTitle;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @kannada.
  ///
  /// In en, this message translates to:
  /// **'ಕನ್ನಡ'**
  String get kannada;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @chatAssistant.
  ///
  /// In en, this message translates to:
  /// **'Chat Assistant'**
  String get chatAssistant;

  /// No description provided for @aiAssistant.
  ///
  /// In en, this message translates to:
  /// **'AI Assistant'**
  String get aiAssistant;

  /// No description provided for @startConversation.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get startConversation;

  /// No description provided for @askAnything.
  ///
  /// In en, this message translates to:
  /// **'Ask me anything about your crops (English only)'**
  String get askAnything;

  /// No description provided for @aiIsTyping.
  ///
  /// In en, this message translates to:
  /// **'AI is typing...'**
  String get aiIsTyping;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @choosePlan.
  ///
  /// In en, this message translates to:
  /// **'Choose Your Plan'**
  String get choosePlan;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @basicPlan.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get basicPlan;

  /// No description provided for @premiumPlan.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumPlan;

  /// No description provided for @expertPlan.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get expertPlan;

  /// No description provided for @free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get free;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'/month'**
  String get perMonth;

  /// No description provided for @popular.
  ///
  /// In en, this message translates to:
  /// **'POPULAR'**
  String get popular;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'RECOMMENDED'**
  String get recommended;

  /// No description provided for @analyzeCrop.
  ///
  /// In en, this message translates to:
  /// **'Analyze Crop'**
  String get analyzeCrop;

  /// No description provided for @topView.
  ///
  /// In en, this message translates to:
  /// **'Top View'**
  String get topView;

  /// No description provided for @sideView.
  ///
  /// In en, this message translates to:
  /// **'Side View'**
  String get sideView;

  /// No description provided for @selectViewType.
  ///
  /// In en, this message translates to:
  /// **'Select View Type'**
  String get selectViewType;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @phoneNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Phone Number (e.g., +1234567890)'**
  String get phoneNumberHint;

  /// No description provided for @otpVerification.
  ///
  /// In en, this message translates to:
  /// **'OTP Verification'**
  String get otpVerification;

  /// No description provided for @otpSentTo.
  ///
  /// In en, this message translates to:
  /// **'Code sent to'**
  String get otpSentTo;

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get enterOtp;

  /// No description provided for @otpPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Enter 6-digit code'**
  String get otpPlaceholder;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @changeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change Number'**
  String get changeNumber;

  /// No description provided for @invalidOtp.
  ///
  /// In en, this message translates to:
  /// **'Invalid OTP'**
  String get invalidOtp;

  /// No description provided for @otpRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter OTP'**
  String get otpRequired;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'No user found with this email'**
  String get userNotFound;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Incorrect password'**
  String get wrongPassword;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get invalidEmail;

  /// No description provided for @userDisabled.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled'**
  String get userDisabled;

  /// No description provided for @tooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please try again later'**
  String get tooManyRequests;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Login failed. Please try again'**
  String get loginFailed;

  /// No description provided for @googleSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Google Sign-In failed'**
  String get googleSignInFailed;

  /// No description provided for @enterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter phone number'**
  String get enterPhoneNumber;

  /// No description provided for @otpSentSuccess.
  ///
  /// In en, this message translates to:
  /// **'OTP sent to your phone'**
  String get otpSentSuccess;

  /// No description provided for @errorOccurred.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get errorOccurred;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Farm Drone'**
  String get welcomeMessage;

  /// No description provided for @smartFarmingMessage.
  ///
  /// In en, this message translates to:
  /// **'Smart farming solutions powered by AI.\nMonitor your crops, get insights, and boost your harvest.'**
  String get smartFarmingMessage;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @analyzeCropAction.
  ///
  /// In en, this message translates to:
  /// **'Analyze Crop'**
  String get analyzeCropAction;

  /// No description provided for @chatbot.
  ///
  /// In en, this message translates to:
  /// **'Chatbot'**
  String get chatbot;

  /// No description provided for @expert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get expert;

  /// No description provided for @systemStatus.
  ///
  /// In en, this message translates to:
  /// **'System Status'**
  String get systemStatus;

  /// No description provided for @online.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @recentAnalyses.
  ///
  /// In en, this message translates to:
  /// **'Recent Analyses'**
  String get recentAnalyses;

  /// No description provided for @tips.
  ///
  /// In en, this message translates to:
  /// **'Tips & Advice'**
  String get tips;

  /// No description provided for @optimalLighting.
  ///
  /// In en, this message translates to:
  /// **'Optimal Lighting'**
  String get optimalLighting;

  /// No description provided for @lightingDesc.
  ///
  /// In en, this message translates to:
  /// **'Take photos in natural daylight for best analysis results'**
  String get lightingDesc;

  /// No description provided for @clearImages.
  ///
  /// In en, this message translates to:
  /// **'Clear Images'**
  String get clearImages;

  /// No description provided for @imagesDesc.
  ///
  /// In en, this message translates to:
  /// **'Ensure the crop leaves are in focus and well-framed'**
  String get imagesDesc;

  /// No description provided for @regularMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Regular Monitoring'**
  String get regularMonitoring;

  /// No description provided for @monitoringDesc.
  ///
  /// In en, this message translates to:
  /// **'Check your crops weekly to catch issues early'**
  String get monitoringDesc;

  /// No description provided for @expertSupport.
  ///
  /// In en, this message translates to:
  /// **'Expert Support'**
  String get expertSupport;

  /// No description provided for @supportDesc.
  ///
  /// In en, this message translates to:
  /// **'Connect with agricultural experts for personalized advice'**
  String get supportDesc;

  /// No description provided for @farmDetails.
  ///
  /// In en, this message translates to:
  /// **'Farm Details'**
  String get farmDetails;

  /// No description provided for @farmName.
  ///
  /// In en, this message translates to:
  /// **'Farm Name'**
  String get farmName;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @selectCrop.
  ///
  /// In en, this message translates to:
  /// **'Select Crop'**
  String get selectCrop;

  /// No description provided for @cropType.
  ///
  /// In en, this message translates to:
  /// **'Crop Type'**
  String get cropType;

  /// No description provided for @selectYourCrops.
  ///
  /// In en, this message translates to:
  /// **'Select Your Crops'**
  String get selectYourCrops;

  /// No description provided for @cropsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which crops do you grow?'**
  String get cropsQuestion;

  /// No description provided for @selectAllThatApply.
  ///
  /// In en, this message translates to:
  /// **'Select all that apply'**
  String get selectAllThatApply;

  /// No description provided for @selectAtLeastOneCrop.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one crop'**
  String get selectAtLeastOneCrop;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact & Support'**
  String get contactSupport;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About the App'**
  String get aboutApp;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Farm AI Assistant brings precision agriculture insights through AI-powered analysis and expert support.'**
  String get aboutDescription;

  /// No description provided for @website.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get website;

  /// No description provided for @visitWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visit Website'**
  String get visitWebsite;

  /// No description provided for @supportEmail.
  ///
  /// In en, this message translates to:
  /// **'Support Email'**
  String get supportEmail;

  /// No description provided for @supportEmailAddress.
  ///
  /// In en, this message translates to:
  /// **'support@agrismart.app'**
  String get supportEmailAddress;

  /// No description provided for @readPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Read Privacy Policy'**
  String get readPrivacyPolicy;

  /// No description provided for @readTerms.
  ///
  /// In en, this message translates to:
  /// **'Read Terms'**
  String get readTerms;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'AgriSmart'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Smart Farming Solutions'**
  String get appTagline;

  /// No description provided for @backendStatus.
  ///
  /// In en, this message translates to:
  /// **'Backend Status'**
  String get backendStatus;

  /// No description provided for @failedToLoadConversations.
  ///
  /// In en, this message translates to:
  /// **'Failed to load conversations'**
  String get failedToLoadConversations;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @failedToSendMessage.
  ///
  /// In en, this message translates to:
  /// **'Failed to send message'**
  String get failedToSendMessage;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @termsService.
  ///
  /// In en, this message translates to:
  /// **'Terms & Privacy'**
  String get termsService;

  /// No description provided for @thankYou.
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get thankYou;

  /// No description provided for @openingWebsite.
  ///
  /// In en, this message translates to:
  /// **'Opening website...'**
  String get openingWebsite;

  /// No description provided for @openingEmail.
  ///
  /// In en, this message translates to:
  /// **'Opening email...'**
  String get openingEmail;

  /// No description provided for @privacyComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy coming soon'**
  String get privacyComingSoon;

  /// No description provided for @termsComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service coming soon'**
  String get termsComingSoon;

  /// No description provided for @thankYouSupport.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your support!'**
  String get thankYouSupport;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @planSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get planSelect;

  /// No description provided for @planSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get planSelected;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email'**
  String get emailHint;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get emailInvalid;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get passwordHint;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get passwordRequired;

  /// No description provided for @passwordLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get passwordLength;

  /// No description provided for @passwordResetComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Password reset feature coming soon'**
  String get passwordResetComingSoon;

  /// No description provided for @farmIntro.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your farm'**
  String get farmIntro;

  /// No description provided for @landAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Land Area (acres)'**
  String get landAreaLabel;

  /// No description provided for @landAreaRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter land area'**
  String get landAreaRequired;

  /// No description provided for @cropTypeRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select crop type'**
  String get cropTypeRequired;

  /// No description provided for @numberOfCropsLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of Crops'**
  String get numberOfCropsLabel;

  /// No description provided for @numberOfCropsRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter number of crops'**
  String get numberOfCropsRequired;

  /// No description provided for @expectedYieldDate.
  ///
  /// In en, this message translates to:
  /// **'Expected Yield Date'**
  String get expectedYieldDate;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select date'**
  String get selectDate;

  /// No description provided for @currentGpsLocation.
  ///
  /// In en, this message translates to:
  /// **'Current GPS Location'**
  String get currentGpsLocation;

  /// No description provided for @locationRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter location'**
  String get locationRequired;

  /// No description provided for @cropRice.
  ///
  /// In en, this message translates to:
  /// **'Rice'**
  String get cropRice;

  /// No description provided for @cropWheat.
  ///
  /// In en, this message translates to:
  /// **'Wheat'**
  String get cropWheat;

  /// No description provided for @cropCorn.
  ///
  /// In en, this message translates to:
  /// **'Corn'**
  String get cropCorn;

  /// No description provided for @cropCoconut.
  ///
  /// In en, this message translates to:
  /// **'Coconut'**
  String get cropCoconut;

  /// No description provided for @cropPalm.
  ///
  /// In en, this message translates to:
  /// **'Palm'**
  String get cropPalm;

  /// No description provided for @cropPaddy.
  ///
  /// In en, this message translates to:
  /// **'Paddy'**
  String get cropPaddy;

  /// No description provided for @cropBanana.
  ///
  /// In en, this message translates to:
  /// **'Banana'**
  String get cropBanana;

  /// No description provided for @monitorUpToTwoCrops.
  ///
  /// In en, this message translates to:
  /// **'Monitor up to 2 crops'**
  String get monitorUpToTwoCrops;

  /// No description provided for @basicDiseaseDetection.
  ///
  /// In en, this message translates to:
  /// **'Basic disease detection'**
  String get basicDiseaseDetection;

  /// No description provided for @weeklyReports.
  ///
  /// In en, this message translates to:
  /// **'Weekly reports'**
  String get weeklyReports;

  /// No description provided for @communitySupport.
  ///
  /// In en, this message translates to:
  /// **'Community support'**
  String get communitySupport;

  /// No description provided for @monitorUpToFiveCrops.
  ///
  /// In en, this message translates to:
  /// **'Monitor up to 5 crops'**
  String get monitorUpToFiveCrops;

  /// No description provided for @advancedAiDetection.
  ///
  /// In en, this message translates to:
  /// **'Advanced AI disease detection'**
  String get advancedAiDetection;

  /// No description provided for @realTimeAlerts.
  ///
  /// In en, this message translates to:
  /// **'Real-time alerts'**
  String get realTimeAlerts;

  /// No description provided for @dailyReports.
  ///
  /// In en, this message translates to:
  /// **'Daily reports'**
  String get dailyReports;

  /// No description provided for @prioritySupport.
  ///
  /// In en, this message translates to:
  /// **'Priority support'**
  String get prioritySupport;

  /// No description provided for @unlimitedMonitoring.
  ///
  /// In en, this message translates to:
  /// **'Unlimited crop monitoring'**
  String get unlimitedMonitoring;

  /// No description provided for @expertAiDetection.
  ///
  /// In en, this message translates to:
  /// **'Expert AI disease detection'**
  String get expertAiDetection;

  /// No description provided for @realTimeAlertsSms.
  ///
  /// In en, this message translates to:
  /// **'Real-time alerts + SMS'**
  String get realTimeAlertsSms;

  /// No description provided for @hourlyDetailedReports.
  ///
  /// In en, this message translates to:
  /// **'Hourly detailed reports'**
  String get hourlyDetailedReports;

  /// No description provided for @expertSupport247.
  ///
  /// In en, this message translates to:
  /// **'24/7 Expert support'**
  String get expertSupport247;

  /// No description provided for @weatherForecasts.
  ///
  /// In en, this message translates to:
  /// **'Weather forecasts'**
  String get weatherForecasts;

  /// No description provided for @soilAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Soil analysis'**
  String get soilAnalysis;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @healthSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Health Snapshot'**
  String get healthSnapshot;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @noRecentAnalyses.
  ///
  /// In en, this message translates to:
  /// **'No recent analyses'**
  String get noRecentAnalyses;

  /// No description provided for @unknownCrop.
  ///
  /// In en, this message translates to:
  /// **'Unknown Crop'**
  String get unknownCrop;

  /// No description provided for @noDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get noDate;

  /// No description provided for @unknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get unknown;

  /// No description provided for @warning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get warning;

  /// No description provided for @checkingStatus.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get checkingStatus;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @disconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get disconnected;

  /// No description provided for @aiDiseaseDetection.
  ///
  /// In en, this message translates to:
  /// **'AI Disease Detection'**
  String get aiDiseaseDetection;

  /// No description provided for @captureCropImage.
  ///
  /// In en, this message translates to:
  /// **'Capture Crop Image'**
  String get captureCropImage;

  /// No description provided for @analyzingCropImage.
  ///
  /// In en, this message translates to:
  /// **'Analyzing crop image...'**
  String get analyzingCropImage;

  /// No description provided for @analyzeThisImage.
  ///
  /// In en, this message translates to:
  /// **'Analyze This Image'**
  String get analyzeThisImage;

  /// No description provided for @chooseDifferentImage.
  ///
  /// In en, this message translates to:
  /// **'Choose Different Image'**
  String get chooseDifferentImage;

  /// No description provided for @captureOrUpload.
  ///
  /// In en, this message translates to:
  /// **'Capture or Upload Crop Image'**
  String get captureOrUpload;

  /// No description provided for @captureInstructions.
  ///
  /// In en, this message translates to:
  /// **'Take a clear photo of the crop leaf for accurate disease detection'**
  String get captureInstructions;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'📷 Take Photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'📁 Choose from Gallery'**
  String get chooseFromGallery;

  /// No description provided for @analysisFailed.
  ///
  /// In en, this message translates to:
  /// **'Analysis failed'**
  String get analysisFailed;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get resultsTitle;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No results available'**
  String get noResults;

  /// No description provided for @analysisResults.
  ///
  /// In en, this message translates to:
  /// **'Analysis Results'**
  String get analysisResults;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @partDetected.
  ///
  /// In en, this message translates to:
  /// **'Part Detected'**
  String get partDetected;

  /// No description provided for @statusHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get statusHealthy;

  /// No description provided for @statusUnhealthy.
  ///
  /// In en, this message translates to:
  /// **'Unhealthy'**
  String get statusUnhealthy;

  /// No description provided for @topPredictions.
  ///
  /// In en, this message translates to:
  /// **'Top Predictions'**
  String get topPredictions;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// No description provided for @recommendedFertilizers.
  ///
  /// In en, this message translates to:
  /// **'Recommended Fertilizers'**
  String get recommendedFertilizers;

  /// No description provided for @askChatbot.
  ///
  /// In en, this message translates to:
  /// **'Ask Chatbot'**
  String get askChatbot;

  /// No description provided for @contactExpert.
  ///
  /// In en, this message translates to:
  /// **'Contact Expert'**
  String get contactExpert;

  /// No description provided for @shareResults.
  ///
  /// In en, this message translates to:
  /// **'Share Results'**
  String get shareResults;

  /// No description provided for @analysisShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Analysis: {disease} ({confidence}% confidence)'**
  String analysisShareMessage(Object disease, Object confidence);

  /// No description provided for @analysisHistory.
  ///
  /// In en, this message translates to:
  /// **'Analysis History'**
  String get analysisHistory;

  /// No description provided for @errorLoadingHistory.
  ///
  /// In en, this message translates to:
  /// **'Error loading history'**
  String get errorLoadingHistory;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No analysis history yet'**
  String get noHistory;

  /// No description provided for @startAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Start analyzing crops to see history'**
  String get startAnalyzing;

  /// No description provided for @partWithValue.
  ///
  /// In en, this message translates to:
  /// **'Part: {value}'**
  String partWithValue(Object value);

  /// No description provided for @notAvailable.
  ///
  /// In en, this message translates to:
  /// **'N/A'**
  String get notAvailable;

  /// No description provided for @sarvamChat.
  ///
  /// In en, this message translates to:
  /// **'Sarvam Chat'**
  String get sarvamChat;

  /// No description provided for @noConversations.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get noConversations;

  /// No description provided for @startNewConversationHint.
  ///
  /// In en, this message translates to:
  /// **'Start a new conversation to get assistance'**
  String get startNewConversationHint;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// No description provided for @noResponse.
  ///
  /// In en, this message translates to:
  /// **'No response'**
  String get noResponse;

  /// No description provided for @quickReplyDisease.
  ///
  /// In en, this message translates to:
  /// **'What does this disease mean?'**
  String get quickReplyDisease;

  /// No description provided for @quickReplyFertilizers.
  ///
  /// In en, this message translates to:
  /// **'Show fertilizers'**
  String get quickReplyFertilizers;

  /// No description provided for @quickReplyPrevention.
  ///
  /// In en, this message translates to:
  /// **'Prevention tips'**
  String get quickReplyPrevention;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Monitor your farm with AI-powered drone analysis...'**
  String get welcomeDescription;

  /// No description provided for @generalSettings.
  ///
  /// In en, this message translates to:
  /// **'General Settings'**
  String get generalSettings;

  /// No description provided for @logoutConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirmation;

  /// No description provided for @defaultUserName.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get defaultUserName;

  /// No description provided for @defaultEmail.
  ///
  /// In en, this message translates to:
  /// **'user@example.com'**
  String get defaultEmail;

  /// No description provided for @notSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get notSet;

  /// No description provided for @phoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get phoneHint;

  /// No description provided for @phoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get phoneRequired;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get nameHint;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get nameRequired;

  /// No description provided for @yourDetails.
  ///
  /// In en, this message translates to:
  /// **'Your Details'**
  String get yourDetails;

  /// No description provided for @getExpertAdvice.
  ///
  /// In en, this message translates to:
  /// **'Get Expert Advice'**
  String get getExpertAdvice;

  /// No description provided for @expertIntro.
  ///
  /// In en, this message translates to:
  /// **'Our agricultural experts are ready to help you'**
  String get expertIntro;

  /// No description provided for @issueCategory.
  ///
  /// In en, this message translates to:
  /// **'Issue Category'**
  String get issueCategory;

  /// No description provided for @describeIssue.
  ///
  /// In en, this message translates to:
  /// **'Describe Your Issue'**
  String get describeIssue;

  /// No description provided for @describeIssueHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your problem in detail...'**
  String get describeIssueHint;

  /// No description provided for @issueDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Please describe your issue'**
  String get issueDescriptionRequired;

  /// No description provided for @submitRequest.
  ///
  /// In en, this message translates to:
  /// **'Submit Request'**
  String get submitRequest;

  /// No description provided for @successTitle.
  ///
  /// In en, this message translates to:
  /// **'Success!'**
  String get successTitle;

  /// No description provided for @requestSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your request has been submitted. An expert will contact you within 24 hours.'**
  String get requestSubmitted;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @responseTimeMessage.
  ///
  /// In en, this message translates to:
  /// **'Response Time: Experts typically respond within 24 hours'**
  String get responseTimeMessage;

  /// No description provided for @connectWithExpert.
  ///
  /// In en, this message translates to:
  /// **'Connect with Expert'**
  String get connectWithExpert;

  /// No description provided for @categoryDiseaseDiagnosis.
  ///
  /// In en, this message translates to:
  /// **'Disease Diagnosis'**
  String get categoryDiseaseDiagnosis;

  /// No description provided for @categoryPestControl.
  ///
  /// In en, this message translates to:
  /// **'Pest Control'**
  String get categoryPestControl;

  /// No description provided for @categorySoilManagement.
  ///
  /// In en, this message translates to:
  /// **'Soil Management'**
  String get categorySoilManagement;

  /// No description provided for @categoryIrrigation.
  ///
  /// In en, this message translates to:
  /// **'Irrigation'**
  String get categoryIrrigation;

  /// No description provided for @categoryFertilizerGuidance.
  ///
  /// In en, this message translates to:
  /// **'Fertilizer Guidance'**
  String get categoryFertilizerGuidance;

  /// No description provided for @categoryGeneralQuery.
  ///
  /// In en, this message translates to:
  /// **'General Query'**
  String get categoryGeneralQuery;

  /// No description provided for @aiPlantAnalysis.
  ///
  /// In en, this message translates to:
  /// **'AI Plant Analysis'**
  String get aiPlantAnalysis;

  /// No description provided for @coconutCareTitle.
  ///
  /// In en, this message translates to:
  /// **'Coconut Care AI'**
  String get coconutCareTitle;

  /// No description provided for @coconutCareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Analyze your coconut plants for diseases'**
  String get coconutCareSubtitle;

  /// No description provided for @backendOnline.
  ///
  /// In en, this message translates to:
  /// **'Backend Online'**
  String get backendOnline;

  /// No description provided for @backendOffline.
  ///
  /// In en, this message translates to:
  /// **'Backend Offline'**
  String get backendOffline;

  /// No description provided for @viewHistory.
  ///
  /// In en, this message translates to:
  /// **'View History'**
  String get viewHistory;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'kn'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'kn': return AppLocalizationsKn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
