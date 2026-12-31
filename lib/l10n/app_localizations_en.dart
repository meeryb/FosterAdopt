// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Foster & Adopt';

  @override
  String get addAnnouncement => 'Add Announcement';

  @override
  String get tabAdoption => 'Adoption';

  @override
  String get tabUrgency => 'Urgent';

  @override
  String get tabLost => 'Lost & Found';

  @override
  String get loginRequired => 'Login Required';

  @override
  String get loginMessage => 'You must be logged in to post an announcement.';

  @override
  String get cancel => 'Cancel';

  @override
  String get login => 'Login';

  @override
  String get myAnimals => 'My Listings';

  @override
  String get favorites => 'Favorites';

  @override
  String get profile => 'Profile';

  @override
  String get searchHint => 'Search for a pet...';

  @override
  String get city => 'City';

  @override
  String get animalType => 'Animal Type';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusRejected => 'Rejected';
}
