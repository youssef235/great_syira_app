import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class KurdishMaterialLocalizations extends DefaultMaterialLocalizations {
  const KurdishMaterialLocalizations();

  // Material widget translations in Kurdish
  @override
  String get okButtonLabel => 'Baş e';

  @override
  String get cancelButtonLabel => 'Betal bike';

  @override
  String get searchFieldLabel => 'Lêgerîn';

  @override
  String get selectAllButtonLabel => 'Hemû hilbijêre';

  @override
  String get clearButtonTooltip => 'Paqij bike';

  @override
  String get closeButtonTooltip => 'Bigire';

  @override
  String get backButtonTooltip => 'Vegere';

  @override
  String get deleteButtonTooltip => 'Jê bibe';

  @override
  String get nextPageTooltip => 'Rûpela paşîn';

  @override
  String get previousPageTooltip => 'Rûpela berê';

  @override
  String get firstPageTooltip => 'Rûpela yekem';

  @override
  String get lastPageTooltip => 'Rûpela dawî';

  @override
  String get refreshIndicatorSemanticLabel => 'Nûkirin';

  @override
  String get datePickerDateOrderString => 'dmy';

  @override
  String get dateRangePickerStartLabel => 'Destpêk';

  @override
  String get dateRangePickerEndLabel => 'Dawî';

  @override
  String get copyButtonLabel => 'Kopî bike';

  @override
  String get cutButtonLabel => 'Bibire';

  @override
  String get pasteButtonLabel => 'Pêve bike';

// Add more overrides as needed for other Material widgets
}

class KurdishMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const KurdishMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ku';

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    return const KurdishMaterialLocalizations();
  }

  @override
  bool shouldReload(KurdishMaterialLocalizationsDelegate old) => false;
}

class KurdishCupertinoLocalizations extends DefaultCupertinoLocalizations {
  const KurdishCupertinoLocalizations();

  // Cupertino widget translations in Kurdish
  @override
  String get alertDialogLabel => 'ئاگادارکردنەوە';

  @override
  String get anteMeridiemAbbreviation => 'پ.ن';

  @override
  String get postMeridiemAbbreviation => 'د.ن';

  @override
  String get todayLabel => 'ئەمشەو';

  @override
  String get datePickerDateOrderString => 'dmy';

  @override
  String get datePickerHourLabel => 'کاتژمێر';

  @override
  String get datePickerMinuteLabel => 'خولەک';

  @override
  // String get timerPickerHourLabel => 'کاتژمێر';
  //
  // @override
  // String get timerPickerMinuteLabel => 'خولەک';
  //
  // @override
  // String get timerPickerSecondLabel => 'چرکە';

  @override
  String get cutButtonLabel => 'Bibire';

  @override
  String get copyButtonLabel => 'Kopî bike';

  @override
  String get pasteButtonLabel => 'Pêve bike';

  @override
  String get selectAllButtonLabel => 'Hemû hilbijêre';

// Add more overrides as needed for other Cupertino widgets
}

class KurdishCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const KurdishCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ku';

  @override
  Future<CupertinoLocalizations> load(Locale locale) async {
    return const KurdishCupertinoLocalizations();
  }

  @override
  bool shouldReload(KurdishCupertinoLocalizationsDelegate old) => false;
}