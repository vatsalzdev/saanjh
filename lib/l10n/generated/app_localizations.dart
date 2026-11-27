import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Saanjh Care'**
  String get appTitle;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Gentle activities, shared moments'**
  String get appTagline;

  /// No description provided for @demoDataLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo data'**
  String get demoDataLabel;

  /// No description provided for @demoDataBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Demo data is on'**
  String get demoDataBannerTitle;

  /// No description provided for @demoDataBannerBody.
  ///
  /// In en, this message translates to:
  /// **'No real patient information is shown. Demo family portraits are illustrations, not real people.'**
  String get demoDataBannerBody;

  /// No description provided for @privacyNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get privacyNoticeTitle;

  /// No description provided for @privacyNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'This app keeps information on this device so you can use gentle activities and review activity.\n\nWhat is stored: the patient name you use in the app, game activity, care notes, settings, and family photos you choose to add.\n\nFamily photos: a photo is only saved when the patient or their legal guardian agrees, and the person in the photo agrees. You can remove a photo, remove a family member, or withdraw photo consent at any time.\n\nCaregiver PIN: the PIN protects caregiver and doctor areas on this device. If you forget the PIN, you can reset it on this device. Resetting the PIN does not delete care data or photos.\n\nActivity indicators show game activity only. They are not a diagnosis, a clinical score, or a prediction of health.\n\nThis is a demonstration build. Legal requirements such as the India DPDP Act or HIPAA must be reviewed before real-world use.'**
  String get privacyNoticeBody;

  /// No description provided for @closeButton.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButton;

  /// No description provided for @backButton.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backButton;

  /// No description provided for @backToWelcome.
  ///
  /// In en, this message translates to:
  /// **'Back to welcome'**
  String get backToWelcome;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @appVersionNumber.
  ///
  /// In en, this message translates to:
  /// **'0.2.0'**
  String get appVersionNumber;

  /// No description provided for @licensesLabel.
  ///
  /// In en, this message translates to:
  /// **'Licences and credits'**
  String get licensesLabel;

  /// No description provided for @notClinicalDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Activity indicators only. This app does not diagnose or measure memory clinically.'**
  String get notClinicalDisclaimer;

  /// No description provided for @loadingLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loadingLabel;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retryButton;

  /// No description provided for @pageNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'This page is not here'**
  String get pageNotFoundTitle;

  /// No description provided for @pageNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Let us go back to the welcome screen.'**
  String get pageNotFoundBody;

  /// No description provided for @chooseRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a role to preview'**
  String get chooseRoleTitle;

  /// No description provided for @chooseRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This is a demo role switcher. In everyday use, a caregiver starts Patient Mode.'**
  String get chooseRoleSubtitle;

  /// No description provided for @patientRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Patient mode'**
  String get patientRoleTitle;

  /// No description provided for @patientRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'A simple, quiet space for playing games.'**
  String get patientRoleDescription;

  /// No description provided for @caregiverRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get caregiverRoleTitle;

  /// No description provided for @caregiverRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'Family, settings and activity at a glance.'**
  String get caregiverRoleDescription;

  /// No description provided for @doctorRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get doctorRoleTitle;

  /// No description provided for @doctorRoleDescription.
  ///
  /// In en, this message translates to:
  /// **'Assigned patients and activity summaries.'**
  String get doctorRoleDescription;

  /// No description provided for @openPrivacyNotice.
  ///
  /// In en, this message translates to:
  /// **'Read the privacy notice'**
  String get openPrivacyNotice;

  /// No description provided for @roleCardSemantics.
  ///
  /// In en, this message translates to:
  /// **'Open {role}'**
  String roleCardSemantics(String role);

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @patientGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String patientGreeting(String name);

  /// No description provided for @patientEncouragingMessage.
  ///
  /// In en, this message translates to:
  /// **'It is lovely to see you. Take your time and enjoy yourself.'**
  String get patientEncouragingMessage;

  /// No description provided for @patientBeginTitle.
  ///
  /// In en, this message translates to:
  /// **'A place to begin'**
  String get patientBeginTitle;

  /// No description provided for @patientMoreActivitiesTitle.
  ///
  /// In en, this message translates to:
  /// **'More gentle activities'**
  String get patientMoreActivitiesTitle;

  /// No description provided for @patientMoreActivitiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose something else whenever you like.'**
  String get patientMoreActivitiesSubtitle;

  /// No description provided for @openButton.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openButton;

  /// No description provided for @startPlaying.
  ///
  /// In en, this message translates to:
  /// **'Start playing'**
  String get startPlaying;

  /// No description provided for @homeButton.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeButton;

  /// No description provided for @musicTitle.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get musicTitle;

  /// No description provided for @caregiverTitle.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get caregiverTitle;

  /// No description provided for @caregiverPatientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your patients'**
  String get caregiverPatientsTitle;

  /// No description provided for @caregiverPatientCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 patient} other{{count} patients}}'**
  String caregiverPatientCount(int count);

  /// No description provided for @patientAge.
  ///
  /// In en, this message translates to:
  /// **'Age {age}'**
  String patientAge(int age);

  /// No description provided for @familyMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 family member} other{{count} family members}}'**
  String familyMemberCount(int count);

  /// No description provided for @lastActivityLabel.
  ///
  /// In en, this message translates to:
  /// **'Last activity: {date}'**
  String lastActivityLabel(String date);

  /// No description provided for @noActivityYet.
  ///
  /// In en, this message translates to:
  /// **'No activity yet'**
  String get noActivityYet;

  /// No description provided for @syncStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get syncStatusTitle;

  /// No description provided for @syncStatusSample.
  ///
  /// In en, this message translates to:
  /// **'Demo data — stored on this device only'**
  String get syncStatusSample;

  /// No description provided for @caregiverPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Only patients assigned to this caregiver are shown.'**
  String get caregiverPreviewNote;

  /// No description provided for @doctorTitle.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get doctorTitle;

  /// No description provided for @doctorPatientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Assigned patients'**
  String get doctorPatientsTitle;

  /// No description provided for @assignedPatientCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 assigned patient} other{{count} assigned patients}}'**
  String assignedPatientCount(int count);

  /// No description provided for @doctorPreviewNote.
  ///
  /// In en, this message translates to:
  /// **'Only patients assigned to this doctor are shown. Activity indicators are not clinical assessments.'**
  String get doctorPreviewNote;

  /// No description provided for @gameMemoryRecallTitle.
  ///
  /// In en, this message translates to:
  /// **'Remember and Recall'**
  String get gameMemoryRecallTitle;

  /// No description provided for @gameMemoryRecallDescription.
  ///
  /// In en, this message translates to:
  /// **'Look at a few things, then answer a gentle question.'**
  String get gameMemoryRecallDescription;

  /// No description provided for @gameWhoIsThisTitle.
  ///
  /// In en, this message translates to:
  /// **'Who Is This?'**
  String get gameWhoIsThisTitle;

  /// No description provided for @gameWhoIsThisDescription.
  ///
  /// In en, this message translates to:
  /// **'See a familiar face and choose who it is.'**
  String get gameWhoIsThisDescription;

  /// No description provided for @gameWhatsMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'What’s Missing?'**
  String get gameWhatsMissingTitle;

  /// No description provided for @gameWhatsMissingDescription.
  ///
  /// In en, this message translates to:
  /// **'Notice which familiar thing has gone.'**
  String get gameWhatsMissingDescription;

  /// No description provided for @gameWhereDoesItBelongTitle.
  ///
  /// In en, this message translates to:
  /// **'Where Does It Belong?'**
  String get gameWhereDoesItBelongTitle;

  /// No description provided for @gameWhereDoesItBelongDescription.
  ///
  /// In en, this message translates to:
  /// **'Guide each thing to its cosy home.'**
  String get gameWhereDoesItBelongDescription;

  /// No description provided for @gameMemoryRecallShort.
  ///
  /// In en, this message translates to:
  /// **'Remember'**
  String get gameMemoryRecallShort;

  /// No description provided for @gameWhoIsThisShort.
  ///
  /// In en, this message translates to:
  /// **'Who is this?'**
  String get gameWhoIsThisShort;

  /// No description provided for @gameWhatsMissingShort.
  ///
  /// In en, this message translates to:
  /// **'What’s missing?'**
  String get gameWhatsMissingShort;

  /// No description provided for @gameWhereDoesItBelongShort.
  ///
  /// In en, this message translates to:
  /// **'Where does it belong?'**
  String get gameWhereDoesItBelongShort;

  /// No description provided for @difficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get difficultyMedium;

  /// No description provided for @difficultyAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get difficultyAdvanced;

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
