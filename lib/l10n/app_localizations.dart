import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ca.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ca'),
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'KeepYourPhoto'**
  String get appTitle;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Access your private photo library'**
  String get loginSubtitle;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @usernameRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your username.'**
  String get usernameRequiredError;

  /// No description provided for @passwordRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get passwordRequiredError;

  /// No description provided for @signInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// No description provided for @showPasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPasswordTooltip;

  /// No description provided for @hidePasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePasswordTooltip;

  /// No description provided for @logoutTooltip.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logoutTooltip;

  /// No description provided for @invalidCredentialsError.
  ///
  /// In en, this message translates to:
  /// **'Invalid username or password.'**
  String get invalidCredentialsError;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Unable to reach the server. Check your connection.'**
  String get networkError;

  /// No description provided for @serverError.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again later.'**
  String get serverError;

  /// No description provided for @unexpectedError.
  ///
  /// In en, this message translates to:
  /// **'An unexpected error occurred.'**
  String get unexpectedError;

  /// No description provided for @newAlbumTileLabel.
  ///
  /// In en, this message translates to:
  /// **'New album'**
  String get newAlbumTileLabel;

  /// No description provided for @createAlbumDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Create album'**
  String get createAlbumDialogTitle;

  /// No description provided for @albumTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get albumTitleLabel;

  /// No description provided for @albumTitleRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please enter an album title.'**
  String get albumTitleRequiredError;

  /// No description provided for @albumDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get albumDescriptionLabel;

  /// No description provided for @albumCoverLabel.
  ///
  /// In en, this message translates to:
  /// **'Cover image (optional)'**
  String get albumCoverLabel;

  /// No description provided for @pickImageButton.
  ///
  /// In en, this message translates to:
  /// **'Choose image'**
  String get pickImageButton;

  /// No description provided for @changeImageButton.
  ///
  /// In en, this message translates to:
  /// **'Change image'**
  String get changeImageButton;

  /// No description provided for @removeImageButton.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get removeImageButton;

  /// No description provided for @cancelButton.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// No description provided for @createButton.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createButton;

  /// No description provided for @loadAlbumsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load albums.'**
  String get loadAlbumsError;

  /// No description provided for @createAlbumError.
  ///
  /// In en, this message translates to:
  /// **'Could not create the album.'**
  String get createAlbumError;

  /// No description provided for @retryButton.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryButton;

  /// No description provided for @albumPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No photos} =1{1 photo} other{{count} photos}}'**
  String albumPhotoCount(int count);

  /// No description provided for @emptyAlbumPhotos.
  ///
  /// In en, this message translates to:
  /// **'This album has no photos yet.'**
  String get emptyAlbumPhotos;

  /// No description provided for @loadPhotosError.
  ///
  /// In en, this message translates to:
  /// **'Could not load photos.'**
  String get loadPhotosError;

  /// No description provided for @loadMorePhotosError.
  ///
  /// In en, this message translates to:
  /// **'Could not load more photos.'**
  String get loadMorePhotosError;

  /// No description provided for @closeButtonTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeButtonTooltip;

  /// No description provided for @albumsNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Albums'**
  String get albumsNavLabel;

  /// No description provided for @uploadNavLabel.
  ///
  /// In en, this message translates to:
  /// **'Upload'**
  String get uploadNavLabel;

  /// No description provided for @uploadPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Upload your images'**
  String get uploadPageTitle;

  /// No description provided for @uploadAlbumLabel.
  ///
  /// In en, this message translates to:
  /// **'Album'**
  String get uploadAlbumLabel;

  /// No description provided for @uploadAlbumHint.
  ///
  /// In en, this message translates to:
  /// **'Select an album'**
  String get uploadAlbumHint;

  /// No description provided for @uploadAlbumRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please select an album.'**
  String get uploadAlbumRequiredError;

  /// No description provided for @uploadNoAlbumsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create an album first before uploading images.'**
  String get uploadNoAlbumsMessage;

  /// No description provided for @uploadDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get uploadDescriptionLabel;

  /// No description provided for @uploadImagesLabel.
  ///
  /// In en, this message translates to:
  /// **'Images'**
  String get uploadImagesLabel;

  /// No description provided for @uploadPickImagesButton.
  ///
  /// In en, this message translates to:
  /// **'Select images'**
  String get uploadPickImagesButton;

  /// No description provided for @uploadAddMoreImagesButton.
  ///
  /// In en, this message translates to:
  /// **'Add more images'**
  String get uploadAddMoreImagesButton;

  /// No description provided for @uploadImagesRequiredError.
  ///
  /// In en, this message translates to:
  /// **'Please select at least one image.'**
  String get uploadImagesRequiredError;

  /// No description provided for @uploadSubmitButton.
  ///
  /// In en, this message translates to:
  /// **'Upload images'**
  String get uploadSubmitButton;

  /// No description provided for @uploadProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Uploading {current} of {total}...'**
  String uploadProgressLabel(int current, int total);

  /// No description provided for @uploadSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 image uploaded successfully.} other{{count} images uploaded successfully.}}'**
  String uploadSuccessMessage(int count);

  /// No description provided for @uploadQuotaExceededError.
  ///
  /// In en, this message translates to:
  /// **'Storage limit exceeded for your account.'**
  String get uploadQuotaExceededError;

  /// No description provided for @uploadGenericError.
  ///
  /// In en, this message translates to:
  /// **'Could not upload all images.'**
  String get uploadGenericError;

  /// No description provided for @searchAlbumsHint.
  ///
  /// In en, this message translates to:
  /// **'Search albums by title or description...'**
  String get searchAlbumsHint;

  /// No description provided for @clearSearchTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearchTooltip;

  /// No description provided for @noMatchingAlbums.
  ///
  /// In en, this message translates to:
  /// **'No albums match \"{query}\".'**
  String noMatchingAlbums(String query);

  /// No description provided for @clearSearchButton.
  ///
  /// In en, this message translates to:
  /// **'Show all albums'**
  String get clearSearchButton;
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
      <String>['ca', 'en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ca':
      return AppLocalizationsCa();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
