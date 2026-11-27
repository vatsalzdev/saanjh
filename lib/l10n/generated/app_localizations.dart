import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale);

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// `appTitle`
  String get appTitle;

  /// `appTagline`
  String get appTagline;

  /// `demoDataLabel`
  String get demoDataLabel;

  /// `demoDataBannerTitle`
  String get demoDataBannerTitle;

  /// `demoDataBannerBody`
  String get demoDataBannerBody;

  /// `privacyNoticeTitle`
  String get privacyNoticeTitle;

  /// `privacyNoticeBody`
  String get privacyNoticeBody;

  /// `closeButton`
  String get closeButton;

  /// `backButton`
  String get backButton;

  /// `backToWelcome`
  String get backToWelcome;

  /// `continueButton`
  String get continueButton;

  /// `versionLabel`
  String versionLabel(String version);

  /// `appVersionNumber`
  String get appVersionNumber;

  /// `licensesLabel`
  String get licensesLabel;

  /// `notClinicalDisclaimer`
  String get notClinicalDisclaimer;

  /// `loadingLabel`
  String get loadingLabel;

  /// `errorGeneric`
  String get errorGeneric;

  /// `retryButton`
  String get retryButton;

  /// `pageNotFoundTitle`
  String get pageNotFoundTitle;

  /// `pageNotFoundBody`
  String get pageNotFoundBody;

  /// `chooseRoleTitle`
  String get chooseRoleTitle;

  /// `chooseRoleSubtitle`
  String get chooseRoleSubtitle;

  /// `patientRoleTitle`
  String get patientRoleTitle;

  /// `patientRoleDescription`
  String get patientRoleDescription;

  /// `caregiverRoleTitle`
  String get caregiverRoleTitle;

  /// `caregiverRoleDescription`
  String get caregiverRoleDescription;

  /// `doctorRoleTitle`
  String get doctorRoleTitle;

  /// `doctorRoleDescription`
  String get doctorRoleDescription;

  /// `openPrivacyNotice`
  String get openPrivacyNotice;

  /// `roleCardSemantics`
  String roleCardSemantics(String role);

  /// `greetingMorning`
  String get greetingMorning;

  /// `greetingAfternoon`
  String get greetingAfternoon;

  /// `greetingEvening`
  String get greetingEvening;

  /// `patientGreeting`
  String patientGreeting(String name);

  /// `patientEncouragingMessage`
  String get patientEncouragingMessage;

  /// `patientBeginTitle`
  String get patientBeginTitle;

  /// `patientMoreActivitiesTitle`
  String get patientMoreActivitiesTitle;

  /// `patientMoreActivitiesSubtitle`
  String get patientMoreActivitiesSubtitle;

  /// `openButton`
  String get openButton;

  /// `startPlaying`
  String get startPlaying;

  /// `homeButton`
  String get homeButton;

  /// `musicTitle`
  String get musicTitle;

  /// `caregiverTitle`
  String get caregiverTitle;

  /// `caregiverPatientsTitle`
  String get caregiverPatientsTitle;

  /// `caregiverPatientCount`
  String caregiverPatientCount(int count);

  /// `patientAge`
  String patientAge(int age);

  /// `familyMemberCount`
  String familyMemberCount(int count);

  /// `lastActivityLabel`
  String lastActivityLabel(String date);

  /// `noActivityYet`
  String get noActivityYet;

  /// `syncStatusTitle`
  String get syncStatusTitle;

  /// `syncStatusSample`
  String get syncStatusSample;

  /// `caregiverPreviewNote`
  String get caregiverPreviewNote;

  /// `doctorTitle`
  String get doctorTitle;

  /// `doctorPatientsTitle`
  String get doctorPatientsTitle;

  /// `assignedPatientCount`
  String assignedPatientCount(int count);

  /// `doctorPreviewNote`
  String get doctorPreviewNote;

  /// `gameMemoryRecallTitle`
  String get gameMemoryRecallTitle;

  /// `gameMemoryRecallDescription`
  String get gameMemoryRecallDescription;

  /// `gameWhoIsThisTitle`
  String get gameWhoIsThisTitle;

  /// `gameWhoIsThisDescription`
  String get gameWhoIsThisDescription;

  /// `gameWhatsMissingTitle`
  String get gameWhatsMissingTitle;

  /// `gameWhatsMissingDescription`
  String get gameWhatsMissingDescription;

  /// `gameWhereDoesItBelongTitle`
  String get gameWhereDoesItBelongTitle;

  /// `gameWhereDoesItBelongDescription`
  String get gameWhereDoesItBelongDescription;

  /// `gameMemoryRecallShort`
  String get gameMemoryRecallShort;

  /// `gameWhoIsThisShort`
  String get gameWhoIsThisShort;

  /// `gameWhatsMissingShort`
  String get gameWhatsMissingShort;

  /// `gameWhereDoesItBelongShort`
  String get gameWhereDoesItBelongShort;

  /// `difficultyEasy`
  String get difficultyEasy;

  /// `difficultyMedium`
  String get difficultyMedium;

  /// `difficultyAdvanced`
  String get difficultyAdvanced;

  /// `observationTimeLabel`
  String observationTimeLabel(int seconds);

  /// `stillModeTitle`
  String get stillModeTitle;

  /// `stillModeDescription`
  String get stillModeDescription;

  /// `takeYourTime`
  String get takeYourTime;

  /// `relationshipMother`
  String get relationshipMother;

  /// `relationshipFather`
  String get relationshipFather;

  /// `relationshipSon`
  String get relationshipSon;

  /// `relationshipDaughter`
  String get relationshipDaughter;

  /// `relationshipSpouse`
  String get relationshipSpouse;

  /// `relationshipSibling`
  String get relationshipSibling;

  /// `relationshipGrandchild`
  String get relationshipGrandchild;

  /// `relationshipFriend`
  String get relationshipFriend;

  /// `relationshipOther`
  String get relationshipOther;

  /// `categoryKitchen`
  String get categoryKitchen;

  /// `categoryBathroom`
  String get categoryBathroom;

  /// `categoryBedroom`
  String get categoryBedroom;

  /// `categoryLivingRoom`
  String get categoryLivingRoom;

  /// `categoryClothing`
  String get categoryClothing;

  /// `categoryFruit`
  String get categoryFruit;

  /// `categoryVegetable`
  String get categoryVegetable;

  /// `categoryAnimal`
  String get categoryAnimal;

  /// `categoryGarden`
  String get categoryGarden;

  /// `metricResponseAccuracy`
  String get metricResponseAccuracy;

  /// `metricAssistanceRate`
  String get metricAssistanceRate;

  /// `metricCompletionRate`
  String get metricCompletionRate;

  /// `metricEngagementIndicator`
  String get metricEngagementIndicator;

  /// `metricExplanationEngagement`
  String get metricExplanationEngagement;

  /// `noDataYet`
  String get noDataYet;

  /// `completionCompleted`
  String get completionCompleted;

  /// `completionExitedEarly`
  String get completionExitedEarly;

  /// `completionAbandoned`
  String get completionAbandoned;

  /// `alertNoActivityTitle`
  String get alertNoActivityTitle;

  /// `alertReducedActivityTitle`
  String get alertReducedActivityTitle;

  /// `alertIncreasedAssistanceTitle`
  String get alertIncreasedAssistanceTitle;

  /// `alertStateNew`
  String get alertStateNew;

  /// `alertStateAcknowledged`
  String get alertStateAcknowledged;

  /// `alertStateReviewed`
  String get alertStateReviewed;

  /// `roleCaregiver`
  String get roleCaregiver;

  /// `roleDoctor`
  String get roleDoctor;

  /// `addFamilyMember`
  String get addFamilyMember;

  /// `familyDisplayModeTitle`
  String get familyDisplayModeTitle;

  /// `familyDisplayModeRelationship`
  String get familyDisplayModeRelationship;

  /// `familyDisplayModeName`
  String get familyDisplayModeName;

  /// `activeFamilyMember`
  String get activeFamilyMember;

  /// `hiddenFamilyMember`
  String get hiddenFamilyMember;

  /// `photoConsentRecorded`
  String photoConsentRecorded(String date, String name);

  /// `pinIncorrect`
  String get pinIncorrect;

  /// `pinIncorrectRemaining`
  String pinIncorrectRemaining(int count);

  /// `pinLocked`
  String get pinLocked;

  /// `pinStorageError`
  String get pinStorageError;

  /// `pinCheckError`
  String get pinCheckError;

  /// `pinSaveError`
  String get pinSaveError;

  /// `pinFourDigits`
  String get pinFourDigits;

  /// `pinLabel`
  String get pinLabel;

  /// `pinSetTitle`
  String get pinSetTitle;

  /// `pinSetBody`
  String get pinSetBody;

  /// `pinConfirmTitle`
  String get pinConfirmTitle;

  /// `pinConfirmBody`
  String get pinConfirmBody;

  /// `pinSave`
  String get pinSave;

  /// `pinEnterTitle`
  String get pinEnterTitle;

  /// `pinEnterBody`
  String get pinEnterBody;

  /// `pinRecoveryNote`
  String get pinRecoveryNote;

  /// `pinForgot`
  String get pinForgot;

  /// `pinResetTitle`
  String get pinResetTitle;

  /// `pinResetBody`
  String get pinResetBody;

  /// `pinResetAction`
  String get pinResetAction;

  /// `musicPlay`
  String get musicPlay;

  /// `musicPause`
  String get musicPause;

  /// `musicVolume`
  String get musicVolume;

  /// `instructionMemoryRecallObserve`
  String get instructionMemoryRecallObserve;

  /// `instructionMemoryRecallQuestion`
  String get instructionMemoryRecallQuestion;

  /// `instructionWhoIsThis`
  String get instructionWhoIsThis;

  /// `instructionWhatsMissing`
  String get instructionWhatsMissing;

  /// `instructionSorting`
  String get instructionSorting;

  /// `feedbackTryAgain`
  String get feedbackTryAgain;

  /// `feedbackCorrect`
  String get feedbackCorrect;

  /// `feedbackAssisted`
  String get feedbackAssisted;

  /// `feedbackPause`
  String get feedbackPause;

  /// `gameSaveError`
  String get gameSaveError;

  /// `speechUnavailable`
  String get speechUnavailable;

  /// `hintButton`
  String get hintButton;

  /// `replayInstructions`
  String get replayInstructions;

  /// `readyButton`
  String get readyButton;

  /// `sessionSummaryTitle`
  String get sessionSummaryTitle;

  /// `sessionSummaryBody`
  String get sessionSummaryBody;

  /// `objectTawa`
  String get objectTawa;

  /// `objectLota`
  String get objectLota;

  /// `objectThali`
  String get objectThali;

  /// `objectChaiCup`
  String get objectChaiCup;

  /// `objectSpoon`
  String get objectSpoon;

  /// `objectPot`
  String get objectPot;

  /// `objectKettle`
  String get objectKettle;

  /// `objectBowl`
  String get objectBowl;

  /// `objectToothbrush`
  String get objectToothbrush;

  /// `objectSoap`
  String get objectSoap;

  /// `objectBathtub`
  String get objectBathtub;

  /// `objectShower`
  String get objectShower;

  /// `objectMirror`
  String get objectMirror;

  /// `objectComb`
  String get objectComb;

  /// `objectBed`
  String get objectBed;

  /// `objectLamp`
  String get objectLamp;

  /// `objectAlarmClock`
  String get objectAlarmClock;

  /// `objectWindow`
  String get objectWindow;

  /// `objectDoor`
  String get objectDoor;

  /// `objectTelevision`
  String get objectTelevision;

  /// `objectChair`
  String get objectChair;

  /// `objectBook`
  String get objectBook;

  /// `objectTelephone`
  String get objectTelephone;

  /// `objectShirt`
  String get objectShirt;

  /// `objectSaree`
  String get objectSaree;

  /// `objectKurta`
  String get objectKurta;

  /// `objectShoe`
  String get objectShoe;

  /// `objectSandal`
  String get objectSandal;

  /// `objectScarf`
  String get objectScarf;

  /// `objectHandbag`
  String get objectHandbag;

  /// `objectApple`
  String get objectApple;

  /// `objectBanana`
  String get objectBanana;

  /// `objectMango`
  String get objectMango;

  /// `objectOrange`
  String get objectOrange;

  /// `objectGrapes`
  String get objectGrapes;

  /// `objectWatermelon`
  String get objectWatermelon;

  /// `objectTomato`
  String get objectTomato;

  /// `objectBrinjal`
  String get objectBrinjal;

  /// `objectCarrot`
  String get objectCarrot;

  /// `objectCorn`
  String get objectCorn;

  /// `objectPotato`
  String get objectPotato;

  /// `objectCat`
  String get objectCat;

  /// `objectDog`
  String get objectDog;

  /// `objectCow`
  String get objectCow;

  /// `objectElephant`
  String get objectElephant;

  /// `objectParrot`
  String get objectParrot;

  /// `objectFish`
  String get objectFish;

  /// `objectFlower`
  String get objectFlower;

  /// `objectTree`
  String get objectTree;

  /// `objectDiya`
  String get objectDiya;

  /// `objectHandFan`
  String get objectHandFan;

  /// `objectUmbrella`
  String get objectUmbrella;

  /// `objectBicycle`
  String get objectBicycle;

  /// `questionProgress`
  String questionProgress(int current, int total);

  /// `nextButton`
  String get nextButton;

  /// `finishButton`
  String get finishButton;

  /// `finishNowButton`
  String get finishNowButton;

  /// `keepPlayingButton`
  String get keepPlayingButton;

  /// `leaveGameTitle`
  String get leaveGameTitle;

  /// `leaveGameBody`
  String get leaveGameBody;

  /// `gameUnavailableTitle`
  String get gameUnavailableTitle;

  /// `gameUnavailableBody`
  String get gameUnavailableBody;

  /// `gameNoQuestionsTitle`
  String get gameNoQuestionsTitle;

  /// `gameNoQuestionsBody`
  String get gameNoQuestionsBody;

  /// `musicTrackMorning`
  String get musicTrackMorning;

  /// `musicTrackEvening`
  String get musicTrackEvening;

  /// `musicTrackGarden`
  String get musicTrackGarden;

  /// `musicNowPlaying`
  String musicNowPlaying(String track);

  /// `musicChooseTrack`
  String get musicChooseTrack;

  /// `musicStartError`
  String get musicStartError;

  /// `musicControlError`
  String get musicControlError;

  /// `caregiverAreaButton`
  String get caregiverAreaButton;

  /// `pinSetupTitle`
  String get pinSetupTitle;

  /// `pinMismatch`
  String get pinMismatch;

  /// `pinChangeButton`
  String get pinChangeButton;

  /// `pinVerifyTitle`
  String get pinVerifyTitle;

  /// `unlockButton`
  String get unlockButton;

  /// `caregiverPatientNotFound`
  String get caregiverPatientNotFound;

  /// `overviewTitle`
  String get overviewTitle;

  /// `activityTitle`
  String get activityTitle;

  /// `settingsTitle`
  String get settingsTitle;

  /// `saveButton`
  String get saveButton;

  /// `settingsSaved`
  String get settingsSaved;

  /// `settingsSaveError`
  String get settingsSaveError;

  /// `familySectionTitle`
  String get familySectionTitle;

  /// `observationsTitle`
  String get observationsTitle;

  /// `addObservation`
  String get addObservation;

  /// `observationHint`
  String get observationHint;

  /// `saveObservation`
  String get saveObservation;

  /// `noObservations`
  String get noObservations;

  /// `alertsTitle`
  String get alertsTitle;

  /// `alertsNone`
  String get alertsNone;

  /// `acknowledgeButton`
  String get acknowledgeButton;

  /// `reviewButton`
  String get reviewButton;

  /// `alertActivityNote`
  String get alertActivityNote;

  /// `familyEditTitle`
  String get familyEditTitle;

  /// `familyNameLabel`
  String get familyNameLabel;

  /// `familyRelationshipLabel`
  String get familyRelationshipLabel;

  /// `familyPhotoLabel`
  String get familyPhotoLabel;

  /// `addPhotoButton`
  String get addPhotoButton;

  /// `changePhotoButton`
  String get changePhotoButton;

  /// `removePhotoButton`
  String get removePhotoButton;

  /// `saveFamilyMember`
  String get saveFamilyMember;

  /// `deleteFamilyMember`
  String get deleteFamilyMember;

  /// `deleteFamilyMemberTitle`
  String get deleteFamilyMemberTitle;

  /// `deleteFamilyMemberBody`
  String get deleteFamilyMemberBody;

  /// `deleteButton`
  String get deleteButton;

  /// `cancelButton`
  String get cancelButton;

  /// `familyNameRequired`
  String get familyNameRequired;

  /// `consentPatientCheckbox`
  String get consentPatientCheckbox;

  /// `consentPicturedCheckbox`
  String get consentPicturedCheckbox;

  /// `consentRequired`
  String get consentRequired;

  /// `photoOptionalNote`
  String get photoOptionalNote;

  /// `familySaved`
  String get familySaved;

  /// `familyDeleteError`
  String get familyDeleteError;

  /// `familyDeleted`
  String get familyDeleted;

  /// `photoSaveError`
  String get photoSaveError;

  /// `familySaveError`
  String get familySaveError;

  /// `chartActivityTitle`
  String get chartActivityTitle;

  /// `chartAccuracyTitle`
  String get chartAccuracyTitle;

  /// `last14Days`
  String get last14Days;

  /// `noSessionsInRange`
  String get noSessionsInRange;

  /// `engagementOutOf100`
  String engagementOutOf100(int value);

  /// `sessionsThisWeek`
  String sessionsThisWeek(int count);

  /// `doctorPatientNote`
  String get doctorPatientNote;

  /// `settingsGameQuestions`
  String settingsGameQuestions(int count);

  /// `patientModeExitHint`
  String get patientModeExitHint;

  /// `correctAnswerLabel`
  String get correctAnswerLabel;

  /// `sessionQuestionsValue`
  String sessionQuestionsValue(int correct, int total);

  /// `caregiverLockedNote`
  String get caregiverLockedNote;

  /// `observationSaved`
  String get observationSaved;

  /// `observationSaveError`
  String get observationSaveError;

  /// `alertAcknowledged`
  String get alertAcknowledged;

  /// `alertReviewed`
  String get alertReviewed;

  /// `familyEmpty`
  String get familyEmpty;

  /// `editFamilyMember`
  String get editFamilyMember;

  /// `musicOffNote`
  String get musicOffNote;

  /// `chartSessionsSummary`
  String chartSessionsSummary(int count);

  /// `noRecentSessions`
  String get noRecentSessions;

  /// `backToPatients`
  String get backToPatients;

  /// `caregiverSettingsNote`
  String get caregiverSettingsNote;

  /// `doctorChartsNote`
  String get doctorChartsNote;

  /// `primaryCaregiverLabel`
  String primaryCaregiverLabel(String name);

  /// `primaryDoctorLabel`
  String primaryDoctorLabel(String name);

  /// `musicEnabledDescription`
  String get musicEnabledDescription;

  /// `metricSessionsThisWeek`
  String get metricSessionsThisWeek;

  /// `decreaseQuestions`
  String get decreaseQuestions;

  /// `increaseQuestions`
  String get increaseQuestions;

  /// `familyNameWithRelationship`
  String familyNameWithRelationship(String name, String relationship);

  /// `observationMeta`
  String observationMeta(String author, String role, String date);

  /// `alertMeta`
  String alertMeta(String state, String date);

  /// `privacyConsentTitle`
  String get privacyConsentTitle;

  /// `privacyConsentBody`
  String get privacyConsentBody;

  /// `privacyConsentPointLocal`
  String get privacyConsentPointLocal;

  /// `privacyConsentPointPhotos`
  String get privacyConsentPointPhotos;

  /// `privacyConsentPointControl`
  String get privacyConsentPointControl;

  /// `privacyConsentAcknowledge`
  String get privacyConsentAcknowledge;

  /// `privacyConsentReview`
  String get privacyConsentReview;

  /// `consentWithdrawButton`
  String get consentWithdrawButton;

  /// `consentWithdrawTitle`
  String get consentWithdrawTitle;

  /// `consentWithdrawBody`
  String get consentWithdrawBody;

  /// `consentWithdrawConfirm`
  String get consentWithdrawConfirm;

  /// `backupPrivacyNote`
  String get backupPrivacyNote;

}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) async =>
      lookupAppLocalizations(locale);

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }
  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale".',
  );
}
