// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Foster & Adopt';

  @override
  String get addAnnouncement => 'Ajouter une annonce';

  @override
  String get tabAdoption => 'Adoption';

  @override
  String get tabUrgency => 'Urgence';

  @override
  String get tabLost => 'Perdu/Trouvé';

  @override
  String get loginRequired => 'Connexion requise';

  @override
  String get loginMessage => 'Vous devez être connecté pour publier une annonce.';

  @override
  String get cancel => 'Annuler';

  @override
  String get login => 'Se connecter';

  @override
  String get myAnimals => 'Mes Annonces';

  @override
  String get favorites => 'Favoris';

  @override
  String get profile => 'Profil';

  @override
  String get searchHint => 'Chercher un animal...';

  @override
  String get city => 'Ville';

  @override
  String get animalType => 'Type d\'animal';

  @override
  String get statusPending => 'En attente';

  @override
  String get statusApproved => 'Approuvée';

  @override
  String get statusRejected => 'Rejetée';
}
