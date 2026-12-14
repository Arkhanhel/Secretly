import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_uk.dart';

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
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('ru'),
    Locale('uk')
  ];

  /// Application title
  ///
  /// In en, this message translates to:
  /// **'Secretly'**
  String get appTitle;

  /// No description provided for @starting.
  ///
  /// In en, this message translates to:
  /// **'Starting…'**
  String get starting;

  /// No description provided for @encrypting.
  ///
  /// In en, this message translates to:
  /// **'Encrypting…'**
  String get encrypting;

  /// No description provided for @errorPrefix.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String errorPrefix(Object error);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @notificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSection;

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @idsTitle.
  ///
  /// In en, this message translates to:
  /// **'IDs'**
  String get idsTitle;

  /// No description provided for @profileIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Profile ID'**
  String get profileIdLabel;

  /// No description provided for @deviceIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Device ID'**
  String get deviceIdLabel;

  /// No description provided for @profileIdShort.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileIdShort;

  /// No description provided for @deviceIdShort.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get deviceIdShort;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @copyBoth.
  ///
  /// In en, this message translates to:
  /// **'Copy both'**
  String get copyBoth;

  /// No description provided for @openMyId.
  ///
  /// In en, this message translates to:
  /// **'Open my ID'**
  String get openMyId;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @tabChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get tabChats;

  /// No description provided for @tabGroups.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get tabGroups;

  /// No description provided for @tabContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get tabContacts;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @accountSection.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSection;

  /// No description provided for @chatsSection.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chatsSection;

  /// No description provided for @privacySection.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacySection;

  /// No description provided for @devicesSection.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devicesSection;

  /// No description provided for @systemSection.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemSection;

  /// No description provided for @languageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemDefault;

  /// No description provided for @languageSystemCurrent.
  ///
  /// In en, this message translates to:
  /// **'System ({language})'**
  String languageSystemCurrent(Object language);

  /// No description provided for @languageChooseAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose app language'**
  String get languageChooseAppLanguage;

  /// No description provided for @languageAvailableWave1.
  ///
  /// In en, this message translates to:
  /// **'Available: English, Russian, Ukrainian, Spanish, Portuguese (Brazil), French, and German. You can also follow system language.'**
  String get languageAvailableWave1;

  /// No description provided for @languageMessageTranslation.
  ///
  /// In en, this message translates to:
  /// **'Message translation'**
  String get languageMessageTranslation;

  /// No description provided for @languageShowTranslateButton.
  ///
  /// In en, this message translates to:
  /// **'Show Translate button'**
  String get languageShowTranslateButton;

  /// No description provided for @languageTranslateWholeChats.
  ///
  /// In en, this message translates to:
  /// **'Translate whole chats'**
  String get languageTranslateWholeChats;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// No description provided for @favoritesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your personal notes'**
  String get favoritesSubtitle;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send messages, files, and notes here to keep them private on your devices.'**
  String get favoritesEmptySubtitle;

  /// No description provided for @favoritesPersonalNotebookLabel.
  ///
  /// In en, this message translates to:
  /// **'Personal notes'**
  String get favoritesPersonalNotebookLabel;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @stickersRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent stickers'**
  String get stickersRecent;

  /// No description provided for @searchStickers.
  ///
  /// In en, this message translates to:
  /// **'Search stickers'**
  String get searchStickers;

  /// No description provided for @noStickersFound.
  ///
  /// In en, this message translates to:
  /// **'No stickers found'**
  String get noStickersFound;

  /// No description provided for @noRecentStickers.
  ///
  /// In en, this message translates to:
  /// **'Your recent stickers will appear here'**
  String get noRecentStickers;

  /// No description provided for @cancelSelection.
  ///
  /// In en, this message translates to:
  /// **'Cancel selection'**
  String get cancelSelection;

  /// No description provided for @chatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chatsTitle;

  /// No description provided for @newChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get newChat;

  /// No description provided for @openContactsToStartChat.
  ///
  /// In en, this message translates to:
  /// **'Open Contacts to start a chat'**
  String get openContactsToStartChat;

  /// No description provided for @noChatsYet.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get noChatsYet;

  /// No description provided for @openDemoChat.
  ///
  /// In en, this message translates to:
  /// **'Open demo chat'**
  String get openDemoChat;

  /// No description provided for @archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// No description provided for @unarchive.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get unarchive;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// No description provided for @unpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear history'**
  String get clearHistory;

  /// No description provided for @archiveHeader.
  ///
  /// In en, this message translates to:
  /// **'Archive ({count})'**
  String archiveHeader(Object count);

  /// No description provided for @deleteChatsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} chat(s)?'**
  String deleteChatsConfirmTitle(Object count);

  /// No description provided for @deleteChatsConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes chats from this device only.'**
  String get deleteChatsConfirmBody;

  /// No description provided for @clearHistoryConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear history for {count} chat(s)?'**
  String clearHistoryConfirmTitle(Object count);

  /// No description provided for @clearHistoryConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes messages from this device only.'**
  String get clearHistoryConfirmBody;

  /// No description provided for @contactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contactsTitle;

  /// No description provided for @contactsTab.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get contactsTab;

  /// No description provided for @requestsTab.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get requestsTab;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get addContact;

  /// No description provided for @deleteContact.
  ///
  /// In en, this message translates to:
  /// **'Delete contact'**
  String get deleteContact;

  /// No description provided for @noContactsYet.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet'**
  String get noContactsYet;

  /// No description provided for @noRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests'**
  String get noRequests;

  /// No description provided for @secretlyIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Secretly ID'**
  String get secretlyIdLabel;

  /// No description provided for @secretlyIdHint.
  ///
  /// In en, this message translates to:
  /// **'XXXX-XXXX-...-CHECK'**
  String get secretlyIdHint;

  /// No description provided for @nameOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get nameOptionalLabel;

  /// No description provided for @scanContactQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan contact QR'**
  String get scanContactQrTitle;

  /// No description provided for @qrMissingSecretlyId.
  ///
  /// In en, this message translates to:
  /// **'QR does not contain Secretly ID'**
  String get qrMissingSecretlyId;

  /// No description provided for @differentServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Different server'**
  String get differentServerTitle;

  /// No description provided for @differentServerBody.
  ///
  /// In en, this message translates to:
  /// **'This QR belongs to another server.\n\nQR server: {qrServer}\nThis app: {appServer}\n\nInstall the same APK/server on both phones.'**
  String differentServerBody(Object qrServer, Object appServer);

  /// No description provided for @contactActionProfileNotFound.
  ///
  /// In en, this message translates to:
  /// **'Secretly ID was not found on this server.'**
  String get contactActionProfileNotFound;

  /// No description provided for @contactActionTransportBlocked.
  ///
  /// In en, this message translates to:
  /// **'This action is unavailable because the app is bound to a different server.'**
  String get contactActionTransportBlocked;

  /// No description provided for @contactActionServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Server is unavailable right now. Try again in a moment.'**
  String get contactActionServiceUnavailable;

  /// No description provided for @contactActionCallsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Calls are disabled in Privacy settings.'**
  String get contactActionCallsDisabled;

  /// No description provided for @contactActionCallsDisabledForContact.
  ///
  /// In en, this message translates to:
  /// **'Calls are disabled for this contact.'**
  String get contactActionCallsDisabledForContact;

  /// No description provided for @callServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Call service is unavailable right now.'**
  String get callServiceUnavailable;

  /// No description provided for @callAlreadyInProgress.
  ///
  /// In en, this message translates to:
  /// **'Another call is already in progress.'**
  String get callAlreadyInProgress;

  /// No description provided for @callIceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Secure call setup is unavailable right now. Try again in a moment.'**
  String get callIceUnavailable;

  /// No description provided for @callPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone or camera access is blocked. Allow permissions and try again.'**
  String get callPermissionDenied;

  /// No description provided for @callNegotiationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t establish the secure call. Try again.'**
  String get callNegotiationFailed;

  /// No description provided for @callConnectionInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Call connection was interrupted. Try again.'**
  String get callConnectionInterrupted;

  /// No description provided for @callActionGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the call. Try again.'**
  String get callActionGeneric;

  /// No description provided for @callEncryptedBadge.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted'**
  String get callEncryptedBadge;

  /// No description provided for @incomingVideoCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming video call'**
  String get incomingVideoCall;

  /// No description provided for @incomingVoiceCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming voice call'**
  String get incomingVoiceCall;

  /// No description provided for @callDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get callDecline;

  /// No description provided for @callConnectionUnstable.
  ///
  /// In en, this message translates to:
  /// **'Connection unstable'**
  String get callConnectionUnstable;

  /// No description provided for @callNetworkVeryWeak.
  ///
  /// In en, this message translates to:
  /// **'Very weak network signal'**
  String get callNetworkVeryWeak;

  /// No description provided for @callNetworkWeak.
  ///
  /// In en, this message translates to:
  /// **'Weak network signal'**
  String get callNetworkWeak;

  /// No description provided for @callEnded.
  ///
  /// In en, this message translates to:
  /// **'Call ended'**
  String get callEnded;

  /// No description provided for @callReplacedByNewerAttempt.
  ///
  /// In en, this message translates to:
  /// **'Call was replaced by a newer attempt'**
  String get callReplacedByNewerAttempt;

  /// No description provided for @callDeclined.
  ///
  /// In en, this message translates to:
  /// **'Call declined'**
  String get callDeclined;

  /// No description provided for @callYouDeclined.
  ///
  /// In en, this message translates to:
  /// **'You declined'**
  String get callYouDeclined;

  /// No description provided for @callNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get callNoAnswer;

  /// No description provided for @callConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error'**
  String get callConnectionError;

  /// No description provided for @callVideoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Video unavailable'**
  String get callVideoUnavailable;

  /// No description provided for @callWaitingForRemoteVideo.
  ///
  /// In en, this message translates to:
  /// **'Waiting for remote video...'**
  String get callWaitingForRemoteVideo;

  /// No description provided for @callAttachingRemoteVideo.
  ///
  /// In en, this message translates to:
  /// **'Attaching remote video...'**
  String get callAttachingRemoteVideo;

  /// No description provided for @callStartingRemoteVideo.
  ///
  /// In en, this message translates to:
  /// **'Starting remote video...'**
  String get callStartingRemoteVideo;

  /// No description provided for @callRemoteVideoNotArriving.
  ///
  /// In en, this message translates to:
  /// **'Remote video is not arriving'**
  String get callRemoteVideoNotArriving;

  /// No description provided for @callRemoteVideoBindFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not bind remote video stream'**
  String get callRemoteVideoBindFailed;

  /// No description provided for @callRemoteVideoNoFrames.
  ///
  /// In en, this message translates to:
  /// **'Remote video attached, but no frames are rendering'**
  String get callRemoteVideoNoFrames;

  /// No description provided for @callMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get callMinimize;

  /// No description provided for @callStatusCalling.
  ///
  /// In en, this message translates to:
  /// **'Calling...'**
  String get callStatusCalling;

  /// No description provided for @callStatusRingingRemote.
  ///
  /// In en, this message translates to:
  /// **'Ringing…'**
  String get callStatusRingingRemote;

  /// No description provided for @callStatusIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming...'**
  String get callStatusIncoming;

  /// No description provided for @callStatusConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting...'**
  String get callStatusConnecting;

  /// No description provided for @callStatusReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting...'**
  String get callStatusReconnecting;

  /// No description provided for @callStatusEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get callStatusEnded;

  /// No description provided for @callVideoCall.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get callVideoCall;

  /// No description provided for @callControlMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get callControlMute;

  /// No description provided for @callControlSpeaker.
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get callControlSpeaker;

  /// No description provided for @callControlCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get callControlCamera;

  /// No description provided for @callControlFlip.
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get callControlFlip;

  /// No description provided for @callControlStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get callControlStop;

  /// No description provided for @callControlShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get callControlShare;

  /// No description provided for @callControlEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get callControlEnd;

  /// No description provided for @contactActionGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t complete the action. Try again.'**
  String get contactActionGeneric;

  /// No description provided for @notificationTitleRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get notificationTitleRoom;

  /// No description provided for @notificationTitleRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get notificationTitleRequest;

  /// No description provided for @notificationTitleChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get notificationTitleChat;

  /// No description provided for @notificationBodyNewMessage.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get notificationBodyNewMessage;

  /// No description provided for @contactLookupUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Search is unavailable right now. Try again in a moment.'**
  String get contactLookupUnavailable;

  /// No description provided for @addContactFailed.
  ///
  /// In en, this message translates to:
  /// **'Add contact failed: {error}'**
  String addContactFailed(Object error);

  /// No description provided for @deleteContactsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} contact(s)?'**
  String deleteContactsConfirmTitle(Object count);

  /// No description provided for @deleteContactsConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Chats are not deleted.'**
  String get deleteContactsConfirmBody;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @blockedUsersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked users cannot deliver messages to you (server-enforced).'**
  String get blockedUsersSubtitle;

  /// No description provided for @noBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'No blocked users'**
  String get noBlockedUsers;

  /// No description provided for @unblockFailed.
  ///
  /// In en, this message translates to:
  /// **'Unblock failed: {error}'**
  String unblockFailed(Object error);

  /// No description provided for @diagIdentity.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get diagIdentity;

  /// No description provided for @diagEndpoints.
  ///
  /// In en, this message translates to:
  /// **'Endpoints'**
  String get diagEndpoints;

  /// No description provided for @diagServerBinding.
  ///
  /// In en, this message translates to:
  /// **'Server binding'**
  String get diagServerBinding;

  /// No description provided for @diagMismatch.
  ///
  /// In en, this message translates to:
  /// **'Mismatch: profile belongs to another server. Use Settings → Reset profile.'**
  String get diagMismatch;

  /// No description provided for @diagStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get diagStatus;

  /// No description provided for @diagTimestamps.
  ///
  /// In en, this message translates to:
  /// **'Timestamps'**
  String get diagTimestamps;

  /// No description provided for @diagTips.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get diagTips;

  /// No description provided for @diagTipsBody.
  ///
  /// In en, this message translates to:
  /// **'If messaging fails with \"profile not found\":\n1) Ensure both phones use the same APK/server\n2) Re-add contact by scanning QR\n3) If endpoints changed, use Reset profile\n'**
  String get diagTipsBody;

  /// No description provided for @secretlyUser.
  ///
  /// In en, this message translates to:
  /// **'Secretly user'**
  String get secretlyUser;

  /// No description provided for @onlineStatus.
  ///
  /// In en, this message translates to:
  /// **'online'**
  String get onlineStatus;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @profileSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileSectionTitle;

  /// No description provided for @myNicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'My nickname'**
  String get myNicknameLabel;

  /// No description provided for @myNicknameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Alex'**
  String get myNicknameHint;

  /// No description provided for @includeNicknameInQr.
  ///
  /// In en, this message translates to:
  /// **'Include nickname in my QR'**
  String get includeNicknameInQr;

  /// No description provided for @includeNicknameInQrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Off by default for privacy. If enabled, scanners may auto-name you.'**
  String get includeNicknameInQrSubtitle;

  /// No description provided for @verifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify: {title}'**
  String verifyTitle(Object title);

  /// No description provided for @scanVerifyQrTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan verify QR'**
  String get scanVerifyQrTitle;

  /// No description provided for @qrBelongsAnotherServer.
  ///
  /// In en, this message translates to:
  /// **'QR belongs to another server: {server}'**
  String qrBelongsAnotherServer(Object server);

  /// No description provided for @qrSecretlyIdMismatch.
  ///
  /// In en, this message translates to:
  /// **'QR Secretly ID does not match this contact'**
  String get qrSecretlyIdMismatch;

  /// No description provided for @qrMissingDeviceKeyInfo.
  ///
  /// In en, this message translates to:
  /// **'QR missing device/key info'**
  String get qrMissingDeviceKeyInfo;

  /// No description provided for @deviceNotCachedTapRefresh.
  ///
  /// In en, this message translates to:
  /// **'Device not cached. Tap Refresh first.'**
  String get deviceNotCachedTapRefresh;

  /// No description provided for @identityKeyMismatch.
  ///
  /// In en, this message translates to:
  /// **'Identity key mismatch. Do not verify.'**
  String get identityKeyMismatch;

  /// No description provided for @verifiedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Verified ✅'**
  String get verifiedSuccess;

  /// No description provided for @refreshKeys.
  ///
  /// In en, this message translates to:
  /// **'Refresh keys'**
  String get refreshKeys;

  /// No description provided for @keysOfflineCannotFetch.
  ///
  /// In en, this message translates to:
  /// **'Keys service is offline. Cannot fetch contact keys right now.'**
  String get keysOfflineCannotFetch;

  /// No description provided for @devicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devicesLabel;

  /// No description provided for @noDeviceKeysCachedYet.
  ///
  /// In en, this message translates to:
  /// **'No device keys cached yet.'**
  String get noDeviceKeysCachedYet;

  /// No description provided for @deviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Device {deviceId}'**
  String deviceTitle(Object deviceId);

  /// No description provided for @deviceFpStatus.
  ///
  /// In en, this message translates to:
  /// **'fp: {fp}\n{status}'**
  String deviceFpStatus(Object fp, Object status);

  /// No description provided for @verifiedLower.
  ///
  /// In en, this message translates to:
  /// **'verified'**
  String get verifiedLower;

  /// No description provided for @unverifiedLower.
  ///
  /// In en, this message translates to:
  /// **'unverified'**
  String get unverifiedLower;

  /// No description provided for @keysOfflineIdTemporary.
  ///
  /// In en, this message translates to:
  /// **'Keys service is offline. ID may be temporary in dev mode.'**
  String get keysOfflineIdTemporary;

  /// No description provided for @serverKeysLabel.
  ///
  /// In en, this message translates to:
  /// **'Server (Keys)'**
  String get serverKeysLabel;

  /// No description provided for @nicknameLabel.
  ///
  /// In en, this message translates to:
  /// **'Nickname'**
  String get nicknameLabel;

  /// No description provided for @identityFingerprintLabel.
  ///
  /// In en, this message translates to:
  /// **'Identity fingerprint'**
  String get identityFingerprintLabel;

  /// No description provided for @scanToAddVerifyContact.
  ///
  /// In en, this message translates to:
  /// **'Scan to add/verify this contact'**
  String get scanToAddVerifyContact;

  /// No description provided for @mySecretlyId.
  ///
  /// In en, this message translates to:
  /// **'My Secretly ID'**
  String get mySecretlyId;

  /// No description provided for @deviceId.
  ///
  /// In en, this message translates to:
  /// **'Device ID'**
  String get deviceId;

  /// No description provided for @recoveryKit.
  ///
  /// In en, this message translates to:
  /// **'Recovery Kit'**
  String get recoveryKit;

  /// No description provided for @safeBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get safeBackupTitle;

  /// No description provided for @safeBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted backup stored on the server'**
  String get safeBackupSubtitle;

  /// No description provided for @safeBackupIntro.
  ///
  /// In en, this message translates to:
  /// **'Create an encrypted backup locally or on the server. You can restore later from a file or Secretly ID.'**
  String get safeBackupIntro;

  /// No description provided for @safeBackupUploadNow.
  ///
  /// In en, this message translates to:
  /// **'Upload backup now'**
  String get safeBackupUploadNow;

  /// No description provided for @safeBackupRestoreFromServer.
  ///
  /// In en, this message translates to:
  /// **'Restore from server'**
  String get safeBackupRestoreFromServer;

  /// No description provided for @safeBackupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from server backup'**
  String get safeBackupRestoreTitle;

  /// No description provided for @safeBackupRestoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore account?'**
  String get safeBackupRestoreConfirmTitle;

  /// No description provided for @safeBackupRestoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will remove local chats/contacts on this device and restore the account from the selected backup. The app will restart automatically.'**
  String get safeBackupRestoreConfirmBody;

  /// No description provided for @safeBackupUploaded.
  ///
  /// In en, this message translates to:
  /// **'Backup uploaded'**
  String get safeBackupUploaded;

  /// No description provided for @safeBackupUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup upload failed'**
  String get safeBackupUploadFailed;

  /// No description provided for @safeBackupUploadFailedWithError.
  ///
  /// In en, this message translates to:
  /// **'Backup upload failed: {error}'**
  String safeBackupUploadFailedWithError(Object error);

  /// No description provided for @safeBackupNotFound.
  ///
  /// In en, this message translates to:
  /// **'No server backup found for this Secretly ID'**
  String get safeBackupNotFound;

  /// No description provided for @exportRecoveryKit.
  ///
  /// In en, this message translates to:
  /// **'Export Recovery Kit'**
  String get exportRecoveryKit;

  /// No description provided for @exportRecoveryKitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypted QR for account recovery'**
  String get exportRecoveryKitSubtitle;

  /// No description provided for @restoreRecoveryKit.
  ///
  /// In en, this message translates to:
  /// **'Restore from Recovery Kit'**
  String get restoreRecoveryKit;

  /// No description provided for @restoreRecoveryKitSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Wipes local data and restores this Secretly ID'**
  String get restoreRecoveryKitSubtitle;

  /// No description provided for @recoveryPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Recovery password'**
  String get recoveryPasswordTitle;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @scanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan QR'**
  String get scanQr;

  /// No description provided for @invalidRecoveryKit.
  ///
  /// In en, this message translates to:
  /// **'Invalid recovery kit'**
  String get invalidRecoveryKit;

  /// No description provided for @wrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password'**
  String get wrongPassword;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore account?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This will remove local chats/contacts on this device and restore the account from the recovery kit.'**
  String get restoreConfirmBody;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark theme'**
  String get darkTheme;

  /// No description provided for @darkThemeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use the same accent tint in dark mode.'**
  String get darkThemeSubtitle;

  /// No description provided for @blockUnverified.
  ///
  /// In en, this message translates to:
  /// **'Block sending to unverified contacts'**
  String get blockUnverified;

  /// No description provided for @blockUnverifiedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Strict mode: in one-to-one chats, only send to contacts whose keys you checked yourself. Does not apply to groups.'**
  String get blockUnverifiedSubtitle;

  /// No description provided for @blockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get blockedUsers;

  /// No description provided for @resetProfile.
  ///
  /// In en, this message translates to:
  /// **'Reset profile'**
  String get resetProfile;

  /// No description provided for @resetProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fix server/account mismatch by creating a new Secretly ID'**
  String get resetProfileSubtitle;

  /// No description provided for @resetProfileDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset profile?'**
  String get resetProfileDialogTitle;

  /// No description provided for @resetProfileDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This will remove local chats/contacts/requests on this device and create a new Secretly ID.\n\nUse this when you changed APK/server and messages started failing.'**
  String get resetProfileDialogBody;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @block.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get block;

  /// No description provided for @unblock.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblock;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @menu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @queryLabel.
  ///
  /// In en, this message translates to:
  /// **'Query'**
  String get queryLabel;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get messageHint;

  /// No description provided for @notificationActionMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark Read'**
  String get notificationActionMarkRead;

  /// No description provided for @addCaption.
  ///
  /// In en, this message translates to:
  /// **'Add a caption'**
  String get addCaption;

  /// No description provided for @uploadCanceled.
  ///
  /// In en, this message translates to:
  /// **'Upload canceled'**
  String get uploadCanceled;

  /// No description provided for @attachmentFinalizeTimeout.
  ///
  /// In en, this message translates to:
  /// **'Network is unstable: upload finished, but send confirmation timed out. Try again.'**
  String get attachmentFinalizeTimeout;

  /// No description provided for @attachmentTransferUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t transfer the attachment right now. Check internet/server and try again.'**
  String get attachmentTransferUnavailable;

  /// Button on the startup error screen.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get startupRetry;

  /// Onboarding: backup deferred because the profile is not created yet (Play review 7.11).
  ///
  /// In en, this message translates to:
  /// **'Backup isn\'t on yet — your profile is still being created. Turn it on later in Settings.'**
  String get onboardingBackupLater;

  /// Storage settings (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'Keep media on this device'**
  String get keepMediaTitle;

  /// Storage settings (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'Forever'**
  String get keepMediaForever;

  /// Storage settings (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get keepMediaMonth;

  /// Storage settings (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'1 week'**
  String get keepMediaWeek;

  /// Storage settings (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'Downloaded photos, videos and files older than this are removed from the phone. Messages stay; media no longer on the server (older than 7 days) and media you sent are removed for good.'**
  String get keepMediaHint;

  /// Storage settings (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'Media by chat'**
  String get chatMediaTitle;

  /// Storage settings (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'Count by chat'**
  String get chatMediaShow;

  /// Storage: files of a chat (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'{count} files'**
  String chatMediaFilesCount(int count);

  /// Storage settings (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'Delete this chat\'s media?'**
  String get chatMediaDeleteTitle;

  /// Storage settings (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'Downloaded photos, videos and files of this chat will be removed from the phone; messages stay. Anything still on the server (up to 7 days) can be downloaded again; the rest — what you sent and older media — is removed for good.'**
  String get chatMediaDeleteBody;

  /// Storage settings (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatMediaDeleteConfirm;

  /// Storage settings (media audit П4).
  ///
  /// In en, this message translates to:
  /// **'No downloaded media in chats'**
  String get chatMediaEmpty;

  /// Shared media gallery: reveal older items (media audit П8).
  ///
  /// In en, this message translates to:
  /// **'Show more ({count} left)'**
  String galleryShowMore(int count);

  /// Storage settings: cellular auto-download (media audit П1).
  ///
  /// In en, this message translates to:
  /// **'Auto-download on mobile data'**
  String get autoDownloadCellularTitle;

  /// Storage settings: cellular auto-download (media audit П1).
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get autoDownloadEverything;

  /// Storage settings: cellular auto-download (media audit П1).
  ///
  /// In en, this message translates to:
  /// **'Photos, videos and files up to 15 MB'**
  String get autoDownloadUpTo15Mb;

  /// Storage settings: cellular auto-download (media audit П1).
  ///
  /// In en, this message translates to:
  /// **'Photos only'**
  String get autoDownloadPhotosOnly;

  /// Storage settings: cellular auto-download (media audit П1).
  ///
  /// In en, this message translates to:
  /// **'Nothing but voice messages'**
  String get autoDownloadNothing;

  /// Storage settings: cellular auto-download (media audit П1).
  ///
  /// In en, this message translates to:
  /// **'Everything downloads on Wi-Fi. Anything postponed downloads once you\'re on Wi-Fi or when you open it. Files are kept on the server for 7 days.'**
  String get autoDownloadHint;

  /// Pending upload that failed on network/server (media audit О2).
  ///
  /// In en, this message translates to:
  /// **'Not sent — tap to retry'**
  String get uploadNotSentTapToRetry;

  /// Retry a failed upload.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get uploadRetry;

  /// Tooltip on media whose blob expired on the relay (media audit П7).
  ///
  /// In en, this message translates to:
  /// **'The file is no longer on the server: it is kept for 7 days.'**
  String get attachmentExpiredOnServer;

  /// Upload refused by the server (media audit О11).
  ///
  /// In en, this message translates to:
  /// **'The file is too large for the server. Send a smaller one or split it.'**
  String get attachmentServerRejectedSize;

  /// Upload refused by the server (media audit О11).
  ///
  /// In en, this message translates to:
  /// **'The server is low on space right now. Try again later.'**
  String get attachmentServerStorageFull;

  /// Upload refused by the server (media audit О11).
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the file storage limit. Files are kept for 7 days — try again later.'**
  String get attachmentUploadQuotaExceeded;

  /// No description provided for @attachmentSendUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Attachment sending is not ready yet. Try again.'**
  String get attachmentSendUnavailable;

  /// No description provided for @attachmentContactSyncPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for contact identity sync. Ask the contact to send one more message and try again.'**
  String get attachmentContactSyncPending;

  /// No description provided for @attachmentContactBlocked.
  ///
  /// In en, this message translates to:
  /// **'This contact is blocked.'**
  String get attachmentContactBlocked;

  /// No description provided for @attachmentRecipientNotFound.
  ///
  /// In en, this message translates to:
  /// **'Recipient profile was not found on this server. Check Secretly ID and make sure both devices use the same server.'**
  String get attachmentRecipientNotFound;

  /// No description provided for @attachmentRecipientNoDevices.
  ///
  /// In en, this message translates to:
  /// **'Recipient has no registered devices yet. Ask the contact to open Secretly and try again.'**
  String get attachmentRecipientNoDevices;

  /// No description provided for @attachmentNoDeliverableDevices.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t deliver the attachment to any recipient device. Try again.'**
  String get attachmentNoDeliverableDevices;

  /// No description provided for @attachmentActionGeneric.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t send the attachment. Try again.'**
  String get attachmentActionGeneric;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @attach.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get attach;

  /// No description provided for @photo.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photo;

  /// No description provided for @video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get video;

  /// No description provided for @file.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get file;

  /// No description provided for @music.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get music;

  /// No description provided for @attachment.
  ///
  /// In en, this message translates to:
  /// **'Attachment'**
  String get attachment;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get downloading;

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String downloadFailed(Object error);

  /// No description provided for @savedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to: {path}'**
  String savedTo(Object path);

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'No messages yet'**
  String get noMessagesYet;

  /// No description provided for @decrypting.
  ///
  /// In en, this message translates to:
  /// **'Decrypting…'**
  String get decrypting;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get uploading;

  /// No description provided for @uploadTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Upload timed out. Check internet/server and try again.'**
  String get uploadTimedOut;

  /// No description provided for @uploadingBytes.
  ///
  /// In en, this message translates to:
  /// **'Uploaded {sent} / {total} bytes'**
  String uploadingBytes(Object sent, Object total);

  /// No description provided for @requestsInfo.
  ///
  /// In en, this message translates to:
  /// **'This chat is in Requests. Accept to reply, or block to ignore.'**
  String get requestsInfo;

  /// No description provided for @verifyRequired.
  ///
  /// In en, this message translates to:
  /// **'Verify required'**
  String get verifyRequired;

  /// No description provided for @verifyContact.
  ///
  /// In en, this message translates to:
  /// **'Verify contact'**
  String get verifyContact;

  /// No description provided for @muteNotifications.
  ///
  /// In en, this message translates to:
  /// **'Mute notifications'**
  String get muteNotifications;

  /// No description provided for @unmuteNotifications.
  ///
  /// In en, this message translates to:
  /// **'Unmute notifications'**
  String get unmuteNotifications;

  /// No description provided for @setContactPhoto.
  ///
  /// In en, this message translates to:
  /// **'Set contact photo'**
  String get setContactPhoto;

  /// No description provided for @removeContactPhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove contact photo'**
  String get removeContactPhoto;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block user'**
  String get blockUser;

  /// No description provided for @unblockUser.
  ///
  /// In en, this message translates to:
  /// **'Unblock user'**
  String get unblockUser;

  /// No description provided for @deleteChat.
  ///
  /// In en, this message translates to:
  /// **'Delete chat'**
  String get deleteChat;

  /// No description provided for @missingRecipient.
  ///
  /// In en, this message translates to:
  /// **'Missing recipient'**
  String get missingRecipient;

  /// No description provided for @contactNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Their security code has changed. Check it to keep sending.'**
  String get contactNotVerified;

  /// No description provided for @safetyNumberChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Security code has changed'**
  String get safetyNumberChangedTitle;

  /// No description provided for @safetyNumberChangedBody.
  ///
  /// In en, this message translates to:
  /// **'You checked this contact\'s code before. Their keys are new now — that usually happens after they reinstall the app or switch phones. Your chat stays encrypted either way. Compare the code again if you want to be sure it is still them.'**
  String get safetyNumberChangedBody;

  /// No description provided for @safetyNumberStrictBody.
  ///
  /// In en, this message translates to:
  /// **'You turned on “Require verification before sending”. Compare this contact\'s code to send them messages.'**
  String get safetyNumberStrictBody;

  /// No description provided for @sendAnyway.
  ///
  /// In en, this message translates to:
  /// **'Send anyway'**
  String get sendAnyway;

  /// No description provided for @alsoDeleteChat.
  ///
  /// In en, this message translates to:
  /// **'Also delete chat'**
  String get alsoDeleteChat;

  /// No description provided for @unblockUserConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock user?'**
  String get unblockUserConfirmTitle;

  /// No description provided for @blockUserConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Block user?'**
  String get blockUserConfirmTitle;

  /// No description provided for @deleteChatConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete chat?'**
  String get deleteChatConfirmTitle;

  /// No description provided for @deleteChatConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes the chat from this device only.'**
  String get deleteChatConfirmBody;

  /// No description provided for @attachFailed.
  ///
  /// In en, this message translates to:
  /// **'Attach failed: {error}'**
  String attachFailed(Object error);

  /// No description provided for @sendFailed.
  ///
  /// In en, this message translates to:
  /// **'Send failed: {error}'**
  String sendFailed(Object error);

  /// No description provided for @actionFailed.
  ///
  /// In en, this message translates to:
  /// **'Action failed: {error}'**
  String actionFailed(Object error);

  /// No description provided for @roomPolicyNotMember.
  ///
  /// In en, this message translates to:
  /// **'You are no longer a participant in this room.'**
  String get roomPolicyNotMember;

  /// No description provided for @roomPolicyAdminsOnly.
  ///
  /// In en, this message translates to:
  /// **'Only room owners and admins can do that in this room.'**
  String get roomPolicyAdminsOnly;

  /// No description provided for @roomPolicyTextMessagesDisabled.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot send text messages in this room.'**
  String get roomPolicyTextMessagesDisabled;

  /// No description provided for @roomPolicyMediaDisabled.
  ///
  /// In en, this message translates to:
  /// **'Your role cannot send media in this room.'**
  String get roomPolicyMediaDisabled;

  /// No description provided for @roomPolicyReactionsDisabled.
  ///
  /// In en, this message translates to:
  /// **'Reactions are disabled in this room.'**
  String get roomPolicyReactionsDisabled;

  /// No description provided for @roomPolicyReactionNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'This reaction is not allowed in this room.'**
  String get roomPolicyReactionNotAllowed;

  /// No description provided for @roomPolicyPinDenied.
  ///
  /// In en, this message translates to:
  /// **'Only admins can pin messages in this room.'**
  String get roomPolicyPinDenied;

  /// No description provided for @roomPolicyAddMembersDenied.
  ///
  /// In en, this message translates to:
  /// **'Only admins can add participants to this room.'**
  String get roomPolicyAddMembersDenied;

  /// No description provided for @roomPolicyChangeInfoDenied.
  ///
  /// In en, this message translates to:
  /// **'Only admins can change the group profile.'**
  String get roomPolicyChangeInfoDenied;

  /// No description provided for @roomPolicySlowMode.
  ///
  /// In en, this message translates to:
  /// **'Slow mode is enabled. Try again in {seconds}s.'**
  String roomPolicySlowMode(Object seconds);

  /// No description provided for @noMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noMatches;

  /// No description provided for @attachmentTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Attachment is too large ({mb} MB).'**
  String attachmentTooLarge(Object mb);

  /// No description provided for @attachmentFileMissing.
  ///
  /// In en, this message translates to:
  /// **'File is not available anymore.'**
  String get attachmentFileMissing;

  /// No description provided for @foundPrefix.
  ///
  /// In en, this message translates to:
  /// **'Found: {hit}'**
  String foundPrefix(Object hit);

  /// No description provided for @contactDetailsChat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get contactDetailsChat;

  /// No description provided for @contactDetailsSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get contactDetailsSound;

  /// No description provided for @contactDetailsCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get contactDetailsCall;

  /// No description provided for @contactDetailsVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get contactDetailsVideo;

  /// No description provided for @contactDetailsUsernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get contactDetailsUsernameLabel;

  /// No description provided for @contactDetailsAddToContacts.
  ///
  /// In en, this message translates to:
  /// **'Add to contacts'**
  String get contactDetailsAddToContacts;

  /// No description provided for @contactDetailsMediaTab.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get contactDetailsMediaTab;

  /// No description provided for @contactDetailsFilesTab.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get contactDetailsFilesTab;

  /// No description provided for @contactDetailsNoMedia.
  ///
  /// In en, this message translates to:
  /// **'No media'**
  String get contactDetailsNoMedia;

  /// No description provided for @contactDetailsNoFiles.
  ///
  /// In en, this message translates to:
  /// **'No files'**
  String get contactDetailsNoFiles;

  /// No description provided for @contactDetailsStatusRecently.
  ///
  /// In en, this message translates to:
  /// **'last seen recently'**
  String get contactDetailsStatusRecently;

  /// No description provided for @contactDetailsStatusAt.
  ///
  /// In en, this message translates to:
  /// **'last seen at {time}'**
  String contactDetailsStatusAt(Object time);

  /// No description provided for @contactDetailsAutoDelete.
  ///
  /// In en, this message translates to:
  /// **'Auto-delete'**
  String get contactDetailsAutoDelete;

  /// No description provided for @contactDetailsShareContact.
  ///
  /// In en, this message translates to:
  /// **'Share contact'**
  String get contactDetailsShareContact;

  /// No description provided for @contactDetailsEditContact.
  ///
  /// In en, this message translates to:
  /// **'Edit contact'**
  String get contactDetailsEditContact;

  /// No description provided for @contactDetailsDeleteContact.
  ///
  /// In en, this message translates to:
  /// **'Delete contact'**
  String get contactDetailsDeleteContact;

  /// No description provided for @contactDetailsSendGift.
  ///
  /// In en, this message translates to:
  /// **'Send gift'**
  String get contactDetailsSendGift;

  /// No description provided for @contactDetailsStartSecretChat.
  ///
  /// In en, this message translates to:
  /// **'Start secret chat'**
  String get contactDetailsStartSecretChat;

  /// No description provided for @contactDetailsCreateShortcut.
  ///
  /// In en, this message translates to:
  /// **'Create shortcut'**
  String get contactDetailsCreateShortcut;

  /// No description provided for @contactDetailsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactDetailsNameLabel;

  /// No description provided for @contactDetailsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get contactDetailsSave;

  /// No description provided for @contactDetailsDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete contact?'**
  String get contactDetailsDeleteConfirmTitle;

  /// No description provided for @contactAutoDeleteOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get contactAutoDeleteOff;

  /// No description provided for @contactAutoDelete1Day.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get contactAutoDelete1Day;

  /// No description provided for @contactAutoDelete7Days.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get contactAutoDelete7Days;

  /// No description provided for @contactAutoDelete30Days.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get contactAutoDelete30Days;

  /// No description provided for @contactEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit contact'**
  String get contactEditTitle;

  /// No description provided for @contactEditDone.
  ///
  /// In en, this message translates to:
  /// **'DONE'**
  String get contactEditDone;

  /// No description provided for @contactEditNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get contactEditNameLabel;

  /// No description provided for @contactEditAssignEmoji.
  ///
  /// In en, this message translates to:
  /// **'Assign emoji'**
  String get contactEditAssignEmoji;

  /// No description provided for @contactEditClearEmoji.
  ///
  /// In en, this message translates to:
  /// **'Clear emoji'**
  String get contactEditClearEmoji;

  /// No description provided for @contactEditSetPhoto.
  ///
  /// In en, this message translates to:
  /// **'Set photo'**
  String get contactEditSetPhoto;

  /// No description provided for @chatMenuReply.
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get chatMenuReply;

  /// No description provided for @chatMenuCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get chatMenuCopy;

  /// No description provided for @chatMenuForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get chatMenuForward;

  /// No description provided for @chatMenuPin.
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get chatMenuPin;

  /// No description provided for @chatMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get chatMenuDelete;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @diagnostics.
  ///
  /// In en, this message translates to:
  /// **'Diagnostics'**
  String get diagnostics;

  /// No description provided for @diagnosticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Status, binding, timestamps'**
  String get diagnosticsSubtitle;

  /// No description provided for @sendLater.
  ///
  /// In en, this message translates to:
  /// **'Send later'**
  String get sendLater;

  /// No description provided for @sendSilently.
  ///
  /// In en, this message translates to:
  /// **'Send without sound'**
  String get sendSilently;

  /// No description provided for @scheduledSendToday.
  ///
  /// In en, this message translates to:
  /// **'Send today at {time}'**
  String scheduledSendToday(Object time);

  /// No description provided for @scheduledSendOn.
  ///
  /// In en, this message translates to:
  /// **'Send {date} at {time}'**
  String scheduledSendOn(Object date, Object time);

  /// No description provided for @repeatNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get repeatNever;

  /// No description provided for @repeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get repeat;

  /// No description provided for @onboardingBackTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get onboardingBackTooltip;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A next-generation messenger.\nPrivacy by design.'**
  String get onboardingWelcomeSubtitle;

  /// No description provided for @onboardingCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create new account'**
  String get onboardingCreateAccount;

  /// No description provided for @onboardingAlreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account'**
  String get onboardingAlreadyHaveAccount;

  /// No description provided for @onboardingFeatureE2eTitle.
  ///
  /// In en, this message translates to:
  /// **'E2E encryption'**
  String get onboardingFeatureE2eTitle;

  /// No description provided for @onboardingFeatureE2eBody.
  ///
  /// In en, this message translates to:
  /// **'Messages are encrypted on your device. Only you have the keys.'**
  String get onboardingFeatureE2eBody;

  /// No description provided for @onboardingFeaturePrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'No personal data'**
  String get onboardingFeaturePrivacyTitle;

  /// No description provided for @onboardingFeaturePrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'No phone number. No link to personal data.'**
  String get onboardingFeaturePrivacyBody;

  /// No description provided for @onboardingFeatureRelayTitle.
  ///
  /// In en, this message translates to:
  /// **'Server can\'t read'**
  String get onboardingFeatureRelayTitle;

  /// No description provided for @onboardingFeatureRelayBody.
  ///
  /// In en, this message translates to:
  /// **'The server only passes on encrypted messages and deletes them after delivery.'**
  String get onboardingFeatureRelayBody;

  /// No description provided for @onboardingProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get onboardingProfileTitle;

  /// No description provided for @onboardingProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'How other users will see you'**
  String get onboardingProfileSubtitle;

  /// No description provided for @onboardingProfileNameSection.
  ///
  /// In en, this message translates to:
  /// **'Profile name'**
  String get onboardingProfileNameSection;

  /// No description provided for @onboardingProfileNameHint.
  ///
  /// In en, this message translates to:
  /// **'Your name or nickname'**
  String get onboardingProfileNameHint;

  /// No description provided for @onboardingNotificationsSection.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get onboardingNotificationsSection;

  /// No description provided for @onboardingMessageNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Message notifications'**
  String get onboardingMessageNotificationsTitle;

  /// No description provided for @onboardingMessageNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receive push notifications from Secretly'**
  String get onboardingMessageNotificationsSubtitle;

  /// No description provided for @onboardingIncomingCallsTitle.
  ///
  /// In en, this message translates to:
  /// **'Incoming calls'**
  String get onboardingIncomingCallsTitle;

  /// No description provided for @onboardingIncomingCallsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Accept calls from contacts'**
  String get onboardingIncomingCallsSubtitle;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @onboardingBackupSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save backup settings'**
  String get onboardingBackupSaveFailed;

  /// No description provided for @backupPasswordRequirements.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 ASCII characters, one uppercase letter, and one special character. No leading or trailing spaces.'**
  String get backupPasswordRequirements;

  /// No description provided for @backupPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {minLength} characters.'**
  String backupPasswordTooShort(Object minLength);

  /// No description provided for @backupPasswordTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password must be no longer than {maxLength} characters.'**
  String backupPasswordTooLong(Object maxLength);

  /// No description provided for @backupPasswordNonAscii.
  ///
  /// In en, this message translates to:
  /// **'Use only Latin letters, digits, and ASCII symbols.'**
  String get backupPasswordNonAscii;

  /// No description provided for @backupPasswordOuterWhitespace.
  ///
  /// In en, this message translates to:
  /// **'Remove leading or trailing spaces from the password.'**
  String get backupPasswordOuterWhitespace;

  /// No description provided for @backupPasswordMissingUppercase.
  ///
  /// In en, this message translates to:
  /// **'Add at least one uppercase A-Z letter.'**
  String get backupPasswordMissingUppercase;

  /// No description provided for @backupPasswordMissingSpecial.
  ///
  /// In en, this message translates to:
  /// **'Add at least one special character, such as !, #, or ?.'**
  String get backupPasswordMissingSpecial;

  /// No description provided for @onboardingBackupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get onboardingBackupPasswordTitle;

  /// No description provided for @onboardingPasswordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get onboardingPasswordsDoNotMatch;

  /// No description provided for @onboardingBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get onboardingBackupTitle;

  /// No description provided for @onboardingBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Protect your chats from data loss.\nEven when you change devices.'**
  String get onboardingBackupSubtitle;

  /// No description provided for @onboardingAutoBackupSection.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get onboardingAutoBackupSection;

  /// No description provided for @onboardingAutoBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup'**
  String get onboardingAutoBackupTitle;

  /// No description provided for @onboardingAutoBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatically save a backup'**
  String get onboardingAutoBackupSubtitle;

  /// No description provided for @onboardingStorageTypeSection.
  ///
  /// In en, this message translates to:
  /// **'Storage type'**
  String get onboardingStorageTypeSection;

  /// No description provided for @onboardingBackupMediaTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up media'**
  String get onboardingBackupMediaTitle;

  /// No description provided for @onboardingBackupMediaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Photos, videos, files, and avatars are included only in local backups'**
  String get onboardingBackupMediaSubtitle;

  /// No description provided for @onboardingFrequencySection.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get onboardingFrequencySection;

  /// No description provided for @onboardingEnterSecretly.
  ///
  /// In en, this message translates to:
  /// **'Enter Secretly'**
  String get onboardingEnterSecretly;

  /// No description provided for @onboardingSkipBackup.
  ///
  /// In en, this message translates to:
  /// **'Skip backup setup'**
  String get onboardingSkipBackup;

  /// No description provided for @onboardingSecretlyIdCopied.
  ///
  /// In en, this message translates to:
  /// **'Secretly ID copied'**
  String get onboardingSecretlyIdCopied;

  /// No description provided for @onboardingRegistrationCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Registration complete'**
  String get onboardingRegistrationCompleteTitle;

  /// No description provided for @onboardingRegistrationCompleteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save your Secretly ID now. You need it to restore your account and backup on a new device.'**
  String get onboardingRegistrationCompleteSubtitle;

  /// No description provided for @onboardingYourSecretlyId.
  ///
  /// In en, this message translates to:
  /// **'Your Secretly ID'**
  String get onboardingYourSecretlyId;

  /// No description provided for @onboardingCopyId.
  ///
  /// In en, this message translates to:
  /// **'Copy ID'**
  String get onboardingCopyId;

  /// No description provided for @onboardingRecoveryWarning.
  ///
  /// In en, this message translates to:
  /// **'Without your Secretly ID and backup password, restoring the server backup is impossible. Save the ID in a secure place and do not forget the password.'**
  String get onboardingRecoveryWarning;

  /// No description provided for @onboardingStorageCloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get onboardingStorageCloud;

  /// No description provided for @onboardingStorageCloudSubtitle.
  ///
  /// In en, this message translates to:
  /// **'On the Secretly server'**
  String get onboardingStorageCloudSubtitle;

  /// No description provided for @onboardingStorageLocal.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get onboardingStorageLocal;

  /// No description provided for @onboardingStorageLocalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get onboardingStorageLocalSubtitle;

  /// No description provided for @onboardingInterval6Hours.
  ///
  /// In en, this message translates to:
  /// **'6 hours'**
  String get onboardingInterval6Hours;

  /// No description provided for @onboardingInterval12Hours.
  ///
  /// In en, this message translates to:
  /// **'12 hours'**
  String get onboardingInterval12Hours;

  /// No description provided for @onboardingIntervalEveryDay.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get onboardingIntervalEveryDay;

  /// No description provided for @onboardingIntervalEvery3Days.
  ///
  /// In en, this message translates to:
  /// **'Every 3 days'**
  String get onboardingIntervalEvery3Days;

  /// No description provided for @onboardingIntervalWeekly.
  ///
  /// In en, this message translates to:
  /// **'Once a week'**
  String get onboardingIntervalWeekly;

  /// No description provided for @onboardingBackupLocalCandidate.
  ///
  /// In en, this message translates to:
  /// **'Secretly local backup'**
  String get onboardingBackupLocalCandidate;

  /// No description provided for @onboardingDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get onboardingDownloads;

  /// No description provided for @onboardingDeviceFolder.
  ///
  /// In en, this message translates to:
  /// **'Device folder'**
  String get onboardingDeviceFolder;

  /// No description provided for @onboardingNoBackupsFound.
  ///
  /// In en, this message translates to:
  /// **'No backups found on this device'**
  String get onboardingNoBackupsFound;

  /// No description provided for @onboardingFoundBackups.
  ///
  /// In en, this message translates to:
  /// **'Found backups'**
  String get onboardingFoundBackups;

  /// No description provided for @onboardingNoBackupsFoundBody.
  ///
  /// In en, this message translates to:
  /// **'Secretly checked local app backups and the Downloads folder. If the file is somewhere else, choose it manually.'**
  String get onboardingNoBackupsFoundBody;

  /// No description provided for @chooseManually.
  ///
  /// In en, this message translates to:
  /// **'Choose manually'**
  String get chooseManually;

  /// No description provided for @onboardingChooseBackupFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a Secretly backup file'**
  String get onboardingChooseBackupFileTitle;

  /// No description provided for @onboardingReadBackupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the backup file'**
  String get onboardingReadBackupFailed;

  /// No description provided for @onboardingServerBackupNotFound.
  ///
  /// In en, this message translates to:
  /// **'Backup was not found on the server'**
  String get onboardingServerBackupNotFound;

  /// No description provided for @onboardingRestoreThisBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get onboardingRestoreThisBackupTitle;

  /// No description provided for @onboardingRestoreThisBackupBody.
  ///
  /// In en, this message translates to:
  /// **'Current local data on this device will be replaced.'**
  String get onboardingRestoreThisBackupBody;

  /// No description provided for @onboardingSecretlyIdSummary.
  ///
  /// In en, this message translates to:
  /// **'Secretly ID: {profileId}'**
  String onboardingSecretlyIdSummary(Object profileId);

  /// No description provided for @onboardingContactsSummary.
  ///
  /// In en, this message translates to:
  /// **'Contacts: {count}'**
  String onboardingContactsSummary(Object count);

  /// No description provided for @onboardingMessagesSummary.
  ///
  /// In en, this message translates to:
  /// **'Messages: {count}'**
  String onboardingMessagesSummary(Object count);

  /// No description provided for @onboardingChatsSummary.
  ///
  /// In en, this message translates to:
  /// **'Chats: {count}'**
  String onboardingChatsSummary(Object count);

  /// No description provided for @onboardingMediaFilesSummary.
  ///
  /// In en, this message translates to:
  /// **'Media files: {count}'**
  String onboardingMediaFilesSummary(Object count);

  /// No description provided for @onboardingBrokenBackup.
  ///
  /// In en, this message translates to:
  /// **'Damaged or invalid backup file'**
  String get onboardingBrokenBackup;

  /// No description provided for @onboardingRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed. Try again.'**
  String get onboardingRestoreFailed;

  /// No description provided for @onboardingRestoreLoginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your account'**
  String get onboardingRestoreLoginTitle;

  /// No description provided for @onboardingRestoreLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore chats and settings\nfrom a previously created backup.'**
  String get onboardingRestoreLoginSubtitle;

  /// No description provided for @onboardingRestoreMediaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For future local backups: photos, videos, files, and avatars will be added only if this is enabled.'**
  String get onboardingRestoreMediaSubtitle;

  /// No description provided for @onboardingRestoreFromCloudTitle.
  ///
  /// In en, this message translates to:
  /// **'From Secretly cloud'**
  String get onboardingRestoreFromCloudTitle;

  /// No description provided for @onboardingRestoreFromCloudSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your Secretly ID and backup password; data will be downloaded from the server'**
  String get onboardingRestoreFromCloudSubtitle;

  /// No description provided for @onboardingRestoreFromDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'Find backup on this device'**
  String get onboardingRestoreFromDeviceTitle;

  /// No description provided for @onboardingRestoreFromDeviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Secretly will check local backups and Downloads automatically'**
  String get onboardingRestoreFromDeviceSubtitle;

  /// No description provided for @onboardingRestoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring...'**
  String get onboardingRestoring;

  /// No description provided for @onboardingRestoreFromServerTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from server'**
  String get onboardingRestoreFromServerTitle;

  /// No description provided for @callRecordOutgoingVideoCall.
  ///
  /// In en, this message translates to:
  /// **'Outgoing video call'**
  String get callRecordOutgoingVideoCall;

  /// No description provided for @callRecordOutgoingCall.
  ///
  /// In en, this message translates to:
  /// **'Outgoing call'**
  String get callRecordOutgoingCall;

  /// No description provided for @callRecordIncomingVideoCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming video call'**
  String get callRecordIncomingVideoCall;

  /// No description provided for @callRecordIncomingCall.
  ///
  /// In en, this message translates to:
  /// **'Incoming call'**
  String get callRecordIncomingCall;

  /// No description provided for @callRecordMissedCall.
  ///
  /// In en, this message translates to:
  /// **'Missed call'**
  String get callRecordMissedCall;

  /// No description provided for @callRecordDeclinedCall.
  ///
  /// In en, this message translates to:
  /// **'Call declined'**
  String get callRecordDeclinedCall;

  /// No description provided for @callRecordBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get callRecordBusy;

  /// No description provided for @callRecordFailed.
  ///
  /// In en, this message translates to:
  /// **'Call failed'**
  String get callRecordFailed;

  /// No description provided for @callRecordCanceled.
  ///
  /// In en, this message translates to:
  /// **'Call canceled'**
  String get callRecordCanceled;

  /// No description provided for @callRecordNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer'**
  String get callRecordNoAnswer;

  /// No description provided for @callRecordOngoing.
  ///
  /// In en, this message translates to:
  /// **'Ongoing call'**
  String get callRecordOngoing;

  /// No description provided for @safeBackupInvalidBackup.
  ///
  /// In en, this message translates to:
  /// **'Invalid Secretly backup'**
  String get safeBackupInvalidBackup;

  /// No description provided for @recoveryKitPrepareFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to prepare a Recovery Kit on this device.'**
  String get recoveryKitPrepareFailed;

  /// No description provided for @safeBackupPreviewProfileId.
  ///
  /// In en, this message translates to:
  /// **'Secretly ID: {profileId}'**
  String safeBackupPreviewProfileId(String profileId);

  /// No description provided for @safeBackupPreviewContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts: {count}'**
  String safeBackupPreviewContacts(int count);

  /// No description provided for @safeBackupPreviewServer.
  ///
  /// In en, this message translates to:
  /// **'Server: {server}'**
  String safeBackupPreviewServer(String server);

  /// No description provided for @safeBackupPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup preview:'**
  String get safeBackupPreviewTitle;

  /// No description provided for @safeBackupSavedToFiles.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get safeBackupSavedToFiles;

  /// No description provided for @safeBackupExportCanceled.
  ///
  /// In en, this message translates to:
  /// **'Backup export canceled'**
  String get safeBackupExportCanceled;

  /// No description provided for @safeBackupExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup export failed: {error}'**
  String safeBackupExportFailed(Object error);

  /// No description provided for @safeBackupCreateDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Create backup'**
  String get safeBackupCreateDialogTitle;

  /// No description provided for @safeBackupServerDestination.
  ///
  /// In en, this message translates to:
  /// **'Server backup'**
  String get safeBackupServerDestination;

  /// No description provided for @safeBackupLocalDestination.
  ///
  /// In en, this message translates to:
  /// **'Local backup'**
  String get safeBackupLocalDestination;

  /// No description provided for @safeBackupRestoreDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get safeBackupRestoreDialogTitle;

  /// No description provided for @safeBackupRestoreFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Restore from device'**
  String get safeBackupRestoreFromDevice;

  /// No description provided for @safeBackupDownloadsLocation.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get safeBackupDownloadsLocation;

  /// No description provided for @safeBackupDeviceFolderLocation.
  ///
  /// In en, this message translates to:
  /// **'Device folder'**
  String get safeBackupDeviceFolderLocation;

  /// No description provided for @safeBackupChooseManualHint.
  ///
  /// In en, this message translates to:
  /// **'Secretly checked local app backups and Downloads. You can still choose a file manually if it is stored elsewhere.'**
  String get safeBackupChooseManualHint;

  /// No description provided for @safeBackupChooseManually.
  ///
  /// In en, this message translates to:
  /// **'Choose manually'**
  String get safeBackupChooseManually;

  /// No description provided for @safeBackupReadFileFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read backup file: {error}'**
  String safeBackupReadFileFailed(Object error);

  /// No description provided for @safeBackupFrequencyTitle.
  ///
  /// In en, this message translates to:
  /// **'Save frequency'**
  String get safeBackupFrequencyTitle;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @safeBackupEnableAutoTitle.
  ///
  /// In en, this message translates to:
  /// **'Enable auto-backup'**
  String get safeBackupEnableAutoTitle;

  /// No description provided for @safeBackupEnableAutoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Runs in the app while online; encrypted with your password'**
  String get safeBackupEnableAutoSubtitle;

  /// No description provided for @safeBackupUploadToServer.
  ///
  /// In en, this message translates to:
  /// **'Upload to server'**
  String get safeBackupUploadToServer;

  /// No description provided for @safeBackupSaveOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Save on this device'**
  String get safeBackupSaveOnDevice;

  /// No description provided for @safeBackupPasswordConfigured.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup password: configured'**
  String get safeBackupPasswordConfigured;

  /// No description provided for @safeBackupPasswordNotSet.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup password: not set'**
  String get safeBackupPasswordNotSet;

  /// No description provided for @safeBackupPasswordSaved.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup password saved'**
  String get safeBackupPasswordSaved;

  /// No description provided for @genericFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed: {error}'**
  String genericFailed(Object error);

  /// No description provided for @safeBackupSetPassword.
  ///
  /// In en, this message translates to:
  /// **'Set password'**
  String get safeBackupSetPassword;

  /// No description provided for @safeBackupPasswordRemoved.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup password removed'**
  String get safeBackupPasswordRemoved;

  /// No description provided for @safeBackupClearPassword.
  ///
  /// In en, this message translates to:
  /// **'Clear password'**
  String get safeBackupClearPassword;

  /// No description provided for @safeBackupRunRequested.
  ///
  /// In en, this message translates to:
  /// **'Auto-backup run requested'**
  String get safeBackupRunRequested;

  /// No description provided for @safeBackupRunNow.
  ///
  /// In en, this message translates to:
  /// **'Run auto-backup now'**
  String get safeBackupRunNow;

  /// No description provided for @safeBackupLastAutoBackup.
  ///
  /// In en, this message translates to:
  /// **'Last auto-backup: {time}'**
  String safeBackupLastAutoBackup(String time);

  /// No description provided for @safeBackupLastAutoBackupNever.
  ///
  /// In en, this message translates to:
  /// **'Last auto-backup: never'**
  String get safeBackupLastAutoBackupNever;

  /// No description provided for @safeBackupLastDeviceBackup.
  ///
  /// In en, this message translates to:
  /// **'Last device backup: {time}'**
  String safeBackupLastDeviceBackup(String time);

  /// No description provided for @safeBackupLastAutoBackupError.
  ///
  /// In en, this message translates to:
  /// **'Last auto-backup error: {error}'**
  String safeBackupLastAutoBackupError(Object error);

  /// No description provided for @securityScopeAppObject.
  ///
  /// In en, this message translates to:
  /// **'the app'**
  String get securityScopeAppObject;

  /// No description provided for @securityScopePersonalObject.
  ///
  /// In en, this message translates to:
  /// **'Personal chats'**
  String get securityScopePersonalObject;

  /// No description provided for @securityUnlockAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock the app'**
  String get securityUnlockAppTitle;

  /// No description provided for @securityUnlockPersonalTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock Personal chats'**
  String get securityUnlockPersonalTitle;

  /// No description provided for @securityUnlockFingerprintAutoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint unlock starts automatically. If needed, you can use your password below.'**
  String get securityUnlockFingerprintAutoSubtitle;

  /// No description provided for @securityUnlockBiometricPatternAutoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Native biometrics start automatically first. If needed, you can use your pattern below.'**
  String get securityUnlockBiometricPatternAutoSubtitle;

  /// No description provided for @securityUnlockNativeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm access with native device authentication.'**
  String get securityUnlockNativeSubtitle;

  /// No description provided for @securityUnlockPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to open {scopeName}.'**
  String securityUnlockPasswordSubtitle(String scopeName);

  /// No description provided for @securityUnlockPatternSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Draw your pattern to access {scopeName}.'**
  String securityUnlockPatternSubtitle(String scopeName);

  /// No description provided for @securityUnlockBiometricSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity with native device authentication.'**
  String get securityUnlockBiometricSubtitle;

  /// No description provided for @securityUnlockAppBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to unlock the app'**
  String get securityUnlockAppBiometricReason;

  /// No description provided for @securityUnlockPersonalBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to open Personal chats'**
  String get securityUnlockPersonalBiometricReason;

  /// No description provided for @securityUnlockPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'That password did not match. Try again.'**
  String get securityUnlockPasswordMismatch;

  /// No description provided for @securityUnlockPatternMismatch.
  ///
  /// In en, this message translates to:
  /// **'That pattern did not match.'**
  String get securityUnlockPatternMismatch;

  /// No description provided for @securityUnlockNativeIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Native authentication was not completed.'**
  String get securityUnlockNativeIncomplete;

  /// No description provided for @securityPasswordContinueHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to continue'**
  String get securityPasswordContinueHint;

  /// No description provided for @securityUseFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Use fingerprint'**
  String get securityUseFingerprint;

  /// No description provided for @securityUsePassword.
  ///
  /// In en, this message translates to:
  /// **'Use password'**
  String get securityUsePassword;

  /// No description provided for @securityClearPattern.
  ///
  /// In en, this message translates to:
  /// **'Clear pattern'**
  String get securityClearPattern;

  /// No description provided for @securityConnectFourDots.
  ///
  /// In en, this message translates to:
  /// **'Connect at least 4 dots.'**
  String get securityConnectFourDots;

  /// No description provided for @securityPasswordMinFourChars.
  ///
  /// In en, this message translates to:
  /// **'Use at least 4 characters.'**
  String get securityPasswordMinFourChars;

  /// No description provided for @securityPasswordsMismatchFull.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get securityPasswordsMismatchFull;

  /// No description provided for @securityPasswordSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Password for {scopeName}'**
  String securityPasswordSetupTitle(String scopeName);

  /// No description provided for @securityPasswordSetupDescription.
  ///
  /// In en, this message translates to:
  /// **'The password is stored only in the secure device store.'**
  String get securityPasswordSetupDescription;

  /// No description provided for @securityNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get securityNewPassword;

  /// No description provided for @securityRepeatPassword.
  ///
  /// In en, this message translates to:
  /// **'Repeat password'**
  String get securityRepeatPassword;

  /// No description provided for @securitySavePassword.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get securitySavePassword;

  /// No description provided for @securityPatternSetupInstruction.
  ///
  /// In en, this message translates to:
  /// **'Draw a pattern with at least 4 dots.'**
  String get securityPatternSetupInstruction;

  /// No description provided for @securityPatternSetupRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat the pattern to confirm it.'**
  String get securityPatternSetupRepeat;

  /// No description provided for @securityPatternMinFourDots.
  ///
  /// In en, this message translates to:
  /// **'Use at least 4 dots.'**
  String get securityPatternMinFourDots;

  /// No description provided for @securityPatternMismatchStartOver.
  ///
  /// In en, this message translates to:
  /// **'The patterns did not match. Start again.'**
  String get securityPatternMismatchStartOver;

  /// No description provided for @securityPatternSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Pattern lock for {scopeName}'**
  String securityPatternSetupTitle(String scopeName);

  /// No description provided for @securityStartOver.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get securityStartOver;

  /// No description provided for @securityTitle.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityTitle;

  /// No description provided for @securityNativeAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Native authentication'**
  String get securityNativeAuthentication;

  /// No description provided for @securityReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get securityReady;

  /// No description provided for @securityUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get securityUnavailable;

  /// No description provided for @securityNativeAvailableDescription.
  ///
  /// In en, this message translates to:
  /// **'Used for Face ID, fingerprint, and native device authentication.'**
  String get securityNativeAvailableDescription;

  /// No description provided for @securityNativeUnavailableDescription.
  ///
  /// In en, this message translates to:
  /// **'Biometric or native device authentication is not available on this device right now.'**
  String get securityNativeUnavailableDescription;

  /// No description provided for @securityAppLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get securityAppLockTitle;

  /// No description provided for @securityAppLockDescription.
  ///
  /// In en, this message translates to:
  /// **'Protects app entry and can relock after the app is hidden.'**
  String get securityAppLockDescription;

  /// No description provided for @securityPersonalChatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Personal chats'**
  String get securityPersonalChatsTitle;

  /// No description provided for @securityPersonalChatsDescription.
  ///
  /// In en, this message translates to:
  /// **'Protects the hidden Personal section and direct entry into personal chats.'**
  String get securityPersonalChatsDescription;

  /// No description provided for @securityAuthEnableAppLockReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to enable app lock'**
  String get securityAuthEnableAppLockReason;

  /// No description provided for @securityAuthChangeSettingsReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to change security settings'**
  String get securityAuthChangeSettingsReason;

  /// No description provided for @securityAuthProtectPersonalReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to protect Personal chats'**
  String get securityAuthProtectPersonalReason;

  /// No description provided for @securityAuthChangePersonalReason.
  ///
  /// In en, this message translates to:
  /// **'Authenticate to change Personal chats protection'**
  String get securityAuthChangePersonalReason;

  /// No description provided for @securityNativeUnavailableError.
  ///
  /// In en, this message translates to:
  /// **'Native authentication is unavailable on this device.'**
  String get securityNativeUnavailableError;

  /// No description provided for @securityBiometricCancelled.
  ///
  /// In en, this message translates to:
  /// **'Biometric confirmation was cancelled.'**
  String get securityBiometricCancelled;

  /// No description provided for @securityProtectionMode.
  ///
  /// In en, this message translates to:
  /// **'Protection mode'**
  String get securityProtectionMode;

  /// No description provided for @securityProtectionModeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how access should be protected.'**
  String get securityProtectionModeSubtitle;

  /// No description provided for @securityProtectionModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Passwords and patterns are stored only as strong hashes in secure storage. Biometrics use the native system prompt.'**
  String get securityProtectionModeDescription;

  /// No description provided for @securityProtectionOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get securityProtectionOff;

  /// No description provided for @securityProtectionOffDescription.
  ///
  /// In en, this message translates to:
  /// **'Access without extra protection.'**
  String get securityProtectionOffDescription;

  /// No description provided for @securityPasswordModeDescription.
  ///
  /// In en, this message translates to:
  /// **'A dedicated password to unlock access.'**
  String get securityPasswordModeDescription;

  /// No description provided for @securityPatternModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pattern lock'**
  String get securityPatternModeTitle;

  /// No description provided for @securityPatternModeDescription.
  ///
  /// In en, this message translates to:
  /// **'A dot pattern similar to Android lock patterns.'**
  String get securityPatternModeDescription;

  /// No description provided for @securityNativePromptDescription.
  ///
  /// In en, this message translates to:
  /// **'The native Face ID, fingerprint, or system device authentication prompt.'**
  String get securityNativePromptDescription;

  /// No description provided for @securityRelockAfterHidden.
  ///
  /// In en, this message translates to:
  /// **'Relock after the app is hidden'**
  String get securityRelockAfterHidden;

  /// No description provided for @securityRelockAfterHiddenDescription.
  ///
  /// In en, this message translates to:
  /// **'If disabled, protection only returns after a full app restart.'**
  String get securityRelockAfterHiddenDescription;

  /// No description provided for @securityGracePeriod.
  ///
  /// In en, this message translates to:
  /// **'Grace period before relock'**
  String get securityGracePeriod;

  /// No description provided for @securityGraceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unavailable while background relock is off.'**
  String get securityGraceUnavailable;

  /// No description provided for @securityAllowQuickUnlockWith.
  ///
  /// In en, this message translates to:
  /// **'Allow quick unlock with {method}'**
  String securityAllowQuickUnlockWith(String method);

  /// No description provided for @securityQuickUnlockSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keeps the password or pattern as the main fallback method.'**
  String get securityQuickUnlockSubtitle;

  /// No description provided for @securityChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get securityChangePassword;

  /// No description provided for @securityChangePattern.
  ///
  /// In en, this message translates to:
  /// **'Change pattern'**
  String get securityChangePattern;

  /// No description provided for @securityChangeCredentialSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The current protection will be updated as soon as the new secret is confirmed.'**
  String get securityChangeCredentialSubtitle;

  /// No description provided for @securityProtectionActivated.
  ///
  /// In en, this message translates to:
  /// **'Protection was activated immediately.'**
  String get securityProtectionActivated;

  /// No description provided for @securityLockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get securityLockNow;

  /// No description provided for @securitySaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get securitySaveChanges;

  /// No description provided for @securityGraceImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get securityGraceImmediately;

  /// No description provided for @securityGraceAfterSeconds.
  ///
  /// In en, this message translates to:
  /// **'After {seconds}s'**
  String securityGraceAfterSeconds(int seconds);

  /// No description provided for @securityGraceAfterMinutes.
  ///
  /// In en, this message translates to:
  /// **'After {minutes}m'**
  String securityGraceAfterMinutes(int minutes);

  /// No description provided for @securityStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get securityStatusLocked;

  /// No description provided for @securityStatusUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked'**
  String get securityStatusUnlocked;

  /// No description provided for @securityAfterHide.
  ///
  /// In en, this message translates to:
  /// **'After hide'**
  String get securityAfterHide;

  /// No description provided for @securityGracePill.
  ///
  /// In en, this message translates to:
  /// **'Grace {seconds}s'**
  String securityGracePill(int seconds);

  /// No description provided for @securityNoProtection.
  ///
  /// In en, this message translates to:
  /// **'No protection'**
  String get securityNoProtection;

  /// No description provided for @securityNativeBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Native biometrics'**
  String get securityNativeBiometrics;

  /// No description provided for @securityBiometricFaceFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Face ID / fingerprint'**
  String get securityBiometricFaceFingerprint;

  /// No description provided for @securityBiometricFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Fingerprint'**
  String get securityBiometricFingerprint;

  /// No description provided for @securityBiometricNativeDeviceAuthentication.
  ///
  /// In en, this message translates to:
  /// **'Native device authentication'**
  String get securityBiometricNativeDeviceAuthentication;

  /// No description provided for @devicesLinkOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link in a browser.'**
  String get devicesLinkOpenFailed;

  /// No description provided for @devicesDesktopDescriptionPrefix.
  ///
  /// In en, this message translates to:
  /// **'You can sign in to the '**
  String get devicesDesktopDescriptionPrefix;

  /// No description provided for @devicesDesktopAppLink.
  ///
  /// In en, this message translates to:
  /// **'Secretly desktop app'**
  String get devicesDesktopAppLink;

  /// No description provided for @devicesDesktopDescriptionSuffix.
  ///
  /// In en, this message translates to:
  /// **' using a QR code.'**
  String get devicesDesktopDescriptionSuffix;

  /// No description provided for @devicesFailureTransportBlocked.
  ///
  /// In en, this message translates to:
  /// **'Transport is blocked for the current server. Switch phone and desktop to the same server and retry.'**
  String get devicesFailureTransportBlocked;

  /// No description provided for @devicesFailureIdentityNotServerBacked.
  ///
  /// In en, this message translates to:
  /// **'Desktop identity is not server-backed yet. Retry in a few seconds.'**
  String get devicesFailureIdentityNotServerBacked;

  /// No description provided for @devicesFailureProfileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Desktop profile is not visible on the server yet. Keep the app open and retry.'**
  String get devicesFailureProfileUnavailable;

  /// No description provided for @devicesFailureDeviceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Desktop device is not visible on the server yet. Keep the app open, refresh the QR, and retry.'**
  String get devicesFailureDeviceUnavailable;

  /// No description provided for @devicesFailureCompanionRequired.
  ///
  /// In en, this message translates to:
  /// **'Desktop companion access is not enabled for this profile. Activate it on the primary phone and retry.'**
  String get devicesFailureCompanionRequired;

  /// No description provided for @devicesFailureCompanionLimit.
  ///
  /// In en, this message translates to:
  /// **'Desktop companion limit is already in use for this profile. Remove an old desktop device or increase available seats.'**
  String get devicesFailureCompanionLimit;

  /// No description provided for @devicesFailurePrimaryRequired.
  ///
  /// In en, this message translates to:
  /// **'Create the main account on a phone first, then link desktop with QR.'**
  String get devicesFailurePrimaryRequired;

  /// No description provided for @devicesFailureInvalidQr.
  ///
  /// In en, this message translates to:
  /// **'This QR is not a device authorization code.'**
  String get devicesFailureInvalidQr;

  /// No description provided for @devicesFailureQrExpired.
  ///
  /// In en, this message translates to:
  /// **'QR code expired. Generate a new one on desktop.'**
  String get devicesFailureQrExpired;

  /// No description provided for @devicesFailureServerMismatch.
  ///
  /// In en, this message translates to:
  /// **'This QR belongs to a different server. Switch phone and desktop to the same server and retry.'**
  String get devicesFailureServerMismatch;

  /// No description provided for @devicesFailureProfileMismatch.
  ///
  /// In en, this message translates to:
  /// **'Sync bundle targets a different profile. Generate a new QR and retry.'**
  String get devicesFailureProfileMismatch;

  /// No description provided for @devicesFailureRequestNotFound.
  ///
  /// In en, this message translates to:
  /// **'Desktop sync request was not found or already expired. Generate a new QR.'**
  String get devicesFailureRequestNotFound;

  /// No description provided for @devicesFailureSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'QR session expired. Generate a new QR and retry.'**
  String get devicesFailureSessionExpired;

  /// No description provided for @devicesFailureSessionValidation.
  ///
  /// In en, this message translates to:
  /// **'QR session validation failed. Generate a new QR and retry.'**
  String get devicesFailureSessionValidation;

  /// No description provided for @devicesFailureStateMismatch.
  ///
  /// In en, this message translates to:
  /// **'Sync request state no longer matches. Generate a new QR and retry.'**
  String get devicesFailureStateMismatch;

  /// No description provided for @devicesFailureDeviceMismatch.
  ///
  /// In en, this message translates to:
  /// **'Sync bundle targets a different device. Generate a new QR and retry.'**
  String get devicesFailureDeviceMismatch;

  /// No description provided for @devicesFailureDeclined.
  ///
  /// In en, this message translates to:
  /// **'Sign-in was declined on the primary phone. Generate a new QR to retry.'**
  String get devicesFailureDeclined;

  /// No description provided for @devicesFailureInvalidPayload.
  ///
  /// In en, this message translates to:
  /// **'Invalid desktop sync payload. Generate a new QR and retry.'**
  String get devicesFailureInvalidPayload;

  /// No description provided for @devicesFailureInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Secure sync was interrupted before completion. Generate a new QR and retry.'**
  String get devicesFailureInterrupted;

  /// No description provided for @devicesNewUser.
  ///
  /// In en, this message translates to:
  /// **'New user'**
  String get devicesNewUser;

  /// No description provided for @devicesNewUserDesktopConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear local data and prepare this desktop device for QR sign-in from the primary phone?'**
  String get devicesNewUserDesktopConfirm;

  /// No description provided for @devicesNewUserMobileConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear current local profile and register a new user on this device?'**
  String get devicesNewUserMobileConfirm;

  /// No description provided for @devicesCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get devicesCreateAction;

  /// No description provided for @devicesScanDeviceQr.
  ///
  /// In en, this message translates to:
  /// **'Scan device QR'**
  String get devicesScanDeviceQr;

  /// No description provided for @devicesRequestApproved.
  ///
  /// In en, this message translates to:
  /// **'Request approved. Sync package sent to desktop.'**
  String get devicesRequestApproved;

  /// No description provided for @devicesRequestDeclined.
  ///
  /// In en, this message translates to:
  /// **'Request declined. Desktop remains unauthenticated.'**
  String get devicesRequestDeclined;

  /// No description provided for @devicesApproveSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Approve sign-in on this device?'**
  String get devicesApproveSignInTitle;

  /// No description provided for @devicesConfirmSyncPrimary.
  ///
  /// In en, this message translates to:
  /// **'Confirm sync from the primary device (phone).'**
  String get devicesConfirmSyncPrimary;

  /// No description provided for @devicesApprovalDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'Device: {name}. Approval is allowed from primary phone only.'**
  String devicesApprovalDeviceOnly(String name);

  /// No description provided for @devicesSyncChats.
  ///
  /// In en, this message translates to:
  /// **'Sync chats'**
  String get devicesSyncChats;

  /// No description provided for @devicesSyncSettings.
  ///
  /// In en, this message translates to:
  /// **'Sync settings'**
  String get devicesSyncSettings;

  /// No description provided for @devicesSyncMedia.
  ///
  /// In en, this message translates to:
  /// **'Sync media'**
  String get devicesSyncMedia;

  /// No description provided for @devicesDeclineSignIn.
  ///
  /// In en, this message translates to:
  /// **'Decline sign-in'**
  String get devicesDeclineSignIn;

  /// No description provided for @devicesApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get devicesApprove;

  /// No description provided for @devicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get devicesTitle;

  /// No description provided for @devicesConnectDevice.
  ///
  /// In en, this message translates to:
  /// **'Connect device'**
  String get devicesConnectDevice;

  /// No description provided for @devicesPrimaryDeviceTitle.
  ///
  /// In en, this message translates to:
  /// **'This is the primary device'**
  String get devicesPrimaryDeviceTitle;

  /// No description provided for @devicesPrimaryDeviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permission for chat/settings/media sync is granted only here.'**
  String get devicesPrimaryDeviceSubtitle;

  /// No description provided for @devicesQrSessionExpiredNewCode.
  ///
  /// In en, this message translates to:
  /// **'QR session expired. Generate a new code.'**
  String get devicesQrSessionExpiredNewCode;

  /// No description provided for @devicesQrExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'QR expires in {time}'**
  String devicesQrExpiresIn(String time);

  /// No description provided for @devicesWaitingQrScan.
  ///
  /// In en, this message translates to:
  /// **'Waiting for QR scan on phone.'**
  String get devicesWaitingQrScan;

  /// No description provided for @devicesQrScannedConfirm.
  ///
  /// In en, this message translates to:
  /// **'QR scanned. Confirm sign-in on phone.'**
  String get devicesQrScannedConfirm;

  /// No description provided for @devicesApplyingSecureBundle.
  ///
  /// In en, this message translates to:
  /// **'Applying secure sync bundle…'**
  String get devicesApplyingSecureBundle;

  /// No description provided for @devicesAuthorizationFailed.
  ///
  /// In en, this message translates to:
  /// **'Authorization failed. Please retry.'**
  String get devicesAuthorizationFailed;

  /// No description provided for @devicesUnauthenticatedChooseAction.
  ///
  /// In en, this message translates to:
  /// **'You are not authenticated. Choose an action below.'**
  String get devicesUnauthenticatedChooseAction;

  /// No description provided for @devicesAuthenticated.
  ///
  /// In en, this message translates to:
  /// **'Device is authenticated.'**
  String get devicesAuthenticated;

  /// No description provided for @devicesDesktopWebAuthorization.
  ///
  /// In en, this message translates to:
  /// **'Desktop/Web authorization'**
  String get devicesDesktopWebAuthorization;

  /// No description provided for @devicesDesktopModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose mode: register a new user or sign in via QR with phone approval.'**
  String get devicesDesktopModeDescription;

  /// No description provided for @devicesCancelQr.
  ///
  /// In en, this message translates to:
  /// **'Cancel QR'**
  String get devicesCancelQr;

  /// No description provided for @devicesRefreshQr.
  ///
  /// In en, this message translates to:
  /// **'Refresh QR'**
  String get devicesRefreshQr;

  /// No description provided for @devicesSignInViaQr.
  ///
  /// In en, this message translates to:
  /// **'Sign in via QR'**
  String get devicesSignInViaQr;

  /// No description provided for @devicesOpenPrimaryInstruction.
  ///
  /// In en, this message translates to:
  /// **'Open Secretly on primary phone → Settings → Devices → Connect device.'**
  String get devicesOpenPrimaryInstruction;

  /// No description provided for @storageSection.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storageSection;

  /// No description provided for @storageSectionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cache and downloads on this device'**
  String get storageSectionSubtitle;

  /// No description provided for @storageUsageTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage usage'**
  String get storageUsageTitle;

  /// No description provided for @storageCategoryMedia.
  ///
  /// In en, this message translates to:
  /// **'Media cache'**
  String get storageCategoryMedia;

  /// No description provided for @storageCategoryVoiceTranscripts.
  ///
  /// In en, this message translates to:
  /// **'Voice transcripts'**
  String get storageCategoryVoiceTranscripts;

  /// No description provided for @storageCategoryVoiceModel.
  ///
  /// In en, this message translates to:
  /// **'Offline voice model'**
  String get storageCategoryVoiceModel;

  /// No description provided for @storageCategoryStickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get storageCategoryStickers;

  /// No description provided for @storageCategoryEmoji.
  ///
  /// In en, this message translates to:
  /// **'Animated emoji'**
  String get storageCategoryEmoji;

  /// No description provided for @storageCategoryProfileMedia.
  ///
  /// In en, this message translates to:
  /// **'My gallery & avatars'**
  String get storageCategoryProfileMedia;

  /// No description provided for @storageCategoryRecents.
  ///
  /// In en, this message translates to:
  /// **'Recent files'**
  String get storageCategoryRecents;

  /// No description provided for @storageTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get storageTotal;

  /// No description provided for @storageCalculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating…'**
  String get storageCalculating;

  /// No description provided for @storageClearCache.
  ///
  /// In en, this message translates to:
  /// **'Clear cache'**
  String get storageClearCache;

  /// No description provided for @storageClearCacheHint.
  ///
  /// In en, this message translates to:
  /// **'Removes cached media, peer avatars and animated emoji. Your own gallery, stickers and chats are kept; media re-downloads when viewed.'**
  String get storageClearCacheHint;

  /// No description provided for @storageClearing.
  ///
  /// In en, this message translates to:
  /// **'Clearing cache…'**
  String get storageClearing;

  /// No description provided for @storageClearedToast.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get storageClearedToast;

  /// No description provided for @storageRemoveVoiceModel.
  ///
  /// In en, this message translates to:
  /// **'Remove offline voice model (140 MB)'**
  String get storageRemoveVoiceModel;

  /// No description provided for @storageRemoveVoiceModelHint.
  ///
  /// In en, this message translates to:
  /// **'Frees the on-device speech model. It re-downloads automatically the next time you transcribe a voice message.'**
  String get storageRemoveVoiceModelHint;

  /// No description provided for @storageRemoveVoiceModelConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove voice model?'**
  String get storageRemoveVoiceModelConfirmTitle;

  /// No description provided for @storageRemoveVoiceModelConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The 140 MB on-device speech model will be deleted. It re-downloads automatically the next time you transcribe a voice message.'**
  String get storageRemoveVoiceModelConfirmBody;

  /// No description provided for @storageRemoveVoiceModelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get storageRemoveVoiceModelConfirm;

  /// No description provided for @storageVoiceModelNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'No voice model is installed'**
  String get storageVoiceModelNotInstalled;

  /// No description provided for @storageVoiceModelRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Voice model removed'**
  String get storageVoiceModelRemovedToast;

  /// No description provided for @backupStateProtected.
  ///
  /// In en, this message translates to:
  /// **'Your history is protected'**
  String get backupStateProtected;

  /// No description provided for @backupStateUnprotected.
  ///
  /// In en, this message translates to:
  /// **'Your history is not protected'**
  String get backupStateUnprotected;

  /// No description provided for @backupStateFailing.
  ///
  /// In en, this message translates to:
  /// **'Backups are failing'**
  String get backupStateFailing;

  /// No description provided for @backupStateStale.
  ///
  /// In en, this message translates to:
  /// **'Backup is out of date'**
  String get backupStateStale;

  /// No description provided for @backupStateNone.
  ///
  /// In en, this message translates to:
  /// **'No backup yet'**
  String get backupStateNone;

  /// No description provided for @backupLastAt.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {time}'**
  String backupLastAt(Object time);

  /// No description provided for @backupIntroHint.
  ///
  /// In en, this message translates to:
  /// **'A backup lets you bring your chats to a new device'**
  String get backupIntroHint;

  /// No description provided for @backupAccessUpgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your backup again'**
  String get backupAccessUpgradeTitle;

  /// No description provided for @backupAccessUpgradeBody.
  ///
  /// In en, this message translates to:
  /// **'Your server backup was created in the older format: it can be downloaded by anyone who knows your profile ID. The contents stay encrypted with your password, but a second barrier does no harm. Saving it again adds a password check on the server itself.'**
  String get backupAccessUpgradeBody;

  /// No description provided for @backupAccessUpgradeAction.
  ///
  /// In en, this message translates to:
  /// **'Save again'**
  String get backupAccessUpgradeAction;

  /// No description provided for @backupSectionAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get backupSectionAutomatic;

  /// No description provided for @backupAutoToggle.
  ///
  /// In en, this message translates to:
  /// **'Back up automatically'**
  String get backupAutoToggle;

  /// No description provided for @backupPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupPassword;

  /// No description provided for @backupPasswordSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get backupPasswordSet;

  /// No description provided for @backupPasswordNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get backupPasswordNotSet;

  /// No description provided for @backupPasswordSaved.
  ///
  /// In en, this message translates to:
  /// **'Password saved'**
  String get backupPasswordSaved;

  /// No description provided for @backupWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get backupWhere;

  /// No description provided for @backupHowOften.
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get backupHowOften;

  /// No description provided for @backupIncludeMedia.
  ///
  /// In en, this message translates to:
  /// **'Include media'**
  String get backupIncludeMedia;

  /// No description provided for @backupAutoFooter.
  ///
  /// In en, this message translates to:
  /// **'The backup is encrypted with your password. Without it nothing can be restored — keep it somewhere safe. Media is never uploaded to the server.'**
  String get backupAutoFooter;

  /// No description provided for @backupNow.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupNow;

  /// No description provided for @backupSectionRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupSectionRestore;

  /// No description provided for @backupRestoreAction.
  ///
  /// In en, this message translates to:
  /// **'Restore from a backup'**
  String get backupRestoreAction;

  /// No description provided for @backupRestoreFooter.
  ///
  /// In en, this message translates to:
  /// **'Replaces the chats and settings on this device with the contents of the backup.'**
  String get backupRestoreFooter;

  /// No description provided for @backupSectionKey.
  ///
  /// In en, this message translates to:
  /// **'Secretly ID key'**
  String get backupSectionKey;

  /// No description provided for @backupKeyShow.
  ///
  /// In en, this message translates to:
  /// **'Show the key'**
  String get backupKeyShow;

  /// No description provided for @backupKeyRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore with a key'**
  String get backupKeyRestore;

  /// No description provided for @backupKeyFooter.
  ///
  /// In en, this message translates to:
  /// **'Restores your Secretly ID only — it carries no chats. Restoring with a key erases local data.'**
  String get backupKeyFooter;

  /// No description provided for @backupDestServerDevice.
  ///
  /// In en, this message translates to:
  /// **'Server and device'**
  String get backupDestServerDevice;

  /// No description provided for @backupDestServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get backupDestServer;

  /// No description provided for @backupDestDevice.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get backupDestDevice;

  /// No description provided for @backupDestNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get backupDestNone;

  /// No description provided for @backupDestServerOnly.
  ///
  /// In en, this message translates to:
  /// **'Server only'**
  String get backupDestServerOnly;

  /// No description provided for @backupDestDeviceOnly.
  ///
  /// In en, this message translates to:
  /// **'Device only'**
  String get backupDestDeviceOnly;

  /// No description provided for @backupTileOff.
  ///
  /// In en, this message translates to:
  /// **'Off — your history is not protected'**
  String get backupTileOff;

  /// No description provided for @backupTilePending.
  ///
  /// In en, this message translates to:
  /// **'On, but it has not run yet'**
  String get backupTilePending;

  /// No description provided for @backupTileFailing.
  ///
  /// In en, this message translates to:
  /// **'Not running — needs attention'**
  String get backupTileFailing;

  /// No description provided for @backupTileStale.
  ///
  /// In en, this message translates to:
  /// **'Has not updated in a while'**
  String get backupTileStale;

  /// No description provided for @backupPasswordChange.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get backupPasswordChange;

  /// No description provided for @backupPasswordRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove password'**
  String get backupPasswordRemove;

  /// No description provided for @chatUndecryptablePending.
  ///
  /// In en, this message translates to:
  /// **'A message arrived but can\'t be read yet — restoring the secure session…'**
  String get chatUndecryptablePending;

  /// No description provided for @liquidGlassTitle.
  ///
  /// In en, this message translates to:
  /// **'Liquid glass'**
  String get liquidGlassTitle;

  /// No description provided for @liquidGlassSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Refracting bars and islands. Turn off for the plain material — it uses less power and runs cooler.'**
  String get liquidGlassSubtitle;

  /// No description provided for @billingPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting for payment'**
  String get billingPendingTitle;

  /// No description provided for @billingPendingBody.
  ///
  /// In en, this message translates to:
  /// **'The order was created but payment is not confirmed yet. Finish paying with your chosen method — Premium will switch on by itself.'**
  String get billingPendingBody;

  /// No description provided for @callsHideAddressTitle.
  ///
  /// In en, this message translates to:
  /// **'Hide my address in calls'**
  String get callsHideAddressTitle;

  /// No description provided for @callsHideAddressSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Through our server: the other person will not see your IP address, but latency may increase'**
  String get callsHideAddressSubtitle;

  /// No description provided for @desktopJoinRoomByLink.
  ///
  /// In en, this message translates to:
  /// **'Join by link'**
  String get desktopJoinRoomByLink;

  /// No description provided for @desktopJoinRoomLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the invite link'**
  String get desktopJoinRoomLinkHint;

  /// No description provided for @desktopJoinRoomLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'This is not a room invite link'**
  String get desktopJoinRoomLinkInvalid;

  /// No description provided for @desktopRoomLimitTitle.
  ///
  /// In en, this message translates to:
  /// **'Room limit reached'**
  String get desktopRoomLimitTitle;

  /// No description provided for @desktopRoomLimitCreate.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{You can create up to {count} room.} other{You can create up to {count} rooms.}}'**
  String desktopRoomLimitCreate(int count);

  /// No description provided for @desktopRoomLimitJoin.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{You can be in at most {count} room. To join a new one, leave one of your rooms first.} other{You can be in at most {count} rooms. To join a new one, leave one of your rooms first.}}'**
  String desktopRoomLimitJoin(int count);

  /// No description provided for @desktopRoomLimitPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium raises this limit — the subscription is managed in the phone app.'**
  String get desktopRoomLimitPremium;

  /// No description provided for @desktopOfflineLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask for the password after a long offline spell'**
  String get desktopOfflineLockTitle;

  /// No description provided for @desktopOfflineLockDescription.
  ///
  /// In en, this message translates to:
  /// **'If this computer has not reached the server for longer than this, it asks for the app password on start. A lost computer never receives a remote sign-out, but it does reach this limit.'**
  String get desktopOfflineLockDescription;

  /// No description provided for @desktopOfflineLockNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get desktopOfflineLockNever;

  /// No description provided for @desktopOfflineLockDays7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get desktopOfflineLockDays7;

  /// No description provided for @desktopOfflineLockDays14.
  ///
  /// In en, this message translates to:
  /// **'14 days'**
  String get desktopOfflineLockDays14;

  /// No description provided for @desktopOfflineLockDays30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get desktopOfflineLockDays30;

  /// No description provided for @desktopPollTitle.
  ///
  /// In en, this message translates to:
  /// **'Poll'**
  String get desktopPollTitle;

  /// No description provided for @desktopPollAnonymous.
  ///
  /// In en, this message translates to:
  /// **'Anonymous poll'**
  String get desktopPollAnonymous;

  /// No description provided for @desktopPollClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get desktopPollClosed;

  /// No description provided for @desktopPollVoters.
  ///
  /// In en, this message translates to:
  /// **'Voted: {count}'**
  String desktopPollVoters(Object count);

  /// No description provided for @desktopPollMultipleHint.
  ///
  /// In en, this message translates to:
  /// **'You can pick several'**
  String get desktopPollMultipleHint;

  /// No description provided for @desktopPollCloseAction.
  ///
  /// In en, this message translates to:
  /// **'Close the poll'**
  String get desktopPollCloseAction;

  /// No description provided for @desktopEventTitle.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get desktopEventTitle;

  /// No description provided for @desktopEventGoing.
  ///
  /// In en, this message translates to:
  /// **'Going'**
  String get desktopEventGoing;

  /// No description provided for @desktopEventMaybe.
  ///
  /// In en, this message translates to:
  /// **'Maybe'**
  String get desktopEventMaybe;

  /// No description provided for @desktopEventNo.
  ///
  /// In en, this message translates to:
  /// **'Not going'**
  String get desktopEventNo;

  /// No description provided for @desktopPollNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New poll'**
  String get desktopPollNewTitle;

  /// No description provided for @desktopPollQuestionHint.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get desktopPollQuestionHint;

  /// No description provided for @desktopPollOptionHint.
  ///
  /// In en, this message translates to:
  /// **'Option {index}'**
  String desktopPollOptionHint(Object index);

  /// No description provided for @desktopPollAddOption.
  ///
  /// In en, this message translates to:
  /// **'Add an option'**
  String get desktopPollAddOption;

  /// No description provided for @desktopPollCreateAction.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get desktopPollCreateAction;

  /// No description provided for @desktopPollNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'A poll needs a question and at least two options'**
  String get desktopPollNeedTwo;

  /// No description provided for @desktopPollMultipleLabel.
  ///
  /// In en, this message translates to:
  /// **'Several answers'**
  String get desktopPollMultipleLabel;

  /// No description provided for @desktopPollAnonymousLabel.
  ///
  /// In en, this message translates to:
  /// **'Anonymous'**
  String get desktopPollAnonymousLabel;

  /// No description provided for @desktopEventNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get desktopEventNewTitle;

  /// No description provided for @desktopEventTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get desktopEventTitleHint;

  /// No description provided for @desktopEventDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get desktopEventDescriptionHint;

  /// No description provided for @desktopEventLocationHint.
  ///
  /// In en, this message translates to:
  /// **'Place'**
  String get desktopEventLocationHint;

  /// No description provided for @desktopEventPickWhen.
  ///
  /// In en, this message translates to:
  /// **'Pick a date and time'**
  String get desktopEventPickWhen;

  /// No description provided for @desktopEventNeedTitleAndDate.
  ///
  /// In en, this message translates to:
  /// **'An event needs a title and a date'**
  String get desktopEventNeedTitleAndDate;

  /// No description provided for @desktopViewerOpenExternally.
  ///
  /// In en, this message translates to:
  /// **'Open in another app'**
  String get desktopViewerOpenExternally;

  /// No description provided for @desktopViewerSaveAs.
  ///
  /// In en, this message translates to:
  /// **'Save as…'**
  String get desktopViewerSaveAs;

  /// No description provided for @desktopViewerPage.
  ///
  /// In en, this message translates to:
  /// **'Page {page} of {total}'**
  String desktopViewerPage(Object page, Object total);

  /// No description provided for @desktopViewerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not show this file'**
  String get desktopViewerFailed;

  /// No description provided for @desktopViewerPageFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not show this page'**
  String get desktopViewerPageFailed;

  /// No description provided for @desktopViewerTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This file is too large to show here'**
  String get desktopViewerTooLarge;

  /// No description provided for @desktopSupportAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach a file'**
  String get desktopSupportAttach;

  /// No description provided for @desktopSupportAttachHint.
  ///
  /// In en, this message translates to:
  /// **'A screenshot or a log file — up to {limit}. The attachment is encrypted together with the message.'**
  String desktopSupportAttachHint(Object limit);

  /// No description provided for @desktopSupportTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file is larger than {limit} — it cannot be sent'**
  String desktopSupportTooLarge(Object limit);

  /// No description provided for @desktopSupportUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not read the file'**
  String get desktopSupportUnreadable;

  /// No description provided for @desktopSupportRemoveAttachment.
  ///
  /// In en, this message translates to:
  /// **'Remove the attachment'**
  String get desktopSupportRemoveAttachment;

  /// No description provided for @desktopSupportMegabytes.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String desktopSupportMegabytes(Object value);

  /// No description provided for @desktopSupportYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get desktopSupportYou;

  /// No description provided for @desktopSupportShrunk.
  ///
  /// In en, this message translates to:
  /// **'The image was shrunk to fit'**
  String get desktopSupportShrunk;

  /// No description provided for @desktopStickerPackTitle.
  ///
  /// In en, this message translates to:
  /// **'Sticker pack'**
  String get desktopStickerPackTitle;

  /// No description provided for @desktopStickerPackAddPlain.
  ///
  /// In en, this message translates to:
  /// **'Add the pack'**
  String get desktopStickerPackAddPlain;

  /// No description provided for @desktopStickerPackInstalled.
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get desktopStickerPackInstalled;

  /// No description provided for @desktopStickerPackInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get desktopStickerPackInstalling;

  /// No description provided for @desktopStickerPackOwn.
  ///
  /// In en, this message translates to:
  /// **'This is your own pack'**
  String get desktopStickerPackOwn;

  /// No description provided for @desktopStickerPackNoAuthor.
  ///
  /// In en, this message translates to:
  /// **'The pack\'s author is unknown — open the same sticker in a one-to-one chat'**
  String get desktopStickerPackNoAuthor;

  /// No description provided for @desktopStickerPackInstallingProgress.
  ///
  /// In en, this message translates to:
  /// **'Installing… {done}/{total}'**
  String desktopStickerPackInstallingProgress(Object done, Object total);

  /// No description provided for @desktopStickerPackCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} sticker} other{{count} stickers}}'**
  String desktopStickerPackCount(int count);

  /// No description provided for @desktopStickerPackAdd.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Add {count} sticker} other{Add {count} stickers}}'**
  String desktopStickerPackAdd(int count);

  /// No description provided for @desktopPairingTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect Secretly Desktop'**
  String get desktopPairingTitle;

  /// Desktop QR sign-in instruction. The labels are the PHONE's own: settingsTitle, devicesSection, devicesConnectDevice.
  ///
  /// In en, this message translates to:
  /// **'On your phone open Secretly → {settings} → {devices} → “{button}” and scan this QR code.'**
  String desktopPairingHowTo(String settings, String devices, String button);

  /// No description provided for @desktopPairingPreparingQr.
  ///
  /// In en, this message translates to:
  /// **'Preparing the QR…'**
  String get desktopPairingPreparingQr;

  /// No description provided for @desktopPairingQrUnavailable.
  ///
  /// In en, this message translates to:
  /// **'QR unavailable'**
  String get desktopPairingQrUnavailable;

  /// No description provided for @desktopPairingCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'The code expired — refreshing…'**
  String get desktopPairingCodeExpired;

  /// No description provided for @desktopPairingCodeValidFor.
  ///
  /// In en, this message translates to:
  /// **'The code is valid for another {time}'**
  String desktopPairingCodeValidFor(Object time);

  /// No description provided for @desktopPairingPrepareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not prepare the code. Check your internet connection and try again.'**
  String get desktopPairingPrepareFailed;

  /// No description provided for @desktopPairingRevoked.
  ///
  /// In en, this message translates to:
  /// **'This device was removed from the account, so no code is created.\nConnect the desktop again — it will get a new device identity, and the old one stays revoked. Only a confirmation from the phone gives access to the conversations.'**
  String get desktopPairingRevoked;

  /// No description provided for @desktopPairingPreparingNew.
  ///
  /// In en, this message translates to:
  /// **'Preparing a new connection…'**
  String get desktopPairingPreparingNew;

  /// No description provided for @desktopPairingConnectAsNew.
  ///
  /// In en, this message translates to:
  /// **'Connect as a new device'**
  String get desktopPairingConnectAsNew;

  /// No description provided for @desktopPairingIdentityResetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not recreate the device identity. Restart the application and try again.'**
  String get desktopPairingIdentityResetFailed;

  /// No description provided for @desktopPairingWaitingConfirm.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation…'**
  String get desktopPairingWaitingConfirm;

  /// No description provided for @desktopPairingNewQr.
  ///
  /// In en, this message translates to:
  /// **'Generate a new QR'**
  String get desktopPairingNewQr;

  /// No description provided for @desktopPairingCreatingRequest.
  ///
  /// In en, this message translates to:
  /// **'Creating the request…'**
  String get desktopPairingCreatingRequest;

  /// No description provided for @desktopPairingReadyToScan.
  ///
  /// In en, this message translates to:
  /// **'Ready to scan'**
  String get desktopPairingReadyToScan;

  /// No description provided for @desktopPairingWaitingScan.
  ///
  /// In en, this message translates to:
  /// **'Waiting for the scan on the phone…'**
  String get desktopPairingWaitingScan;

  /// No description provided for @desktopPairingScannedConfirmOnPhone.
  ///
  /// In en, this message translates to:
  /// **'QR scanned — confirm on the phone.'**
  String get desktopPairingScannedConfirmOnPhone;

  /// No description provided for @desktopPairingFetchingProfile.
  ///
  /// In en, this message translates to:
  /// **'Fetching the profile and keys…'**
  String get desktopPairingFetchingProfile;

  /// No description provided for @desktopPairingConnectedLoading.
  ///
  /// In en, this message translates to:
  /// **'Connected. Loading…'**
  String get desktopPairingConnectedLoading;

  /// No description provided for @desktopPairingConnectionError.
  ///
  /// In en, this message translates to:
  /// **'Connection error. Try again.'**
  String get desktopPairingConnectionError;

  /// No description provided for @desktopMenuReaction.
  ///
  /// In en, this message translates to:
  /// **'Reaction'**
  String get desktopMenuReaction;

  /// No description provided for @desktopMenuContinueInTopic.
  ///
  /// In en, this message translates to:
  /// **'Continue in a topic'**
  String get desktopMenuContinueInTopic;

  /// No description provided for @desktopMenuCopySelection.
  ///
  /// In en, this message translates to:
  /// **'Copy the selection'**
  String get desktopMenuCopySelection;

  /// No description provided for @desktopMenuCopyText.
  ///
  /// In en, this message translates to:
  /// **'Copy the text'**
  String get desktopMenuCopyText;

  /// No description provided for @desktopMenuCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy the link'**
  String get desktopMenuCopyLink;

  /// No description provided for @desktopMenuTranslate.
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get desktopMenuTranslate;

  /// No description provided for @desktopMenuHideTranslation.
  ///
  /// In en, this message translates to:
  /// **'Hide the translation'**
  String get desktopMenuHideTranslation;

  /// No description provided for @desktopMenuSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get desktopMenuSelect;

  /// No description provided for @desktopMenuPhotoOrVideo.
  ///
  /// In en, this message translates to:
  /// **'Photo or video'**
  String get desktopMenuPhotoOrVideo;

  /// No description provided for @desktopMenuContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get desktopMenuContact;

  /// No description provided for @desktopMenuLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get desktopMenuLocation;

  /// No description provided for @desktopListPinned.
  ///
  /// In en, this message translates to:
  /// **'PINNED'**
  String get desktopListPinned;

  /// No description provided for @desktopListToday.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get desktopListToday;

  /// No description provided for @desktopListYesterday.
  ///
  /// In en, this message translates to:
  /// **'YESTERDAY'**
  String get desktopListYesterday;

  /// No description provided for @desktopListThisWeek.
  ///
  /// In en, this message translates to:
  /// **'THIS WEEK'**
  String get desktopListThisWeek;

  /// No description provided for @desktopListEarlier.
  ///
  /// In en, this message translates to:
  /// **'EARLIER'**
  String get desktopListEarlier;

  /// No description provided for @desktopListNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get desktopListNothingFound;

  /// No description provided for @desktopListAddFavourite.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get desktopListAddFavourite;

  /// No description provided for @desktopListRemoveFavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get desktopListRemoveFavourite;

  /// No description provided for @desktopListMute.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get desktopListMute;

  /// No description provided for @desktopListMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get desktopListMarkRead;

  /// No description provided for @desktopListArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get desktopListArchive;

  /// No description provided for @desktopListFolders.
  ///
  /// In en, this message translates to:
  /// **'Folders'**
  String get desktopListFolders;

  /// No description provided for @desktopListCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get desktopListCreate;

  /// No description provided for @desktopListTyping.
  ///
  /// In en, this message translates to:
  /// **'typing'**
  String get desktopListTyping;

  /// No description provided for @desktopListDraftPrefix.
  ///
  /// In en, this message translates to:
  /// **'Draft: '**
  String get desktopListDraftPrefix;

  /// No description provided for @desktopListDiscussion.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{Discussion · {count} participant} other{Discussion · {count} participants}}'**
  String desktopListDiscussion(int count);

  /// No description provided for @desktopCallServerSilent.
  ///
  /// In en, this message translates to:
  /// **'The server did not answer. Try again or leave the call.'**
  String get desktopCallServerSilent;

  /// No description provided for @desktopCallRoomMissing.
  ///
  /// In en, this message translates to:
  /// **'The room is not available on the server — a call cannot be started in it.'**
  String get desktopCallRoomMissing;

  /// No description provided for @desktopCallNoServer.
  ///
  /// In en, this message translates to:
  /// **'No connection to the server. Check your connection.'**
  String get desktopCallNoServer;

  /// No description provided for @desktopCallJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not join the call. Check the connection and try again.'**
  String get desktopCallJoinFailed;

  /// No description provided for @desktopCallSharingScreen.
  ///
  /// In en, this message translates to:
  /// **'{name} is sharing the screen'**
  String desktopCallSharingScreen(Object name);

  /// No description provided for @desktopCallRoomEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing has been written in the room yet'**
  String get desktopCallRoomEmpty;

  /// No description provided for @desktopCallMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Message to the room…'**
  String get desktopCallMessageHint;

  /// No description provided for @desktopCallSendToRoom.
  ///
  /// In en, this message translates to:
  /// **'Send to the room'**
  String get desktopCallSendToRoom;

  /// No description provided for @desktopCallParticipantsTab.
  ///
  /// In en, this message translates to:
  /// **'Participants · {count}'**
  String desktopCallParticipantsTab(Object count);

  /// No description provided for @desktopCallNotesTab.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get desktopCallNotesTab;

  /// No description provided for @desktopCallLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'The link was copied'**
  String get desktopCallLinkCopied;

  /// No description provided for @desktopCallFailed.
  ///
  /// In en, this message translates to:
  /// **'It did not work'**
  String get desktopCallFailed;

  /// No description provided for @desktopCallFailedWith.
  ///
  /// In en, this message translates to:
  /// **'It did not work: {error}'**
  String desktopCallFailedWith(Object error);

  /// No description provided for @desktopCallMicOn.
  ///
  /// In en, this message translates to:
  /// **'Turn the microphone on'**
  String get desktopCallMicOn;

  /// No description provided for @desktopCallMicOff.
  ///
  /// In en, this message translates to:
  /// **'Turn the microphone off'**
  String get desktopCallMicOff;

  /// No description provided for @desktopCallCamOn.
  ///
  /// In en, this message translates to:
  /// **'Turn the camera on'**
  String get desktopCallCamOn;

  /// No description provided for @desktopCallCamOff.
  ///
  /// In en, this message translates to:
  /// **'Turn the camera off'**
  String get desktopCallCamOff;

  /// No description provided for @desktopCallNoMediaVideo.
  ///
  /// In en, this message translates to:
  /// **'The server gave no media channel — video is unavailable'**
  String get desktopCallNoMediaVideo;

  /// No description provided for @desktopCallLayoutSingle.
  ///
  /// In en, this message translates to:
  /// **'One'**
  String get desktopCallLayoutSingle;

  /// No description provided for @desktopCallLayoutGrid.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get desktopCallLayoutGrid;

  /// No description provided for @desktopCallShowOneLarge.
  ///
  /// In en, this message translates to:
  /// **'Show one person large'**
  String get desktopCallShowOneLarge;

  /// No description provided for @desktopCallShowGrid.
  ///
  /// In en, this message translates to:
  /// **'Show everyone in a grid'**
  String get desktopCallShowGrid;

  /// No description provided for @desktopCallScreen.
  ///
  /// In en, this message translates to:
  /// **'Screen'**
  String get desktopCallScreen;

  /// No description provided for @desktopCallShareStop.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing the screen'**
  String get desktopCallShareStop;

  /// No description provided for @desktopCallShareStart.
  ///
  /// In en, this message translates to:
  /// **'Share the screen'**
  String get desktopCallShareStart;

  /// No description provided for @desktopCallNoMediaScreen.
  ///
  /// In en, this message translates to:
  /// **'The server gave no media channel — screen sharing is unavailable'**
  String get desktopCallNoMediaScreen;

  /// No description provided for @desktopCallLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get desktopCallLeave;

  /// No description provided for @desktopCallLeaveCall.
  ///
  /// In en, this message translates to:
  /// **'Leave the call'**
  String get desktopCallLeaveCall;

  /// No description provided for @desktopCallNoMediaBoth.
  ///
  /// In en, this message translates to:
  /// **'The server gave no media channel: this call will have neither sound nor video'**
  String get desktopCallNoMediaBoth;

  /// No description provided for @desktopCallDiscussion.
  ///
  /// In en, this message translates to:
  /// **'Discussion'**
  String get desktopCallDiscussion;

  /// No description provided for @desktopCallDiscussionOf.
  ///
  /// In en, this message translates to:
  /// **'Discussion · {title}'**
  String desktopCallDiscussionOf(Object title);

  /// No description provided for @desktopCallEncrypted.
  ///
  /// In en, this message translates to:
  /// **'The call is end-to-end encrypted'**
  String get desktopCallEncrypted;

  /// No description provided for @desktopRoomCallTransportEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Encrypted in transit to our media server — not end-to-end yet'**
  String get desktopRoomCallTransportEncrypted;

  /// No description provided for @desktopCallDurationOnAir.
  ///
  /// In en, this message translates to:
  /// **'{duration} · {count} on air'**
  String desktopCallDurationOnAir(Object duration, Object count);

  /// No description provided for @desktopCallExitFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Leave full screen'**
  String get desktopCallExitFullScreen;

  /// No description provided for @desktopCallFullScreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get desktopCallFullScreen;

  /// No description provided for @desktopCallDemoRoom.
  ///
  /// In en, this message translates to:
  /// **'Demonstration room'**
  String get desktopCallDemoRoom;

  /// No description provided for @desktopCallNoCallYet.
  ///
  /// In en, this message translates to:
  /// **'No call yet'**
  String get desktopCallNoCallYet;

  /// No description provided for @desktopCallDemoExplain.
  ///
  /// In en, this message translates to:
  /// **'It lives only on this computer and does not exist on the server, so no call can be started in it. In a real room the button works.'**
  String get desktopCallDemoExplain;

  /// No description provided for @desktopCallStartHint.
  ///
  /// In en, this message translates to:
  /// **'Start — everyone else will see the invitation in the room'**
  String get desktopCallStartHint;

  /// No description provided for @desktopCallVoiceOnly.
  ///
  /// In en, this message translates to:
  /// **'Voice only'**
  String get desktopCallVoiceOnly;

  /// No description provided for @desktopCallWithCamera.
  ///
  /// In en, this message translates to:
  /// **'With camera'**
  String get desktopCallWithCamera;

  /// No description provided for @desktopCallConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get desktopCallConnecting;

  /// No description provided for @desktopCallOngoing.
  ///
  /// In en, this message translates to:
  /// **'A discussion is under way'**
  String get desktopCallOngoing;

  /// No description provided for @desktopCallOnAir.
  ///
  /// In en, this message translates to:
  /// **'{count} on air'**
  String desktopCallOnAir(Object count);

  /// No description provided for @desktopCallJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get desktopCallJoin;

  /// No description provided for @desktopCallFullScreenShort.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get desktopCallFullScreenShort;

  /// No description provided for @desktopCallReconnecting.
  ///
  /// In en, this message translates to:
  /// **'reconnecting'**
  String get desktopCallReconnecting;

  /// No description provided for @desktopCallCannotHear.
  ///
  /// In en, this message translates to:
  /// **'cannot hear'**
  String get desktopCallCannotHear;

  /// No description provided for @desktopCallSharingShort.
  ///
  /// In en, this message translates to:
  /// **'is sharing the screen'**
  String get desktopCallSharingShort;

  /// No description provided for @desktopCallCameraOn.
  ///
  /// In en, this message translates to:
  /// **'camera is on'**
  String get desktopCallCameraOn;

  /// No description provided for @desktopCallPickDevice.
  ///
  /// In en, this message translates to:
  /// **'Choose a device'**
  String get desktopCallPickDevice;

  /// No description provided for @desktopCallPreparingLink.
  ///
  /// In en, this message translates to:
  /// **'Preparing the link…'**
  String get desktopCallPreparingLink;

  /// No description provided for @desktopCallInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get desktopCallInvite;

  /// No description provided for @desktopCallFps.
  ///
  /// In en, this message translates to:
  /// **'{fps} fps'**
  String desktopCallFps(Object fps);

  /// No description provided for @desktopSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get desktopSettingsTitle;

  /// No description provided for @desktopSettingsGroupApp.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get desktopSettingsGroupApp;

  /// No description provided for @desktopSettingsGroupPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and security'**
  String get desktopSettingsGroupPrivacy;

  /// No description provided for @desktopSettingsGroupAccount.
  ///
  /// In en, this message translates to:
  /// **'Account and data'**
  String get desktopSettingsGroupAccount;

  /// No description provided for @desktopSettingsGeneralLabel.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get desktopSettingsGeneralLabel;

  /// No description provided for @desktopSettingsGeneralSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Language, how the app behaves'**
  String get desktopSettingsGeneralSubtitle;

  /// No description provided for @desktopSettingsGeneralKeywords.
  ///
  /// In en, this message translates to:
  /// **'language, locale, enter, sending, input'**
  String get desktopSettingsGeneralKeywords;

  /// No description provided for @desktopSettingsAppearanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get desktopSettingsAppearanceLabel;

  /// No description provided for @desktopSettingsAppearanceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, accent, chat wallpaper'**
  String get desktopSettingsAppearanceSubtitle;

  /// No description provided for @desktopSettingsAppearanceKeywords.
  ///
  /// In en, this message translates to:
  /// **'theme, accent, wallpaper, background, bubbles, colour, dark, ticks, animation'**
  String get desktopSettingsAppearanceKeywords;

  /// No description provided for @desktopSettingsShortcutsLabel.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get desktopSettingsShortcutsLabel;

  /// No description provided for @desktopSettingsShortcutsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What to press to go faster'**
  String get desktopSettingsShortcutsSubtitle;

  /// No description provided for @desktopSettingsShortcutsKeywords.
  ///
  /// In en, this message translates to:
  /// **'keys, shortcuts, fast, cmd, ctrl'**
  String get desktopSettingsShortcutsKeywords;

  /// No description provided for @desktopSettingsPowerLabel.
  ///
  /// In en, this message translates to:
  /// **'Power use'**
  String get desktopSettingsPowerLabel;

  /// No description provided for @desktopSettingsPowerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What drains the battery'**
  String get desktopSettingsPowerSubtitle;

  /// No description provided for @desktopSettingsPowerKeywords.
  ///
  /// In en, this message translates to:
  /// **'battery, animation, frames, glass, panels, performance, heat'**
  String get desktopSettingsPowerKeywords;

  /// No description provided for @desktopSettingsNotificationsLabel.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get desktopSettingsNotificationsLabel;

  /// No description provided for @desktopSettingsNotificationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sounds, previews, quiet'**
  String get desktopSettingsNotificationsSubtitle;

  /// No description provided for @desktopSettingsNotificationsKeywords.
  ///
  /// In en, this message translates to:
  /// **'sound, preview, quiet, do not disturb, banner, text'**
  String get desktopSettingsNotificationsKeywords;

  /// No description provided for @desktopSettingsCallsLabel.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get desktopSettingsCallsLabel;

  /// No description provided for @desktopSettingsCallsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Receiving calls and screen sharing'**
  String get desktopSettingsCallsSubtitle;

  /// No description provided for @desktopSettingsCallsKeywords.
  ///
  /// In en, this message translates to:
  /// **'calls, incoming, screen sharing, screen, video, audio'**
  String get desktopSettingsCallsKeywords;

  /// No description provided for @desktopSettingsMediaLabel.
  ///
  /// In en, this message translates to:
  /// **'Sound and video'**
  String get desktopSettingsMediaLabel;

  /// No description provided for @desktopSettingsMediaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Camera and microphone for calls'**
  String get desktopSettingsMediaSubtitle;

  /// No description provided for @desktopSettingsMediaKeywords.
  ///
  /// In en, this message translates to:
  /// **'camera, microphone, device, webcam, headset, headphones, sound, video'**
  String get desktopSettingsMediaKeywords;

  /// No description provided for @desktopSettingsPrivacyLabel.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get desktopSettingsPrivacyLabel;

  /// No description provided for @desktopSettingsPrivacySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who sees what about you'**
  String get desktopSettingsPrivacySubtitle;

  /// No description provided for @desktopSettingsPrivacyKeywords.
  ///
  /// In en, this message translates to:
  /// **'who sees, last seen, photo, calls, messages, forwarding, nickname, search, strangers, delete account'**
  String get desktopSettingsPrivacyKeywords;

  /// No description provided for @desktopSettingsSecurityLabel.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get desktopSettingsSecurityLabel;

  /// No description provided for @desktopSettingsSecuritySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Encryption and verified devices'**
  String get desktopSettingsSecuritySubtitle;

  /// No description provided for @desktopSettingsSecurityKeywords.
  ///
  /// In en, this message translates to:
  /// **'encryption, e2ee, verified, unverified, lock, password, touch id, verification'**
  String get desktopSettingsSecurityKeywords;

  /// No description provided for @desktopSettingsBackupLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get desktopSettingsBackupLabel;

  /// No description provided for @desktopSettingsBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What will save your conversation history'**
  String get desktopSettingsBackupSubtitle;

  /// No description provided for @desktopSettingsBackupKeywords.
  ///
  /// In en, this message translates to:
  /// **'backup, copy, restore, safe backup, backup password, media'**
  String get desktopSettingsBackupKeywords;

  /// No description provided for @desktopSettingsBlockedLabel.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get desktopSettingsBlockedLabel;

  /// No description provided for @desktopSettingsBlockedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Who is shut out from you'**
  String get desktopSettingsBlockedSubtitle;

  /// No description provided for @desktopSettingsBlockedKeywords.
  ///
  /// In en, this message translates to:
  /// **'block, blocked, unblock, blacklist, spam'**
  String get desktopSettingsBlockedKeywords;

  /// No description provided for @desktopSettingsDevicesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sessions and devices'**
  String get desktopSettingsDevicesLabel;

  /// No description provided for @desktopSettingsDevicesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Active sessions'**
  String get desktopSettingsDevicesSubtitle;

  /// No description provided for @desktopSettingsDevicesKeywords.
  ///
  /// In en, this message translates to:
  /// **'devices, sessions, qr, linking, sign out, backup'**
  String get desktopSettingsDevicesKeywords;

  /// No description provided for @desktopSettingsAccountLabel.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get desktopSettingsAccountLabel;

  /// No description provided for @desktopSettingsAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Profile and signing out'**
  String get desktopSettingsAccountSubtitle;

  /// No description provided for @desktopSettingsAccountKeywords.
  ///
  /// In en, this message translates to:
  /// **'name, about, id, sign out, reset'**
  String get desktopSettingsAccountKeywords;

  /// No description provided for @desktopSettingsStorageLabel.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get desktopSettingsStorageLabel;

  /// No description provided for @desktopSettingsStorageSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cache, downloads'**
  String get desktopSettingsStorageSubtitle;

  /// No description provided for @desktopSettingsStorageKeywords.
  ///
  /// In en, this message translates to:
  /// **'cache, space, clear, media, downloads'**
  String get desktopSettingsStorageKeywords;

  /// No description provided for @desktopSettingsSupportLabel.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get desktopSettingsSupportLabel;

  /// No description provided for @desktopSettingsSupportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'An encrypted conversation with us'**
  String get desktopSettingsSupportSubtitle;

  /// No description provided for @desktopSettingsSupportKeywords.
  ///
  /// In en, this message translates to:
  /// **'support, help, problem, bug, write'**
  String get desktopSettingsSupportKeywords;

  /// No description provided for @desktopSettingsAboutLabel.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get desktopSettingsAboutLabel;

  /// No description provided for @desktopSettingsAboutKeywords.
  ///
  /// In en, this message translates to:
  /// **'version, build, licences, website'**
  String get desktopSettingsAboutKeywords;

  /// No description provided for @desktopSettingsDangerLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete the account'**
  String get desktopSettingsDangerLabel;

  /// No description provided for @desktopSettingsEndCallFirst.
  ///
  /// In en, this message translates to:
  /// **'End the active call first.'**
  String get desktopSettingsEndCallFirst;

  /// No description provided for @desktopSettingsSignOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out of the account on this computer?'**
  String get desktopSettingsSignOutTitle;

  /// No description provided for @desktopSettingsSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'The conversations, keys and cache will be removed from this computer. The account and the history on the phone are untouched — the desktop can be linked again with a QR code.'**
  String get desktopSettingsSignOutBody;

  /// No description provided for @desktopSettingsSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get desktopSettingsSignOut;

  /// No description provided for @desktopSettingsSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not sign out: {error}'**
  String desktopSettingsSignOutFailed(Object error);

  /// No description provided for @desktopSettingsActive.
  ///
  /// In en, this message translates to:
  /// **'active'**
  String get desktopSettingsActive;

  /// No description provided for @desktopGeneralSystemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get desktopGeneralSystemLanguage;

  /// No description provided for @desktopGeneralInterfaceLanguage.
  ///
  /// In en, this message translates to:
  /// **'Interface language'**
  String get desktopGeneralInterfaceLanguage;

  /// No description provided for @desktopGeneralAppliesAtOnce.
  ///
  /// In en, this message translates to:
  /// **'Applies straight away'**
  String get desktopGeneralAppliesAtOnce;

  /// No description provided for @desktopGeneralBehaviour.
  ///
  /// In en, this message translates to:
  /// **'Behaviour'**
  String get desktopGeneralBehaviour;

  /// No description provided for @desktopGeneralEnterSends.
  ///
  /// In en, this message translates to:
  /// **'Enter sends the message'**
  String get desktopGeneralEnterSends;

  /// No description provided for @desktopGeneralShiftEnterNewline.
  ///
  /// In en, this message translates to:
  /// **'Shift+Enter starts a new line'**
  String get desktopGeneralShiftEnterNewline;

  /// No description provided for @desktopGeneralEnterNewline.
  ///
  /// In en, this message translates to:
  /// **'Enter starts a new line, Shift+Enter sends'**
  String get desktopGeneralEnterNewline;

  /// No description provided for @desktopGeneralHoverMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu when hovering over a message'**
  String get desktopGeneralHoverMenu;

  /// No description provided for @desktopGeneralHoverMenuOn.
  ///
  /// In en, this message translates to:
  /// **'Reactions and actions appear above the message'**
  String get desktopGeneralHoverMenuOn;

  /// No description provided for @desktopGeneralHoverMenuOff.
  ///
  /// In en, this message translates to:
  /// **'Actions are on the right mouse button'**
  String get desktopGeneralHoverMenuOff;

  /// No description provided for @desktopGeneralLinkPreviews.
  ///
  /// In en, this message translates to:
  /// **'Link previews'**
  String get desktopGeneralLinkPreviews;

  /// No description provided for @desktopGeneralLinkPreviewsOn.
  ///
  /// In en, this message translates to:
  /// **'The link card is sent together with the message'**
  String get desktopGeneralLinkPreviewsOn;

  /// No description provided for @desktopGeneralLinkPreviewsOff.
  ///
  /// In en, this message translates to:
  /// **'Links are sent without a card and no page is opened'**
  String get desktopGeneralLinkPreviewsOff;

  /// No description provided for @desktopGeneralDoubleClickReply.
  ///
  /// In en, this message translates to:
  /// **'Double-click to reply'**
  String get desktopGeneralDoubleClickReply;

  /// No description provided for @desktopGeneralDoubleClickReplyHint.
  ///
  /// In en, this message translates to:
  /// **'Double-click a message to reply to it. On text, it selects a word'**
  String get desktopGeneralDoubleClickReplyHint;

  /// No description provided for @desktopPowerAnimations.
  ///
  /// In en, this message translates to:
  /// **'Animations'**
  String get desktopPowerAnimations;

  /// No description provided for @desktopPowerAnimationsHint.
  ///
  /// In en, this message translates to:
  /// **'Everything is on by default. Switch off from the top down if the laptop gets hot or the battery drains.'**
  String get desktopPowerAnimationsHint;

  /// No description provided for @desktopPowerFramesTitle.
  ///
  /// In en, this message translates to:
  /// **'Animated frames and statuses'**
  String get desktopPowerFramesTitle;

  /// No description provided for @desktopPowerFramesHint.
  ///
  /// In en, this message translates to:
  /// **'Live avatar frames and emoji statuses on other people. The most expensive of the three — switch this off first.'**
  String get desktopPowerFramesHint;

  /// No description provided for @desktopPowerGlassBubbles.
  ///
  /// In en, this message translates to:
  /// **'Glass bubbles'**
  String get desktopPowerGlassBubbles;

  /// No description provided for @desktopPowerGlassBubblesHint.
  ///
  /// In en, this message translates to:
  /// **'Blur behind incoming messages'**
  String get desktopPowerGlassBubblesHint;

  /// No description provided for @desktopPowerMattePanels.
  ///
  /// In en, this message translates to:
  /// **'Matte panels'**
  String get desktopPowerMattePanels;

  /// No description provided for @desktopPowerMattePanelsHint.
  ///
  /// In en, this message translates to:
  /// **'Blur on panels and popups'**
  String get desktopPowerMattePanelsHint;

  /// No description provided for @desktopPowerNotAffectedTitle.
  ///
  /// In en, this message translates to:
  /// **'What this does not affect'**
  String get desktopPowerNotAffectedTitle;

  /// No description provided for @desktopPowerNotAffectedHint.
  ///
  /// In en, this message translates to:
  /// **'Message delivery, encryption and notifications work the same whatever you choose. These settings only affect drawing.'**
  String get desktopPowerNotAffectedHint;

  /// No description provided for @desktopNotifHidden.
  ///
  /// In en, this message translates to:
  /// **'Hidden'**
  String get desktopNotifHidden;

  /// No description provided for @desktopNotifSenderOnly.
  ///
  /// In en, this message translates to:
  /// **'Sender only'**
  String get desktopNotifSenderOnly;

  /// No description provided for @desktopNotifSenderAndText.
  ///
  /// In en, this message translates to:
  /// **'Sender and text'**
  String get desktopNotifSenderAndText;

  /// No description provided for @desktopNotifUnavailableHere.
  ///
  /// In en, this message translates to:
  /// **'Not available on this platform.'**
  String get desktopNotifUnavailableHere;

  /// No description provided for @desktopNotifShowPreview.
  ///
  /// In en, this message translates to:
  /// **'Show a preview of the message'**
  String get desktopNotifShowPreview;

  /// No description provided for @desktopNotifInSystem.
  ///
  /// In en, this message translates to:
  /// **'In notifications and pop-ups'**
  String get desktopNotifInSystem;

  /// No description provided for @desktopNotifDirectChats.
  ///
  /// In en, this message translates to:
  /// **'One-to-one chats'**
  String get desktopNotifDirectChats;

  /// No description provided for @desktopNotifDirectChatsHint.
  ///
  /// In en, this message translates to:
  /// **'Notifications about one-to-one messages'**
  String get desktopNotifDirectChatsHint;

  /// No description provided for @desktopNotifRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get desktopNotifRooms;

  /// No description provided for @desktopNotifRoomsHint.
  ///
  /// In en, this message translates to:
  /// **'Notifications about messages in rooms'**
  String get desktopNotifRoomsHint;

  /// No description provided for @desktopNotifSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get desktopNotifSound;

  /// No description provided for @desktopNotifWhileFocused.
  ///
  /// In en, this message translates to:
  /// **'While the window is open'**
  String get desktopNotifWhileFocused;

  /// No description provided for @desktopNotifWhileFocusedHint.
  ///
  /// In en, this message translates to:
  /// **'Notify about messages in other chats too. Never about the open chat'**
  String get desktopNotifWhileFocusedHint;

  /// No description provided for @desktopNotifOwnWindows.
  ///
  /// In en, this message translates to:
  /// **'Notifications like in Telegram'**
  String get desktopNotifOwnWindows;

  /// No description provided for @desktopNotifOwnWindowsHint.
  ///
  /// In en, this message translates to:
  /// **'Own pop-ups in the corner of the screen: they don\'t take focus and wait while the mouse is over them. Off — Windows system notifications.'**
  String get desktopNotifOwnWindowsHint;

  /// No description provided for @desktopNotifDnd.
  ///
  /// In en, this message translates to:
  /// **'Do not disturb'**
  String get desktopNotifDnd;

  /// No description provided for @desktopNotifDndHint.
  ///
  /// In en, this message translates to:
  /// **'Switch off every notification'**
  String get desktopNotifDndHint;

  /// No description provided for @desktopWallpaperNavy.
  ///
  /// In en, this message translates to:
  /// **'Midnight blue'**
  String get desktopWallpaperNavy;

  /// No description provided for @desktopWallpaperGraphite.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get desktopWallpaperGraphite;

  /// No description provided for @desktopWallpaperTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get desktopWallpaperTeal;

  /// No description provided for @desktopWallpaperPlum.
  ///
  /// In en, this message translates to:
  /// **'Plum'**
  String get desktopWallpaperPlum;

  /// No description provided for @desktopWallpaperWine.
  ///
  /// In en, this message translates to:
  /// **'Wine'**
  String get desktopWallpaperWine;

  /// No description provided for @desktopWallpaperMint.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get desktopWallpaperMint;

  /// No description provided for @desktopWallpaperLavender.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get desktopWallpaperLavender;

  /// No description provided for @desktopWallpaperSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get desktopWallpaperSunset;

  /// No description provided for @desktopWallpaperPeach.
  ///
  /// In en, this message translates to:
  /// **'Peach'**
  String get desktopWallpaperPeach;

  /// No description provided for @desktopWallpaperSky.
  ///
  /// In en, this message translates to:
  /// **'Sky'**
  String get desktopWallpaperSky;

  /// No description provided for @desktopWallpaperMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get desktopWallpaperMidnight;

  /// No description provided for @desktopAppearanceHint.
  ///
  /// In en, this message translates to:
  /// **'The scheme of this window. The phone has its own — this setting does not travel anywhere.'**
  String get desktopAppearanceHint;

  /// No description provided for @desktopAppearanceScheme.
  ///
  /// In en, this message translates to:
  /// **'Scheme'**
  String get desktopAppearanceScheme;

  /// No description provided for @desktopAppearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get desktopAppearanceDark;

  /// No description provided for @desktopAppearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get desktopAppearanceLight;

  /// No description provided for @desktopAppearanceAccent.
  ///
  /// In en, this message translates to:
  /// **'Interface accent'**
  String get desktopAppearanceAccent;

  /// No description provided for @desktopAppearanceAccentHint.
  ///
  /// In en, this message translates to:
  /// **'Buttons, your own bubbles and selections across the application.'**
  String get desktopAppearanceAccentHint;

  /// No description provided for @desktopAppearanceWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Chat wallpaper'**
  String get desktopAppearanceWallpaper;

  /// No description provided for @desktopAppearanceWallPulse.
  ///
  /// In en, this message translates to:
  /// **'The wallpaper carries the message'**
  String get desktopAppearanceWallPulse;

  /// No description provided for @desktopAppearanceWallPulseHint.
  ///
  /// In en, this message translates to:
  /// **'A wave of light runs along the pattern: upwards when you send, downwards when you receive.'**
  String get desktopAppearanceWallPulseHint;

  /// No description provided for @desktopAppearanceBubbleStyle.
  ///
  /// In en, this message translates to:
  /// **'Message bubble style'**
  String get desktopAppearanceBubbleStyle;

  /// No description provided for @desktopAppearanceBubbleStyleHint.
  ///
  /// In en, this message translates to:
  /// **'The colour of your outgoing messages in every chat.'**
  String get desktopAppearanceBubbleStyleHint;

  /// No description provided for @desktopAppearanceSenderColour.
  ///
  /// In en, this message translates to:
  /// **'Sender name colour'**
  String get desktopAppearanceSenderColour;

  /// No description provided for @desktopAppearanceSenderColourHint.
  ///
  /// In en, this message translates to:
  /// **'The colour of the other person’s nickname in group chats.'**
  String get desktopAppearanceSenderColourHint;

  /// No description provided for @desktopAppearanceIndicatorColour.
  ///
  /// In en, this message translates to:
  /// **'Indicator colour'**
  String get desktopAppearanceIndicatorColour;

  /// No description provided for @desktopAppearanceTabTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme & text'**
  String get desktopAppearanceTabTheme;

  /// No description provided for @desktopAppearanceTabWallpaper.
  ///
  /// In en, this message translates to:
  /// **'Chat background'**
  String get desktopAppearanceTabWallpaper;

  /// No description provided for @desktopAppearanceTabMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get desktopAppearanceTabMessages;

  /// No description provided for @desktopAppearanceReset.
  ///
  /// In en, this message translates to:
  /// **'Defaults'**
  String get desktopAppearanceReset;

  /// No description provided for @desktopAppearanceResetDone.
  ///
  /// In en, this message translates to:
  /// **'Appearance is back to defaults'**
  String get desktopAppearanceResetDone;

  /// No description provided for @desktopAppearanceResetUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get desktopAppearanceResetUndo;

  /// No description provided for @desktopAppearanceAutosave.
  ///
  /// In en, this message translates to:
  /// **'Saved automatically'**
  String get desktopAppearanceAutosave;

  /// No description provided for @desktopAppearancePremiumOnly.
  ///
  /// In en, this message translates to:
  /// **'This is part of Premium — the subscription is managed in the phone app'**
  String get desktopAppearancePremiumOnly;

  /// No description provided for @desktopAppearancePresets.
  ///
  /// In en, this message translates to:
  /// **'Ready-made sets'**
  String get desktopAppearancePresets;

  /// No description provided for @desktopAppearancePresetsHint.
  ///
  /// In en, this message translates to:
  /// **'Accent, wallpaper, bubbles and indicators in one click'**
  String get desktopAppearancePresetsHint;

  /// No description provided for @desktopAppearancePresetClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get desktopAppearancePresetClassic;

  /// No description provided for @desktopAppearancePresetOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get desktopAppearancePresetOcean;

  /// No description provided for @desktopAppearancePresetSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get desktopAppearancePresetSunset;

  /// No description provided for @desktopAppearancePresetForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get desktopAppearancePresetForest;

  /// No description provided for @desktopAppearancePresetNight.
  ///
  /// In en, this message translates to:
  /// **'Night'**
  String get desktopAppearancePresetNight;

  /// No description provided for @desktopAppearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get desktopAppearanceSystem;

  /// No description provided for @desktopAppearanceDensity.
  ///
  /// In en, this message translates to:
  /// **'Message density'**
  String get desktopAppearanceDensity;

  /// No description provided for @desktopAppearanceDensityCozy.
  ///
  /// In en, this message translates to:
  /// **'Cozy'**
  String get desktopAppearanceDensityCozy;

  /// No description provided for @desktopAppearanceDensityCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get desktopAppearanceDensityCompact;

  /// No description provided for @desktopAppearanceWallpaperAllChats.
  ///
  /// In en, this message translates to:
  /// **'Background for all chats. Live ones shimmer softly'**
  String get desktopAppearanceWallpaperAllChats;

  /// No description provided for @desktopAppearanceStatic.
  ///
  /// In en, this message translates to:
  /// **'Static'**
  String get desktopAppearanceStatic;

  /// No description provided for @desktopAppearanceLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get desktopAppearanceLive;

  /// No description provided for @desktopAppearanceLiveBadge.
  ///
  /// In en, this message translates to:
  /// **'LIVE'**
  String get desktopAppearanceLiveBadge;

  /// No description provided for @desktopAppearanceDim.
  ///
  /// In en, this message translates to:
  /// **'Dimming'**
  String get desktopAppearanceDim;

  /// No description provided for @desktopAppearanceAnimPattern.
  ///
  /// In en, this message translates to:
  /// **'Pattern animation'**
  String get desktopAppearanceAnimPattern;

  /// No description provided for @desktopAppearanceLiveOnlyBadge.
  ///
  /// In en, this message translates to:
  /// **'live wallpaper only'**
  String get desktopAppearanceLiveOnlyBadge;

  /// No description provided for @desktopWallAnimShortContinuous.
  ///
  /// In en, this message translates to:
  /// **'Always'**
  String get desktopWallAnimShortContinuous;

  /// No description provided for @desktopWallAnimShortOnEnter.
  ///
  /// In en, this message translates to:
  /// **'On open'**
  String get desktopWallAnimShortOnEnter;

  /// No description provided for @desktopWallAnimShortTap.
  ///
  /// In en, this message translates to:
  /// **'On click'**
  String get desktopWallAnimShortTap;

  /// No description provided for @desktopWallAnimShortOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get desktopWallAnimShortOff;

  /// No description provided for @desktopAppearanceGoLive.
  ///
  /// In en, this message translates to:
  /// **'Choose {link} to set up the animation.'**
  String desktopAppearanceGoLive(Object link);

  /// No description provided for @desktopAppearanceGoLiveLink.
  ///
  /// In en, this message translates to:
  /// **'live wallpaper'**
  String get desktopAppearanceGoLiveLink;

  /// No description provided for @desktopAppearanceShape.
  ///
  /// In en, this message translates to:
  /// **'Shape'**
  String get desktopAppearanceShape;

  /// No description provided for @desktopAppearanceShapeSharp.
  ///
  /// In en, this message translates to:
  /// **'Sharp'**
  String get desktopAppearanceShapeSharp;

  /// No description provided for @desktopAppearanceShapeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get desktopAppearanceShapeMedium;

  /// No description provided for @desktopAppearanceShapeRound.
  ///
  /// In en, this message translates to:
  /// **'Round'**
  String get desktopAppearanceShapeRound;

  /// No description provided for @desktopAppearanceNamesMulti.
  ///
  /// In en, this message translates to:
  /// **'Multicolor'**
  String get desktopAppearanceNamesMulti;

  /// No description provided for @desktopAppearanceIndicatorHint.
  ///
  /// In en, this message translates to:
  /// **'Read ticks in the chat list, links and text selection'**
  String get desktopAppearanceIndicatorHint;

  /// No description provided for @desktopAppearanceSummaryPrefix.
  ///
  /// In en, this message translates to:
  /// **'Now:'**
  String get desktopAppearanceSummaryPrefix;

  /// No description provided for @desktopAppearanceSummaryDark.
  ///
  /// In en, this message translates to:
  /// **'dark scheme'**
  String get desktopAppearanceSummaryDark;

  /// No description provided for @desktopAppearanceSummaryLight.
  ///
  /// In en, this message translates to:
  /// **'light scheme'**
  String get desktopAppearanceSummaryLight;

  /// No description provided for @desktopAppearanceSummarySystem.
  ///
  /// In en, this message translates to:
  /// **'system scheme'**
  String get desktopAppearanceSummarySystem;

  /// No description provided for @desktopAppearanceSummaryBubbles.
  ///
  /// In en, this message translates to:
  /// **'bubbles “{name}”'**
  String desktopAppearanceSummaryBubbles(Object name);

  /// No description provided for @desktopAppearanceSummaryText.
  ///
  /// In en, this message translates to:
  /// **'text {size}'**
  String desktopAppearanceSummaryText(Object size);

  /// No description provided for @desktopAppearancePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get desktopAppearancePreview;

  /// No description provided for @desktopAppearancePreviewReplay.
  ///
  /// In en, this message translates to:
  /// **'Reopen'**
  String get desktopAppearancePreviewReplay;

  /// No description provided for @desktopAppearancePreviewReplayHint.
  ///
  /// In en, this message translates to:
  /// **'Reopen the chat to see the animation'**
  String get desktopAppearancePreviewReplayHint;

  /// No description provided for @desktopAppearancePreviewIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get desktopAppearancePreviewIncoming;

  /// No description provided for @desktopAppearancePreviewIncomingHint.
  ///
  /// In en, this message translates to:
  /// **'Receive a message'**
  String get desktopAppearancePreviewIncomingHint;

  /// No description provided for @desktopAppearancePreviewChat.
  ///
  /// In en, this message translates to:
  /// **'Design team'**
  String get desktopAppearancePreviewChat;

  /// No description provided for @desktopAppearancePreviewMembers.
  ///
  /// In en, this message translates to:
  /// **'5 members, 3 online'**
  String get desktopAppearancePreviewMembers;

  /// No description provided for @desktopAppearancePreviewTyping.
  ///
  /// In en, this message translates to:
  /// **'{name} is typing…'**
  String desktopAppearancePreviewTyping(Object name);

  /// No description provided for @desktopAppearancePreviewAnna.
  ///
  /// In en, this message translates to:
  /// **'Anna'**
  String get desktopAppearancePreviewAnna;

  /// No description provided for @desktopAppearancePreviewMax.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get desktopAppearancePreviewMax;

  /// No description provided for @desktopAppearancePreviewLiza.
  ///
  /// In en, this message translates to:
  /// **'Lisa'**
  String get desktopAppearancePreviewLiza;

  /// No description provided for @desktopAppearancePreviewMsg1.
  ///
  /// In en, this message translates to:
  /// **'Updated the wallpaper in our chat — take a look'**
  String get desktopAppearancePreviewMsg1;

  /// No description provided for @desktopAppearancePreviewMsg2.
  ///
  /// In en, this message translates to:
  /// **'The live ones are great. Especially the wave when you write'**
  String get desktopAppearancePreviewMsg2;

  /// No description provided for @desktopAppearancePreviewMsg3.
  ///
  /// In en, this message translates to:
  /// **'I’ll try setting the same ones'**
  String get desktopAppearancePreviewMsg3;

  /// No description provided for @desktopAppearancePreviewMsg4.
  ///
  /// In en, this message translates to:
  /// **'Can the text size be changed too?'**
  String get desktopAppearancePreviewMsg4;

  /// No description provided for @desktopAppearancePreviewMsg5.
  ///
  /// In en, this message translates to:
  /// **'Yes, in Appearance. More at www.secretlyapp.com'**
  String get desktopAppearancePreviewMsg5;

  /// No description provided for @desktopAppearancePreviewOwnDefault.
  ///
  /// In en, this message translates to:
  /// **'Checking how the new settings look'**
  String get desktopAppearancePreviewOwnDefault;

  /// No description provided for @desktopAppearancePreviewReply1.
  ///
  /// In en, this message translates to:
  /// **'Looks great!'**
  String get desktopAppearancePreviewReply1;

  /// No description provided for @desktopAppearancePreviewReply2.
  ///
  /// In en, this message translates to:
  /// **'Oh, that’s much better'**
  String get desktopAppearancePreviewReply2;

  /// No description provided for @desktopAppearancePreviewReply3.
  ///
  /// In en, this message translates to:
  /// **'Tell me later which wallpaper you picked'**
  String get desktopAppearancePreviewReply3;

  /// No description provided for @desktopAppearancePreviewReply4.
  ///
  /// In en, this message translates to:
  /// **'That bubble color suits you'**
  String get desktopAppearancePreviewReply4;

  /// No description provided for @desktopAppearancePreviewReply5.
  ///
  /// In en, this message translates to:
  /// **'I’m setting the same ones'**
  String get desktopAppearancePreviewReply5;

  /// No description provided for @desktopBackupEvery6h.
  ///
  /// In en, this message translates to:
  /// **'Every 6 hours'**
  String get desktopBackupEvery6h;

  /// No description provided for @desktopBackupEvery12h.
  ///
  /// In en, this message translates to:
  /// **'Every 12 hours'**
  String get desktopBackupEvery12h;

  /// No description provided for @desktopBackupDaily.
  ///
  /// In en, this message translates to:
  /// **'Once a day'**
  String get desktopBackupDaily;

  /// No description provided for @desktopBackupWeekly.
  ///
  /// In en, this message translates to:
  /// **'Once a week'**
  String get desktopBackupWeekly;

  /// No description provided for @desktopBackupOffWarning.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup is off — there will be nothing to restore the history from'**
  String get desktopBackupOffWarning;

  /// No description provided for @desktopBackupNeverRan.
  ///
  /// In en, this message translates to:
  /// **'On, but it has never run yet'**
  String get desktopBackupNeverRan;

  /// No description provided for @desktopBackupLastFailedWith.
  ///
  /// In en, this message translates to:
  /// **'The last backup failed: {error}'**
  String desktopBackupLastFailedWith(Object error);

  /// No description provided for @desktopBackupLastFailed.
  ///
  /// In en, this message translates to:
  /// **'The last backup failed'**
  String get desktopBackupLastFailed;

  /// No description provided for @desktopBackupStale.
  ///
  /// In en, this message translates to:
  /// **'The backup has not been updated for a while'**
  String get desktopBackupStale;

  /// No description provided for @desktopBackupFresh.
  ///
  /// In en, this message translates to:
  /// **'The backup is up to date'**
  String get desktopBackupFresh;

  /// No description provided for @desktopBackupState.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get desktopBackupState;

  /// No description provided for @desktopBackupAutomatic.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup'**
  String get desktopBackupAutomatic;

  /// No description provided for @desktopBackupAutomaticHint.
  ///
  /// In en, this message translates to:
  /// **'The backup is encrypted with your password. Without it neither we nor anyone else can restore it — so the password has to be remembered.'**
  String get desktopBackupAutomaticHint;

  /// No description provided for @desktopBackupCreateAuto.
  ///
  /// In en, this message translates to:
  /// **'Create automatically'**
  String get desktopBackupCreateAuto;

  /// No description provided for @desktopBackupUploadServer.
  ///
  /// In en, this message translates to:
  /// **'Upload to the server'**
  String get desktopBackupUploadServer;

  /// No description provided for @desktopBackupUploadServerHint.
  ///
  /// In en, this message translates to:
  /// **'Available from any device'**
  String get desktopBackupUploadServerHint;

  /// No description provided for @desktopBackupKeepLocal.
  ///
  /// In en, this message translates to:
  /// **'Keep on this computer'**
  String get desktopBackupKeepLocal;

  /// No description provided for @desktopBackupKeepLocalHint.
  ///
  /// In en, this message translates to:
  /// **'Does not depend on the network'**
  String get desktopBackupKeepLocalHint;

  /// No description provided for @desktopBackupIncludeMedia.
  ///
  /// In en, this message translates to:
  /// **'Include media'**
  String get desktopBackupIncludeMedia;

  /// No description provided for @desktopBackupIncludeMediaHint.
  ///
  /// In en, this message translates to:
  /// **'The backup will get noticeably bigger'**
  String get desktopBackupIncludeMediaHint;

  /// No description provided for @desktopBackupFrequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get desktopBackupFrequency;

  /// No description provided for @desktopBackupNowhereTitle.
  ///
  /// In en, this message translates to:
  /// **'The backup is saved nowhere'**
  String get desktopBackupNowhereTitle;

  /// No description provided for @desktopBackupNowhereHint.
  ///
  /// In en, this message translates to:
  /// **'Automatic backup is on but both destinations are off, which means no backup is made. Switch on the server or this computer.'**
  String get desktopBackupNowhereHint;

  /// No description provided for @desktopBackupRecoveryKey.
  ///
  /// In en, this message translates to:
  /// **'Recovery kit'**
  String get desktopBackupRecoveryKey;

  /// No description provided for @desktopBackupCreateRecoveryKey.
  ///
  /// In en, this message translates to:
  /// **'Create a recovery kit'**
  String get desktopBackupCreateRecoveryKey;

  /// No description provided for @desktopBackupRecoveryKeyHint.
  ///
  /// In en, this message translates to:
  /// **'You will need it if no device with Secretly is left. Keep it separately from the password.'**
  String get desktopBackupRecoveryKeyHint;

  /// No description provided for @desktopBackupKeyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the key: {error}'**
  String desktopBackupKeyFailed(Object error);

  /// No description provided for @desktopBackupKeyPassword.
  ///
  /// In en, this message translates to:
  /// **'Password for the recovery kit'**
  String get desktopBackupKeyPassword;

  /// No description provided for @desktopBackupPasswordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get desktopBackupPasswordsDiffer;

  /// No description provided for @desktopBackupKeyPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'This password encrypts the kit itself. It does not replace the application password and is stored nowhere — it cannot be recovered.'**
  String get desktopBackupKeyPasswordHint;

  /// No description provided for @desktopBackupPasswordAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get desktopBackupPasswordAgain;

  /// No description provided for @desktopUnblockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock {name}?'**
  String desktopUnblockTitle(Object name);

  /// No description provided for @desktopUnblockBody.
  ///
  /// In en, this message translates to:
  /// **'This person will be able to write to you and call you again.'**
  String get desktopUnblockBody;

  /// No description provided for @desktopUnblockAction.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get desktopUnblockAction;

  /// No description provided for @desktopPrivacyLastSeen.
  ///
  /// In en, this message translates to:
  /// **'Last seen'**
  String get desktopPrivacyLastSeen;

  /// No description provided for @desktopPrivacyProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photos'**
  String get desktopPrivacyProfilePhoto;

  /// No description provided for @desktopPrivacyForwarding.
  ///
  /// In en, this message translates to:
  /// **'Message forwarding'**
  String get desktopPrivacyForwarding;

  /// No description provided for @desktopPrivacyCalls.
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get desktopPrivacyCalls;

  /// No description provided for @desktopPrivacyVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice messages'**
  String get desktopPrivacyVoice;

  /// No description provided for @desktopPrivacyMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get desktopPrivacyMessages;

  /// No description provided for @desktopPrivacyNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody'**
  String get desktopPrivacyNobody;

  /// No description provided for @desktopPrivacyEverybody.
  ///
  /// In en, this message translates to:
  /// **'Everybody'**
  String get desktopPrivacyEverybody;

  /// No description provided for @desktopPrivacyContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get desktopPrivacyContacts;

  /// No description provided for @desktopPrivacyEncryption.
  ///
  /// In en, this message translates to:
  /// **'Encryption'**
  String get desktopPrivacyEncryption;

  /// No description provided for @desktopPrivacyEncryptionHint.
  ///
  /// In en, this message translates to:
  /// **'Messages, files and one-to-one calls are end-to-end encrypted; the keys live only on your devices. End-to-end encryption for group calls is rolling out gradually: a lock in the call shows it is on; without it, the call is encrypted only in transit.'**
  String get desktopPrivacyEncryptionHint;

  /// No description provided for @desktopPrivacyE2eeActive.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encryption is active'**
  String get desktopPrivacyE2eeActive;

  /// No description provided for @desktopPrivacyWhoSees.
  ///
  /// In en, this message translates to:
  /// **'Who sees'**
  String get desktopPrivacyWhoSees;

  /// No description provided for @desktopPrivacyWhoSeesHint.
  ///
  /// In en, this message translates to:
  /// **'The same visibility settings as on your phone. “Contacts” is applied by the app; the server enforces only “Nobody”.'**
  String get desktopPrivacyWhoSeesHint;

  /// No description provided for @desktopPrivacyVisibility.
  ///
  /// In en, this message translates to:
  /// **'Visibility'**
  String get desktopPrivacyVisibility;

  /// No description provided for @desktopPrivacyByNickname.
  ///
  /// In en, this message translates to:
  /// **'Findable by nickname'**
  String get desktopPrivacyByNickname;

  /// No description provided for @desktopPrivacyByNicknameHint.
  ///
  /// In en, this message translates to:
  /// **'Let people find you by your nickname'**
  String get desktopPrivacyByNicknameHint;

  /// No description provided for @desktopPrivacySuggest.
  ///
  /// In en, this message translates to:
  /// **'Suggest people in search'**
  String get desktopPrivacySuggest;

  /// No description provided for @desktopPrivacyStrangers.
  ///
  /// In en, this message translates to:
  /// **'New chats from strangers'**
  String get desktopPrivacyStrangers;

  /// No description provided for @desktopPrivacyStrangersHint.
  ///
  /// In en, this message translates to:
  /// **'To the archive and without notifications'**
  String get desktopPrivacyStrangersHint;

  /// No description provided for @desktopPrivacyAutoDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get desktopPrivacyAutoDelete;

  /// No description provided for @desktopPrivacyAutoDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'If you don\'t sign in for longer than the chosen period, your account, keys, server backup and message queues are deleted from our servers. The countdown resets on each sign-in.'**
  String get desktopPrivacyAutoDeleteHint;

  /// No description provided for @desktopPrivacyIfAbsent.
  ///
  /// In en, this message translates to:
  /// **'If I do not sign in'**
  String get desktopPrivacyIfAbsent;

  /// No description provided for @desktopPrivacyIn1Month.
  ///
  /// In en, this message translates to:
  /// **'After 1 month'**
  String get desktopPrivacyIn1Month;

  /// No description provided for @desktopPrivacyIn3Months.
  ///
  /// In en, this message translates to:
  /// **'After 3 months'**
  String get desktopPrivacyIn3Months;

  /// No description provided for @desktopPrivacyIn6Months.
  ///
  /// In en, this message translates to:
  /// **'After 6 months'**
  String get desktopPrivacyIn6Months;

  /// No description provided for @desktopPrivacyIn1Year.
  ///
  /// In en, this message translates to:
  /// **'After a year'**
  String get desktopPrivacyIn1Year;

  /// No description provided for @desktopPrivacyIn2Years.
  ///
  /// In en, this message translates to:
  /// **'After 2 years'**
  String get desktopPrivacyIn2Years;

  /// No description provided for @desktopLockImmediately.
  ///
  /// In en, this message translates to:
  /// **'As soon as focus is lost'**
  String get desktopLockImmediately;

  /// No description provided for @desktopLockSeconds.
  ///
  /// In en, this message translates to:
  /// **'{value} s'**
  String desktopLockSeconds(Object value);

  /// No description provided for @desktopLockMinutes.
  ///
  /// In en, this message translates to:
  /// **'{value} min'**
  String desktopLockMinutes(Object value);

  /// No description provided for @desktopLockHours.
  ///
  /// In en, this message translates to:
  /// **'{value} h'**
  String desktopLockHours(Object value);

  /// No description provided for @desktopLockNoIdentityService.
  ///
  /// In en, this message translates to:
  /// **'The identity-check service is unavailable — the lock was not switched on.'**
  String get desktopLockNoIdentityService;

  /// No description provided for @desktopLockNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'The lock was not switched on: the confirmation did not pass.'**
  String get desktopLockNotConfirmed;

  /// No description provided for @desktopLockTitle.
  ///
  /// In en, this message translates to:
  /// **'Application lock'**
  String get desktopLockTitle;

  /// No description provided for @desktopLockTouchIdHint.
  ///
  /// In en, this message translates to:
  /// **'Ask for Touch ID to get back in after focus is lost.'**
  String get desktopLockTouchIdHint;

  /// No description provided for @desktopLockPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Ask for the device password to get back in after focus is lost.'**
  String get desktopLockPasswordHint;

  /// No description provided for @desktopLockEnableTouchId.
  ///
  /// In en, this message translates to:
  /// **'Switch on Touch ID'**
  String get desktopLockEnableTouchId;

  /// No description provided for @desktopLockEnableLock.
  ///
  /// In en, this message translates to:
  /// **'Switch on the lock'**
  String get desktopLockEnableLock;

  /// No description provided for @desktopLockDevicePassword.
  ///
  /// In en, this message translates to:
  /// **'Device password'**
  String get desktopLockDevicePassword;

  /// No description provided for @desktopLockAfter.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get desktopLockAfter;

  /// No description provided for @desktopLockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock now'**
  String get desktopLockNow;

  /// No description provided for @desktopDevicesEndSessionTitle.
  ///
  /// In en, this message translates to:
  /// **'End the session?'**
  String get desktopDevicesEndSessionTitle;

  /// No description provided for @desktopDevicesEndSessionBody.
  ///
  /// In en, this message translates to:
  /// **'Device {id} will be disconnected from your profile. Getting access back needs a new QR scan. Continue?'**
  String desktopDevicesEndSessionBody(Object id);

  /// No description provided for @desktopDevicesEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get desktopDevicesEnd;

  /// No description provided for @desktopDevicesEndFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not end the session: {error}'**
  String desktopDevicesEndFailed(Object error);

  /// No description provided for @desktopDevicesEnded.
  ///
  /// In en, this message translates to:
  /// **'The device session has ended.'**
  String get desktopDevicesEnded;

  /// No description provided for @desktopDevicesActiveSessions.
  ///
  /// In en, this message translates to:
  /// **'Active sessions'**
  String get desktopDevicesActiveSessions;

  /// No description provided for @desktopDevicesDemoHint.
  ///
  /// In en, this message translates to:
  /// **'Demo mode · real devices will appear once a profile is connected'**
  String get desktopDevicesDemoHint;

  /// No description provided for @desktopDevicesThisComputer.
  ///
  /// In en, this message translates to:
  /// **'macOS · This computer'**
  String get desktopDevicesThisComputer;

  /// No description provided for @desktopDevicesDemoMac.
  ///
  /// In en, this message translates to:
  /// **'MacBook Pro · Active now'**
  String get desktopDevicesDemoMac;

  /// No description provided for @desktopDevicesDemoIphone.
  ///
  /// In en, this message translates to:
  /// **'iOS 18.2 · 2 hours ago (demo)'**
  String get desktopDevicesDemoIphone;

  /// No description provided for @desktopDevicesDemoIpad.
  ///
  /// In en, this message translates to:
  /// **'iPadOS 18 · yesterday (demo)'**
  String get desktopDevicesDemoIpad;

  /// No description provided for @desktopDevicesThisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get desktopDevicesThisDevice;

  /// No description provided for @desktopDevicesRemoteDevice.
  ///
  /// In en, this message translates to:
  /// **'Remote device'**
  String get desktopDevicesRemoteDevice;

  /// No description provided for @desktopDevicesDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get desktopDevicesDisconnect;

  /// No description provided for @desktopDevicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get desktopDevicesTitle;

  /// No description provided for @desktopDevicesTitleCount.
  ///
  /// In en, this message translates to:
  /// **'Devices · {count}'**
  String desktopDevicesTitleCount(Object count);

  /// No description provided for @desktopDevicesHint.
  ///
  /// In en, this message translates to:
  /// **'The devices linked to this profile on the key server.'**
  String get desktopDevicesHint;

  /// No description provided for @desktopDevicesLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get desktopDevicesLoadFailed;

  /// No description provided for @desktopDevicesRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get desktopDevicesRetry;

  /// No description provided for @desktopDevicesNone.
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get desktopDevicesNone;

  /// No description provided for @desktopDevicesNotLinked.
  ///
  /// In en, this message translates to:
  /// **'The profile is not linked to the server yet.'**
  String get desktopDevicesNotLinked;

  /// No description provided for @desktopDevicesRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh the list'**
  String get desktopDevicesRefresh;

  /// No description provided for @desktopAccentCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom colour'**
  String get desktopAccentCustom;

  /// No description provided for @desktopPairTitle.
  ///
  /// In en, this message translates to:
  /// **'Link a device'**
  String get desktopPairTitle;

  /// No description provided for @desktopPairHint.
  ///
  /// In en, this message translates to:
  /// **'Show the QR code on the new device or scan it from the phone'**
  String get desktopPairHint;

  /// No description provided for @desktopPairRequestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the link request'**
  String get desktopPairRequestFailed;

  /// No description provided for @desktopPairCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'The QR contents were copied'**
  String get desktopPairCodeCopied;

  /// No description provided for @desktopPairNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Link a new device'**
  String get desktopPairNewTitle;

  /// No description provided for @desktopPairNewHint.
  ///
  /// In en, this message translates to:
  /// **'On the new device open Secretly and choose “Connect by QR”. Then scan the code below.'**
  String get desktopPairNewHint;

  /// No description provided for @desktopPairClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get desktopPairClose;

  /// No description provided for @desktopPairCopyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy the code'**
  String get desktopPairCopyCode;

  /// No description provided for @desktopPairRefreshQr.
  ///
  /// In en, this message translates to:
  /// **'Refresh the QR'**
  String get desktopPairRefreshQr;

  /// No description provided for @desktopSyncPulled.
  ///
  /// In en, this message translates to:
  /// **'New events pulled: {count}'**
  String desktopSyncPulled(Object count);

  /// No description provided for @desktopSyncTooOften.
  ///
  /// In en, this message translates to:
  /// **'Too many requests — try again later'**
  String get desktopSyncTooOften;

  /// No description provided for @desktopSyncNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Done · no new events'**
  String get desktopSyncNothingNew;

  /// No description provided for @desktopSyncDemoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available in demo mode'**
  String get desktopSyncDemoUnavailable;

  /// No description provided for @desktopSyncBlobsPulled.
  ///
  /// In en, this message translates to:
  /// **'Attachments pulled: {blobs} (chats: {convos})'**
  String desktopSyncBlobsPulled(Object blobs, Object convos);

  /// No description provided for @desktopSyncNoBlobs.
  ///
  /// In en, this message translates to:
  /// **'Done · no new attachments (chats: {convos})'**
  String desktopSyncNoBlobs(Object convos);

  /// No description provided for @desktopSyncTitle.
  ///
  /// In en, this message translates to:
  /// **'History from other devices'**
  String get desktopSyncTitle;

  /// No description provided for @desktopSyncHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the mobile device for the recent chat history. Used when the desktop has been offline for more than 7 days or has just been linked by QR.'**
  String get desktopSyncHint;

  /// No description provided for @desktopSyncRunning.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get desktopSyncRunning;

  /// No description provided for @desktopSyncAskHistory.
  ///
  /// In en, this message translates to:
  /// **'Ask for the history'**
  String get desktopSyncAskHistory;

  /// No description provided for @desktopSyncAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get desktopSyncAsk;

  /// No description provided for @desktopSyncBlobsRunning.
  ///
  /// In en, this message translates to:
  /// **'Downloading attachments…'**
  String get desktopSyncBlobsRunning;

  /// No description provided for @desktopSyncBlobsAction.
  ///
  /// In en, this message translates to:
  /// **'Fetch the attachments'**
  String get desktopSyncBlobsAction;

  /// No description provided for @desktopSyncBlobsHint.
  ///
  /// In en, this message translates to:
  /// **'Downloads media from recent chats when the files are missing locally (after re-linking or a long time offline).'**
  String get desktopSyncBlobsHint;

  /// No description provided for @desktopSyncBlobsShort.
  ///
  /// In en, this message translates to:
  /// **'Fetch'**
  String get desktopSyncBlobsShort;

  /// No description provided for @desktopServerBackupOk.
  ///
  /// In en, this message translates to:
  /// **'Backup on the server ✓ · {stamp} · {size} KB · profile {profile}'**
  String desktopServerBackupOk(Object stamp, Object size, Object profile);

  /// No description provided for @desktopServerBackupPassword.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get desktopServerBackupPassword;

  /// No description provided for @desktopServerBackupPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'This password encrypts the backup and restores it on any device. Remember it — without it the backup is useless, and it cannot be recovered.'**
  String get desktopServerBackupPasswordHint;

  /// No description provided for @desktopServerBackupRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat the password'**
  String get desktopServerBackupRepeat;

  /// No description provided for @desktopServerBackupCreate.
  ///
  /// In en, this message translates to:
  /// **'Create the backup'**
  String get desktopServerBackupCreate;

  /// No description provided for @desktopServerBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup to the server'**
  String get desktopServerBackupTitle;

  /// No description provided for @desktopServerBackupHint.
  ///
  /// In en, this message translates to:
  /// **'An encrypted copy of the account on the Secretly server. It is restored on any device through “Restore from the server” with your Secretly ID and password.'**
  String get desktopServerBackupHint;

  /// No description provided for @desktopServerBackupLoading.
  ///
  /// In en, this message translates to:
  /// **'Uploading…'**
  String get desktopServerBackupLoading;

  /// No description provided for @desktopServerBackupCreateOnServer.
  ///
  /// In en, this message translates to:
  /// **'Create a backup on the server'**
  String get desktopServerBackupCreateOnServer;

  /// No description provided for @desktopServerBackupUpdate.
  ///
  /// In en, this message translates to:
  /// **'Update the backup'**
  String get desktopServerBackupUpdate;

  /// No description provided for @desktopFailedWith.
  ///
  /// In en, this message translates to:
  /// **'It did not work: {error}'**
  String desktopFailedWith(Object error);

  /// No description provided for @desktopStorageDeleteModelTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the recognition model?'**
  String get desktopStorageDeleteModelTitle;

  /// No description provided for @desktopStorageDeleteModelBody.
  ///
  /// In en, this message translates to:
  /// **'Transcribing voice messages will stop working until the model is downloaded again.'**
  String get desktopStorageDeleteModelBody;

  /// No description provided for @desktopStorageModelDeleted.
  ///
  /// In en, this message translates to:
  /// **'The model was deleted'**
  String get desktopStorageModelDeleted;

  /// No description provided for @desktopStorageDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete: {error}'**
  String desktopStorageDeleteFailed(Object error);

  /// No description provided for @desktopStorageKb.
  ///
  /// In en, this message translates to:
  /// **'{value} KB'**
  String desktopStorageKb(Object value);

  /// No description provided for @desktopStorageMb.
  ///
  /// In en, this message translates to:
  /// **'{value} MB'**
  String desktopStorageMb(Object value);

  /// No description provided for @desktopStorageGb.
  ///
  /// In en, this message translates to:
  /// **'{value} GB'**
  String desktopStorageGb(Object value);

  /// No description provided for @desktopStorageUsage.
  ///
  /// In en, this message translates to:
  /// **'Usage'**
  String get desktopStorageUsage;

  /// No description provided for @desktopStorageUsageHint.
  ///
  /// In en, this message translates to:
  /// **'Cache and media on this device'**
  String get desktopStorageUsageHint;

  /// No description provided for @desktopStorageClearHint.
  ///
  /// In en, this message translates to:
  /// **'{size} will be freed. Messages, files you sent and the recent ones are not deleted — there would be nowhere to restore them from.'**
  String desktopStorageClearHint(Object size);

  /// No description provided for @desktopStorageClear.
  ///
  /// In en, this message translates to:
  /// **'Clear the cache'**
  String get desktopStorageClear;

  /// No description provided for @desktopStorageCounting.
  ///
  /// In en, this message translates to:
  /// **'Counting…'**
  String get desktopStorageCounting;

  /// No description provided for @desktopStorageSpeechModel.
  ///
  /// In en, this message translates to:
  /// **'Speech-recognition model'**
  String get desktopStorageSpeechModel;

  /// No description provided for @desktopStorageSpeechModelHint.
  ///
  /// In en, this message translates to:
  /// **'Used to transcribe voice messages on this computer, without sending the audio anywhere. A normal cache clear does NOT remove it — it is large and downloaded separately.'**
  String get desktopStorageSpeechModelHint;

  /// No description provided for @desktopStorageDeleteModel.
  ///
  /// In en, this message translates to:
  /// **'Delete the model'**
  String get desktopStorageDeleteModel;

  /// No description provided for @desktopStorageMedia.
  ///
  /// In en, this message translates to:
  /// **'Media · {size}'**
  String desktopStorageMedia(Object size);

  /// No description provided for @desktopStorageVoice.
  ///
  /// In en, this message translates to:
  /// **'Voice · {size}'**
  String desktopStorageVoice(Object size);

  /// No description provided for @desktopStorageOther.
  ///
  /// In en, this message translates to:
  /// **'Other · {size}'**
  String desktopStorageOther(Object size);

  /// No description provided for @desktopStorageFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get desktopStorageFree;

  /// No description provided for @desktopStorageTotal.
  ///
  /// In en, this message translates to:
  /// **'Total · {size}'**
  String desktopStorageTotal(Object size);

  /// No description provided for @desktopAboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · build {build}'**
  String desktopAboutVersion(Object version, Object build);

  /// No description provided for @desktopAboutTagline.
  ///
  /// In en, this message translates to:
  /// **'An end-to-end encrypted messenger. No ads. Source code under AGPL-3.0.'**
  String get desktopAboutTagline;

  /// No description provided for @desktopAboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get desktopAboutLicences;

  /// No description provided for @desktopAboutWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get desktopAboutWebsite;

  /// No description provided for @desktopDangerTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the account irreversibly?'**
  String get desktopDangerTitle;

  /// No description provided for @desktopDangerBody.
  ///
  /// In en, this message translates to:
  /// **'The profile, the keys, the local data and the message history will be deleted on this and other devices. There is no way back.'**
  String get desktopDangerBody;

  /// No description provided for @desktopDangerDeleting.
  ///
  /// In en, this message translates to:
  /// **'Deleting the account…'**
  String get desktopDangerDeleting;

  /// No description provided for @desktopDangerFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the account: {error}'**
  String desktopDangerFailed(Object error);

  /// No description provided for @desktopDangerSection.
  ///
  /// In en, this message translates to:
  /// **'Deleting the account'**
  String get desktopDangerSection;

  /// No description provided for @desktopDangerDemo.
  ///
  /// In en, this message translates to:
  /// **'Demo mode · deleting is unavailable without a connected profile.'**
  String get desktopDangerDemo;

  /// No description provided for @desktopDangerEnterId.
  ///
  /// In en, this message translates to:
  /// **'Type your Secretly ID to confirm'**
  String get desktopDangerEnterId;

  /// No description provided for @desktopDangerEnterIdExact.
  ///
  /// In en, this message translates to:
  /// **'Type {id} to confirm'**
  String desktopDangerEnterIdExact(Object id);

  /// No description provided for @desktopDangerAction.
  ///
  /// In en, this message translates to:
  /// **'Delete the account'**
  String get desktopDangerAction;

  /// No description provided for @desktopDangerIrreversible.
  ///
  /// In en, this message translates to:
  /// **'This is irreversible. All your data, the message history and the keys will be deleted. There is no way back.'**
  String get desktopDangerIrreversible;

  /// No description provided for @desktopSecurityE2ee.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encryption'**
  String get desktopSecurityE2ee;

  /// No description provided for @desktopSecurityE2eeHint.
  ///
  /// In en, this message translates to:
  /// **'Messages, files and one-to-one calls are encrypted on your device, and the keys never leave your devices. The server can\'t read the content but does see service data, such as who writes to whom and when. End-to-end encryption for group calls is rolling out gradually: a lock in the call shows it is on; without it, the call is encrypted only in transit.'**
  String get desktopSecurityE2eeHint;

  /// No description provided for @desktopSecurityVerifiedDevices.
  ///
  /// In en, this message translates to:
  /// **'Verified devices'**
  String get desktopSecurityVerifiedDevices;

  /// No description provided for @desktopSecurityVerifiedHint.
  ///
  /// In en, this message translates to:
  /// **'While this is on, messages are not sent to the other person’s unconfirmed devices. It guards against substitution, but a message may not arrive until they confirm a new device. One-to-one chats only: it does not apply to groups.'**
  String get desktopSecurityVerifiedHint;

  /// No description provided for @desktopSecurityOnlyVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified devices only'**
  String get desktopSecurityOnlyVerified;

  /// No description provided for @desktopSecurityBlocked.
  ///
  /// In en, this message translates to:
  /// **'Unverified devices are blocked'**
  String get desktopSecurityBlocked;

  /// No description provided for @desktopSecurityAllDevices.
  ///
  /// In en, this message translates to:
  /// **'Messages go to all of the other person’s devices'**
  String get desktopSecurityAllDevices;

  /// No description provided for @desktopSecurityAppEntry.
  ///
  /// In en, this message translates to:
  /// **'Entry to the application'**
  String get desktopSecurityAppEntry;

  /// No description provided for @desktopSecurityAppEntryHint.
  ///
  /// In en, this message translates to:
  /// **'A password when Secretly opens and after the window has been hidden for more than a minute. It applies to this computer.'**
  String get desktopSecurityAppEntryHint;

  /// No description provided for @desktopSecurityPersonalScopeHint.
  ///
  /// In en, this message translates to:
  /// **'A separate password for the “Personal” category. Without it, personal chats are open to anyone with access to an unlocked computer.'**
  String get desktopSecurityPersonalScopeHint;

  /// No description provided for @desktopCallsInApp.
  ///
  /// In en, this message translates to:
  /// **'Calls in the application'**
  String get desktopCallsInApp;

  /// No description provided for @desktopCallsInAppHint.
  ///
  /// In en, this message translates to:
  /// **'Switch off to disable calls entirely'**
  String get desktopCallsInAppHint;

  /// No description provided for @desktopCallsAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept incoming calls'**
  String get desktopCallsAccept;

  /// No description provided for @desktopCallsAcceptHint.
  ///
  /// In en, this message translates to:
  /// **'People will be able to call you'**
  String get desktopCallsAcceptHint;

  /// No description provided for @desktopCallsDisabledHint.
  ///
  /// In en, this message translates to:
  /// **'Unavailable while calls are off'**
  String get desktopCallsDisabledHint;

  /// No description provided for @desktopCallsScreenShare.
  ///
  /// In en, this message translates to:
  /// **'Screen sharing'**
  String get desktopCallsScreenShare;

  /// No description provided for @desktopCallsScreenShareHint.
  ///
  /// In en, this message translates to:
  /// **'Receiving someone else’s screen is a separate permission: what appears there may not be what you expected to see.'**
  String get desktopCallsScreenShareHint;

  /// No description provided for @desktopCallsAcceptScreenShare.
  ///
  /// In en, this message translates to:
  /// **'Accept screen sharing'**
  String get desktopCallsAcceptScreenShare;

  /// No description provided for @desktopAccountIdCopied.
  ///
  /// In en, this message translates to:
  /// **'The Secretly ID was copied'**
  String get desktopAccountIdCopied;

  /// No description provided for @desktopAccountIdHint.
  ///
  /// In en, this message translates to:
  /// **'This identifier is what you share so people can find you. It carries neither a phone number nor an email address.'**
  String get desktopAccountIdHint;

  /// No description provided for @desktopAccountCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get desktopAccountCopy;

  /// No description provided for @desktopAccountProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get desktopAccountProfile;

  /// No description provided for @desktopAccountProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Name, photo, status'**
  String get desktopAccountProfileHint;

  /// No description provided for @desktopAccountOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Open the profile page'**
  String get desktopAccountOpenProfile;

  /// No description provided for @desktopScopePasswordFor.
  ///
  /// In en, this message translates to:
  /// **'Password for “{name}”'**
  String desktopScopePasswordFor(Object name);

  /// No description provided for @desktopScopeMin4.
  ///
  /// In en, this message translates to:
  /// **'At least 4 characters'**
  String get desktopScopeMin4;

  /// No description provided for @desktopScopeOn.
  ///
  /// In en, this message translates to:
  /// **'Protection is on'**
  String get desktopScopeOn;

  /// No description provided for @desktopScopeOnFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not switch on: {error}'**
  String desktopScopeOnFailed(Object error);

  /// No description provided for @desktopScopeOff.
  ///
  /// In en, this message translates to:
  /// **'Protection is off'**
  String get desktopScopeOff;

  /// No description provided for @desktopScopeOffFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not switch off: {error}'**
  String desktopScopeOffFailed(Object error);

  /// No description provided for @desktopScopePasswordsDiffer.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match'**
  String get desktopScopePasswordsDiffer;

  /// No description provided for @desktopScopeTitle.
  ///
  /// In en, this message translates to:
  /// **'Password protection'**
  String get desktopScopeTitle;

  /// No description provided for @desktopScopeOnWithPassword.
  ///
  /// In en, this message translates to:
  /// **'On — password'**
  String get desktopScopeOnWithPassword;

  /// No description provided for @desktopScopeEnabled.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get desktopScopeEnabled;

  /// No description provided for @desktopScopeDisabled.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get desktopScopeDisabled;

  /// No description provided for @desktopScopeChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change the password'**
  String get desktopScopeChangePassword;

  /// No description provided for @desktopScopeLockNow.
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get desktopScopeLockNow;

  /// No description provided for @desktopBlockedUnblocked.
  ///
  /// In en, this message translates to:
  /// **'{name} was unblocked'**
  String desktopBlockedUnblocked(Object name);

  /// No description provided for @desktopBlockedUnblockFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not unblock: {error}'**
  String desktopBlockedUnblockFailed(Object error);

  /// No description provided for @desktopBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get desktopBlockedTitle;

  /// No description provided for @desktopBlockedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'The list is empty. Blocking is done from a chat’s menu.'**
  String get desktopBlockedEmptyHint;

  /// No description provided for @desktopBlockedHint.
  ///
  /// In en, this message translates to:
  /// **'These people cannot write to you or call you.'**
  String get desktopBlockedHint;

  /// No description provided for @desktopBlockedNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody is blocked'**
  String get desktopBlockedNone;

  /// No description provided for @desktopSupportSent.
  ///
  /// In en, this message translates to:
  /// **'The message was sent'**
  String get desktopSupportSent;

  /// No description provided for @desktopSupportSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send. Check your connection.'**
  String get desktopSupportSendFailed;

  /// No description provided for @desktopSupportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Support is unavailable'**
  String get desktopSupportUnavailable;

  /// No description provided for @desktopSupportUnavailableHint.
  ///
  /// In en, this message translates to:
  /// **'The support service is switched off right now. Try later or write from the phone.'**
  String get desktopSupportUnavailableHint;

  /// No description provided for @desktopSupportThread.
  ///
  /// In en, this message translates to:
  /// **'The conversation with support'**
  String get desktopSupportThread;

  /// No description provided for @desktopSupportThreadHint.
  ///
  /// In en, this message translates to:
  /// **'Messages are encrypted on your device. The server keeps only ciphertext — only support can read the conversation.'**
  String get desktopSupportThreadHint;

  /// No description provided for @desktopSupportNoReplies.
  ///
  /// In en, this message translates to:
  /// **'No replies yet. Describe the problem — the answer will arrive here.'**
  String get desktopSupportNoReplies;

  /// No description provided for @desktopSupportWrite.
  ///
  /// In en, this message translates to:
  /// **'Write to support'**
  String get desktopSupportWrite;

  /// No description provided for @desktopSupportWriteHint.
  ///
  /// In en, this message translates to:
  /// **'The build version and the device identifier are attached automatically — without them the problem is nearly impossible to reproduce.'**
  String get desktopSupportWriteHint;

  /// No description provided for @desktopSupportDescribe.
  ///
  /// In en, this message translates to:
  /// **'Describe what happened'**
  String get desktopSupportDescribe;

  /// No description provided for @desktopSupportSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get desktopSupportSending;

  /// No description provided for @desktopSupportSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get desktopSupportSend;

  /// No description provided for @desktopChatsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Start a conversation from the phone — chats sync to the desktop automatically'**
  String get desktopChatsEmptyHint;

  /// No description provided for @desktopChatsPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick a chat on the left'**
  String get desktopChatsPickOne;

  /// No description provided for @desktopChatsSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send: {error}'**
  String desktopChatsSendFailed(Object error);

  /// No description provided for @desktopChatsSendingTo.
  ///
  /// In en, this message translates to:
  /// **'Sending to “{title}”'**
  String desktopChatsSendingTo(Object title);

  /// No description provided for @desktopChatsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get desktopChatsFilterAll;

  /// No description provided for @desktopChatsFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get desktopChatsFilterUnread;

  /// No description provided for @desktopChatsFilterGroups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get desktopChatsFilterGroups;

  /// No description provided for @desktopChatsFilterArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get desktopChatsFilterArchive;

  /// No description provided for @desktopChatsFilterPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get desktopChatsFilterPersonal;

  /// No description provided for @desktopChatsRenameFolder.
  ///
  /// In en, this message translates to:
  /// **'Rename the folder'**
  String get desktopChatsRenameFolder;

  /// No description provided for @desktopChatsDeleteFolder.
  ///
  /// In en, this message translates to:
  /// **'Delete the folder'**
  String get desktopChatsDeleteFolder;

  /// No description provided for @desktopChatsRenameFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not rename: {error}'**
  String desktopChatsRenameFailed(Object error);

  /// No description provided for @desktopChatsDeleteFolderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the folder “{name}”?'**
  String desktopChatsDeleteFolderTitle(Object name);

  /// No description provided for @desktopChatsDeleteFolderBody.
  ///
  /// In en, this message translates to:
  /// **'The chats stay where they are — only the folder is deleted.'**
  String get desktopChatsDeleteFolderBody;

  /// No description provided for @desktopChatsDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete: {error}'**
  String desktopChatsDeleteFailed(Object error);

  /// No description provided for @desktopChatsAddedToFolder.
  ///
  /// In en, this message translates to:
  /// **'Added to “{name}”'**
  String desktopChatsAddedToFolder(Object name);

  /// No description provided for @desktopChatsRemovedFromFolder.
  ///
  /// In en, this message translates to:
  /// **'Removed from “{name}”'**
  String desktopChatsRemovedFromFolder(Object name);

  /// No description provided for @desktopChatsFolderChangeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the folder: {error}'**
  String desktopChatsFolderChangeFailed(Object error);

  /// No description provided for @desktopChatsFolderCreated.
  ///
  /// In en, this message translates to:
  /// **'The folder “{name}” was created'**
  String desktopChatsFolderCreated(Object name);

  /// No description provided for @desktopChatsFolderCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the folder: {error}'**
  String desktopChatsFolderCreateFailed(Object error);

  /// No description provided for @desktopChatsNewFolder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get desktopChatsNewFolder;

  /// No description provided for @desktopChatsFolderName.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get desktopChatsFolderName;

  /// No description provided for @desktopChatsRemoveFromFolder.
  ///
  /// In en, this message translates to:
  /// **'Remove from “{name}”'**
  String desktopChatsRemoveFromFolder(Object name);

  /// No description provided for @desktopChatsAddToFolder.
  ///
  /// In en, this message translates to:
  /// **'To the folder “{name}”'**
  String desktopChatsAddToFolder(Object name);

  /// No description provided for @desktopChatsNewFolderWithChat.
  ///
  /// In en, this message translates to:
  /// **'New folder with this chat…'**
  String get desktopChatsNewFolderWithChat;

  /// No description provided for @desktopChatsRemoveFromPersonal.
  ///
  /// In en, this message translates to:
  /// **'Remove from personal'**
  String get desktopChatsRemoveFromPersonal;

  /// No description provided for @desktopChatsAddToPersonal.
  ///
  /// In en, this message translates to:
  /// **'To personal'**
  String get desktopChatsAddToPersonal;

  /// No description provided for @desktopChatsArchiveEmpty.
  ///
  /// In en, this message translates to:
  /// **'The archive is empty'**
  String get desktopChatsArchiveEmpty;

  /// No description provided for @desktopChatsNoPersonal.
  ///
  /// In en, this message translates to:
  /// **'There are no personal chats'**
  String get desktopChatsNoPersonal;

  /// No description provided for @desktopChatsPersonalLocked.
  ///
  /// In en, this message translates to:
  /// **'Personal chats are password-protected'**
  String get desktopChatsPersonalLocked;

  /// No description provided for @desktopChatsAllRead.
  ///
  /// In en, this message translates to:
  /// **'Everything is read'**
  String get desktopChatsAllRead;

  /// No description provided for @desktopChatsFolderEmpty.
  ///
  /// In en, this message translates to:
  /// **'This folder is empty for now'**
  String get desktopChatsFolderEmpty;

  /// No description provided for @desktopChatsNewChat.
  ///
  /// In en, this message translates to:
  /// **'New chat'**
  String get desktopChatsNewChat;

  /// No description provided for @desktopChatsNewRoom.
  ///
  /// In en, this message translates to:
  /// **'New room'**
  String get desktopChatsNewRoom;

  /// No description provided for @desktopChatsStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the chat: the profile is unavailable'**
  String get desktopChatsStartFailed;

  /// No description provided for @desktopChatsPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get desktopChatsPhoto;

  /// No description provided for @desktopChatsVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get desktopChatsVideo;

  /// No description provided for @desktopChatsAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get desktopChatsAudio;

  /// No description provided for @desktopChatsVoiceMessage.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get desktopChatsVoiceMessage;

  /// No description provided for @desktopChatsVoiceShort.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get desktopChatsVoiceShort;

  /// No description provided for @desktopChatsLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get desktopChatsLink;

  /// No description provided for @desktopChatsSticker.
  ///
  /// In en, this message translates to:
  /// **'Sticker'**
  String get desktopChatsSticker;

  /// No description provided for @desktopChatsStickerWith.
  ///
  /// In en, this message translates to:
  /// **'Sticker {label}'**
  String desktopChatsStickerWith(Object label);

  /// No description provided for @desktopChatsPoll.
  ///
  /// In en, this message translates to:
  /// **'📊 Poll: {question}'**
  String desktopChatsPoll(Object question);

  /// No description provided for @desktopChatsUnknown.
  ///
  /// In en, this message translates to:
  /// **'unknown'**
  String get desktopChatsUnknown;

  /// No description provided for @desktopChatsMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get desktopChatsMember;

  /// No description provided for @desktopChatsSoundOn.
  ///
  /// In en, this message translates to:
  /// **'Switch the sound on'**
  String get desktopChatsSoundOn;

  /// No description provided for @desktopChatsSoundOff.
  ///
  /// In en, this message translates to:
  /// **'Muted'**
  String get desktopChatsSoundOff;

  /// No description provided for @desktopMuteMenu.
  ///
  /// In en, this message translates to:
  /// **'Mute…'**
  String get desktopMuteMenu;

  /// No description provided for @desktopMuteFor1h.
  ///
  /// In en, this message translates to:
  /// **'For 1 hour'**
  String get desktopMuteFor1h;

  /// No description provided for @desktopMuteFor8h.
  ///
  /// In en, this message translates to:
  /// **'For 8 hours'**
  String get desktopMuteFor8h;

  /// No description provided for @desktopMuteFor2d.
  ///
  /// In en, this message translates to:
  /// **'For 2 days'**
  String get desktopMuteFor2d;

  /// No description provided for @desktopMuteForever.
  ///
  /// In en, this message translates to:
  /// **'Until I turn it back on'**
  String get desktopMuteForever;

  /// No description provided for @desktopMuteMentionsOnly.
  ///
  /// In en, this message translates to:
  /// **'Mentions only'**
  String get desktopMuteMentionsOnly;

  /// No description provided for @desktopChatsClearHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the history?'**
  String get desktopChatsClearHistoryTitle;

  /// No description provided for @desktopChatsClearHistoryBody.
  ///
  /// In en, this message translates to:
  /// **'Every message of the chat “{title}” will be deleted on this device.'**
  String desktopChatsClearHistoryBody(Object title);

  /// No description provided for @desktopChatsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get desktopChatsClear;

  /// No description provided for @desktopChatsHistoryClearedBoth.
  ///
  /// In en, this message translates to:
  /// **'The history was cleared for both'**
  String get desktopChatsHistoryClearedBoth;

  /// No description provided for @desktopChatsHistoryCleared.
  ///
  /// In en, this message translates to:
  /// **'The history was cleared'**
  String get desktopChatsHistoryCleared;

  /// No description provided for @desktopChatsDeleteChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the chat?'**
  String get desktopChatsDeleteChatTitle;

  /// No description provided for @desktopChatsDeleteChatBody.
  ///
  /// In en, this message translates to:
  /// **'The chat “{title}” will be removed from this device entirely.'**
  String desktopChatsDeleteChatBody(Object title);

  /// No description provided for @desktopRoomDeleteLeaveMenu.
  ///
  /// In en, this message translates to:
  /// **'Delete and leave'**
  String get desktopRoomDeleteLeaveMenu;

  /// No description provided for @desktopRoomDeleteLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete and leave “{title}”?'**
  String desktopRoomDeleteLeaveTitle(String title);

  /// No description provided for @desktopRoomDeleteLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'You will leave the room and stop receiving its messages, and the chat will be deleted from this computer. You can only come back with a new invite.'**
  String get desktopRoomDeleteLeaveBody;

  /// No description provided for @desktopRoomDeleteLeaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave and delete'**
  String get desktopRoomDeleteLeaveAction;

  /// No description provided for @desktopChatsRooms.
  ///
  /// In en, this message translates to:
  /// **'Rooms'**
  String get desktopChatsRooms;

  /// No description provided for @desktopChatsGeneralTopic.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get desktopChatsGeneralTopic;

  /// No description provided for @desktopChatsNewTopicEllipsis.
  ///
  /// In en, this message translates to:
  /// **'New topic…'**
  String get desktopChatsNewTopicEllipsis;

  /// No description provided for @desktopChatsBranch.
  ///
  /// In en, this message translates to:
  /// **'Branch “{title}”'**
  String desktopChatsBranch(Object title);

  /// No description provided for @desktopChatsRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get desktopChatsRename;

  /// No description provided for @desktopChatsIcon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get desktopChatsIcon;

  /// No description provided for @desktopChatsDeleteBranch.
  ///
  /// In en, this message translates to:
  /// **'Delete the branch'**
  String get desktopChatsDeleteBranch;

  /// No description provided for @desktopChatsBranchIcon.
  ///
  /// In en, this message translates to:
  /// **'Branch icon'**
  String get desktopChatsBranchIcon;

  /// No description provided for @desktopChatsBranchIconHint.
  ///
  /// In en, this message translates to:
  /// **'The icon replaces the hash before the name. Coloured ones promise what is inside: green a call, red something urgent. The rest are grey so they do not argue with the name.'**
  String get desktopChatsBranchIconHint;

  /// No description provided for @desktopChatsHash.
  ///
  /// In en, this message translates to:
  /// **'Hash'**
  String get desktopChatsHash;

  /// No description provided for @desktopChatsBranchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the branches: {error}'**
  String desktopChatsBranchFailed(Object error);

  /// No description provided for @desktopChatsNewTopic.
  ///
  /// In en, this message translates to:
  /// **'New topic'**
  String get desktopChatsNewTopic;

  /// No description provided for @desktopChatsRenameTopic.
  ///
  /// In en, this message translates to:
  /// **'Rename the topic'**
  String get desktopChatsRenameTopic;

  /// No description provided for @desktopChatsTopicName.
  ///
  /// In en, this message translates to:
  /// **'Topic name'**
  String get desktopChatsTopicName;

  /// No description provided for @desktopChatsReactionFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the reaction: {error}'**
  String desktopChatsReactionFailed(Object error);

  /// No description provided for @desktopChatsReactionLocal.
  ///
  /// In en, this message translates to:
  /// **'The reaction was applied locally but not delivered to the other person: {error}'**
  String desktopChatsReactionLocal(Object error);

  /// No description provided for @desktopChatsRevealFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not show the file in Finder'**
  String get desktopChatsRevealFailed;

  /// No description provided for @desktopChatsVideoOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the video: {error}'**
  String desktopChatsVideoOpenFailed(Object error);

  /// No description provided for @desktopChatsVideoUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The video is unavailable'**
  String get desktopChatsVideoUnavailable;

  /// No description provided for @desktopChatsFileFetchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not fetch the file: {error}'**
  String desktopChatsFileFetchFailed(Object error);

  /// No description provided for @desktopChatsSaveAttachment.
  ///
  /// In en, this message translates to:
  /// **'Save the attachment'**
  String get desktopChatsSaveAttachment;

  /// No description provided for @desktopChatsFileUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The file is unavailable'**
  String get desktopChatsFileUnavailable;

  /// No description provided for @desktopChatsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save: {error}'**
  String desktopChatsSaveFailed(Object error);

  /// No description provided for @desktopChatsOpenFailedWith.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file: {error}'**
  String desktopChatsOpenFailedWith(Object error);

  /// No description provided for @desktopChatsOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the file'**
  String get desktopChatsOpenFailed;

  /// No description provided for @desktopChatsOpenFailedShort.
  ///
  /// In en, this message translates to:
  /// **'Could not open: {error}'**
  String desktopChatsOpenFailedShort(Object error);

  /// No description provided for @desktopFileRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'Open this file?'**
  String get desktopFileRiskTitle;

  /// No description provided for @desktopFileRiskExtension.
  ///
  /// In en, this message translates to:
  /// **'This file has the {ext} extension and may run a program that harms your computer. Open it only if you trust the sender.'**
  String desktopFileRiskExtension(Object ext);

  /// No description provided for @desktopFileRiskNoExtension.
  ///
  /// In en, this message translates to:
  /// **'This file has no extension, so your computer may run it as a program. Open it only if you trust the sender.'**
  String get desktopFileRiskNoExtension;

  /// No description provided for @desktopFileRiskMismatch.
  ///
  /// In en, this message translates to:
  /// **'The sender labeled this file as a picture, sound, video or PDF, but its real extension is {ext}. Dangerous files are often disguised this way — open it only if you trust the sender.'**
  String desktopFileRiskMismatch(Object ext);

  /// No description provided for @desktopFileRiskShowInFolder.
  ///
  /// In en, this message translates to:
  /// **'Show in folder'**
  String get desktopFileRiskShowInFolder;

  /// No description provided for @desktopFileRiskOpenAnyway.
  ///
  /// In en, this message translates to:
  /// **'Open anyway'**
  String get desktopFileRiskOpenAnyway;

  /// No description provided for @desktopChatsPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not play: {error}'**
  String desktopChatsPlayFailed(Object error);

  /// No description provided for @desktopChatsNoCallPeer.
  ///
  /// In en, this message translates to:
  /// **'Could not work out who to call.'**
  String get desktopChatsNoCallPeer;

  /// No description provided for @desktopChatsCallsNotReady.
  ///
  /// In en, this message translates to:
  /// **'The call service is not ready.'**
  String get desktopChatsCallsNotReady;

  /// No description provided for @desktopChatsCallInProgress.
  ///
  /// In en, this message translates to:
  /// **'A call is already under way.'**
  String get desktopChatsCallInProgress;

  /// No description provided for @desktopChatsEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not edit the message.'**
  String get desktopChatsEditFailed;

  /// No description provided for @desktopChatsNoRecipient.
  ///
  /// In en, this message translates to:
  /// **'Could not work out the recipient.'**
  String get desktopChatsNoRecipient;

  /// No description provided for @desktopChatsDeleteMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the message?'**
  String get desktopChatsDeleteMessageTitle;

  /// No description provided for @desktopChatsDeleteMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the selected messages?'**
  String get desktopChatsDeleteMessagesTitle;

  /// No description provided for @desktopChatsDeleteOthersHint.
  ///
  /// In en, this message translates to:
  /// **'Other people’s messages will be deleted only for you.'**
  String get desktopChatsDeleteOthersHint;

  /// No description provided for @desktopChatsDeleteForAll.
  ///
  /// In en, this message translates to:
  /// **'Delete for everyone'**
  String get desktopChatsDeleteForAll;

  /// No description provided for @desktopChatsDeleteForMeOnly.
  ///
  /// In en, this message translates to:
  /// **'Delete only for me'**
  String get desktopChatsDeleteForMeOnly;

  /// No description provided for @desktopChatsDeleteForMe.
  ///
  /// In en, this message translates to:
  /// **'Delete for me'**
  String get desktopChatsDeleteForMe;

  /// No description provided for @desktopChatsSavePrivacyBlocked.
  ///
  /// In en, this message translates to:
  /// **'This message cannot be saved because of privacy restrictions.'**
  String get desktopChatsSavePrivacyBlocked;

  /// No description provided for @desktopChatsNothingToSave.
  ///
  /// In en, this message translates to:
  /// **'The attachment was not downloaded — there is nothing to save'**
  String get desktopChatsNothingToSave;

  /// No description provided for @desktopChatsSavedPartly.
  ///
  /// In en, this message translates to:
  /// **'Saved to Favourites, but not all of it'**
  String get desktopChatsSavedPartly;

  /// No description provided for @desktopChatsSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved to Favourites'**
  String get desktopChatsSaved;

  /// No description provided for @desktopChatsForwardPrivacyBlocked.
  ///
  /// In en, this message translates to:
  /// **'This message cannot be forwarded because of privacy restrictions.'**
  String get desktopChatsForwardPrivacyBlocked;

  /// No description provided for @desktopChatsForwardFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not forward: {error}'**
  String desktopChatsForwardFailed(Object error);

  /// No description provided for @desktopChatsNothingToForward.
  ///
  /// In en, this message translates to:
  /// **'The attachment was not downloaded — there is nothing to forward'**
  String get desktopChatsNothingToForward;

  /// No description provided for @desktopChatsForwardedPartly.
  ///
  /// In en, this message translates to:
  /// **'Forwarded to “{title}”, but not all of it'**
  String desktopChatsForwardedPartly(Object title);

  /// No description provided for @desktopChatsForwarded.
  ///
  /// In en, this message translates to:
  /// **'Forwarded to “{title}”'**
  String desktopChatsForwarded(Object title);

  /// No description provided for @desktopChatsFileNotSentElsewhere.
  ///
  /// In en, this message translates to:
  /// **'The file was not sent to the other conversation: {text}'**
  String desktopChatsFileNotSentElsewhere(Object text);

  /// No description provided for @desktopChatsFileSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the file.'**
  String get desktopChatsFileSendFailed;

  /// No description provided for @desktopChatsPremiumFiles.
  ///
  /// In en, this message translates to:
  /// **'{text} With Premium you can send files of up to 1 GB.'**
  String desktopChatsPremiumFiles(Object text);

  /// No description provided for @desktopChatsTypingEllipsis.
  ///
  /// In en, this message translates to:
  /// **'typing…'**
  String get desktopChatsTypingEllipsis;

  /// No description provided for @desktopChatsOnline.
  ///
  /// In en, this message translates to:
  /// **'online'**
  String get desktopChatsOnline;

  /// No description provided for @desktopChatsSomeoneTyping.
  ///
  /// In en, this message translates to:
  /// **'{name} is typing'**
  String desktopChatsSomeoneTyping(Object name);

  /// No description provided for @desktopChatsLoadingList.
  ///
  /// In en, this message translates to:
  /// **'Pulling the list from local storage.'**
  String get desktopChatsLoadingList;

  /// No description provided for @desktopChatsWillAppear.
  ///
  /// In en, this message translates to:
  /// **'Messages and calls will appear here as soon as you open a chat.'**
  String get desktopChatsWillAppear;

  /// No description provided for @desktopRoomNoOpenHere.
  ///
  /// In en, this message translates to:
  /// **'A chat cannot be opened from here'**
  String get desktopRoomNoOpenHere;

  /// No description provided for @desktopRoomIdCopied.
  ///
  /// In en, this message translates to:
  /// **'The ID was copied'**
  String get desktopRoomIdCopied;

  /// No description provided for @desktopRoomAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Awaiting approval'**
  String get desktopRoomAwaiting;

  /// No description provided for @desktopRoomBlocked.
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get desktopRoomBlocked;

  /// No description provided for @desktopRoomCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get desktopRoomCopied;

  /// No description provided for @desktopRoomChangeRole.
  ///
  /// In en, this message translates to:
  /// **'Change the role'**
  String get desktopRoomChangeRole;

  /// No description provided for @desktopRoomTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership'**
  String get desktopRoomTransfer;

  /// No description provided for @desktopRoomBlockMember.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get desktopRoomBlockMember;

  /// No description provided for @desktopRoomKick.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get desktopRoomKick;

  /// No description provided for @desktopRoomKickTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the member?'**
  String get desktopRoomKickTitle;

  /// No description provided for @desktopRoomKickBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will lose access to the room. A new invitation brings them back.'**
  String desktopRoomKickBody(Object name);

  /// No description provided for @desktopRoomBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block the member?'**
  String get desktopRoomBlockTitle;

  /// No description provided for @desktopRoomBlockBody.
  ///
  /// In en, this message translates to:
  /// **'{name} will not be able to come back to the room even with an invitation until the block is lifted.'**
  String desktopRoomBlockBody(Object name);

  /// No description provided for @desktopRoomTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer ownership of the room?'**
  String get desktopRoomTransferTitle;

  /// No description provided for @desktopRoomTransferBody.
  ///
  /// In en, this message translates to:
  /// **'{name} becomes the owner and you become an administrator. Only the new owner can undo it.'**
  String desktopRoomTransferBody(Object name);

  /// No description provided for @desktopRoomTransferAction.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get desktopRoomTransferAction;

  /// No description provided for @desktopRoomClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear the history?'**
  String get desktopRoomClearTitle;

  /// No description provided for @desktopRoomClearBody.
  ///
  /// In en, this message translates to:
  /// **'Every message of the room will be deleted on this device.'**
  String get desktopRoomClearBody;

  /// No description provided for @desktopRoomLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the room?'**
  String get desktopRoomLeaveTitle;

  /// No description provided for @desktopRoomLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'You will stop receiving messages. Coming back needs a new invitation.'**
  String get desktopRoomLeaveBody;

  /// No description provided for @desktopRoomLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get desktopRoomLeave;

  /// No description provided for @desktopRoomInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get desktopRoomInvite;

  /// No description provided for @desktopRoomCopyId.
  ///
  /// In en, this message translates to:
  /// **'Copy the room ID'**
  String get desktopRoomCopyId;

  /// No description provided for @desktopRoomMuteOff.
  ///
  /// In en, this message translates to:
  /// **'Switch notifications off'**
  String get desktopRoomMuteOff;

  /// No description provided for @desktopRoomUnarchive.
  ///
  /// In en, this message translates to:
  /// **'Bring back from the archive'**
  String get desktopRoomUnarchive;

  /// No description provided for @desktopRoomLeaveRoom.
  ///
  /// In en, this message translates to:
  /// **'Leave the room'**
  String get desktopRoomLeaveRoom;

  /// No description provided for @desktopRoomUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get desktopRoomUntitled;

  /// No description provided for @desktopRoomCopyInvite.
  ///
  /// In en, this message translates to:
  /// **'Copy the invitation'**
  String get desktopRoomCopyInvite;

  /// No description provided for @desktopRoomInviteCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Room invite'**
  String get desktopRoomInviteCardTitle;

  /// No description provided for @desktopRoomInviteCardHint.
  ///
  /// In en, this message translates to:
  /// **'Open the card to review the room and join.'**
  String get desktopRoomInviteCardHint;

  /// No description provided for @desktopRoomInviteAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You are already in the room'**
  String get desktopRoomInviteAlreadyMember;

  /// No description provided for @desktopRoomInviteApprovalRequired.
  ///
  /// In en, this message translates to:
  /// **'Approval required'**
  String get desktopRoomInviteApprovalRequired;

  /// No description provided for @desktopRoomInviteDirectJoin.
  ///
  /// In en, this message translates to:
  /// **'Direct join'**
  String get desktopRoomInviteDirectJoin;

  /// No description provided for @desktopRoomInviteWithHistory.
  ///
  /// In en, this message translates to:
  /// **'with history'**
  String get desktopRoomInviteWithHistory;

  /// No description provided for @desktopRoomInviteWithoutHistory.
  ///
  /// In en, this message translates to:
  /// **'without history'**
  String get desktopRoomInviteWithoutHistory;

  /// No description provided for @desktopRoomInviteInvitedBy.
  ///
  /// In en, this message translates to:
  /// **'Invited by {name}'**
  String desktopRoomInviteInvitedBy(String name);

  /// No description provided for @desktopRoomInviteHistoryOn.
  ///
  /// In en, this message translates to:
  /// **'History for new members is enabled'**
  String get desktopRoomInviteHistoryOn;

  /// No description provided for @desktopRoomInviteHistoryOff.
  ///
  /// In en, this message translates to:
  /// **'History for new members is disabled'**
  String get desktopRoomInviteHistoryOff;

  /// No description provided for @desktopRoomInviteJoin.
  ///
  /// In en, this message translates to:
  /// **'Join room'**
  String get desktopRoomInviteJoin;

  /// No description provided for @desktopRoomInviteRequestAccess.
  ///
  /// In en, this message translates to:
  /// **'Request access'**
  String get desktopRoomInviteRequestAccess;

  /// No description provided for @desktopRoomInviteOpenRequest.
  ///
  /// In en, this message translates to:
  /// **'Open request'**
  String get desktopRoomInviteOpenRequest;

  /// No description provided for @desktopRoomInviteOpenRoom.
  ///
  /// In en, this message translates to:
  /// **'Open room'**
  String get desktopRoomInviteOpenRoom;

  /// No description provided for @desktopRoomInviteReplyQuote.
  ///
  /// In en, this message translates to:
  /// **'Invite to «{title}»'**
  String desktopRoomInviteReplyQuote(String title);

  /// No description provided for @desktopRoomSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get desktopRoomSound;

  /// No description provided for @desktopRoomTabInfo.
  ///
  /// In en, this message translates to:
  /// **'Info'**
  String get desktopRoomTabInfo;

  /// No description provided for @desktopRoomTabMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get desktopRoomTabMembers;

  /// No description provided for @desktopRoomTabMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get desktopRoomTabMedia;

  /// No description provided for @desktopRoomTopics.
  ///
  /// In en, this message translates to:
  /// **'TOPICS'**
  String get desktopRoomTopics;

  /// No description provided for @desktopRoomTopicsCount.
  ///
  /// In en, this message translates to:
  /// **'TOPICS · {count}'**
  String desktopRoomTopicsCount(Object count);

  /// No description provided for @desktopRoomDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get desktopRoomDescription;

  /// No description provided for @desktopRoomNotes.
  ///
  /// In en, this message translates to:
  /// **'NOTES'**
  String get desktopRoomNotes;

  /// No description provided for @desktopRoomInformation.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get desktopRoomInformation;

  /// No description provided for @desktopRoomId.
  ///
  /// In en, this message translates to:
  /// **'Room ID'**
  String get desktopRoomId;

  /// No description provided for @desktopRoomInviteLink.
  ///
  /// In en, this message translates to:
  /// **'Invitation link · click to copy'**
  String get desktopRoomInviteLink;

  /// No description provided for @desktopRoomFavouriteHint.
  ///
  /// In en, this message translates to:
  /// **'A tile on the rail and a place at the top of the list'**
  String get desktopRoomFavouriteHint;

  /// No description provided for @desktopRoomArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'Hide the room from the main list'**
  String get desktopRoomArchiveHint;

  /// No description provided for @desktopRoomNoMembers.
  ///
  /// In en, this message translates to:
  /// **'No members'**
  String get desktopRoomNoMembers;

  /// No description provided for @desktopRoomMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} member} other{{count} members}}'**
  String desktopRoomMembersCount(int count);

  /// No description provided for @desktopRoomNobodyFound.
  ///
  /// In en, this message translates to:
  /// **'Nobody found'**
  String get desktopRoomNobodyFound;

  /// No description provided for @desktopRoomMembersUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The member list is unavailable.'**
  String get desktopRoomMembersUnavailable;

  /// No description provided for @desktopRoomInCall.
  ///
  /// In en, this message translates to:
  /// **'IN THE CALL'**
  String get desktopRoomInCall;

  /// No description provided for @desktopRoomOnline.
  ///
  /// In en, this message translates to:
  /// **'ONLINE'**
  String get desktopRoomOnline;

  /// No description provided for @desktopRoomOffline.
  ///
  /// In en, this message translates to:
  /// **'OFFLINE'**
  String get desktopRoomOffline;

  /// No description provided for @desktopRoomShowAllMembers.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get desktopRoomShowAllMembers;

  /// No description provided for @desktopRoomMoreHidden.
  ///
  /// In en, this message translates to:
  /// **'{count} more — use the search above'**
  String desktopRoomMoreHidden(Object count);

  /// No description provided for @desktopRoomSearchMember.
  ///
  /// In en, this message translates to:
  /// **'Search for a member'**
  String get desktopRoomSearchMember;

  /// No description provided for @desktopRoomJoinRequests.
  ///
  /// In en, this message translates to:
  /// **'Join requests'**
  String get desktopRoomJoinRequests;

  /// No description provided for @desktopRoomAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get desktopRoomAccept;

  /// No description provided for @desktopRoomDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get desktopRoomDecline;

  /// No description provided for @desktopRoomRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get desktopRoomRoleOwner;

  /// No description provided for @desktopRoomRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Administrator'**
  String get desktopRoomRoleAdmin;

  /// No description provided for @desktopRoomRoleModerator.
  ///
  /// In en, this message translates to:
  /// **'Moderator'**
  String get desktopRoomRoleModerator;

  /// No description provided for @desktopRoomRoleRestricted.
  ///
  /// In en, this message translates to:
  /// **'Restricted'**
  String get desktopRoomRoleRestricted;

  /// No description provided for @desktopRoomRoleGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get desktopRoomRoleGuest;

  /// No description provided for @desktopContactBlockTitle.
  ///
  /// In en, this message translates to:
  /// **'Block?'**
  String get desktopContactBlockTitle;

  /// No description provided for @desktopContactUnblockTitle.
  ///
  /// In en, this message translates to:
  /// **'Unblock?'**
  String get desktopContactUnblockTitle;

  /// No description provided for @desktopContactBlockBody.
  ///
  /// In en, this message translates to:
  /// **'This person will no longer be able to send you messages or call you.'**
  String get desktopContactBlockBody;

  /// No description provided for @desktopContactUnblockBody.
  ///
  /// In en, this message translates to:
  /// **'This person will be able to reach you again.'**
  String get desktopContactUnblockBody;

  /// No description provided for @desktopContactBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get desktopContactBlock;

  /// No description provided for @desktopContactCallsNotReady.
  ///
  /// In en, this message translates to:
  /// **'The call service is not ready yet'**
  String get desktopContactCallsNotReady;

  /// No description provided for @desktopContactCallInProgress.
  ///
  /// In en, this message translates to:
  /// **'A call is already under way'**
  String get desktopContactCallInProgress;

  /// No description provided for @desktopContactCallFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the call: {error}'**
  String desktopContactCallFailed(Object error);

  /// No description provided for @desktopContactAutoDelete.
  ///
  /// In en, this message translates to:
  /// **'Automatic message deletion'**
  String get desktopContactAutoDelete;

  /// No description provided for @desktopContactAutoDeleteUpdated.
  ///
  /// In en, this message translates to:
  /// **'Automatic deletion was updated'**
  String get desktopContactAutoDeleteUpdated;

  /// No description provided for @desktopContactClearBody.
  ///
  /// In en, this message translates to:
  /// **'Every message of this chat will be deleted on this device.'**
  String get desktopContactClearBody;

  /// No description provided for @desktopContactDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'The chat will be removed from this device entirely.'**
  String get desktopContactDeleteBody;

  /// No description provided for @desktopContactOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get desktopContactOff;

  /// No description provided for @desktopContactDisable.
  ///
  /// In en, this message translates to:
  /// **'Switch off'**
  String get desktopContactDisable;

  /// No description provided for @desktopContactDay1.
  ///
  /// In en, this message translates to:
  /// **'1 day'**
  String get desktopContactDay1;

  /// No description provided for @desktopContactDays7.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get desktopContactDays7;

  /// No description provided for @desktopContactDays30.
  ///
  /// In en, this message translates to:
  /// **'30 days'**
  String get desktopContactDays30;

  /// No description provided for @desktopContactHour1.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get desktopContactHour1;

  /// No description provided for @desktopContactMinutes.
  ///
  /// In en, this message translates to:
  /// **'{value} min'**
  String desktopContactMinutes(Object value);

  /// No description provided for @desktopContactOffline.
  ///
  /// In en, this message translates to:
  /// **'offline'**
  String get desktopContactOffline;

  /// No description provided for @desktopContactSeenAt.
  ///
  /// In en, this message translates to:
  /// **'last seen at {time}'**
  String desktopContactSeenAt(Object time);

  /// No description provided for @desktopContactSeenYesterday.
  ///
  /// In en, this message translates to:
  /// **'last seen yesterday'**
  String get desktopContactSeenYesterday;

  /// No description provided for @desktopContactSeenOn.
  ///
  /// In en, this message translates to:
  /// **'last seen on {date}'**
  String desktopContactSeenOn(Object date);

  /// No description provided for @desktopContactCopyId.
  ///
  /// In en, this message translates to:
  /// **'Copy the ID'**
  String get desktopContactCopyId;

  /// No description provided for @desktopContactCopyIdShort.
  ///
  /// In en, this message translates to:
  /// **'Copy ID'**
  String get desktopContactCopyIdShort;

  /// No description provided for @desktopContactDisappearing.
  ///
  /// In en, this message translates to:
  /// **'Auto-delete on my devices'**
  String get desktopContactDisappearing;

  /// No description provided for @desktopContactDeleteChat.
  ///
  /// In en, this message translates to:
  /// **'Delete the chat'**
  String get desktopContactDeleteChat;

  /// No description provided for @desktopContactCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get desktopContactCall;

  /// No description provided for @desktopContactBlockShort.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get desktopContactBlockShort;

  /// No description provided for @desktopContactSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get desktopContactSecurity;

  /// No description provided for @desktopContactVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify the contact'**
  String get desktopContactVerify;

  /// No description provided for @desktopContactArchiveHint.
  ///
  /// In en, this message translates to:
  /// **'Hide the chat from the main list'**
  String get desktopContactArchiveHint;

  /// No description provided for @desktopThreadMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Message…'**
  String get desktopThreadMessageHint;

  /// No description provided for @desktopThreadPasteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not paste the picture'**
  String get desktopThreadPasteFailed;

  /// No description provided for @desktopThreadNoScheduleEdit.
  ///
  /// In en, this message translates to:
  /// **'An edit cannot be scheduled — it changes something already sent'**
  String get desktopThreadNoScheduleEdit;

  /// No description provided for @desktopThreadWillLeave.
  ///
  /// In en, this message translates to:
  /// **'Will go out {when}'**
  String desktopThreadWillLeave(Object when);

  /// No description provided for @desktopThreadSeconds.
  ///
  /// In en, this message translates to:
  /// **'{value} s'**
  String desktopThreadSeconds(Object value);

  /// No description provided for @desktopThreadMinutes.
  ///
  /// In en, this message translates to:
  /// **'{value} min'**
  String desktopThreadMinutes(Object value);

  /// No description provided for @desktopThreadHours.
  ///
  /// In en, this message translates to:
  /// **'{value} h'**
  String desktopThreadHours(Object value);

  /// No description provided for @desktopThreadDays.
  ///
  /// In en, this message translates to:
  /// **'{value} d'**
  String desktopThreadDays(Object value);

  /// No description provided for @desktopThreadWeeks.
  ///
  /// In en, this message translates to:
  /// **'{value} w'**
  String desktopThreadWeeks(Object value);

  /// No description provided for @desktopThreadSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected: {count}'**
  String desktopThreadSelected(Object count);

  /// No description provided for @desktopThreadDisappearingOn.
  ///
  /// In en, this message translates to:
  /// **'Auto-delete is on — on my devices only'**
  String get desktopThreadDisappearingOn;

  /// No description provided for @desktopThreadCallAction.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get desktopThreadCallAction;

  /// No description provided for @desktopThreadCallRoom.
  ///
  /// In en, this message translates to:
  /// **'Group call'**
  String get desktopThreadCallRoom;

  /// No description provided for @desktopThreadVideoCall.
  ///
  /// In en, this message translates to:
  /// **'Video call'**
  String get desktopThreadVideoCall;

  /// No description provided for @desktopThreadSearchShortcut.
  ///
  /// In en, this message translates to:
  /// **'Search in the chat  Cmd F'**
  String get desktopThreadSearchShortcut;

  /// No description provided for @desktopThreadHideDetails.
  ///
  /// In en, this message translates to:
  /// **'Hide the details'**
  String get desktopThreadHideDetails;

  /// No description provided for @desktopThreadShowDetails.
  ///
  /// In en, this message translates to:
  /// **'Show the details'**
  String get desktopThreadShowDetails;

  /// No description provided for @desktopThreadMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get desktopThreadMore;

  /// No description provided for @desktopThreadPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned message'**
  String get desktopThreadPinned;

  /// No description provided for @desktopThreadNoMatches.
  ///
  /// In en, this message translates to:
  /// **'no matches'**
  String get desktopThreadNoMatches;

  /// No description provided for @desktopThreadSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search in the chat…'**
  String get desktopThreadSearchHint;

  /// No description provided for @desktopThreadPrevMatch.
  ///
  /// In en, this message translates to:
  /// **'Previous (Shift F3)'**
  String get desktopThreadPrevMatch;

  /// No description provided for @desktopThreadNextMatch.
  ///
  /// In en, this message translates to:
  /// **'Next (F3)'**
  String get desktopThreadNextMatch;

  /// No description provided for @desktopThreadCloseEsc.
  ///
  /// In en, this message translates to:
  /// **'Close (Esc)'**
  String get desktopThreadCloseEsc;

  /// No description provided for @desktopThreadNewMessages.
  ///
  /// In en, this message translates to:
  /// **'New messages'**
  String get desktopThreadNewMessages;

  /// No description provided for @desktopThreadUnreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} unread} other{{count} unread}}'**
  String desktopThreadUnreadCount(int count);

  /// No description provided for @desktopThreadToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get desktopThreadToday;

  /// No description provided for @desktopThreadYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get desktopThreadYesterday;

  /// No description provided for @desktopProfileEmojiStatus.
  ///
  /// In en, this message translates to:
  /// **'Emoji status'**
  String get desktopProfileEmojiStatus;

  /// No description provided for @desktopProfileClearStatus.
  ///
  /// In en, this message translates to:
  /// **'Clear the status'**
  String get desktopProfileClearStatus;

  /// No description provided for @desktopProfileEmojiStatusPremiumOnly.
  ///
  /// In en, this message translates to:
  /// **'Emoji status is part of Premium; you can subscribe in the app on your phone'**
  String get desktopProfileEmojiStatusPremiumOnly;

  /// No description provided for @desktopProfileCosmeticPremiumOnly.
  ///
  /// In en, this message translates to:
  /// **'This frame or cover is part of Premium; you can subscribe in the app on your phone'**
  String get desktopProfileCosmeticPremiumOnly;

  /// No description provided for @desktopProfileApplyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not apply: {error}'**
  String desktopProfileApplyFailed(Object error);

  /// No description provided for @desktopProfileAvatarFrame.
  ///
  /// In en, this message translates to:
  /// **'Avatar frame'**
  String get desktopProfileAvatarFrame;

  /// No description provided for @desktopProfileCover.
  ///
  /// In en, this message translates to:
  /// **'Profile cover'**
  String get desktopProfileCover;

  /// No description provided for @desktopProfileNoFrame.
  ///
  /// In en, this message translates to:
  /// **'No frame'**
  String get desktopProfileNoFrame;

  /// No description provided for @desktopProfileNoCover.
  ///
  /// In en, this message translates to:
  /// **'No cover'**
  String get desktopProfileNoCover;

  /// No description provided for @desktopProfileReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the file'**
  String get desktopProfileReadFailed;

  /// No description provided for @desktopProfilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'The profile photo was updated'**
  String get desktopProfilePhotoUpdated;

  /// No description provided for @desktopProfilePhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not update the photo: {error}'**
  String desktopProfilePhotoFailed(Object error);

  /// No description provided for @desktopProfilePhotoRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the photo: {error}'**
  String desktopProfilePhotoRemoveFailed(Object error);

  /// No description provided for @desktopProfileMine.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get desktopProfileMine;

  /// No description provided for @desktopProfileEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get desktopProfileEdit;

  /// No description provided for @desktopProfileName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get desktopProfileName;

  /// No description provided for @desktopProfileChangePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change the photo'**
  String get desktopProfileChangePhoto;

  /// No description provided for @desktopProfileFrameShort.
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get desktopProfileFrameShort;

  /// No description provided for @desktopProfileCoverShort.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get desktopProfileCoverShort;

  /// No description provided for @desktopProfileStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get desktopProfileStatus;

  /// No description provided for @desktopProfileAppearanceHint.
  ///
  /// In en, this message translates to:
  /// **'Theme, accent and chat wallpaper'**
  String get desktopProfileAppearanceHint;

  /// No description provided for @desktopProfileAbout.
  ///
  /// In en, this message translates to:
  /// **'About me'**
  String get desktopProfileAbout;

  /// No description provided for @desktopProfileEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not filled in'**
  String get desktopProfileEmpty;

  /// No description provided for @desktopProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Profile photo'**
  String get desktopProfilePhoto;

  /// No description provided for @desktopProfileReplacePhoto.
  ///
  /// In en, this message translates to:
  /// **'Replace the photo'**
  String get desktopProfileReplacePhoto;

  /// No description provided for @desktopProfilePickPhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get desktopProfilePickPhoto;

  /// No description provided for @desktopProfilePickedHere.
  ///
  /// In en, this message translates to:
  /// **'Chosen on this computer'**
  String get desktopProfilePickedHere;

  /// No description provided for @desktopProfileSyncedWithPhone.
  ///
  /// In en, this message translates to:
  /// **'Synced with the phone'**
  String get desktopProfileSyncedWithPhone;

  /// No description provided for @desktopProfileNotPicked.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get desktopProfileNotPicked;

  /// No description provided for @desktopProfileRemovePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove the photo'**
  String get desktopProfileRemovePhoto;

  /// No description provided for @desktopProfileInitialsStay.
  ///
  /// In en, this message translates to:
  /// **'The initials remain'**
  String get desktopProfileInitialsStay;

  /// No description provided for @desktopAvatarOpen.
  ///
  /// In en, this message translates to:
  /// **'Open photo'**
  String get desktopAvatarOpen;

  /// No description provided for @desktopAvatarCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop photo'**
  String get desktopAvatarCropTitle;

  /// No description provided for @desktopAvatarCropHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the photo; use the mouse wheel to zoom'**
  String get desktopAvatarCropHint;

  /// No description provided for @desktopAvatarRemoveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete photo?'**
  String get desktopAvatarRemoveConfirmTitle;

  /// No description provided for @desktopAvatarRemoveConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The initials will be shown instead of the photo.'**
  String get desktopAvatarRemoveConfirmBody;

  /// No description provided for @desktopAvatarRemoveOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Delete on your phone'**
  String get desktopAvatarRemoveOnPhone;

  /// No description provided for @desktopRoomPhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Group photo updated'**
  String get desktopRoomPhotoUpdated;

  /// No description provided for @desktopRoomPhotoRemoved.
  ///
  /// In en, this message translates to:
  /// **'Group photo removed'**
  String get desktopRoomPhotoRemoved;

  /// No description provided for @desktopRoomPhotoFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not change the group photo: {error}'**
  String desktopRoomPhotoFailed(String error);

  /// No description provided for @desktopProfileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get desktopProfileAccount;

  /// No description provided for @desktopProfileRecovery.
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get desktopProfileRecovery;

  /// No description provided for @desktopProfileRecoveryHint.
  ///
  /// In en, this message translates to:
  /// **'This computer is linked to the phone and keeps no recovery phrase of its own: the backup and the recovery kit bring the account back.'**
  String get desktopProfileRecoveryHint;

  /// No description provided for @desktopProfileDevicesHint.
  ///
  /// In en, this message translates to:
  /// **'Connected computers and phones'**
  String get desktopProfileDevicesHint;

  /// No description provided for @desktopProfileFrameCaps.
  ///
  /// In en, this message translates to:
  /// **'AVATAR FRAME'**
  String get desktopProfileFrameCaps;

  /// No description provided for @desktopGalleryMedia.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get desktopGalleryMedia;

  /// No description provided for @desktopGalleryFiles.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get desktopGalleryFiles;

  /// No description provided for @desktopGalleryLinks.
  ///
  /// In en, this message translates to:
  /// **'Links'**
  String get desktopGalleryLinks;

  /// No description provided for @desktopGalleryNoMedia.
  ///
  /// In en, this message translates to:
  /// **'No media'**
  String get desktopGalleryNoMedia;

  /// No description provided for @desktopGalleryNoFiles.
  ///
  /// In en, this message translates to:
  /// **'No files'**
  String get desktopGalleryNoFiles;

  /// No description provided for @desktopGalleryNoAudio.
  ///
  /// In en, this message translates to:
  /// **'No audio'**
  String get desktopGalleryNoAudio;

  /// No description provided for @desktopGalleryLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load attachments'**
  String get desktopGalleryLoadFailed;

  /// No description provided for @desktopGalleryRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get desktopGalleryRetry;

  /// No description provided for @desktopSendMediaDroppedOnSwitch.
  ///
  /// In en, this message translates to:
  /// **'Files weren\'t sent — the send window closed when the chat changed.'**
  String get desktopSendMediaDroppedOnSwitch;

  /// No description provided for @desktopGalleryNoLinks.
  ///
  /// In en, this message translates to:
  /// **'No links'**
  String get desktopGalleryNoLinks;

  /// No description provided for @desktopGalleryPathCopied.
  ///
  /// In en, this message translates to:
  /// **'The path was copied'**
  String get desktopGalleryPathCopied;

  /// No description provided for @desktopGalleryOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get desktopGalleryOpen;

  /// No description provided for @desktopGalleryView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get desktopGalleryView;

  /// No description provided for @desktopGalleryOpenInSystem.
  ///
  /// In en, this message translates to:
  /// **'Open in the system'**
  String get desktopGalleryOpenInSystem;

  /// No description provided for @desktopGalleryRevealFinder.
  ///
  /// In en, this message translates to:
  /// **'Show in Finder'**
  String get desktopGalleryRevealFinder;

  /// No description provided for @desktopGalleryRevealExplorer.
  ///
  /// In en, this message translates to:
  /// **'Show in Explorer'**
  String get desktopGalleryRevealExplorer;

  /// No description provided for @desktopGalleryOpenFolder.
  ///
  /// In en, this message translates to:
  /// **'Open the folder'**
  String get desktopGalleryOpenFolder;

  /// No description provided for @desktopGalleryCopyPath.
  ///
  /// In en, this message translates to:
  /// **'Copy the path'**
  String get desktopGalleryCopyPath;

  /// No description provided for @desktopGalleryBytes.
  ///
  /// In en, this message translates to:
  /// **'{value} B'**
  String desktopGalleryBytes(Object value);

  /// No description provided for @desktopGalleryZeroBytes.
  ///
  /// In en, this message translates to:
  /// **'0 B'**
  String get desktopGalleryZeroBytes;

  /// No description provided for @desktopOutgoingFolderSingle.
  ///
  /// In en, this message translates to:
  /// **'the folder “{name}” cannot be sent'**
  String desktopOutgoingFolderSingle(Object name);

  /// No description provided for @desktopOutgoingFoldersMany.
  ///
  /// In en, this message translates to:
  /// **'folders cannot be sent'**
  String get desktopOutgoingFoldersMany;

  /// No description provided for @desktopOutgoingTooLargeOne.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is larger than {limit} MB'**
  String desktopOutgoingTooLargeOne(Object name, Object limit);

  /// No description provided for @desktopOutgoingTooLargeMany.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} file is larger than {limit} MB} other{{count} files are larger than {limit} MB}}'**
  String desktopOutgoingTooLargeMany(int count, Object limit);

  /// No description provided for @desktopOutgoingEmptyOne.
  ///
  /// In en, this message translates to:
  /// **'“{name}” is empty'**
  String desktopOutgoingEmptyOne(Object name);

  /// No description provided for @desktopOutgoingEmptyMany.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} file is empty} other{{count} files are empty}}'**
  String desktopOutgoingEmptyMany(int count);

  /// No description provided for @desktopOutgoingUnreadableOne.
  ///
  /// In en, this message translates to:
  /// **'“{name}” could not be read'**
  String desktopOutgoingUnreadableOne(Object name);

  /// No description provided for @desktopOutgoingUnreadableMany.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} file could not be read} other{{count} files could not be read}}'**
  String desktopOutgoingUnreadableMany(int count);

  /// No description provided for @desktopOutgoingSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get desktopOutgoingSending;

  /// No description provided for @desktopOutgoingPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} photos} other{{count} photos}}'**
  String desktopOutgoingPhotos(int count);

  /// No description provided for @desktopOutgoingVideos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} videos} other{{count} videos}}'**
  String desktopOutgoingVideos(int count);

  /// No description provided for @desktopOutgoingMedia.
  ///
  /// In en, this message translates to:
  /// **'{count} media items'**
  String desktopOutgoingMedia(Object count);

  /// No description provided for @desktopOutgoingAudios.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} audio files} other{{count} audio files}}'**
  String desktopOutgoingAudios(int count);

  /// No description provided for @desktopOutgoingFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} files} other{{count} files}}'**
  String desktopOutgoingFiles(int count);

  /// No description provided for @desktopCallsPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick a call on the left'**
  String get desktopCallsPickOne;

  /// No description provided for @desktopCallsPickHint.
  ///
  /// In en, this message translates to:
  /// **'The details and a call-back button will appear here'**
  String get desktopCallsPickHint;

  /// No description provided for @desktopCallsNone.
  ///
  /// In en, this message translates to:
  /// **'No calls yet'**
  String get desktopCallsNone;

  /// No description provided for @desktopCallsNoneHint.
  ///
  /// In en, this message translates to:
  /// **'The history appears after the first call'**
  String get desktopCallsNoneHint;

  /// No description provided for @desktopCallsOutgoing.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get desktopCallsOutgoing;

  /// No description provided for @desktopCallsIncoming.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get desktopCallsIncoming;

  /// No description provided for @desktopCallsGroup.
  ///
  /// In en, this message translates to:
  /// **'group'**
  String get desktopCallsGroup;

  /// No description provided for @desktopCallsVideoKind.
  ///
  /// In en, this message translates to:
  /// **'video'**
  String get desktopCallsVideoKind;

  /// No description provided for @desktopCallsAudioKind.
  ///
  /// In en, this message translates to:
  /// **'audio'**
  String get desktopCallsAudioKind;

  /// No description provided for @desktopCallsMissed.
  ///
  /// In en, this message translates to:
  /// **'missed'**
  String get desktopCallsMissed;

  /// No description provided for @desktopPhotoCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy: {error}'**
  String desktopPhotoCopyFailed(Object error);

  /// No description provided for @desktopPhotoSave.
  ///
  /// In en, this message translates to:
  /// **'Save the photo'**
  String get desktopPhotoSave;

  /// No description provided for @desktopPhotoSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get desktopPhotoSaved;

  /// No description provided for @desktopPhotoRevealFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not show in Finder: {error}'**
  String desktopPhotoRevealFailed(Object error);

  /// No description provided for @desktopPhotoLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load'**
  String get desktopPhotoLoadFailed;

  /// No description provided for @desktopPhotoZoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get desktopPhotoZoomOut;

  /// No description provided for @desktopPhotoZoomReset.
  ///
  /// In en, this message translates to:
  /// **'Reset the zoom'**
  String get desktopPhotoZoomReset;

  /// No description provided for @desktopPhotoZoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get desktopPhotoZoomIn;

  /// No description provided for @desktopPhotoCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get desktopPhotoCopy;

  /// No description provided for @desktopBubbleForwardedFrom.
  ///
  /// In en, this message translates to:
  /// **'Forwarded from {from}'**
  String desktopBubbleForwardedFrom(Object from);

  /// No description provided for @desktopBubbleAudioFile.
  ///
  /// In en, this message translates to:
  /// **'Audio file'**
  String get desktopBubbleAudioFile;

  /// No description provided for @desktopBubbleTranslating.
  ///
  /// In en, this message translates to:
  /// **'Translating…'**
  String get desktopBubbleTranslating;

  /// No description provided for @desktopBubbleTranslation.
  ///
  /// In en, this message translates to:
  /// **'TRANSLATION'**
  String get desktopBubbleTranslation;

  /// No description provided for @desktopBubbleEdited.
  ///
  /// In en, this message translates to:
  /// **'edited'**
  String get desktopBubbleEdited;

  /// No description provided for @desktopBubbleMoreReactions.
  ///
  /// In en, this message translates to:
  /// **'More reactions'**
  String get desktopBubbleMoreReactions;

  /// No description provided for @desktopBubbleRoleOwner.
  ///
  /// In en, this message translates to:
  /// **'owner'**
  String get desktopBubbleRoleOwner;

  /// No description provided for @desktopBubbleRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'admin'**
  String get desktopBubbleRoleAdmin;

  /// No description provided for @desktopBubbleRoleMod.
  ///
  /// In en, this message translates to:
  /// **'mod'**
  String get desktopBubbleRoleMod;

  /// No description provided for @desktopBubbleSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get desktopBubbleSpeed;

  /// No description provided for @desktopSpotlightGoChats.
  ///
  /// In en, this message translates to:
  /// **'Go to chats'**
  String get desktopSpotlightGoChats;

  /// No description provided for @desktopSpotlightGoRooms.
  ///
  /// In en, this message translates to:
  /// **'Go to rooms'**
  String get desktopSpotlightGoRooms;

  /// No description provided for @desktopSpotlightGoContacts.
  ///
  /// In en, this message translates to:
  /// **'Go to contacts'**
  String get desktopSpotlightGoContacts;

  /// No description provided for @desktopSpotlightGoCalls.
  ///
  /// In en, this message translates to:
  /// **'Go to calls'**
  String get desktopSpotlightGoCalls;

  /// No description provided for @desktopSpotlightSelect.
  ///
  /// In en, this message translates to:
  /// **'select'**
  String get desktopSpotlightSelect;

  /// No description provided for @desktopSpotlightOpen.
  ///
  /// In en, this message translates to:
  /// **'open'**
  String get desktopSpotlightOpen;

  /// No description provided for @desktopSpotlightClose.
  ///
  /// In en, this message translates to:
  /// **'close'**
  String get desktopSpotlightClose;

  /// No description provided for @desktopSpotlightRoom.
  ///
  /// In en, this message translates to:
  /// **'Room'**
  String get desktopSpotlightRoom;

  /// No description provided for @desktopSpotlightMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get desktopSpotlightMessage;

  /// No description provided for @desktopSpotlightCommand.
  ///
  /// In en, this message translates to:
  /// **'Command'**
  String get desktopSpotlightCommand;

  /// No description provided for @desktopComposerCancelRec.
  ///
  /// In en, this message translates to:
  /// **'Cancel the recording'**
  String get desktopComposerCancelRec;

  /// No description provided for @desktopComposerRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording  {time}'**
  String desktopComposerRecording(Object time);

  /// No description provided for @desktopComposerSendVoice.
  ///
  /// In en, this message translates to:
  /// **'Send the voice message'**
  String get desktopComposerSendVoice;

  /// No description provided for @desktopComposerAttach.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get desktopComposerAttach;

  /// No description provided for @desktopComposerEmoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji and stickers'**
  String get desktopComposerEmoji;

  /// No description provided for @desktopComposerRecordVoice.
  ///
  /// In en, this message translates to:
  /// **'Record a voice message'**
  String get desktopComposerRecordVoice;

  /// No description provided for @desktopComposerVoiceUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Voice messages can’t be recorded on this computer.'**
  String get desktopComposerVoiceUnsupported;

  /// No description provided for @desktopComposerEnterSends.
  ///
  /// In en, this message translates to:
  /// **'Enter sends · Shift+Enter makes a new line'**
  String get desktopComposerEnterSends;

  /// No description provided for @desktopComposerEnterNewline.
  ///
  /// In en, this message translates to:
  /// **'Enter makes a new line · Shift+Enter sends'**
  String get desktopComposerEnterNewline;

  /// No description provided for @desktopComposerEditing.
  ///
  /// In en, this message translates to:
  /// **'Editing'**
  String get desktopComposerEditing;

  /// No description provided for @desktopComposerReplyTo.
  ///
  /// In en, this message translates to:
  /// **'Reply · {name}'**
  String desktopComposerReplyTo(Object name);

  /// No description provided for @desktopComposerCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get desktopComposerCancelAction;

  /// No description provided for @desktopComposerSendHint.
  ///
  /// In en, this message translates to:
  /// **'Send · Enter\nRight click to send later'**
  String get desktopComposerSendHint;

  /// No description provided for @desktopComposerWriteFirst.
  ///
  /// In en, this message translates to:
  /// **'Write a message first'**
  String get desktopComposerWriteFirst;

  /// No description provided for @desktopComposerToTopic.
  ///
  /// In en, this message translates to:
  /// **'to the topic “{title}”'**
  String desktopComposerToTopic(Object title);

  /// No description provided for @desktopShortcutsNavigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get desktopShortcutsNavigation;

  /// No description provided for @desktopShortcutsTabs.
  ///
  /// In en, this message translates to:
  /// **'Chats · Rooms · Calls · Contacts'**
  String get desktopShortcutsTabs;

  /// No description provided for @desktopShortcutsSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Search chats and messages'**
  String get desktopShortcutsSearchAll;

  /// No description provided for @desktopShortcutsPrevNext.
  ///
  /// In en, this message translates to:
  /// **'Previous / next chat'**
  String get desktopShortcutsPrevNext;

  /// No description provided for @desktopShortcutsInChat.
  ///
  /// In en, this message translates to:
  /// **'In a conversation'**
  String get desktopShortcutsInChat;

  /// No description provided for @desktopShortcutsFindHere.
  ///
  /// In en, this message translates to:
  /// **'Find in this conversation'**
  String get desktopShortcutsFindHere;

  /// No description provided for @desktopShortcutsSend.
  ///
  /// In en, this message translates to:
  /// **'Send (configurable)'**
  String get desktopShortcutsSend;

  /// No description provided for @desktopShortcutsNewline.
  ///
  /// In en, this message translates to:
  /// **'New line'**
  String get desktopShortcutsNewline;

  /// No description provided for @desktopShortcutsPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste an image from the clipboard'**
  String get desktopShortcutsPaste;

  /// No description provided for @desktopShortcutsApp.
  ///
  /// In en, this message translates to:
  /// **'Application'**
  String get desktopShortcutsApp;

  /// No description provided for @desktopShortcutsThisHelp.
  ///
  /// In en, this message translates to:
  /// **'This help'**
  String get desktopShortcutsThisHelp;

  /// No description provided for @desktopShortcutsCloseWindow.
  ///
  /// In en, this message translates to:
  /// **'Close the window or the search'**
  String get desktopShortcutsCloseWindow;

  /// No description provided for @desktopShortcutsTray.
  ///
  /// In en, this message translates to:
  /// **'Minimise to the tray'**
  String get desktopShortcutsTray;

  /// No description provided for @desktopShortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get desktopShortcutsTitle;

  /// No description provided for @desktopShortcutsUnread.
  ///
  /// In en, this message translates to:
  /// **'Previous / next unread chat'**
  String get desktopShortcutsUnread;

  /// No description provided for @desktopShortcutsFolders.
  ///
  /// In en, this message translates to:
  /// **'Previous / next folder'**
  String get desktopShortcutsFolders;

  /// No description provided for @desktopShortcutsMute.
  ///
  /// In en, this message translates to:
  /// **'Mute / unmute the chat'**
  String get desktopShortcutsMute;

  /// No description provided for @desktopShortcutsCloseChat.
  ///
  /// In en, this message translates to:
  /// **'Close the panel, then the chat'**
  String get desktopShortcutsCloseChat;

  /// No description provided for @desktopChatMutedToast.
  ///
  /// In en, this message translates to:
  /// **'Chat muted'**
  String get desktopChatMutedToast;

  /// No description provided for @desktopChatUnmutedToast.
  ///
  /// In en, this message translates to:
  /// **'Chat unmuted'**
  String get desktopChatUnmutedToast;

  /// No description provided for @desktopChatsFolderReadAll.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get desktopChatsFolderReadAll;

  /// No description provided for @desktopMediaCancelSend.
  ///
  /// In en, this message translates to:
  /// **'Cancel the send'**
  String get desktopMediaCancelSend;

  /// Context menu item on an outgoing message that failed to send: send it again.
  ///
  /// In en, this message translates to:
  /// **'Retry sending'**
  String get desktopMenuRetrySend;

  /// Bar above the composer when a recorded voice message failed to send; offers Retry and Delete.
  ///
  /// In en, this message translates to:
  /// **'Voice message not sent'**
  String get desktopVoiceNotSent;

  /// Contacts search: section with people found on the server by username (like the phone).
  ///
  /// In en, this message translates to:
  /// **'Global search'**
  String get desktopContactsGlobalSearch;

  /// Settings sidebar: subtitle of the Network section.
  ///
  /// In en, this message translates to:
  /// **'Proxy, Tor and backup routes to servers'**
  String get desktopSettingsNetworkSubtitle;

  /// Settings search keywords for the Network section, comma-separated.
  ///
  /// In en, this message translates to:
  /// **'network, proxy, socks, tor, orbot, vpn, censorship, mirror, offline, connection'**
  String get desktopSettingsNetworkKeywords;

  /// Button in the Network settings pane: opens the full network screen (same as on the phone).
  ///
  /// In en, this message translates to:
  /// **'Network settings…'**
  String get desktopNetworkOpen;

  /// Dialog title when a secretly://proxy link is opened.
  ///
  /// In en, this message translates to:
  /// **'Use this proxy?'**
  String get desktopProxyLinkTitle;

  /// Body of the proxy-link dialog.
  ///
  /// In en, this message translates to:
  /// **'When the Secretly servers are unreachable directly, the app will go through {host}. The proxy owner cannot read your traffic, but can see that you use Secretly.'**
  String desktopProxyLinkBody(String host);

  /// Confirm button of the proxy-link dialog.
  ///
  /// In en, this message translates to:
  /// **'Use'**
  String get desktopProxyLinkUse;

  /// Call journal filter: only missed calls.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get desktopCallsFilterMissed;

  /// Screen-reader label of the red missed-calls counter in a chat-list row.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} missed call} other{{count} missed calls}}'**
  String desktopChatsMissedCalls(int count);

  /// Warning above the chat list footer when the server says this device was removed from the account.
  ///
  /// In en, this message translates to:
  /// **'This device was disconnected from your account. New messages no longer arrive here. Chats on this device are kept.'**
  String get desktopOwnDeviceRemoved;

  /// Toast when jumping to a replied/pinned message that is not on this device any more.
  ///
  /// In en, this message translates to:
  /// **'Message not found — it may have been deleted'**
  String get desktopThreadMessageGone;

  /// Pinned-messages bar title when a chat has several pins.
  ///
  /// In en, this message translates to:
  /// **'Pinned {index} of {total}'**
  String desktopThreadPinnedOf(int index, int total);

  /// Send-media menu: blur the photos until the recipient taps them.
  ///
  /// In en, this message translates to:
  /// **'Hide with spoiler'**
  String get desktopSendSpoilerOn;

  /// Send-media menu: undo the spoiler option.
  ///
  /// In en, this message translates to:
  /// **'Remove spoiler'**
  String get desktopSendSpoilerOff;

  /// Send-media menu: the recipient can open each photo or video only once.
  ///
  /// In en, this message translates to:
  /// **'View once'**
  String get desktopSendViewOnceOn;

  /// Send-media menu: undo the view-once option.
  ///
  /// In en, this message translates to:
  /// **'Regular view'**
  String get desktopSendViewOnceOff;

  /// Send-media menu: show the caption above the photos.
  ///
  /// In en, this message translates to:
  /// **'Caption above media'**
  String get desktopSendCaptionAbove;

  /// Send-media menu: show the caption below the photos (default).
  ///
  /// In en, this message translates to:
  /// **'Caption below media'**
  String get desktopSendCaptionBelow;

  /// No description provided for @desktopMediaSending.
  ///
  /// In en, this message translates to:
  /// **'Sending…'**
  String get desktopMediaSending;

  /// No description provided for @desktopMediaSendingOf.
  ///
  /// In en, this message translates to:
  /// **'Sending… · {total}'**
  String desktopMediaSendingOf(Object total);

  /// No description provided for @desktopMediaRetryDownload.
  ///
  /// In en, this message translates to:
  /// **'Retry the download'**
  String get desktopMediaRetryDownload;

  /// No description provided for @desktopMediaImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get desktopMediaImage;

  /// No description provided for @desktopMediaDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading… · {size}'**
  String desktopMediaDownloading(Object size);

  /// No description provided for @desktopMediaDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get desktopMediaDownload;

  /// No description provided for @desktopSendAsMedia.
  ///
  /// In en, this message translates to:
  /// **'Send as media'**
  String get desktopSendAsMedia;

  /// No description provided for @desktopSendAsFiles.
  ///
  /// In en, this message translates to:
  /// **'Send as files'**
  String get desktopSendAsFiles;

  /// No description provided for @desktopSendUngroup.
  ///
  /// In en, this message translates to:
  /// **'Do not group'**
  String get desktopSendUngroup;

  /// No description provided for @desktopSendGroup.
  ///
  /// In en, this message translates to:
  /// **'Group'**
  String get desktopSendGroup;

  /// No description provided for @desktopSendAddFiles.
  ///
  /// In en, this message translates to:
  /// **'Add files…'**
  String get desktopSendAddFiles;

  /// No description provided for @desktopSendDropHere.
  ///
  /// In en, this message translates to:
  /// **'Release to add'**
  String get desktopSendDropHere;

  /// No description provided for @desktopSendCloseEsc.
  ///
  /// In en, this message translates to:
  /// **'Close · Esc'**
  String get desktopSendCloseEsc;

  /// No description provided for @desktopSendToDestination.
  ///
  /// In en, this message translates to:
  /// **'to “{destination}”'**
  String desktopSendToDestination(Object destination);

  /// No description provided for @desktopSendCaptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a caption…'**
  String get desktopSendCaptionHint;

  /// No description provided for @desktopSendEmoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get desktopSendEmoji;

  /// No description provided for @desktopSendRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get desktopSendRemove;

  /// No description provided for @desktopSendEnter.
  ///
  /// In en, this message translates to:
  /// **'Send · Enter'**
  String get desktopSendEnter;

  /// No description provided for @desktopSendShiftEnter.
  ///
  /// In en, this message translates to:
  /// **'Send · Shift+Enter'**
  String get desktopSendShiftEnter;

  /// No description provided for @desktopCallCtlShareStop.
  ///
  /// In en, this message translates to:
  /// **'Stop the screen share'**
  String get desktopCallCtlShareStop;

  /// No description provided for @desktopCallCtlShare.
  ///
  /// In en, this message translates to:
  /// **'Screen sharing'**
  String get desktopCallCtlShare;

  /// No description provided for @desktopAbsenceDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} day} other{{count} days}}'**
  String desktopAbsenceDays(int count);

  /// No description provided for @desktopAbsencePastFanout.
  ///
  /// In en, this message translates to:
  /// **'This computer has been out of touch for {days}. In that time senders stopped encrypting messages for it, and part of the history will not arrive here. It is intact on the phone — open the chats you need there and the recent history will follow.'**
  String desktopAbsencePastFanout(Object days);

  /// No description provided for @desktopAbsenceWithinWindow.
  ///
  /// In en, this message translates to:
  /// **'This computer has been out of touch for {days}. Messages are kept on the server for a week, so some of them may not have survived for it. On the phone they are intact.'**
  String desktopAbsenceWithinWindow(Object days);

  /// No description provided for @desktopAbsenceGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get desktopAbsenceGotIt;

  /// No description provided for @desktopNavContacts.
  ///
  /// In en, this message translates to:
  /// **'Contacts'**
  String get desktopNavContacts;

  /// No description provided for @desktopChatNotFound.
  ///
  /// In en, this message translates to:
  /// **'The conversation was not found'**
  String get desktopChatNotFound;

  /// No description provided for @desktopUnreadTitle.
  ///
  /// In en, this message translates to:
  /// **'Secretly — {count} unread'**
  String desktopUnreadTitle(Object count);

  /// No description provided for @desktopRoomsNone.
  ///
  /// In en, this message translates to:
  /// **'No rooms yet'**
  String get desktopRoomsNone;

  /// No description provided for @desktopRoomsNoneHint.
  ///
  /// In en, this message translates to:
  /// **'Create a room on the phone — it will appear here automatically'**
  String get desktopRoomsNoneHint;

  /// No description provided for @desktopRoomsPickOne.
  ///
  /// In en, this message translates to:
  /// **'Pick a room on the left'**
  String get desktopRoomsPickOne;

  /// No description provided for @desktopScheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Send later'**
  String get desktopScheduleTitle;

  /// No description provided for @desktopScheduleInHour.
  ///
  /// In en, this message translates to:
  /// **'In an hour'**
  String get desktopScheduleInHour;

  /// No description provided for @desktopScheduleTonight.
  ///
  /// In en, this message translates to:
  /// **'Today at 19:00'**
  String get desktopScheduleTonight;

  /// No description provided for @desktopScheduleTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow at 9:00'**
  String get desktopScheduleTomorrow;

  /// No description provided for @desktopScheduleInWeek.
  ///
  /// In en, this message translates to:
  /// **'In a week'**
  String get desktopScheduleInWeek;

  /// No description provided for @desktopScheduleTodayAt.
  ///
  /// In en, this message translates to:
  /// **'today at {time}'**
  String desktopScheduleTodayAt(Object time);

  /// No description provided for @desktopScheduleTomorrowAt.
  ///
  /// In en, this message translates to:
  /// **'tomorrow at {time}'**
  String desktopScheduleTomorrowAt(Object time);

  /// No description provided for @desktopScheduleOnAt.
  ///
  /// In en, this message translates to:
  /// **'{date} at {time}'**
  String desktopScheduleOnAt(Object date, Object time);

  /// No description provided for @desktopScheduleHint.
  ///
  /// In en, this message translates to:
  /// **'The message goes out on its own at the chosen time — even with the window closed it will be sent at the next start.'**
  String get desktopScheduleHint;

  /// No description provided for @desktopSchedulePickTime.
  ///
  /// In en, this message translates to:
  /// **'Pick a time…'**
  String get desktopSchedulePickTime;

  /// No description provided for @desktopDevicesSearching.
  ///
  /// In en, this message translates to:
  /// **'Looking for devices…'**
  String get desktopDevicesSearching;

  /// No description provided for @desktopDevicesNoCameras.
  ///
  /// In en, this message translates to:
  /// **'No cameras found. The application may not have been given access to them in the system settings.'**
  String get desktopDevicesNoCameras;

  /// No description provided for @desktopDevicesNoMics.
  ///
  /// In en, this message translates to:
  /// **'No microphones found. The application may not have been given access to them in the system settings.'**
  String get desktopDevicesNoMics;

  /// No description provided for @desktopDevicesOutputHint.
  ///
  /// In en, this message translates to:
  /// **'Where the sound goes is chosen inside the call — by the chevron next to “Microphone”. That is also where the application switches to headphones on its own when they are plugged in.'**
  String get desktopDevicesOutputHint;

  /// No description provided for @desktopDevicesSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'As chosen in the system'**
  String get desktopDevicesSystemDefault;

  /// No description provided for @desktopRailSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings   Cmd ,'**
  String get desktopRailSettings;

  /// No description provided for @desktopRailConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get desktopRailConnected;

  /// No description provided for @desktopRailConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get desktopRailConnecting;

  /// No description provided for @desktopRailOffline.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get desktopRailOffline;

  /// No description provided for @desktopRailProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile   Cmd P   ·   {status}'**
  String desktopRailProfile(Object status);

  /// No description provided for @desktopEmojiSmileys.
  ///
  /// In en, this message translates to:
  /// **'Smileys and emotion'**
  String get desktopEmojiSmileys;

  /// No description provided for @desktopEmojiPeople.
  ///
  /// In en, this message translates to:
  /// **'People and body'**
  String get desktopEmojiPeople;

  /// No description provided for @desktopEmojiNature.
  ///
  /// In en, this message translates to:
  /// **'Nature'**
  String get desktopEmojiNature;

  /// No description provided for @desktopEmojiFood.
  ///
  /// In en, this message translates to:
  /// **'Food and drink'**
  String get desktopEmojiFood;

  /// No description provided for @desktopEmojiTravel.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get desktopEmojiTravel;

  /// No description provided for @desktopEmojiActivities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get desktopEmojiActivities;

  /// No description provided for @desktopEmojiObjects.
  ///
  /// In en, this message translates to:
  /// **'Objects'**
  String get desktopEmojiObjects;

  /// No description provided for @desktopEmojiSymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols'**
  String get desktopEmojiSymbols;

  /// No description provided for @desktopEmojiFlags.
  ///
  /// In en, this message translates to:
  /// **'Flags'**
  String get desktopEmojiFlags;

  /// No description provided for @desktopEmojiOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get desktopEmojiOther;

  /// No description provided for @desktopLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Secretly is locked'**
  String get desktopLockedTitle;

  /// No description provided for @desktopLockedTouchIdPrompt.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity with Touch ID to continue.'**
  String get desktopLockedTouchIdPrompt;

  /// No description provided for @desktopLockedPasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'Confirm with your device password to continue.'**
  String get desktopLockedPasswordPrompt;

  /// No description provided for @desktopLockedUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get desktopLockedUnlock;

  /// No description provided for @desktopLockedWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation…'**
  String get desktopLockedWaiting;

  /// No description provided for @desktopLockedFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not confirm your identity.'**
  String get desktopLockedFailed;

  /// No description provided for @desktopLockedNoService.
  ///
  /// In en, this message translates to:
  /// **'The identity service is unavailable on this computer. Restart Secretly or the computer. If that doesn\'t help, write to support from your phone.'**
  String get desktopLockedNoService;

  /// No description provided for @desktopEmojiTabEmoji.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get desktopEmojiTabEmoji;

  /// No description provided for @desktopEmojiTabStickers.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get desktopEmojiTabStickers;

  /// No description provided for @desktopEmojiRecents.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get desktopEmojiRecents;

  /// No description provided for @desktopEmojiNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get desktopEmojiNothingFound;

  /// No description provided for @desktopEmojiSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search emoji'**
  String get desktopEmojiSearchHint;

  /// No description provided for @desktopStickersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search stickers'**
  String get desktopStickersSearchHint;

  /// No description provided for @desktopGifSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search GIFs'**
  String get desktopGifSearchHint;

  /// No description provided for @desktopGifUnavailable.
  ///
  /// In en, this message translates to:
  /// **'GIFs aren\'t available in this window'**
  String get desktopGifUnavailable;

  /// No description provided for @desktopStickerPacksSoon.
  ///
  /// In en, this message translates to:
  /// **'Sticker packs coming soon'**
  String get desktopStickerPacksSoon;

  /// No description provided for @desktopCallFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get desktopCallFullscreen;

  /// No description provided for @desktopCallPinWindow.
  ///
  /// In en, this message translates to:
  /// **'Keep on top of other windows'**
  String get desktopCallPinWindow;

  /// No description provided for @desktopCallUnpinWindow.
  ///
  /// In en, this message translates to:
  /// **'Stop keeping on top'**
  String get desktopCallUnpinWindow;

  /// No description provided for @desktopCallsOwnWindow.
  ///
  /// In en, this message translates to:
  /// **'Call in a separate window'**
  String get desktopCallsOwnWindow;

  /// No description provided for @desktopCallsOwnWindowHint.
  ///
  /// In en, this message translates to:
  /// **'The call opens in its own window: move it to another screen or keep it on top of other apps.'**
  String get desktopCallsOwnWindowHint;

  /// No description provided for @desktopCallExitFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Exit full screen'**
  String get desktopCallExitFullscreen;

  /// No description provided for @desktopCallDialing.
  ///
  /// In en, this message translates to:
  /// **'Calling…'**
  String get desktopCallDialing;

  /// No description provided for @desktopCallEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get desktopCallEnded;

  /// No description provided for @desktopCallEncryptedFor.
  ///
  /// In en, this message translates to:
  /// **'Encrypted · {duration}'**
  String desktopCallEncryptedFor(Object duration);

  /// No description provided for @desktopCallReturn.
  ///
  /// In en, this message translates to:
  /// **'Return'**
  String get desktopCallReturn;

  /// No description provided for @desktopCallInProgress.
  ///
  /// In en, this message translates to:
  /// **'Call in progress'**
  String get desktopCallInProgress;

  /// No description provided for @desktopCallInProgressWith.
  ///
  /// In en, this message translates to:
  /// **'Call in progress · {title}'**
  String desktopCallInProgressWith(Object title);

  /// No description provided for @desktopCallAnswer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get desktopCallAnswer;

  /// No description provided for @desktopCallAnswerVideo.
  ///
  /// In en, this message translates to:
  /// **'Answer with video'**
  String get desktopCallAnswerVideo;

  /// No description provided for @desktopCallAnswerText.
  ///
  /// In en, this message translates to:
  /// **'By text'**
  String get desktopCallAnswerText;

  /// No description provided for @desktopTimeYesterday.
  ///
  /// In en, this message translates to:
  /// **'yesterday'**
  String get desktopTimeYesterday;

  /// No description provided for @desktopForwardTitle.
  ///
  /// In en, this message translates to:
  /// **'Forward to…'**
  String get desktopForwardTitle;

  /// No description provided for @desktopForwardSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search chats and rooms'**
  String get desktopForwardSearchHint;

  /// No description provided for @desktopForwardNoChats.
  ///
  /// In en, this message translates to:
  /// **'No chats available'**
  String get desktopForwardNoChats;

  /// No description provided for @desktopForwardKindDirect.
  ///
  /// In en, this message translates to:
  /// **'Direct chat'**
  String get desktopForwardKindDirect;

  /// No description provided for @desktopContactsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search contacts'**
  String get desktopContactsSearchHint;

  /// No description provided for @desktopContactsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one yet. Add a contact by ID or invite link.'**
  String get desktopContactsEmpty;

  /// No description provided for @desktopContactsNothingFor.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”.'**
  String desktopContactsNothingFor(Object query);

  /// No description provided for @desktopContactsPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a contact'**
  String get desktopContactsPick;

  /// No description provided for @desktopContactsCardRight.
  ///
  /// In en, this message translates to:
  /// **'The card will open on the right.'**
  String get desktopContactsCardRight;

  /// No description provided for @desktopContactsWrite.
  ///
  /// In en, this message translates to:
  /// **'Send a message'**
  String get desktopContactsWrite;

  /// No description provided for @desktopVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get desktopVideoTitle;

  /// No description provided for @desktopViewerCloseEsc.
  ///
  /// In en, this message translates to:
  /// **'Close  Esc'**
  String get desktopViewerCloseEsc;

  /// No description provided for @desktopVideoPlayFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not play the video'**
  String get desktopVideoPlayFailed;

  /// No description provided for @desktopKeySpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get desktopKeySpace;

  /// No description provided for @desktopWindowMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimise'**
  String get desktopWindowMinimize;

  /// No description provided for @desktopWindowMaximize.
  ///
  /// In en, this message translates to:
  /// **'Maximise'**
  String get desktopWindowMaximize;

  /// No description provided for @desktopWindowClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get desktopWindowClose;

  /// No description provided for @desktopWindowBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get desktopWindowBack;

  /// No description provided for @desktopWindowForward.
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get desktopWindowForward;

  /// No description provided for @desktopSearchEverything.
  ///
  /// In en, this message translates to:
  /// **'Chats, people, messages, files'**
  String get desktopSearchEverything;

  /// No description provided for @desktopUnitB.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get desktopUnitB;

  /// No description provided for @desktopUnitKb.
  ///
  /// In en, this message translates to:
  /// **'KB'**
  String get desktopUnitKb;

  /// No description provided for @desktopUnitMb.
  ///
  /// In en, this message translates to:
  /// **'MB'**
  String get desktopUnitMb;

  /// No description provided for @desktopUnitGb.
  ///
  /// In en, this message translates to:
  /// **'GB'**
  String get desktopUnitGb;

  /// No description provided for @desktopUnitTb.
  ///
  /// In en, this message translates to:
  /// **'TB'**
  String get desktopUnitTb;

  /// No description provided for @desktopSyncDone.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get desktopSyncDone;

  /// No description provided for @desktopSyncSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get desktopSyncSyncing;

  /// Desktop chat list footer pill while a large backlog of messages is being processed after the app was offline; count = messages still waiting.
  ///
  /// In en, this message translates to:
  /// **'Loading messages · {count}'**
  String desktopSyncLoadingMessages(int count);

  /// No description provided for @desktopSyncReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get desktopSyncReconnecting;

  /// No description provided for @desktopDetailsShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get desktopDetailsShare;

  /// No description provided for @desktopDetailsHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get desktopDetailsHide;

  /// No description provided for @desktopDetailsMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get desktopDetailsMore;

  /// No description provided for @desktopDetailsChangeCover.
  ///
  /// In en, this message translates to:
  /// **'Change cover'**
  String get desktopDetailsChangeCover;

  /// No description provided for @desktopDetailsFrame.
  ///
  /// In en, this message translates to:
  /// **'“{name}” frame'**
  String desktopDetailsFrame(Object name);

  /// No description provided for @desktopApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get desktopApply;

  /// No description provided for @desktopAccentAppliesTo.
  ///
  /// In en, this message translates to:
  /// **'Buttons, selections and rings. The bubble keeps its own style — you pick that below.'**
  String get desktopAccentAppliesTo;

  /// No description provided for @desktopTranslateUnknownSource.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t detect the message language'**
  String get desktopTranslateUnknownSource;

  /// No description provided for @desktopTranslateUnsupported.
  ///
  /// In en, this message translates to:
  /// **'The system translator doesn\'t know this language pair'**
  String get desktopTranslateUnsupported;

  /// No description provided for @desktopTranslateNeedsDownload.
  ///
  /// In en, this message translates to:
  /// **'The language isn’t downloaded. System Settings → General → Language & Region → Translation Languages'**
  String get desktopTranslateNeedsDownload;

  /// No description provided for @desktopTranslateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t translate'**
  String get desktopTranslateFailed;

  /// No description provided for @desktopNewChatSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search contacts'**
  String get desktopNewChatSearchHint;

  /// No description provided for @desktopNewChatNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet'**
  String get desktopNewChatNoContacts;

  /// No description provided for @desktopNewChatNobodyFound.
  ///
  /// In en, this message translates to:
  /// **'Nobody found'**
  String get desktopNewChatNobodyFound;

  /// No description provided for @desktopMentionEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get desktopMentionEveryone;

  /// No description provided for @desktopMentionAdmins.
  ///
  /// In en, this message translates to:
  /// **'Admins'**
  String get desktopMentionAdmins;

  /// No description provided for @desktopMentionEveryoneHint.
  ///
  /// In en, this message translates to:
  /// **'Call everyone in the room'**
  String get desktopMentionEveryoneHint;

  /// No description provided for @desktopMentionAdminsHint.
  ///
  /// In en, this message translates to:
  /// **'Call the owner and admins'**
  String get desktopMentionAdminsHint;

  /// No description provided for @desktopClearForPeer.
  ///
  /// In en, this message translates to:
  /// **'Clear the history on {name}’s side too'**
  String desktopClearForPeer(Object name);

  /// No description provided for @desktopClearForPeerHint.
  ///
  /// In en, this message translates to:
  /// **'Messages will vanish on their device and on all of yours. This cannot be undone.'**
  String get desktopClearForPeerHint;

  /// No description provided for @desktopRoomClearForAll.
  ///
  /// In en, this message translates to:
  /// **'For all room members too'**
  String get desktopRoomClearForAll;

  /// No description provided for @desktopRoomClearForAllHint.
  ///
  /// In en, this message translates to:
  /// **'Messages will disappear for everyone else too. This can’t be undone.'**
  String get desktopRoomClearForAllHint;

  /// No description provided for @desktopGifNoKey.
  ///
  /// In en, this message translates to:
  /// **'GIFs unavailable: this build has no GIPHY key'**
  String get desktopGifNoKey;

  /// No description provided for @desktopGifConnectionLost.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped. Try again'**
  String get desktopGifConnectionLost;

  /// No description provided for @desktopNotesHint.
  ///
  /// In en, this message translates to:
  /// **'What to remember from this conversation…'**
  String get desktopNotesHint;

  /// No description provided for @desktopNotesPrivate.
  ///
  /// In en, this message translates to:
  /// **'Visible only to you. It is never sent, never appears in the conversation and is not part of the backup — it lives on this computer, in the same encrypted database as the messages.'**
  String get desktopNotesPrivate;

  /// No description provided for @desktopEmojiSearchShort.
  ///
  /// In en, this message translates to:
  /// **'Search emoji…'**
  String get desktopEmojiSearchShort;

  /// No description provided for @desktopNotifOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get desktopNotifOpen;

  /// No description provided for @desktopLinkPreviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Link preview…'**
  String get desktopLinkPreviewLoading;

  /// No description provided for @desktopLinkPreviewOff.
  ///
  /// In en, this message translates to:
  /// **'No preview'**
  String get desktopLinkPreviewOff;

  /// No description provided for @desktopDropToSend.
  ///
  /// In en, this message translates to:
  /// **'Drop to send'**
  String get desktopDropToSend;

  /// No description provided for @desktopDropEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Files are encrypted before they are sent'**
  String get desktopDropEncrypted;

  /// No description provided for @desktopDetailsPickChat.
  ///
  /// In en, this message translates to:
  /// **'Pick a chat'**
  String get desktopDetailsPickChat;

  /// No description provided for @desktopDetailsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Details about the person or room\nwill appear here.'**
  String get desktopDetailsEmptyHint;

  /// No description provided for @desktopMemberWrite.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get desktopMemberWrite;

  /// No description provided for @desktopShowPanel.
  ///
  /// In en, this message translates to:
  /// **'Show the panel'**
  String get desktopShowPanel;

  /// No description provided for @desktopHidePanel.
  ///
  /// In en, this message translates to:
  /// **'Hide the panel'**
  String get desktopHidePanel;

  /// No description provided for @desktopNotifOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get desktopNotifOff;

  /// No description provided for @desktopSettingsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Find a setting'**
  String get desktopSettingsSearchHint;

  /// No description provided for @desktopUnlockPrompt.
  ///
  /// In en, this message translates to:
  /// **'Unlock Secretly'**
  String get desktopUnlockPrompt;

  /// No description provided for @desktopEnableLockPrompt.
  ///
  /// In en, this message translates to:
  /// **'Confirm to turn on the Secretly lock'**
  String get desktopEnableLockPrompt;

  /// No description provided for @desktopRoomsNoneHintDot.
  ///
  /// In en, this message translates to:
  /// **'Create a room on your phone — it will show up here by itself.'**
  String get desktopRoomsNoneHintDot;

  /// No description provided for @desktopSplashLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading your profile…'**
  String get desktopSplashLoading;

  /// No description provided for @desktopStartupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Secretly couldn\'t start'**
  String get desktopStartupFailedTitle;

  /// No description provided for @desktopStartupFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Try again. If it happens again, the startup log will help find the cause.'**
  String get desktopStartupFailedBody;

  /// No description provided for @desktopStartupSlowTitle.
  ///
  /// In en, this message translates to:
  /// **'Startup is taking longer than usual'**
  String get desktopStartupSlowTitle;

  /// No description provided for @desktopStartupSlowBody.
  ///
  /// In en, this message translates to:
  /// **'You can keep waiting or start over.'**
  String get desktopStartupSlowBody;

  /// No description provided for @desktopStartupRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get desktopStartupRetry;

  /// No description provided for @desktopStartupOpenLogs.
  ///
  /// In en, this message translates to:
  /// **'Open log folder'**
  String get desktopStartupOpenLogs;

  /// No description provided for @desktopOutgoingOnePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get desktopOutgoingOnePhoto;

  /// No description provided for @desktopOutgoingOneVideo.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get desktopOutgoingOneVideo;

  /// No description provided for @desktopOutgoingOneAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get desktopOutgoingOneAudio;

  /// No description provided for @desktopOutgoingOneFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get desktopOutgoingOneFile;

  /// No description provided for @desktopMenuSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings…'**
  String get desktopMenuSettings;

  /// No description provided for @desktopMenuEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get desktopMenuEdit;

  /// No description provided for @desktopMenuUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get desktopMenuUndo;

  /// No description provided for @desktopMenuRedo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get desktopMenuRedo;

  /// No description provided for @desktopMenuCut.
  ///
  /// In en, this message translates to:
  /// **'Cut'**
  String get desktopMenuCut;

  /// No description provided for @desktopMenuPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get desktopMenuPaste;

  /// No description provided for @desktopMenuSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get desktopMenuSelectAll;

  /// No description provided for @desktopMenuView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get desktopMenuView;

  /// No description provided for @desktopMenuWindow.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get desktopMenuWindow;

  /// No description provided for @desktopMenuHelp.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get desktopMenuHelp;

  /// No description provided for @desktopMenuWebsite.
  ///
  /// In en, this message translates to:
  /// **'Secretly Website'**
  String get desktopMenuWebsite;

  /// No description provided for @desktopContactsAddHint.
  ///
  /// In en, this message translates to:
  /// **'Secretly ID or invite link'**
  String get desktopContactsAddHint;

  /// No description provided for @desktopContactsAdded.
  ///
  /// In en, this message translates to:
  /// **'Contact added'**
  String get desktopContactsAdded;

  /// No description provided for @desktopContactsRenamed.
  ///
  /// In en, this message translates to:
  /// **'Name saved'**
  String get desktopContactsRenamed;

  /// No description provided for @desktopMenuCheckUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for Updates…'**
  String get desktopMenuCheckUpdates;

  /// No description provided for @desktopNotifBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'The system is not showing Secretly notifications'**
  String get desktopNotifBlockedTitle;

  /// No description provided for @desktopNotifBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'The switches below still work, but nothing will be shown: the system is blocking this app’s notifications. The window is often hidden, and a notification is the only way to learn about a new message.'**
  String get desktopNotifBlockedBody;

  /// No description provided for @desktopNotifBlockedAction.
  ///
  /// In en, this message translates to:
  /// **'Open System Settings'**
  String get desktopNotifBlockedAction;

  /// No description provided for @backupPwRequirements.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 ASCII characters, one uppercase letter, and one special character. No leading or trailing spaces.'**
  String get backupPwRequirements;

  /// No description provided for @backupPwTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least {count} characters.'**
  String backupPwTooShort(int count);

  /// No description provided for @backupPwTooLong.
  ///
  /// In en, this message translates to:
  /// **'Password must be no longer than {count} characters.'**
  String backupPwTooLong(int count);

  /// No description provided for @backupPwNonAscii.
  ///
  /// In en, this message translates to:
  /// **'Use only Latin letters, digits, and ASCII symbols.'**
  String get backupPwNonAscii;

  /// No description provided for @backupPwOuterSpace.
  ///
  /// In en, this message translates to:
  /// **'Remove leading or trailing spaces from the password.'**
  String get backupPwOuterSpace;

  /// No description provided for @backupPwNeedUpper.
  ///
  /// In en, this message translates to:
  /// **'Add at least one uppercase A-Z letter.'**
  String get backupPwNeedUpper;

  /// No description provided for @backupPwNeedSpecial.
  ///
  /// In en, this message translates to:
  /// **'Add at least one special character, such as !, #, or ?.'**
  String get backupPwNeedSpecial;

  /// No description provided for @desktopAuthGateTitle.
  ///
  /// In en, this message translates to:
  /// **'Secretly on this computer'**
  String get desktopAuthGateTitle;

  /// No description provided for @desktopAuthGateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how to sign in'**
  String get desktopAuthGateSubtitle;

  /// No description provided for @desktopAuthPhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your phone'**
  String get desktopAuthPhoneTitle;

  /// No description provided for @desktopAuthPhoneBody.
  ///
  /// In en, this message translates to:
  /// **'If Secretly is already on your phone. Chats and contacts will move here.'**
  String get desktopAuthPhoneBody;

  /// No description provided for @desktopAuthCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new account'**
  String get desktopAuthCreateTitle;

  /// No description provided for @desktopAuthCreateBody.
  ///
  /// In en, this message translates to:
  /// **'An account on this computer only. A subscription can be bought only in the phone app.'**
  String get desktopAuthCreateBody;

  /// No description provided for @desktopAuthRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get desktopAuthRestoreTitle;

  /// No description provided for @desktopAuthRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'From a recovery kit or from a backup on the server.'**
  String get desktopAuthRestoreBody;

  /// No description provided for @desktopAuthBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get desktopAuthBack;

  /// No description provided for @desktopAuthNameTitle.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get desktopAuthNameTitle;

  /// No description provided for @desktopAuthNameBody.
  ///
  /// In en, this message translates to:
  /// **'People you write to will see this name. You can change it at any time.'**
  String get desktopAuthNameBody;

  /// No description provided for @desktopAuthCreating.
  ///
  /// In en, this message translates to:
  /// **'Creating the account…'**
  String get desktopAuthCreating;

  /// No description provided for @desktopAuthCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the account: {error}'**
  String desktopAuthCreateFailed(Object error);

  /// No description provided for @desktopAuthCheckClock.
  ///
  /// In en, this message translates to:
  /// **'Check the computer’s clock: the server rejects requests when it is off.'**
  String get desktopAuthCheckClock;

  /// No description provided for @desktopAuthKitTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your recovery kit'**
  String get desktopAuthKitTitle;

  /// No description provided for @desktopAuthKitBody.
  ///
  /// In en, this message translates to:
  /// **'This is the only way back into the account if the computer breaks or is lost. Secretly has no email and no phone number: without the kit nobody can restore the account, including us.'**
  String get desktopAuthKitBody;

  /// No description provided for @desktopAuthKitAction.
  ///
  /// In en, this message translates to:
  /// **'Create the recovery kit'**
  String get desktopAuthKitAction;

  /// No description provided for @desktopAuthKitSaved.
  ///
  /// In en, this message translates to:
  /// **'Kit saved. The account can be restored now.'**
  String get desktopAuthKitSaved;

  /// No description provided for @desktopAuthContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get desktopAuthContinue;

  /// No description provided for @desktopAuthKitOptionTitle.
  ///
  /// In en, this message translates to:
  /// **'I have a recovery kit'**
  String get desktopAuthKitOptionTitle;

  /// No description provided for @desktopAuthKitOptionBody.
  ///
  /// In en, this message translates to:
  /// **'The simplest way: the kit already carries your Secretly ID.'**
  String get desktopAuthKitOptionBody;

  /// No description provided for @desktopAuthKitPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the contents of the kit'**
  String get desktopAuthKitPasteHint;

  /// No description provided for @desktopAuthServerOptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup on the server'**
  String get desktopAuthServerOptionTitle;

  /// No description provided for @desktopAuthServerOptionBody.
  ///
  /// In en, this message translates to:
  /// **'You will need your Secretly ID and the backup password.'**
  String get desktopAuthServerOptionBody;

  /// No description provided for @desktopAuthRestoring.
  ///
  /// In en, this message translates to:
  /// **'Restoring…'**
  String get desktopAuthRestoring;

  /// No description provided for @desktopAuthRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore: {error}'**
  String desktopAuthRestoreFailed(Object error);

  /// No description provided for @desktopAuthBackupNotFound.
  ///
  /// In en, this message translates to:
  /// **'There is no backup on the server for this Secretly ID.'**
  String get desktopAuthBackupNotFound;

  /// No description provided for @desktopGeneralLaunchAtLogin.
  ///
  /// In en, this message translates to:
  /// **'Launch at login'**
  String get desktopGeneralLaunchAtLogin;

  /// No description provided for @desktopGeneralLaunchAtLoginOn.
  ///
  /// In en, this message translates to:
  /// **'Secretly starts on its own and keeps receiving messages'**
  String get desktopGeneralLaunchAtLoginOn;

  /// No description provided for @desktopGeneralLaunchAtLoginOff.
  ///
  /// In en, this message translates to:
  /// **'While Secretly is not running, messages do not reach this computer'**
  String get desktopGeneralLaunchAtLoginOff;

  /// No description provided for @desktopGeneralLaunchNeedsApproval.
  ///
  /// In en, this message translates to:
  /// **'Launch at login is switched off in System Settings, under Login Items'**
  String get desktopGeneralLaunchNeedsApproval;

  /// No description provided for @desktopA11yStatusSending.
  ///
  /// In en, this message translates to:
  /// **'Sending'**
  String get desktopA11yStatusSending;

  /// No description provided for @desktopA11yStatusScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get desktopA11yStatusScheduled;

  /// No description provided for @desktopA11yStatusSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get desktopA11yStatusSent;

  /// No description provided for @desktopA11yStatusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get desktopA11yStatusDelivered;

  /// No description provided for @desktopA11yStatusRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get desktopA11yStatusRead;

  /// No description provided for @desktopA11yStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get desktopA11yStatusFailed;

  /// No description provided for @desktopA11yVoiceProgress.
  ///
  /// In en, this message translates to:
  /// **'Voice message playback'**
  String get desktopA11yVoiceProgress;

  /// No description provided for @desktopViewerPagePrev.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get desktopViewerPagePrev;

  /// No description provided for @desktopViewerPageNext.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get desktopViewerPageNext;

  /// No description provided for @desktopReactionsMore.
  ///
  /// In en, this message translates to:
  /// **'More emoji'**
  String get desktopReactionsMore;

  /// No description provided for @desktopReactionsCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get desktopReactionsCollapse;

  /// No description provided for @desktopThreadScrollToBottom.
  ///
  /// In en, this message translates to:
  /// **'To the latest messages'**
  String get desktopThreadScrollToBottom;

  /// No description provided for @desktopViewerPrev.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get desktopViewerPrev;

  /// No description provided for @desktopViewerNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get desktopViewerNext;

  /// No description provided for @desktopA11yPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get desktopA11yPlay;

  /// No description provided for @desktopA11yPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get desktopA11yPause;

  /// No description provided for @desktopA11yAudioProgress.
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get desktopA11yAudioProgress;

  /// No description provided for @desktopPlayerClose.
  ///
  /// In en, this message translates to:
  /// **'Close player'**
  String get desktopPlayerClose;

  /// No description provided for @desktopPlayerOpenSource.
  ///
  /// In en, this message translates to:
  /// **'Go to message'**
  String get desktopPlayerOpenSource;

  /// No description provided for @desktopPlayerNowPlaying.
  ///
  /// In en, this message translates to:
  /// **'Now playing: {title}'**
  String desktopPlayerNowPlaying(String title);

  /// No description provided for @desktopPlayerPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get desktopPlayerPrevious;

  /// No description provided for @desktopPlayerNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get desktopPlayerNext;

  /// No description provided for @desktopPlayerMore.
  ///
  /// In en, this message translates to:
  /// **'More in this chat'**
  String get desktopPlayerMore;

  /// No description provided for @desktopPlayerSpeed.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get desktopPlayerSpeed;

  /// No description provided for @desktopPlayerSpeedNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get desktopPlayerSpeedNormal;

  /// No description provided for @desktopPlayerVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get desktopPlayerVolume;

  /// No description provided for @desktopUpdateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get desktopUpdateNow;

  /// No description provided for @desktopUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Version {version} is available'**
  String desktopUpdateAvailable(String version);

  /// No description provided for @desktopUpdateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {percent}%'**
  String desktopUpdateDownloading(int percent);

  /// No description provided for @desktopUpdateVerifying.
  ///
  /// In en, this message translates to:
  /// **'Verifying…'**
  String get desktopUpdateVerifying;

  /// No description provided for @desktopUpdateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing…'**
  String get desktopUpdateInstalling;

  /// No description provided for @desktopUpdateManual.
  ///
  /// In en, this message translates to:
  /// **'Download from the site'**
  String get desktopUpdateManual;

  /// No description provided for @desktopUpdateFailedHint.
  ///
  /// In en, this message translates to:
  /// **'The update could not be installed automatically. The installer is on our website.'**
  String get desktopUpdateFailedHint;

  /// No description provided for @desktopCallExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand the call'**
  String get desktopCallExpand;

  /// No description provided for @desktopCallMinimiseHint.
  ///
  /// In en, this message translates to:
  /// **'Minimise to a mini window'**
  String get desktopCallMinimiseHint;

  /// No description provided for @desktopCallOpenChat.
  ///
  /// In en, this message translates to:
  /// **'Minimise the call and open the chat'**
  String get desktopCallOpenChat;

  /// No description provided for @desktopCallScreenShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share the screen'**
  String get desktopCallScreenShareFailed;

  /// No description provided for @desktopCallScreenShareFailedMac.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t share the screen. Allow Secretly to record the screen: System Settings → Privacy & Security → Screen Recording'**
  String get desktopCallScreenShareFailedMac;

  /// No description provided for @desktopCallMediaCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The camera is unavailable — another app is using it or permission is missing in system settings'**
  String get desktopCallMediaCameraUnavailable;

  /// No description provided for @desktopCallMediaMicUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The microphone is unavailable — check the permission in system settings'**
  String get desktopCallMediaMicUnavailable;

  /// No description provided for @desktopCallMediaScreenStopped.
  ///
  /// In en, this message translates to:
  /// **'Screen sharing stopped'**
  String get desktopCallMediaScreenStopped;

  /// No description provided for @desktopCallMediaProblem.
  ///
  /// In en, this message translates to:
  /// **'Audio or video problem: {detail}'**
  String desktopCallMediaProblem(String detail);

  /// No description provided for @desktopCallEndedAfter.
  ///
  /// In en, this message translates to:
  /// **'Call ended · {duration}'**
  String desktopCallEndedAfter(String duration);

  /// No description provided for @desktopCallDirectWith.
  ///
  /// In en, this message translates to:
  /// **'On a call · {name}'**
  String desktopCallDirectWith(String name);

  /// No description provided for @desktopCallLeaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t leave the call: the server didn\'t answer. Try again.'**
  String get desktopCallLeaveFailed;

  /// No description provided for @desktopCallRemoveParticipant.
  ///
  /// In en, this message translates to:
  /// **'Remove from call'**
  String get desktopCallRemoveParticipant;

  /// No description provided for @desktopCallRemoveParticipantTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from the call?'**
  String desktopCallRemoveParticipantTitle(String name);

  /// No description provided for @desktopCallRemoveParticipantBody.
  ///
  /// In en, this message translates to:
  /// **'They will be taken out of the call. They can come back by joining again.'**
  String get desktopCallRemoveParticipantBody;

  /// No description provided for @desktopCallRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t remove from the call'**
  String get desktopCallRemoveFailed;

  /// No description provided for @desktopCallLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the call?'**
  String get desktopCallLeaveTitle;

  /// No description provided for @desktopCallEndForAll.
  ///
  /// In en, this message translates to:
  /// **'End the call for everyone'**
  String get desktopCallEndForAll;

  /// No description provided for @desktopCallEndForAllHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone else will be taken out of the call too.'**
  String get desktopCallEndForAllHint;

  /// No description provided for @desktopCallEndForAllFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t end the call for everyone'**
  String get desktopCallEndForAllFailed;

  /// No description provided for @desktopCallToggleFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t switch it: the server didn\'t answer. Try again.'**
  String get desktopCallToggleFailed;

  /// No description provided for @desktopDiagTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery diagnostics'**
  String get desktopDiagTitle;

  /// No description provided for @desktopDiagHint.
  ///
  /// In en, this message translates to:
  /// **'What to look at when messages are not arriving, and what to send us'**
  String get desktopDiagHint;

  /// No description provided for @desktopDiagQueues.
  ///
  /// In en, this message translates to:
  /// **'QUEUES'**
  String get desktopDiagQueues;

  /// No description provided for @desktopDiagOutbox.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be sent'**
  String get desktopDiagOutbox;

  /// No description provided for @desktopDiagStuck.
  ///
  /// In en, this message translates to:
  /// **'Stuck on arrival'**
  String get desktopDiagStuck;

  /// No description provided for @desktopDiagReceipts.
  ///
  /// In en, this message translates to:
  /// **'Receipts queued'**
  String get desktopDiagReceipts;

  /// No description provided for @desktopDiagNothingStuck.
  ///
  /// In en, this message translates to:
  /// **'Nothing is stuck'**
  String get desktopDiagNothingStuck;

  /// No description provided for @desktopDiagConditions.
  ///
  /// In en, this message translates to:
  /// **'DELIVERY CONDITIONS'**
  String get desktopDiagConditions;

  /// No description provided for @desktopDiagClockOk.
  ///
  /// In en, this message translates to:
  /// **'Computer clock agrees with the server'**
  String get desktopDiagClockOk;

  /// No description provided for @desktopDiagClockSkew.
  ///
  /// In en, this message translates to:
  /// **'Computer clock is off by {delta} — the server may refuse messages'**
  String desktopDiagClockSkew(Object delta);

  /// No description provided for @desktopDiagCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy for support'**
  String get desktopDiagCopy;

  /// No description provided for @desktopAppearanceTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get desktopAppearanceTextSize;

  /// No description provided for @desktopThreadGoToDate.
  ///
  /// In en, this message translates to:
  /// **'Go to date'**
  String get desktopThreadGoToDate;

  /// No description provided for @desktopHotkeyGlobalShow.
  ///
  /// In en, this message translates to:
  /// **'Show Secretly from anywhere'**
  String get desktopHotkeyGlobalShow;

  /// No description provided for @desktopHotkeyGlobalHint.
  ///
  /// In en, this message translates to:
  /// **'Off by default: the shortcut is system-wide and would be taken away from another app'**
  String get desktopHotkeyGlobalHint;

  /// No description provided for @desktopHotkeyGlobalTaken.
  ///
  /// In en, this message translates to:
  /// **'Another app already holds this shortcut'**
  String get desktopHotkeyGlobalTaken;

  /// No description provided for @desktopTrayOpen.
  ///
  /// In en, this message translates to:
  /// **'Open Secretly'**
  String get desktopTrayOpen;

  /// No description provided for @desktopTrayUnread.
  ///
  /// In en, this message translates to:
  /// **'{count} unread'**
  String desktopTrayUnread(int count);

  /// No description provided for @desktopTrayMute.
  ///
  /// In en, this message translates to:
  /// **'Mute notifications'**
  String get desktopTrayMute;

  /// No description provided for @desktopTrayMuteHour.
  ///
  /// In en, this message translates to:
  /// **'For 1 hour'**
  String get desktopTrayMuteHour;

  /// No description provided for @desktopTrayMuteEightHours.
  ///
  /// In en, this message translates to:
  /// **'For 8 hours'**
  String get desktopTrayMuteEightHours;

  /// No description provided for @desktopTrayMuteForever.
  ///
  /// In en, this message translates to:
  /// **'Until I turn them back on'**
  String get desktopTrayMuteForever;

  /// No description provided for @desktopTrayUnmute.
  ///
  /// In en, this message translates to:
  /// **'Turn notifications back on'**
  String get desktopTrayUnmute;

  /// No description provided for @desktopTrayMutedUntil.
  ///
  /// In en, this message translates to:
  /// **'Muted until {time}'**
  String desktopTrayMutedUntil(String time);

  /// No description provided for @desktopTrayQuit.
  ///
  /// In en, this message translates to:
  /// **'Quit Secretly'**
  String get desktopTrayQuit;

  /// No description provided for @desktopTrayHintTitle.
  ///
  /// In en, this message translates to:
  /// **'Secretly keeps running in the background'**
  String get desktopTrayHintTitle;

  /// No description provided for @desktopTrayHintBody.
  ///
  /// In en, this message translates to:
  /// **'Messages and calls will keep arriving. The icon is next to the clock — pin it to keep it in sight.'**
  String get desktopTrayHintBody;

  /// No description provided for @desktopDevicesMicrophone.
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get desktopDevicesMicrophone;

  /// No description provided for @desktopDevicesSpeakers.
  ///
  /// In en, this message translates to:
  /// **'Speakers and headphones'**
  String get desktopDevicesSpeakers;

  /// No description provided for @desktopDevicesNoSpeakers.
  ///
  /// In en, this message translates to:
  /// **'No speakers or headphones found'**
  String get desktopDevicesNoSpeakers;

  /// No description provided for @desktopDevicesCamera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get desktopDevicesCamera;

  /// No description provided for @desktopCallsSystemTitle.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get desktopCallsSystemTitle;

  /// No description provided for @desktopCallsSystemSound.
  ///
  /// In en, this message translates to:
  /// **'System sound settings'**
  String get desktopCallsSystemSound;

  /// No description provided for @desktopCallsSystemSoundHint.
  ///
  /// In en, this message translates to:
  /// **'Volume, the default device and microphone access'**
  String get desktopCallsSystemSoundHint;

  /// No description provided for @desktopCallsOpenSystem.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get desktopCallsOpenSystem;

  /// No description provided for @desktopMicLevel.
  ///
  /// In en, this message translates to:
  /// **'Microphone level'**
  String get desktopMicLevel;

  /// No description provided for @desktopMicLevelHint.
  ///
  /// In en, this message translates to:
  /// **'Say something — the bar should move. The microphone is on only while this section is open, and the sound goes nowhere.'**
  String get desktopMicLevelHint;

  /// No description provided for @desktopMicNeedsAccess.
  ///
  /// In en, this message translates to:
  /// **'The app hasn’t been allowed to use the microphone yet.'**
  String get desktopMicNeedsAccess;

  /// No description provided for @desktopMicAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get desktopMicAllow;

  /// No description provided for @desktopMicNoAccess.
  ///
  /// In en, this message translates to:
  /// **'No access to the microphone. Allow it in the system settings.'**
  String get desktopMicNoAccess;

  /// No description provided for @desktopMicOpenFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t open the microphone. Another app may be using it, or access to it is blocked.'**
  String get desktopMicOpenFailed;

  /// No description provided for @desktopMicSystemFallback.
  ///
  /// In en, this message translates to:
  /// **'The selected microphone couldn’t be opened for the check — showing the system microphone.'**
  String get desktopMicSystemFallback;

  /// No description provided for @desktopMediaOpenPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get desktopMediaOpenPrivacy;

  /// No description provided for @desktopMicTest.
  ///
  /// In en, this message translates to:
  /// **'Test microphone'**
  String get desktopMicTest;

  /// No description provided for @desktopMicTestHint.
  ///
  /// In en, this message translates to:
  /// **'Records 5 seconds and plays them back through the selected speakers.'**
  String get desktopMicTestHint;

  /// No description provided for @desktopMediaCheck.
  ///
  /// In en, this message translates to:
  /// **'Test'**
  String get desktopMediaCheck;

  /// No description provided for @desktopMediaCheckStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get desktopMediaCheckStop;

  /// No description provided for @desktopMicTestRecording.
  ///
  /// In en, this message translates to:
  /// **'Recording — speak… {seconds} s'**
  String desktopMicTestRecording(int seconds);

  /// No description provided for @desktopMicTestPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing the recording…'**
  String get desktopMicTestPlaying;

  /// No description provided for @desktopMediaPlaybackFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t play the sound.'**
  String get desktopMediaPlaybackFailed;

  /// No description provided for @desktopMediaPlaybackSystemOnly.
  ///
  /// In en, this message translates to:
  /// **'The sound played on the system default device: the selected one couldn’t be opened for the check.'**
  String get desktopMediaPlaybackSystemOnly;

  /// No description provided for @desktopMediaBusyInCall.
  ///
  /// In en, this message translates to:
  /// **'A call is in progress — checks are off so they don’t disturb it.'**
  String get desktopMediaBusyInCall;

  /// No description provided for @desktopSpeakerTest.
  ///
  /// In en, this message translates to:
  /// **'Test speakers'**
  String get desktopSpeakerTest;

  /// No description provided for @desktopSpeakerTestHint.
  ///
  /// In en, this message translates to:
  /// **'A short chime on the selected device.'**
  String get desktopSpeakerTestHint;

  /// No description provided for @desktopSpeakerTestPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing…'**
  String get desktopSpeakerTestPlaying;

  /// No description provided for @desktopCameraPreview.
  ///
  /// In en, this message translates to:
  /// **'Check the camera'**
  String get desktopCameraPreview;

  /// No description provided for @desktopCameraPreviewHint.
  ///
  /// In en, this message translates to:
  /// **'The camera turns on only while the preview is shown.'**
  String get desktopCameraPreviewHint;

  /// No description provided for @desktopCameraPreviewShow.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get desktopCameraPreviewShow;

  /// No description provided for @desktopCameraPreviewHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get desktopCameraPreviewHide;

  /// No description provided for @desktopCameraPreviewFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t turn on the camera. Another app may be using it, or access to it is blocked.'**
  String get desktopCameraPreviewFailed;

  /// No description provided for @desktopCameraMirror.
  ///
  /// In en, this message translates to:
  /// **'Mirror my video'**
  String get desktopCameraMirror;

  /// No description provided for @desktopCameraMirrorHint.
  ///
  /// In en, this message translates to:
  /// **'Only on your screen, like in a mirror. Others see you as usual.'**
  String get desktopCameraMirrorHint;

  /// No description provided for @desktopRingtoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Ringtone'**
  String get desktopRingtoneTitle;

  /// No description provided for @desktopRingtoneVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get desktopRingtoneVolume;

  /// No description provided for @desktopRingtoneVolumeHint.
  ///
  /// In en, this message translates to:
  /// **'How loud incoming calls ring on this computer.'**
  String get desktopRingtoneVolumeHint;

  /// No description provided for @desktopRingtoneListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get desktopRingtoneListen;

  /// No description provided for @desktopRingtoneSilent.
  ///
  /// In en, this message translates to:
  /// **'Silent — only the window will show the call.'**
  String get desktopRingtoneSilent;

  /// No description provided for @desktopRoomEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit group'**
  String get desktopRoomEditTitle;

  /// No description provided for @desktopRoomEditName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get desktopRoomEditName;

  /// No description provided for @desktopRoomEditNameHint.
  ///
  /// In en, this message translates to:
  /// **'Group name'**
  String get desktopRoomEditNameHint;

  /// No description provided for @desktopRoomEditNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get desktopRoomEditNameEmpty;

  /// No description provided for @desktopRoomEditDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get desktopRoomEditDescription;

  /// No description provided for @desktopRoomEditDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'What this group is about'**
  String get desktopRoomEditDescriptionHint;

  /// No description provided for @desktopRoomEditPhotoChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose photo…'**
  String get desktopRoomEditPhotoChoose;

  /// No description provided for @desktopRoomEditPhotoRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get desktopRoomEditPhotoRemove;

  /// No description provided for @desktopRoomEditSaved.
  ///
  /// In en, this message translates to:
  /// **'Group updated'**
  String get desktopRoomEditSaved;

  /// No description provided for @desktopRoomPermissionsMenu.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get desktopRoomPermissionsMenu;

  /// No description provided for @desktopRoomPermissionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Member permissions'**
  String get desktopRoomPermissionsTitle;

  /// No description provided for @desktopRoomPermissionsSaved.
  ///
  /// In en, this message translates to:
  /// **'Permissions saved'**
  String get desktopRoomPermissionsSaved;

  /// No description provided for @desktopRoomPermMembersSection.
  ///
  /// In en, this message translates to:
  /// **'What members can do'**
  String get desktopRoomPermMembersSection;

  /// No description provided for @desktopRoomPermSendText.
  ///
  /// In en, this message translates to:
  /// **'Send messages'**
  String get desktopRoomPermSendText;

  /// No description provided for @desktopRoomPermSendMedia.
  ///
  /// In en, this message translates to:
  /// **'Send photos, videos and files'**
  String get desktopRoomPermSendMedia;

  /// No description provided for @desktopRoomPermPin.
  ///
  /// In en, this message translates to:
  /// **'Pin messages'**
  String get desktopRoomPermPin;

  /// No description provided for @desktopRoomPermAddMembers.
  ///
  /// In en, this message translates to:
  /// **'Add members'**
  String get desktopRoomPermAddMembers;

  /// No description provided for @desktopRoomAddMembers.
  ///
  /// In en, this message translates to:
  /// **'Add members'**
  String get desktopRoomAddMembers;

  /// No description provided for @desktopRoomAddMembersSearch.
  ///
  /// In en, this message translates to:
  /// **'Name or Secretly ID'**
  String get desktopRoomAddMembersSearch;

  /// No description provided for @desktopRoomAddMembersAlready.
  ///
  /// In en, this message translates to:
  /// **'Already in the room'**
  String get desktopRoomAddMembersAlready;

  /// No description provided for @desktopRoomAddMembersNone.
  ///
  /// In en, this message translates to:
  /// **'Nobody found'**
  String get desktopRoomAddMembersNone;

  /// No description provided for @desktopRoomAddMembersNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No contacts yet. Invite people with a link.'**
  String get desktopRoomAddMembersNoContacts;

  /// No description provided for @desktopRoomAddMembersAction.
  ///
  /// In en, this message translates to:
  /// **'Add {count}'**
  String desktopRoomAddMembersAction(int count);

  /// No description provided for @desktopRoomMembersAdded.
  ///
  /// In en, this message translates to:
  /// **'Members added: {count}'**
  String desktopRoomMembersAdded(int count);

  /// No description provided for @desktopRoomInviteLinksMenu.
  ///
  /// In en, this message translates to:
  /// **'Invite links'**
  String get desktopRoomInviteLinksMenu;

  /// No description provided for @desktopRoomAuditLog.
  ///
  /// In en, this message translates to:
  /// **'Recent actions'**
  String get desktopRoomAuditLog;

  /// No description provided for @desktopRoomAuditLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing has happened yet'**
  String get desktopRoomAuditLogEmpty;

  /// No description provided for @desktopRoomAuditLogHint.
  ///
  /// In en, this message translates to:
  /// **'Joins, leaves, roles and settings — as this computer has seen them.'**
  String get desktopRoomAuditLogHint;

  /// No description provided for @desktopRoomPermChangeInfo.
  ///
  /// In en, this message translates to:
  /// **'Change name, photo and description'**
  String get desktopRoomPermChangeInfo;

  /// No description provided for @desktopRoomPermChangeTag.
  ///
  /// In en, this message translates to:
  /// **'Change their own tag'**
  String get desktopRoomPermChangeTag;

  /// No description provided for @desktopRoomPermJoinSection.
  ///
  /// In en, this message translates to:
  /// **'Joining'**
  String get desktopRoomPermJoinSection;

  /// No description provided for @desktopRoomPermApproval.
  ///
  /// In en, this message translates to:
  /// **'Join only after approval'**
  String get desktopRoomPermApproval;

  /// No description provided for @desktopRoomPermHistory.
  ///
  /// In en, this message translates to:
  /// **'Chat history for new members'**
  String get desktopRoomPermHistory;

  /// No description provided for @desktopRoomPermHistoryHint.
  ///
  /// In en, this message translates to:
  /// **'New members see messages sent before they joined'**
  String get desktopRoomPermHistoryHint;

  /// No description provided for @desktopRoomPermReactions.
  ///
  /// In en, this message translates to:
  /// **'Reactions'**
  String get desktopRoomPermReactions;

  /// No description provided for @desktopRoomReactionsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get desktopRoomReactionsAll;

  /// No description provided for @desktopRoomReactionsSome.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get desktopRoomReactionsSome;

  /// No description provided for @desktopRoomReactionsNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get desktopRoomReactionsNone;

  /// No description provided for @desktopRoomPermSlowMode.
  ///
  /// In en, this message translates to:
  /// **'Slow mode'**
  String get desktopRoomPermSlowMode;

  /// No description provided for @desktopRoomPermSlowModeHint.
  ///
  /// In en, this message translates to:
  /// **'How often each member can send a message'**
  String get desktopRoomPermSlowModeHint;

  /// No description provided for @desktopRoomSlowOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get desktopRoomSlowOff;

  /// No description provided for @desktopRoomSlowSeconds.
  ///
  /// In en, this message translates to:
  /// **'{count} s'**
  String desktopRoomSlowSeconds(int count);

  /// No description provided for @desktopRoomSlowMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String desktopRoomSlowMinutes(int count);

  /// No description provided for @desktopRoomSlowHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String desktopRoomSlowHours(int count);

  /// No description provided for @desktopRoomDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete group'**
  String get desktopRoomDelete;

  /// No description provided for @desktopRoomDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the group for everyone?'**
  String get desktopRoomDeleteTitle;

  /// No description provided for @desktopRoomDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'“{title}” will disappear for all members together with its messages. This can\'t be undone.'**
  String desktopRoomDeleteBody(String title);

  /// No description provided for @desktopRoomDeleted.
  ///
  /// In en, this message translates to:
  /// **'Group deleted'**
  String get desktopRoomDeleted;

  /// No description provided for @desktopRoomOwnerLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'You own this group'**
  String get desktopRoomOwnerLeaveTitle;

  /// No description provided for @desktopRoomOwnerLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Before leaving, hand the group over to another member — or delete it for everyone.'**
  String get desktopRoomOwnerLeaveBody;

  /// No description provided for @desktopRoomOwnerLeaveNoMembers.
  ///
  /// In en, this message translates to:
  /// **'There is nobody else in the group — it can only be deleted.'**
  String get desktopRoomOwnerLeaveNoMembers;

  /// No description provided for @desktopRoomOwnerLeaveTransfer.
  ///
  /// In en, this message translates to:
  /// **'Hand over and leave'**
  String get desktopRoomOwnerLeaveTransfer;

  /// No description provided for @desktopComposerSendHintShift.
  ///
  /// In en, this message translates to:
  /// **'Send · Shift+Enter\nRight click to send later'**
  String get desktopComposerSendHintShift;

  /// No description provided for @desktopWallpaperUseDefault.
  ///
  /// In en, this message translates to:
  /// **'As in settings'**
  String get desktopWallpaperUseDefault;

  /// No description provided for @desktopWallpaperClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get desktopWallpaperClassic;

  /// No description provided for @desktopWallpaperStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get desktopWallpaperStandard;

  /// No description provided for @desktopWallpaperProfilePhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo {n}'**
  String desktopWallpaperProfilePhoto(int n);

  /// No description provided for @desktopChatWallpaperTitle.
  ///
  /// In en, this message translates to:
  /// **'Chat wallpaper'**
  String get desktopChatWallpaperTitle;

  /// No description provided for @desktopChatWallpaperMenu.
  ///
  /// In en, this message translates to:
  /// **'Chat wallpaper…'**
  String get desktopChatWallpaperMenu;

  /// No description provided for @desktopChatWallpaperSaved.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper set for this chat'**
  String get desktopChatWallpaperSaved;

  /// No description provided for @desktopWallpaperPremiumOnly.
  ///
  /// In en, this message translates to:
  /// **'This wallpaper is part of Premium — the subscription is managed in the phone app'**
  String get desktopWallpaperPremiumOnly;

  /// No description provided for @desktopGeneralStartMinimized.
  ///
  /// In en, this message translates to:
  /// **'Start minimized'**
  String get desktopGeneralStartMinimized;

  /// No description provided for @desktopGeneralStartMinimizedHint.
  ///
  /// In en, this message translates to:
  /// **'At sign-in the window stays closed — Secretly waits in the tray'**
  String get desktopGeneralStartMinimizedHint;

  /// No description provided for @desktopGeneralCloseToTray.
  ///
  /// In en, this message translates to:
  /// **'Close to tray'**
  String get desktopGeneralCloseToTray;

  /// No description provided for @desktopGeneralCloseToTrayOn.
  ///
  /// In en, this message translates to:
  /// **'The close button hides the window — messages and calls keep arriving'**
  String get desktopGeneralCloseToTrayOn;

  /// No description provided for @desktopGeneralCloseToTrayOff.
  ///
  /// In en, this message translates to:
  /// **'The close button quits Secretly — nothing arrives until you open it again'**
  String get desktopGeneralCloseToTrayOff;

  /// No description provided for @desktopGeneralLaunchNeedsApprovalWindows.
  ///
  /// In en, this message translates to:
  /// **'Startup is turned off in Task Manager → Startup apps — turn Secretly on there'**
  String get desktopGeneralLaunchNeedsApprovalWindows;

  /// No description provided for @desktopSupportAttachLog.
  ///
  /// In en, this message translates to:
  /// **'Attach log'**
  String get desktopSupportAttachLog;

  /// No description provided for @desktopSupportLogEmpty.
  ///
  /// In en, this message translates to:
  /// **'The log is empty for now'**
  String get desktopSupportLogEmpty;

  /// No description provided for @desktopDevicesAddComputerTitle.
  ///
  /// In en, this message translates to:
  /// **'Another computer'**
  String get desktopDevicesAddComputerTitle;

  /// No description provided for @desktopDevicesAddComputerHint.
  ///
  /// In en, this message translates to:
  /// **'Computers are linked from the phone. Install Secretly on the other computer and choose “Sign in with your phone” there, then on your phone open Settings → Devices → “Connect device” and scan the QR code that computer shows.'**
  String get desktopDevicesAddComputerHint;

  /// No description provided for @desktopSettingsSignOutBodyOnlyDevice.
  ///
  /// In en, this message translates to:
  /// **'This computer is the only device with this account. After signing out, the account can be brought back only with the recovery kit — without it nobody can restore it, including us. Make sure the kit is saved first.'**
  String get desktopSettingsSignOutBodyOnlyDevice;

  /// No description provided for @desktopSettingsSignOutBodyUnknown.
  ///
  /// In en, this message translates to:
  /// **'The conversations, keys and cache will be removed from this computer. If the account is also on another device, it stays there. If this computer is its only device, the account can be brought back only with the recovery kit.'**
  String get desktopSettingsSignOutBodyUnknown;

  /// No description provided for @desktopPairingRetryIn.
  ///
  /// In en, this message translates to:
  /// **'Next attempt in {seconds} s'**
  String desktopPairingRetryIn(Object seconds);

  /// No description provided for @desktopKitReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your recovery kit is ready'**
  String get desktopKitReadyTitle;

  /// No description provided for @desktopKitReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Keep it outside this computer — on a flash drive, in a password manager or on paper. The kit together with its password opens the account, so store them separately.'**
  String get desktopKitReadyBody;

  /// No description provided for @desktopKitSaveToFile.
  ///
  /// In en, this message translates to:
  /// **'Save to file…'**
  String get desktopKitSaveToFile;

  /// No description provided for @desktopKitSaveDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Save the recovery kit'**
  String get desktopKitSaveDialogTitle;

  /// No description provided for @desktopKitSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to file: {path}'**
  String desktopKitSavedTo(Object path);

  /// No description provided for @desktopKitSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the file: {error}'**
  String desktopKitSaveFailed(Object error);

  /// No description provided for @desktopKitShowQr.
  ///
  /// In en, this message translates to:
  /// **'Show the QR code and text'**
  String get desktopKitShowQr;

  /// No description provided for @desktopKitSavedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'Saved another way'**
  String get desktopKitSavedElsewhere;

  /// No description provided for @desktopKitConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Is the kit really saved?'**
  String get desktopKitConfirmTitle;

  /// No description provided for @desktopKitConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Confirm only if you copied the kit’s text or photographed its QR code and put it somewhere safe outside this computer. Without the kit the account cannot be restored.'**
  String get desktopKitConfirmBody;

  /// No description provided for @desktopKitConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, it’s saved'**
  String get desktopKitConfirmYes;

  /// No description provided for @desktopAuthKitConfirmed.
  ///
  /// In en, this message translates to:
  /// **'You confirmed that the kit is kept in a safe place. The account can be restored with it.'**
  String get desktopAuthKitConfirmed;

  /// No description provided for @desktopAboutSourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get desktopAboutSourceCode;

  /// No description provided for @desktopAboutLicenseLine.
  ///
  /// In en, this message translates to:
  /// **'Licence: GNU AGPL-3.0. Source code: {url}'**
  String desktopAboutLicenseLine(Object url);

  /// No description provided for @desktopProfileLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Open this chat?'**
  String get desktopProfileLinkTitle;

  /// No description provided for @desktopProfileLinkBody.
  ///
  /// In en, this message translates to:
  /// **'The link leads to a chat with {name} ({id}).'**
  String desktopProfileLinkBody(String name, String id);

  /// No description provided for @desktopProfileLinkBodyUnknown.
  ///
  /// In en, this message translates to:
  /// **'The link leads to a chat with the profile {id}.'**
  String desktopProfileLinkBodyUnknown(String id);

  /// No description provided for @desktopProfileLinkOpen.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get desktopProfileLinkOpen;

  /// No description provided for @desktopUpdateAttemptFailed.
  ///
  /// In en, this message translates to:
  /// **'The update wasn\'t installed: {reason}'**
  String desktopUpdateAttemptFailed(String reason);

  /// No description provided for @desktopUpdateFailureDownload.
  ///
  /// In en, this message translates to:
  /// **'the file couldn\'t be downloaded'**
  String get desktopUpdateFailureDownload;

  /// No description provided for @desktopUpdateFailureVerification.
  ///
  /// In en, this message translates to:
  /// **'the downloaded file failed the check and was deleted without being run'**
  String get desktopUpdateFailureVerification;

  /// No description provided for @desktopUpdateFailureLaunch.
  ///
  /// In en, this message translates to:
  /// **'the installer didn\'t start'**
  String get desktopUpdateFailureLaunch;

  /// No description provided for @desktopUpdateFailureNotInstalled.
  ///
  /// In en, this message translates to:
  /// **'the previous version is still running after the installer'**
  String get desktopUpdateFailureNotInstalled;

  /// No description provided for @desktopUpdateRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get desktopUpdateRetry;

  /// No description provided for @desktopRestoreTakeOverTitle.
  ///
  /// In en, this message translates to:
  /// **'This computer will become the device that made the backup'**
  String get desktopRestoreTakeOverTitle;

  /// No description provided for @desktopRestoreTakeOverBody.
  ///
  /// In en, this message translates to:
  /// **'The backup was made by another device — for example, your phone. After restoring, this computer takes that device\'s place. If that device is still in use, messages will reach only one of the two, and the other may stop decrypting chats or lose its connection to the server. Restore this way only if that device is gone. To use the computer alongside your phone, go back and link it with a QR code instead.'**
  String get desktopRestoreTakeOverBody;

  /// No description provided for @desktopRestoreTakeOverConfirm.
  ///
  /// In en, this message translates to:
  /// **'Restore anyway'**
  String get desktopRestoreTakeOverConfirm;

  /// No description provided for @desktopServerBackupReplaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the backup on the server?'**
  String get desktopServerBackupReplaceTitle;

  /// No description provided for @desktopServerBackupReplaceBody.
  ///
  /// In en, this message translates to:
  /// **'The server keeps one backup per account. A backup from this computer replaces the one made by your phone or another device, and the previous one can\'t be brought back. It will contain only the history that is on this computer.'**
  String get desktopServerBackupReplaceBody;

  /// No description provided for @desktopServerBackupReplaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get desktopServerBackupReplaceConfirm;

  /// No description provided for @desktopBackupAutoPasswordMissing.
  ///
  /// In en, this message translates to:
  /// **'no backup password is set'**
  String get desktopBackupAutoPasswordMissing;

  /// No description provided for @desktopBackupAutoPasswordWeak.
  ///
  /// In en, this message translates to:
  /// **'the backup password no longer meets the requirements'**
  String get desktopBackupAutoPasswordWeak;

  /// No description provided for @desktopBackupSetPassword.
  ///
  /// In en, this message translates to:
  /// **'Set the backup password'**
  String get desktopBackupSetPassword;

  /// No description provided for @desktopSupportLogConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Attach the log?'**
  String get desktopSupportLogConfirmTitle;

  /// No description provided for @desktopSupportLogConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{size} of the app\'s service records from recent days. Look at what is in it before attaching: the log goes to support together with your message.'**
  String desktopSupportLogConfirmBody(String size);

  /// No description provided for @desktopSupportLogView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get desktopSupportLogView;

  /// No description provided for @desktopSupportLogAttachConfirm.
  ///
  /// In en, this message translates to:
  /// **'Attach'**
  String get desktopSupportLogAttachConfirm;

  /// No description provided for @desktopSupportLogViewTitle.
  ///
  /// In en, this message translates to:
  /// **'What the log contains'**
  String get desktopSupportLogViewTitle;

  /// No description provided for @desktopDevicesEndNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'the server did not confirm it. Try again later.'**
  String get desktopDevicesEndNotConfirmed;

  /// No description provided for @desktopPrivacyScreenCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'Screen capture protection'**
  String get desktopPrivacyScreenCaptureTitle;

  /// No description provided for @desktopPrivacyScreenCaptureSwitch.
  ///
  /// In en, this message translates to:
  /// **'Hide Secretly windows from screenshots and screen recording'**
  String get desktopPrivacyScreenCaptureSwitch;

  /// No description provided for @desktopPrivacyScreenCaptureHint.
  ///
  /// In en, this message translates to:
  /// **'Screenshots, screen recording and screen sharing — including your own screen sharing in calls — won\'t show what is in Secretly windows. It doesn\'t stop anyone from photographing the screen, and some capture tools or system versions may not honour it.'**
  String get desktopPrivacyScreenCaptureHint;

  /// No description provided for @desktopPrivacyScreenCaptureFailed.
  ///
  /// In en, this message translates to:
  /// **'The system didn\'t accept screen capture protection.'**
  String get desktopPrivacyScreenCaptureFailed;

  /// No description provided for @desktopSoundMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Message sound'**
  String get desktopSoundMessagesTitle;

  /// No description provided for @desktopSoundMessagesHint.
  ///
  /// In en, this message translates to:
  /// **'Plays with message notifications on this computer.'**
  String get desktopSoundMessagesHint;

  /// No description provided for @desktopSoundMutedNote.
  ///
  /// In en, this message translates to:
  /// **'Sound is turned off above — the chosen sound won’t play.'**
  String get desktopSoundMutedNote;

  /// No description provided for @desktopSoundInChatTitle.
  ///
  /// In en, this message translates to:
  /// **'Sound in the open chat'**
  String get desktopSoundInChatTitle;

  /// No description provided for @desktopSoundInChatSwitch.
  ///
  /// In en, this message translates to:
  /// **'New messages in the open chat'**
  String get desktopSoundInChatSwitch;

  /// No description provided for @desktopSoundInChatHint.
  ///
  /// In en, this message translates to:
  /// **'A quiet sound instead of a notification while the chat is open in the active window.'**
  String get desktopSoundInChatHint;

  /// No description provided for @desktopSoundNameBubble.
  ///
  /// In en, this message translates to:
  /// **'Bubble'**
  String get desktopSoundNameBubble;

  /// No description provided for @desktopSoundNameBubbles.
  ///
  /// In en, this message translates to:
  /// **'Bubbles'**
  String get desktopSoundNameBubbles;

  /// No description provided for @desktopSoundNameDrip.
  ///
  /// In en, this message translates to:
  /// **'Drip'**
  String get desktopSoundNameDrip;

  /// No description provided for @desktopSoundNamePing.
  ///
  /// In en, this message translates to:
  /// **'Ping'**
  String get desktopSoundNamePing;

  /// No description provided for @desktopSoundNameSplash.
  ///
  /// In en, this message translates to:
  /// **'Splash'**
  String get desktopSoundNameSplash;

  /// No description provided for @desktopSoundNameDrop.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get desktopSoundNameDrop;

  /// No description provided for @desktopSoundNameTone.
  ///
  /// In en, this message translates to:
  /// **'Tone'**
  String get desktopSoundNameTone;

  /// No description provided for @desktopSoundNameKey.
  ///
  /// In en, this message translates to:
  /// **'Key'**
  String get desktopSoundNameKey;

  /// No description provided for @desktopSoundNameClick.
  ///
  /// In en, this message translates to:
  /// **'Click'**
  String get desktopSoundNameClick;

  /// No description provided for @desktopSoundNameSwitch.
  ///
  /// In en, this message translates to:
  /// **'Switch'**
  String get desktopSoundNameSwitch;

  /// No description provided for @desktopSoundNameMelody.
  ///
  /// In en, this message translates to:
  /// **'Melody'**
  String get desktopSoundNameMelody;

  /// No description provided for @desktopSoundNamePulse.
  ///
  /// In en, this message translates to:
  /// **'Pulse'**
  String get desktopSoundNamePulse;

  /// No description provided for @desktopSoundNameDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get desktopSoundNameDefault;

  /// No description provided for @roomCallE2eeOn.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted'**
  String get roomCallE2eeOn;

  /// No description provided for @roomCallE2eeOnHint.
  ///
  /// In en, this message translates to:
  /// **'Only participants can hear and see this call — not our server.'**
  String get roomCallE2eeOnHint;

  /// No description provided for @roomCallE2eeConnecting.
  ///
  /// In en, this message translates to:
  /// **'Setting up encryption…'**
  String get roomCallE2eeConnecting;

  /// No description provided for @roomCallE2eeFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t turn on encryption. This device can\'t join the call.'**
  String get roomCallE2eeFailed;

  /// No description provided for @roomCallE2eeUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Encrypted group calls aren\'t available on this device yet.'**
  String get roomCallE2eeUnsupported;

  /// No description provided for @roomCallE2eeWaitingKey.
  ///
  /// In en, this message translates to:
  /// **'Waiting for key'**
  String get roomCallE2eeWaitingKey;

  /// No description provided for @roomCallE2eeFailing.
  ///
  /// In en, this message translates to:
  /// **'Can\'t decrypt — they may have an older version'**
  String get roomCallE2eeFailing;

  /// No description provided for @roomCallE2eeUnknownParticipants.
  ///
  /// In en, this message translates to:
  /// **'Unknown participants not heard: {count}'**
  String roomCallE2eeUnknownParticipants(int count);

  /// No description provided for @roomCallOpenBanner.
  ///
  /// In en, this message translates to:
  /// **'Not end-to-end encrypted — our server can see and hear this call'**
  String get roomCallOpenBanner;

  /// No description provided for @roomCallJoinOpenTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a call without encryption?'**
  String get roomCallJoinOpenTitle;

  /// No description provided for @roomCallJoinOpenBody.
  ///
  /// In en, this message translates to:
  /// **'This call isn\'t end-to-end encrypted: it was started in an older version of Secretly. Our server can see and hear it.'**
  String get roomCallJoinOpenBody;

  /// No description provided for @roomCallJoinOpenAction.
  ///
  /// In en, this message translates to:
  /// **'Join anyway'**
  String get roomCallJoinOpenAction;

  /// No description provided for @roomCallStartChoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Start an encrypted call?'**
  String get roomCallStartChoiceTitle;

  /// No description provided for @roomCallStartChoiceBody.
  ///
  /// In en, this message translates to:
  /// **'Older version of Secretly — won\'t be able to join: {names}.'**
  String roomCallStartChoiceBody(String names);

  /// No description provided for @roomCallStartChoiceNotify.
  ///
  /// In en, this message translates to:
  /// **'Tell them in the chat to update'**
  String get roomCallStartChoiceNotify;

  /// No description provided for @roomCallStartEncrypted.
  ///
  /// In en, this message translates to:
  /// **'Start encrypted'**
  String get roomCallStartEncrypted;

  /// No description provided for @roomCallStartOpen.
  ///
  /// In en, this message translates to:
  /// **'Start without encryption'**
  String get roomCallStartOpen;

  /// No description provided for @roomCallUpdateNotice.
  ///
  /// In en, this message translates to:
  /// **'An encrypted call is in progress. Update Secretly to join.'**
  String get roomCallUpdateNotice;

  /// No description provided for @roomCallE2eeScreenShareIos.
  ///
  /// In en, this message translates to:
  /// **'Screen sharing from iPhone isn\'t available in encrypted calls yet'**
  String get roomCallE2eeScreenShareIos;

  /// No description provided for @roomCallFull.
  ///
  /// In en, this message translates to:
  /// **'The encrypted call is full'**
  String get roomCallFull;

  /// No description provided for @roomPrivateTopicNew.
  ///
  /// In en, this message translates to:
  /// **'New topic'**
  String get roomPrivateTopicNew;

  /// No description provided for @roomPrivateTopicOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get roomPrivateTopicOpen;

  /// No description provided for @roomPrivateTopicOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone in the room sees it'**
  String get roomPrivateTopicOpenHint;

  /// No description provided for @roomPrivateTopicClosed.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get roomPrivateTopicClosed;

  /// No description provided for @roomPrivateTopicClosedHint.
  ///
  /// In en, this message translates to:
  /// **'Invited people only. Others won\'t know it exists'**
  String get roomPrivateTopicClosedHint;

  /// No description provided for @roomPrivateTopicTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Topic name'**
  String get roomPrivateTopicTitleHint;

  /// No description provided for @roomPrivateTopicMembers.
  ///
  /// In en, this message translates to:
  /// **'Who to invite'**
  String get roomPrivateTopicMembers;

  /// No description provided for @roomPrivateTopicOnlyYou.
  ///
  /// In en, this message translates to:
  /// **'Just you for now — you can add people later'**
  String get roomPrivateTopicOnlyYou;

  /// No description provided for @roomPrivateTopicCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get roomPrivateTopicCreate;

  /// No description provided for @roomPrivateTopicFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the private topic'**
  String get roomPrivateTopicFailed;

  /// No description provided for @roomPrivateTopicLimit.
  ///
  /// In en, this message translates to:
  /// **'Private topic limit reached: {count}'**
  String roomPrivateTopicLimit(int count);

  /// No description provided for @roomPrivateTopicLabel.
  ///
  /// In en, this message translates to:
  /// **'Private topic'**
  String get roomPrivateTopicLabel;

  /// No description provided for @roomPrivateTopicInRoom.
  ///
  /// In en, this message translates to:
  /// **'Private topic · {room}'**
  String roomPrivateTopicInRoom(String room);

  /// No description provided for @roomPrivateTopicAllowMembers.
  ///
  /// In en, this message translates to:
  /// **'Create private topics'**
  String get roomPrivateTopicAllowMembers;

  /// Space gate screen: prompt above the code field
  ///
  /// In en, this message translates to:
  /// **'Enter your code'**
  String get spaceGateEnterCode;

  /// Space gate screen: the entered code was wrong
  ///
  /// In en, this message translates to:
  /// **'That code did not match. Try again.'**
  String get spaceGateWrongCode;

  /// Space gate screen: lockout countdown, seconds remaining
  ///
  /// In en, this message translates to:
  /// **'Wait {seconds} s'**
  String spaceGateWaitSeconds(int seconds);

  /// Space gate screen: button that submits the code
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get spaceGateUnlock;

  /// Space gate screen: button that unlocks with biometrics
  ///
  /// In en, this message translates to:
  /// **'Use biometrics'**
  String get spaceGateUseBiometrics;

  /// Space gate screen: reason shown by the system biometric prompt
  ///
  /// In en, this message translates to:
  /// **'Unlock Secretly'**
  String get spaceGateBiometricReason;

  /// Title of the screen where the duress code is set (not the real app password)
  ///
  /// In en, this message translates to:
  /// **'Duress code'**
  String get duressSetupTitle;

  /// Explanation on the duress-code setup screen
  ///
  /// In en, this message translates to:
  /// **'This code opens a separate, empty profile instead of yours. It must differ from your real code. Whoever watches you type it sees a freshly installed messenger.'**
  String get duressSetupDescription;

  /// Duress code section: title
  ///
  /// In en, this message translates to:
  /// **'Duress code'**
  String get duressSectionTitle;

  /// Duress code section: subtitle when a duress code is configured
  ///
  /// In en, this message translates to:
  /// **'Set. A second code opens a separate, empty profile.'**
  String get duressSectionSubtitleSet;

  /// Duress code section: subtitle when no duress code is configured
  ///
  /// In en, this message translates to:
  /// **'A second code that opens a separate, empty profile instead of yours.'**
  String get duressSectionSubtitleUnset;

  /// Duress code section: button that changes the existing duress code
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get duressSectionChange;

  /// Duress code section: button that sets up a duress code
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get duressSectionSetUp;

  /// Duress code section: switch that erases the main profile when the duress code is entered
  ///
  /// In en, this message translates to:
  /// **'Erase the main profile when the code is entered'**
  String get duressWipeMainTitle;

  /// Duress code section: warning under the erase-main-profile switch
  ///
  /// In en, this message translates to:
  /// **'Irreversible. Recovery only from a recovery kit or a backup.'**
  String get duressWipeMainSubtitle;

  /// Duress code section: action that removes the duress code
  ///
  /// In en, this message translates to:
  /// **'Remove the duress code'**
  String get duressRemoveCode;

  /// Duress code section: switch that erases everything after N failed unlock attempts
  ///
  /// In en, this message translates to:
  /// **'Erase everything after {attempts} failed attempts'**
  String duressWipeAfterAttemptsTitle(int attempts);

  /// Duress code section: explanation under the erase-after-failed-attempts switch
  ///
  /// In en, this message translates to:
  /// **'Both profiles and the lock itself. A delay already applies after 3 failed attempts.'**
  String get duressWipeAfterAttemptsSubtitle;

  /// Duress code section: footnote on what the duress code does and does not protect against
  ///
  /// In en, this message translates to:
  /// **'Protects against a \"show me your phone\" check, not against device forensics. Biometrics always open the main profile. To return to it from the decoy, close the app and enter your real code.'**
  String get duressSectionFootnote;

  /// Duress code section: generic error when a setting could not be saved
  ///
  /// In en, this message translates to:
  /// **'Could not save.'**
  String get duressSaveFailed;

  /// Network screen: offline message file held nothing new for this device
  ///
  /// In en, this message translates to:
  /// **'No new messages for this device.'**
  String get netSettingsImportNoNewMessages;

  /// Network screen: how many messages an offline message file delivered
  ///
  /// In en, this message translates to:
  /// **'Messages received: {count}'**
  String netSettingsImportReceived(int count);

  /// Network screen: the picked file is not a valid Secretly message file
  ///
  /// In en, this message translates to:
  /// **'This is not a Secretly message file, or it was altered.'**
  String get netSettingsImportNotEnvelopeFile;

  /// Network screen: the picked message file could not be opened
  ///
  /// In en, this message translates to:
  /// **'Could not open the file.'**
  String get netSettingsImportCouldNotOpen;

  /// Network screen: the message file could not be read, with the in-app menu path to open it instead
  ///
  /// In en, this message translates to:
  /// **'Could not read the file. Open it in Secretly: Settings → Without internet → \"Open a message file\".'**
  String get netSettingsImportCouldNotRead;

  /// Network screen: traffic goes straight to the servers
  ///
  /// In en, this message translates to:
  /// **'Direct'**
  String get netSettingsPathDirect;

  /// Network screen: traffic goes through a fallback address
  ///
  /// In en, this message translates to:
  /// **'Via fallback address'**
  String get netSettingsPathFallback;

  /// Network screen: traffic goes through a mirror
  ///
  /// In en, this message translates to:
  /// **'Via mirror'**
  String get netSettingsPathMirror;

  /// Network screen: traffic goes through a CDN
  ///
  /// In en, this message translates to:
  /// **'Via CDN'**
  String get netSettingsPathCdn;

  /// Network screen: traffic goes through a proxy
  ///
  /// In en, this message translates to:
  /// **'Via proxy'**
  String get netSettingsPathProxy;

  /// Network screen: traffic goes through a SOCKS proxy
  ///
  /// In en, this message translates to:
  /// **'Via SOCKS'**
  String get netSettingsPathSocks;

  /// Network screen: traffic goes through Tor
  ///
  /// In en, this message translates to:
  /// **'Via Tor'**
  String get netSettingsPathTor;

  /// Network screen: the proxy field needs a host name
  ///
  /// In en, this message translates to:
  /// **'Enter a host name, for example proxy.example.org'**
  String get netSettingsProxyHostError;

  /// Network screen: the SOCKS field needs a host:port address
  ///
  /// In en, this message translates to:
  /// **'Enter an address like 127.0.0.1:9050'**
  String get netSettingsSocksAddressError;

  /// Network screen: cannot build an offline message file without contacts
  ///
  /// In en, this message translates to:
  /// **'No contacts yet.'**
  String get netSettingsNoContactsYet;

  /// Network screen: header of the sheet that picks who the offline file is for
  ///
  /// In en, this message translates to:
  /// **'Who is the file for'**
  String get netSettingsPickRecipientTitle;

  /// Network screen: no recent messages for the picked contact
  ///
  /// In en, this message translates to:
  /// **'Nothing to carry to this contact from the last week.'**
  String get netSettingsNothingToCarry;

  /// Network screen: the offline message file could not be created
  ///
  /// In en, this message translates to:
  /// **'Could not create the file.'**
  String get netSettingsCouldNotCreateFile;

  /// Network screen: title
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get netSettingsTitle;

  /// Network screen: current path to the servers
  ///
  /// In en, this message translates to:
  /// **'Path to the servers'**
  String get netSettingsPathToServersTitle;

  /// Network screen: path subtitle when alternative paths are off or unavailable
  ///
  /// In en, this message translates to:
  /// **'Direct. Alternative paths are off or unavailable.'**
  String get netSettingsPathDirectOff;

  /// Network screen: switch that allows alternative paths
  ///
  /// In en, this message translates to:
  /// **'Try alternative paths'**
  String get netSettingsTryAlternativeTitle;

  /// Network screen: what the alternative-paths switch does
  ///
  /// In en, this message translates to:
  /// **'When the direct path is blocked, the app tries fallback addresses, mirrors and proxies on its own. Content stays end-to-end encrypted.'**
  String get netSettingsTryAlternativeSubtitle;

  /// Network screen: volunteer proxy section
  ///
  /// In en, this message translates to:
  /// **'Volunteer proxy'**
  String get netSettingsVolunteerProxyTitle;

  /// Network screen: what a volunteer proxy sees and does not see
  ///
  /// In en, this message translates to:
  /// **'A link like secretly://proxy#host. The proxy owner cannot read your traffic, but can see that you use Secretly.'**
  String get netSettingsVolunteerProxyDescription;

  /// Network screen: SOCKS5 proxy field label
  ///
  /// In en, this message translates to:
  /// **'SOCKS5 (for example Tor via Orbot)'**
  String get netSettingsSocksTitle;

  /// Network screen: action that exports messages to a file
  ///
  /// In en, this message translates to:
  /// **'Send without network'**
  String get netSettingsSendWithoutNetworkTitle;

  /// Network screen: what the offline export file contains
  ///
  /// In en, this message translates to:
  /// **'A file with your encrypted messages to a contact from the last week. Pass it on any way — USB stick, Bluetooth, another messenger.'**
  String get netSettingsSendWithoutNetworkSubtitle;

  /// Network screen: action that imports messages from a file
  ///
  /// In en, this message translates to:
  /// **'Open a message file'**
  String get netSettingsOpenMessageFileTitle;

  /// Network screen: what the offline import accepts
  ///
  /// In en, this message translates to:
  /// **'A .secretly file from a contact. Messages for other devices and ones you already have are skipped.'**
  String get netSettingsOpenMessageFileSubtitle;

  /// Network screen: switch for anonymous delivery reports
  ///
  /// In en, this message translates to:
  /// **'Anonymous delivery reports'**
  String get netSettingsDeliveryReportsTitle;

  /// Network screen: what an anonymous delivery report contains
  ///
  /// In en, this message translates to:
  /// **'Once a day: platform, network type, which path worked and which failed, country from the system language. No identifiers, no addresses.'**
  String get netSettingsDeliveryReportsSubtitle;

  /// Network screen: action that points the SOCKS proxy at Orbot
  ///
  /// In en, this message translates to:
  /// **'Route through Orbot (Tor)'**
  String get netSettingsOrbotTitle;

  /// Network screen: what the Orbot action does and its limit
  ///
  /// In en, this message translates to:
  /// **'Fills in the SOCKS address of Orbot, 127.0.0.1:9050. Install Orbot and start it; Secretly cannot check whether it is running.'**
  String get netSettingsOrbotSubtitle;

  /// Network screen: confirmation after the Orbot address was filled in
  ///
  /// In en, this message translates to:
  /// **'SOCKS address set to Orbot. Start Orbot, then come back.'**
  String get netSettingsOrbotDone;

  /// Network screen: switch that allows Tor as the last resort
  ///
  /// In en, this message translates to:
  /// **'Tor as the last resort'**
  String get netSettingsTorTitle;

  /// Network screen: cost of using Tor
  ///
  /// In en, this message translates to:
  /// **'Slower and uses more battery; used only when everything else is blocked.'**
  String get netSettingsTorSubtitle;

  /// Social recovery: guardians section title
  ///
  /// In en, this message translates to:
  /// **'Guardians'**
  String get socialRecoveryGuardiansTitle;

  /// Social recovery entry card: what guardians are
  ///
  /// In en, this message translates to:
  /// **'Friends who together can bring your profile back if your phone is lost. Alone, none of them can do anything.'**
  String get socialRecoveryEntryGuardiansSubtitle;

  /// Social recovery entry card: open the guardian helper screen
  ///
  /// In en, this message translates to:
  /// **'Help someone recover'**
  String get socialRecoveryHelpSomeoneTitle;

  /// Social recovery entry card: when the guardian helper screen is for you
  ///
  /// In en, this message translates to:
  /// **'If you are someone\'s guardian.'**
  String get socialRecoveryHelpSomeoneSubtitle;

  /// Social recovery entry card: start recovering your own profile
  ///
  /// In en, this message translates to:
  /// **'Recover my profile'**
  String get socialRecoveryRecoverMineTitle;

  /// Social recovery entry card: when recovering your own profile applies
  ///
  /// In en, this message translates to:
  /// **'On a new phone, with the help of your guardians.'**
  String get socialRecoveryRecoverMineSubtitle;

  /// Guardians setup: at least two guardians must be picked
  ///
  /// In en, this message translates to:
  /// **'Pick at least two guardians.'**
  String get socialRecoveryNeedTwoGuardians;

  /// Guardians setup: the shares could not be sent
  ///
  /// In en, this message translates to:
  /// **'Could not send the shares. Check your connection.'**
  String get socialRecoverySendSharesFailed;

  /// Guardians setup: how splitting the profile between guardians works
  ///
  /// In en, this message translates to:
  /// **'Your profile is split into parts between guardians. To bring it back you need as many of them as you choose. Pick people whose voice you know, and whose safety number you have verified.'**
  String get socialRecoveryOwnerIntro;

  /// Guardians setup: recovery is fully configured
  ///
  /// In en, this message translates to:
  /// **'Recovery is set up'**
  String get socialRecoveryIsSetUp;

  /// Guardians setup: some guardians have not confirmed yet
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmations'**
  String get socialRecoveryWaitingConfirmations;

  /// Guardians setup: how many guardians confirmed and how many are needed
  ///
  /// In en, this message translates to:
  /// **'{accepted} of {total} confirmed. {threshold} needed to recover.'**
  String socialRecoveryConfirmedProgress(int accepted, int total, int threshold);

  /// Guardians setup: this guardian holds a part of the profile
  ///
  /// In en, this message translates to:
  /// **'Holds a part'**
  String get socialRecoveryGuardianHoldsPart;

  /// Guardians setup: the part could not be delivered to this guardian
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get socialRecoveryGuardianNotSent;

  /// Guardians setup: the part was sent and the guardian has not confirmed yet
  ///
  /// In en, this message translates to:
  /// **'Sent, waiting'**
  String get socialRecoveryGuardianSentWaiting;

  /// Guardians setup: how many contacts to pick as guardians
  ///
  /// In en, this message translates to:
  /// **'Pick 2 to {max} contacts'**
  String socialRecoveryPickContacts(int max);

  /// Guardians setup: there are no contacts to pick from
  ///
  /// In en, this message translates to:
  /// **'No contacts yet.'**
  String get socialRecoveryNoContactsYet;

  /// Guardians setup: the chosen recovery threshold
  ///
  /// In en, this message translates to:
  /// **'Guardians needed to recover: {threshold} of {total}'**
  String socialRecoveryThresholdLabel(int threshold, int total);

  /// Guardians setup: colluding guardians could recover the profile without you
  ///
  /// In en, this message translates to:
  /// **'This many guardians, acting together, could recover your profile without you. Avoid people who know each other too closely.'**
  String get socialRecoveryThresholdWarning;

  /// Guardians setup: send the profile parts to the picked guardians
  ///
  /// In en, this message translates to:
  /// **'Send the parts'**
  String get socialRecoverySendParts;

  /// Guardians setup: resend the parts after changing the guardian list
  ///
  /// In en, this message translates to:
  /// **'Update guardians'**
  String get socialRecoveryUpdateGuardians;

  /// Guardians setup: disable social recovery entirely
  ///
  /// In en, this message translates to:
  /// **'Turn recovery off'**
  String get socialRecoveryTurnOff;

  /// Guardian helper: title of the QR scanner for a recovery code
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get socialRecoveryCodeScanTitle;

  /// Guardian helper: the scanned QR code is not a recovery code
  ///
  /// In en, this message translates to:
  /// **'This is not a recovery code.'**
  String get socialRecoveryNotRecoveryCode;

  /// Guardian helper: the clipboard holds no recovery code
  ///
  /// In en, this message translates to:
  /// **'No recovery code in the clipboard.'**
  String get socialRecoveryNoCodeInClipboard;

  /// Guardian helper: the guardian part could not be sent
  ///
  /// In en, this message translates to:
  /// **'Could not send. Check your connection.'**
  String get socialRecoverySendFailed;

  /// Guardian helper screen: title
  ///
  /// In en, this message translates to:
  /// **'Help recover'**
  String get socialRecoveryHelpRecoverTitle;

  /// Guardian helper: nobody has picked you as a guardian yet
  ///
  /// In en, this message translates to:
  /// **'You are not anyone\'s guardian yet. When someone picks you, their name appears here.'**
  String get socialRecoveryNotGuardianYet;

  /// Guardian helper: pick whose recovery you are helping with
  ///
  /// In en, this message translates to:
  /// **'Who are you helping'**
  String get socialRecoveryWhoAreYouHelping;

  /// Guardian helper: how many of this owner's guardians are needed
  ///
  /// In en, this message translates to:
  /// **'{threshold} of {guardians} guardians needed'**
  String socialRecoveryThresholdOfGuardians(int threshold, int guardians);

  /// Guardian helper: scan the owner's recovery QR code
  ///
  /// In en, this message translates to:
  /// **'Scan code'**
  String get socialRecoveryScanCode;

  /// Guardian helper: paste the owner's recovery code from the clipboard
  ///
  /// In en, this message translates to:
  /// **'Paste code'**
  String get socialRecoveryPasteCode;

  /// Guardian helper: header of the voice-verification warning
  ///
  /// In en, this message translates to:
  /// **'Check the words by voice'**
  String get socialRecoveryCheckWordsByVoice;

  /// Guardian helper: why the words must be read out by the owner in person
  ///
  /// In en, this message translates to:
  /// **'Call the person or meet them. Ask them to read the words from their screen. If any word differs, or you are not sure it is them, do not send. This is how an attacker would take over someone\'s profile.'**
  String get socialRecoveryCheckWordsExplanation;

  /// Guardian helper: checkbox confirming the words were heard from the owner
  ///
  /// In en, this message translates to:
  /// **'I heard these words from this person'**
  String get socialRecoveryHeardWordsConfirm;

  /// Guardian helper: the guardian part has been sent
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get socialRecoverySent;

  /// Guardian helper: send your part of the owner's profile
  ///
  /// In en, this message translates to:
  /// **'Send my part'**
  String get socialRecoverySendMyPart;

  /// Recovery request screen: title
  ///
  /// In en, this message translates to:
  /// **'Recover profile'**
  String get socialRecoveryRecoverProfileTitle;

  /// Recovery request: what happens to the profile now open on this phone
  ///
  /// In en, this message translates to:
  /// **'This phone will replace the profile now open on it with your previous profile. Your guardians send their parts, and once there are enough, the app restarts with your profile.'**
  String get socialRecoveryRecoverIntro;

  /// Recovery request: show the recovery code to the guardians
  ///
  /// In en, this message translates to:
  /// **'Show code to guardians'**
  String get socialRecoveryShowCodeToGuardians;

  /// Recovery request: how to pass the code and the words to a guardian
  ///
  /// In en, this message translates to:
  /// **'Show the code to a guardian or send it as text, then read these words to them by voice.'**
  String get socialRecoveryShowCodeHint;

  /// Recovery request: copy the recovery code to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get socialRecoveryCopyCode;

  /// Recovery request: no guardian parts have arrived yet
  ///
  /// In en, this message translates to:
  /// **'Waiting for guardians'**
  String get socialRecoveryWaitingGuardians;

  /// Recovery request: how many guardian parts arrived out of the threshold
  ///
  /// In en, this message translates to:
  /// **'{received} of {threshold} received'**
  String socialRecoveryReceivedProgress(int received, int threshold);

  /// Recovery request: one guardian part failed to authenticate
  ///
  /// In en, this message translates to:
  /// **'One part did not fit. Ask another guardian.'**
  String get socialRecoveryPartDidNotFit;

  /// Recovery request: the profile could not be reassembled, with the raw error code
  ///
  /// In en, this message translates to:
  /// **'Could not assemble the profile ({error}).'**
  String socialRecoveryAssembleFailed(String error);

  /// Recovery request: cancel the pending recovery
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get socialRecoveryCancel;

  /// Title of the shared chat timer setting (messages vanish for everyone)
  ///
  /// In en, this message translates to:
  /// **'Disappearing messages'**
  String get disappearingTitle;

  /// Subtitle when the shared timer is on
  ///
  /// In en, this message translates to:
  /// **'{duration} · for everyone in the chat'**
  String disappearingSubtitleOn(Object duration);

  /// Honest explanation in the timer picker
  ///
  /// In en, this message translates to:
  /// **'Messages are deleted from every participant\'s devices when the time runs out. This does not protect against screenshots or against devices with an old version of the app.'**
  String get disappearingDialogHint;

  /// Picker option to enter a custom duration
  ///
  /// In en, this message translates to:
  /// **'Custom…'**
  String get disappearingCustom;

  /// Title of the custom duration dialog
  ///
  /// In en, this message translates to:
  /// **'Custom time'**
  String get disappearingCustomTitle;

  /// Allowed range in the custom duration dialog
  ///
  /// In en, this message translates to:
  /// **'From {min} to {max}'**
  String disappearingCustomHint(Object min, Object max);

  /// Unit in the custom duration dialog
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get disappearingUnitSeconds;

  /// Unit in the custom duration dialog
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get disappearingUnitMinutes;

  /// Unit in the custom duration dialog
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get disappearingUnitHours;

  /// Unit in the custom duration dialog
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get disappearingUnitDays;

  /// Validation error in the custom duration dialog
  ///
  /// In en, this message translates to:
  /// **'Enter a number within the allowed range'**
  String get disappearingCustomInvalid;

  /// Banner in a chat with the shared timer on
  ///
  /// In en, this message translates to:
  /// **'Disappearing messages: {duration}'**
  String disappearingBannerOn(Object duration);

  /// Warning when a contact device does not understand the timer
  ///
  /// In en, this message translates to:
  /// **'Your contact has an old version of the app — messages will not disappear on their side.'**
  String get disappearingPeerOutdated;

  /// Warning when one of my own devices does not understand the timer
  ///
  /// In en, this message translates to:
  /// **'One of your devices has an old version of the app — messages will not disappear there.'**
  String get disappearingOwnOutdated;

  /// Warning when the relay could not tell whether the contact understands the timer
  ///
  /// In en, this message translates to:
  /// **'Could not check your contact\'s app version.'**
  String get disappearingSupportUnknown;

  /// Tooltip on the timer chip in the chat header
  ///
  /// In en, this message translates to:
  /// **'Disappearing messages — for everyone in the chat'**
  String get disappearingChipTooltip;

  /// Toast after changing the shared timer
  ///
  /// In en, this message translates to:
  /// **'Disappearing messages timer changed'**
  String get disappearingUpdated;

  /// Error after a failed timer change
  ///
  /// In en, this message translates to:
  /// **'Could not change the timer'**
  String get disappearingSetFailed;

  /// Hint when a room member without rights taps the shared timer
  ///
  /// In en, this message translates to:
  /// **'Only the owner and admins can change the timer'**
  String get disappearingAdminOnly;

  /// Warning in a room when some members do not understand the timer
  ///
  /// In en, this message translates to:
  /// **'Some members have an old version of the app — messages will not disappear for them.'**
  String get disappearingRoomOutdated;

  /// Quote placeholder when the replied-to message has disappeared by its timer
  ///
  /// In en, this message translates to:
  /// **'Message disappeared'**
  String get disappearingQuoteGone;

  /// Б3: banner title when a server response failed signature verification (possible interception)
  ///
  /// In en, this message translates to:
  /// **'Server response failed verification'**
  String get serverAuthAlertTitle;

  /// Б3: banner body — what happened, what is still safe, what to do
  ///
  /// In en, this message translates to:
  /// **'Someone between you and the Secretly server may be tampering with data. Your existing chats stay protected and keep working. New contacts and devices won’t be accepted until this clears. Try another network or a proxy.'**
  String get serverAuthAlertBody;

  /// Б3: button that hides the server verification banner
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get serverAuthAlertDismiss;

  /// Heading above the open/closed choice when creating or editing an own sticker pack.
  ///
  /// In en, this message translates to:
  /// **'Who can add this pack'**
  String get stickerPackAccessTitle;

  /// Sticker pack access mode: friends can add the pack (peer-to-peer, no server).
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get stickerPackAccessOpen;

  /// One-line explanation under the Open option.
  ///
  /// In en, this message translates to:
  /// **'People you send a sticker to can add the whole pack. It never goes to the server.'**
  String get stickerPackAccessOpenHint;

  /// Sticker pack access mode: only the author has the pack.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get stickerPackAccessClosed;

  /// Honest explanation under the Closed option: UI restriction, not cryptography.
  ///
  /// In en, this message translates to:
  /// **'Only you have the pack. People will see the stickers you send them but can\'t add the pack. Stickers you send stay on their device anyway — this doesn\'t stop screenshots.'**
  String get stickerPackAccessClosedHint;

  /// Shown when switching an existing pack to Closed.
  ///
  /// In en, this message translates to:
  /// **'Anyone who already added this pack keeps it.'**
  String get stickerPackClosedExistingNote;

  /// Subtitle on a recipient's pack sheet for a closed pack.
  ///
  /// In en, this message translates to:
  /// **'Closed pack'**
  String get stickerPackClosedLabel;

  /// Replaces the Add button on a closed pack.
  ///
  /// In en, this message translates to:
  /// **'The author doesn\'t allow adding this pack'**
  String get stickerPackClosedNote;

  /// Sticker creation source: from a photo.
  ///
  /// In en, this message translates to:
  /// **'From photo'**
  String get stickerCreateFromPhoto;

  /// Sticker creation source: text only.
  ///
  /// In en, this message translates to:
  /// **'Text sticker'**
  String get stickerCreateTextOnly;

  /// Error while creating a sticker.
  ///
  /// In en, this message translates to:
  /// **'Could not create sticker: {error}'**
  String stickerCreateFailed(String error);

  /// Recipient pack sheet: some stickers did not arrive.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} more sticker didn\'t transfer — the author may be on an older app version} other{{count} more stickers didn\'t transfer — the author may be on an older app version}}'**
  String stickerPackMissingNote(int count);

  /// Snackbar after saving a sticker to a pack.
  ///
  /// In en, this message translates to:
  /// **'Sticker added to the pack'**
  String get stickerAddedToPack;

  /// Error while saving a sticker.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save: {error}'**
  String stickerSaveFailed(String error);

  /// Name of the own Favorites sticker pack.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get stickerFavoritesPackTitle;

  /// Snackbar after adding a sticker to Favorites.
  ///
  /// In en, this message translates to:
  /// **'Sticker added to favorites'**
  String get stickerAddedToFavorites;

  /// Animated sticker could not be produced.
  ///
  /// In en, this message translates to:
  /// **'Animation isn\'t available on this device'**
  String get stickerAnimationUnavailable;

  /// Title of the motion-effect picker.
  ///
  /// In en, this message translates to:
  /// **'Choose a motion effect'**
  String get stickerMotionPickTitle;

  /// Motion speed.
  ///
  /// In en, this message translates to:
  /// **'Slow'**
  String get stickerMotionSlow;

  /// Motion speed.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get stickerMotionNormal;

  /// Motion speed.
  ///
  /// In en, this message translates to:
  /// **'Fast'**
  String get stickerMotionFast;

  /// Motion effect.
  ///
  /// In en, this message translates to:
  /// **'Pulse'**
  String get stickerMotionPulse;

  /// Motion effect.
  ///
  /// In en, this message translates to:
  /// **'Bounce'**
  String get stickerMotionBounce;

  /// Motion effect.
  ///
  /// In en, this message translates to:
  /// **'Wobble'**
  String get stickerMotionWobble;

  /// Motion effect.
  ///
  /// In en, this message translates to:
  /// **'Ta-da'**
  String get stickerMotionTada;

  /// Title of the finished-sticker screen.
  ///
  /// In en, this message translates to:
  /// **'Your sticker'**
  String get stickerReadyTitle;

  /// Hint above emoji choices for a new sticker.
  ///
  /// In en, this message translates to:
  /// **'Pick emoji that match this sticker'**
  String get stickerPickEmojiHint;

  /// Action on the finished-sticker screen.
  ///
  /// In en, this message translates to:
  /// **'Send sticker'**
  String get stickerSend;

  /// Progress while the sticker is being animated.
  ///
  /// In en, this message translates to:
  /// **'Animating…'**
  String get stickerAnimating;

  /// Action: pick another motion effect.
  ///
  /// In en, this message translates to:
  /// **'Change motion'**
  String get stickerChangeMotion;

  /// Action: animate the sticker (Premium).
  ///
  /// In en, this message translates to:
  /// **'Animate · Premium'**
  String get stickerAnimatePremium;

  /// Action: save the sticker to Favorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get stickerMakeFavorite;

  /// Action: save the sticker to a pack.
  ///
  /// In en, this message translates to:
  /// **'Add to pack'**
  String get stickerAddToPack;

  /// Back from the pack chooser.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get stickerBack;

  /// Create a new sticker pack.
  ///
  /// In en, this message translates to:
  /// **'New pack'**
  String get stickerNewPack;

  /// Hint in the new-pack dialog.
  ///
  /// In en, this message translates to:
  /// **'Give the pack a name.'**
  String get stickerNewPackHint;

  /// Confirm button in the new-pack dialog.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get stickerCreate;

  /// Sticker editor: cutout found nothing.
  ///
  /// In en, this message translates to:
  /// **'No object found'**
  String get stickerEditorObjectNotFound;

  /// Sticker editor: nothing selected.
  ///
  /// In en, this message translates to:
  /// **'Select an object'**
  String get stickerEditorPickObject;

  /// Sticker editor: text tool / text colour target.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get stickerEditorText;

  /// Sticker editor title while selecting.
  ///
  /// In en, this message translates to:
  /// **'Select the object'**
  String get stickerEditorSelectObject;

  /// The word "sticker" (titles and previews).
  ///
  /// In en, this message translates to:
  /// **'Sticker'**
  String get stickerWord;

  /// Sticker editor tooltip.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get stickerEditorUndo;

  /// Sticker editor tooltip.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get stickerEditorRedo;

  /// Sticker editor tooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get stickerEditorDelete;

  /// Done (sticker editor and pack edit sheet).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get stickerEditorDone;

  /// Text background style.
  ///
  /// In en, this message translates to:
  /// **'No background'**
  String get stickerEditorBgNone;

  /// Text background style.
  ///
  /// In en, this message translates to:
  /// **'Fill'**
  String get stickerEditorBgSolid;

  /// Text background style.
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get stickerEditorBgPill;

  /// Sticker editor: outline tool.
  ///
  /// In en, this message translates to:
  /// **'Outline'**
  String get stickerEditorOutline;

  /// Sticker editor: background tool / colour target.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get stickerEditorBackground;

  /// Sticker editor: run cutout again.
  ///
  /// In en, this message translates to:
  /// **'Cut again'**
  String get stickerEditorRecut;

  /// Sticker editor: cut out the object.
  ///
  /// In en, this message translates to:
  /// **'Cut out object'**
  String get stickerEditorCut;

  /// Sticker editor tab.
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get stickerEditorDraw;

  /// Sticker editor tab.
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get stickerEditorAdjust;

  /// Sticker editor tab.
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get stickerEditorEmoji;

  /// Sticker editor adjustment.
  ///
  /// In en, this message translates to:
  /// **'Exposure'**
  String get stickerEditorExposure;

  /// Sticker editor adjustment.
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get stickerEditorContrast;

  /// Sticker editor adjustment.
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get stickerEditorSaturation;

  /// Sticker editor: several objects found.
  ///
  /// In en, this message translates to:
  /// **'Tap the objects to keep'**
  String get stickerEditorTapObjects;

  /// Sticker editor: one object found.
  ///
  /// In en, this message translates to:
  /// **'Object selected'**
  String get stickerEditorObjectSelected;

  /// Catalog pack install failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to install sticker pack: {error}'**
  String stickerPackInstallFailed(String error);

  /// Catalog pack removal failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove sticker pack: {error}'**
  String stickerPackRemoveFailed(String error);

  /// Confirm removing a catalog pack.
  ///
  /// In en, this message translates to:
  /// **'Remove sticker pack?'**
  String get stickerPackRemoveTitle;

  /// Body of the remove-pack dialog.
  ///
  /// In en, this message translates to:
  /// **'Pack \"{title}\" will stay in the catalog, but its local files will be removed.'**
  String stickerPackRemoveBody(String title);

  /// Confirm button: remove pack.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get stickerPackRemoveAction;

  /// Snackbar after removing a catalog pack.
  ///
  /// In en, this message translates to:
  /// **'Removed \"{title}\" from this device.'**
  String stickerPackRemovedSnack(String title);

  /// Small "edit" link next to an own pack.
  ///
  /// In en, this message translates to:
  /// **'edit'**
  String get stickerPackEdit;

  /// Snackbar after changing a pack cover.
  ///
  /// In en, this message translates to:
  /// **'Pack cover updated'**
  String get stickerPackCoverUpdated;

  /// Adding a sticker to a pack that already has the maximum number.
  ///
  /// In en, this message translates to:
  /// **'This pack already has {max} stickers — create a new one'**
  String stickerPackFull(int max);

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get settingsGroupProfile;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Recovery'**
  String get settingsGroupRecovery;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Your ID and backup are what bring your account back on a new phone. Write the ID down and keep it apart from the phone.'**
  String get settingsCaptionAccountRestore;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Log out and delete'**
  String get settingsGroupLeave;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Logging out erases data on this device only. Deleting erases the profile on the server too, and it cannot be brought back.'**
  String get settingsCaptionLeave;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settingsGroupGeneral;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get settingsGroupMessages;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Anyone holding your phone can see the message text and name in a notification.'**
  String get settingsCaptionMessages;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get settingsGroupCalls;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Inside the app'**
  String get settingsGroupInApp;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Sounds and vibration while Secretly is open.'**
  String get settingsCaptionInApp;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'How notifications look'**
  String get settingsGroupNotificationLook;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'In the background'**
  String get settingsGroupBackground;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get settingsGroupQr;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get settingsGroupPersonal;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Who can see and contact you'**
  String get settingsGroupWhoCan;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'New chats'**
  String get settingsGroupNewChats;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Search and blocking'**
  String get settingsGroupSearchBlocking;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Phone contacts'**
  String get settingsGroupPhoneContacts;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'If I’m away for a long time'**
  String get settingsGroupInactive;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'If you don’t open Secretly for this long, the account is deleted automatically.'**
  String get settingsCaptionInactive;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsGroupAppLanguage;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get settingsGroupTranslation;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get settingsGroupStatus;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'If Secretly is blocked'**
  String get settingsGroupBlocked;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Usually nothing needs setting up. A proxy and Orbot are for when the alternative paths did not help.'**
  String get settingsCaptionBlocked;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Your own proxy'**
  String get settingsGroupOwnProxy;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Without internet'**
  String get settingsGroupOffline;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'This is a file, not a live connection: your contact reads the messages when they open the file.'**
  String get settingsCaptionOffline;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Help improve delivery'**
  String get settingsGroupHelpDelivery;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get netHowItWorksTitle;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Getting around blocks and sending without internet, in plain words'**
  String get netHowItWorksSubtitle;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'How a message gets there'**
  String get netHowStep1Title;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Your phone encrypts the message before sending. The server keeps it encrypted while your contact is offline and hands it over when they come online. The server cannot read it.'**
  String get netHowStep1Body;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'If Secretly is blocked'**
  String get netHowStep2Title;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'“Try alternative paths” is on by default. The app tries a spare address, a copy of the server (a “mirror”) and large delivery networks (“CDN”) that are hard to block entirely. The first connection may take longer than usual.'**
  String get netHowStep2Body;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'If that did not help'**
  String get netHowStep3Title;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Ask someone you trust for a proxy link and paste it under “Volunteer proxy”. You can also install Orbot, the Tor network app. This is slower, and Orbot uses battery.'**
  String get netHowStep3Body;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'No internet at all'**
  String get netHowStep4Title;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Tap “Send without network”, pick your contact and pass the file on any way you like: a USB stick, AirDrop, Bluetooth. They open it in Secretly. The file holds only messages you already wrote in the last week. There is no live connection over Bluetooth or through nearby phones yet.'**
  String get netHowStep4Body;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get netHowStep5Title;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'In “Privacy” you can hide your address in calls: the call goes through our server and your contact does not see your IP address. The delay may grow a little.'**
  String get netHowStep5Body;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'So messages are not late'**
  String get netHowStep6Title;

  /// Settings redesign 2026-11: group header/caption on a phone settings page
  ///
  /// In en, this message translates to:
  /// **'The phone’s system may put Secretly to sleep, and then messages arrive only when you open the app. “Reliability” shows what gets in the way of delivery.'**
  String get netHowStep6Body;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get settingsHelpGotIt;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Tip'**
  String get settingsHelpTip;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get settingsHelpButton;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Account & protection'**
  String get settingsHubAccountGroup;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Communication'**
  String get settingsHubTalkGroup;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get settingsHubConnectionGroup;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get settingsHubPhoneGroup;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get settingsHubMoreGroup;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Name, Secretly ID, QR, backup'**
  String get settingsHubAccountSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Who sees you and can message you'**
  String get settingsHubPrivacySub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'App lock, personal chats'**
  String get settingsHubSecuritySub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Where your account is open'**
  String get settingsHubDevicesSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Messages, rooms, calls'**
  String get settingsHubNotificationsSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Theme, wallpapers, bubbles, icon'**
  String get settingsHubChatsSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'App language and translation'**
  String get settingsHubLanguageSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'How Secretly reaches its servers'**
  String get settingsHubNetworkSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Pass messages on as a file'**
  String get settingsHubOfflineSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'What can delay delivery'**
  String get settingsHubReliabilitySub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Reset and service messages'**
  String get settingsHubSystemSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Share a link'**
  String get settingsHubInviteSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Help the project'**
  String get settingsHubDonateSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Write to us'**
  String get settingsHubSupportSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'What is stored and where'**
  String get settingsHubPolicySub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Version and licences'**
  String get settingsHubAboutSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'How others see you and how not to lose access to your chats.'**
  String get settingsIntroAccount;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Decide who sees your details and who can contact you.'**
  String get settingsIntroPrivacy;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Protection in case your phone ends up in someone else’s hands.'**
  String get settingsIntroSecurity;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'What to tell you and how. Start with the main switch.'**
  String get settingsIntroNotifications;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'The language Secretly speaks to you in.'**
  String get settingsIntroLanguage;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'How Secretly connects to its servers. Usually nothing here needs changing.'**
  String get settingsIntroNetwork;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'With no internet at all, you can pass messages on as a file — on a USB stick, over Bluetooth or through another messenger.'**
  String get settingsIntroOffline;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'We check whether the system keeps messages and calls from arriving on time.'**
  String get settingsIntroReliability;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Turn effects off if your phone gets warm or drains fast.'**
  String get settingsIntroPower;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'How much space Secretly takes on your phone.'**
  String get settingsIntroStorage;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Service actions. Use them only if something went wrong.'**
  String get settingsIntroSystem;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get settingsGroupShare;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get settingsGroupMedia;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsGroupData;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get settingsGroupLock;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Manual setup'**
  String get settingsGroupManual;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Only needed if the alternative paths did not help. Pick one way: a proxy from a volunteer you know, SOCKS5, or Tor via Orbot.'**
  String get settingsHelpManual;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get settingsGroupConnection;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get settingsGroupSend;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get settingsGroupReceive;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Open personal chats'**
  String get settingsOpenPersonalChats;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Your hidden chat collection'**
  String get settingsOpenPersonalChatsSub;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Create a file'**
  String get offlineStep1Title;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Pick a contact — the file holds your encrypted messages to them from the past week.'**
  String get offlineStep1Body;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Pass it on any way'**
  String get offlineStep2Title;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'USB stick, Bluetooth, AirDrop, another messenger. Only the recipient can read the messages.'**
  String get offlineStep2Body;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'Your contact opens the file'**
  String get offlineStep3Title;

  /// Settings redesign by the owner's mockup (2026-11): phone settings hub/page text
  ///
  /// In en, this message translates to:
  /// **'In Secretly: “Without internet” → “Open a message file”. The messages appear in the chat.'**
  String get offlineStep3Body;

  /// Message translator (2026-11): reason shown when a translation could not be shown
  ///
  /// In en, this message translates to:
  /// **'The message is already in this language'**
  String get translateSameLanguage;

  /// Message translator (2026-11): reason shown when a translation could not be shown
  ///
  /// In en, this message translates to:
  /// **'Couldn’t tell the language. Pick the source language in Settings → Language.'**
  String get translateUndetected;

  /// Message translator (2026-11): reason shown when a translation could not be shown
  ///
  /// In en, this message translates to:
  /// **'The on-device translator doesn’t know this language yet'**
  String get translateUnsupported;

  /// Message translator (2026-11): reason shown when a translation could not be shown
  ///
  /// In en, this message translates to:
  /// **'Couldn’t download the language pack. Check your connection and tap again.'**
  String get translateDownloadFailed;

  /// Message translator (2026-11): reason shown when a translation could not be shown
  ///
  /// In en, this message translates to:
  /// **'Couldn’t translate. Tap again.'**
  String get translateFailed;

  /// Message translator (2026-11): reason shown when a translation could not be shown
  ///
  /// In en, this message translates to:
  /// **'There’s nothing to translate here'**
  String get translateNothing;

  /// Message translator (2026-11): reason shown when a translation could not be shown
  ///
  /// In en, this message translates to:
  /// **'Downloading the language pack — only needed once'**
  String get translateDownloading;

  /// Message translator (2026-11): reason shown when a translation could not be shown
  ///
  /// In en, this message translates to:
  /// **'Translate'**
  String get translateButtonTooltip;

  /// Shown when a photo or video could not be cleaned of location/camera metadata, so it was not sent (privacy, TZ E1 phase 2)
  ///
  /// In en, this message translates to:
  /// **'Couldn’t remove the location and phone details from this file, so it wasn’t sent. Try another photo or send it as a file.'**
  String get attachmentMetadataScrubFailed;

  /// Server backup restore: the password does not match (K4). Also shown when there is no backup, so the answer does not reveal whether one exists.
  ///
  /// In en, this message translates to:
  /// **'Wrong password, or there’s no backup for this profile ID. Check the ID, keyboard layout and letter case.'**
  String get backupServerWrongPassword;

  /// Server backup restore: too many wrong passwords from this network; {time} is a local clock time like 14:30 (K4)
  ///
  /// In en, this message translates to:
  /// **'Too many wrong passwords from this network. Try again after {time} or from another network.'**
  String backupServerLocked(String time);

  /// Backup screen: section header for the copy stored on the server (K8)
  ///
  /// In en, this message translates to:
  /// **'Backup on the server'**
  String get backupServerSection;

  /// Backup screen: action that deletes this profile's encrypted backup from the server (K8)
  ///
  /// In en, this message translates to:
  /// **'Delete backup from server'**
  String get backupServerDelete;

  /// Backup screen: footer under the delete-from-server action (K8)
  ///
  /// In en, this message translates to:
  /// **'The encrypted backup is removed from the server. Backups on this device and in files stay.'**
  String get backupServerDeleteFooter;

  /// Confirm dialog title before deleting the server backup (K8)
  ///
  /// In en, this message translates to:
  /// **'Delete the backup from the server?'**
  String get backupServerDeleteConfirmTitle;

  /// Confirm dialog body before deleting the server backup (K8)
  ///
  /// In en, this message translates to:
  /// **'You won’t be able to restore your chats from the server on a new phone. Automatic backup to the server will be turned off. This can’t be undone.'**
  String get backupServerDeleteConfirmBody;

  /// Confirm button for deleting the server backup (K8)
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get backupServerDeleteConfirm;

  /// Snackbar after the server backup was deleted (K8)
  ///
  /// In en, this message translates to:
  /// **'Backup deleted from the server'**
  String get backupServerDeleteDone;

  /// Snackbar when there was no server backup to delete (K8)
  ///
  /// In en, this message translates to:
  /// **'There was no backup on the server'**
  String get backupServerDeleteNone;

  /// Snackbar when deleting the server backup failed (K8)
  ///
  /// In en, this message translates to:
  /// **'Couldn’t delete the backup. Check your connection and try again.'**
  String get backupServerDeleteFailed;

  /// Backup screen footer: automatic backup cannot run because its password is not set
  ///
  /// In en, this message translates to:
  /// **'Automatic backup isn’t running: the backup password isn’t set. Set it — without a password the backup can’t be encrypted.'**
  String get backupAutoErrorNoPassword;

  /// Backup screen footer: automatic backup stopped because the saved password no longer meets the policy
  ///
  /// In en, this message translates to:
  /// **'Automatic backup isn’t running: the backup password no longer meets the requirements. Set a new one.'**
  String get backupAutoErrorWeakPassword;

  /// Backup failed because Android's protected key storage could not decrypt one of the app's keys (AEADBadTagException). {slot} is a technical slot name.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read the “{slot}” key from the phone’s protected storage, so the backup wasn’t created. Your chats on this phone are intact. Contact support — this can be fixed without losing data.'**
  String backupKeystoreUnreadable(String slot);

  /// Title of the dialog confirming removal of one sticker from the user's own pack.
  ///
  /// In en, this message translates to:
  /// **'Delete sticker?'**
  String get stickerDeleteTitle;

  /// Body of the dialog confirming removal of one sticker. {title} is the pack name.
  ///
  /// In en, this message translates to:
  /// **'The sticker will be removed from “{title}”. Stickers already sent in chats stay there.'**
  String stickerDeleteBody(String title);

  /// Title of the dialog shown when the user deletes the LAST sticker of their pack, which deletes the whole pack.
  ///
  /// In en, this message translates to:
  /// **'Delete the whole pack?'**
  String get stickerDeleteLastTitle;

  /// Body of the dialog when deleting the last sticker deletes the pack. {title} is the pack name.
  ///
  /// In en, this message translates to:
  /// **'This is the last sticker in “{title}”. Deleting it deletes the whole pack.'**
  String stickerDeleteLastBody(String title);

  /// Destructive button in the sticker delete dialogs.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get stickerDeleteAction;

  /// Tooltip of the small gear next to the user's own sticker pack title.
  ///
  /// In en, this message translates to:
  /// **'Pack settings'**
  String get stickerPackSettings;

  /// Tooltip of the small ⋯ button (more actions) on a sticker or someone else's pack.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get stickerMore;

  /// Action: remove someone else's sticker pack from your own panel only.
  ///
  /// In en, this message translates to:
  /// **'Remove from my packs'**
  String get stickerPackRemoveFromMine;

  /// Body of the dialog removing someone else's pack from your panel. {title} is the pack name.
  ///
  /// In en, this message translates to:
  /// **'“{title}” will disappear from your panel. The author and others keep it; you can add it again by tapping a sticker from it in a chat.'**
  String stickerPackRemoveFromMineBody(String title);

  /// Menu action in the user's own pack: delete the whole pack.
  ///
  /// In en, this message translates to:
  /// **'Delete pack'**
  String get stickerPackDeleteWhole;

  /// Title of the dialog confirming deletion of the user's own whole pack.
  ///
  /// In en, this message translates to:
  /// **'Delete pack?'**
  String get stickerPackDeleteWholeTitle;

  /// Body of the dialog deleting the user's own pack. {title} is the pack name. Stickers already sent stay in chats.
  ///
  /// In en, this message translates to:
  /// **'The pack “{title}” will be deleted from this device. Stickers already sent stay in chats.'**
  String stickerPackDeleteWholeBody(String title);

  /// Action: make this sticker the cover (icon) of its pack.
  ///
  /// In en, this message translates to:
  /// **'Make cover'**
  String get stickerMakeCover;

  /// Action: remove a sticker from the Favorites pack.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get stickerRemoveFromFavorites;

  /// Snack after removing a sticker from Favorites.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get stickerRemovedFromFavorites;

  /// Primary action in the new-sticker preview when it was opened from a pack's + tile. {title} is the pack name.
  ///
  /// In en, this message translates to:
  /// **'Add to “{title}”'**
  String stickerAddToThisPack(String title);

  /// Tooltip of the + tile in a pack: add a new sticker to this pack.
  ///
  /// In en, this message translates to:
  /// **'Add sticker'**
  String get stickerAddSticker;

  /// Welcome screen: one-line promise under the Secretly wordmark.
  ///
  /// In en, this message translates to:
  /// **'No phone number, no email. Your account is a key that lives only on your devices.'**
  String get welcomeTagline;

  /// Welcome screen: primary button.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get welcomeCreateAccount;

  /// Welcome screen: text button that opens account restore.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get welcomeHaveAccount;

  /// Welcome screen: small print. {terms} and {privacy} are links (welcomeTermsLink, welcomePrivacyLink).
  ///
  /// In en, this message translates to:
  /// **'By continuing, you accept the {terms} and the {privacy}'**
  String welcomeTermsNotice(String terms, String privacy);

  /// Link text inside welcomeTermsNotice.
  ///
  /// In en, this message translates to:
  /// **'terms'**
  String get welcomeTermsLink;

  /// Link text inside welcomeTermsNotice.
  ///
  /// In en, this message translates to:
  /// **'privacy policy'**
  String get welcomePrivacyLink;

  /// Name step: title.
  ///
  /// In en, this message translates to:
  /// **'What\'s your name?'**
  String get welcomeNameTitle;

  /// Name step: subtitle.
  ///
  /// In en, this message translates to:
  /// **'People you chat with will see this name. You can change it later.'**
  String get welcomeNameBody;

  /// Name step: field placeholder.
  ///
  /// In en, this message translates to:
  /// **'Name or nickname'**
  String get welcomeNameHint;

  /// Keys step: progress phrase 1.
  ///
  /// In en, this message translates to:
  /// **'Creating your identity key'**
  String get welcomeKeysStepIdentity;

  /// Keys step: progress phrase 2.
  ///
  /// In en, this message translates to:
  /// **'Preparing keys for your first messages'**
  String get welcomeKeysStepPrekeys;

  /// Keys step: progress phrase 3.
  ///
  /// In en, this message translates to:
  /// **'Encrypting local storage'**
  String get welcomeKeysStepStorage;

  /// Keys step: final title.
  ///
  /// In en, this message translates to:
  /// **'Your keys are ready'**
  String get welcomeKeysReady;

  /// Keys step: footnote.
  ///
  /// In en, this message translates to:
  /// **'Keys are created on this device — the server never sees them'**
  String get welcomeKeysNote;

  /// Backup step: title.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get welcomeBackupTitle;

  /// Backup step: body when "In the cloud" is selected.
  ///
  /// In en, this message translates to:
  /// **'Your chats survive a lost phone. The backup is encrypted with a password only you know.'**
  String get welcomeBackupBodyCloud;

  /// Backup step: body when "On this device" is selected.
  ///
  /// In en, this message translates to:
  /// **'The backup stays on this device. Move it to a new one together with the password.'**
  String get welcomeBackupBodyDevice;

  /// Backup step: segment "In the cloud".
  ///
  /// In en, this message translates to:
  /// **'In the cloud'**
  String get welcomeBackupInCloud;

  /// Backup step: segment "On this device".
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get welcomeBackupOnDevice;

  /// Backup step: first password field.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get welcomeBackupPasswordHint;

  /// Backup step: second password field.
  ///
  /// In en, this message translates to:
  /// **'Repeat the password'**
  String get welcomeBackupPasswordRepeatHint;

  /// Password field: show the typed password.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get welcomePasswordShow;

  /// Password field: hide the typed password.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get welcomePasswordHide;

  /// Password strength label (meets all rules).
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get welcomePasswordStrong;

  /// Password strength label (meets all rules, 12+ characters).
  ///
  /// In en, this message translates to:
  /// **'Very strong'**
  String get welcomePasswordVeryStrong;

  /// Backup step: primary button.
  ///
  /// In en, this message translates to:
  /// **'Turn on backup'**
  String get welcomeBackupEnable;

  /// Backup step: skip button.
  ///
  /// In en, this message translates to:
  /// **'Set up later'**
  String get welcomeBackupLater;

  /// Backup step: success title.
  ///
  /// In en, this message translates to:
  /// **'Backup is on'**
  String get welcomeBackupOnTitle;

  /// Backup step: success body. {schedule} is how often, e.g. "Every day".
  ///
  /// In en, this message translates to:
  /// **'{schedule}. You can change this in Settings.'**
  String welcomeBackupOnBody(String schedule);

  /// Notifications step: title.
  ///
  /// In en, this message translates to:
  /// **'Don\'t miss messages'**
  String get welcomeNotifyTitle;

  /// Notifications step: body. Push services only get a wake-up signal, never the text.
  ///
  /// In en, this message translates to:
  /// **'Apple and Google only pass on a signal that something new arrived — the text itself never goes through them.'**
  String get welcomeNotifyBody;

  /// Notifications step: sample notification text.
  ///
  /// In en, this message translates to:
  /// **'New message'**
  String get welcomeNotifyPreviewMessage;

  /// Notifications step: sample notification text.
  ///
  /// In en, this message translates to:
  /// **'Incoming call'**
  String get welcomeNotifyPreviewCall;

  /// Notifications step: time label on the sample notification.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get welcomeNotifyNow;

  /// Notifications step: primary button (asks the system permission).
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get welcomeNotifyAllow;

  /// Notifications step: skip button.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get welcomeNotifyNotNow;

  /// Final step: title with the chosen name.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String welcomeDoneTitle(String name);

  /// Final step: title when no name was entered.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcomeDoneTitleNoName;

  /// Final step: body.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready. Invite the people you want to chat with.'**
  String get welcomeDoneBody;

  /// Final step: caption under the Secretly ID.
  ///
  /// In en, this message translates to:
  /// **'Your Secretly ID — people find you by it, and you need it to restore your account. Keep it safe.'**
  String get welcomeDoneIdCaption;

  /// Copy button next to the Secretly ID.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get welcomeCopy;

  /// Copy button after copying.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get welcomeCopied;

  /// Final step: primary button.
  ///
  /// In en, this message translates to:
  /// **'Open Secretly'**
  String get welcomeOpenApp;

  /// Restore: title of the source picker.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get welcomeRestoreTitle;

  /// Restore: subtitle of the source picker.
  ///
  /// In en, this message translates to:
  /// **'Where should we bring your account back from?'**
  String get welcomeRestoreSubtitle;

  /// Restore: cloud option and form title.
  ///
  /// In en, this message translates to:
  /// **'Cloud backup'**
  String get welcomeRestoreCloudTitle;

  /// Restore: cloud option subtitle.
  ///
  /// In en, this message translates to:
  /// **'You need your Secretly ID and the backup password'**
  String get welcomeRestoreCloudBody;

  /// Restore: cloud form subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your Secretly ID and the backup password.'**
  String get welcomeRestoreCloudFormBody;

  /// Restore: backup password field.
  ///
  /// In en, this message translates to:
  /// **'Backup password'**
  String get welcomeRestoreBackupPasswordHint;

  /// Restore: file option title.
  ///
  /// In en, this message translates to:
  /// **'File on this device'**
  String get welcomeRestoreFileTitle;

  /// Restore: file form title.
  ///
  /// In en, this message translates to:
  /// **'Backup file'**
  String get welcomeRestoreFileFormTitle;

  /// Restore: file form subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the backup and enter its password.'**
  String get welcomeRestoreFileFormBody;

  /// Restore: dashed area that searches for a backup file.
  ///
  /// In en, this message translates to:
  /// **'Find a backup on this device'**
  String get welcomeRestoreFilePick;

  /// Restore: label of a file picked by hand (its name is unknown).
  ///
  /// In en, this message translates to:
  /// **'Chosen file'**
  String get welcomeRestoreFileChosen;

  /// Restore: button that picks another file.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get welcomeRestoreFileOther;

  /// Restore progress: downloading the backup.
  ///
  /// In en, this message translates to:
  /// **'Downloading the backup'**
  String get welcomeRestoreStepDownload;

  /// Restore progress: checking the password and decrypting.
  ///
  /// In en, this message translates to:
  /// **'Checking the password and decrypting'**
  String get welcomeRestoreStepDecrypt;

  /// Restore progress: applying the backup.
  ///
  /// In en, this message translates to:
  /// **'Bringing back chats and contacts'**
  String get welcomeRestoreStepApply;

  /// Restore progress: footnote.
  ///
  /// In en, this message translates to:
  /// **'The backup is decrypted on this device. The server cannot see what is inside.'**
  String get welcomeRestoreNote;

  /// New sign-in sheet (phone approves a new device): title.
  ///
  /// In en, this message translates to:
  /// **'Is this you signing in?'**
  String get welcomeNewLoginTitle;

  /// New sign-in sheet: body.
  ///
  /// In en, this message translates to:
  /// **'A new device is asking for access to your account. Allow it only if the device is yours.'**
  String get welcomeNewLoginBody;

  /// New sign-in sheet: device name when the device did not send one.
  ///
  /// In en, this message translates to:
  /// **'New device'**
  String get welcomeNewLoginUnknownDevice;

  /// New sign-in sheet: when the request came. {time} is a local time like 14:02.
  ///
  /// In en, this message translates to:
  /// **'Today at {time}'**
  String welcomeNewLoginTime(String time);

  /// New sign-in sheet: heading above the sync switches.
  ///
  /// In en, this message translates to:
  /// **'What to move to the new device'**
  String get welcomeNewLoginSyncSection;

  /// New sign-in sheet: approve button.
  ///
  /// In en, this message translates to:
  /// **'Yes, it\'s me'**
  String get welcomeNewLoginApprove;

  /// New sign-in sheet: decline button.
  ///
  /// In en, this message translates to:
  /// **'No — decline sign-in'**
  String get welcomeNewLoginDecline;

  /// Desktop welcome screen: primary button.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeStart;

  /// Desktop: how to sign in — title.
  ///
  /// In en, this message translates to:
  /// **'Connect this computer'**
  String get welcomeDesktopChooseTitle;

  /// Desktop: how to sign in — subtitle.
  ///
  /// In en, this message translates to:
  /// **'The quickest way is through a phone that already has Secretly. All your chats will move here.'**
  String get welcomeDesktopChooseBody;

  /// Divider between the main and the other sign-in buttons.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get welcomeOr;

  /// Desktop: button that creates a new account on this computer.
  ///
  /// In en, this message translates to:
  /// **'New account'**
  String get welcomeDesktopNewAccount;

  /// Screen reader label of the small “?” info icon.
  ///
  /// In en, this message translates to:
  /// **'More info'**
  String get welcomeMoreInfo;

  /// Desktop: QR pairing title.
  ///
  /// In en, this message translates to:
  /// **'Scan with your phone'**
  String get welcomeDesktopQrTitle;

  /// Desktop restore: hint below the options. {link} is welcomeDesktopUsePhoneLink.
  ///
  /// In en, this message translates to:
  /// **'Have a phone with Secretly nearby? {link} — that way the phone keeps its access.'**
  String welcomeDesktopUsePhonePrompt(String link);

  /// Link inside welcomeDesktopUsePhonePrompt.
  ///
  /// In en, this message translates to:
  /// **'Sign in through it'**
  String get welcomeDesktopUsePhoneLink;

  /// Desktop restore warning: button that switches to QR pairing instead.
  ///
  /// In en, this message translates to:
  /// **'Connect through the phone'**
  String get welcomeDesktopTakeOverUsePhone;

  /// Desktop: after the recovery kit is saved.
  ///
  /// In en, this message translates to:
  /// **'Keep it away from this computer — on a flash drive or in the cloud.'**
  String get welcomeDesktopKitKeepApart;

  /// iPhone: the button above the date and time wheel, as in iOS.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get pickerDone;

  /// iPhone: short label of the swipe button on a chat row that turns its notifications off.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get chatSwipeMute;

  /// iPhone: short label of the swipe button on a muted chat row that turns its notifications back on.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get chatSwipeUnmute;

  /// Settings icon style: flat colour plate.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get iconStyleClassic;

  /// Settings icon style: gradient with highlight.
  ///
  /// In en, this message translates to:
  /// **'Glossy'**
  String get iconStyleGlossy;

  /// Settings icon style: puffy 3D tiles.
  ///
  /// In en, this message translates to:
  /// **'Clay'**
  String get iconStyleClay;

  /// Settings icon style: translucent glowing tiles.
  ///
  /// In en, this message translates to:
  /// **'Frosted'**
  String get iconStyleFrost;

  /// Settings icon style: light tinted plate.
  ///
  /// In en, this message translates to:
  /// **'Pastel'**
  String get iconStylePastel;

  /// Settings icon style: dark tile with glowing outline.
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get iconStyleNeon;

  /// Settings icon style: two-colour gradient.
  ///
  /// In en, this message translates to:
  /// **'Aurora'**
  String get iconStyleAurora;

  /// Settings icon style: round gradient badges.
  ///
  /// In en, this message translates to:
  /// **'Circles'**
  String get iconStyleCircles;

  /// Settings icon style: white outline like a sticker.
  ///
  /// In en, this message translates to:
  /// **'Stickers'**
  String get iconStyleStickers;

  /// Settings icon style: graphite tile with a coloured glyph.
  ///
  /// In en, this message translates to:
  /// **'Monolith'**
  String get iconStyleMono;

  /// Settings icon style: Apple Liquid Glass. Product name, not translated.
  ///
  /// In en, this message translates to:
  /// **'Liquid Glass'**
  String get iconStyleGlass;

  /// Settings root row: delivery reliability checks.
  ///
  /// In en, this message translates to:
  /// **'Reliability'**
  String get settingsRowReliability;

  /// Accessibility label of the warning mark on a settings row.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get settingsRowNeedsAttention;

  /// Settings root row: power usage.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get settingsRowPower;

  /// Settings root row subtitle: power usage.
  ///
  /// In en, this message translates to:
  /// **'Less heat and battery drain'**
  String get settingsRowPowerSub;

  /// Settings root row subtitle when the System section has a warning.
  ///
  /// In en, this message translates to:
  /// **'System message available'**
  String get settingsRowSystemNotice;

  /// Settings root row.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get settingsRowInvite;

  /// Settings root row: donate (not shown on iOS).
  ///
  /// In en, this message translates to:
  /// **'Support Secretly'**
  String get settingsRowDonate;

  /// Settings root row: contact support.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsRowSupport;

  /// Settings root row.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsRowPolicy;

  /// Settings root row.
  ///
  /// In en, this message translates to:
  /// **'About Secretly'**
  String get settingsRowAbout;

  /// iPhone settings: subtitle of the profile card.
  ///
  /// In en, this message translates to:
  /// **'Secretly ID, QR profile'**
  String get settingsProfileCardSub;

  /// Button/tooltip: open my profile QR code.
  ///
  /// In en, this message translates to:
  /// **'Profile QR code'**
  String get settingsProfileQr;

  /// iPhone settings search: empty result.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for “{query}”'**
  String settingsSearchNoResults(String query);

  /// Settings: Secretly Premium entry subtitle.
  ///
  /// In en, this message translates to:
  /// **'More limits, themes, frames and more'**
  String get settingsPremiumTeaser;

  /// Settings → Chats: one-screen appearance editor title.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearanceTitle;

  /// Confirm dialog title.
  ///
  /// In en, this message translates to:
  /// **'Reset appearance?'**
  String get appearanceResetTitle;

  /// Confirm dialog body for resetting appearance.
  ///
  /// In en, this message translates to:
  /// **'Mode, theme, background, wallpaper, bubbles, text size, colours and icon style return to the defaults. Protection settings and the app icon stay as they are.'**
  String get appearanceResetBody;

  /// Appearance tab.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get appearanceTabTheme;

  /// Appearance tab description.
  ///
  /// In en, this message translates to:
  /// **'Mode and interface colours'**
  String get appearanceTabThemeDesc;

  /// Appearance tab.
  ///
  /// In en, this message translates to:
  /// **'Wallpaper'**
  String get appearanceTabWallpaper;

  /// Appearance tab description.
  ///
  /// In en, this message translates to:
  /// **'Background inside conversations'**
  String get appearanceTabWallpaperDesc;

  /// Appearance tab: message bubbles.
  ///
  /// In en, this message translates to:
  /// **'Bubbles'**
  String get appearanceTabBubbles;

  /// Appearance tab: settings icon style.
  ///
  /// In en, this message translates to:
  /// **'Icons'**
  String get appearanceTabIcons;

  /// Appearance tab description.
  ///
  /// In en, this message translates to:
  /// **'Style of the settings icons'**
  String get appearanceTabIconsDesc;

  /// Appearance tab: launcher icon.
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get appearanceTabAppIcon;

  /// Appearance tab description.
  ///
  /// In en, this message translates to:
  /// **'Icon on the home screen'**
  String get appearanceTabAppIconDesc;

  /// Appearance tab: protection switches.
  ///
  /// In en, this message translates to:
  /// **'Behaviour'**
  String get appearanceTabBehavior;

  /// Appearance tab description.
  ///
  /// In en, this message translates to:
  /// **'Protection and visibility'**
  String get appearanceTabBehaviorDesc;

  /// Theme mode segment.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceModeLight;

  /// Theme mode segment.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceModeDark;

  /// Theme mode segment: follow the system.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get appearanceModeAuto;

  /// Wallpaper grid tile opening the full picker (own photos, animated, server).
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get appearanceAllWallpapers;

  /// Appearance colours section.
  ///
  /// In en, this message translates to:
  /// **'Colour of names in replies'**
  String get appearanceNickColors;

  /// Appearance colours section.
  ///
  /// In en, this message translates to:
  /// **'Colour of ticks and indicators'**
  String get appearanceIndicatorColors;

  /// Screen reader label for the tab counter.
  ///
  /// In en, this message translates to:
  /// **'Category {current} of {total}'**
  String appearanceTabPosition(int current, int total);

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Previous category'**
  String get appearancePrevTab;

  /// Button.
  ///
  /// In en, this message translates to:
  /// **'Next category'**
  String get appearanceNextTab;

  /// Screen reader: category differs from the defaults.
  ///
  /// In en, this message translates to:
  /// **'changed'**
  String get appearanceModified;

  /// Switch title (SEC-11).
  ///
  /// In en, this message translates to:
  /// **'Hide screen contents'**
  String get appearanceHideScreen;

  /// Switch subtitle on Android (FLAG_SECURE).
  ///
  /// In en, this message translates to:
  /// **'Screenshots and screen recording are blocked, and the app preview is blank. Screen sharing and some accessibility tools will stop working.'**
  String get appearanceHideScreenAndroid;

  /// Switch subtitle on iOS: only the app switcher card is hidden.
  ///
  /// In en, this message translates to:
  /// **'Contents are hidden in the app switcher. iOS does not let apps block screenshots.'**
  String get appearanceHideScreenIos;

  /// Snackbar when the OS refuses screen privacy.
  ///
  /// In en, this message translates to:
  /// **'The system refused the setting — screen contents are not hidden.'**
  String get appearanceHideScreenRefused;

  /// Note under the Android app icon grid.
  ///
  /// In en, this message translates to:
  /// **'The icon changes once the home screen refreshes — it may take a few seconds.'**
  String get appearanceAppIconAndroidNote;

  /// Desktop appearance: settings icon style section title.
  ///
  /// In en, this message translates to:
  /// **'Icon style'**
  String get desktopAppearanceIconStyle;

  /// Desktop appearance: icon style hint.
  ///
  /// In en, this message translates to:
  /// **'Icons of the settings sections. Each device keeps its own choice.'**
  String get desktopAppearanceIconStyleHint;

  /// Appearance tab: text size, name and tick colours.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get appearanceTabText;

  /// Appearance tab description.
  ///
  /// In en, this message translates to:
  /// **'Size, names, ticks'**
  String get appearanceTabTextDesc;

  /// Appearance tab: soft app background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get appearanceTabBackground;

  /// Appearance tab description.
  ///
  /// In en, this message translates to:
  /// **'Soft blurred backgrounds for dark and light themes'**
  String get appearanceTabBackgroundDesc;

  /// Appearance tab description (bubbles, v2).
  ///
  /// In en, this message translates to:
  /// **'Colour and shape of messages'**
  String get appearanceTabBubblesShapeDesc;

  /// Slider: message text size.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get appearanceTextSize;

  /// Slider: bubble corner radius.
  ///
  /// In en, this message translates to:
  /// **'Corner rounding'**
  String get appearanceBubbleRadius;

  /// Background option: follow the theme gradient (default).
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get appBackdropTheme;

  /// Background name.
  ///
  /// In en, this message translates to:
  /// **'Dusk'**
  String get appBackdropDusk;

  /// Background name.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get appBackdropOcean;

  /// Background name.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get appBackdropSunset;

  /// Background name.
  ///
  /// In en, this message translates to:
  /// **'Mint'**
  String get appBackdropMint;

  /// Background name.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get appBackdropLavender;

  /// Background name.
  ///
  /// In en, this message translates to:
  /// **'Peach'**
  String get appBackdropPeach;

  /// Background name.
  ///
  /// In en, this message translates to:
  /// **'Aurora'**
  String get appBackdropAurora;

  /// Background name.
  ///
  /// In en, this message translates to:
  /// **'Berries'**
  String get appBackdropBerry;

  /// Background name.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get appBackdropAmber;

  /// Background name: black page with a silver header band and grey pinned chats (Telegram-style).
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get appBackdropSilver;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String mvCounter(int current, int total);

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Reply'**
  String get mvReply;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Forward'**
  String get mvForward;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get mvEdit;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get mvShare;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get mvDelete;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get mvMenu;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Save to gallery'**
  String get mvSaveToGallery;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Save as file'**
  String get mvSaveAsFile;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Show in chat'**
  String get mvShowInChat;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'All media'**
  String get mvAllMedia;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'All media · {count}'**
  String mvAllMediaCount(int count);

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get mvCopy;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get mvCopied;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Show full text'**
  String get mvShowFullCaption;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Delete photo?'**
  String get mvDeletePhotoTitle;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Delete video?'**
  String get mvDeleteVideoTitle;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'You can delete it only for yourself or for both of you.'**
  String get mvDeleteOwnHint;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'You can delete it only for yourself or for everyone.'**
  String get mvDeleteOwnGroupHint;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Other people\'s photos and videos are deleted only for you.'**
  String get mvDeleteTheirsHint;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'It will be deleted only on this device.'**
  String get mvDeleteLocalHint;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Delete for me and {name}'**
  String mvDeleteForBoth(String name);

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Delete for everyone'**
  String get mvDeleteForEveryone;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Delete only for me'**
  String get mvDeleteForMeOnly;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Delete for me'**
  String get mvDeleteForMe;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Photo deleted'**
  String get mvPhotoDeleted;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Video deleted'**
  String get mvVideoDeleted;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Saved to gallery'**
  String get mvSavedToGallery;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Changes saved'**
  String get mvChangesSaved;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get mvYou;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get mvPlay;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get mvPause;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get mvReplay;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Turn sound off'**
  String get mvMute;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Turn sound on'**
  String get mvUnmute;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get mvSpeed;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'−5 s'**
  String get mvSeekBack;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'+5 s'**
  String get mvSeekForward;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get meDone;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get meTabCrop;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Draw'**
  String get meTabDraw;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Adjust'**
  String get meTabAdjust;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get meAspectFree;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get meAspectOriginal;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get meReset;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get meRotate;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Flip'**
  String get meFlip;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Straighten'**
  String get meStraighten;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Pen'**
  String get meToolPen;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Marker'**
  String get meToolMarker;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Neon'**
  String get meToolNeon;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get meToolEraser;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get meToolText;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Thickness'**
  String get meBrushSize;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Draw right on the photo with your finger'**
  String get meHintDraw;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Tap the photo to add text'**
  String get meHintText;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Swipe over a line to erase it'**
  String get meHintEraser;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Enter text'**
  String get meTextPlaceholder;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get meTextBackground;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Text can be dragged around the photo. Tap it to edit.'**
  String get meTextHelp;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get meBrightness;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Contrast'**
  String get meContrast;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Saturation'**
  String get meSaturation;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Warmth'**
  String get meWarmth;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Vignette'**
  String get meVignette;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get meCompare;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get meUndo;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get meRedo;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get meDiscardTitle;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Edits to this photo won\'t be saved.'**
  String get meDiscardBody;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Discard changes'**
  String get meDiscardAction;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'today, {time}'**
  String mvDateToday(String time);

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'yesterday, {time}'**
  String mvDateYesterday(String time);

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Zoom'**
  String get vnZoom;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'{name} · video note'**
  String vnNoteTitle(String name);

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Swipe sideways to rewind'**
  String get vnScrubHint;

  /// Media viewer / photo editor (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Emoji, stickers and GIFs'**
  String get composerEmoji;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Keyboard'**
  String get emojiPanelKeyboard;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Expand panel'**
  String get emojiPanelExpand;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Search emoji: laugh, cat, coffee'**
  String get emojiPanelSearchHint;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get emojiPanelResults;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Nothing found. Try “laugh”, “cat” or “coffee”.'**
  String get emojiPanelNothingFound;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Hold a sticker and add it to favorites'**
  String get emojiPanelFavoritesEmpty;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Slide across stickers, release to see the menu'**
  String get emojiPanelPreviewHint;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get emojiPanelGifTrending;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'No GIFs found'**
  String get emojiPanelGifNotFound;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Laugh'**
  String get emojiPanelGifLaugh;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Love'**
  String get emojiPanelGifLove;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Approval'**
  String get emojiPanelGifApproval;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get emojiPanelGifHello;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Hug'**
  String get emojiPanelGifHug;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Crying'**
  String get emojiPanelGifCrying;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Excited'**
  String get emojiPanelGifExcited;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get emojiPanelGifThinking;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Sleepy'**
  String get emojiPanelGifSleepy;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Angry'**
  String get emojiPanelGifAngry;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Shocked'**
  String get emojiPanelGifShocked;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Dance'**
  String get emojiPanelGifDance;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Party'**
  String get emojiPanelGifParty;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Cats'**
  String get emojiPanelGifCats;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Dogs'**
  String get emojiPanelGifDogs;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get emojiPanelGifFire;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get emojiPanelGifFood;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Sport'**
  String get emojiPanelGifSport;

  /// Emoji / sticker / GIF panel in place of the keyboard (22.11.2026).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} sticker} other{{count} stickers}}'**
  String emojiPanelStickerCount(int count);

  /// Chat list row time: less than a minute ago.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get chatListTimeNow;

  /// Chat list row time: minutes ago (under an hour).
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String chatListTimeMinutes(int count);

  /// Chat list row subtitle while a call with this person is going on.
  ///
  /// In en, this message translates to:
  /// **'Call in progress'**
  String get chatListCallInProgress;

  /// Chat list row subtitle while a call with this person is still ringing.
  ///
  /// In en, this message translates to:
  /// **'Calling…'**
  String get chatListCallRinging;

  /// Title of the sheet shown when tapping the Secretly team checkmark.
  ///
  /// In en, this message translates to:
  /// **'Secretly team'**
  String get eliteBadgeTeamTitle;

  /// Explains what the team checkmark means.
  ///
  /// In en, this message translates to:
  /// **'This checkmark confirms that this user is part of the Secretly development team.'**
  String get eliteBadgeTeamBody;

  /// Label before the team role.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get eliteBadgeStatusLabel;

  /// Team role: founder.
  ///
  /// In en, this message translates to:
  /// **'Founder'**
  String get eliteBadgeRoleFounder;

  /// Team role: tester.
  ///
  /// In en, this message translates to:
  /// **'Tester'**
  String get eliteBadgeRoleTester;

  /// Sheet title after editing a photo in the media viewer.
  ///
  /// In en, this message translates to:
  /// **'Edited photo'**
  String get mvEditedTitle;

  /// Explains that the original stays untouched and an edited copy is sent.
  ///
  /// In en, this message translates to:
  /// **'The original won’t change — an edited copy will be sent.'**
  String get mvEditedHint;

  /// Button: send the edited copy to this chat.
  ///
  /// In en, this message translates to:
  /// **'Send edited copy'**
  String get mvEditedSend;

  /// Button: discard the edits.
  ///
  /// In en, this message translates to:
  /// **'Discard edits'**
  String get mvEditedDiscard;

  /// Toast after the edited copy was sent.
  ///
  /// In en, this message translates to:
  /// **'Edited photo sent'**
  String get mvEditedSent;

  /// Chat menu row: per-chat translator settings.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get chatTranslateMenuItem;

  /// Title of the per-chat translator sheet.
  ///
  /// In en, this message translates to:
  /// **'Translation in this chat'**
  String get chatTranslateSheetTitle;

  /// Section header: translator mode in this chat.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get chatTranslateModeLabel;

  /// Mode: follow the global Settings.
  ///
  /// In en, this message translates to:
  /// **'As in Settings'**
  String get chatTranslateModeInherit;

  /// Mode: translator off in this chat.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get chatTranslateModeOff;

  /// Mode: show the translate button only.
  ///
  /// In en, this message translates to:
  /// **'Translate button'**
  String get chatTranslateModeButton;

  /// Mode: translate incoming messages automatically.
  ///
  /// In en, this message translates to:
  /// **'Translate automatically'**
  String get chatTranslateModeAuto;

  /// Row: source language.
  ///
  /// In en, this message translates to:
  /// **'Translate from'**
  String get chatTranslateFrom;

  /// Row: target language.
  ///
  /// In en, this message translates to:
  /// **'Translate to'**
  String get chatTranslateTo;

  /// Source option: detect the language of each message.
  ///
  /// In en, this message translates to:
  /// **'Detect automatically'**
  String get chatTranslateAutoDetect;

  /// Target option: the app language.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get chatTranslateAppLanguage;

  /// Button: drop this chat's translator settings.
  ///
  /// In en, this message translates to:
  /// **'Reset to Settings'**
  String get chatTranslateReset;

  /// Warning: source and target languages are the same.
  ///
  /// In en, this message translates to:
  /// **'Source and target languages are the same'**
  String get chatTranslateSameLanguagePair;

  /// Header above the full language list.
  ///
  /// In en, this message translates to:
  /// **'All languages'**
  String get chatTranslateAllLanguages;

  /// Note under the per-chat translator settings.
  ///
  /// In en, this message translates to:
  /// **'Translation runs on your phone — the text is never sent anywhere. The language pack downloads once.'**
  String get chatTranslatePrivacyNote;

  /// Snack: the pinned or quoted message is not stored on this device.
  ///
  /// In en, this message translates to:
  /// **'Message unavailable on this device'**
  String get pinnedMessageUnavailable;

  /// Reaction panel cell opening the full emoji picker.
  ///
  /// In en, this message translates to:
  /// **'All emoji'**
  String get reactionAllEmoji;

  /// Screen reader label of the mic button in the composer.
  ///
  /// In en, this message translates to:
  /// **'Voice message'**
  String get composerRecordVoice;

  /// Screen reader label of the video-message button in the composer.
  ///
  /// In en, this message translates to:
  /// **'Video message'**
  String get composerRecordVideo;

  /// Screen reader hint for the mic/video button.
  ///
  /// In en, this message translates to:
  /// **'Hold to record, tap to switch'**
  String get composerRecordHint;

  /// Toast while recording a video message: tooShort.
  ///
  /// In en, this message translates to:
  /// **'Too short — hold longer'**
  String get videoNoteHintTooShort;

  /// Toast while recording a video message: limitReached.
  ///
  /// In en, this message translates to:
  /// **'Limit reached — 1 minute'**
  String get videoNoteHintLimitReached;

  /// Toast while recording a video message: retake.
  ///
  /// In en, this message translates to:
  /// **'Hold the button to record again'**
  String get videoNoteHintRetake;

  /// Toast while recording a video message: noPermission.
  ///
  /// In en, this message translates to:
  /// **'Video needs camera and microphone access'**
  String get videoNoteHintNoPermission;

  /// Toast while recording a video message: cameraFailed.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable — try again'**
  String get videoNoteHintCameraFailed;

  /// Video-message recorder control or label: slideToCancel.
  ///
  /// In en, this message translates to:
  /// **'Slide left to cancel'**
  String get videoNoteRecSlideToCancel;

  /// Video-message recorder control or label: releaseToDelete.
  ///
  /// In en, this message translates to:
  /// **'Release to delete'**
  String get videoNoteRecReleaseToDelete;

  /// Video-message recorder control or label: pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get videoNoteRecPause;

  /// Video-message recorder control or label: resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get videoNoteRecResume;

  /// Video-message recorder control or label: stop.
  ///
  /// In en, this message translates to:
  /// **'Stop and preview'**
  String get videoNoteRecStop;

  /// Video-message recorder control or label: delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get videoNoteRecDelete;

  /// Video-message recorder control or label: retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get videoNoteRecRetake;

  /// Video-message recorder control or label: looped.
  ///
  /// In en, this message translates to:
  /// **'looping'**
  String get videoNoteRecLooped;

  /// Video-message recorder control or label: flip.
  ///
  /// In en, this message translates to:
  /// **'Switch camera'**
  String get videoNoteRecFlip;

  /// Video-message recorder control or label: light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get videoNoteRecLight;

  /// Video-message recorder control or label: play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get videoNoteRecPlay;

  /// Video-message recorder control or label: trimStart.
  ///
  /// In en, this message translates to:
  /// **'Clip start'**
  String get videoNoteRecTrimStart;

  /// Video-message recorder control or label: trimEnd.
  ///
  /// In en, this message translates to:
  /// **'Clip end'**
  String get videoNoteRecTrimEnd;

  /// Video-message recorder control or label: cameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable'**
  String get videoNoteRecCameraUnavailable;

  /// Toast while recording a voice message: holdToRecord.
  ///
  /// In en, this message translates to:
  /// **'Hold to record a voice message'**
  String get voiceHintHoldToRecord;

  /// Toast while recording a voice message: tooShort.
  ///
  /// In en, this message translates to:
  /// **'Too short — hold a bit longer'**
  String get voiceHintTooShort;

  /// Toast while recording a voice message: noPermission.
  ///
  /// In en, this message translates to:
  /// **'Microphone access is not available'**
  String get voiceHintNoPermission;

  /// Toast while recording a voice message: failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t record the voice message'**
  String get voiceHintFailed;

  /// Voice-message recorder control or label: slideToCancel.
  ///
  /// In en, this message translates to:
  /// **'Slide to cancel'**
  String get voiceRecSlideToCancel;

  /// Voice-message recorder control or label: releaseToDelete.
  ///
  /// In en, this message translates to:
  /// **'Release to delete'**
  String get voiceRecReleaseToDelete;

  /// Voice-message recorder control or label: deleted.
  ///
  /// In en, this message translates to:
  /// **'Recording deleted'**
  String get voiceRecDeleted;

  /// Voice-message recorder control or label: stop.
  ///
  /// In en, this message translates to:
  /// **'Stop and listen'**
  String get voiceRecStop;

  /// Voice-message recorder control or label: play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get voiceRecPlay;

  /// Voice-message recorder control or label: pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get voiceRecPause;

  /// Emoji panel section title: smileys_and_emotions.
  ///
  /// In en, this message translates to:
  /// **'Smileys & emotions'**
  String get emojiCategorySmileys;

  /// Emoji panel section title: people.
  ///
  /// In en, this message translates to:
  /// **'People & body'**
  String get emojiCategoryPeople;

  /// Emoji panel section title: animals_and_nature.
  ///
  /// In en, this message translates to:
  /// **'Animals & nature'**
  String get emojiCategoryAnimals;

  /// Emoji panel section title: food_and_drink.
  ///
  /// In en, this message translates to:
  /// **'Food & drink'**
  String get emojiCategoryFood;

  /// Emoji panel section title: travel_and_places.
  ///
  /// In en, this message translates to:
  /// **'Travel & places'**
  String get emojiCategoryTravel;

  /// Emoji panel section title: activities_and_events.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get emojiCategoryActivities;

  /// Emoji panel section title: objects.
  ///
  /// In en, this message translates to:
  /// **'Objects'**
  String get emojiCategoryObjects;

  /// Emoji panel section title: symbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols'**
  String get emojiCategorySymbols;

  /// Emoji panel section title: flags.
  ///
  /// In en, this message translates to:
  /// **'Flags'**
  String get emojiCategoryFlags;

  /// Screen reader label of the speed chip on a voice message bubble; the value (e.g. 1.5×) is read separately.
  ///
  /// In en, this message translates to:
  /// **'Playback speed'**
  String get voicePlaybackSpeed;

  /// Media viewer: the video could not be downloaded or played.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the video'**
  String get mvVideoOpenFailed;

  /// Media viewer: button under the video error that tries again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get mvRetry;

  /// Screen reader label of the spinner while a video that is still downloading waits for data.
  ///
  /// In en, this message translates to:
  /// **'Loading video…'**
  String get mvVideoBuffering;

  /// Snackbar when the OS refused to change the app icon.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t change the app icon. Try again.'**
  String get appIconChangeFailed;

  /// Full-width divider above the first unread message when a chat opens
  ///
  /// In en, this message translates to:
  /// **'Unread messages'**
  String get chatUnreadMessagesDivider;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumHubTitle;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get premiumHubRestore;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Free plan'**
  String get premiumHubChipFree;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Premium active'**
  String get premiumHubChipActive;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Secretly Premium'**
  String get premiumHubHeroFree;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Congratulations!'**
  String get premiumHubHeroPremium;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Frames, live wallpapers, voice transcription and bigger limits. Here is what a subscription unlocks.'**
  String get premiumHubSubFree;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Everything below is already unlocked. Thank you for supporting Secretly.'**
  String get premiumHubSubPremium;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'How you look in chats'**
  String get premiumHubSeenAs;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get premiumHubPlan;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumHubPlanPremium;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Premium · Lifetime'**
  String get premiumHubPlanLifetime;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Premium · Team'**
  String get premiumHubPlanTeam;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Premium · Early supporter'**
  String get premiumHubPlanLegacy;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Next renewal'**
  String get premiumHubRenews;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get premiumHubPayment;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'one-time payment'**
  String get premiumHubOneTime;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get premiumHubManage;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'FRAMES AND COVERS'**
  String get premiumHubFramesCovers;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get premiumHubAll;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Some frames and covers are free. Premium unlocks the rest.'**
  String get premiumHubFramesNote;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'PROFILE'**
  String get premiumHubGroupProfile;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'CHATS AND STYLE'**
  String get premiumHubGroupChats;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'FEATURES'**
  String get premiumHubGroupFeatures;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Emoji status'**
  String get premiumHubStatusName;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'An emoji next to your name in chats and profile'**
  String get premiumHubStatusDesc;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Premium badge'**
  String get premiumHubBadgeName;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'A Premium mark next to your name'**
  String get premiumHubBadgeDesc;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Video avatar'**
  String get premiumHubVideoName;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'A short video instead of a photo'**
  String get premiumHubVideoDesc;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Custom cover'**
  String get premiumHubCoverName;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'A photo or video on your profile cover'**
  String get premiumHubCoverDesc;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Live wallpapers'**
  String get premiumHubWallpaperName;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Animated wallpapers and premium themes'**
  String get premiumHubWallpaperDesc;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Premium stickers'**
  String get premiumHubStickersName;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Premium sticker packs'**
  String get premiumHubStickersDesc;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get premiumHubAppIconName;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Premium icons on your home screen'**
  String get premiumHubAppIconDesc;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Ringtones'**
  String get premiumHubRingtonesName;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Your own call and message sounds'**
  String get premiumHubRingtonesDesc;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'AI: voice to text'**
  String get premiumHubVoiceName;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Voice messages transcribed right on your device'**
  String get premiumHubVoiceDesc;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Be there at 7'**
  String get premiumHubVoiceSample;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Multiple devices'**
  String get premiumHubDevicesName;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Secretly on your computer and other devices'**
  String get premiumHubDevicesDesc;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Files up to {size}'**
  String premiumHubFilesName(String size);

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Instead of {size} on the free plan'**
  String premiumHubFilesDesc(String size);

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Calls with up to {count} people'**
  String premiumHubCallsName(int count);

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Instead of {count} on the free plan'**
  String premiumHubCallsDesc(int count);

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'More of your own groups and rooms'**
  String get premiumHubGroupsName;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Up to {premium} instead of {free}, no limit on joining'**
  String premiumHubGroupsDesc(int premium, int free);

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'LIMITS: FREE AND PREMIUM'**
  String get premiumHubLimits;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get premiumHubColFree;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumHubColPremium;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get premiumHubLimitFiles;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Call participants'**
  String get premiumHubLimitCalls;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Your own groups and rooms'**
  String get premiumHubLimitOwnGroups;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Groups you are in'**
  String get premiumHubLimitJoinedGroups;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Devices'**
  String get premiumHubLimitDevices;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Frames and covers'**
  String get premiumHubLimitCosmetics;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'unlimited'**
  String get premiumHubUnlimited;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'several'**
  String get premiumHubSeveral;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'some'**
  String get premiumHubSome;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'all'**
  String get premiumHubAllValue;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'COMING TO PREMIUM'**
  String get premiumHubSoon;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Soon'**
  String get premiumHubSoonChip;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Spaces: channels and communities'**
  String get premiumHubSoonSpaces;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Your own sticker packs'**
  String get premiumHubSoonStickers;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Stories that disappear'**
  String get premiumHubSoonStories;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Watch videos together in calls'**
  String get premiumHubSoonWatch;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'HD video calls and noise suppression'**
  String get premiumHubSoonHd;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Get Premium'**
  String get premiumHubGet;

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'{n} MB'**
  String premiumHubSizeMb(int n);

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'{n} GB'**
  String premiumHubSizeGb(int n);

  /// Premium hub screen (opened from the profile header).
  ///
  /// In en, this message translates to:
  /// **'Secretly logo made of fireflies. Drag to tilt it.'**
  String get premiumHubLogoHint;

  /// Settings → Power: switch translucent (see-through) cards/panels vs solid cards.
  ///
  /// In en, this message translates to:
  /// **'Translucent cards'**
  String get translucentCardsTitle;

  /// No description provided for @translucentCardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Settings, profile and window cards let the background show through. Turn off for solid cards.'**
  String get translucentCardsSubtitle;

  /// Cover picker: header of the private covers section shown only to Secretly team members (profiles with the team badge).
  ///
  /// In en, this message translates to:
  /// **'Secretly team'**
  String get teamCoversTitle;

  /// Cover picker: explanation under the team covers header.
  ///
  /// In en, this message translates to:
  /// **'Private covers. They are not in the catalogue: only team members can pick them, and everyone sees them on your profile.'**
  String get teamCoversSubtitle;

  /// Settings → section with theme, wallpapers, bubbles, app icon (was titled Chats). Also the title of that page.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get settingsStyleSection;

  /// Welcome sheet after updating to 1.9: title.
  ///
  /// In en, this message translates to:
  /// **'Meet Secretly 1.9'**
  String get whatsNewTitle;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Faster, quieter and even more professional.'**
  String get whatsNewSubtitle;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'What’s new'**
  String get whatsNewOpen;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get whatsNewLater;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'What’s new in 1.9'**
  String get whatsNewHeader;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get whatsNewNext;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get whatsNewStart;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get whatsNewClose;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Straight from the notification'**
  String get whatsNewCard1Title;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Tap a notification — the chat opens at the first unread message.'**
  String get whatsNewCard1Body;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'A fresh look'**
  String get whatsNewCard2Title;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Islands, panels and the folder strip — calmer and cleaner.'**
  String get whatsNewCard2Body;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Your style'**
  String get whatsNewCard3Title;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Theme, wallpaper, bubbles and icon — all in Style.'**
  String get whatsNewCard3Body;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'A profile that feels alive'**
  String get whatsNewCard4Title;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Live covers and frames, one smooth move into your profile.'**
  String get whatsNewCard4Body;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get whatsNewCard5Title;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'New composer, emoji, voice and video notes, and a photo editor.'**
  String get whatsNewCard5Body;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Emotions'**
  String get whatsNewCard6Title;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Flying reactions and 63 emoji with full-screen effects.'**
  String get whatsNewCard6Body;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Alice'**
  String get whatsNewDemoSender;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Can you take a look tonight?'**
  String get whatsNewDemoMessage;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get whatsNewDemoNow;

  /// Settings → About: row that reopens the What’s new 1.9 tour.
  ///
  /// In en, this message translates to:
  /// **'What’s new in 1.9'**
  String get whatsNewSettingsRow;

  /// Hand-drawn pen hint near the search button on the home screen.
  ///
  /// In en, this message translates to:
  /// **'Search by username and contacts'**
  String get penHintSearch;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Theme, wallpaper, bubbles, icon'**
  String get penHintStyle;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'See-through or solid'**
  String get penHintPanels;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Live covers'**
  String get penHintCovers;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Emoji, stickers, GIFs'**
  String get penHintEmoji;

  /// What’s new in 1.9 (welcome sheet, tour cards, pen hints).
  ///
  /// In en, this message translates to:
  /// **'Long-press to react'**
  String get penHintReactions;

  /// Premium sticker packs (panel rail, upsell sheet).
  ///
  /// In en, this message translates to:
  /// **'Secret Safe'**
  String get stickerPremiumPackSafe;

  /// Premium sticker packs (panel rail, upsell sheet).
  ///
  /// In en, this message translates to:
  /// **'Pixel'**
  String get stickerPremiumPackPixel;

  /// Premium sticker packs (panel rail, upsell sheet).
  ///
  /// In en, this message translates to:
  /// **'Animated stickers for Premium subscribers'**
  String get stickerPremiumSubtitle;

  /// Premium sticker packs (panel rail, upsell sheet).
  ///
  /// In en, this message translates to:
  /// **'Unlock with Premium'**
  String get stickerPremiumUnlock;

  /// Free built-in sticker pack title.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get stickerPackKids;

  /// Media editor draw tool (SendFlow 24.11.2026).
  ///
  /// In en, this message translates to:
  /// **'Arrow'**
  String get meToolArrow;

  /// Desktop message context menu: copy the photo to the clipboard as an image.
  ///
  /// In en, this message translates to:
  /// **'Copy image'**
  String get desktopMenuCopyImage;

  /// Desktop message context menu: copy the attachment to the clipboard as a file (paste into Finder/Explorer).
  ///
  /// In en, this message translates to:
  /// **'Copy file'**
  String get desktopMenuCopyFile;

  /// Desktop toast after a photo was copied to the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Image copied'**
  String get desktopImageCopied;

  /// Desktop toast after attachments were copied to the clipboard as files.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{File copied} other{{count} files copied}}'**
  String desktopFilesCopied(int count);

  /// Desktop toast when copying an attachment to the clipboard failed.
  ///
  /// In en, this message translates to:
  /// **'Could not copy'**
  String get desktopCopyMediaFailed;

  /// Desktop drop overlay over a chat: top zone, send dropped files without compression (as files).
  ///
  /// In en, this message translates to:
  /// **'Send without compression'**
  String get desktopDropFilesTitle;

  /// Desktop drop overlay: hint under «Send without compression».
  ///
  /// In en, this message translates to:
  /// **'As files, in original quality'**
  String get desktopDropFilesHint;

  /// Desktop drop overlay over a chat: bottom zone, send dropped photos/videos the quick way (compressed, as an album).
  ///
  /// In en, this message translates to:
  /// **'Send quickly'**
  String get desktopDropQuickTitle;

  /// Desktop drop overlay: hint under «Send quickly».
  ///
  /// In en, this message translates to:
  /// **'Photos and videos, compressed'**
  String get desktopDropQuickHint;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en', 'es', 'fr', 'pt', 'ru', 'uk'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt': {
  switch (locale.countryCode) {
    case 'BR': return AppLocalizationsPtBr();
   }
  break;
   }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'pt': return AppLocalizationsPt();
    case 'ru': return AppLocalizationsRu();
    case 'uk': return AppLocalizationsUk();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
