// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'KeepYourPhoto';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginSubtitle => 'Access your private photo library';

  @override
  String get usernameLabel => 'Username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get usernameRequiredError => 'Please enter your username.';

  @override
  String get passwordRequiredError => 'Please enter your password.';

  @override
  String get signInButton => 'Sign in';

  @override
  String get showPasswordTooltip => 'Show password';

  @override
  String get hidePasswordTooltip => 'Hide password';

  @override
  String get logoutTooltip => 'Sign out';

  @override
  String get invalidCredentialsError => 'Invalid username or password.';

  @override
  String get networkError =>
      'Unable to reach the server. Check your connection.';

  @override
  String get serverError => 'Server error. Please try again later.';

  @override
  String get unexpectedError => 'An unexpected error occurred.';

  @override
  String get newAlbumTileLabel => 'New album';

  @override
  String get createAlbumDialogTitle => 'Create album';

  @override
  String get albumTitleLabel => 'Title';

  @override
  String get albumTitleRequiredError => 'Please enter an album title.';

  @override
  String get albumDescriptionLabel => 'Description';

  @override
  String get albumCoverLabel => 'Cover image (optional)';

  @override
  String get pickImageButton => 'Choose image';

  @override
  String get changeImageButton => 'Change image';

  @override
  String get removeImageButton => 'Use default';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get createButton => 'Create';

  @override
  String get loadAlbumsError => 'Could not load albums.';

  @override
  String get createAlbumError => 'Could not create the album.';

  @override
  String get retryButton => 'Retry';

  @override
  String albumPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'No photos',
    );
    return '$_temp0';
  }

  @override
  String get emptyAlbumPhotos => 'This album has no photos yet.';

  @override
  String get loadPhotosError => 'Could not load photos.';

  @override
  String get loadMorePhotosError => 'Could not load more photos.';

  @override
  String get closeButtonTooltip => 'Close';

  @override
  String get albumsNavLabel => 'Albums';

  @override
  String get uploadNavLabel => 'Upload';

  @override
  String get uploadPageTitle => 'Upload your images';

  @override
  String get uploadAlbumLabel => 'Album';

  @override
  String get uploadAlbumHint => 'Select an album';

  @override
  String get uploadAlbumRequiredError => 'Please select an album.';

  @override
  String get uploadNoAlbumsMessage =>
      'Create an album first before uploading images.';

  @override
  String get uploadDescriptionLabel => 'Description (optional)';

  @override
  String get uploadImagesLabel => 'Images';

  @override
  String get uploadPickImagesButton => 'Select images';

  @override
  String get uploadAddMoreImagesButton => 'Add more images';

  @override
  String get uploadImagesRequiredError => 'Please select at least one image.';

  @override
  String get uploadSubmitButton => 'Upload images';

  @override
  String uploadProgressLabel(int current, int total) {
    return 'Uploading $current of $total...';
  }

  @override
  String uploadSuccessMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count images uploaded successfully.',
      one: '1 image uploaded successfully.',
    );
    return '$_temp0';
  }

  @override
  String get uploadQuotaExceededError =>
      'Storage limit exceeded for your account.';

  @override
  String get uploadGenericError => 'Could not upload all images.';

  @override
  String get searchAlbumsHint => 'Search albums by title or description...';

  @override
  String get clearSearchTooltip => 'Clear search';

  @override
  String noMatchingAlbums(String query) {
    return 'No albums match \"$query\".';
  }

  @override
  String get clearSearchButton => 'Show all albums';
}
