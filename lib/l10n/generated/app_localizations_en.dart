// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Saanjh Care';

  @override
  String get appTagline => 'Gentle activities, shared moments';

  @override
  String get privacyNoticeTitle => 'Privacy notice';

  @override
  String get privacyNoticeBody =>
      'This app keeps your information on this device so you can enjoy gentle activities whenever you like.\n\nWhat is stored: your name, game activity, your daily mood check-in, settings, and family photos you choose to add. Nothing is sent to a server.\n\nFamily photos: a photo is only saved with your consent and the consent of the person pictured. You can remove a photo or a family member at any time.\n\nStreaks and activity indicators show game activity only. They are not a diagnosis, a clinical score, or a prediction of health.';

  @override
  String get closeButton => 'Close';

  @override
  String get backButton => 'Back';

  @override
  String get backToWelcome => 'Back to welcome';

  @override
  String get continueButton => 'Continue';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get appVersionNumber => '0.2.0';

  @override
  String get licensesLabel => 'Licences and credits';

  @override
  String get notClinicalDisclaimer =>
      'Activity indicators only. This app does not diagnose or measure memory clinically.';

  @override
  String get loadingLabel => 'Loading…';

  @override
  String get errorGeneric => 'Something got in the way. Let\'s begin again.';

  @override
  String get retryButton => 'Start again';

  @override
  String get pageNotFoundTitle => 'This page is not here';

  @override
  String get pageNotFoundBody => 'Let us go back to the welcome screen.';

  @override
  String get chooseRoleTitle => 'Welcome to Saanjh Care';

  @override
  String get chooseRoleSubtitle =>
      'A caregiver starts Patient Mode before sharing the app.';

  @override
  String get patientRoleTitle => 'Patient mode';

  @override
  String get patientRoleDescription =>
      'A simple, quiet space for playing games.';

  @override
  String get caregiverRoleTitle => 'Caregiver';

  @override
  String get caregiverRoleDescription =>
      'Family, settings and activity at a glance.';

  @override
  String get doctorRoleTitle => 'Doctor';

  @override
  String get doctorRoleDescription =>
      'Assigned patients and activity summaries.';

  @override
  String get openPrivacyNotice => 'Read the privacy notice';

  @override
  String roleCardSemantics(String role) {
    return 'Open $role';
  }

  @override
  String get greetingMorning => 'Good morning';

  @override
  String get greetingAfternoon => 'Good afternoon';

  @override
  String get greetingEvening => 'Good evening';

  @override
  String patientGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get patientEncouragingMessage =>
      'It is lovely to see you. Take your time and enjoy yourself.';

  @override
  String get dailyCheckInTitle => 'Daily check-in';

  @override
  String dailyCheckInGreeting(String greeting, String name, String date) {
    return '$greeting, $name. Today is $date.';
  }

  @override
  String get moodHappy => 'Happy';

  @override
  String get moodOkay => 'Okay';

  @override
  String get moodSad => 'Sad';

  @override
  String get moodSaved => 'Thank you. Your mood is saved on this device.';

  @override
  String get patientBeginTitle => 'A place to begin';

  @override
  String get patientMoreActivitiesTitle => 'More gentle activities';

  @override
  String get patientMoreActivitiesSubtitle =>
      'Choose something else whenever you like.';

  @override
  String get openButton => 'Open';

  @override
  String get startPlaying => 'Start playing';

  @override
  String get homeButton => 'Home';

  @override
  String get musicTitle => 'Music';

  @override
  String get caregiverTitle => 'Caregiver';

  @override
  String get caregiverPatientsTitle => 'Your patients';

  @override
  String caregiverPatientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count patients',
      one: '1 patient',
    );
    return '$_temp0';
  }

  @override
  String patientAge(int age) {
    return 'Age $age';
  }

  @override
  String familyMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count family members',
      one: '1 family member',
    );
    return '$_temp0';
  }

  @override
  String lastActivityLabel(String date) {
    return 'Last activity: $date';
  }

  @override
  String get noActivityYet => 'No activity yet';

  @override
  String get syncStatusTitle => 'Sync status';

  @override
  String get syncStatusSample => 'Stored on this device only';

  @override
  String get caregiverPreviewNote =>
      'Only patients assigned to this caregiver are shown.';

  @override
  String get doctorTitle => 'Doctor';

  @override
  String get doctorPatientsTitle => 'Assigned patients';

  @override
  String assignedPatientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count assigned patients',
      one: '1 assigned patient',
    );
    return '$_temp0';
  }

  @override
  String get doctorPreviewNote =>
      'Only patients assigned to this doctor are shown. Activity indicators are not clinical assessments.';

  @override
  String get gameMemoryRecallTitle => 'Remember and Recall';

  @override
  String get gameMemoryRecallDescription =>
      'Look at a few things, then answer a gentle question.';

  @override
  String get gameWhoIsThisTitle => 'Who Is This?';

  @override
  String get gameWhoIsThisDescription =>
      'See a familiar face and choose who it is.';

  @override
  String get gameWhatsMissingTitle => 'What’s Missing?';

  @override
  String get gameWhatsMissingDescription =>
      'Notice which familiar thing has gone.';

  @override
  String get gameWhereDoesItBelongTitle => 'Where Does It Belong?';

  @override
  String get gameWhereDoesItBelongDescription =>
      'Guide each thing to its cosy home.';

  @override
  String get gameOddOneOutTitle => 'Odd One Out';

  @override
  String get gameOddOneOutDescription =>
      'Find the picture that is a little different.';

  @override
  String gameOddOneOutOption(int value) {
    return 'Option $value';
  }

  @override
  String get gameOddOneOutDifferent => 'slightly turned';

  @override
  String get gameMemoryRecallShort => 'Remember';

  @override
  String get gameWhoIsThisShort => 'Who is this?';

  @override
  String get gameWhatsMissingShort => 'What’s missing?';

  @override
  String get gameWhereDoesItBelongShort => 'Where does it belong?';

  @override
  String get gameOddOneOutShort => 'Odd one out';

  @override
  String get memoryLaneTitle => 'Memory Lane';

  @override
  String get memoryLaneDescription =>
      'Look through familiar places and things, at your own pace.';

  @override
  String get reminiscenceIntro => 'Take your time. Swipe when you feel ready.';

  @override
  String get reminiscenceOldCinema => 'Old Cinema';

  @override
  String get reminiscenceClassicCar => 'Classic Car';

  @override
  String get reminiscenceGarden => 'Beautiful Garden';

  @override
  String get reminiscenceFood => 'Traditional Food';

  @override
  String reminiscencePage(int current, int total) {
    return 'Picture $current of $total';
  }

  @override
  String get managePicturesButton => 'Manage pictures';

  @override
  String get reminiscenceEditTitle => 'Your pictures';

  @override
  String get reminiscencePersonalPicture => 'Personal picture';

  @override
  String get addReminiscencePicture => 'Add a picture';

  @override
  String get editReminiscencePicture => 'Edit picture';

  @override
  String get reminiscenceCaptionLabel => 'Caption';

  @override
  String get reminiscenceCaptionHint =>
      'A short note, like \'Our wedding day\'';

  @override
  String get reminiscenceCaptionRequired =>
      'Add a short caption for this picture.';

  @override
  String get reminiscencePickPhoto => 'Choose a picture';

  @override
  String get reminiscenceChangePhoto => 'Change picture';

  @override
  String get reminiscenceSave => 'Save picture';

  @override
  String get deleteReminiscencePicture => 'Delete picture';

  @override
  String get deleteReminiscenceTitle => 'Delete this picture?';

  @override
  String get deleteReminiscenceBody =>
      'The picture and its caption will be removed from this device.';

  @override
  String get reminiscenceEmpty =>
      'No personal pictures yet. Add one to start your own Memory Lane.';

  @override
  String get reminiscenceSaved => 'Picture saved.';

  @override
  String get reminiscenceDeleted => 'Picture deleted.';

  @override
  String get reminiscenceSaveError =>
      'We could not save this picture. Your album is unchanged.';

  @override
  String get reminiscenceDeleteError =>
      'We could not remove this picture. It is still in your album.';

  @override
  String get reminiscencePhotoError => 'Choose a picture from your gallery.';

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyAdvanced => 'Advanced';

  @override
  String observationTimeLabel(int seconds) {
    return 'Observation time: $seconds seconds';
  }

  @override
  String get stillModeTitle => 'Still mode';

  @override
  String get stillModeDescription =>
      'Keeps the sorting game still, with no falling motion.';

  @override
  String get takeYourTime => 'Take your time.';

  @override
  String get relationshipMother => 'Mother';

  @override
  String get relationshipFather => 'Father';

  @override
  String get relationshipSon => 'Son';

  @override
  String get relationshipDaughter => 'Daughter';

  @override
  String get relationshipSpouse => 'Spouse';

  @override
  String get relationshipWife => 'Wife';

  @override
  String get relationshipHusband => 'Husband';

  @override
  String get relationshipBrother => 'Brother';

  @override
  String get relationshipSister => 'Sister';

  @override
  String get relationshipSibling => 'Sibling';

  @override
  String get relationshipGrandchild => 'Grandchild';

  @override
  String get relationshipFriend => 'Friend';

  @override
  String get relationshipOther => 'Other';

  @override
  String get categoryKitchen => 'Kitchen';

  @override
  String get categoryBathroom => 'Bathroom';

  @override
  String get categoryBedroom => 'Bedroom';

  @override
  String get categoryLivingRoom => 'Living room';

  @override
  String get categoryClothing => 'Clothing';

  @override
  String get categoryFruit => 'Fruit';

  @override
  String get categoryVegetable => 'Vegetable';

  @override
  String get categoryAnimal => 'Animal';

  @override
  String get categoryGarden => 'Garden and outdoors';

  @override
  String get metricResponseAccuracy => 'Response accuracy';

  @override
  String get metricAssistanceRate => 'Assistance rate';

  @override
  String get metricCompletionRate => 'Completion rate';

  @override
  String get metricEngagementIndicator => 'Engagement indicator';

  @override
  String get metricExplanationEngagement =>
      'A 0–100 indicator built from sessions in the last 7 days and completion rate. It reflects game activity only.';

  @override
  String get noDataYet => 'No activity data yet';

  @override
  String get completionCompleted => 'Completed';

  @override
  String get completionExitedEarly => 'Took a break';

  @override
  String get completionAbandoned => 'Left without finishing';

  @override
  String get alertNoActivityTitle => 'No recent game activity';

  @override
  String get alertReducedActivityTitle => 'Less activity than usual';

  @override
  String get alertIncreasedAssistanceTitle => 'More help than usual';

  @override
  String get alertStateNew => 'New';

  @override
  String get alertStateAcknowledged => 'Acknowledged';

  @override
  String get alertStateReviewed => 'Reviewed';

  @override
  String get roleCaregiver => 'Caregiver';

  @override
  String get roleDoctor => 'Doctor';

  @override
  String get addFamilyMember => 'Add a family member';

  @override
  String get familyDisplayModeTitle => 'How should we ask?';

  @override
  String get familyDisplayModeRelationship => 'Ask with relationship';

  @override
  String get familyDisplayModeName => 'Ask with name';

  @override
  String get activeFamilyMember => 'Shown in games';

  @override
  String get hiddenFamilyMember => 'Hidden from games';

  @override
  String photoConsentRecorded(String date, String name) {
    return 'Consent recorded on $date by $name';
  }

  @override
  String get pinIncorrect => 'That PIN did not match. Let\'s begin again.';

  @override
  String pinIncorrectRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts left.',
      one: '1 attempt left.',
    );
    return 'That PIN did not match. $_temp0';
  }

  @override
  String get pinLocked => 'Let\'s pause a few minutes, then begin again.';

  @override
  String get pinStorageError =>
      'The caregiver PIN could not be saved. Let\'s begin again.';

  @override
  String get pinCheckError =>
      'The PIN cannot be checked right now. Let\'s begin again.';

  @override
  String get pinSaveError =>
      'The caregiver PIN could not be saved. Let\'s begin again.';

  @override
  String get pinFourDigits => 'Please use exactly four digits.';

  @override
  String get pinLabel => 'PIN';

  @override
  String get pinSetTitle => 'Set a caregiver PIN';

  @override
  String get pinSetBody =>
      'Choose four digits. You will need this PIN to leave Patient Mode or open caregiver and doctor areas.';

  @override
  String get pinConfirmTitle => 'Enter the same PIN again';

  @override
  String get pinConfirmBody => 'Enter the same four digits to confirm.';

  @override
  String get pinSave => 'Save PIN';

  @override
  String get pinEnterTitle => 'Caregiver PIN';

  @override
  String get pinEnterBody => 'Enter the caregiver PIN to continue.';

  @override
  String get pinRecoveryNote =>
      'If you forget this PIN, you can reset it on this device. Resetting the PIN clears only the PIN and keeps care data and photos on this device. The old PIN cannot be recovered.';

  @override
  String get pinForgot => 'Forgot PIN?';

  @override
  String get pinResetTitle => 'Reset this PIN?';

  @override
  String get pinResetBody =>
      'Resetting the PIN clears only the PIN on this device. Care data, notes and photos stay here. The old PIN cannot be recovered.';

  @override
  String get pinResetAction => 'Reset PIN';

  @override
  String get musicPlay => 'Play music';

  @override
  String get musicPause => 'Pause music';

  @override
  String get musicVolume => 'Volume';

  @override
  String get instructionMemoryRecallObserve =>
      'Look carefully and remember these things.';

  @override
  String get instructionMemoryRecallQuestion => 'Which one did you see?';

  @override
  String get instructionWhoIsThis => 'Who is this?';

  @override
  String get instructionWhatsMissing => 'What is missing?';

  @override
  String get instructionSorting => 'Where does this belong?';

  @override
  String get instructionOddOneOut =>
      'Tap the picture that looks a little different.';

  @override
  String get feedbackTryAgain => 'Let’s look at this one.';

  @override
  String get feedbackCorrect => 'This one. Let’s keep going.';

  @override
  String get feedbackAssisted => 'Here it is. Let’s look together.';

  @override
  String get feedbackPause => 'Take all the time you need.';

  @override
  String get gameSaveError =>
      'We could not save this session. Let\'s begin again.';

  @override
  String get speechUnavailable =>
      'The spoken instructions are not available right now. The words are still here to read.';

  @override
  String get hintButton => 'A little hint';

  @override
  String get replayInstructions => 'Hear the instructions again';

  @override
  String get readyButton => 'I’m ready';

  @override
  String get sessionSummaryTitle => 'A lovely session';

  @override
  String get sessionSummaryBody =>
      'You did really well today. Thank you for spending this time with us.';

  @override
  String get objectTawa => 'Tawa';

  @override
  String get objectLota => 'Lota';

  @override
  String get objectThali => 'Thali';

  @override
  String get objectChaiCup => 'Chai cup';

  @override
  String get objectSpoon => 'Spoon';

  @override
  String get objectPot => 'Pot';

  @override
  String get objectKettle => 'Kettle';

  @override
  String get objectBowl => 'Bowl';

  @override
  String get objectToothbrush => 'Toothbrush';

  @override
  String get objectSoap => 'Soap';

  @override
  String get objectBathtub => 'Bathtub';

  @override
  String get objectShower => 'Shower';

  @override
  String get objectMirror => 'Mirror';

  @override
  String get objectComb => 'Comb';

  @override
  String get objectBed => 'Bed';

  @override
  String get objectLamp => 'Lamp';

  @override
  String get objectAlarmClock => 'Alarm clock';

  @override
  String get objectWindow => 'Window';

  @override
  String get objectDoor => 'Door';

  @override
  String get objectTelevision => 'Television';

  @override
  String get objectChair => 'Chair';

  @override
  String get objectBook => 'Book';

  @override
  String get objectTelephone => 'Telephone';

  @override
  String get objectShirt => 'Shirt';

  @override
  String get objectSaree => 'Saree';

  @override
  String get objectKurta => 'Kurta';

  @override
  String get objectShoe => 'Shoe';

  @override
  String get objectSandal => 'Sandal';

  @override
  String get objectScarf => 'Scarf';

  @override
  String get objectHandbag => 'Handbag';

  @override
  String get objectApple => 'Apple';

  @override
  String get objectBanana => 'Banana';

  @override
  String get objectMango => 'Mango';

  @override
  String get objectOrange => 'Orange';

  @override
  String get objectGrapes => 'Grapes';

  @override
  String get objectWatermelon => 'Watermelon';

  @override
  String get objectTomato => 'Tomato';

  @override
  String get objectBrinjal => 'Brinjal';

  @override
  String get objectCarrot => 'Carrot';

  @override
  String get objectCorn => 'Corn';

  @override
  String get objectPotato => 'Potato';

  @override
  String get objectCat => 'Cat';

  @override
  String get objectDog => 'Dog';

  @override
  String get objectCow => 'Cow';

  @override
  String get objectElephant => 'Elephant';

  @override
  String get objectParrot => 'Parrot';

  @override
  String get objectFish => 'Fish';

  @override
  String get objectFlower => 'Flower';

  @override
  String get objectTree => 'Tree';

  @override
  String get objectDiya => 'Diya';

  @override
  String get objectHandFan => 'Hand fan';

  @override
  String get objectUmbrella => 'Umbrella';

  @override
  String get objectBicycle => 'Bicycle';

  @override
  String questionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get nextButton => 'Next';

  @override
  String get finishButton => 'Finish';

  @override
  String get finishNowButton => 'Finish for now';

  @override
  String get keepPlayingButton => 'Keep playing';

  @override
  String get leaveGameTitle => 'Finish for now?';

  @override
  String get leaveGameBody =>
      'You can come back to this game whenever you like.';

  @override
  String get gameUnavailableTitle => 'More photos needed';

  @override
  String get gameUnavailableBody => 'We need more photos to play this game!';

  @override
  String get gameNoQuestionsTitle => 'This game is not ready';

  @override
  String get gameNoQuestionsBody =>
      'Ask your caregiver to check the game settings.';

  @override
  String get musicTrackMorning => 'Morning raag';

  @override
  String get musicTrackEvening => 'Evening calm';

  @override
  String get musicTrackGarden => 'Garden breeze';

  @override
  String musicNowPlaying(String track) {
    return 'Playing: $track';
  }

  @override
  String get musicChooseTrack => 'Choose music';

  @override
  String get musicStartError => 'Music could not start. The games still work.';

  @override
  String get musicControlError =>
      'Music could not change right now. The games still work.';

  @override
  String get caregiverAreaButton => 'Caregiver';

  @override
  String get pinSetupTitle => 'Set a caregiver PIN';

  @override
  String get pinMismatch => 'The two PINs did not match.';

  @override
  String get pinChangeButton => 'Change caregiver PIN';

  @override
  String get pinVerifyTitle => 'Caregiver PIN';

  @override
  String get unlockButton => 'Unlock';

  @override
  String get caregiverPatientNotFound => 'This patient is not available.';

  @override
  String get overviewTitle => 'Overview';

  @override
  String get activityTitle => 'Recent activity';

  @override
  String get settingsTitle => 'Game settings';

  @override
  String get saveButton => 'Save';

  @override
  String get settingsSaved => 'Settings saved.';

  @override
  String get settingsSaveError =>
      'The settings could not be saved. Let\'s begin again.';

  @override
  String get familySectionTitle => 'Family';

  @override
  String get observationsTitle => 'Care notes';

  @override
  String get addObservation => 'Add a note';

  @override
  String get observationHint => 'A short note for the care team';

  @override
  String get saveObservation => 'Save note';

  @override
  String get noObservations => 'No notes yet';

  @override
  String get alertsTitle => 'Alerts';

  @override
  String get alertsNone => 'No alerts';

  @override
  String get acknowledgeButton => 'Acknowledge';

  @override
  String get reviewButton => 'Mark reviewed';

  @override
  String get alertActivityNote => 'Based on game activity only.';

  @override
  String get familyEditTitle => 'Family member';

  @override
  String get familyNameLabel => 'Name';

  @override
  String get familyRelationshipLabel => 'Relationship';

  @override
  String get familyPhotoLabel => 'Photo';

  @override
  String get addPhotoButton => 'Add photo';

  @override
  String get changePhotoButton => 'Change photo';

  @override
  String get removePhotoButton => 'Remove photo';

  @override
  String get saveFamilyMember => 'Save family member';

  @override
  String get deleteFamilyMember => 'Delete family member';

  @override
  String get deleteFamilyMemberTitle => 'Delete this family member?';

  @override
  String get deleteFamilyMemberBody =>
      'Their photo and details will be removed from this device.';

  @override
  String get deleteButton => 'Delete';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get familyNameRequired => 'Please enter a name.';

  @override
  String get consentPatientCheckbox =>
      'The patient or their legal guardian agrees to this photo being used.';

  @override
  String get consentPicturedCheckbox =>
      'The person in the photo agrees to it being used.';

  @override
  String get consentRequired =>
      'Both consent confirmations are needed to use a photo.';

  @override
  String get photoOptionalNote =>
      'A photo is optional. Consent is required before a photo can be shown in games.';

  @override
  String get familySaved => 'Family member saved.';

  @override
  String get familyDeleteError =>
      'The family member could not be removed. Let\'s begin again.';

  @override
  String get familyDeleted => 'Family member deleted.';

  @override
  String get photoSaveError =>
      'That photo could not be saved here. Let\'s begin again.';

  @override
  String get familySaveError =>
      'The family member could not be saved. Let\'s begin again.';

  @override
  String get chartActivityTitle => 'Sessions per day';

  @override
  String get chartAccuracyTitle => 'Response accuracy by day';

  @override
  String get last14Days => 'Last 14 days';

  @override
  String get noSessionsInRange => 'No sessions in this period.';

  @override
  String engagementOutOf100(int value) {
    return '$value out of 100';
  }

  @override
  String sessionsThisWeek(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions this week',
      one: '1 session this week',
    );
    return '$_temp0';
  }

  @override
  String get doctorPatientNote =>
      'Activity review only. Not a clinical assessment.';

  @override
  String settingsGameQuestions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String get patientModeExitHint =>
      'A caregiver PIN is needed to leave this mode.';

  @override
  String get correctAnswerLabel => 'This one. Let’s keep going.';

  @override
  String sessionQuestionsValue(int correct, int total) {
    return '$correct of $total first try';
  }

  @override
  String get caregiverLockedNote =>
      'Only a caregiver can open the caregiver area.';

  @override
  String get observationSaved => 'Note saved.';

  @override
  String get observationSaveError =>
      'The note could not be saved. Let\'s begin again.';

  @override
  String get alertAcknowledged => 'Alert acknowledged.';

  @override
  String get alertReviewed => 'Alert marked reviewed.';

  @override
  String get familyEmpty => 'No family members have been added yet.';

  @override
  String get editFamilyMember => 'Edit family member';

  @override
  String get musicOffNote => 'Music has been turned off in game settings.';

  @override
  String chartSessionsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions in the last 14 days',
      one: '1 session in the last 14 days',
    );
    return '$_temp0';
  }

  @override
  String get noRecentSessions => 'No sessions yet.';

  @override
  String get backToPatients => 'Back to patients';

  @override
  String get caregiverSettingsNote =>
      'Changes apply the next time a game starts.';

  @override
  String get doctorChartsNote => 'These charts describe game activity only.';

  @override
  String primaryCaregiverLabel(String name) {
    return 'Caregiver: $name';
  }

  @override
  String primaryDoctorLabel(String name) {
    return 'Doctor: $name';
  }

  @override
  String get musicEnabledDescription => 'Play gentle music during activities.';

  @override
  String get metricSessionsThisWeek => 'Sessions this week';

  @override
  String get decreaseQuestions => 'One fewer question';

  @override
  String get increaseQuestions => 'One more question';

  @override
  String familyNameWithRelationship(String name, String relationship) {
    return '$name · $relationship';
  }

  @override
  String observationMeta(String author, String role, String date) {
    return '$author · $role · $date';
  }

  @override
  String alertMeta(String state, String date) {
    return '$state · $date';
  }

  @override
  String get privacyConsentTitle => 'Privacy and data use';

  @override
  String get privacyConsentBody =>
      'Before using Saanjh Care, please read and agree to how information is used on this device.';

  @override
  String get privacyConsentPointLocal =>
      'Information stays on this device. There is no cloud account or cloud sync.';

  @override
  String get privacyConsentPointPhotos =>
      'Family photos are optional. A photo is saved only when required consent is recorded.';

  @override
  String get privacyConsentPointControl =>
      'You can review this notice, remove photos, or reset the caregiver PIN on this device.';

  @override
  String get privacyConsentAcknowledge => 'I understand and agree';

  @override
  String get privacyConsentReview => 'Review privacy and consent';

  @override
  String get consentWithdrawButton => 'Withdraw photo consent';

  @override
  String get consentWithdrawTitle => 'Withdraw photo consent?';

  @override
  String get consentWithdrawBody =>
      'The photo will be removed from this device and will no longer appear in games. The family member details can stay.';

  @override
  String get consentWithdrawConfirm => 'Withdraw and remove photo';

  @override
  String get backupPrivacyNote =>
      'Local data and photos stay in app storage on this device. Android backup is disabled so private care data is not copied outside the app.';

  @override
  String streakLabel(int count) {
    return '$count Day Streak!';
  }

  @override
  String get playTodayPrompt => 'Play a game today to keep your streak going!';

  @override
  String get todaysProgress => 'Today\'s Progress';

  @override
  String get gamesToday => 'Games today';

  @override
  String get averageScore => 'Score';

  @override
  String get versusYesterday => 'vs yesterday';

  @override
  String get exportData => 'Export data';

  @override
  String get noPlayYet => 'No games yet';

  @override
  String get activityCalendarTitle => 'My activity calendar';

  @override
  String activityCalendarPlayed(String date) {
    return 'Played on $date';
  }

  @override
  String activityCalendarNoPlay(String date) {
    return 'No games on $date';
  }

  @override
  String get activityCalendarLegendPlayed => 'Played';

  @override
  String get activityCalendarLegendNoPlay => 'No games';

  @override
  String get todaysStats => 'Today’s Stats';

  @override
  String get weeksStats => 'This Week’s Stats';

  @override
  String get gamesPlayed => 'Games played';

  @override
  String accuracyPercent(int value) {
    return '$value%';
  }

  @override
  String get onboardingTitle => 'Welcome to Saanjh';

  @override
  String get onboardingSubtitle =>
      'Tell us a little about you. Everything stays on this device.';

  @override
  String get onboardingNameLabel => 'Your first name';

  @override
  String get onboardingNameHint => 'For example, Meera';

  @override
  String get onboardingNameError => 'Please enter your first name.';

  @override
  String get onboardingAgeLabel => 'Your age';

  @override
  String get onboardingAgeHint => 'For example, 72';

  @override
  String get onboardingAgeError => 'Please enter an age between 5 and 110.';

  @override
  String get onboardingGenderLabel => 'Gender';

  @override
  String get onboardingPrivacyNote =>
      'We never ask for your phone, email, location or diagnosis.';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Other';

  @override
  String get profileTitle => 'Profile';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profileEditButton => 'Edit profile';

  @override
  String get profileDeleteButton => 'Delete profile';

  @override
  String get profileDeleteConfirmTitle => 'Are you sure?';

  @override
  String get profileDeleteConfirmBody => 'This will delete all progress';

  @override
  String get profileFamilyTitle => 'Your family';

  @override
  String get editFamilyButton => 'Edit family';

  @override
  String profileGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get navHome => 'Home';

  @override
  String get navGames => 'Games';

  @override
  String get navMemories => 'Memories';

  @override
  String get navMe => 'Me';

  @override
  String get nextPicture => 'Next picture';

  @override
  String get playTodaysGame => 'Play today’s game';

  @override
  String get profileKeep => 'Keep my profile';

  @override
  String get caregiverAssistantButton => 'Caregiver Assistant';

  @override
  String get caregiverPinTitle => 'Caregiver Assistant';

  @override
  String get caregiverPinBody =>
      'Enter the 4-digit caregiver PIN to open the assistant.';

  @override
  String get caregiverPinInvalid => 'Please enter a 4-digit PIN.';

  @override
  String get caregiverPinMismatch =>
      'That PIN does not match. Please check it and continue.';

  @override
  String get caregiverChatTitle => 'Caregiver Assistant';

  @override
  String get caregiverClearChat => 'Clear chat';

  @override
  String get caregiverChatHint => 'Write a question about care';

  @override
  String get caregiverSend => 'Send';

  @override
  String get caregiverThinking => 'Thinking…';

  @override
  String get caregiverPrompt1 => 'How is my loved one doing this week?';

  @override
  String get caregiverPrompt2 => 'What game should I encourage today?';

  @override
  String get caregiverPrompt3 =>
      'They seem sad today. What should we talk about?';
}
