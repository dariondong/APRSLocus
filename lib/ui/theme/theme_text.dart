import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../widgets/common_widgets.dart' show S;
import '../../domain/theme/theme_controller.dart';

class Tx {
  final AppLocalizations s;

  const Tx(this.s);

  static Tx of(BuildContext context) => Tx(S.of(context));

  String _o(String key, String fallback) =>
      ThemeController.instance.textFor(key) ?? fallback;

  String get navMap => _o('map', s.map);
  String get navStations => _o('stations', s.stations);
  String get navMessages => _o('messages', s.messages);
  String get navPackets => _o('packets', s.packets);
  String get navSettings => _o('settings', s.settings);

  String byKey(String key) {
    switch (key) {
      case 'map':
        return navMap;
      case 'stations':
        return navStations;
      case 'messages':
        return navMessages;
      case 'packets':
        return navPackets;
      case 'settings':
        return navSettings;
      case 'radioCat':
        return _o(key, s.radioCat);
      case 'radioCatDesc':
        return _o(key, s.radioCatDesc);
      case 'beaconCat':
        return _o(key, s.beaconCat);
      case 'beaconCatDesc':
        return _o(key, s.beaconCatDesc);
      case 'connectionCat':
        return _o(key, s.connectionCat);
      case 'connectionCatDesc':
        return _o(key, s.connectionCatDesc);
      case 'displayCat':
        return _o(key, s.displayCat);
      case 'displayCatDesc':
        return _o(key, s.displayCatDesc);
      case 'deviceCat':
        return _o(key, s.deviceCat);
      case 'deviceCatDesc':
        return _o(key, s.deviceCatDesc);
      case 'dataCat':
        return _o(key, s.dataCat);
      case 'dataCatDesc':
        return _o(key, s.dataCatDesc);
      case 'advancedCat':
        return _o(key, s.advancedCat);
      case 'advancedCatDesc':
        return _o(key, s.advancedCatDesc);
      case 'updateCat':
        return _o(key, s.updateCat);
      case 'updateCatDesc':
        return _o(key, s.updateCatDesc);
      case 'honorWall':
        return _o(key, s.honorWall);
      case 'translateSettings':
        return _o(key, s.translateSettings);
      case 'exportAdif':
        return _o(key, s.exportAdif);
      case 'backupTitle':
        return _o(key, s.backupTitle);
      case 'about':
        return _o(key, s.about);
    }
    return key;
  }
}
