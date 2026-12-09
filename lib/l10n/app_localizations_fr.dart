// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String welcome(String name) {
    return 'Bienvenue $name';
  }

  @override
  String get medicineStore => 'Pharmacie';

  @override
  String get orderHistory => 'Historique des commandes';

  @override
  String get viewOrders => 'Consulter les commandes précédentes et actuelles';

  @override
  String get settings => 'Paramètres';

  @override
  String get language => 'Langue';

  @override
  String get chooseLanguage => 'Choisir la langue de l\'application';

  @override
  String get english => 'Anglais';

  @override
  String get french => 'Français';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get enableDarkTheme => 'Activer le thème sombre';

  @override
  String get searchMedicine => 'Rechercher un médicament...';

  @override
  String get noMedicines => 'Aucun médicament disponible';

  @override
  String get noMedicineFound => 'Aucun médicament trouvé';

  @override
  String available(int quantity) {
    return 'Disponible ($quantity)';
  }

  @override
  String get outOfStock => 'Rupture de stock';

  @override
  String get failedLoad => 'Impossible de charger les médicaments';

  @override
  String get retry => 'Réessayer';

  @override
  String get logout => 'Déconnexion';
}
