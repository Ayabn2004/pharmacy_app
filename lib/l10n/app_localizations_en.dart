// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String welcome(String name) {
    return 'Welcome $name';
  }

  @override
  String get medicineStore => 'Medicine Store';

  @override
  String get orderHistory => 'Order History';

  @override
  String get viewOrders => 'View previous and current orders';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get chooseLanguage => 'Choose application language';

  @override
  String get english => 'English';

  @override
  String get french => 'French';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get enableDarkTheme => 'Enable dark theme';

  @override
  String get searchMedicine => 'Search for a medicine...';

  @override
  String get noMedicines => 'No medicines available';

  @override
  String get noMedicineFound => 'No medicine found';

  @override
  String available(int quantity) {
    return 'Available ($quantity)';
  }

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get failedLoad => 'Failed to load medicines';

  @override
  String get retry => 'Retry';

  @override
  String get logout => 'Logout';
}
