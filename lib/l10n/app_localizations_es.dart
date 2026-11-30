// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'KeepYourPhoto';

  @override
  String get loginTitle => 'Iniciar sesión';

  @override
  String get loginSubtitle => 'Accede a tu biblioteca privada de fotos';

  @override
  String get usernameLabel => 'Nombre de usuario';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get usernameRequiredError => 'Introduce tu nombre de usuario.';

  @override
  String get passwordRequiredError => 'Introduce tu contraseña.';

  @override
  String get signInButton => 'Entrar';

  @override
  String get showPasswordTooltip => 'Mostrar contraseña';

  @override
  String get hidePasswordTooltip => 'Ocultar contraseña';

  @override
  String get logoutTooltip => 'Cerrar sesión';

  @override
  String get invalidCredentialsError =>
      'Nombre de usuario o contraseña incorrectos.';

  @override
  String get networkError =>
      'No se pudo conectar con el servidor. Comprueba tu conexión.';

  @override
  String get serverError => 'Error del servidor. Inténtalo de nuevo más tarde.';

  @override
  String get unexpectedError => 'Se ha producido un error inesperado.';

  @override
  String get newAlbumTileLabel => 'Nuevo álbum';

  @override
  String get createAlbumDialogTitle => 'Crear álbum';

  @override
  String get albumTitleLabel => 'Título';

  @override
  String get albumTitleRequiredError => 'Introduce un título para el álbum.';

  @override
  String get albumDescriptionLabel => 'Descripción';

  @override
  String get albumCoverLabel => 'Imagen de portada (opcional)';

  @override
  String get pickImageButton => 'Elegir imagen';

  @override
  String get changeImageButton => 'Cambiar imagen';

  @override
  String get removeImageButton => 'Por defecto';

  @override
  String get cancelButton => 'Cancelar';

  @override
  String get createButton => 'Crear';

  @override
  String get loadAlbumsError => 'No se han podido cargar los álbumes.';

  @override
  String get createAlbumError => 'No se ha podido crear el álbum.';

  @override
  String get retryButton => 'Reintentar';

  @override
  String albumPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos',
      one: '1 foto',
      zero: 'Sin fotos',
    );
    return '$_temp0';
  }

  @override
  String get emptyAlbumPhotos => 'Este álbum todavía no tiene fotos.';

  @override
  String get loadPhotosError => 'No se han podido cargar las fotos.';

  @override
  String get loadMorePhotosError => 'No se han podido cargar más fotos.';

  @override
  String get closeButtonTooltip => 'Cerrar';

  @override
  String get albumsNavLabel => 'Álbumes';

  @override
  String get uploadNavLabel => 'Importar';

  @override
  String get uploadPageTitle => 'Upload your images';

  @override
  String get uploadAlbumLabel => 'Álbum';

  @override
  String get uploadAlbumHint => 'Selecciona un álbum';

  @override
  String get uploadAlbumRequiredError => 'Selecciona un álbum.';

  @override
  String get uploadNoAlbumsMessage =>
      'Crea primero un álbum antes de importar imágenes.';

  @override
  String get uploadDescriptionLabel => 'Descripción (opcional)';

  @override
  String get uploadImagesLabel => 'Imágenes';

  @override
  String get uploadPickImagesButton => 'Seleccionar imágenes';

  @override
  String get uploadAddMoreImagesButton => 'Añadir más imágenes';

  @override
  String get uploadImagesRequiredError => 'Selecciona al menos una imagen.';

  @override
  String get uploadSubmitButton => 'Subir imágenes';

  @override
  String uploadProgressLabel(int current, int total) {
    return 'Subiendo $current de $total...';
  }

  @override
  String uploadSuccessMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count imágenes subidas correctamente.',
      one: '1 imagen subida correctamente.',
    );
    return '$_temp0';
  }

  @override
  String get uploadQuotaExceededError =>
      'Has superado el espacio de almacenamiento contratado.';

  @override
  String get uploadGenericError => 'No se han podido subir todas las imágenes.';

  @override
  String get searchAlbumsHint => 'Buscar álbumes por título o descripción...';

  @override
  String get clearSearchTooltip => 'Borrar búsqueda';

  @override
  String noMatchingAlbums(String query) {
    return 'Ningún álbum coincide con «$query».';
  }

  @override
  String get clearSearchButton => 'Mostrar todos los álbumes';
}
