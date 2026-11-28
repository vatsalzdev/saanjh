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

  /// No description provided for @privacyNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy notice'**
  String get privacyNoticeTitle;

  /// No description provided for @privacyNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'This app keeps your information on this device so you can enjoy gentle activities whenever you like.\n\nWhat is stored: your name, game activity, your daily mood check-in, settings, and family photos you choose to add. Nothing is sent to a server.\n\nFamily photos: a photo is only saved with your consent and the consent of the person pictured. You can remove a photo or a family member at any time.\n\nStreaks and activity indicators show game activity only. They are not a diagnosis, a clinical score, or a prediction of health.'**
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
  /// **'Something got in the way. Let\'s begin again.'**
  String get errorGeneric;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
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
  /// **'Welcome to Saanjh Care'**
  String get chooseRoleTitle;

  /// No description provided for @chooseRoleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A caregiver starts Patient Mode before sharing the app.'**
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

  /// No description provided for @dailyCheckInTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily check-in'**
  String get dailyCheckInTitle;

  /// No description provided for @dailyCheckInGreeting.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}. Today is {date}.'**
  String dailyCheckInGreeting(String greeting, String name, String date);

  /// No description provided for @moodHappy.
  ///
  /// In en, this message translates to:
  /// **'Happy'**
  String get moodHappy;

  /// No description provided for @moodOkay.
  ///
  /// In en, this message translates to:
  /// **'Okay'**
  String get moodOkay;

  /// No description provided for @moodSad.
  ///
  /// In en, this message translates to:
  /// **'Sad'**
  String get moodSad;

  /// No description provided for @moodSaved.
  ///
  /// In en, this message translates to:
  /// **'Thank you. Your mood is saved on this device.'**
  String get moodSaved;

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
  /// **'Stored on this device only'**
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

  /// No description provided for @gameOddOneOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Odd One Out'**
  String get gameOddOneOutTitle;

  /// No description provided for @gameOddOneOutDescription.
  ///
  /// In en, this message translates to:
  /// **'Find the picture that is a little different.'**
  String get gameOddOneOutDescription;

  /// No description provided for @gameOddOneOutOption.
  ///
  /// In en, this message translates to:
  /// **'Option {value}'**
  String gameOddOneOutOption(int value);

  /// No description provided for @gameOddOneOutDifferent.
  ///
  /// In en, this message translates to:
  /// **'slightly turned'**
  String get gameOddOneOutDifferent;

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

  /// No description provided for @gameOddOneOutShort.
  ///
  /// In en, this message translates to:
  /// **'Odd one out'**
  String get gameOddOneOutShort;

  /// No description provided for @memoryLaneTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory Lane'**
  String get memoryLaneTitle;

  /// No description provided for @memoryLaneDescription.
  ///
  /// In en, this message translates to:
  /// **'Look through familiar places and things, at your own pace.'**
  String get memoryLaneDescription;

  /// No description provided for @reminiscenceIntro.
  ///
  /// In en, this message translates to:
  /// **'Take your time. Swipe when you feel ready.'**
  String get reminiscenceIntro;

  /// No description provided for @reminiscenceOldCinema.
  ///
  /// In en, this message translates to:
  /// **'Old Cinema'**
  String get reminiscenceOldCinema;

  /// No description provided for @reminiscenceClassicCar.
  ///
  /// In en, this message translates to:
  /// **'Classic Car'**
  String get reminiscenceClassicCar;

  /// No description provided for @reminiscenceGarden.
  ///
  /// In en, this message translates to:
  /// **'Beautiful Garden'**
  String get reminiscenceGarden;

  /// No description provided for @reminiscenceFood.
  ///
  /// In en, this message translates to:
  /// **'Traditional Food'**
  String get reminiscenceFood;

  /// No description provided for @reminiscencePage.
  ///
  /// In en, this message translates to:
  /// **'Picture {current} of {total}'**
  String reminiscencePage(int current, int total);

  /// No description provided for @managePicturesButton.
  ///
  /// In en, this message translates to:
  /// **'Manage pictures'**
  String get managePicturesButton;

  /// No description provided for @reminiscenceEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Your pictures'**
  String get reminiscenceEditTitle;

  /// No description provided for @reminiscencePersonalPicture.
  ///
  /// In en, this message translates to:
  /// **'Personal picture'**
  String get reminiscencePersonalPicture;

  /// No description provided for @addReminiscencePicture.
  ///
  /// In en, this message translates to:
  /// **'Add a picture'**
  String get addReminiscencePicture;

  /// No description provided for @editReminiscencePicture.
  ///
  /// In en, this message translates to:
  /// **'Edit picture'**
  String get editReminiscencePicture;

  /// No description provided for @reminiscenceCaptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Caption'**
  String get reminiscenceCaptionLabel;

  /// No description provided for @reminiscenceCaptionHint.
  ///
  /// In en, this message translates to:
  /// **'A short note, like \'Our wedding day\''**
  String get reminiscenceCaptionHint;

  /// No description provided for @reminiscenceCaptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a short caption for this picture.'**
  String get reminiscenceCaptionRequired;

  /// No description provided for @reminiscencePickPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture'**
  String get reminiscencePickPhoto;

  /// No description provided for @reminiscenceChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change picture'**
  String get reminiscenceChangePhoto;

  /// No description provided for @reminiscenceSave.
  ///
  /// In en, this message translates to:
  /// **'Save picture'**
  String get reminiscenceSave;

  /// No description provided for @deleteReminiscencePicture.
  ///
  /// In en, this message translates to:
  /// **'Delete picture'**
  String get deleteReminiscencePicture;

  /// No description provided for @deleteReminiscenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this picture?'**
  String get deleteReminiscenceTitle;

  /// No description provided for @deleteReminiscenceBody.
  ///
  /// In en, this message translates to:
  /// **'The picture and its caption will be removed from this device.'**
  String get deleteReminiscenceBody;

  /// No description provided for @reminiscenceEmpty.
  ///
  /// In en, this message translates to:
  /// **'No personal pictures yet. Add one to start your own Memory Lane.'**
  String get reminiscenceEmpty;

  /// No description provided for @reminiscenceSaved.
  ///
  /// In en, this message translates to:
  /// **'Picture saved.'**
  String get reminiscenceSaved;

  /// No description provided for @reminiscenceDeleted.
  ///
  /// In en, this message translates to:
  /// **'Picture deleted.'**
  String get reminiscenceDeleted;

  /// No description provided for @reminiscenceSaveError.
  ///
  /// In en, this message translates to:
  /// **'We could not save this picture. Your album is unchanged.'**
  String get reminiscenceSaveError;

  /// No description provided for @reminiscenceDeleteError.
  ///
  /// In en, this message translates to:
  /// **'We could not remove this picture. It is still in your album.'**
  String get reminiscenceDeleteError;

  /// No description provided for @reminiscencePhotoError.
  ///
  /// In en, this message translates to:
  /// **'Choose a picture from your gallery.'**
  String get reminiscencePhotoError;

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

  /// No description provided for @observationTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Observation time: {seconds} seconds'**
  String observationTimeLabel(int seconds);

  /// No description provided for @stillModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Still mode'**
  String get stillModeTitle;

  /// No description provided for @stillModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Keeps the sorting game still, with no falling motion.'**
  String get stillModeDescription;

  /// No description provided for @takeYourTime.
  ///
  /// In en, this message translates to:
  /// **'Take your time.'**
  String get takeYourTime;

  /// No description provided for @relationshipMother.
  ///
  /// In en, this message translates to:
  /// **'Mother'**
  String get relationshipMother;

  /// No description provided for @relationshipFather.
  ///
  /// In en, this message translates to:
  /// **'Father'**
  String get relationshipFather;

  /// No description provided for @relationshipSon.
  ///
  /// In en, this message translates to:
  /// **'Son'**
  String get relationshipSon;

  /// No description provided for @relationshipDaughter.
  ///
  /// In en, this message translates to:
  /// **'Daughter'**
  String get relationshipDaughter;

  /// No description provided for @relationshipSpouse.
  ///
  /// In en, this message translates to:
  /// **'Spouse'**
  String get relationshipSpouse;

  /// No description provided for @relationshipWife.
  ///
  /// In en, this message translates to:
  /// **'Wife'**
  String get relationshipWife;

  /// No description provided for @relationshipHusband.
  ///
  /// In en, this message translates to:
  /// **'Husband'**
  String get relationshipHusband;

  /// No description provided for @relationshipBrother.
  ///
  /// In en, this message translates to:
  /// **'Brother'**
  String get relationshipBrother;

  /// No description provided for @relationshipSister.
  ///
  /// In en, this message translates to:
  /// **'Sister'**
  String get relationshipSister;

  /// No description provided for @relationshipSibling.
  ///
  /// In en, this message translates to:
  /// **'Sibling'**
  String get relationshipSibling;

  /// No description provided for @relationshipGrandchild.
  ///
  /// In en, this message translates to:
  /// **'Grandchild'**
  String get relationshipGrandchild;

  /// No description provided for @relationshipFriend.
  ///
  /// In en, this message translates to:
  /// **'Friend'**
  String get relationshipFriend;

  /// No description provided for @relationshipOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get relationshipOther;

  /// No description provided for @categoryKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get categoryKitchen;

  /// No description provided for @categoryBathroom.
  ///
  /// In en, this message translates to:
  /// **'Bathroom'**
  String get categoryBathroom;

  /// No description provided for @categoryBedroom.
  ///
  /// In en, this message translates to:
  /// **'Bedroom'**
  String get categoryBedroom;

  /// No description provided for @categoryLivingRoom.
  ///
  /// In en, this message translates to:
  /// **'Living room'**
  String get categoryLivingRoom;

  /// No description provided for @categoryClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get categoryClothing;

  /// No description provided for @categoryFruit.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get categoryFruit;

  /// No description provided for @categoryVegetable.
  ///
  /// In en, this message translates to:
  /// **'Vegetable'**
  String get categoryVegetable;

  /// No description provided for @categoryAnimal.
  ///
  /// In en, this message translates to:
  /// **'Animal'**
  String get categoryAnimal;

  /// No description provided for @categoryGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden and outdoors'**
  String get categoryGarden;

  /// No description provided for @metricResponseAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Response accuracy'**
  String get metricResponseAccuracy;

  /// No description provided for @metricAssistanceRate.
  ///
  /// In en, this message translates to:
  /// **'Assistance rate'**
  String get metricAssistanceRate;

  /// No description provided for @metricCompletionRate.
  ///
  /// In en, this message translates to:
  /// **'Completion rate'**
  String get metricCompletionRate;

  /// No description provided for @metricEngagementIndicator.
  ///
  /// In en, this message translates to:
  /// **'Engagement indicator'**
  String get metricEngagementIndicator;

  /// No description provided for @metricExplanationEngagement.
  ///
  /// In en, this message translates to:
  /// **'A 0–100 indicator built from sessions in the last 7 days and completion rate. It reflects game activity only.'**
  String get metricExplanationEngagement;

  /// No description provided for @noDataYet.
  ///
  /// In en, this message translates to:
  /// **'No activity data yet'**
  String get noDataYet;

  /// No description provided for @completionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completionCompleted;

  /// No description provided for @completionExitedEarly.
  ///
  /// In en, this message translates to:
  /// **'Took a break'**
  String get completionExitedEarly;

  /// No description provided for @completionAbandoned.
  ///
  /// In en, this message translates to:
  /// **'Left without finishing'**
  String get completionAbandoned;

  /// No description provided for @alertNoActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'No recent game activity'**
  String get alertNoActivityTitle;

  /// No description provided for @alertReducedActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Less activity than usual'**
  String get alertReducedActivityTitle;

  /// No description provided for @alertIncreasedAssistanceTitle.
  ///
  /// In en, this message translates to:
  /// **'More help than usual'**
  String get alertIncreasedAssistanceTitle;

  /// No description provided for @alertStateNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get alertStateNew;

  /// No description provided for @alertStateAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Acknowledged'**
  String get alertStateAcknowledged;

  /// No description provided for @alertStateReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get alertStateReviewed;

  /// No description provided for @roleCaregiver.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get roleCaregiver;

  /// No description provided for @roleDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get roleDoctor;

  /// No description provided for @addFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Add a family member'**
  String get addFamilyMember;

  /// No description provided for @familyDisplayModeTitle.
  ///
  /// In en, this message translates to:
  /// **'How should we ask?'**
  String get familyDisplayModeTitle;

  /// No description provided for @familyDisplayModeRelationship.
  ///
  /// In en, this message translates to:
  /// **'Ask with relationship'**
  String get familyDisplayModeRelationship;

  /// No description provided for @familyDisplayModeName.
  ///
  /// In en, this message translates to:
  /// **'Ask with name'**
  String get familyDisplayModeName;

  /// No description provided for @activeFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Shown in games'**
  String get activeFamilyMember;

  /// No description provided for @hiddenFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Hidden from games'**
  String get hiddenFamilyMember;

  /// No description provided for @photoConsentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Consent recorded on {date} by {name}'**
  String photoConsentRecorded(String date, String name);

  /// No description provided for @pinIncorrect.
  ///
  /// In en, this message translates to:
  /// **'That PIN did not match. Let\'s begin again.'**
  String get pinIncorrect;

  /// No description provided for @pinIncorrectRemaining.
  ///
  /// In en, this message translates to:
  /// **'That PIN did not match. {count, plural, =1{1 attempt left.} other{{count} attempts left.}}'**
  String pinIncorrectRemaining(int count);

  /// No description provided for @pinLocked.
  ///
  /// In en, this message translates to:
  /// **'Let\'s pause a few minutes, then begin again.'**
  String get pinLocked;

  /// No description provided for @pinStorageError.
  ///
  /// In en, this message translates to:
  /// **'The caregiver PIN could not be saved. Let\'s begin again.'**
  String get pinStorageError;

  /// No description provided for @pinCheckError.
  ///
  /// In en, this message translates to:
  /// **'The PIN cannot be checked right now. Let\'s begin again.'**
  String get pinCheckError;

  /// No description provided for @pinSaveError.
  ///
  /// In en, this message translates to:
  /// **'The caregiver PIN could not be saved. Let\'s begin again.'**
  String get pinSaveError;

  /// No description provided for @pinFourDigits.
  ///
  /// In en, this message translates to:
  /// **'Please use exactly four digits.'**
  String get pinFourDigits;

  /// No description provided for @pinLabel.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get pinLabel;

  /// No description provided for @pinSetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a caregiver PIN'**
  String get pinSetTitle;

  /// No description provided for @pinSetBody.
  ///
  /// In en, this message translates to:
  /// **'Choose four digits. You will need this PIN to leave Patient Mode or open caregiver and doctor areas.'**
  String get pinSetBody;

  /// No description provided for @pinConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the same PIN again'**
  String get pinConfirmTitle;

  /// No description provided for @pinConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the same four digits to confirm.'**
  String get pinConfirmBody;

  /// No description provided for @pinSave.
  ///
  /// In en, this message translates to:
  /// **'Save PIN'**
  String get pinSave;

  /// No description provided for @pinEnterTitle.
  ///
  /// In en, this message translates to:
  /// **'Caregiver PIN'**
  String get pinEnterTitle;

  /// No description provided for @pinEnterBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the caregiver PIN to continue.'**
  String get pinEnterBody;

  /// No description provided for @pinRecoveryNote.
  ///
  /// In en, this message translates to:
  /// **'If you forget this PIN, you can reset it on this device. Resetting the PIN clears only the PIN and keeps care data and photos on this device. The old PIN cannot be recovered.'**
  String get pinRecoveryNote;

  /// No description provided for @pinForgot.
  ///
  /// In en, this message translates to:
  /// **'Forgot PIN?'**
  String get pinForgot;

  /// No description provided for @pinResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset this PIN?'**
  String get pinResetTitle;

  /// No description provided for @pinResetBody.
  ///
  /// In en, this message translates to:
  /// **'Resetting the PIN clears only the PIN on this device. Care data, notes and photos stay here. The old PIN cannot be recovered.'**
  String get pinResetBody;

  /// No description provided for @pinResetAction.
  ///
  /// In en, this message translates to:
  /// **'Reset PIN'**
  String get pinResetAction;

  /// No description provided for @musicPlay.
  ///
  /// In en, this message translates to:
  /// **'Play music'**
  String get musicPlay;

  /// No description provided for @musicPause.
  ///
  /// In en, this message translates to:
  /// **'Pause music'**
  String get musicPause;

  /// No description provided for @musicVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get musicVolume;

  /// No description provided for @instructionMemoryRecallObserve.
  ///
  /// In en, this message translates to:
  /// **'Look carefully and remember these things.'**
  String get instructionMemoryRecallObserve;

  /// No description provided for @instructionMemoryRecallQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which one did you see?'**
  String get instructionMemoryRecallQuestion;

  /// No description provided for @instructionWhoIsThis.
  ///
  /// In en, this message translates to:
  /// **'Who is this?'**
  String get instructionWhoIsThis;

  /// No description provided for @instructionWhatsMissing.
  ///
  /// In en, this message translates to:
  /// **'What is missing?'**
  String get instructionWhatsMissing;

  /// No description provided for @instructionSorting.
  ///
  /// In en, this message translates to:
  /// **'Where does this belong?'**
  String get instructionSorting;

  /// No description provided for @instructionOddOneOut.
  ///
  /// In en, this message translates to:
  /// **'Tap the picture that looks a little different.'**
  String get instructionOddOneOut;

  /// No description provided for @feedbackTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Let’s look at this one.'**
  String get feedbackTryAgain;

  /// No description provided for @feedbackCorrect.
  ///
  /// In en, this message translates to:
  /// **'This one. Let’s keep going.'**
  String get feedbackCorrect;

  /// No description provided for @feedbackAssisted.
  ///
  /// In en, this message translates to:
  /// **'Here it is. Let’s look together.'**
  String get feedbackAssisted;

  /// No description provided for @feedbackPause.
  ///
  /// In en, this message translates to:
  /// **'Take all the time you need.'**
  String get feedbackPause;

  /// No description provided for @gameSaveError.
  ///
  /// In en, this message translates to:
  /// **'We could not save this session. Let\'s begin again.'**
  String get gameSaveError;

  /// No description provided for @speechUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The spoken instructions are not available right now. The words are still here to read.'**
  String get speechUnavailable;

  /// No description provided for @hintButton.
  ///
  /// In en, this message translates to:
  /// **'A little hint'**
  String get hintButton;

  /// No description provided for @replayInstructions.
  ///
  /// In en, this message translates to:
  /// **'Hear the instructions again'**
  String get replayInstructions;

  /// No description provided for @readyButton.
  ///
  /// In en, this message translates to:
  /// **'I’m ready'**
  String get readyButton;

  /// No description provided for @sessionSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'A lovely session'**
  String get sessionSummaryTitle;

  /// No description provided for @sessionSummaryBody.
  ///
  /// In en, this message translates to:
  /// **'You did really well today. Thank you for spending this time with us.'**
  String get sessionSummaryBody;

  /// No description provided for @objectTawa.
  ///
  /// In en, this message translates to:
  /// **'Tawa'**
  String get objectTawa;

  /// No description provided for @objectLota.
  ///
  /// In en, this message translates to:
  /// **'Lota'**
  String get objectLota;

  /// No description provided for @objectThali.
  ///
  /// In en, this message translates to:
  /// **'Thali'**
  String get objectThali;

  /// No description provided for @objectChaiCup.
  ///
  /// In en, this message translates to:
  /// **'Chai cup'**
  String get objectChaiCup;

  /// No description provided for @objectSpoon.
  ///
  /// In en, this message translates to:
  /// **'Spoon'**
  String get objectSpoon;

  /// No description provided for @objectPot.
  ///
  /// In en, this message translates to:
  /// **'Pot'**
  String get objectPot;

  /// No description provided for @objectKettle.
  ///
  /// In en, this message translates to:
  /// **'Kettle'**
  String get objectKettle;

  /// No description provided for @objectBowl.
  ///
  /// In en, this message translates to:
  /// **'Bowl'**
  String get objectBowl;

  /// No description provided for @objectToothbrush.
  ///
  /// In en, this message translates to:
  /// **'Toothbrush'**
  String get objectToothbrush;

  /// No description provided for @objectSoap.
  ///
  /// In en, this message translates to:
  /// **'Soap'**
  String get objectSoap;

  /// No description provided for @objectBathtub.
  ///
  /// In en, this message translates to:
  /// **'Bathtub'**
  String get objectBathtub;

  /// No description provided for @objectShower.
  ///
  /// In en, this message translates to:
  /// **'Shower'**
  String get objectShower;

  /// No description provided for @objectMirror.
  ///
  /// In en, this message translates to:
  /// **'Mirror'**
  String get objectMirror;

  /// No description provided for @objectComb.
  ///
  /// In en, this message translates to:
  /// **'Comb'**
  String get objectComb;

  /// No description provided for @objectBed.
  ///
  /// In en, this message translates to:
  /// **'Bed'**
  String get objectBed;

  /// No description provided for @objectLamp.
  ///
  /// In en, this message translates to:
  /// **'Lamp'**
  String get objectLamp;

  /// No description provided for @objectAlarmClock.
  ///
  /// In en, this message translates to:
  /// **'Alarm clock'**
  String get objectAlarmClock;

  /// No description provided for @objectWindow.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get objectWindow;

  /// No description provided for @objectDoor.
  ///
  /// In en, this message translates to:
  /// **'Door'**
  String get objectDoor;

  /// No description provided for @objectTelevision.
  ///
  /// In en, this message translates to:
  /// **'Television'**
  String get objectTelevision;

  /// No description provided for @objectChair.
  ///
  /// In en, this message translates to:
  /// **'Chair'**
  String get objectChair;

  /// No description provided for @objectBook.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get objectBook;

  /// No description provided for @objectTelephone.
  ///
  /// In en, this message translates to:
  /// **'Telephone'**
  String get objectTelephone;

  /// No description provided for @objectShirt.
  ///
  /// In en, this message translates to:
  /// **'Shirt'**
  String get objectShirt;

  /// No description provided for @objectSaree.
  ///
  /// In en, this message translates to:
  /// **'Saree'**
  String get objectSaree;

  /// No description provided for @objectKurta.
  ///
  /// In en, this message translates to:
  /// **'Kurta'**
  String get objectKurta;

  /// No description provided for @objectShoe.
  ///
  /// In en, this message translates to:
  /// **'Shoe'**
  String get objectShoe;

  /// No description provided for @objectSandal.
  ///
  /// In en, this message translates to:
  /// **'Sandal'**
  String get objectSandal;

  /// No description provided for @objectScarf.
  ///
  /// In en, this message translates to:
  /// **'Scarf'**
  String get objectScarf;

  /// No description provided for @objectHandbag.
  ///
  /// In en, this message translates to:
  /// **'Handbag'**
  String get objectHandbag;

  /// No description provided for @objectApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get objectApple;

  /// No description provided for @objectBanana.
  ///
  /// In en, this message translates to:
  /// **'Banana'**
  String get objectBanana;

  /// No description provided for @objectMango.
  ///
  /// In en, this message translates to:
  /// **'Mango'**
  String get objectMango;

  /// No description provided for @objectOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get objectOrange;

  /// No description provided for @objectGrapes.
  ///
  /// In en, this message translates to:
  /// **'Grapes'**
  String get objectGrapes;

  /// No description provided for @objectWatermelon.
  ///
  /// In en, this message translates to:
  /// **'Watermelon'**
  String get objectWatermelon;

  /// No description provided for @objectTomato.
  ///
  /// In en, this message translates to:
  /// **'Tomato'**
  String get objectTomato;

  /// No description provided for @objectBrinjal.
  ///
  /// In en, this message translates to:
  /// **'Brinjal'**
  String get objectBrinjal;

  /// No description provided for @objectCarrot.
  ///
  /// In en, this message translates to:
  /// **'Carrot'**
  String get objectCarrot;

  /// No description provided for @objectCorn.
  ///
  /// In en, this message translates to:
  /// **'Corn'**
  String get objectCorn;

  /// No description provided for @objectPotato.
  ///
  /// In en, this message translates to:
  /// **'Potato'**
  String get objectPotato;

  /// No description provided for @objectCat.
  ///
  /// In en, this message translates to:
  /// **'Cat'**
  String get objectCat;

  /// No description provided for @objectDog.
  ///
  /// In en, this message translates to:
  /// **'Dog'**
  String get objectDog;

  /// No description provided for @objectCow.
  ///
  /// In en, this message translates to:
  /// **'Cow'**
  String get objectCow;

  /// No description provided for @objectElephant.
  ///
  /// In en, this message translates to:
  /// **'Elephant'**
  String get objectElephant;

  /// No description provided for @objectParrot.
  ///
  /// In en, this message translates to:
  /// **'Parrot'**
  String get objectParrot;

  /// No description provided for @objectFish.
  ///
  /// In en, this message translates to:
  /// **'Fish'**
  String get objectFish;

  /// No description provided for @objectFlower.
  ///
  /// In en, this message translates to:
  /// **'Flower'**
  String get objectFlower;

  /// No description provided for @objectTree.
  ///
  /// In en, this message translates to:
  /// **'Tree'**
  String get objectTree;

  /// No description provided for @objectDiya.
  ///
  /// In en, this message translates to:
  /// **'Diya'**
  String get objectDiya;

  /// No description provided for @objectHandFan.
  ///
  /// In en, this message translates to:
  /// **'Hand fan'**
  String get objectHandFan;

  /// No description provided for @objectUmbrella.
  ///
  /// In en, this message translates to:
  /// **'Umbrella'**
  String get objectUmbrella;

  /// No description provided for @objectBicycle.
  ///
  /// In en, this message translates to:
  /// **'Bicycle'**
  String get objectBicycle;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @nextButton.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextButton;

  /// No description provided for @finishButton.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finishButton;

  /// No description provided for @finishNowButton.
  ///
  /// In en, this message translates to:
  /// **'Finish for now'**
  String get finishNowButton;

  /// No description provided for @keepPlayingButton.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get keepPlayingButton;

  /// No description provided for @leaveGameTitle.
  ///
  /// In en, this message translates to:
  /// **'Finish for now?'**
  String get leaveGameTitle;

  /// No description provided for @leaveGameBody.
  ///
  /// In en, this message translates to:
  /// **'You can come back to this game whenever you like.'**
  String get leaveGameBody;

  /// No description provided for @gameUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'More photos needed'**
  String get gameUnavailableTitle;

  /// No description provided for @gameUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'We need more photos to play this game!'**
  String get gameUnavailableBody;

  /// No description provided for @gameNoQuestionsTitle.
  ///
  /// In en, this message translates to:
  /// **'This game is not ready'**
  String get gameNoQuestionsTitle;

  /// No description provided for @gameNoQuestionsBody.
  ///
  /// In en, this message translates to:
  /// **'Ask your caregiver to check the game settings.'**
  String get gameNoQuestionsBody;

  /// No description provided for @musicTrackMorning.
  ///
  /// In en, this message translates to:
  /// **'Morning raag'**
  String get musicTrackMorning;

  /// No description provided for @musicTrackEvening.
  ///
  /// In en, this message translates to:
  /// **'Evening calm'**
  String get musicTrackEvening;

  /// No description provided for @musicTrackGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden breeze'**
  String get musicTrackGarden;

  /// No description provided for @musicNowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing: {track}'**
  String musicNowPlaying(String track);

  /// No description provided for @musicChooseTrack.
  ///
  /// In en, this message translates to:
  /// **'Choose music'**
  String get musicChooseTrack;

  /// No description provided for @musicStartError.
  ///
  /// In en, this message translates to:
  /// **'Music could not start. The games still work.'**
  String get musicStartError;

  /// No description provided for @musicControlError.
  ///
  /// In en, this message translates to:
  /// **'Music could not change right now. The games still work.'**
  String get musicControlError;

  /// No description provided for @caregiverAreaButton.
  ///
  /// In en, this message translates to:
  /// **'Caregiver'**
  String get caregiverAreaButton;

  /// No description provided for @pinSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a caregiver PIN'**
  String get pinSetupTitle;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two PINs did not match.'**
  String get pinMismatch;

  /// No description provided for @pinChangeButton.
  ///
  /// In en, this message translates to:
  /// **'Change caregiver PIN'**
  String get pinChangeButton;

  /// No description provided for @pinVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Caregiver PIN'**
  String get pinVerifyTitle;

  /// No description provided for @unlockButton.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlockButton;

  /// No description provided for @caregiverPatientNotFound.
  ///
  /// In en, this message translates to:
  /// **'This patient is not available.'**
  String get caregiverPatientNotFound;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewTitle;

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent activity'**
  String get activityTitle;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Game settings'**
  String get settingsTitle;

  /// No description provided for @saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveButton;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get settingsSaved;

  /// No description provided for @settingsSaveError.
  ///
  /// In en, this message translates to:
  /// **'The settings could not be saved. Let\'s begin again.'**
  String get settingsSaveError;

  /// No description provided for @familySectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get familySectionTitle;

  /// No description provided for @observationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Care notes'**
  String get observationsTitle;

  /// No description provided for @addObservation.
  ///
  /// In en, this message translates to:
  /// **'Add a note'**
  String get addObservation;

  /// No description provided for @observationHint.
  ///
  /// In en, this message translates to:
  /// **'A short note for the care team'**
  String get observationHint;

  /// No description provided for @saveObservation.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get saveObservation;

  /// No description provided for @noObservations.
  ///
  /// In en, this message translates to:
  /// **'No notes yet'**
  String get noObservations;

  /// No description provided for @alertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alertsTitle;

  /// No description provided for @alertsNone.
  ///
  /// In en, this message translates to:
  /// **'No alerts'**
  String get alertsNone;

  /// No description provided for @acknowledgeButton.
  ///
  /// In en, this message translates to:
  /// **'Acknowledge'**
  String get acknowledgeButton;

  /// No description provided for @reviewButton.
  ///
  /// In en, this message translates to:
  /// **'Mark reviewed'**
  String get reviewButton;

  /// No description provided for @alertActivityNote.
  ///
  /// In en, this message translates to:
  /// **'Based on game activity only.'**
  String get alertActivityNote;

  /// No description provided for @familyEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Family member'**
  String get familyEditTitle;

  /// No description provided for @familyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get familyNameLabel;

  /// No description provided for @familyRelationshipLabel.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get familyRelationshipLabel;

  /// No description provided for @familyPhotoLabel.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get familyPhotoLabel;

  /// No description provided for @addPhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhotoButton;

  /// No description provided for @changePhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhotoButton;

  /// No description provided for @removePhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhotoButton;

  /// No description provided for @saveFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Save family member'**
  String get saveFamilyMember;

  /// No description provided for @deleteFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Delete family member'**
  String get deleteFamilyMember;

  /// No description provided for @deleteFamilyMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this family member?'**
  String get deleteFamilyMemberTitle;

  /// No description provided for @deleteFamilyMemberBody.
  ///
  /// In en, this message translates to:
  /// **'Their photo and details will be removed from this device.'**
  String get deleteFamilyMemberBody;

  /// No description provided for @deleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @familyNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get familyNameRequired;

  /// No description provided for @consentPatientCheckbox.
  ///
  /// In en, this message translates to:
  /// **'The patient or their legal guardian agrees to this photo being used.'**
  String get consentPatientCheckbox;

  /// No description provided for @consentPicturedCheckbox.
  ///
  /// In en, this message translates to:
  /// **'The person in the photo agrees to it being used.'**
  String get consentPicturedCheckbox;

  /// No description provided for @consentRequired.
  ///
  /// In en, this message translates to:
  /// **'Both consent confirmations are needed to use a photo.'**
  String get consentRequired;

  /// No description provided for @photoOptionalNote.
  ///
  /// In en, this message translates to:
  /// **'A photo is optional. Consent is required before a photo can be shown in games.'**
  String get photoOptionalNote;

  /// No description provided for @familySaved.
  ///
  /// In en, this message translates to:
  /// **'Family member saved.'**
  String get familySaved;

  /// No description provided for @familyDeleteError.
  ///
  /// In en, this message translates to:
  /// **'The family member could not be removed. Let\'s begin again.'**
  String get familyDeleteError;

  /// No description provided for @familyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Family member deleted.'**
  String get familyDeleted;

  /// No description provided for @photoSaveError.
  ///
  /// In en, this message translates to:
  /// **'That photo could not be saved here. Let\'s begin again.'**
  String get photoSaveError;

  /// No description provided for @familySaveError.
  ///
  /// In en, this message translates to:
  /// **'The family member could not be saved. Let\'s begin again.'**
  String get familySaveError;

  /// No description provided for @chartActivityTitle.
  ///
  /// In en, this message translates to:
  /// **'Sessions per day'**
  String get chartActivityTitle;

  /// No description provided for @chartAccuracyTitle.
  ///
  /// In en, this message translates to:
  /// **'Response accuracy by day'**
  String get chartAccuracyTitle;

  /// No description provided for @last14Days.
  ///
  /// In en, this message translates to:
  /// **'Last 14 days'**
  String get last14Days;

  /// No description provided for @noSessionsInRange.
  ///
  /// In en, this message translates to:
  /// **'No sessions in this period.'**
  String get noSessionsInRange;

  /// No description provided for @engagementOutOf100.
  ///
  /// In en, this message translates to:
  /// **'{value} out of 100'**
  String engagementOutOf100(int value);

  /// No description provided for @sessionsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session this week} other{{count} sessions this week}}'**
  String sessionsThisWeek(int count);

  /// No description provided for @doctorPatientNote.
  ///
  /// In en, this message translates to:
  /// **'Activity review only. Not a clinical assessment.'**
  String get doctorPatientNote;

  /// No description provided for @settingsGameQuestions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}}'**
  String settingsGameQuestions(int count);

  /// No description provided for @patientModeExitHint.
  ///
  /// In en, this message translates to:
  /// **'A caregiver PIN is needed to leave this mode.'**
  String get patientModeExitHint;

  /// No description provided for @correctAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'This one. Let’s keep going.'**
  String get correctAnswerLabel;

  /// No description provided for @sessionQuestionsValue.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} first try'**
  String sessionQuestionsValue(int correct, int total);

  /// No description provided for @caregiverLockedNote.
  ///
  /// In en, this message translates to:
  /// **'Only a caregiver can open the caregiver area.'**
  String get caregiverLockedNote;

  /// No description provided for @observationSaved.
  ///
  /// In en, this message translates to:
  /// **'Note saved.'**
  String get observationSaved;

  /// No description provided for @observationSaveError.
  ///
  /// In en, this message translates to:
  /// **'The note could not be saved. Let\'s begin again.'**
  String get observationSaveError;

  /// No description provided for @alertAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'Alert acknowledged.'**
  String get alertAcknowledged;

  /// No description provided for @alertReviewed.
  ///
  /// In en, this message translates to:
  /// **'Alert marked reviewed.'**
  String get alertReviewed;

  /// No description provided for @familyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No family members have been added yet.'**
  String get familyEmpty;

  /// No description provided for @editFamilyMember.
  ///
  /// In en, this message translates to:
  /// **'Edit family member'**
  String get editFamilyMember;

  /// No description provided for @musicOffNote.
  ///
  /// In en, this message translates to:
  /// **'Music has been turned off in game settings.'**
  String get musicOffNote;

  /// No description provided for @chartSessionsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session in the last 14 days} other{{count} sessions in the last 14 days}}'**
  String chartSessionsSummary(int count);

  /// No description provided for @noRecentSessions.
  ///
  /// In en, this message translates to:
  /// **'No sessions yet.'**
  String get noRecentSessions;

  /// No description provided for @backToPatients.
  ///
  /// In en, this message translates to:
  /// **'Back to patients'**
  String get backToPatients;

  /// No description provided for @caregiverSettingsNote.
  ///
  /// In en, this message translates to:
  /// **'Changes apply the next time a game starts.'**
  String get caregiverSettingsNote;

  /// No description provided for @doctorChartsNote.
  ///
  /// In en, this message translates to:
  /// **'These charts describe game activity only.'**
  String get doctorChartsNote;

  /// No description provided for @primaryCaregiverLabel.
  ///
  /// In en, this message translates to:
  /// **'Caregiver: {name}'**
  String primaryCaregiverLabel(String name);

  /// No description provided for @primaryDoctorLabel.
  ///
  /// In en, this message translates to:
  /// **'Doctor: {name}'**
  String primaryDoctorLabel(String name);

  /// No description provided for @musicEnabledDescription.
  ///
  /// In en, this message translates to:
  /// **'Play gentle music during activities.'**
  String get musicEnabledDescription;

  /// No description provided for @metricSessionsThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Sessions this week'**
  String get metricSessionsThisWeek;

  /// No description provided for @decreaseQuestions.
  ///
  /// In en, this message translates to:
  /// **'One fewer question'**
  String get decreaseQuestions;

  /// No description provided for @increaseQuestions.
  ///
  /// In en, this message translates to:
  /// **'One more question'**
  String get increaseQuestions;

  /// No description provided for @familyNameWithRelationship.
  ///
  /// In en, this message translates to:
  /// **'{name} · {relationship}'**
  String familyNameWithRelationship(String name, String relationship);

  /// No description provided for @observationMeta.
  ///
  /// In en, this message translates to:
  /// **'{author} · {role} · {date}'**
  String observationMeta(String author, String role, String date);

  /// No description provided for @alertMeta.
  ///
  /// In en, this message translates to:
  /// **'{state} · {date}'**
  String alertMeta(String state, String date);

  /// No description provided for @privacyConsentTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data use'**
  String get privacyConsentTitle;

  /// No description provided for @privacyConsentBody.
  ///
  /// In en, this message translates to:
  /// **'Before using Saanjh Care, please read and agree to how information is used on this device.'**
  String get privacyConsentBody;

  /// No description provided for @privacyConsentPointLocal.
  ///
  /// In en, this message translates to:
  /// **'Information stays on this device. There is no cloud account or cloud sync.'**
  String get privacyConsentPointLocal;

  /// No description provided for @privacyConsentPointPhotos.
  ///
  /// In en, this message translates to:
  /// **'Family photos are optional. A photo is saved only when required consent is recorded.'**
  String get privacyConsentPointPhotos;

  /// No description provided for @privacyConsentPointControl.
  ///
  /// In en, this message translates to:
  /// **'You can review this notice, remove photos, or reset the caregiver PIN on this device.'**
  String get privacyConsentPointControl;

  /// No description provided for @privacyConsentAcknowledge.
  ///
  /// In en, this message translates to:
  /// **'I understand and agree'**
  String get privacyConsentAcknowledge;

  /// No description provided for @privacyConsentReview.
  ///
  /// In en, this message translates to:
  /// **'Review privacy and consent'**
  String get privacyConsentReview;

  /// No description provided for @consentWithdrawButton.
  ///
  /// In en, this message translates to:
  /// **'Withdraw photo consent'**
  String get consentWithdrawButton;

  /// No description provided for @consentWithdrawTitle.
  ///
  /// In en, this message translates to:
  /// **'Withdraw photo consent?'**
  String get consentWithdrawTitle;

  /// No description provided for @consentWithdrawBody.
  ///
  /// In en, this message translates to:
  /// **'The photo will be removed from this device and will no longer appear in games. The family member details can stay.'**
  String get consentWithdrawBody;

  /// No description provided for @consentWithdrawConfirm.
  ///
  /// In en, this message translates to:
  /// **'Withdraw and remove photo'**
  String get consentWithdrawConfirm;

  /// No description provided for @backupPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Local data and photos stay in app storage on this device. Android backup is disabled so private care data is not copied outside the app.'**
  String get backupPrivacyNote;

  /// No description provided for @streakLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} Day Streak!'**
  String streakLabel(int count);

  /// No description provided for @playTodayPrompt.
  ///
  /// In en, this message translates to:
  /// **'Play a game today to keep your streak going!'**
  String get playTodayPrompt;

  /// No description provided for @todaysProgress.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Progress'**
  String get todaysProgress;

  /// No description provided for @gamesToday.
  ///
  /// In en, this message translates to:
  /// **'Games today'**
  String get gamesToday;

  /// No description provided for @averageScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get averageScore;

  /// No description provided for @versusYesterday.
  ///
  /// In en, this message translates to:
  /// **'vs yesterday'**
  String get versusYesterday;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get exportData;

  /// No description provided for @noPlayYet.
  ///
  /// In en, this message translates to:
  /// **'No games yet'**
  String get noPlayYet;

  /// No description provided for @activityCalendarTitle.
  ///
  /// In en, this message translates to:
  /// **'My activity calendar'**
  String get activityCalendarTitle;

  /// No description provided for @activityCalendarPlayed.
  ///
  /// In en, this message translates to:
  /// **'Played on {date}'**
  String activityCalendarPlayed(String date);

  /// No description provided for @activityCalendarNoPlay.
  ///
  /// In en, this message translates to:
  /// **'No games on {date}'**
  String activityCalendarNoPlay(String date);

  /// No description provided for @activityCalendarLegendPlayed.
  ///
  /// In en, this message translates to:
  /// **'Played'**
  String get activityCalendarLegendPlayed;

  /// No description provided for @activityCalendarLegendNoPlay.
  ///
  /// In en, this message translates to:
  /// **'No games'**
  String get activityCalendarLegendNoPlay;

  /// No description provided for @todaysStats.
  ///
  /// In en, this message translates to:
  /// **'Today’s Stats'**
  String get todaysStats;

  /// No description provided for @weeksStats.
  ///
  /// In en, this message translates to:
  /// **'This Week’s Stats'**
  String get weeksStats;

  /// No description provided for @gamesPlayed.
  ///
  /// In en, this message translates to:
  /// **'Games played'**
  String get gamesPlayed;

  /// No description provided for @accuracyPercent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String accuracyPercent(int value);

  /// No description provided for @onboardingTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Saanjh'**
  String get onboardingTitle;

  /// No description provided for @onboardingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us a little about you. Everything stays on this device.'**
  String get onboardingSubtitle;

  /// No description provided for @onboardingNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your first name'**
  String get onboardingNameLabel;

  /// No description provided for @onboardingNameHint.
  ///
  /// In en, this message translates to:
  /// **'For example, Meera'**
  String get onboardingNameHint;

  /// No description provided for @onboardingNameError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your first name.'**
  String get onboardingNameError;

  /// No description provided for @onboardingAgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Your age'**
  String get onboardingAgeLabel;

  /// No description provided for @onboardingAgeHint.
  ///
  /// In en, this message translates to:
  /// **'For example, 72'**
  String get onboardingAgeHint;

  /// No description provided for @onboardingAgeError.
  ///
  /// In en, this message translates to:
  /// **'Please enter an age between 5 and 110.'**
  String get onboardingAgeError;

  /// No description provided for @onboardingGenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get onboardingGenderLabel;

  /// No description provided for @onboardingPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'We never ask for your phone, email, location or diagnosis.'**
  String get onboardingPrivacyNote;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditTitle;

  /// No description provided for @profileEditButton.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditButton;

  /// No description provided for @profileDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete profile'**
  String get profileDeleteButton;

  /// No description provided for @profileDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get profileDeleteConfirmTitle;

  /// No description provided for @profileDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will delete all progress'**
  String get profileDeleteConfirmBody;

  /// No description provided for @profileFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your family'**
  String get profileFamilyTitle;

  /// No description provided for @editFamilyButton.
  ///
  /// In en, this message translates to:
  /// **'Edit family'**
  String get editFamilyButton;

  /// No description provided for @profileGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String profileGreeting(String name);

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navGames.
  ///
  /// In en, this message translates to:
  /// **'Games'**
  String get navGames;

  /// No description provided for @navMemories.
  ///
  /// In en, this message translates to:
  /// **'Memories'**
  String get navMemories;

  /// No description provided for @navMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get navMe;

  /// No description provided for @nextPicture.
  ///
  /// In en, this message translates to:
  /// **'Next picture'**
  String get nextPicture;

  /// No description provided for @playTodaysGame.
  ///
  /// In en, this message translates to:
  /// **'Play today’s game'**
  String get playTodaysGame;

  /// No description provided for @profileKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep my profile'**
  String get profileKeep;

  /// No description provided for @caregiverAssistantButton.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Assistant'**
  String get caregiverAssistantButton;

  /// No description provided for @caregiverPinTitle.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Assistant'**
  String get caregiverPinTitle;

  /// No description provided for @caregiverPinBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the 4-digit caregiver PIN to open the assistant.'**
  String get caregiverPinBody;

  /// No description provided for @caregiverPinInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a 4-digit PIN.'**
  String get caregiverPinInvalid;

  /// No description provided for @caregiverPinMismatch.
  ///
  /// In en, this message translates to:
  /// **'That PIN does not match. Please check it and continue.'**
  String get caregiverPinMismatch;

  /// No description provided for @caregiverChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Caregiver Assistant'**
  String get caregiverChatTitle;

  /// No description provided for @caregiverClearChat.
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get caregiverClearChat;

  /// No description provided for @caregiverChatHint.
  ///
  /// In en, this message translates to:
  /// **'Write a question about care'**
  String get caregiverChatHint;

  /// No description provided for @caregiverSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get caregiverSend;

  /// No description provided for @caregiverThinking.
  ///
  /// In en, this message translates to:
  /// **'Thinking…'**
  String get caregiverThinking;

  /// No description provided for @caregiverPrompt1.
  ///
  /// In en, this message translates to:
  /// **'How is my loved one doing this week?'**
  String get caregiverPrompt1;

  /// No description provided for @caregiverPrompt2.
  ///
  /// In en, this message translates to:
  /// **'What game should I encourage today?'**
  String get caregiverPrompt2;

  /// No description provided for @caregiverPrompt3.
  ///
  /// In en, this message translates to:
  /// **'They seem sad today. What should we talk about?'**
  String get caregiverPrompt3;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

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
