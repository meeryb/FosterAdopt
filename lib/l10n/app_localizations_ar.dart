// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Foster & Adopt';

  @override
  String get addAnnouncement => 'إضافة إعلان';

  @override
  String get tabAdoption => 'تبني';

  @override
  String get tabUrgency => 'حالات عاجلة';

  @override
  String get tabLost => 'مفقودات';

  @override
  String get loginRequired => 'تسجيل الدخول مطلوب';

  @override
  String get loginMessage => 'يجب عليك تسجيل الدخول لتتمكن من نشر إعلانك.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get myAnimals => 'إعلاناتي';

  @override
  String get favorites => 'المفضلة';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get searchHint => 'بحث عن حيوان...';

  @override
  String get city => 'المدينة';

  @override
  String get animalType => 'نوع الحيوان';

  @override
  String get statusPending => 'قيد الانتظار';

  @override
  String get statusApproved => 'تمت الموافقة';

  @override
  String get statusRejected => 'مرفوض';
}
