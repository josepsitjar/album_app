// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Catalan Valencian (`ca`).
class AppLocalizationsCa extends AppLocalizations {
  AppLocalizationsCa([String locale = 'ca']) : super(locale);

  @override
  String get appTitle => 'KeepYourPhoto';

  @override
  String get loginTitle => 'Inicia sessió';

  @override
  String get loginSubtitle => 'Accedeix a la teva biblioteca privada de fotos';

  @override
  String get usernameLabel => 'Nom d\'usuari';

  @override
  String get passwordLabel => 'Contrasenya';

  @override
  String get usernameRequiredError => 'Introdueix el teu nom d\'usuari.';

  @override
  String get passwordRequiredError => 'Introdueix la teva contrasenya.';

  @override
  String get signInButton => 'Entrar';

  @override
  String get showPasswordTooltip => 'Mostra la contrasenya';

  @override
  String get hidePasswordTooltip => 'Amaga la contrasenya';

  @override
  String get logoutTooltip => 'Tanca la sessió';

  @override
  String get invalidCredentialsError =>
      'Nom d\'usuari o contrasenya incorrectes.';

  @override
  String get networkError =>
      'No s\'ha pogut connectar amb el servidor. Comprova la teva connexió.';

  @override
  String get serverError => 'Error del servidor. Torna-ho a provar més tard.';

  @override
  String get unexpectedError => 'S\'ha produït un error inesperat.';

  @override
  String get newAlbumTileLabel => 'Nou àlbum';

  @override
  String get createAlbumDialogTitle => 'Crear àlbum';

  @override
  String get albumTitleLabel => 'Títol';

  @override
  String get albumTitleRequiredError => 'Introdueix un títol per a l\'àlbum.';

  @override
  String get albumDescriptionLabel => 'Descripció';

  @override
  String get albumCoverLabel => 'Imatge de portada (opcional)';

  @override
  String get pickImageButton => 'Triar imatge';

  @override
  String get changeImageButton => 'Canviar imatge';

  @override
  String get removeImageButton => 'Per defecte';

  @override
  String get cancelButton => 'Cancel·la';

  @override
  String get createButton => 'Crear';

  @override
  String get loadAlbumsError => 'No s\'han pogut carregar els àlbums.';

  @override
  String get createAlbumError => 'No s\'ha pogut crear l\'àlbum.';

  @override
  String get retryButton => 'Torna-ho a provar';

  @override
  String albumPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
      zero: 'Sense fotos',
    );
    return '$_temp0';
  }

  @override
  String get emptyAlbumPhotos => 'Aquest àlbum encara no té fotos.';

  @override
  String get loadPhotosError => 'No s\'han pogut carregar les fotos.';

  @override
  String get loadMorePhotosError => 'No s\'han pogut carregar més fotos.';

  @override
  String get closeButtonTooltip => 'Tanca';

  @override
  String get albumsNavLabel => 'Àlbums';

  @override
  String get uploadNavLabel => 'Importar';

  @override
  String get uploadPageTitle => 'Upload your images';

  @override
  String get uploadAlbumLabel => 'Àlbum';

  @override
  String get uploadAlbumHint => 'Selecciona un àlbum';

  @override
  String get uploadAlbumRequiredError => 'Selecciona un àlbum.';

  @override
  String get uploadNoAlbumsMessage =>
      'Crea primer un àlbum abans d\'importar imatges.';

  @override
  String get uploadDescriptionLabel => 'Descripció (opcional)';

  @override
  String get uploadImagesLabel => 'Imatges';

  @override
  String get uploadPickImagesButton => 'Seleccionar imatges';

  @override
  String get uploadAddMoreImagesButton => 'Afegir més imatges';

  @override
  String get uploadImagesRequiredError => 'Selecciona almenys una imatge.';

  @override
  String get uploadSubmitButton => 'Pujar imatges';

  @override
  String uploadProgressLabel(int current, int total) {
    return 'Pujant $current de $total...';
  }

  @override
  String uploadSuccessMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imatges pujades correctament.',
      one: '1 imatge pujada correctament.',
    );
    return '$_temp0';
  }

  @override
  String get uploadQuotaExceededError =>
      'Has superat l\'espai d\'emmagatzematge contractat.';

  @override
  String get uploadGenericError => 'No s\'han pogut pujar totes les imatges.';

  @override
  String get searchAlbumsHint => 'Cerca àlbums per títol o descripció...';

  @override
  String get clearSearchTooltip => 'Esborra la cerca';

  @override
  String noMatchingAlbums(String query) {
    return 'Cap àlbum coincideix amb «$query».';
  }

  @override
  String get clearSearchButton => 'Mostra tots els àlbums';
}
