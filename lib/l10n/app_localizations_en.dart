// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'APRSlocus';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get confirm => 'Confirm';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get finish => 'Finish & Connect';

  @override
  String get previous => 'Previous';

  @override
  String get search => 'Search';

  @override
  String get settings => 'Settings';

  @override
  String get greetMorning => 'Good morning, ';

  @override
  String get greetNoon => 'Good noon, ';

  @override
  String get greetAfternoon => 'Good afternoon, ';

  @override
  String get greetEvening => 'Good evening, ';

  @override
  String get greetNight => 'Hello, ';

  @override
  String get about => 'About';

  @override
  String get logout => 'Exit';

  @override
  String get retry => 'Retry';

  @override
  String get all => 'All';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get moving => 'Moving';

  @override
  String get emergency => 'Emergency';

  @override
  String get fixed => 'Fixed';

  @override
  String get infrastructure => 'Digipeater';

  @override
  String get weather => 'Weather';

  @override
  String get fmo => 'FMO';

  @override
  String get mobile => 'Mobile';

  @override
  String get favorite => 'Favorite';

  @override
  String get grid => 'Grid';

  @override
  String get callsign => 'Callsign';

  @override
  String get speed => 'Speed';

  @override
  String get altitude => 'Altitude';

  @override
  String get course => 'Course';

  @override
  String get distance => 'Distance';

  @override
  String get bearing => 'Bearing';

  @override
  String get lastSeen => 'Last heard';

  @override
  String get latitude => 'Latitude';

  @override
  String get longitude => 'Longitude';

  @override
  String get station => 'Station';

  @override
  String get stations => 'Stations';

  @override
  String get messages => 'Messages';

  @override
  String get packets => 'Packets';

  @override
  String get map => 'Map';

  @override
  String get home => 'Home';

  @override
  String get connection => 'Connection';

  @override
  String get connected => 'Connected';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get connecting => 'Connecting';

  @override
  String get reconnect => 'Reconnect';

  @override
  String get server => 'Server';

  @override
  String get port => 'Port';

  @override
  String get passcode => 'Passcode';

  @override
  String get beacon => 'Position beacon';

  @override
  String get beaconInterval => 'Beacon interval (sec)';

  @override
  String get nextBeacon => 'Next beacon';

  @override
  String get beaconsSent => 'Beacons sent';

  @override
  String get symCatVehicles => 'Vehicles / Traffic';

  @override
  String get symCatBuildings => 'Buildings / Facilities';

  @override
  String get symCatNature => 'Weather / Nature';

  @override
  String get symCatAirWater => 'Air / Water';

  @override
  String get symCatComms => 'Comms / Other';

  @override
  String get homeBadgeLabel => 'Badge shown on home';

  @override
  String get homeBadgePickTitle => 'Choose a badge for home';

  @override
  String get homeBadgePickDesc =>
      'Pick one earned badge to keep on your home screen';

  @override
  String get simLocationHint => 'Use a simulated location (no GPS needed)';

  @override
  String get speedTierRules => 'Speed tiers';

  @override
  String get restoreDefaults => 'Restore defaults';

  @override
  String get speedTierDesc =>
      'The faster you move, the more often you report; each tier can have its own interval and icon (blank = my symbol).';

  @override
  String get speedTierShortIntervalWarn =>
      'Intervals under 60 s noticeably increase server load; 60 s or more is recommended.';

  @override
  String get addSpeedTier => 'Add speed tier';

  @override
  String get maxSpeedTiers => 'Up to 5 speed tiers';

  @override
  String get iconDefaultMySymbol => 'Icon · Default (my symbol)';

  @override
  String iconNamed(String name) {
    return 'Icon · $name';
  }

  @override
  String everyNSeconds(String sec) {
    return 'Every $sec s';
  }

  @override
  String get tierIdleTitle => 'Edit · Idle/low-speed tier';

  @override
  String get tierSpeedTitle => 'Edit · Speed tier';

  @override
  String get minSpeedKmh => 'Minimum speed (km/h)';

  @override
  String get intervalSeconds => 'Report interval (s)';

  @override
  String get idleTierDesc =>
      'Speeds below the first moving tier are reported with this tier';

  @override
  String get intervalLabel => 'Interval';

  @override
  String get unitSeconds => 's';

  @override
  String get pickBeaconIconDesc =>
      'Pick a beacon icon · \"Default\" keeps my symbol';

  @override
  String get defaultLabel => 'Default';

  @override
  String get deleteThisTier => 'Delete this tier';

  @override
  String get idleTierNotDeletable => 'The idle tier cannot be deleted';

  @override
  String get errMinSpeedInt => 'Minimum speed must be an integer >= 1';

  @override
  String get errIntervalInt => 'Interval must be an integer of at least 5 s';

  @override
  String get errTierDuplicate =>
      'That speed tier already exists; thresholds must be unique';

  @override
  String get wsUrlOptional => 'WebSocket URL (optional)';

  @override
  String get countryUnrestricted =>
      'No country selected · no restriction (all stations)';

  @override
  String get weatherWidget => 'Weather widget';

  @override
  String get groupChatLabel => 'Group chats';

  @override
  String nItems(String n) {
    return '$n';
  }

  @override
  String nMessages(String n) {
    return '$n';
  }

  @override
  String confirmDeleteMessages(String n) {
    return 'Delete all $n chat messages? This cannot be undone.';
  }

  @override
  String get weatherSimFollowLive => 'Follow live';

  @override
  String get wxClear => 'Clear';

  @override
  String get wxCloudy => 'Cloudy';

  @override
  String get wxOvercast => 'Overcast';

  @override
  String get wxLightRain => 'Light rain';

  @override
  String get wxModerateRain => 'Moderate rain';

  @override
  String get wxHeavyRain => 'Heavy rain';

  @override
  String get wxStormRain => 'Torrential rain';

  @override
  String get wxThunder => 'Thundershower';

  @override
  String get wxSnow => 'Snow';

  @override
  String get wxFog => 'Fog';

  @override
  String get weatherSimTitle =>
      'Weather simulation (preview background/effects/advice)';

  @override
  String get weatherSimDesc =>
      'After choosing, tap the weather pill in the top bar to preview; \"Follow live\" restores real weather';

  @override
  String get restartWizardConfirm =>
      'The first-run wizard will open again so you can reset your callsign, receive area and more.\\nYour current settings are kept; continue using the app after finishing the wizard.';

  @override
  String get restartWizardButton => 'Run again';

  @override
  String get pasteAprsPacketHint =>
      'Paste a raw APRS packet, e.g.\\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>Test';

  @override
  String beaconsSentCount(String n) {
    return '$n';
  }

  @override
  String get myBadgesAndAchievements => 'My badges and achievements';

  @override
  String get quitApp => 'Quit app';

  @override
  String get quitAppDesc =>
      'Quitting stops location reporting and background reception, and ends the process.';

  @override
  String get symCar => 'Car';

  @override
  String get openInBrowser => 'Open in browser';

  @override
  String get badgeWall => 'Badge wall';

  @override
  String get achievementWall => 'Achievement wall';

  @override
  String get mapTypeCartoPositron => 'Carto Positron (light vector)';

  @override
  String get mapTypeCarto => 'Carto Light';

  @override
  String get mapTypeCartoDark => 'Carto Dark';

  @override
  String get mapTypeCartoVoyager => 'Carto Voyager';

  @override
  String get mapTypeOsm => 'OSM Standard';

  @override
  String get mapTypeOsmHot => 'OSM Humanitarian';

  @override
  String get mapTypeOpenTopo => 'OpenTopo Terrain';

  @override
  String get terrainGroup => 'Terrain';

  @override
  String get mapTypeEsriTopo => 'Esri Topo (contours)';

  @override
  String get mapTypeEsriRelief => 'Esri Shaded Relief';

  @override
  String get mapTypeEsriHillshade => 'Esri Hillshade';

  @override
  String get tiandituGroup => 'Tianditu';

  @override
  String get mapTypeTianditu => 'Tianditu Vector';

  @override
  String get mapTypeTiandituImg => 'Tianditu Imagery';

  @override
  String get mapTypeTiandituTer => 'Tianditu Terrain';

  @override
  String get mapTypeEsriStreet => 'Esri Streets';

  @override
  String get mapTypeEsriSat => 'Esri Imagery';

  @override
  String get simulatedKeepAlive => 'Simulated location · keep-alive';

  @override
  String get symCatEmergency => 'Emergency';

  @override
  String get symSmallAircraft => 'Small aircraft';

  @override
  String myPositionSet(String grid) {
    return 'My position set, grid $grid';
  }

  @override
  String get tierIdleShort => 'Idle/low';

  @override
  String get symHouse => 'House';

  @override
  String get symPerson => 'Person';

  @override
  String get symTruck => 'Truck';

  @override
  String get symBicycle => 'Bicycle';

  @override
  String get symRv => 'RV';

  @override
  String get symWxStation => 'Weather station';

  @override
  String get symPolice => 'Police';

  @override
  String get symMotorcycle => 'Motorcycle';

  @override
  String get symSemi => 'Semi-trailer';

  @override
  String get symVan => 'Van';

  @override
  String get symJeep => 'Jeep';

  @override
  String get symBus => 'Bus';

  @override
  String get symTruckStop => 'Truck stop';

  @override
  String get symTrain => 'Train';

  @override
  String get symFireTruck => 'Fire truck';

  @override
  String get symPoliceCar => 'Police car';

  @override
  String get symSnowmobile => 'Snowmobile';

  @override
  String get symYagi => 'Yagi';

  @override
  String get symHospital => 'Hospital';

  @override
  String get symAmbulance => 'Ambulance';

  @override
  String get symFireStation => 'Fire station';

  @override
  String get symSchool => 'School';

  @override
  String get symMotel => 'Motel';

  @override
  String get symHotel => 'Hotel';

  @override
  String get symLaptop => 'Laptop';

  @override
  String get symPostOffice => 'Post office';

  @override
  String get symWeather => 'Weather';

  @override
  String get symWater => 'Water station';

  @override
  String get symHurricane => 'Hurricane';

  @override
  String get symHorse => 'Horseback';

  @override
  String get symDog => 'Dog';

  @override
  String get symCamping => 'Camping';

  @override
  String get symShelter => 'Shelter';

  @override
  String get symRedCross => 'Red Cross';

  @override
  String get symFireAlarm => 'Fire alarm';

  @override
  String get symEmergCenter => 'Emergency center';

  @override
  String get symCmdCenter => 'Command center';

  @override
  String get symHandicap => 'Handicapped';

  @override
  String get symBigAircraft => 'Large aircraft';

  @override
  String get symGlider => 'Glider';

  @override
  String get symBalloon => 'Balloon';

  @override
  String get symShip => 'Ship';

  @override
  String get symSailboat => 'Sailboat';

  @override
  String get symMobileSat => 'Mobile satellite';

  @override
  String get symSatAntenna => 'Satellite antenna';

  @override
  String get symDigi => 'Digital repeater';

  @override
  String get symDigiTower => 'Repeater tower';

  @override
  String get symMicE => 'Mic-E repeater';

  @override
  String get symNode => 'Node';

  @override
  String get symDxCluster => 'DX cluster';

  @override
  String get symHfGateway => 'HF gateway';

  @override
  String get symFileServer => 'File server';

  @override
  String get symTelephone => 'Telephone';

  @override
  String get symGrid => 'Grid';

  @override
  String get symXUnix => 'X/Unix';

  @override
  String get symFmoStation => 'FMO station';

  @override
  String get filter => 'Range filter';

  @override
  String get filterRadius => 'Radius (km)';

  @override
  String get maxStations => 'Max stations';

  @override
  String get receiveFilter => 'Callsign filter';

  @override
  String get receiveCountries => 'Countries';

  @override
  String get receiveOthers => 'Other stations';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get themeColor => 'Theme color';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Follow system';

  @override
  String get languageZh => '中文';

  @override
  String get languageEn => 'English';

  @override
  String get languageZhTw => '繁體中文';

  @override
  String get languageJa => '日本語';

  @override
  String get languageId => 'Bahasa Indonesia';

  @override
  String get languageEs => 'Spanish';

  @override
  String get displaySettings => 'Display settings';

  @override
  String get uiScale => 'UI scale';

  @override
  String get reloadUi => 'Reload UI';

  @override
  String get reloadDone => 'Reloaded';

  @override
  String get mapType => 'Map type';

  @override
  String get customMapTitle => 'Custom map';

  @override
  String get customMapLibrary => 'Manage custom maps';

  @override
  String get customMapImportImages => 'Import QR images in bulk';

  @override
  String get customMapLibraryEmpty =>
      'Add a source, scan a code, or select QR images.';

  @override
  String customMapSkippedImages(int count) {
    return 'Skipped $count unreadable images.';
  }

  @override
  String customMapImportedCount(int count) {
    return 'Added $count map sources.';
  }

  @override
  String get customMapEdit => 'Configure custom map';

  @override
  String get customMapName => 'Map name';

  @override
  String get customMapService => 'Server address (for relative paths)';

  @override
  String get customMapTemplate => 'Tile URL template';

  @override
  String get customMapTemplateHint =>
      'Enter a full URL or a server address and tile path. Ovital placeholders are supported.';

  @override
  String get customMapServerParts => 'Subdomain list or range (optional)';

  @override
  String get customMapProjection => 'Projection and coordinates';

  @override
  String get customMapMercator => 'Global Mercator (WGS84)';

  @override
  String get customMapChinaMercator => 'China Mercator (GCJ-02)';

  @override
  String get customMapGeographic => 'Latitude and longitude (WGS84)';

  @override
  String get customMapTileSize => 'Tile size';

  @override
  String get customMapMaxZoom => 'Maximum source zoom';

  @override
  String get customMapScanQr => 'Scan QR code';

  @override
  String get customMapQrImage => 'Open QR code image';

  @override
  String get customMapPasteQr => 'Paste QR code text';

  @override
  String get customMapScanHint =>
      'Point the camera at an Ovital map-sharing QR code.';

  @override
  String get customMapInvalidQr =>
      'This QR code could not be imported. Use an online custom map QR code shared from Ovital.';

  @override
  String get customMapUnreadableQrImage =>
      'Could not read a QR code from this image. Select a clear PNG or JPG image up to 16 MB.';

  @override
  String get customMapCameraError =>
      'Could not open the camera. Check camera permissions or go back and select a QR code image.';

  @override
  String get customMapInvalidName => 'Enter a map name.';

  @override
  String get customMapInvalidTemplate =>
      'Enter a valid HTTP(S) URL with placeholders for zoom, column, and row.';

  @override
  String get customMapInvalidServerParts =>
      'Check the subdomain list or range, such as a-c or 1-4.';

  @override
  String get customMapInvalidZoom =>
      'Mercator supports levels 0–24. Latitude and longitude supports 1–24.';

  @override
  String get customMapDeleteTitle => 'Delete this custom map?';

  @override
  String get unit => 'Unit';

  @override
  String get coordDatum => 'Datum';

  @override
  String get stationSettings => 'Station settings';

  @override
  String get connectionSettings => 'Connection settings';

  @override
  String get chatSettings => 'Chat settings';

  @override
  String get dataSettings => 'Data settings';

  @override
  String get advancedSettings => 'Advanced settings';

  @override
  String get sponsors => 'Sponsors';

  @override
  String get sponsorsThanks => 'Thanks to every supporter';

  @override
  String get send => 'Send';

  @override
  String get receive => 'Receive';

  @override
  String get clear => 'Clear';

  @override
  String get copy => 'Copy';

  @override
  String get copied => 'Copied';

  @override
  String get version => 'Version';

  @override
  String get location => 'Location';

  @override
  String get gpsStatus => 'GPS status';

  @override
  String get myLocation => 'My location';

  @override
  String get track => 'Track';

  @override
  String get forwardingPath => 'Path';

  @override
  String get relatedStations => 'Related stations';

  @override
  String get openInMap => 'View on map';

  @override
  String get openInOvital => 'Open in OvitalMap';

  @override
  String get ovitalOpened => 'Located in OvitalMap';

  @override
  String get ovitalFallback =>
      'Could not reach OvitalMap: enable its Web third-party interface under Settings → Advanced (default port 57699). Coordinates were copied; paste them into OvitalMap\'s search box.';

  @override
  String get navigate => 'Navigate';

  @override
  String get messageSent => 'Message sent';

  @override
  String get enterMessage => 'Type a message';

  @override
  String get noData => 'No data';

  @override
  String get searchHint => 'Search callsign / type / grid / comment…';

  @override
  String get notFound => 'No stations found';

  @override
  String get totalStations => 'Total';

  @override
  String get sortBy => 'Sort';

  @override
  String get sortCall => 'Callsign';

  @override
  String get sortRecent => 'Recent';

  @override
  String get sortDistance => 'Distance';

  @override
  String get sortStatus => 'Status';

  @override
  String get typeFilter => 'Type';

  @override
  String get aprslocusOnly => 'APRSlocus';

  @override
  String get confirmDelete => 'Delete this item?';

  @override
  String get confirmRestartOobe =>
      'This will re-open the setup wizard to configure callsign, receive region, etc.\nYour current settings will be kept.';

  @override
  String get restartWizard => 'Run setup wizard again';

  @override
  String get restartWizardTitle => 'Run setup wizard again?';

  @override
  String get oobeFilterTitle => 'Choose receive region';

  @override
  String get oobeFilterDesc =>
      'Tick the countries/regions to receive. Leave all unselected to receive every station with no restriction.';

  @override
  String get oobeWelcomeTitle => 'Welcome to APRSlocus';

  @override
  String get oobeWelcomeRealMap => 'Live map';

  @override
  String get oobeWelcomeGps => 'GPS position beaconing';

  @override
  String get oobeWelcomeMsg => 'APRS messages';

  @override
  String get oobeWelcomeIs => 'APRS-IS feed';

  @override
  String get oobeCallTitle => 'Set callsign';

  @override
  String get oobeSymbolTitle => 'Choose station symbol';

  @override
  String get oobeServerTitle => 'Server (optional)';

  @override
  String get weatherData => 'Weather data';

  @override
  String get fmoInfo => 'FMO info';

  @override
  String get aprslocusInfo => 'APRSlocus info';

  @override
  String get locationInfo => 'Location';

  @override
  String get recentPackets => 'Recent packets';

  @override
  String get quickActions => 'Quick actions';

  @override
  String get copyCoords => 'Copy coords';

  @override
  String get copyGrid => 'Copy grid';

  @override
  String get sender => 'Sender';

  @override
  String get time => 'Time';

  @override
  String get message => 'Message';

  @override
  String get groupChat => 'Group chat';

  @override
  String get newGroup => 'New group';

  @override
  String get sendTo => 'Send to';

  @override
  String get filterRule => 'Filter rule';

  @override
  String get saveAndApply => 'Save & apply filter';

  @override
  String get useMyLocation => 'Use my position as filter center';

  @override
  String get noFixYet => 'No location fix yet; current position is unavailable';

  @override
  String get invalidCoords => 'Enter valid latitude, longitude, and radius';

  @override
  String get filterSaved => 'Filter saved and applied';

  @override
  String get stationsShown => 'Stations';

  @override
  String get settingsDesc => 'Station, location, links & data';

  @override
  String get radioCat => 'Station';

  @override
  String get radioCatDesc => 'Callsign · SSID · Symbol';

  @override
  String get beaconCat => 'Beaconing';

  @override
  String get beaconCatDesc => 'GPS · Beaconing · Manual position';

  @override
  String get connectionCat => 'Servers';

  @override
  String get connectionCatDesc => 'Two links · filter range';

  @override
  String get displayCat => 'Display';

  @override
  String get displayCatDesc => 'Coords · Theme';

  @override
  String get chatCat => 'Chat';

  @override
  String get chatCatDesc => 'History · Contacts';

  @override
  String get dataCat => 'Data';

  @override
  String get dataCatDesc => 'Clear local data';

  @override
  String get advancedCat => 'Advanced';

  @override
  String get advancedCatDesc => 'Lab · Developer';

  @override
  String get updateCat => 'Update';

  @override
  String get updateCatDesc => 'Check for updates';

  @override
  String get checkUpdate => 'Check update';

  @override
  String get myStationSettings => 'My station';

  @override
  String get myStationSettingsDesc => 'Callsign · SSID · Symbol · Beaconing';

  @override
  String get oobeWelcomeDesc => 'Start configuring your APRS station';

  @override
  String get oobeCallDesc => 'Enter your callsign';

  @override
  String get oobeSymbolDesc =>
      'The symbol represents your station type and is sent with position beacons';

  @override
  String get oobeServerDesc =>
      'Leave it empty to connect to no server at all - the app then works locally only. This software neither provides nor recommends any server address; if you want to go online, enter a server and port you trust yourself.';

  @override
  String get wizard => 'Setup wizard';

  @override
  String get setStep => 'Step';

  @override
  String get chooseSymbol => 'Choose station symbol';

  @override
  String get settingsSubtitle => 'Map coordinates & display preferences';

  @override
  String get stationSettingsSubtitle => 'Callsign, symbol & beaconing';

  @override
  String get connectionSettingsSubtitle =>
      'Both links can be online at once, each getting its own copy of every packet.';

  @override
  String get chatSettingsSubtitle => 'Message history & contacts';

  @override
  String get dataSettingsSubtitle => 'Local data management';

  @override
  String get advancedSettingsSubtitle => 'Lab & developer tools';

  @override
  String get stationListTitle => 'Stations';

  @override
  String get filters => 'Filters';

  @override
  String get clearAll => 'Clear all';

  @override
  String get statusFilter => 'Status';

  @override
  String get typeGroup => 'Type';

  @override
  String get appFilter => 'App';

  @override
  String get mapMenu => 'Map menu';

  @override
  String get mapTypeTitle => 'Map type';

  @override
  String get selectMapType => 'Select map type';

  @override
  String get showTrails => 'Show tracks';

  @override
  String get showStations => 'Show stations';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutSubtitle => 'APRS client · tracking & map';

  @override
  String get author => 'Author';

  @override
  String get codeContributions => 'Code contributions';

  @override
  String get codeContributionI18n => 'Internationalization / English UI';

  @override
  String get codeContributionZhTw => 'Traditional Chinese UI';

  @override
  String get icomTitleSubtitle =>
      'Direct Icom LAN radio (IC-705 / IC-9700 / IC-7610 / IC-905): 12 kHz PCM audio and CI-V control';

  @override
  String get icomLinkStatusTitle => 'Radio link status';

  @override
  String icomLinkConnected(String model) {
    return 'LAN link established with $model';
  }

  @override
  String get icomLinkHandshaking => 'Not connected or handshaking';

  @override
  String icomBindHint(String model) {
    return 'When on, the APRS audio source binds directly to the $model LAN link';
  }

  @override
  String get icomLinkPhase => 'Link phase';

  @override
  String get icomRfStats => 'RF RX/TX stats';

  @override
  String get icomAudioFmt => '12000 Hz (LPCM 16-bit mono)';

  @override
  String get icomProcessing => 'Working...';

  @override
  String get icomDisconnectRadio => 'Disconnect radio';

  @override
  String icomConnectRadio(String model) {
    return 'Connect $model now';
  }

  @override
  String get icomNetworkTitle => 'Radio network settings';

  @override
  String get icomNetworkSubtitle =>
      'Pick a radio preset and set the IP and Network User credentials';

  @override
  String get icomModelPreset => 'Radio preset';

  @override
  String get icomIpHint => 'Radio IP address';

  @override
  String get icomUserHint => 'Radio Network User name';

  @override
  String get icomPassHint => 'Radio Network User password';

  @override
  String get icomCredHint =>
      'Note: the username and password must match the radio\'s internal Network User Setting exactly.';

  @override
  String get icomCivTitle => 'CI-V control & transmit';

  @override
  String get icomCivSubtitle => 'PTT auto control, TX delay and beacon options';

  @override
  String get icomRfBeaconHint =>
      'Allow the radio to beacon automatically over RF (half-duplex: listen is muted while transmitting).';

  @override
  String get icomTxDelayLabel => 'TX preamble delay (TX Delay, ms)';

  @override
  String get icomCivAddrLabel => 'Radio CI-V address (hex)';

  @override
  String get icomControllerAddr => 'Controller address';

  @override
  String get icomControllerAddrValue => '0xE0 (default)';

  @override
  String get icomGuideTitle => 'Radio setup guide';

  @override
  String get icomGuideSubtitle =>
      'Required preparation steps on the Icom radio';

  @override
  String get icomGuide1Title => 'Network connection';

  @override
  String get icomGuide1Body =>
      'On the IC-705, choose Connect to Network in MENU → SET → WLAN Set to join your router\'s Wi-Fi, or Access Point to host a hotspot for the phone; the IC-9700 / IC-7610 / IC-905 can plug into a router LAN port or join via a wireless bridge.';

  @override
  String get icomGuide2Title => 'Add a Network User';

  @override
  String get icomGuide2Body =>
      'Go to WLAN Set / Network Set → Network User Setting, add a user (with username and password) and allow the connection.';

  @override
  String get icomGuide3Title => 'Confirm the CI-V address and port';

  @override
  String get icomGuide3Body =>
      'Go to MENU → SET → Connectors → CI-V and confirm the CI-V Address and control port.';

  @override
  String get icomGuide4Title => 'Set mode and frequency';

  @override
  String get icomGuide4Body => 'Set the radio\'s mode for that band to FM-D.';

  @override
  String get icomLogTitle => 'Radio comms diagnostic log';

  @override
  String get icomLogSubtitle =>
      'Inspect Icom LAN control packets and CI-V traffic';

  @override
  String get icomLogEmpty => 'No comms log yet';

  @override
  String get icomPhaseOpeningSockets => 'Opening ports…';

  @override
  String get icomPhaseDiscovering => 'Discovering radio…';

  @override
  String get icomPhaseAuthenticating => 'Signing in to radio…';

  @override
  String get icomPhaseNegotiating => 'Negotiating audio stream…';

  @override
  String get icomPhaseOpeningStreams => 'Opening streams…';

  @override
  String get icomPhaseReady => 'Connected (awaiting audio)';

  @override
  String get icomPhaseReceiving => 'Connected (receiving)';

  @override
  String get icomPhaseReconnect => 'Link dropped — reconnecting…';

  @override
  String get icomPhaseFailed => 'Connection failed';

  @override
  String get icomPhaseUnsupported =>
      'This platform does not support the IC-705 LAN link';

  @override
  String icomSwitchTitle(String model) {
    return 'WLAN radio ($model)';
  }

  @override
  String get icomLanAddr => 'Radio address';

  @override
  String icomCardActive(String model) {
    return 'The $model LAN direct link is currently active.';
  }

  @override
  String icomConnectingTo(String radio) {
    return 'Connecting to $radio';
  }

  @override
  String icomConnectTitle(String radio) {
    return 'Connect $radio radio';
  }

  @override
  String icomConnectingSub(String radio, String tnc) {
    return 'Connecting to $radio ($tnc)…';
  }

  @override
  String icomDescHost(String host) {
    return '$host · LAN direct radio RX/TX and CI-V control';
  }

  @override
  String icomDescRadio(String radio) {
    return 'Send/receive and control the $radio over a direct LAN link';
  }

  @override
  String get modelIc705Desc =>
      'Portable all-mode QRP radio (built-in Wi-Fi AP / STA)';

  @override
  String get modelIc9700Desc =>
      'VHF/UHF/1.2 GHz all-mode base (Ethernet LAN / Wi-Fi)';

  @override
  String get modelIc7610Desc =>
      'HF/50 MHz dual-receiver SDR base (Ethernet LAN)';

  @override
  String get modelIc905Desc =>
      '144 MHz–10 GHz all-mode microwave radio (Ethernet LAN)';

  @override
  String get modelCustomName => 'Custom / other';

  @override
  String get modelCustomDesc => 'Set a custom Icom CI-V address and port';

  @override
  String get assetWindowsPackage => 'Windows installer';

  @override
  String get assetApkPackage => 'APK package';

  @override
  String get honorTagPerseverance => 'Wellness';

  @override
  String get agentMode => 'Agent mode';

  @override
  String get agentModeDesc =>
      'Shows an AI chat box that can change settings, send messages and look up stations (bring your own API key)';

  @override
  String get agentSettings => 'Agent settings';

  @override
  String get agentSettingsDesc =>
      'API base URL / key / model, and which actions the agent may perform';

  @override
  String get agentEnabled => 'Enable agent';

  @override
  String get agentBaseUrl => 'API base URL';

  @override
  String get agentApiKey => 'API key';

  @override
  String get agentModel => 'Model';

  @override
  String get agentPreset => 'Preset';

  @override
  String get agentPresetCustom => 'Custom';

  @override
  String get agentSystemPrompt => 'System prompt (optional)';

  @override
  String get agentAllowSend => 'Allow sending messages';

  @override
  String get agentAllowSendDesc =>
      'Let the agent send direct messages, group messages and beacons';

  @override
  String get agentAllowSettings => 'Allow changing settings';

  @override
  String get agentAllowSettingsDesc =>
      'Let the agent change app settings (off = read-only)';

  @override
  String get agentTest => 'Test connection';

  @override
  String get agentTesting => 'Testing…';

  @override
  String agentTestOk(String model) {
    return 'Connected: $model';
  }

  @override
  String get agentNeedConfig =>
      'Please fill in the API base URL, key and model';

  @override
  String get agentChatTitle => 'Agent assistant';

  @override
  String get agentInputHint => 'Tell the agent what to do…';

  @override
  String get agentSend => 'Send';

  @override
  String get agentClear => 'Clear chat';

  @override
  String get agentClearConfirm => 'Clear this conversation?';

  @override
  String get agentWelcome =>
      'Hi, I am the APRSLocus agent assistant. Ask me to change settings, send messages or look up stations. Please set your API key in “Agent settings” first.';

  @override
  String get agentThinking => 'Thinking…';

  @override
  String agentError(String msg) {
    return 'Error: $msg';
  }

  @override
  String get agentConfirmTitle => 'The agent wants to run an action';

  @override
  String get agentConfirmRun => 'Allow';

  @override
  String get agentConfirmDeny => 'Deny';

  @override
  String get agentDenied => 'Action denied';

  @override
  String get agentExecuted => 'Done';

  @override
  String get agentToolResult => 'Tool result';

  @override
  String get agentStopped => 'Stopped';

  @override
  String get agentStop => 'Stop';

  @override
  String get agentOpenSettings => 'Agent settings';

  @override
  String get agentNeedsEnable => 'Enable “Agent mode” in Lab features first';

  @override
  String agentToolCalling(String name) {
    return 'Running: $name';
  }

  @override
  String get agentMinimize => 'Minimize';

  @override
  String get agentApiKeyTip =>
      'The key is stored on this device only and is never sent to any APRSlocus server.';

  @override
  String get agentPresetHint => 'Quickly fill the API URL and model';

  @override
  String get agentInterfaceSection => 'API configuration';

  @override
  String get agentPermissions => 'Permissions';

  @override
  String get agentMemory => 'Long-term memory';

  @override
  String get agentMemoryDesc =>
      'Let the agent remember your preferences across chats';

  @override
  String get agentMemoryOn => 'Enable long-term memory';

  @override
  String get agentMemoryHint =>
      'The agent can call the remember/forget tools, or just take “remember …”. Stored on this device only.';

  @override
  String get agentMemoryEmpty =>
      'No memories yet. Tell the agent “remember …” to add one.';

  @override
  String get agentMemoryClear => 'Clear all memories';

  @override
  String get agentMemoryClearConfirm =>
      'Clear all long-term memories? This cannot be undone.';

  @override
  String get agentCompress => 'Conversation compression';

  @override
  String get agentCompressDesc =>
      'Fold old turns into a summary when history grows, to save context';

  @override
  String get agentCompressOn => 'Enable auto compression';

  @override
  String get agentCompressHint =>
      'Compresses beyond ~40 messages. The summary stays in the system prompt; recent turns are untouched.';

  @override
  String get agentCompressNow => 'Compress now';

  @override
  String get agentCompressNothing => 'Nothing to compress';

  @override
  String get agentCompressDone => 'Conversation compressed';

  @override
  String get agentAllowNetwork => 'Allow network requests';

  @override
  String get agentAllowNetworkDesc =>
      'Let the agent make HTTP requests (GET / POST / PUT / DELETE…). Off by default; every request still asks you first.';

  @override
  String get agentNoFinalAnswer =>
      'Reached the per-turn limit for tool actions, so no conclusion could be produced. Send “continue” to let it carry on.';

  @override
  String get agentTool_http_request => 'Make a network request';

  @override
  String get agentTool_save_memory => 'Remember a fact';

  @override
  String get agentTool_list_memories => 'Read memories';

  @override
  String get agentTool_forget_memory => 'Forget a fact';

  @override
  String get huangyanTitle => 'Huangyan Island';

  @override
  String get huangyanBadge => 'Hidden station · Chinese territory';

  @override
  String get huangyanTagline =>
      'An atoll in the eastern Zhongsha Islands, South China Sea — Chinese territory';

  @override
  String get huangyanShort =>
      'Chinese territory · atoll in the eastern Zhongsha Islands, South China Sea';

  @override
  String get huangyanGrid => 'OL98gd';

  @override
  String get huangyanGeoHead => 'Geography';

  @override
  String get huangyanGeoBody =>
      'Huangyan Island (also known as Scarborough Shoal) lies in the eastern Zhongsha Islands of the South China Sea. It is a large, roughly isosceles-triangular atoll with a perimeter of about 55 km and a reef area of roughly 150 km², enclosing a lagoon about 15 km long. Most of the reef rim is submerged; parts emerge at low tide, making it the only feature of the Zhongsha Islands that breaks the surface.';

  @override
  String get huangyanHistoryHead => 'History';

  @override
  String get huangyanHistory1 =>
      'Chinese records of Huangyan Island go back centuries. In 1297 the Yuan-dynasty astronomer Guo Shoujing set up an observation point in these waters during the \"four-seas survey\"; later official maps and nautical documents consistently placed it within Chinese territory, and fishermen from Hainan and Guangdong have worked these waters for generations under the name \"Huangyan\". Western charts later adopted the name Scarborough Shoal.';

  @override
  String get huangyanHistory2 =>
      'In modern times the Chinese government has continuously exercised sovereignty and jurisdiction over Huangyan Island and its adjacent waters. In 1983 the China Committee on Geographical Names formally published the standard name \"Huangyan Island\".';

  @override
  String get huangyanHamHead => 'Amateur radio';

  @override
  String get huangyanHamBody =>
      'In amateur radio, Huangyan Island is known by the DXCC entity prefix BS7. In 1995 Chinese and international amateurs mounted the BS7H DXpedition, putting the atoll on the air for the first time and earning it a reputation as a rare and sought-after DX destination.';

  @override
  String get huangyanLegal =>
      'Material on this card is provided for amateur-radio educational display only. Huangyan Island is Chinese territory, over which China has indisputable sovereignty, as it does over its adjacent waters.';

  @override
  String get huangyanTagReef => 'Coral atoll';

  @override
  String get huangyanTagDxcc => 'DXCC BS7';

  @override
  String get huangyanTagAxis => 'Zhongsha Islands';

  @override
  String get huangyanFootNote =>
      'Compiled from public geographic and historical sources for educational reference only.';

  @override
  String get huangyanOpen => 'Open the introduction';

  @override
  String get agentTabConnection => 'Connection';

  @override
  String get agentTabPermissions => 'Permissions';

  @override
  String get agentTabAutomation => 'Automation';

  @override
  String get agentSystemPromptHint => 'Leave empty to use the built-in prompt';

  @override
  String get agentAlwaysAllow => 'Always allow';

  @override
  String get agentAlwaysAllowDesc =>
      'These tools run without asking. Tap “Always allow” on the confirm bar to add one.';

  @override
  String get agentAlwaysAllowEmpty =>
      'None yet. Tap “Always allow” on a confirm bar to add one.';

  @override
  String get agentAlwaysAllowClear => 'Clear all';

  @override
  String get agentAutoReply => 'Auto reply';

  @override
  String get agentAutoReplyDesc =>
      'Let the agent answer new messages automatically (experimental)';

  @override
  String get agentAutoReplyOn => 'Enable auto reply';

  @override
  String get agentAutoReplyHint =>
      'Direct messages only; limited by quiet hours and a cooldown; requires “Allow sending messages”.';

  @override
  String get agentReplyGroups => 'Also reply in groups';

  @override
  String get agentReplyGroupsDesc =>
      'Speaking automatically in groups is riskier; off by default';

  @override
  String get agentQuietHours => 'Quiet hours';

  @override
  String get agentQuietHoursDesc =>
      'e.g. 23:00-07:00; empty = no limit. No auto reply in this window.';

  @override
  String get agentTasks => 'Scheduled tasks';

  @override
  String get agentTasksDesc => 'Run an instruction later automatically';

  @override
  String get agentTasksEmpty => 'No scheduled tasks yet';

  @override
  String get agentTaskNew => 'New scheduled task';

  @override
  String get agentTaskPrompt => 'Instruction';

  @override
  String get agentTaskPromptHint =>
      'e.g. summarize stations heard in the last hour';

  @override
  String get agentTaskInterval => 'Interval (minutes)';

  @override
  String get agentTaskIntervalHint => '0 = run once; repeating min 1 min';

  @override
  String get agentTaskCreate => 'Create';

  @override
  String get agentTaskDelete => 'Delete';

  @override
  String agentTaskEvery(int n) {
    return 'Every $n min';
  }

  @override
  String get agentTaskOnce => 'Once';

  @override
  String agentAutoReplyPrompt(String from, String text) {
    return '[Auto reply] $from sent you: $text\nYou may call read-only tools (stations, messages, …) for facts, but do not change settings or send anything. Output only the single message to send back.';
  }

  @override
  String get agentTool_get_app_state => 'Read app state';

  @override
  String get agentTool_list_groups => 'List groups';

  @override
  String get agentTool_search_stations => 'Search stations';

  @override
  String get agentTool_list_stations => 'List stations';

  @override
  String get agentTool_station_detail => 'Station details';

  @override
  String get agentTool_read_messages => 'Read messages';

  @override
  String get agentTool_send_message => 'Send message';

  @override
  String get agentTool_send_beacon_now => 'Send beacon now';

  @override
  String get agentTool_set_preferences => 'Change preferences';

  @override
  String get agentTool_set_station_filters => 'Change station filters';

  @override
  String get agentTool_set_nickname => 'Change callsign info';

  @override
  String get agentTool_navigate => 'Switch screen';

  @override
  String get agentTool_create_task => 'Create scheduled task';

  @override
  String get agentTool_list_tasks => 'List scheduled tasks';

  @override
  String get agentTool_cancel_task => 'Cancel scheduled task';

  @override
  String get agentTool_set_connection_server => 'Change server address';

  @override
  String get agentTool_set_connection_source => 'Change connection source';

  @override
  String get agentTool_connect => 'Connect';

  @override
  String get agentTool_disconnect => 'Disconnect';

  @override
  String get agentTool_nearby_stations => 'Nearby stations';

  @override
  String get agentTool_reply_message => 'Reply to message';

  @override
  String get agentTool_send_group_message => 'Send group message';

  @override
  String get agentTool_create_group => 'Create group';

  @override
  String get agentTool_set_task_enabled => 'Pause/resume task';

  @override
  String get agentTool_list_strategy => 'List strategy map';

  @override
  String get agentTool_strategy_add_point => 'Add marker';

  @override
  String get agentTool_strategy_add_rally => 'Add rally point';

  @override
  String get agentTool_strategy_add_circle => 'Add circle';

  @override
  String get agentTool_strategy_add_line => 'Add line';

  @override
  String get agentTool_strategy_update => 'Edit strategy element';

  @override
  String get agentTool_strategy_delete => 'Delete strategy element';

  @override
  String get agentTool_strategy_clear => 'Clear strategy map';

  @override
  String get agentTool_strategy_request_snapshot => 'Request map snapshot';

  @override
  String get agentTool_unknown => 'Run action';

  @override
  String get agentMessageTasks => 'Message triggers';

  @override
  String get agentMessageTasksDesc =>
      'Run an instruction when a new message arrives';

  @override
  String get agentMessageTasksEmpty => 'No message triggers yet';

  @override
  String get agentMessageTaskNew => 'New message trigger';

  @override
  String get agentMessageTaskPromptHint =>
      'e.g. note the location in this message';

  @override
  String get agentMessageTaskEvery => 'On incoming message';

  @override
  String agentMessageTaskRunPrompt(
    int n,
    String task,
    String from,
    String text,
  ) {
    return '[Message trigger] Your message-trigger task #$n fired.\nTask instruction: $task\nIncoming message from $from: $text\nCarry out the task instruction and output only the result or conclusion, not this notice.';
  }

  @override
  String get agentNoticeTitle => 'AI agent notice';

  @override
  String get agentNoticeAccept => 'Agree and enable';

  @override
  String get agentNoticeDecline => 'Not now';

  @override
  String get agentNoticeBody =>
      'The AI agent sends your conversation and the local data it reads (stations, location, messages, settings, …) to the third-party model service you configure (e.g. OpenAI, DeepSeek, a self-hosted endpoint) for processing. Do not share state secrets, trade secrets, personal privacy or sensitive location information in the chat.\n\nYou are responsible for confirming that the model service you choose is lawful and compliant, and you bear the consequences of any cross-border data transfer or personal-data processing. We do not operate any such service and have no affiliation, agency or partnership with it.\n\nBy default the agent can only read data; actions with side effects (sending messages, changing settings) require your separate authorization and per-action confirmation, and you can disable the agent at any time.\n\nTapping \"Agree and enable\" means you have read, understood and accepted the above (see the agent clauses of the User Agreement).';

  @override
  String get agentStreamReply => 'Stream replies';

  @override
  String get agentStreamReplyDesc =>
      'Show the text while the model is still writing it. If the backend cannot stream, the whole reply is shown at once instead — never fewer replies.';

  @override
  String get agentToolHistory => 'Tool activity';

  @override
  String get agentToolHistoryEmpty =>
      'No tool activity yet. Ask the agent to do something and each call will show up here.';

  @override
  String agentToolWorking(String tool) {
    return 'Working: $tool';
  }

  @override
  String get agentToolDenied => 'Denied';

  @override
  String get agentToolFailed => 'Failed';

  @override
  String get codeContributionTranslation => 'Translation';

  @override
  String get dataSourceTxHint =>
      'Position/status beacons go to every connected link by default; messages use only the selected Message path.';

  @override
  String get dataSourceTxBadge => 'TX';

  @override
  String get dataSourceIgateHint =>
      'To run a gateway (relay RF packets to the internet), enable both APRS-IS and TNC/audio, then turn on “Gateway” below.';

  @override
  String get igateTitle => 'Gateway (iGate)';

  @override
  String get igateSubtitle => 'Relay packets heard on RF into APRS-IS';

  @override
  String get igateEnable => 'Enable gateway';

  @override
  String get igateHint =>
      'Packets heard on RF are forwarded to APRS-IS, tagged with qAr/qAR and your callsign to mark their origin. Requires both APRS-IS and an RF source (TNC / audio / K10 / waypoints) enabled.';

  @override
  String get igateNeedRf =>
      'No RF source yet: tick TNC, audio, K10 or waypoints under “Data source” above, otherwise the gateway has nothing to relay from.';

  @override
  String get igateNeedIs =>
      'APRS-IS is not enabled: tick it above, otherwise the gateway has nowhere to relay to.';

  @override
  String get igateTwoWay => 'Two-way gateway (forward messages to RF)';

  @override
  String get igateTwoWayHint =>
      'When on, this **transmits on RF**: only point-to-point messages addressed to a station recently heard on RF are forwarded (broadcasts such as positions/weather are not, to avoid filling the channel). When off, RF→IS only.';

  @override
  String get igateStatToIs => 'Relayed → APRS-IS';

  @override
  String get igateStatToRf => 'Relayed → RF';

  @override
  String get igateStatDup => 'Duplicates dropped';

  @override
  String get igateResetStats => 'Reset counters';

  @override
  String get igateStatRfSeen => 'Heard on RF';

  @override
  String get igateStatBlocked => 'Loop-protection rejects';

  @override
  String get igateStatOwn => 'Own-call rejects';

  @override
  String get igateAllowOwn => 'Upload own-call RF packets';

  @override
  String get igateAllowOwnHint =>
      'Off by default: RF packets whose source callsign equals your own callsign are not uploaded to APRS-IS (the usual iGate rule, so a packet you already injected is not injected twice). But some radios (e.g. RT-950 Pro) produce APRS beacons that only go out over the air and never reach the internet — this Bluetooth link is their only path, so the rule would keep them offline forever. When on, such packets are uploaded too (with the usual qAR,your-call path). Precondition: the radio must actually echo its own transmissions back to the TNC — watch the RX frame counter on the device page while the radio transmits.';

  @override
  String get igateRfDown =>
      'The RF link is down, so the gateway cannot relay anything right now. If “Heard on RF” stays 0, no packets are arriving at all — check the TNC/audio/K10/waypoint status on the device page (serial baud, device powered on) before suspecting the gateway.';

  @override
  String get igateIsDown =>
      'APRS-IS is not connected, so the gateway has nowhere to relay to. The counters will only start moving once it is up (see the link status card).';

  @override
  String get igateNoRfTraffic =>
      'No packets heard on RF at all: the gateway is fully armed but has nothing to relay. This is not a gateway problem — nothing is reaching the app. Check upstream: radio volume and squelch, antenna, whether anyone is actually transmitting, and the log page for any RF traffic at all.';

  @override
  String get igateAllRejected =>
      'RF packets are arriving but all of them were rejected by loop protection: they carry TCPIP*/TCPXX* or a q-construct, meaning they came from the internet, and sending them back would multiply the same packet forever. This is the gateway **working correctly**, not a fault.';

  @override
  String grpSysJoined(String call) {
    return '$call joined the group';
  }

  @override
  String grpSysLeft(String call) {
    return '$call left the group';
  }

  @override
  String grpSysJoinReq(String call) {
    return '$call asked to join';
  }

  @override
  String grpSysDeclined(String call) {
    return '$call declined the invite';
  }

  @override
  String get grpInviteTitle => 'Group invite';

  @override
  String grpInviteBody(String from, String name) {
    return '$from invited you to “$name”';
  }

  @override
  String get grpNameInvalid =>
      'Group name cannot be empty or contain a colon or newline';

  @override
  String grpNameTooLong(int max) {
    return 'Group name is limited to $max characters (longer makes the invite exceed the APRS message limit)';
  }

  @override
  String grpInviteSent(int n) {
    return 'Invite sent to $n member(s)';
  }

  @override
  String get grpSelfPending => 'Waiting for the owner';

  @override
  String get deviceOverviewTitle => 'Devices';

  @override
  String get deviceOverviewSubtitle => 'Data source, link status and self-test';

  @override
  String get deviceCurrentLink => 'Current link';

  @override
  String get deviceCurrentLinkDesc =>
      'Read-only summary — edit parameters in the sub-pages';

  @override
  String get deviceEntries => 'Devices & parameters';

  @override
  String get deviceEntriesDesc =>
      'One sub-page per link, each with its own settings';

  @override
  String get tncDeviceTitle => 'TNC device & parameters';

  @override
  String get tncDeviceDesc =>
      'Bluetooth/serial binding, init string, KISS parameters and TX self-test';

  @override
  String get deviceLogTitle => 'Link log';

  @override
  String get deviceLogDesc =>
      'Shows the log of the current source (TNC / audio switches automatically)';

  @override
  String get tncInitTitle => 'TNC init string';

  @override
  String get tncInitSubtitle =>
      'Sent line by line after connecting (same as APRSdroid kiss.init)';

  @override
  String get tncInitTip =>
      'If the TNC receives but will not transmit, try here first: many Bluetooth/serial TNC modules boot into command mode and need KISS ON / RESTART before they will forward in KISS. One command per line (CRLF is appended automatically).';

  @override
  String get tncInitDelay => 'Delay per line (ms)';

  @override
  String get tncInitDelayTip =>
      'Wait between lines. Modules need time to process commands; too short drops them';

  @override
  String get tncInitSendAction => 'Send init string now';

  @override
  String tncInitSent(int n) {
    return 'Sent $n init line(s)';
  }

  @override
  String get tncInitEmpty => 'No init string configured';

  @override
  String get tncPushParams => 'Push KISS parameters on connect';

  @override
  String get tncPushParamsTip =>
      'Off by default (same as APRSdroid). When on, the values above are pushed to the TNC on connect, overriding its own configuration — inappropriate values can make it back off forever without transmitting, so enable only if you want centralised control.';

  @override
  String get tncTxTestTitle => 'TX self-test';

  @override
  String get tncTxTestSubtitle =>
      'Writes one test frame to the TNC to tell link problems from TNC problems';

  @override
  String get tncTxTestHint =>
      'It sends a status frame (no coordinates), so it will not move your station on aprs.fi. If it reports \"written\" but nothing is transmitted, the problem is on the TNC side: try the init string (KISS ON / RESTART) first, then check TxDelay and channel occupancy.';

  @override
  String get tncTxTestAction => 'Write test frame';

  @override
  String get tncTxTestOkPrefix => 'Written';

  @override
  String tncTxTestOk(String n) {
    return 'Written to the TNC ($n frames total). If the radio still does not transmit, the issue is on the TNC side: try the init string or check TxDelay.';
  }

  @override
  String tncTxTestFail(String err) {
    return 'Not written: $err';
  }

  @override
  String get tncNeedConnected => 'Connect the TNC first';

  @override
  String msgLenCounter(int chars, int bytes) {
    return '$chars/67 chars · $bytes/512 bytes total';
  }

  @override
  String msgOverSpecAsk(int chars) {
    return 'This message is $chars characters, over the APRS spec limit of 67. Most clients will still show it, but some clients/gateways truncate or reject it, so the other station may not be able to parse it. Send anyway?';
  }

  @override
  String msgOverServerLimit(int bytes, int over) {
    return 'The packet is $bytes bytes, over the 512-byte APRS-IS line limit. The server may drop it entirely (not even the header arrives). Please shorten by about $over bytes.';
  }

  @override
  String get msgSendAnyway => 'Send anyway';

  @override
  String get msgSpecLimitHint =>
      'The APRS spec recommends keeping a message under 67 characters: longer text may be truncated or fail to parse in some clients.';

  @override
  String get msgBlockedTooLong =>
      'Send blocked: packet exceeds the APRS-IS limit';

  @override
  String get beaconRfBeaconOff => 'RF beacon is off';

  @override
  String get beaconRfEnableHint =>
      'Automatic transmission on an RF source requires the “RF beacon” switch. Until then no position is transmitted automatically (and the countdown does not run).';

  @override
  String get beaconRfEnableAction => 'Enable RF beacon';

  @override
  String get beaconRfEnabled => 'RF beacon enabled — will transmit on schedule';

  @override
  String get beaconRfEnableWarn =>
      'Transmission uses your callsign — operate within your licence';

  @override
  String get diagTitle => 'Link self-test';

  @override
  String get diagSubtitle =>
      'Checks protocol, permissions and devices layer by layer';

  @override
  String get diagRun => 'Run self-test';

  @override
  String get diagRunning => 'Testing…';

  @override
  String diagPassed(int n) {
    return '$n passed';
  }

  @override
  String diagFailed(int n) {
    return '$n failed';
  }

  @override
  String get diagHint =>
      'Protocol loops run without a radio: rule out software first, then check devices and wiring';

  @override
  String get diagTncSection => 'TNC (KISS / AX.25)';

  @override
  String get diagAudioSection => 'Audio (AFSK 1200)';

  @override
  String get diagKissEscape => 'KISS escaping';

  @override
  String get diagKissEscapeFail =>
      'KISS unescaping failed (software issue — changing hardware will not help)';

  @override
  String get diagAx25 => 'AX.25 framing';

  @override
  String get diagAx25Fail => 'AX.25 encoding failed (malformed packet)';

  @override
  String diagAx25Mismatch(String got) {
    return 'AX.25 round-trip mismatch, decoded: $got';
  }

  @override
  String get diagFcs => 'FCS check';

  @override
  String get diagFcsFail =>
      'FCS check is wrong (a one-byte change must be rejected)';

  @override
  String get diagTncLoopback => 'TNC protocol loop';

  @override
  String diagTncLoopbackOk(int len) {
    return 'KISS/AX.25 round-trip identical ($len bytes)';
  }

  @override
  String get diagAfskLoopback => 'AFSK modem loop';

  @override
  String diagAfskLoopbackOk(int samples, int rate) {
    return 'Modulate → demodulate identical ($samples samples @${rate}Hz)';
  }

  @override
  String diagAfskLoopbackFail(int n) {
    return 'Decoded $n frame(s) — expected 1';
  }

  @override
  String get diagAfskLevelFail =>
      'Waveform level too low (output is nearly silent)';

  @override
  String get diagPlatform => 'Platform support';

  @override
  String diagPlatformOk(String name) {
    return 'Available · backend $name';
  }

  @override
  String get diagTncPlatformNo =>
      'TNC links are not supported on this platform';

  @override
  String get diagAudioPlatformWarn =>
      'No real-time audio — WAV file mode is still available';

  @override
  String get diagNoRealtime => 'not real-time';

  @override
  String get diagPermission => 'Mic permission';

  @override
  String get diagPermissionOk => 'Granted';

  @override
  String get diagSkipped => 'Skipped (unsupported platform)';

  @override
  String get diagCapture => 'Audio capture';

  @override
  String diagCaptureOk(int bytes, int rate) {
    return 'Received $bytes bytes @${rate}Hz';
  }

  @override
  String get diagCaptureNoData =>
      'No audio data received — check the input device and permissions';

  @override
  String diagCaptureFailed(String err) {
    return 'Could not start capture: $err';
  }

  @override
  String get diagSpeaker => 'Speaker output';

  @override
  String get diagSpeakerOk => 'Test tone played';

  @override
  String diagSpeakerFail(String err) {
    return 'Playback failed: $err';
  }

  @override
  String get diagFileIo => 'WAV file I/O';

  @override
  String diagFileIoOk(int rate) {
    return 'Write → read → decode identical @${rate}Hz';
  }

  @override
  String diagFileWriteFail(String err) {
    return 'File write failed: $err';
  }

  @override
  String get diagFileReadFail => 'File read failed';

  @override
  String get diagFileDecodeFail =>
      'No packet decoded from the file (maybe not an AFSK 1200 recording)';

  @override
  String get connAudioSourceHint =>
      'Audio mode does not use the server, filters or KISS settings';

  @override
  String get testTxTitle => 'Test transmit';

  @override
  String get testTxDesc =>
      'Sends a status packet to prove the link really reaches the air';

  @override
  String get testTxAction => 'Transmit test frame';

  @override
  String get testTxSent => 'Test frame handed to the link';

  @override
  String testTxFail(String err) {
    return 'Test frame failed: $err';
  }

  @override
  String get testTxNeedsConnect => 'Connect the link first';

  @override
  String get testTxHint =>
      'This **really transmits** (a status packet, no coordinates). Make sure you are operating within your licence and callsign';

  @override
  String get audioStatsTitle => 'Audio statistics';

  @override
  String audioStatRx(int n) {
    return '$n frames received';
  }

  @override
  String audioStatTx(int n) {
    return '$n frames sent';
  }

  @override
  String audioStatDrop(int n) {
    return '$n bytes dropped while transmitting';
  }

  @override
  String get audioRestart => 'Restart audio link';

  @override
  String get audioTxDisabled => '\"Allow transmit\" is off — receiving only';

  @override
  String get audioLoopbackHint =>
      'The self-test really does a modulate→demodulate round trip; on Android the microphone is paused while transmitting (half duplex)';

  @override
  String get notifAudioConnected => 'Audio link online';

  @override
  String get notifAudioDisconnected => 'Audio link disconnected';

  @override
  String connConnectingAudio(String name) {
    return 'Opening audio ($name)…';
  }

  @override
  String connAudioConnected(String rate) {
    return 'Audio link online · $rate';
  }

  @override
  String connRetryAudio(int seconds) {
    return 'Could not open audio · retrying in ${seconds}s…';
  }

  @override
  String connRetryAudioDetail(String detail, int seconds) {
    return 'Audio failed ($detail) · retrying in ${seconds}s…';
  }

  @override
  String connAudioLinkLost(int seconds) {
    return 'Audio link lost · reconnecting in ${seconds}s…';
  }

  @override
  String connAudioPositionSent(String call) {
    return 'Sent over audio · position transmitted ($call)';
  }

  @override
  String get dataSourceAudio => 'Audio (soundcard)';

  @override
  String get dataSourceAudioDesc =>
      'AFSK 1200 to/from a radio via mic/speaker or a soundcard cable';

  @override
  String get audioSettings => 'Audio (soundcard TNC)';

  @override
  String get audioSettingsSubtitle =>
      'Send and receive AFSK 1200 packets with your soundcard';

  @override
  String get audioBackend => 'Audio backend';

  @override
  String get audioBackendMode => 'Audio engine';

  @override
  String get audioBackendAuto => 'Auto (prefer WASAPI)';

  @override
  String get audioBackendWasapi => 'WASAPI';

  @override
  String get audioBackendWinmm => 'winmm (compatibility)';

  @override
  String get audioBackendTip =>
      'WASAPI converts device formats and supports system loopback; winmm is only a compatibility fallback.';

  @override
  String get audioLoopback => 'Capture system playback (loopback)';

  @override
  String get audioLoopbackTip =>
      'Records what the computer is playing without a virtual cable; turn off when capturing a USB radio or sound card input.';

  @override
  String get audioLoopbackDeviceHint =>
      'The list below shows playback devices (system loopback)';

  @override
  String get audioBackendChanged => 'Audio engine changed; reconnect to apply';

  @override
  String get audioWasapiFallback => 'WASAPI unavailable; fell back to winmm';

  @override
  String get audioUnsupported =>
      'Real-time audio is not supported on this platform (WAV file mode is available)';

  @override
  String get audioNeedPermission =>
      'Microphone permission (RECORD_AUDIO) is required — grant it and try again';

  @override
  String get audioCaptureTitle => 'Audio capture';

  @override
  String get audioCaptureDesc => 'Demodulate AFSK 1200 from the mic/line input';

  @override
  String get audioCaptureStart => 'Start capture';

  @override
  String get audioCaptureStop => 'Stop capture';

  @override
  String get audioSampleRate => 'Sample rate';

  @override
  String get audioSampleRateTip =>
      '22050 Hz is the usual soundcard-TNC rate; use 44100/48000 if unsupported. Changing it restarts capture';

  @override
  String get audioLevel => 'Input level';

  @override
  String get audioLevelTip =>
      'The meter rises with a signal; \"Demod locked\" lights up when AFSK is detected';

  @override
  String get audioSynced => 'Demod locked';

  @override
  String get audioUnlocked => 'Not locked';

  @override
  String audioBadFrames(int n) {
    return '$n aborted decodes (noise / out of sync)';
  }

  @override
  String get audioBaud => 'Bit rate';

  @override
  String get audioTones => 'Tones (mark/space)';

  @override
  String get audioTxTitle => 'Audio transmit';

  @override
  String get audioTxDesc => 'Listens before transmitting to avoid collisions';

  @override
  String get audioTxEnabled => 'Allow transmit';

  @override
  String get audioTxEnabledTip =>
      'When off, receive only — handy if you just want to monitor beacons';

  @override
  String get audioTxDelayTip =>
      'Preamble length: lets the far-end demod lock and the radio key up';

  @override
  String get audioToneMark => 'Mark tone (Hz)';

  @override
  String get audioToneSpace => 'Space tone (Hz)';

  @override
  String get audioMarkTip =>
      'Bell 202 specifies mark 1200 Hz / space 2200 Hz; the tolerance is only a few Hz';

  @override
  String get audioSpaceTip =>
      'Space tone. Together with mark it sets the FSK shift (1000 Hz nominal)';

  @override
  String get audioBaudTip =>
      'APRS on VHF is always 1200 bd (Bell 202); 300 bd is for HF';

  @override
  String get audioTxDelayLabel => 'Tx preamble (ms)';

  @override
  String get audioTnc2Tip =>
      'Format SRC>DEST,PATH:info, e.g. BG7LZQ-9>APALOC:>TEST';

  @override
  String get audioCsmaWait => 'Wait for a clear channel (ms)';

  @override
  String get audioCsmaWaitTip =>
      'How long to wait when the channel is busy; 0 = transmit immediately';

  @override
  String get audioStopTx => 'Stop transmit';

  @override
  String get audioWavTitle => 'WAV file mode';

  @override
  String get audioWavDesc =>
      'Decode a recording offline, or export a packet as audio';

  @override
  String get audioWavPath => 'File path';

  @override
  String get audioWavDecodeAction => 'Decode this WAV';

  @override
  String get audioWavExportAction => 'Export this packet';

  @override
  String get audioWavTnC2 => 'Packet to export (TNC2)';

  @override
  String get audioWavNone =>
      'No packets decoded (maybe not an AFSK 1200 recording)';

  @override
  String audioWavFound(int n) {
    return 'Decoded $n packet(s)';
  }

  @override
  String audioWavWritten(String path) {
    return 'Written to $path';
  }

  @override
  String audioWavFailed(String err) {
    return 'File I/O failed: $err';
  }

  @override
  String connTncConnected(String arg) {
    return 'TNC connected · $arg';
  }

  @override
  String connTncPositionSent(String arg) {
    return 'TNC connected · position sent ($arg)';
  }

  @override
  String connRetryTnc(int n) {
    return 'TNC connection failed · retrying in ${n}s…';
  }

  @override
  String connRetryTncDetail(String e, int n) {
    return 'TNC connection failed ($e) · retrying in ${n}s…';
  }

  @override
  String connTncLinkLost(int n) {
    return 'TNC link lost · reconnecting in ${n}s…';
  }

  @override
  String get tncErrNoDevice => 'no TNC device bound';

  @override
  String get tncErrUnsupported => 'unsupported on this platform';

  @override
  String get tncErrNotConnected => 'link not connected';

  @override
  String get tncErrOpenRead => 'cannot open device for reading';

  @override
  String get tncErrOpenWrite =>
      'cannot open device for writing — Windows COM ports are exclusive; check for another app holding it';

  @override
  String get tncErrBadFormat => 'malformed packet';

  @override
  String get tncErrFrameTooLong => 'frame exceeds the size limit';

  @override
  String get tncErrTimeout => 'timed out';

  @override
  String get translateMyLang => 'My language';

  @override
  String get translateMyLangHint =>
      'Messages from the other side are translated into this';

  @override
  String get translatePeerLang => 'The other party\'s language';

  @override
  String get translatePeerUnknownHint =>
      'Detected automatically from their messages';

  @override
  String get translateLearned => 'Auto-detected';

  @override
  String get translatePeerUnknown =>
      'The other party\'s language is still unknown — set it in translation settings, or it will be detected after a few of their messages';

  @override
  String get translateSideIncoming => 'received';

  @override
  String get translateSideOutgoing => 'sent';

  @override
  String get translateToMeTag => 'for me';

  @override
  String get translateToPeerTag => 'what they read';

  @override
  String get translateContrast => 'Show original and translation together';

  @override
  String get translateContrastTip =>
      'When off only the translation shows (long-press still reveals the original)';

  @override
  String get translateProviderFree => 'Free (no key needed)';

  @override
  String get translateProviderFreeDesc =>
      'Works out of the box · uses a public endpoint that may be rate-limited or unstable';

  @override
  String translateFreeFailed(String e) {
    return 'The free endpoint is unavailable ($e) · switch to Google / Baidu / a custom endpoint in settings';
  }

  @override
  String get translateProviderAuto => 'Automatic (recommended)';

  @override
  String get translateProviderAutoDesc =>
      'Tries several keyless endpoints in turn and keeps the first real translation';

  @override
  String get translateProviderGooglePublic =>
      'Google public endpoint (keyless)';

  @override
  String get translateProviderGooglePublicDesc =>
      'Good quality, but may be rate-limited (observed 429)';

  @override
  String get translateProviderMyMemory => 'MyMemory (keyless)';

  @override
  String get translateProviderMyMemoryDesc =>
      'Official free API, but it is a translation memory: returns the source text when it has no match';

  @override
  String get translateProviderLibre => 'LibreTranslate (self-hostable)';

  @override
  String get translateProviderLibreDesc =>
      'Open source and most reliable self-hosted; public instances now need a key and often lack Chinese';

  @override
  String get translateLibreUrl => 'Instance URL';

  @override
  String get translateLibreKey =>
      'Instance API key (needed for public instances; leave empty when self-hosted)';

  @override
  String get translateUsedProvider => 'Actually used';

  @override
  String get translateUntranslated =>
      'The endpoint did not actually translate (it returned the source text) — tried the next one';

  @override
  String translateAutoAllFailed(String e) {
    return 'All keyless endpoints failed ($e) · switch to a Google/Baidu key or your own instance in settings';
  }

  @override
  String get translateLangUnsupported =>
      'This provider cannot translate into that language · try “Automatic” or another provider';

  @override
  String get translateLangScopeNote =>
      'Providers differ in language coverage (e.g. Baidu standard supports Indonesian “id”, but not every direction) — when unsupported, the app suggests Automatic or another provider';

  @override
  String get langNameZh => 'Chinese (Simplified)';

  @override
  String get langNameZhTw => 'Chinese (Traditional)';

  @override
  String get langNameEn => 'English';

  @override
  String get langNameJa => 'Japanese';

  @override
  String get langNameKo => 'Korean';

  @override
  String get langNameEs => 'Spanish';

  @override
  String get langNameFr => 'French';

  @override
  String get langNameDe => 'German';

  @override
  String get langNameRu => 'Russian';

  @override
  String get langNamePt => 'Portuguese';

  @override
  String get langNameIt => 'Italian';

  @override
  String get langNameId => 'Indonesian';

  @override
  String get langNameTh => 'Thai';

  @override
  String get langNameVi => 'Vietnamese';

  @override
  String get langNameAr => 'Arabic';

  @override
  String get translateOutgoing =>
      'Translate into their language before sending';

  @override
  String get translateOutgoingTip =>
      'With this on, sending first translates the text into their language — make sure they can read it';

  @override
  String get translateInput => 'Translate the input';

  @override
  String translateOutPreview(String text) {
    return 'Will send: $text';
  }

  @override
  String translateOutPreviewHint(String lang) {
    return 'Translated into $lang · tap send to transmit this';
  }

  @override
  String get translateOutCancel => 'Cancel translation';

  @override
  String get translateOutNeedPeer =>
      'Their language is still unknown — set it in the conversation\'s translation settings';

  @override
  String translateSentAs(String text) {
    return 'Sent in their language: $text';
  }

  @override
  String translateTooLongAfter(int n) {
    return 'Translation exceeds the length limit ($n chars) — not sent';
  }

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String dateDividerFull(int y, int m, int d, String w) {
    return '$m/$d/$y $w';
  }

  @override
  String dateWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': 'Mon',
      '2': 'Tue',
      '3': 'Wed',
      '4': 'Thu',
      '5': 'Fri',
      '6': 'Sat',
      '7': 'Sun',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get translate => 'Translate';

  @override
  String get translateText => 'Translate text';

  @override
  String get translateSettings => 'Translation settings';

  @override
  String get translateSettingsSubtitle =>
      'Provider, languages and auto-translate';

  @override
  String get translateProvider => 'Provider';

  @override
  String get translateProviderGoogle => 'Google Translate';

  @override
  String get translateProviderBaidu => 'Baidu Translate';

  @override
  String get translateProviderCustom => 'Custom';

  @override
  String get translateGoogleKey => 'Google API key';

  @override
  String get translateGoogleKeyTip =>
      'API key for Google Cloud Translation v2 — create one in the Google Cloud console';

  @override
  String get translateBaiduAppId => 'Baidu App ID';

  @override
  String get translateBaiduKey => 'Baidu secret key';

  @override
  String get translateBaiduTip =>
      'Apply for general text translation on the Baidu Translate platform; the key stays on this device';

  @override
  String get translateCustomUrl => 'Endpoint URL';

  @override
  String get translateCustomMethod => 'HTTP method';

  @override
  String get translateCustomHeaders => 'Headers (JSON)';

  @override
  String get translateCustomBody => 'Body template';

  @override
  String translateCustomBodyTip(String text, String from, String to) {
    return 'Placeholders: $text, $from, $to. Ignored when the method is GET';
  }

  @override
  String get translateCustomResultPath => 'Result JSON path';

  @override
  String get translateCustomResultPathTip =>
      'Dot-separated path with array indexes, e.g. data.translations.0.translatedText';

  @override
  String get translateTest => 'Test translation';

  @override
  String translateTestOk(String text) {
    return 'Provider works: $text';
  }

  @override
  String get translateNeedConfig => 'Configure the translation provider first';

  @override
  String translateFailed(String e) {
    return 'Translation failed: $e';
  }

  @override
  String get translateTargetLang => 'Translate into';

  @override
  String get translateSourceLang => 'Source language';

  @override
  String get translateAuto => 'Auto-translate incoming messages';

  @override
  String get translateAutoTip =>
      'Applies to this conversation only; translates received messages only';

  @override
  String get translateShowOriginal => 'Show original';

  @override
  String get translateShowTranslation => 'Show translation';

  @override
  String get translateRetry => 'Translate again';

  @override
  String get translateTranslating => 'Translating…';

  @override
  String get translateCopyOriginal => 'Copy original';

  @override
  String get translateCopyResult => 'Copy translation';

  @override
  String get translateLangAuto => 'Auto detect';

  @override
  String get translateSameLang =>
      'Translation is identical to the original · may need no translation, or the provider failed to translate';

  @override
  String get translateNotNeeded =>
      'Nothing to translate here (numbers / symbols / callsigns)';

  @override
  String translateBubbleCount(int n) {
    return '$n translated';
  }

  @override
  String get translatePrivacyNote =>
      'Translation sends message text to the third-party provider you choose; assess privacy accordingly';

  @override
  String get notifTncConnected => 'TNC connected';

  @override
  String get notifTncDisconnected => 'TNC disconnected';

  @override
  String get dataSourceTitle => 'Data source';

  @override
  String get dataSourceSubtitle => 'Where packets come from';

  @override
  String get dataSourceAprsIs => 'APRS-IS';

  @override
  String get dataSourceAprsIsDesc => 'Global APRS network over the internet';

  @override
  String get dataSourceTnc => 'TNC';

  @override
  String get dataSourceTncDesc =>
      'Send and receive on air through a Bluetooth or serial TNC';

  @override
  String get dataSourceSwitchHint =>
      'Switching the data source disconnects the current link';

  @override
  String get honorResetRow => 'Clear read honors';

  @override
  String get honorResetTitle => 'Clear read honors?';

  @override
  String get honorResetConfirm =>
      'This clears the “read” record so every honor you already own shows again on the next launch.';

  @override
  String get honorResetButton => 'Clear';

  @override
  String get honorResetDone => 'Read honors cleared';

  @override
  String get heatLevel => 'Heatmap level';

  @override
  String get heatLevelLow => 'Light';

  @override
  String get heatLevelMid => 'Medium';

  @override
  String get heatLevelHigh => 'Strong';

  @override
  String get mapLabelsAlways => 'Always show map labels';

  @override
  String get mapRecent => 'Show recent';

  @override
  String get mapLabelsAlwaysDesc =>
      'Show every station callsign label on the map regardless of station count or zoom.';

  @override
  String get startFromFavorites => 'Start from a favourite station';

  @override
  String get boxConnectAction => 'Connect box';

  @override
  String get boxLinkUnsupported =>
      'The box link is not supported on this platform (needs Bluetooth or USB serial)';

  @override
  String get boxNoDevicePaired =>
      'No device found - pair the box in system Bluetooth settings first, or plug in a USB serial cable (OTG)';

  @override
  String get dataNoticeTitle => 'Data & Network Notice';

  @override
  String get dataNoticeBody =>
      'Connecting to a third-party APRS server is your own choice. This software does not provide, operate, or recommend any server address.\n\nOnce connected, your callsign, position, messages and other content travel through that server and the APRS-IS network, and may be received, stored, or publicly archived by others. APRS is plain text: never send state secrets, trade secrets, personal data, or sensitive location information.\n\nYou must confirm that the server you connect to and your use of it are lawful, and you bear the responsibility arising from cross-border data transfer, personal-data processing, and radio regulation. We operate no server and have no affiliation, agency, or cooperation with any third-party server.\n\nBy tapping \"Agree and connect\" you confirm that you have read, understood, and accepted the above (see clauses 2.4, 2.5 and 4.8 of the Terms of Use).';

  @override
  String get dataNoticeAccept => 'Agree and connect';

  @override
  String get dataNoticeDecline => 'Not now';

  @override
  String get blTitle => 'This device has been blocked';

  @override
  String get agentAuthTitle => 'The Agent needs authorization';

  @override
  String get agentAuthBody =>
      'The Agent is not open to ordinary users. Download and fill in the letter of commitment, then email it to the address below. Once approved, your call sign is added to the authorization list, which the app pulls from the official site.';

  @override
  String get agentAuthCallLabel => 'This device call sign';

  @override
  String get agentAuthStep1Title => 'Download the letter';

  @override
  String get agentAuthStep1Desc =>
      'Tap \"Download the letter\" below to open the official letter in your browser.';

  @override
  String get agentAuthStep2Title => 'Fill in and send';

  @override
  String get agentAuthStep2Desc =>
      'After filling it in truthfully, email it to:';

  @override
  String get agentAuthStep3Title => 'Wait for review, then check again';

  @override
  String get agentAuthStep3Desc =>
      'Once approved, tap \"Check again\" to enable it. The list uses the same architecture as the blocklist and is pulled from the official site.';

  @override
  String get agentAuthDownload => 'Download the letter';

  @override
  String get agentAuthEmail => 'Send by email';

  @override
  String get agentAuthMailTo => 'Apply to:';

  @override
  String get agentAuthMailSubject => 'Agent authorization request';

  @override
  String get agentAuthMailBody =>
      'Hello, I would like to use the APRSLocus Agent feature. I have filled in the letter of commitment truthfully and agree to its terms. My call sign:';

  @override
  String get agentAuthRecheck => 'Check authorization again';

  @override
  String get agentAuthChecking => 'Checking…';

  @override
  String get agentAuthBack => 'Not now';

  @override
  String get agentAuthGranted =>
      'Authorization confirmed - the Agent is now enabled';

  @override
  String get agentAuthStillPending =>
      'No authorization found yet; your request may still be under review';

  @override
  String get agentAuthHint =>
      'The Agent feature requires authorization; this call sign is not on the authorization list.';

  @override
  String get blBody =>
      'Under section 8.2 of the Terms of Use we may restrict, suspend, or terminate use by anyone who violates the agreement. This device (callsign or install ID) is on the restriction list, so the app can no longer be used.';

  @override
  String get blReason => 'Reason';

  @override
  String get blMatched => 'Matched entry';

  @override
  String get blId => 'Install ID';

  @override
  String get blContact =>
      'If you believe this is a mistake, open an Issue in the GitHub repository and include the install ID above - it is the only thing we can match against.';

  @override
  String get blRetry => 'Check again';

  @override
  String get blChecking => 'Checking…';

  @override
  String get donateNotice =>
      'Tips are entirely voluntary: they do not buy any feature, priority support, or service commitment, and are non-refundable. Minors should ask a guardian first.';

  @override
  String get boxDeviceTitle => 'APRSlocusBOX';

  @override
  String get boxDeviceDesc =>
      'The box: connect to change its config, feed it a position, trigger a beacon';

  @override
  String get boxBindTitle => 'Box connection';

  @override
  String get boxModeTip =>
      'Bluetooth only works when the box link mode is bt or both; in wifi mode use a USB serial cable. link and bt apply after rebooting the box.';

  @override
  String get boxBtLinkWarn =>
      'The box is in link = wifi: Bluetooth management will not work. Set it to bt/both and reboot, or use a USB serial cable.';

  @override
  String get boxBaud => 'Serial baud rate (USB / desktop)';

  @override
  String get boxStatTitle => 'Box status';

  @override
  String get boxStatLinkMode => 'Link mode';

  @override
  String get boxStatBeacon => 'Auto beacon';

  @override
  String get boxStatHost => 'APRS-IS server';

  @override
  String get boxStatGps => 'GPS baud';

  @override
  String get boxStatEvents => 'Event counters';

  @override
  String get boxLastEvent => 'Last event';

  @override
  String get boxNoEventYet => 'No events yet';

  @override
  String get boxModeTitle => 'Page mode';

  @override
  String get boxModeHint =>
      'Auto picks the mode from the box config. AI Passport card mode shows the card settings; Generic mode keeps the APRS-IS / beacon / radio settings.';

  @override
  String get boxModeLabel => 'Mode';

  @override
  String get boxModeAuto => 'Auto';

  @override
  String get boxModeCard => 'AI Passport card mode';

  @override
  String get boxModeGeneric => 'Generic mode';

  @override
  String get boxModeCurrent => 'Current mode';

  @override
  String get boxAiDesc =>
      'AI Passport card: your phone feeds it data; the screen shows radar, position and stations.';

  @override
  String get boxAiSettingsTitle => 'AI Passport settings';

  @override
  String get boxAiSettingsHint =>
      'Settings are stored on the card. Tap an item to edit; changes take effect immediately.';

  @override
  String get boxAiName => 'Device name';

  @override
  String get boxAiSsid => 'SSID';

  @override
  String get boxAiBright => 'Screen brightness (20–100)';

  @override
  String get boxAiDim => 'Auto dim (s, 0 = off)';

  @override
  String get boxAiDimPct => 'Dim level (0–40)';

  @override
  String get boxAiSleep => 'Auto sleep (s, 0 = off)';

  @override
  String get boxAiBeep => 'Button beep';

  @override
  String get boxAiBeepVol => 'Beep volume (0–100)';

  @override
  String get boxAiPageNear => 'Show Nearby page';

  @override
  String get boxAiPageEvt => 'Show Events page';

  @override
  String get boxAiBle => 'Bluetooth';

  @override
  String get boxAiRadar => 'Radar range (km, 0 = auto)';

  @override
  String get boxAiRadarTip =>
      '0 auto-fits the farthest station; 1–500 sets a fixed range, and stations beyond it sit on the compass rim.';

  @override
  String get boxAiRadarInvalid =>
      'Enter a whole number from 0 to 500 (0 = auto)';

  @override
  String get boxCfgTitle => 'Box config';

  @override
  String get boxCfgSubtitle =>
      'Key names match the box documentation; tap an item to change it';

  @override
  String get boxCfgRead => 'Read config';

  @override
  String get boxCfgEmpty =>
      'No config read yet — connect first, then tap Read config';

  @override
  String get boxCfgRebootHint =>
      'link and bt are boot settings: reboot the box to apply';

  @override
  String get boxCfgSent => 'Sent to the box';

  @override
  String get boxCfgEditTitle => 'Change setting';

  @override
  String get boxCfgEditHint =>
      'Sends CFG key=value; leave empty to clear the value';

  @override
  String get boxCfgMasked =>
      'Passwords are not echoed: leave empty to keep it, enter a new value to overwrite';

  @override
  String get boxCfgNoChange => 'Not changed (password is not echoed)';

  @override
  String get boxFeedTitle => 'Feed position to the box';

  @override
  String get boxFeedSubtitle =>
      'Use it when the box has no GPS; a fed position stays valid for 60 seconds';

  @override
  String get boxFeedAuto => 'Feed automatically (every 30 s)';

  @override
  String get boxFeedSend => 'Send current position';

  @override
  String get boxFeedStop => 'Stop feeding';

  @override
  String get boxFeedNoFix =>
      'No fix on the phone yet — get a position on the home page first';

  @override
  String get boxActTitle => 'Box actions';

  @override
  String get boxActBeacon => 'Beacon now';

  @override
  String get boxActStatus => 'Status packet';

  @override
  String get boxActNet => 'Reconnect APRS-IS';

  @override
  String get boxActClear => 'Clear stations';

  @override
  String get boxActTest => 'Format self-test';

  @override
  String get boxActReboot => 'Reboot box';

  @override
  String get boxPushTitle => 'Phone status to the box';

  @override
  String get boxPushStatus =>
      'Push live status (heart rate / speed / countdown / mileage / nearby)';

  @override
  String get boxPushHint =>
      'The box PHONE page shows these; it only draws on the box screen, never on air. Separate from feeding a position.';

  @override
  String get boxPassHint =>
      'The box APRS-IS passcode is -1 (**receive-only**): to transmit, change `pass` below to your passcode - note it is the one for the **base callsign** (without the -SSID)';

  @override
  String get boxEvtTitle => 'Box events';

  @override
  String get dataSourcePkwdwpl => 'Waypoints (Kenwood / Yaesu)';

  @override
  String get dataSourcePkwdwplDesc =>
      'Read waypoint sentences from the radio over Bluetooth or serial: Kenwood \$PKWDWPL or Yaesu \$GPWPL (receive-only)';

  @override
  String get dataSourcePkwdwplHint =>
      'Waypoints is a **receive-only** link: it brings in stations but never transmits (use APRS-IS / TNC / audio for transmitting)';

  @override
  String connConnectingPkwdwpl(String arg) {
    return 'Connecting to Waypoints ($arg)…';
  }

  @override
  String connPkwdwplConnected(String arg) {
    return 'Waypoints connected · $arg';
  }

  @override
  String get pkwdwplDeviceTitle => 'Waypoints device';

  @override
  String get pkwdwplDeviceDesc =>
      'Bind the radio port and check waypoint reception';

  @override
  String get k10DeviceTitle => 'Quansheng UV-K10 Pro';

  @override
  String get k10DeviceDesc =>
      'UV-K10 Pro: Bluetooth reception, USB / Bluetooth settings';

  @override
  String get k10WaitingDesc => 'Enabled · waiting for the radio';

  @override
  String get k10Unsupported =>
      'K10 Pro supports Android Bluetooth and USB settings on Android, Linux and Windows';

  @override
  String get k10BindTitle => 'Radio connection';

  @override
  String get k10BindSubtitle =>
      'Turn on APRS and Bluetooth in the radio menu, then scan and pick the device';

  @override
  String get k10Hint =>
      'Once connected, APRS stations heard by the radio appear on the map automatically. If nothing arrives, check that the current channel carries APRS traffic and inspect the raw frames in the log below.';

  @override
  String get k10StatTitle => 'Reception stats';

  @override
  String get k10Frames => 'Frames received';

  @override
  String get k10LastRx => 'Last received';

  @override
  String get k10RxBytes => 'Bytes received';

  @override
  String get k10LastFrame => 'Last frame';

  @override
  String get k10NoFrame => 'No APRS frames yet';

  @override
  String get k10LogEmpty => 'No K10 log yet';

  @override
  String get k10AprsSettings => 'Radio APRS settings';

  @override
  String get k10AprsModeHint =>
      'Once connected, tap “Read from radio” to load the current APRS settings.';

  @override
  String get k10AprsConnect => 'Connect the radio on the device page first.';

  @override
  String get k10AprsRead => 'Read from radio';

  @override
  String get k10AprsWrite => 'Save to radio';

  @override
  String get k10AprsWorking => 'The previous radio operation is still running.';

  @override
  String get k10AprsCommError =>
      'The radio did not return a valid response. Check the connection and read again.';

  @override
  String get k10AprsUnsupportedFirmware =>
      'This radio firmware or settings version is unsupported.';

  @override
  String get k10AprsReadOnlyFirmware =>
      'Reading APRS settings is available for this firmware.';

  @override
  String get k10AprsProtected =>
      'The radio requires a programming password. Use software that supports password authentication.';

  @override
  String get k10AprsEmpty =>
      'The radio returned an empty APRS configuration. Confirm that you are connected to the intended radio, then read again.';

  @override
  String get k10AprsConflict =>
      'The radio or its settings changed. Read again before editing.';

  @override
  String get k10AprsUncertain =>
      'Some changes may have been saved. Read the radio again to check.';

  @override
  String k10AprsInvalid(String field) {
    return 'Check the value for $field.';
  }

  @override
  String get k10AprsSaved =>
      'Saved and verified. Press EXIT on the radio to return to the home screen and apply the settings.';

  @override
  String get k10AprsWriteAndReboot => 'Save and restart';

  @override
  String get k10AprsRebootHint =>
      'After verifying the saved settings, the app requests a radio restart and disconnects the current link. If you use phone position, sync your location again after reconnecting.';

  @override
  String get k10AprsRebootSent =>
      'Saved settings verified. Restart command sent. Wait for the radio to return to its home screen.';

  @override
  String get k10AprsRebootUnconfirmed =>
      'Settings saved. Delivery of the restart command could not be confirmed. Restart the radio manually to apply the settings.';

  @override
  String get k10UsbHint =>
      'Connect a USB data cable and open USB programming on the radio. USB reads and writes settings. Live APRS reception uses Bluetooth.';

  @override
  String get k10HistoryTitle => 'Radio APRS history';

  @override
  String get k10HistoryInbox => 'Inbox';

  @override
  String get k10HistoryOutbox => 'Outbox';

  @override
  String get k10HistoryReports => 'Beacons and reports';

  @override
  String get k10HistoryAuto => 'Backfill on connect';

  @override
  String get k10HistoryAutoPaused =>
      'Automatic history retrieval was paused after a Bluetooth read failed. A successful manual read resumes it.';

  @override
  String get k10HistoryMinutes => 'Last 15 min';

  @override
  String k10HistoryHours(int hours) {
    return 'Last $hours h';
  }

  @override
  String get k10HistoryEmpty => 'No local records yet.';

  @override
  String get k10HistoryNoTime => 'Radio time unknown';

  @override
  String get k10HistoryLocal =>
      'Read the selected category manually. Records are stored on this device.';

  @override
  String get k10HistoryFirmware =>
      'Radio history supports Chinese 8.01 firmware starting at 8.01.49 and English 8.02 firmware.';

  @override
  String get k10HistoryFailed =>
      'Could not read or save history. Check the radio\'s programming mode and try again.';

  @override
  String get k10ChannelAprs => 'APRS settings for a memory channel';

  @override
  String get k10ChannelNumber => 'Memory channel number (1–999)';

  @override
  String get k10ChannelRx => 'Receive APRS on this channel';

  @override
  String get k10ChannelPtt => 'PTT beacon (BOT press / EOT release)';

  @override
  String get k10ChannelTxPreset => 'APRS transmit channel';

  @override
  String k10ChannelCorresponding(String channel) {
    return 'Corresponding channel $channel';
  }

  @override
  String get k10ChannelCurrent => 'Current channel';

  @override
  String get k10AprsFinishDraft =>
      'Edit one group at a time. Save the current changes or restore their original values.';

  @override
  String get k10ChannelEmpty =>
      'This memory channel is empty. Enter the number of a programmed channel on the radio.';

  @override
  String get k10UsbLineCodingFailed =>
      'Could not configure the K10 Pro USB serial port. Put the radio in USB programming mode and reconnect.';

  @override
  String get k10AprsBeacon => 'Beacon settings';

  @override
  String get k10AprsFormat => 'Beacon format';

  @override
  String get k10AprsSource => 'Beacon position source';

  @override
  String get k10AprsNormalFormat => 'Standard APRS';

  @override
  String get k10AprsRadioGps => 'Radio GPS';

  @override
  String get k10AprsFixed => 'Fixed beacon position';

  @override
  String get k10AprsPositionFieldsHint =>
      'These coordinates and altitude are the radio’s saved fixed-beacon settings, not live radio GPS readings. Selecting radio GPS or phone position does not update these fields. Blank means the fixed field is unset or invalid.';

  @override
  String get k10AprsAppPosition => 'Current valid APP position';

  @override
  String get k10AprsFillFixedPosition => 'Fill fixed beacon from APP position';

  @override
  String get k10AprsFillFixedHint =>
      'Fills the draft only: no source change, transmission or saving. For a fixed beacon, select Fixed beacon position and save. For phone position, select that source, save, then sync.';

  @override
  String get k10AprsPhone => 'Phone position';

  @override
  String get k10AprsPhoneHint =>
      'Save the phone position source first, then sync the current APRSLocus position. Sync again after the radio restarts.';

  @override
  String get k10AprsSyncPosition => 'Sync current position';

  @override
  String get k10AprsPositionSynced => 'Current position synced to the radio.';

  @override
  String get k10AprsNoFix => 'APRSLocus has no valid position yet.';

  @override
  String get k10AprsGap => 'Minimum beacon gap';

  @override
  String get k10AprsInterval => 'Periodic beacon interval';

  @override
  String get k10AprsIntervalHint => '0–7200 s, 0 turns off periodic beacons';

  @override
  String get k10AprsSymbol => 'Radio symbol index';

  @override
  String get k10AprsSidetone => 'Packet sidetone';

  @override
  String get k10AprsDestinationSsid => 'Destination SSID';

  @override
  String get k10AprsComment => 'Beacon comment';

  @override
  String get k10AprsMessageId => 'Message IDs';

  @override
  String get k10AprsAutoReply => 'Automatic reply';

  @override
  String get k10AprsReplyDelay => 'Auto-reply delay';

  @override
  String get k10AprsReplyText => 'Auto-reply text';

  @override
  String get k10AprsFilter => 'Radio receive filter';

  @override
  String get k10AprsPresets => 'APRS presets and TX settings';

  @override
  String get k10AprsPreset => 'Preset frequency';

  @override
  String get k10AprsBandwidth => 'Preset bandwidth';

  @override
  String get k10AprsPower => 'Preset power';

  @override
  String get k10AprsLow => 'Low';

  @override
  String get k10AprsHigh => 'High';

  @override
  String get k10AprsPreamble => 'TX preamble';

  @override
  String get k10AprsTone => 'TX tone type';

  @override
  String get k10AprsToneValue => 'TX tone value';

  @override
  String get k10AprsOff => 'Off';

  @override
  String get k10AprsItem => 'Item';

  @override
  String get k10TxTitle => 'Bluetooth APRS transmission';

  @override
  String get k10TxAuto => 'Transmit beacons automatically';

  @override
  String get k10TxHint =>
      'Beacons use the phone’s current position. Automatic transmission follows the app’s reporting interval, with a 30-second minimum, and turns off when Bluetooth disconnects. Check the radio’s transmit frequency first.';

  @override
  String get k10TxNativeTimer =>
      'Set the radio’s own beacon interval to 0 and save before enabling automatic transmission from the phone, to avoid duplicate beacons.';

  @override
  String get k10TxInvalid =>
      'Check the callsign, position, or packet length. Messages must use at most 67 printable ASCII characters, without an opening brace.';

  @override
  String get k10TxAccepted =>
      'The radio accepted the request. Reception over the air is not confirmed.';

  @override
  String get k10TxRejected =>
      'The radio rejected transmission. Check its transmit channel, battery and settings.';

  @override
  String get k10TxUncertain =>
      'The radio did not confirm this transmission. Check the recipient’s ACK for message delivery.';

  @override
  String get k10TxCancelled => 'Transmission cancelled.';

  @override
  String get pkwdwplBindTitle => 'Device binding and status';

  @override
  String get pkwdwplBindSubtitle =>
      'Pick the serial or Bluetooth port that outputs waypoint sentences (\$PKWDWPL / \$GPWPL)';

  @override
  String get pkwdwplRxOnly => 'Receive-only';

  @override
  String get pkwdwplReadOnly => 'Receive-only · this device transmits nothing';

  @override
  String get deviceConflictTitle => 'Two links are bound to the same device';

  @override
  String get deviceConflictDesc =>
      'When TNC and Waypoints point at the same device, the received data is split between them — the symptom is \"transmits fine but receives nothing\". Give one of them a different device. TNC takes priority: Waypoints will refuse to connect.';

  @override
  String get deviceInUseByTnc => 'In use by TNC — cannot bind again';

  @override
  String get deviceInUseByPkwdwpl => 'In use by Waypoints — cannot bind again';

  @override
  String rxOnlyBanner(String arg) {
    return '$arg connected · receive-only (the transmit source is offline)';
  }

  @override
  String get pkwdwplTip =>
      'Set the PC / GPS port output format on the radio to \"\$PKWDWPL\" (Kenwood) or \"\$GPWPL\" (Yaesu, usually 4800 8N1). This link is read-only and transmits nothing.';

  @override
  String get pkwdwplStrictChecksum => 'Strict checksum (drop mismatches)';

  @override
  String get pkwdwplStrictChecksumTip =>
      'Off by default: a mismatch is flagged and logged instead of dropped, because on a local cable it usually means the firmware format differs from the manual. Dropping every sentence would leave the screen empty and make diagnosis much harder.';

  @override
  String get pkwdwplErrReadOnly => 'receive-only link cannot transmit';

  @override
  String get pkwdwplStatTitle => 'Waypoint reception';

  @override
  String pkwdwplStats(String rx) {
    return '$rx waypoints received';
  }

  @override
  String get pkwdwplStatRejected => 'Dropped or invalid sentences';

  @override
  String get pkwdwplStatMismatch => 'Checksum mismatches';

  @override
  String get pkwdwplStatIgnored => 'Other NMEA sentences (ignored)';

  @override
  String get pkwdwplLogEmpty => 'No Waypoints log yet';

  @override
  String get tncBindTitle => 'Bluetooth TNC';

  @override
  String get tncBindSubtitle => 'Bind and connect the TNC on your radio';

  @override
  String get tncFraming => 'Link framing';

  @override
  String get tncFramingKiss => 'Standard KISS';

  @override
  String get tncFramingAx25 => 'Raw AX.25 HDLC';

  @override
  String get tncFramingUvK10 => 'Quansheng K10 Pro (BLE read)';

  @override
  String get tncFramingUvK10Tip =>
      'The Quansheng UV-K10 Pro sends custom AB CD … DC BA BLE frames, not KISS; this mode currently reads APRS data only and does not transmit. Binding a device whose name contains K10 switches to it automatically.';

  @override
  String get tncFramingTip =>
      'Choose AX.25 when your radio outputs raw 0x7E frames (e.g. Yaesu DATA/PACKET); KISS parameters are not sent.';

  @override
  String get tncFramingRawHint =>
      'Raw framing: transmit timing is controlled by the radio; KISS parameters and RETURN are disabled.';

  @override
  String get tncFramingChanged => 'Framing changed; reconnect to apply';

  @override
  String get tncInitRawTip =>
      'Raw framing usually needs no init string; fill it only if the radio must first enter DATA/PACKET mode.';

  @override
  String get tncBoundDevice => 'Bound device';

  @override
  String get tncNotBound => 'No bound device';

  @override
  String get tncScanPaired => 'Scan devices (paired Bluetooth + USB serial)';

  @override
  String get tncNoPaired =>
      'No devices found — pair the TNC in the system Bluetooth settings, or plug in the USB serial cable (OTG)';

  @override
  String get tncUnbind => 'Unbind';

  @override
  String get tncConnectAction => 'Connect TNC';

  @override
  String get tncRestart => 'Restart link';

  @override
  String get tncSupportedNo =>
      'TNC links are not supported on this platform yet';

  @override
  String get tncNeedPermission =>
      'Bluetooth permission is needed to scan for Bluetooth devices; ignore this if you only use USB serial — the system asks for that separately when you plug the cable in';

  @override
  String get tncOpenFailedHint =>
      'Could not open the device — Windows COM ports are exclusive; make sure no other app holds it';

  @override
  String tncStats(String rx, String tx) {
    return '$rx frames received · $tx sent';
  }

  @override
  String get tncLog => 'Link log';

  @override
  String get tncLogEmpty => 'No log entries yet';

  @override
  String get kissParamsTitle => 'KISS parameters';

  @override
  String get kissParamsSubtitle =>
      'Link-layer settings pushed straight to the TNC';

  @override
  String get kissTxDelay => 'TX delay (ms)';

  @override
  String get kissTxDelayTip =>
      'KISS TXDELAY in 10 ms units — time for your PTT to settle before data';

  @override
  String get kissTxTail => 'TX tail (ms)';

  @override
  String get kissTxTailTip =>
      'KISS TXTAIL in 10 ms units — some radios need the tail to be heard fully';

  @override
  String get kissPersistence => 'Persistence';

  @override
  String get kissPersistenceTip =>
      'KISS PERSISTENCE, 0–255 — lower is more polite and avoids collisions on a shared channel';

  @override
  String get kissSlotTime => 'Slot time (ms)';

  @override
  String get kissSlotTimeTip =>
      'KISS SLOTTIME in 10 ms units — works with persistence to pace channel access';

  @override
  String get kissFullDuplex => 'Full duplex';

  @override
  String get kissFullDuplexTip =>
      'KISS FULLDUPLEX — leave off for ordinary radios (simultaneous TX/RX interferes)';

  @override
  String get kissChannel => 'Channel / KISS port';

  @override
  String get kissChannelTip =>
      'Only multi-channel TNCs have several ports; keep 0 for single-channel radios';

  @override
  String get kissMaxFrame => 'Max frame size (bytes)';

  @override
  String get kissMaxFrameTip =>
      'Longer packets are not sent at all (at 1200 baud an AX.25 frame is ~330 bytes)';

  @override
  String get kissHardwareCmd => 'Vendor command';

  @override
  String get kissHardwareVal => 'Value';

  @override
  String get kissHardwareTip =>
      'KISS SETHARDWARE (0x06), vendor-specific; -1 means do not send';

  @override
  String get kissApplyParams => 'Push parameters';

  @override
  String get kissParamsSent => 'KISS parameters sent';

  @override
  String get kissBackToCommand => 'Return to TNC command mode';

  @override
  String get kissBackToCommandTip =>
      'Sends RETURN (0x0F). Most KISS TNCs stop forwarding until the link is restarted';

  @override
  String get rfToCall => 'ToCall (destination)';

  @override
  String get rfToCallTip =>
      'Destination callsign in the RF/external-hardware packet header. Defaults to APALOC; set what the TNC/radio expects, e.g. APRS or APDW15. APRS-IS still uses APALOC,TCPIP*.';

  @override
  String get kissRfPath => 'RF digipeater path';

  @override
  String get kissRfPathTip =>
      'Digipeaters used on air, e.g. WIDE1-1,WIDE2-1; leave empty for none';

  @override
  String get kissRfBeacon => 'Allow RF beaconing';

  @override
  String get kissRfBeaconTip =>
      'Only then will positions be transmitted on air. Transmitting requires your own licence and callsign';

  @override
  String get kissAutoAck => 'Auto-acknowledge';

  @override
  String get kissAutoAckTip =>
      'When off, incoming messages are not acknowledged — keeps the channel quieter';

  @override
  String get kissAutoReconnect => 'Reconnect automatically';

  @override
  String get kissNeedConnected => 'Connect the TNC first';

  @override
  String get tncSwitchOn => 'On';

  @override
  String get tncSwitchOff => 'Off';

  @override
  String get connTncSourceHint =>
      'TNC mode does not use a server or filters, so those settings are disabled';

  @override
  String get connectTncBar => 'Tap Connect to open the TNC link';

  @override
  String connectingToTnc(String name) {
    return 'Connecting TNC · $name';
  }

  @override
  String get tncMsgTitle => 'Radio (TNC) mode';

  @override
  String get tncMsgDesc =>
      'The radio channel is shared, so messaging is limited accordingly';

  @override
  String get tncGroupDisabled =>
      'Group broadcasts are unavailable in radio mode';

  @override
  String tncMsgLimitHint(String n) {
    return '$n characters per message (APRS spec)';
  }

  @override
  String get tncMsgTooLong => 'Exceeds the message length limit for radio mode';

  @override
  String get licenseSection => 'License';

  @override
  String get licenseName => 'GNU GPL v3';

  @override
  String get licenseStatement =>
      'This software is released under the GNU GPL v3. You may run, study, modify, and redistribute it under the terms of the license; modified and redistributed versions must comply with the applicable GPL v3 requirements. This software is provided without warranty.';

  @override
  String get licenseText => 'View license';

  @override
  String get oobeAgreeTitle => 'User Agreement & License';

  @override
  String get oobeAgreeBody =>
      'Welcome to APRSlocus! Please read and agree to the terms below before using the app. Note that APRS data is public: once sent, it may be received, stored and forwarded by the global APRS network.';

  @override
  String get oobeAgreeCheck =>
      'I have read and agree to the User Agreement and the GPL-3.0 license';

  @override
  String get oobeAgreeNeed =>
      'Please read and agree to the User Agreement first';

  @override
  String get oobeDeclineExit => 'Decline and exit';

  @override
  String get userAgreement => 'User Agreement';

  @override
  String get beaconWarnTitle => 'Beacon interval too short';

  @override
  String get beaconWarnBody =>
      'APRS-IS recommends a minimum 60-second beacon interval for mobile stations. Sending faster may be considered abuse and could lead to disconnection. Keep this interval anyway?';

  @override
  String get beaconWarnKeep => 'Keep anyway';

  @override
  String get beaconWarnFix => 'Set to 60 s';

  @override
  String get features => 'Features';

  @override
  String get openSource => 'Open-source acknowledgements';

  @override
  String get feedback => 'Feedback';

  @override
  String get feedbackEntryDesc => 'Open a repo issue';

  @override
  String get openLinkFailed => 'Couldn\'t open the link';

  @override
  String get officialWebsite => 'Official website';

  @override
  String get projectRepo => 'Repository';

  @override
  String get testMembers => 'Test members';

  @override
  String get aiSupport => 'AI compute support';

  @override
  String get copyAppInfo => 'Copy app info';

  @override
  String get appInfoCopied => 'App info copied';

  @override
  String get shareApp => 'Share APRSlocus';

  @override
  String get shareToSystem => 'Share to system';

  @override
  String get shareToSystemDesc => 'WeChat, QQ, SMS, etc.';

  @override
  String get copyShareText => 'Copy share text';

  @override
  String get openDownload => 'Open download page';

  @override
  String get shareTextCopied => 'Share text copied, paste it to your friends';

  @override
  String get shareText =>
      'APRSlocus — APRS Tracking & Mapping for amateur radio 📡\nReal-time station tracking, messaging & beaconing. Available on Android & Windows.\nWebsite: https://aprslocus.theez.top/\nDownload: https://github.com/dariondong/APRSLocus/releases';

  @override
  String get enterCallsign => 'Please enter your callsign';

  @override
  String get enterValidCall => 'Please enter a valid callsign';

  @override
  String get stationSettings2 => 'Station settings';

  @override
  String get beaconSettings => 'Beaconing';

  @override
  String get displaySettings2 => 'Display settings';

  @override
  String get chatSettings2 => 'Chat settings';

  @override
  String get dataSettings2 => 'Data settings';

  @override
  String get advancedSettings2 => 'Advanced settings';

  @override
  String get connectionSettings2 => 'Servers';

  @override
  String get myCallsign => 'My callsign';

  @override
  String get beaconEnabled => 'Auto-report';

  @override
  String get smartBeacon => 'SmartBeacon (by speed)';

  @override
  String get packetConsole => 'Packet console';

  @override
  String get rawMode => 'Raw mode';

  @override
  String get parsedMode => 'Parsed mode';

  @override
  String get position => 'Position';

  @override
  String get statusType => 'Status';

  @override
  String get objectType => 'Object';

  @override
  String packetStats(Object ppm, Object rx, Object tx) {
    return 'RX $rx · TX $tx · $ppm/min';
  }

  @override
  String get searchPacket => 'Search callsign, dest or raw…';

  @override
  String get noMatchingPackets => 'No matching packets';

  @override
  String get inject => 'Inject';

  @override
  String get manualInject => 'Inject raw APRS packet';

  @override
  String get injected => 'Packet injected';

  @override
  String get clearedPackets => 'Packets cleared';

  @override
  String get clearPackets => 'Clear packets';

  @override
  String noPositionInfo(Object call) {
    return 'No position information for $call (packet contains no position)';
  }

  @override
  String get copiedPacket => 'Packet copied';

  @override
  String get mapPickMode => 'Map position picker';

  @override
  String get mapPickDesc => 'Tap the map to set your position';

  @override
  String foundStations(Object count, Object q) {
    return 'Found $count stations matching \"$q\"';
  }

  @override
  String get tapMapHint => 'Tap map for stations · pinch to zoom';

  @override
  String myLocationPanel(Object call) {
    return 'My location · $call';
  }

  @override
  String get speedLabel => 'Speed';

  @override
  String get courseLabel => 'Course';

  @override
  String get telemetryTitle => 'Speed / Altitude';

  @override
  String get range10m => '10 min';

  @override
  String get range30m => '30 min';

  @override
  String get range1h => '1 h';

  @override
  String get range3h => '3 h';

  @override
  String get rangeAll => 'All';

  @override
  String get beaconIntervalLabel => 'Interval';

  @override
  String get beaconsSentLabel => 'Sent';

  @override
  String get nextBeaconLabel => 'Next';

  @override
  String positionBeacon(Object grid) {
    return 'Position beacon · Grid $grid';
  }

  @override
  String get manualBeacon => 'Beacon now';

  @override
  String get mapPickNow => 'Pick on map';

  @override
  String pickedCoord(Object grid, Object lat, Object lng) {
    return 'Position set · $lat, $lng · Grid $grid';
  }

  @override
  String onlineCount(Object count) {
    return '$count online';
  }

  @override
  String movingCount(Object count) {
    return '$count moving';
  }

  @override
  String stationCount(Object count) {
    return '$count stations';
  }

  @override
  String get locateMe => 'Locate';

  @override
  String get layerFilter => 'Layers';

  @override
  String get showAll => 'Show all';

  @override
  String get otherType => 'Other';

  @override
  String zoomLevel(Object z) {
    return 'Zoom $z';
  }

  @override
  String get datumGcj => 'GCJ-02';

  @override
  String get datumWgs => 'WGS-84';

  @override
  String distKm(Object d) {
    return '$d km';
  }

  @override
  String get noStationInView => 'No stations here · tap to show all';

  @override
  String get noStationHelp => 'No stations here · tap for help';

  @override
  String get mapHelpTitle => 'Map help';

  @override
  String get mapHelpIntro =>
      'No stations in view. Possible reasons: not connected to APRS-IS, small receive range, or no active stations nearby.';

  @override
  String get mapHelpMove =>
      'Move / zoom: drag to pan, pinch or scroll-wheel to zoom';

  @override
  String get mapHelpStation =>
      'Stations: tap a marker to select & center, double-tap for details';

  @override
  String get mapHelpLayer =>
      'Layers & style: top-right buttons filter station types / switch basemap';

  @override
  String get mapHelpLocate =>
      'Locate: tap “Locate me” (bottom-right) to return to your position';

  @override
  String get mapHelpSearch =>
      'Search: type a callsign in the top search box to jump to it';

  @override
  String get allChangelog => 'All changelogs';

  @override
  String get tapToView => 'Double-tap beacon for more';

  @override
  String get beaconNow => 'Beacon now';

  @override
  String get meLabel => 'Me';

  @override
  String get mapZoomIn => 'Zoom in';

  @override
  String get mapZoomOut => 'Zoom out';

  @override
  String get mapHome => 'Recenter';

  @override
  String get mapLocate => 'Locate';

  @override
  String get mapLayers => 'Layers';

  @override
  String get featureLiveMap => 'Online map';

  @override
  String get featureLiveMapDesc =>
      'GCJ-02 coordinates with smooth zooming and panning';

  @override
  String get featureGps => 'GPS positioning';

  @override
  String get featureGpsDesc =>
      'Native Android location, no Google services required';

  @override
  String get featureBeacon => 'Beaconing';

  @override
  String get featureBeaconDesc =>
      'Custom content, rate, and symbol with APRS-standard formatting';

  @override
  String get featureMsg => 'Messages';

  @override
  String get featureMsgDesc =>
      'Feed + conversation views with Unicode text and auto-reply support';

  @override
  String get featureAutoConnect => 'Auto-connect';

  @override
  String get featureAutoConnectDesc =>
      'Automatically connects to a public server and stays online in the background';

  @override
  String get featureLayerFilter => 'Layer filter';

  @override
  String get featureLayerFilterDesc =>
      'Filter: mobile, fixed, digipeater, weather, FMO';

  @override
  String get featureFmo => 'FMO stations';

  @override
  String get featureFmoDesc =>
      'Automatically detects FMO data and shows structured details';

  @override
  String get osFlutter => 'Flutter';

  @override
  String get osFlutterDesc => 'Google cross-platform UI framework';

  @override
  String get osAmap => 'AMap';

  @override
  String get osAmapDesc => 'Map tile service';

  @override
  String get osAprs => 'APRS-IS';

  @override
  String get osAprsDesc => 'Global APRS data network';

  @override
  String get osHam => 'Amateur radio';

  @override
  String get osHamDesc => 'Contributions from the APRS amateur radio community';

  @override
  String get authorName => 'Darion';

  @override
  String get authorCall => 'Callsign';

  @override
  String get website => 'Website';

  @override
  String get sponsorAuthor => 'Author BG7LZQ';

  @override
  String get sponsorAuthorItems =>
      'Develops and maintains this project in spare time';

  @override
  String get sponsorGroup => 'STUDENT HAMS';

  @override
  String get sponsorGroupItems => 'Thanks to the group for financial support';

  @override
  String get sponsorBgp => 'BG7PGW';

  @override
  String get sponsorBgpItems => 'Thanks for sponsoring a Mixue drink 🧋';

  @override
  String get sponsorEvery => 'Every supporter';

  @override
  String get sponsorEveryItems =>
      'Every contribution helps keep the project going';

  @override
  String get donateWechat => 'WeChat donation';

  @override
  String get donateWechatDesc =>
      'Long-press to save the QR code · tap to enlarge';

  @override
  String get donateAlipay => 'Alipay donation';

  @override
  String get donateAlipayDesc => 'Contact the author for the donation QR code';

  @override
  String get nonprofitNote =>
      'Non-profit learning and community project\nDonations only cover server and development costs';

  @override
  String get myStation => 'My station';

  @override
  String get callSsid => 'Callsign · SSID';

  @override
  String get ssid => 'SSID';

  @override
  String get ssidDesc =>
      'SSID is a callsign suffix for devices, e.g. -9 in BG7ABC-9';

  @override
  String get callComment => 'Station comment';

  @override
  String get callCommentHint => 'Comment sent with position beacons';

  @override
  String get callSymbol => 'Station symbol';

  @override
  String get callSymbolDesc => 'Symbol sent with position beacons';

  @override
  String get autoReply => 'Auto-reply';

  @override
  String get sendBeacon => 'Send beacon';

  @override
  String get mapTypeDesc =>
      '\"Map 2.0 (vector)\" renders vectors on-device for lower data use and sharp zooming; raster sources use online tiles, so quality depends on the network.';

  @override
  String get offlineLoading => 'Loading…';

  @override
  String get offlineMap => 'Offline maps';

  @override
  String get offlineMapDesc =>
      'Download map tiles ahead of time so the map works without a network';

  @override
  String get offlineMapFooter =>
      'Tiles stay on this device and are never uploaded; each source keeps its own cache';

  @override
  String get offlineRegions => 'Offline areas';

  @override
  String get offlineRegionsDesc =>
      'Downloaded areas can be viewed on the map offline';

  @override
  String get offlineNew => 'New area';

  @override
  String get offlineNoRegions => 'No offline areas yet';

  @override
  String get offlineNoRegionsHint =>
      'Tap \"New area\" to download the places you visit often';

  @override
  String get offlineCacheUsage => 'Tile cache';

  @override
  String get offlineCacheUsageDesc =>
      'Cached automatically while browsing; areas can also be downloaded manually';

  @override
  String get offlineClearCache => 'Clear all tile cache';

  @override
  String get offlineClearCacheConfirm => 'Clear all downloaded map tiles?';

  @override
  String get offlineClearCacheConfirmBody =>
      'Downloaded tiles will be deleted; area records stay and must be downloaded again for offline use.';

  @override
  String get offlineAreaHint => 'The current view is the area to download';

  @override
  String get offlineSource => 'Map source';

  @override
  String get offlineName => 'Name';

  @override
  String get offlineNameHint => 'e.g. Around home';

  @override
  String get offlineStartDownload => 'Start download';

  @override
  String get offlineStatusPending => 'Waiting';

  @override
  String get offlineStatusRunning => 'Downloading';

  @override
  String get offlineStatusPaused => 'Paused';

  @override
  String get offlineStatusDone => 'Done';

  @override
  String get offlineStatusCanceled => 'Canceled';

  @override
  String get offlineStatusFailed => 'Failed';

  @override
  String get offlinePause => 'Pause';

  @override
  String get offlineResume => 'Resume';

  @override
  String get offlineCancelDownload => 'Cancel';

  @override
  String get offlineDeleteKeepTiles => 'Delete the record only (keep tiles)';

  @override
  String get offlineDeleteWithTiles => 'Delete the record and its tiles';

  @override
  String get offlineDownloadBusy =>
      'Another download is running — wait or cancel it first';

  @override
  String get offlineCacheSwitch => 'Cache map tiles';

  @override
  String get offlineCacheSwitchDesc =>
      'Saves tiles while you browse, so they can be viewed offline later';

  @override
  String get offlineOnlySwitch => 'Offline tiles only';

  @override
  String get offlineOnlySwitchDesc =>
      'Never load tiles from the network — only downloaded/cached ones (saves data)';

  @override
  String get offlineCacheDisabled => 'Tile cache unavailable on this platform';

  @override
  String get offlineSwitchFirst => 'Turn on \"Cache map tiles\" first';

  @override
  String get offlineOnlyWarn =>
      '\"Offline tiles only\" is on — parts of the map may be missing';

  @override
  String offlineTilesDownloaded(String n) {
    return '$n tiles downloaded';
  }

  @override
  String offlineZoomLevels(String min, String max) {
    return 'zoom $min–$max';
  }

  @override
  String offlineEstimate(String tiles, String size) {
    return 'about $tiles tiles · about $size';
  }

  @override
  String offlineTooManyTiles(String tiles) {
    return 'Area too large (about $tiles tiles) — narrow it or lower the max zoom';
  }

  @override
  String offlineDeleteRegionConfirm(String name) {
    return 'Delete offline area \"$name\"?';
  }

  @override
  String offlineDeleteTileCount(String n) {
    return 'About $n tiles will be deleted';
  }

  @override
  String offlineDeletingTiles(String done, String total) {
    return 'Deleting $done/$total';
  }

  @override
  String offlineFailedCount(String n) {
    return '$n failed';
  }

  @override
  String offlineTileProgress(String done, String total) {
    return '$done/$total tiles';
  }

  @override
  String get msgHistory => 'Message history';

  @override
  String get statistics => 'Statistics';

  @override
  String get clearData => 'Clear data';

  @override
  String get favorites => 'Favorites / Manual';

  @override
  String get favoriteStations => 'Favorite stations';

  @override
  String get manualStations => 'Manual stations';

  @override
  String get wgs84 => 'WGS-84';

  @override
  String get gcj02 => 'GCJ-02';

  @override
  String get onlyWgs84 => 'WGS-84 only';

  @override
  String get contactList => 'Contacts';

  @override
  String get contactDesc => 'Message/contact filtering rules';

  @override
  String get dataClearDesc =>
      'Clear local messages, packets, stations, and other data';

  @override
  String get advancedDesc => 'Lab & developer tools';

  @override
  String get labDesc =>
      'Lab features are experimental and may affect usability. Portrait orientation is locked by default; enable this to allow landscape.';

  @override
  String get systemLog => 'System log';

  @override
  String get devDesc => 'Developer tools';

  @override
  String get simData => 'Enable demo data (sample stations/packets)';

  @override
  String get rxTx => 'RX / TX';

  @override
  String get stationCount2 => 'Stations';

  @override
  String get appInfo => 'App info';

  @override
  String get clearMessages => 'Clear all chat history';

  @override
  String get clearPackets2 => 'Clear packets';

  @override
  String get clearStations => 'Clear station list';

  @override
  String get stationListDesc =>
      'Received stations and their tracks, stored on this device';

  @override
  String clearStationsConfirm(String n) {
    return 'Clear all stations? $n in total. This cannot be undone (messages, logs and packets are not affected).';
  }

  @override
  String get stationsCleared => 'Station list cleared';

  @override
  String get clearCache => 'Clear cache';

  @override
  String get resetAll => 'Reset all settings';

  @override
  String get resetAllDesc => 'Factory reset';

  @override
  String get dataPersistence => 'Station persistence';

  @override
  String get autoSaveStations => 'Save station data automatically';

  @override
  String get gridFormat => 'Grid format';

  @override
  String get coordsFormat => 'Coord format';

  @override
  String get appVersion => 'Version';

  @override
  String get appVersionDesc => 'Current app version';

  @override
  String get stationDetail => 'Station detail';

  @override
  String get backToTop => 'Back to top';

  @override
  String get installApk => 'Install APRSlocus';

  @override
  String get install => 'Install';

  @override
  String get cancelInstall => 'Cancel';

  @override
  String get openFolder => 'Open folder';

  @override
  String get browse => 'Browse';

  @override
  String get downloadUpdate => 'Download update';

  @override
  String get downloadNow => 'Download now';

  @override
  String get downloading => 'Downloading';

  @override
  String downloadProgress(Object p) {
    return 'Downloading $p%';
  }

  @override
  String get downloadComplete => 'Download complete';

  @override
  String get downloadFailed => 'Download failed';

  @override
  String get installNow => 'Install now';

  @override
  String get installComplete => 'Install complete';

  @override
  String get openInstallDir => 'Open install folder';

  @override
  String get deletePackage => 'Delete package';

  @override
  String deletePackageConfirm(Object file) {
    return 'Delete package $file?';
  }

  @override
  String get deleteAllPackages => 'Delete all packages';

  @override
  String deleteAllPackagesWithCount(Object count) {
    return 'Delete all packages ($count)';
  }

  @override
  String deleteAllPackagesConfirm(Object count, Object size) {
    return 'Delete $count downloaded packages ($size)? This cannot be undone.';
  }

  @override
  String get historyVersions => 'History';

  @override
  String get current => 'Current';

  @override
  String get newVersion => 'New version';

  @override
  String get latestVersion => 'You are up to date';

  @override
  String get currentVersion => 'Current APRSlocus version';

  @override
  String get checking => 'Checking for updates…';

  @override
  String get checkingGitCode => 'Checking GitCode repository';

  @override
  String get updateFailed => 'Update check failed';

  @override
  String get noUpdateFound => 'You are up to date';

  @override
  String get newVersionFound => 'New version available';

  @override
  String get downloadAgain => 'Download package again';

  @override
  String get openDownloads => 'Open downloads folder';

  @override
  String get releaseNotes => 'Release notes';

  @override
  String currentVsRepo(Object local, Object remote) {
    return 'Installed v$local · Latest v$remote';
  }

  @override
  String installSize(Object os, Object size) {
    return '$os package size: $size';
  }

  @override
  String get alreadyDownloaded => 'Package downloaded';

  @override
  String get downloadReady => 'Download installation package';

  @override
  String get appInstallDir => 'Install folder';

  @override
  String get runInstaller => 'Run installer';

  @override
  String get downloadUpdateTip => 'Download the update and open it';

  @override
  String get openDownloadFolder => 'Open downloads folder';

  @override
  String groupBubble(String name) {
    return 'Group · $name';
  }

  @override
  String get groupInviteTitle => 'Group chat invitation';

  @override
  String groupInviteFrom(String from) {
    return '$from invited you to a group chat';
  }

  @override
  String groupNameValue(String name) {
    return 'Group: $name';
  }

  @override
  String groupCallsignValue(String call) {
    return 'Group callsign: $call';
  }

  @override
  String groupInviteAccepted(String name) {
    return 'Joined $name';
  }

  @override
  String get accept => 'Accept';

  @override
  String groupInviteRejected(String name) {
    return 'Declined invitation to $name';
  }

  @override
  String get reject => 'Decline';

  @override
  String get appTagline => 'APRS tracking';

  @override
  String gridValue(String grid) {
    return 'Grid $grid';
  }

  @override
  String packetsPerMinute(int count) {
    return '$count/min';
  }

  @override
  String get demo => 'Demo';

  @override
  String nextBeaconIn(String time) {
    return 'Next beacon $time';
  }

  @override
  String beaconCount(int count) {
    return 'Beacons $count';
  }

  @override
  String beaconSentAprsIs(String grid) {
    return 'Position beacon sent · Grid $grid · Sent to APRS-IS';
  }

  @override
  String beaconSentDemo(String grid) {
    return 'Position beacon sent · Grid $grid · Demo';
  }

  @override
  String get getLocation => 'Get location';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get connectAprsIs => 'Connect APRS-IS';

  @override
  String get packetsReceived => 'RX';

  @override
  String get passcodeUnverified => 'Login not verified';

  @override
  String get passcodeWarning =>
      'The passcode or the account password may be wrong; messages may not work';

  @override
  String get goSettings => 'Settings';

  @override
  String get connectingServer => 'Connecting to server…';

  @override
  String get notConnectedAprsServer => 'Not connected to APRS-IS';

  @override
  String connectingToServer(String server, int port) {
    return 'Connecting to $server:$port…';
  }

  @override
  String get connectNearbyDesc =>
      'Connect to receive nearby station positions and messages';

  @override
  String get connectAction => 'Connect';

  @override
  String get backgroundRunTip =>
      'Background operation: allow APRSlocus to run in the background, disable battery optimization, and allow autostart to keep beaconing active.';

  @override
  String get connectedAprsIs => 'Connected to APRS-IS';

  @override
  String get reselectPoint => 'Pick again';

  @override
  String get disableClustering => 'Disable clustering';

  @override
  String get enableClustering => 'Enable clustering';

  @override
  String get heatmap => 'Station heatmap';

  @override
  String get heatmapHint => 'Show station density heatmap when zoomed out';

  @override
  String get groupTracking => 'Group tracking';

  @override
  String get groupTrackingHint =>
      'Group callsigns you care about and track them on a big map (caravan / friends). Landscape friendly.';

  @override
  String get newTrackGroup => 'New track group';

  @override
  String get trackGroupNameHint => 'Name, e.g. Weekend Ride';

  @override
  String get editTrackGroup => 'Edit track group';

  @override
  String get deleteTrackGroup => 'Delete track group';

  @override
  String deleteTrackGroupConfirm(Object name) {
    return 'Delete track group “$name”?';
  }

  @override
  String get pickTrackMembers => 'Pick members (check callsigns to track)';

  @override
  String get saveAndTrack => 'Save & track';

  @override
  String get trackGroupsEmptyHint =>
      'No track groups yet. Tap “New track group” to create one.';

  @override
  String trackMemberSub(Object seen, Object type) {
    return '$type · $seen';
  }

  @override
  String get trackGroupEmpty =>
      'Members have no position data yet (not received or not beaconing).';

  @override
  String get trackActive => 'Active';

  @override
  String get trackWaitingPos => 'Waiting for position…';

  @override
  String get offlineShort => 'Offline';

  @override
  String get stoppedShort => 'Stopped';

  @override
  String trackHeader(Object fixed, Object online, Object total) {
    return '$total members · $online online · $fixed fixed';
  }

  @override
  String get groupChatShort => 'Chat';

  @override
  String groupChatTitle(Object name) {
    return 'Group · $name';
  }

  @override
  String chatWithTitle(Object call) {
    return 'Chat with $call';
  }

  @override
  String get chatToGroupHint => 'Message the group…';

  @override
  String chatToHint(Object call) {
    return 'Message $call…';
  }

  @override
  String get noMessagesHint => 'No messages yet — say hi!';

  @override
  String trackModeFollow(Object call) {
    return 'Following $call';
  }

  @override
  String get trackModeMe => 'Following me';

  @override
  String get trackModeFitAll => 'Keep-fit all';

  @override
  String get fitAll => 'Fit all';

  @override
  String get noStationsYet =>
      'No station data yet. Connect to APRS-IS to pick members.';

  @override
  String get noPackets => 'No packets yet';

  @override
  String secondsAgo(int count) {
    return '${count}s ago';
  }

  @override
  String minutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String hoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String daysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String copiedCoordsValue(String coords) {
    return 'Coordinates copied: $coords';
  }

  @override
  String copiedGridValue(String grid) {
    return 'Grid copied: $grid';
  }

  @override
  String distanceBearing(String distance, String bearing) {
    return '$distance km away · Bearing $bearing°';
  }

  @override
  String weatherDataValue(String data) {
    return 'Weather · $data';
  }

  @override
  String get symbolLabel => 'Symbol';

  @override
  String get digipeaterTapHint =>
      'Tap a digipeater to open its station details';

  @override
  String get copiedFmoInfo => 'FMO info copied';

  @override
  String get copiedAprslocusInfo => 'APRSlocus info copied';

  @override
  String trackPoints(int count) {
    return 'Track ($count points)';
  }

  @override
  String sendMessageTo(String call) {
    return 'Message $call…';
  }

  @override
  String get navigationUnavailable =>
      'No map app is installed and no other map app could be opened';

  @override
  String stationNoData(String call) {
    return 'No data received from $call yet';
  }

  @override
  String get software => 'Software';

  @override
  String get close => 'Close';

  @override
  String get nameLabel => 'Name';

  @override
  String get viewSponsorDetails => 'View author and sponsor details →';

  @override
  String get thanks => 'Thanks';

  @override
  String get usageNotice =>
      'For amateur-radio learning and communication only\nFollow your local radio regulations';

  @override
  String get licenseNotice => 'GNU GPL v3 · Copyright © BG7LZQ';

  @override
  String appInfoText(String version) {
    return 'APRSlocus v$version\nAuthor: BG7LZQ (Darion)\nWebsite: Theez.top';
  }

  @override
  String get eggBg7lzq => 'Hey, what are you doing~';

  @override
  String get eggCuriosityWorld =>
      'Keep your curiosity, keep exploring the world.';

  @override
  String get eggBg7pgw => 'Seriously?';

  @override
  String get eggBg7lmw => 'Quiet as ever...';

  @override
  String get eggBg7osl => 'You have got some nerve';

  @override
  String get manualCallsignHint => 'Enter callsign manually';

  @override
  String get noPacketReceived => 'No packets received';

  @override
  String get feedMode => 'Feed';

  @override
  String get conversationMode => 'Chats';

  @override
  String get messageFeed => 'Message feed';

  @override
  String messageTotal(int count) {
    return '$count messages';
  }

  @override
  String get noMessages => 'No messages yet';

  @override
  String get copiedClipboard => 'Copied to clipboard';

  @override
  String get groupShortLabel => 'Group';

  @override
  String get conversations => 'Chats';

  @override
  String get noConversations => 'No conversations yet';

  @override
  String get groupNotFound => 'Group chat not found';

  @override
  String get invite => 'Invite';

  @override
  String get manage => 'Manage';

  @override
  String get noGroupMessages => 'No group messages yet';

  @override
  String get selectConversation => 'Select a conversation to start chatting';

  @override
  String get newConversation => 'New conversation';

  @override
  String get newConversationDesc => 'Enter a callsign to start a conversation';

  @override
  String get callsignExample => 'Callsign, e.g. BG7ABC';

  @override
  String get start => 'Start';

  @override
  String get broadcastMessage => 'Broadcast message';

  @override
  String get noStations => 'No stations';

  @override
  String get broadcastHint =>
      'Each message is sent separately to every recipient';

  @override
  String broadcastSent(int count) {
    return 'Sent to $count recipients';
  }

  @override
  String get searchCallsign => 'Search callsign…';

  @override
  String get broadcastContentHint => 'Enter message to broadcast…';

  @override
  String get groupNameHint => 'Enter group name';

  @override
  String get create => 'Create';

  @override
  String groupCallsignLine(String call) {
    return 'Group callsign: $call';
  }

  @override
  String get noMembers => 'No members';

  @override
  String get inviteMembersHint => 'Tap “Invite members” below to add people';

  @override
  String get remove => 'Remove';

  @override
  String get inviteMembers => 'Invite members';

  @override
  String get deleteGroup => 'Delete group';

  @override
  String deleteGroupConfirm(String name) {
    return 'Delete “$name”? This cannot be undone.';
  }

  @override
  String get deleteConversation => 'Delete chat';

  @override
  String deleteConversationConfirm(Object call) {
    return 'Delete the chat history with $call? The conversation will also be removed from the list. This cannot be undone.';
  }

  @override
  String clearGroupChatConfirm(Object name) {
    return 'Clear the chat history of “$name”? This cannot be undone.';
  }

  @override
  String memberOnlineCount(int members, int online) {
    return '$members members · $online online';
  }

  @override
  String get leaveGroup => 'Leave group';

  @override
  String leaveGroupConfirm(String name) {
    return 'Leave “$name”? You will stop receiving messages from this group.';
  }

  @override
  String leftGroup(String name) {
    return 'Left $name';
  }

  @override
  String get leave => 'Leave';

  @override
  String inviteMembersTo(String name) {
    return 'Invite members to $name';
  }

  @override
  String get manualCallsign => 'Enter callsign manually';

  @override
  String inviteSent(String call) {
    return 'Invitation sent to $call';
  }

  @override
  String get noMoreOnlineStations => 'No more online stations';

  @override
  String get invited => 'Invited';

  @override
  String get tapToInvite => 'Tap to invite';

  @override
  String get done => 'Done';

  @override
  String get addContact => 'Add contact';

  @override
  String get addContactDesc => 'Enter a callsign to add it to contacts';

  @override
  String contactAdded(String call) {
    return 'Added contact $call';
  }

  @override
  String get add => 'Add';

  @override
  String get stationary => 'Stationary';

  @override
  String get unknown => 'Unknown';

  @override
  String get none => 'None';

  @override
  String get manual => 'Manual';

  @override
  String get management => 'Manage';

  @override
  String get debugLabel => 'Debug';

  @override
  String get information => 'Info';

  @override
  String get warning => 'Warning';

  @override
  String get errorLabel => 'Error';

  @override
  String countTimes(int count) {
    return '$count times';
  }

  @override
  String countItems(int count) {
    return '$count';
  }

  @override
  String countEntries(int count) {
    return '$count';
  }

  @override
  String aprsSymbolName(String symbol) {
    String _temp0 = intl.Intl.selectLogic(symbol, {
      'car': 'Car',
      'police': 'Police',
      'person': 'Person',
      'digitalRepeater': 'Digipeater',
      'telephone': 'Telephone',
      'dxCluster': 'DX cluster',
      'hfGateway': 'HF gateway',
      'smallAircraft': 'Small aircraft',
      'mobileSatellite': 'Mobile satellite',
      'disabled': 'Accessibility',
      'snowmobile': 'Snowmobile',
      'redCross': 'Red Cross',
      'scouts': 'Scouts',
      'house': 'House',
      'redX': 'Red X',
      'redDot': 'Red dot',
      'fire': 'Fire',
      'campground': 'Campground',
      'motorcycle': 'Motorcycle',
      'train': 'Train',
      'fileServer': 'File server',
      'hurricane': 'Hurricane',
      'dfTriangle': 'DF triangle',
      'postOffice': 'Post office',
      'largeAircraft': 'Large aircraft',
      'weatherStation': 'Weather station',
      'satelliteDish': 'Satellite dish',
      'ambulance': 'Ambulance',
      'bicycle': 'Bicycle',
      'commandPost': 'Command post',
      'fireStation': 'Fire station',
      'horse': 'Horse',
      'fireTruck': 'Fire truck',
      'glider': 'Glider',
      'hospital': 'Hospital',
      'fmoStation': 'FMO station',
      'jeep': 'Jeep',
      'truck': 'Truck',
      'laptop': 'Laptop',
      'micERepeater': 'Mic-E digipeater',
      'node': 'Node',
      'emergencyOps': 'Emergency operations',
      'dog': 'Dog',
      'gridSquare': 'Grid square',
      'repeaterTower': 'Repeater tower',
      'boat': 'Boat',
      'truckStop': 'Truck stop',
      'semiTrailer': 'Semi-trailer',
      'van': 'Van',
      'waterStation': 'Water station',
      'yagi': 'Yagi antenna',
      'shelter': 'Shelter',
      'rv': 'RV',
      'weatherSymbol': 'Weather station',
      'balloon': 'Balloon',
      'bus': 'Bus',
      'shuttle': 'Space shuttle',
      'policeCar': 'Police car',
      'sailboat': 'Sailboat',
      'school': 'School',
      'lodging': 'Lodging',
      'hotel': 'Hotel',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String symbolCategoryName(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'vehicles': 'Vehicles / transport',
      'facilities': 'Buildings / facilities',
      'weatherNature': 'Weather / nature',
      'emergencyRescue': 'Emergency / rescue',
      'airWater': 'Air / water',
      'communications': 'Communications / other',
      'other': 'Other',
    });
    return '$_temp0';
  }

  @override
  String countryName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'CN': 'China',
      'KR': 'South Korea',
      'JP': 'Japan',
      'US': 'United States',
      'CA': 'Canada',
      'GB': 'United Kingdom',
      'DE': 'Germany',
      'FR': 'France',
      'IT': 'Italy',
      'ES': 'Spain',
      'RU': 'Russia',
      'AU': 'Australia',
      'NZ': 'New Zealand',
      'BR': 'Brazil',
      'AR': 'Argentina',
      'MX': 'Mexico',
      'ZA': 'South Africa',
      'IN': 'India',
      'TH': 'Thailand',
      'SG': 'Singapore',
      'MY': 'Malaysia',
      'ID': 'Indonesia',
      'PH': 'Philippines',
      'TW': 'Taiwan',
      'HK': 'Hong Kong',
      'MO': 'Macao',
      'other': 'Unknown',
    });
    return '$_temp0';
  }

  @override
  String get locationNotFixed => 'Not located';

  @override
  String get simulatedLocation => 'Simulated location';

  @override
  String get savedLocation => 'Saved location';

  @override
  String get locationFailed => 'Location failed';

  @override
  String get locationStopped => 'Location stopped';

  @override
  String get locationFixed => 'Location acquired';

  @override
  String get locationPermission => 'Grant location permission…';

  @override
  String get gpsLocating => 'Acquiring GPS location…';

  @override
  String get webLocationUnsupported =>
      'Automatic location is unavailable on the web; enter coordinates manually';

  @override
  String locationStreamError(String error) {
    return 'Location stream error: $error';
  }

  @override
  String locationInitError(String error) {
    return 'Location initialization failed: $error';
  }

  @override
  String get beaconDisabled => 'Disabled';

  @override
  String get waitingForLocation => 'Waiting for location';

  @override
  String get imminent => 'Soon';

  @override
  String get connTapToConnect => 'Not connected · Tap connect to join APRS-IS';

  @override
  String get connManuallyDisconnected =>
      'Not connected · Manually disconnected';

  @override
  String connAutoReconnect(int seconds) {
    return 'Connection lost · Reconnecting in ${seconds}s…';
  }

  @override
  String connConnectingTarget(String target) {
    return 'Connecting to $target…';
  }

  @override
  String connOnline(String call) {
    return 'Connected · $call online';
  }

  @override
  String connRetry(int seconds) {
    return 'Connection failed · Retrying in ${seconds}s…';
  }

  @override
  String connPositionSent(String call) {
    return 'Connected · Position beacon sent ($call)';
  }

  @override
  String get connDemoBeacon =>
      'Not connected · Position beacon recorded (demo)';

  @override
  String get connPasscodeInvalid =>
      'Connected · Unverified (Passcode may be incorrect)';

  @override
  String get mapTypeAmap => 'AMap';

  @override
  String get mapTypeAmapSatellite => 'AMap Satellite';

  @override
  String get mapTypeVector => 'Vector map';

  @override
  String get amapGroup => 'Domestic';

  @override
  String get domesticMaps => 'China maps';

  @override
  String get internationalMaps => 'Global maps';

  @override
  String get metricUnits => 'Metric (km/h, m)';

  @override
  String get coordDisplay => 'Coordinate display';

  @override
  String mapDefaultCoord(int level) {
    return 'Beijing · Zoom $level';
  }

  @override
  String secondsValue(int count) {
    return '$count sec';
  }

  @override
  String get stationSettingsDetail => 'Callsign, SSID, symbol & comment';

  @override
  String get stationIdentity => 'Station identity';

  @override
  String get aprsCallsignHint => 'APRS callsign, e.g. BV2AAA';

  @override
  String get displayInfo => 'Station info';

  @override
  String get ssidSuffix => 'SSID suffix';

  @override
  String get chooseSsidSuffix => 'Choose SSID suffix';

  @override
  String get mySymbol => 'My symbol';

  @override
  String get moreSymbols => 'More symbols';

  @override
  String get allAprsSymbols => 'All APRS symbols';

  @override
  String get beaconSettingsDetail => 'GPS source, beaconing & manual location';

  @override
  String get locationSource => 'Location source';

  @override
  String get useDeviceLocation => 'Use device location';

  @override
  String get manualCoordinates => 'Enter coordinates manually';

  @override
  String get locationMode => 'Location mode';

  @override
  String get settingsLocModeSubtitle => 'Choose location method';

  @override
  String get locModeGps => 'GPS only';

  @override
  String get locModeGpsDesc => 'Satellite only, saves battery';

  @override
  String get locModeGpsNetwork => 'GPS + Network';

  @override
  String get locModeGpsNetworkDesc =>
      'Network is a fallback only (when GPS goes stale); coarse fixes are never written to the track';

  @override
  String get locModeNetwork => 'Network only';

  @override
  String get locModeNetworkDesc =>
      'Cell / Wi-Fi only, accurate to a few hundred metres; most power-saving, for devices without GPS';

  @override
  String get locModeNetworkHint =>
      'In network-only mode the fix comes from cell / Wi-Fi only: it can be hundreds of metres off and is **never** written to the track or history. It will not auto-beacon unless you enable “force auto-beacon on coarse fixes”.';

  @override
  String get beaconingSection => 'Auto-report';

  @override
  String get beaconIntervalTip => 'Position beacon interval, minimum 5 seconds';

  @override
  String get beaconNetInterval => 'Network-only interval (s)';

  @override
  String get beaconNetIntervalTip =>
      'In network-only mode a fixed interval is used; cell/Wi-Fi fixes have no reliable speed, so smart beaconing (speed / distance / turn) is not used';

  @override
  String get beaconContent => 'Beacon contents';

  @override
  String get beaconContentDesc => 'Sent with each position beacon';

  @override
  String get beaconTripMileage => 'Trip distance';

  @override
  String get beaconTotalMileage => 'Total distance';

  @override
  String get iosFeatureUnsupported =>
      'iOS does not allow classic Bluetooth / USB serial links (MFi accessories only), so this cannot be enabled; use APRS-IS over the network instead.';

  @override
  String get phoneBattery => 'Phone battery';

  @override
  String get locationStatus => 'Location status';

  @override
  String get relocate => 'Relocate';

  @override
  String get startGps => 'Start GPS';

  @override
  String get trackingBeaconing =>
      'Location is active and position beacons are being sent';

  @override
  String get manualLocation => 'Manual location';

  @override
  String get latitudeHint => 'Latitude 39.9042';

  @override
  String get longitudeHint => 'Longitude 116.4074';

  @override
  String get invalidLatLng => 'Enter valid latitude and longitude';

  @override
  String myLocationSetGrid(String grid) {
    return 'Location set · Grid $grid';
  }

  @override
  String get applyCoordinates => 'Apply coordinates';

  @override
  String get pickOnMap => 'Pick on map';

  @override
  String get manualLocationHelp =>
      'If automatic location is unavailable, enter coordinates or pick a point on the map for beaconing and distance calculations.';

  @override
  String get passcodeTip =>
      'APRS-IS login passcode; generate it online. Use -1 for unverified login';

  @override
  String get websocketOptional => 'WebSocket URL (optional)';

  @override
  String get configChanged => 'Configuration changed';

  @override
  String get reconnectToApply => 'Reconnect to apply';

  @override
  String get reconnected => 'Reconnected';

  @override
  String get connectFailedCheckConfig =>
      'Connection failed; check the configuration';

  @override
  String get rangeFilterDesc =>
      'Receive only station packets within the configured range';

  @override
  String get filterCenterFollows => 'Follow my location for filter center';

  @override
  String get radiusTip =>
      'Receive radius (km); tap “Save & apply filter” to apply';

  @override
  String get maxStationsTip =>
      'Maximum stations kept in memory (unlimited by default; increase as needed)';

  @override
  String filterSavedRadius(String saved, int radius) {
    return '$saved · Radius $radius km';
  }

  @override
  String get receiveFilterDesc2 =>
      'In addition to the range filter, receive stations by country/region or exact callsign';

  @override
  String get receiveCountryDesc =>
      'Receive all stations from a country/region by callsign prefix';

  @override
  String get noCountriesSelected => 'No countries or regions selected';

  @override
  String get receiveOthersDesc =>
      'Receive special stations whose callsigns do not match selected countries';

  @override
  String get addCountry => 'Add country/region';

  @override
  String get chatSettingsDetail => 'Messages, contacts & chat data';

  @override
  String get messageCountLabel => 'Messages';

  @override
  String get manageContacts => 'Manage contacts';

  @override
  String deleteAllChatsConfirm(int count) {
    return 'Delete all $count chat messages? This cannot be undone.';
  }

  @override
  String get chatCleared => 'Chat history cleared';

  @override
  String get noContacts => 'No contacts';

  @override
  String get addOrFavoriteContact =>
      'Tap “Add” above or favorite a station on the map';

  @override
  String movingWithSpeed(String speed) {
    return 'Moving · $speed';
  }

  @override
  String get callsignMin3 => 'Callsign must be at least 3 characters';

  @override
  String get deleteContact => 'Delete contact';

  @override
  String deleteContactConfirm(String call) {
    return 'Delete contact $call?';
  }

  @override
  String contactDeleted(String call) {
    return 'Deleted $call';
  }

  @override
  String get dataMaintenance => 'Data maintenance';

  @override
  String get clearAllData => 'Clear all data';

  @override
  String get clearAllDataIntro => 'This will delete all local data below:';

  @override
  String get chatHistory => 'Chat history';

  @override
  String get logs => 'Logs';

  @override
  String get irreversibleKeepSettings =>
      'This cannot be undone. Connection settings and callsign will be kept.';

  @override
  String get confirmClearAllData => 'Clear all data';

  @override
  String get clearAllDataConfirm =>
      'Clear all local data? This cannot be undone.';

  @override
  String get allDataCleared => 'All local data cleared';

  @override
  String get confirmClear => 'Clear';

  @override
  String get allowLandscape => 'Allow landscape orientation';

  @override
  String get packetParseTest => 'Packet parser test';

  @override
  String get packetParseHint =>
      'Paste a raw APRS packet, e.g.:\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>Test station';

  @override
  String get parseAndApply => 'Parse & apply';

  @override
  String get oobePasscodeMissing => 'Passcode not entered';

  @override
  String get oobePasscodeMissingDesc =>
      'The Passcode is the APRS-IS login verification code for your callsign.\n\nThe default -1 allows an unverified connection, but messages and group chat will not work normally.\n\nLook up the correct Passcode for your callsign at https://aprs.cool/AprsPG.';

  @override
  String get continueAnyway => 'Continue anyway';

  @override
  String get fillPasscode => 'Enter Passcode';

  @override
  String get oobeMapFeatureDesc =>
      'Online map tiles with nearby APRS stations and tracks';

  @override
  String get oobeGpsFeatureDesc =>
      'Acquire your location and send position beacons to APRS-IS';

  @override
  String get oobeMsgFeatureDesc =>
      'Exchange station messages with auto-reply support';

  @override
  String get oobeIsFeatureDesc =>
      'Connect to a public server and receive global APRS station data';

  @override
  String get oobeBackgroundTip =>
      'Tip: allow APRSlocus to run in the background, disable battery optimization, and allow autostart to keep beaconing active.';

  @override
  String get oobeNextSteps =>
      'Complete the basic setup in the next few steps. You can change it later in Settings.';

  @override
  String get ssidDescShort =>
      'SSID is the numeric callsign suffix, such as -9 in BG7ABC-9';

  @override
  String get ssidOptional => 'SSID suffix (optional)';

  @override
  String get noSsid => 'No suffix (base callsign)';

  @override
  String fullCallsign(String call) {
    return 'Full callsign: $call';
  }

  @override
  String get passcodeImportant => 'Passcode is important';

  @override
  String get passcodeImportantDesc =>
      'A correct Passcode is required to receive group messages and send acknowledgements. -1 can connect, but messaging will not work normally.';

  @override
  String get lookupPasscode => 'Look up your Passcode →';

  @override
  String get passcodeLookupHint => 'Enter your callsign, e.g. BV2AAA';

  @override
  String sendToGroupHint(String group) {
    return 'Send to $group…';
  }

  @override
  String sendToCallHint(String call) {
    return 'Send to $call…';
  }

  @override
  String get selectMessageReply => 'Select a message to reply…';

  @override
  String get broadcastShort => 'Broadcast';

  @override
  String memberCount(int count) {
    return '$count members';
  }

  @override
  String memberCountTap(int count) {
    return '$count members · Tap to view';
  }

  @override
  String get stepRecipients => 'Recipients';

  @override
  String get stepContent => 'Message';

  @override
  String get selectAllOnline => 'Select all online';

  @override
  String get clearSelection => 'Clear selection';

  @override
  String get onlineOnly => 'Online only';

  @override
  String get noRecipients => 'No recipients selected';

  @override
  String selectedRecipients(int count) {
    return '$count selected';
  }

  @override
  String sendRecipientsList(int count, String calls) {
    return 'Sending to $count: $calls';
  }

  @override
  String get stepName => 'Name';

  @override
  String get stepMembers => 'Members';

  @override
  String get groupChatExplain =>
      'Group chats broadcast to a group callsign so every member can receive them. A group callsign is generated automatically and invitations are sent to the members you select.';

  @override
  String get noMembersSelected => 'No members selected';

  @override
  String get memberBlocked => 'Blocked';

  @override
  String get memberJoined => 'Joined';

  @override
  String get memberPending => 'Pending';

  @override
  String get memberDeclined => 'Declined';

  @override
  String get memberLeft => 'Left';

  @override
  String get memberTimeout => 'Timed out';

  @override
  String get unblock => 'Unblock';

  @override
  String get block => 'Block';

  @override
  String get groupOwner => 'Owner';

  @override
  String systemMemberJoined(String call) {
    return '$call joined the group';
  }

  @override
  String systemMemberLeft(String call) {
    return '$call left the group';
  }

  @override
  String systemInviteDeclined(String call) {
    return '$call declined the invitation';
  }

  @override
  String get copyAllLogs => 'Copy all logs';

  @override
  String copiedLogs(int count) {
    return 'Copied $count log entries';
  }

  @override
  String get clearLogs => 'Clear logs';

  @override
  String get noLogs => 'No logs yet';

  @override
  String get supportProject => 'Your support helps the project go further';

  @override
  String get continuousIteration => 'Continuous improvement';

  @override
  String get continuousIterationDesc =>
      'Continuously improving APRSlocus features and experience';

  @override
  String get sponsorSupport => 'Sponsor support';

  @override
  String get sponsorMethods => 'Ways to support';

  @override
  String qrCodeTitle(String title) {
    return '$title QR code';
  }

  @override
  String get qrLoadFailed => 'QR code image failed to load';

  @override
  String get qrSaveWechat => 'Long-press to save · Scan with WeChat to support';

  @override
  String get tapAnywhereClose => 'Tap anywhere to close';

  @override
  String vectorMapLoadFailed(String error) {
    return 'Vector map failed to load\n$error';
  }

  @override
  String get loadingVectorMap => 'Loading vector map…';

  @override
  String get updateChannel => 'Update channel';

  @override
  String get updateChannelQinglingHint => 'Self-hosted mirror (清零)';

  @override
  String serverReturned(int code) {
    return 'Server returned $code';
  }

  @override
  String get invalidResponseData => 'Invalid response format';

  @override
  String get noVersionsFound => 'No releases found';

  @override
  String get noWindowsInstaller => 'No Windows installer for this release';

  @override
  String get noApkInstaller => 'No APK for this release';

  @override
  String get connectingEllipsis => 'Connecting…';

  @override
  String downloadHttpError(int code) {
    return 'Download failed: HTTP $code';
  }

  @override
  String downloadedBytes(String received, String total) {
    return 'Downloaded $received / $total';
  }

  @override
  String androidInstallHelp(String path) {
    return 'Package downloaded to:\n$path\n\nTap “Install” to open the system installer.\n\nIf Android blocks unknown apps, allow APRSlocus to install unknown apps in system settings.';
  }

  @override
  String windowsInstallHelp(String path) {
    return 'Installer saved to:\n$path\n\nTap “Run now” to launch it, or open the containing folder.';
  }

  @override
  String get openContainingFolder => 'Open containing folder';

  @override
  String get runNow => 'Run now';

  @override
  String get cannotRunInstaller =>
      'Could not start the installer. Open it manually from the containing folder.';

  @override
  String get cannotLaunchInstaller =>
      'Could not launch the installer. Open the package manually.';

  @override
  String get openPackageManually => 'Open the package in a file manager';

  @override
  String cannotOpenPackage(String error) {
    return 'Could not open package: $error';
  }

  @override
  String get installPermissionTitle => 'Allow app installation';

  @override
  String get installPermissionDesc =>
      'APRSlocus is not allowed to install apps.\n\nTap “Settings”, allow this app to install unknown apps, then return and try again.';

  @override
  String get recheck => 'Check again';

  @override
  String newVersionTitle(String version) {
    return 'New version v$version available';
  }

  @override
  String repoLatestTitle(String version) {
    return 'Latest repository version v$version';
  }

  @override
  String get checkingLatest => 'Checking latest version…';

  @override
  String get connectingGitCode => 'Connecting to GitCode';

  @override
  String get noReleaseNotes => 'No release notes';

  @override
  String noInstallerHistoryHint(String platform) {
    return 'No $platform package for this release. Choose a downloadable version from History.';
  }

  @override
  String get latestVersionLabel => 'Latest version';

  @override
  String packageSize(String platform, String size) {
    return '$platform package size: $size';
  }

  @override
  String get updateContents => 'What’s new';

  @override
  String get redownload => 'Download again';

  @override
  String get downloadInstaller => 'Download installer';

  @override
  String get downloadAndInstall => 'Download & install';

  @override
  String get localPackageExists => 'A downloaded package is already available';

  @override
  String get packageDeleted => 'Package deleted';

  @override
  String versionCount(int count) {
    return '$count versions';
  }

  @override
  String get noInstaller => 'No package';

  @override
  String get download => 'Download';

  @override
  String get viewChangelog => 'View changelog';

  @override
  String versionChangelog(String version) {
    return 'v$version changelog';
  }

  @override
  String get gotIt => 'Got it';

  @override
  String get leaveAction => 'Leave';

  @override
  String localRepoVersion(Object latest, Object local) {
    return 'Local v$local · Latest repository v$latest';
  }

  @override
  String get unverified => 'Unverified';

  @override
  String get passcodeUnverifiedHint => '-1 (unverified)';

  @override
  String get passcodeMessageWarning =>
      'APRS-IS login passcode. Using -1 prevents normal message send/receive.';

  @override
  String get settingsStationIdentitySubtitle => 'Callsign, SSID and comment';

  @override
  String get settingsDisplayInfoSubtitle => 'My symbol and current position';

  @override
  String get settingsLocSourceSubtitle => 'Choose position source';

  @override
  String get settingsBeaconSubtitle => 'Report switch, interval & content';

  @override
  String get settingsManualLocSubtitle =>
      'Manual input or map pick when no fix';

  @override
  String get settingsManualLocHint =>
      'When auto-location is unavailable, enter coordinates manually or pick on the map for beacon reporting and station distance calculation.';

  @override
  String get settingsConnStatusSubtitle => 'Connection status and info';

  @override
  String get settingsServerSubtitle => 'APRS-IS server and passcode';

  @override
  String get settingsFilterSubtitle => 'Filter center and radius';

  @override
  String get settingsReceivePrefSubtitle =>
      'Receive by country/region or callsign';

  @override
  String get settingsGeneralSubtitle =>
      'Theme, language and coordinate display';

  @override
  String get settingsMapSubtitle => 'Map type and display';

  @override
  String get settingsChatStatsSubtitle => 'Message and contact statistics';

  @override
  String get settingsChatManageSubtitle => 'Contacts and chat data';

  @override
  String get settingsClearDataSubtitle => 'Delete local records';

  @override
  String get settingsLabSubtitle => 'Experimental features';

  @override
  String get settingsDevSubtitle => 'Debugging and testing';

  @override
  String get settingsFilterHint =>
      'Only receive station packets within the configured range';

  @override
  String get settingsReceivePrefHint =>
      'Besides range filter, receive stations by country/region group or exact callsign';

  @override
  String get settingsContribCodeOptimization => 'Code optimization';

  @override
  String get eggBg2hcb => 'Life is all meow-meow and mimi~';

  @override
  String get deviceInfoTitle => 'Device identification';

  @override
  String get deviceToCall => 'To-call';

  @override
  String get deviceModel => 'Model';

  @override
  String get deviceClass => 'Device class';

  @override
  String get deviceFilter => 'Device filter';

  @override
  String get lookupQrz => 'QRZ callsign';

  @override
  String get lookupAprsFi => 'aprs.fi position';

  @override
  String get aprsTv => 'APRS.tv';

  @override
  String get aprsTvInfo => 'Station page';

  @override
  String get aprsTvMap => 'View on map';

  @override
  String get linkOpenFailed => 'Unable to open link';

  @override
  String get beaconAutoAskTitle => 'Connected — auto-report your position?';

  @override
  String get beaconAutoAskDesc =>
      'Let APRSlocus automatically beacon your position while connected? Recommended for mobile use. Choose no to receive only (you can still send one manually anytime).';

  @override
  String get beaconAutoYes => 'Auto-report';

  @override
  String get beaconAutoNo => 'Receive only';

  @override
  String get beaconOffChip => 'Auto-report off';

  @override
  String get quickTrackCreate => 'New track group';

  @override
  String get quickTrackHint =>
      'Pick stations you received, or type callsigns — track them on the map directly, no chat group required.';

  @override
  String get quickTrackName => 'Name (optional)';

  @override
  String get quickTrackPickLabel => 'Choose stations to track';

  @override
  String get quickTrackNoStations =>
      'No stations received yet — type callsigns below (comma separated)';

  @override
  String get quickTrackManualHint => 'Type callsigns, e.g. BG7PGW,BG7LMW';

  @override
  String get quickTrackStart => 'Start tracking';

  @override
  String get quickTrackNeedMembers => 'Pick or type at least one callsign';

  @override
  String get weatherPanelTitle => 'Weather · Ham Tips';

  @override
  String get weatherPanelSub => 'QWeather · Current Location';

  @override
  String get weatherRefresh => 'Refresh';

  @override
  String get weatherPowered => 'Powered by QWeather · APRSlocus';

  @override
  String get hfTitle => 'HF propagation';

  @override
  String get hfSixMeter => '6m band';

  @override
  String get hfEs => 'Es (sporadic E)';

  @override
  String get hfAurora => 'Aurora';

  @override
  String get hfF2 => 'F2 layer';

  @override
  String get hfBand => 'Band';

  @override
  String get hfDay => 'Day';

  @override
  String get hfNight => 'Night';

  @override
  String get hfNow => 'Now';

  @override
  String get hfSfi => 'Solar flux';

  @override
  String get hfKp => 'Kp index';

  @override
  String get hfAIndex => 'A index';

  @override
  String get hfSunspots => 'Sunspots';

  @override
  String get hfXray => 'X-ray';

  @override
  String get hfSolarWind => 'Solar wind';

  @override
  String get hfGeomag => 'Geomag';

  @override
  String get hfNoise => 'Noise';

  @override
  String get hfMuf => 'MUF';

  @override
  String get hfNoData => 'No HF data yet — it loads automatically when online';

  @override
  String get hfUnavailable => 'HF propagation service is unavailable';

  @override
  String get hfQGood => 'Good';

  @override
  String get hfQFair => 'Fair';

  @override
  String get hfQPoor => 'Poor';

  @override
  String get hfQClosed => 'Closed';

  @override
  String get hfPowered =>
      'Propagation data by hamqsl.com (N0NBH) · global average, not local measurement';

  @override
  String get hfTipStorm =>
      'Geomagnetic storm (Kp≥5): polar HF paths fade badly and trans-polar DX is largely gone — try lower-latitude paths or local VHF/UHF';

  @override
  String get hfTipGeomagActive =>
      'Geomagnetic field is unsettled: high-latitude HF paths are less stable than usual — allow more calling time for DX';

  @override
  String get hfTipLowSfi =>
      'Low solar activity (SFI<100): little daytime life on 15/12/10m — favour 40/30/20m';

  @override
  String get hfTipHighSfi =>
      'Solar activity is high (SFI≥150): daytime 15/12/10m should open for long-distance DX';

  @override
  String get hfTipHighNoise =>
      'High noise floor: weak signals are hard to copy — narrow the bandwidth, reduce RF gain, use narrow modes if needed';

  @override
  String hfTipBandGood(String b) {
    return '$b is open: favour this band for calling right now';
  }

  @override
  String hfTipBandPoor(String b) {
    return '$b is poor: try another band, or wait for the sunrise/sunset gray line';
  }

  @override
  String get weatherCurLoc => 'Current location';

  @override
  String get weatherNoLoc =>
      'No location yet — enable location in My Station to view weather';

  @override
  String get weatherUnavail => 'Weather service unavailable';

  @override
  String get weatherDataFail => 'Failed to fetch weather data';

  @override
  String get weatherConnFail => 'Weather service connection failed';

  @override
  String get weatherCloud => 'Cloud';

  @override
  String get weatherDew => 'Dew pt';

  @override
  String get weatherHumidity => 'Humidity';

  @override
  String get weatherWindDir => 'Wind dir';

  @override
  String get weatherWindScale => 'Wind';

  @override
  String get weatherWindSpeed => 'Wind spd';

  @override
  String get weatherPressure => 'Pressure';

  @override
  String get weatherVis => 'Visibility';

  @override
  String get weatherPrecip => 'Precip.';

  @override
  String weatherFeels(String v) {
    return 'Feels $v°';
  }

  @override
  String weatherObserved(String t) {
    return 'Observed $t';
  }

  @override
  String get hamTitle => 'Ham radio tips';

  @override
  String get hamNoData =>
      'Once weather is loaded, tips on antenna setup, operating and lightning safety will appear';

  @override
  String get hamStorm1 =>
      'Thunderstorm: do NOT set up or operate antennas outdoors! Disconnect feed lines to avoid lightning surge damage';

  @override
  String get hamStorm2 =>
      'If already set up, take it down promptly; switch to indoor repeater / HF listening and keep gear dry';

  @override
  String get hamRain =>
      'Precipitation: bring rain covers / dry boxes, seal connectors with tape or heat-shrink, keep feed lines drained';

  @override
  String get hamCold =>
      'Cold / snow: Li-ion capacity drops — carry spare batteries kept warm; watch SWR if ice forms on antennas';

  @override
  String hamWind(String w) {
    return 'Wind $w: guy and secure antennas firmly; lower beams / long wires when packing up';
  }

  @override
  String hamHot(String t) {
    return 'Heat $t°C: stay hydrated; avoid long full-power transmissions that overheat your gear';
  }

  @override
  String hamHumid(String h) {
    return 'Humidity $h%: moisture hurts insulation and antenna efficiency; more VHF/UHF loss; keep connectors rust-free';
  }

  @override
  String hamFog(String v) {
    return 'Low visibility ($v km): drive carefully; fog can create ducts — try distant VHF/UHF contacts';
  }

  @override
  String get hamGood =>
      'Great weather for operating! Try repeaters / simplex on VHF-UHF; HF ionosphere shifts in the evening';

  @override
  String hamWindExtra(String w) {
    return 'Wind $w: still guy the antenna and stay safe in the field';
  }

  @override
  String get hamStorm3 =>
      'Lightning approaching: disconnect the antenna feedline from your rig, move it outdoors to a ground rod to bleed static, switch off and unplug mains power so surges cannot enter via AC or LAN; do not use outdoor antennas or corded phones';

  @override
  String get hamStorm4 =>
      'Static crashes (QRN) surge around thunderstorms and HF noise floor rises; wait about 30 minutes after lightning stops before raising antennas and transmitting again';

  @override
  String get hamExtreme =>
      'Torrential/extreme rain: watch for flash floods, standing water and rockfall — never set up on riverbanks or low ground; add a drip loop where the feedline enters the wall';

  @override
  String hamGale(String w) {
    return 'Wind force $w: do NOT climb towers or masts! Lower or lay down Yagis and long wires, and check guy ropes, anchors and mast stays';
  }

  @override
  String get hamIce =>
      'Ice on antennas and feedlines raises SWR and adds ice loading: do not force full power, first check guy tension and wait until ice melts before normal operation';

  @override
  String get hamFrost =>
      'Below 0℃: lithium battery capacity drops sharply — keep spares warm in a pocket; guard against frostbite on hands and face, carry hand warmers';

  @override
  String get hamHeat2 =>
      'Heat makes PAs and PSUs derate: lower power, shorten continuous transmissions and make sure there is proper ventilation';

  @override
  String get hamDust =>
      'Dust storm: fine sand in connectors and insulators causes leakage and noise — use dust caps; dry friction builds static, so ensure a good ground bleed';

  @override
  String get hamAir =>
      'Poor air quality: wear a mask outdoors and limit exertion; pollution films on antenna insulators add leakage noise, so clean the antenna afterwards';

  @override
  String hamDew(String d) {
    return 'Dew point spread only $d℃ — air is near saturation: gear and feedlines may condense moisture; let equipment warm up and dry before powering on to avoid shorts';
  }

  @override
  String hamUV(String u) {
    return 'UV index $u (high): protect yourself from sunburn during field work — long exposure also ages coax jackets and cable ties quickly';
  }

  @override
  String hamLowPressure(String p) {
    return 'Low pressure ($p hPa): weather is becoming unsettled — for long field sessions keep an escape route and watch nearby warnings';
  }

  @override
  String hamHighPressure(String p) {
    return 'High, steady pressure ($p hPa): inversions form easily and VHF/UHF tropospheric ducting is possible — try beyond-line-of-sight direct or repeater contacts';
  }

  @override
  String get hamGrayLine =>
      'You are in the sunrise/sunset grey line: 20/40m HF propagation peaks now — the golden window for long-haul DX';

  @override
  String get hamNight =>
      'D-layer fades at night: 80/40m absorption drops with lower noise — great for regional and nighttime long-distance work';

  @override
  String get hamRainFade =>
      'Heavier rain causes rain fade above 1.2GHz: for microwave and EME work, drop to a lower band or wait for the rain to ease';

  @override
  String get hamShower =>
      'Showers come and go quickly: bring a rain cover, watch the cloud movement, and stop transmitting before removing the feedline';

  @override
  String get hamLevelDanger => 'Safety';

  @override
  String get hamLevelWarn => 'Caution';

  @override
  String get hamLevelGood => 'Propagation';

  @override
  String get hamLevelTip => 'Tip';

  @override
  String hamMore(String n) {
    return 'Show all $n tips';
  }

  @override
  String get hamLess => 'Collapse';

  @override
  String get weatherForecast3 => '3-Day Forecast';

  @override
  String get weatherDaily15 => 'View 15-day weather';

  @override
  String get weatherDaily15Title => '15-Day Weather Trend';

  @override
  String get weatherToday => 'Today';

  @override
  String get weatherTomorrow => 'Tomorrow';

  @override
  String get weatherDayAfter => 'Day after';

  @override
  String weatherWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': 'Mon',
      '2': 'Tue',
      '3': 'Wed',
      '4': 'Thu',
      '5': 'Fri',
      '6': 'Sat',
      '7': 'Sun',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get weatherSunrise => 'Sunrise';

  @override
  String get weatherSunset => 'Sunset';

  @override
  String get weatherUV => 'UV';

  @override
  String get weatherDetails => 'Details';

  @override
  String get weatherAQIPrimary => 'Primary';

  @override
  String get airExcellent => 'Excellent';

  @override
  String get airGood => 'Good';

  @override
  String get airModerate => 'Light pollution';

  @override
  String get airUnhealthy => 'Moderate pollution';

  @override
  String get airVeryUnhealthy => 'Heavy pollution';

  @override
  String get airHazardous => 'Severe pollution';

  @override
  String get weatherAir => 'AQI';

  @override
  String get issStation => 'ISS';

  @override
  String get applyStationFilter => 'Apply station filter to map';

  @override
  String get stationFilterOn => 'Filtered by station panel';

  @override
  String get stationList => 'Stations';

  @override
  String get statsPanel => 'Statistics';

  @override
  String get statsOverview => 'System overview';

  @override
  String get statsTotalRx => 'Packets RX';

  @override
  String get statsTotalTx => 'Packets TX';

  @override
  String get statsRate => 'Rate';

  @override
  String statsPerMin(String n) {
    return '$n/min';
  }

  @override
  String get statsStationsTotal => 'Stations';

  @override
  String get statsCap => 'Capacity';

  @override
  String get statsConn => 'Link';

  @override
  String get statsConnected => 'Connected';

  @override
  String get statsDisconnected => 'Offline';

  @override
  String get statsMyGrid => 'My grid';

  @override
  String get statsAprslocusUsers => 'APRSlocus users';

  @override
  String get statsFarthest => 'Farthest';

  @override
  String get statsStatusDist => 'Status breakdown';

  @override
  String get statsTypeDist => 'Type breakdown';

  @override
  String get statsGridDist => 'Grid square breakdown';

  @override
  String get statsGridHint => 'Stations per Maidenhead field (4 chars), ranked';

  @override
  String statsGridCount(String n) {
    return '$n grids';
  }

  @override
  String get statsGridEmpty => 'No station positions yet';

  @override
  String get statsDeviceDist => 'Device classes';

  @override
  String get statsOther => 'Other metrics';

  @override
  String get statsAvgSpeed => 'Avg speed';

  @override
  String get statsLastHeard => 'Last heard';

  @override
  String get statsPackets => 'Packets (recent)';

  @override
  String get statsNoData => 'No data';

  @override
  String get noStationsFiltered => 'No stations match the current filter';

  @override
  String get noStationsFilteredHint =>
      'The filter or receive range is too narrow. Clear the filter to retry; the receive range lives in Settings.';

  @override
  String get clearStationFilter => 'Clear filter';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get activeConditions => 'Active conditions';

  @override
  String get statsMovingCount => 'Moving';

  @override
  String get statsOnlineRate => 'Online rate';

  @override
  String get statsGridCountLabel => 'Grid squares';

  @override
  String get maxPackets => 'Packet history limit';

  @override
  String get maxPacketsTip =>
      'How many packets to keep on the packets page (default 2000; higher uses more memory)';

  @override
  String get maxTrackPts => 'Track point limit';

  @override
  String get maxTrackPtsTip =>
      'Track points kept per station (default 300; decides how far back a movement track can reach; a point is only stored after 20 m of movement)';

  @override
  String get onlineWindow => 'Online window (minutes)';

  @override
  String get onlineWindowTip =>
      'A station with no report for longer than this is treated as offline (default 5 minutes)';

  @override
  String get chatRecords => 'Chat history';

  @override
  String get chatRecordsCleared => 'Chat history cleared';

  @override
  String get deviceCat => 'Device';

  @override
  String get deviceCatDesc => 'Sources · links · iGate';

  @override
  String get deviceSettings2 => 'Device settings';

  @override
  String get deviceSettingsSubtitle => 'Connect your radio equipment';

  @override
  String get underConstruction => 'Under construction — not open yet';

  @override
  String get underConstructionHint =>
      'This feature is still being built. Please stay tuned.';

  @override
  String get storageLimit => 'Data limits';

  @override
  String get storageLimitSubtitle => 'How much data to keep locally';

  @override
  String get connectionCard2 => 'APRS-IS connection';

  @override
  String get immersiveMap => 'Immersive map';

  @override
  String get immersiveMapTip =>
      'Navigation style: centered on you, heading-up, corner HUD';

  @override
  String get headingUp => 'Heading up';

  @override
  String get northUp => 'North up';

  @override
  String get followMe => 'Follow me';

  @override
  String get beaconCountdown => 'Next beacon';

  @override
  String get beaconOff => 'off';

  @override
  String get unlocated => 'No fix';

  @override
  String get platform => 'Platform';

  @override
  String get nearbyStations => 'Nearby stations';

  @override
  String get honorWall => 'Honors';

  @override
  String get accountHonors => 'Account honors';

  @override
  String get achievementsSection => 'Achievements';

  @override
  String get notLit => 'Not yet';

  @override
  String honorCriteriaLine(String c) {
    return 'How to earn: $c';
  }

  @override
  String get badgeFallback => 'Badge';

  @override
  String honoredBadges(String n, String m) {
    return '$n/$m badges unlocked';
  }

  @override
  String achievementsProgress(String n, String m) {
    return '$n/$m achievements';
  }

  @override
  String get beaconNotConnected => 'Not connected';

  @override
  String get beaconSendRejected => 'Position beacon could not be sent';

  @override
  String beaconRecordedLocally(String grid) {
    return 'Position beacon recorded locally · Grid $grid';
  }

  @override
  String beaconQueuedForRadio(String grid) {
    return 'Position beacon queued for radio transmission · Grid $grid';
  }

  @override
  String get beaconWaitingFix => 'Waiting for fix';

  @override
  String get beaconNeedConfirm => 'Confirm to report';

  @override
  String get reportStartNow => 'Start reporting';

  @override
  String get beaconSoon => 'Due now';

  @override
  String beaconNextIn(String s) {
    return 'Next report in $s';
  }

  @override
  String get beaconImminent => 'Reporting now…';

  @override
  String get notifConnected => 'Connected';

  @override
  String get notifConnecting => 'Connecting';

  @override
  String get notifDisconnected => 'Disconnected';

  @override
  String notifIcomLanConnected(String name) {
    return '$name connected';
  }

  @override
  String notifIcomLanDisconnected(String name) {
    return '$name disconnected';
  }

  @override
  String notifOnline(String n) {
    return '$n online';
  }

  @override
  String notifRx(String n) {
    return 'RX $n';
  }

  @override
  String notifBeacon(String v) {
    return 'Beacon $v';
  }

  @override
  String get selectAll => 'Select all';

  @override
  String get deselectAll => 'Deselect all';

  @override
  String selectedCount(int n) {
    return '$n selected';
  }

  @override
  String deleteSelected(int n) {
    return 'Delete ($n)';
  }

  @override
  String deleteSelectedConfirm(int n) {
    return 'Delete the $n selected chats? This cannot be undone.';
  }

  @override
  String get chatManageHint => 'Tap a chat to select; long-press also selects';

  @override
  String conversationsDeleted(int n) {
    return 'Deleted $n chats';
  }

  @override
  String get stationActions => 'Station actions';

  @override
  String get deleteStation => 'Delete station';

  @override
  String deleteStationConfirm(String name) {
    return 'Delete station $name? It will be removed from the station list and will reappear if its packets are received again.';
  }

  @override
  String get unfavorite => 'Remove from favorites';

  @override
  String get copyCallsign => 'Copy callsign';

  @override
  String get callsignCopied => 'Callsign copied';

  @override
  String get stationDeleted => 'Station deleted';

  @override
  String get exportAdif => 'Export ADIF';

  @override
  String get exportAdifDesc =>
      'Export conversations as an ADIF log file, importable into Log4OM, N3FJP and similar';

  @override
  String get export => 'Export';

  @override
  String get adifHint =>
      'Each record contains only the callsign and the first message time (UTC); mode and band are omitted';

  @override
  String get adifNoSelection => 'Select at least one conversation to export';

  @override
  String adifExported(int n) {
    return 'Exported $n records';
  }

  @override
  String get adifExportDone => 'Export complete';

  @override
  String get adifExportFailed =>
      'Export failed — check storage permission or free space';

  @override
  String adifSavedTo(String path) {
    return 'Saved to: $path';
  }

  @override
  String get adifCopyPath => 'Copy path';

  @override
  String get adifPathCopied => 'Path copied';

  @override
  String get chatShortLabel => 'Chat';

  @override
  String get adifLogFile => 'Export chats as a log file';

  @override
  String get adifOptions => 'Export options';

  @override
  String get adifMode => 'Mode (MODE)';

  @override
  String get adifNotWritten => 'Omit';

  @override
  String get adifModePkt => 'PKT (packet, recommended)';

  @override
  String get adifModeFm => 'FM (voice)';

  @override
  String get adifModeData => 'DATA (data)';

  @override
  String get adifSubModeAprs => 'Add SUBMODE=APRS';

  @override
  String get adifBand => 'Band (BAND)';

  @override
  String get adifStripSsid => 'Write base callsign only (drop -SSID)';

  @override
  String get adifPreview => 'Preview (record to be written)';

  @override
  String get adifModeRequiredHint =>
      'Most logbooks (including QRZ) require MODE; records without it are rejected';

  @override
  String get adifFreq => 'Frequency (FREQ)';

  @override
  String get adifFreqHint => 'In MHz; leave blank to omit';

  @override
  String get adifFreqInvalid => 'Enter a number in MHz, e.g. 144.640';

  @override
  String get sysTitle => 'System status';

  @override
  String get sysLinkOff => 'Off';

  @override
  String sysRx(String n) {
    return 'Rx $n';
  }

  @override
  String sysTx(String n) {
    return 'Tx $n';
  }

  @override
  String sysBeacon(String t) {
    return 'Beacon $t';
  }

  @override
  String sysStations(String n) {
    return 'Stations $n';
  }

  @override
  String get sysFixOk => 'Located';

  @override
  String get sysLinkAudio => 'Audio';

  @override
  String get sysEmpty =>
      'Open APRSlocus and connect to see your station status here';

  @override
  String get backupTitle => 'Backup & restore';

  @override
  String get backupSubtitle => 'Export or import settings and data';

  @override
  String get backupEntryDesc => 'Pack settings and data into a JSON file';

  @override
  String get backupDesc =>
      'The backup is a JSON file you can restore after switching or reinstalling. Import overwrites per group and cannot be undone.';

  @override
  String get backupExport => 'Export backup';

  @override
  String get backupExportDesc =>
      'Pick what to include, then save to a file or copy as text';

  @override
  String get backupExportToFile => 'Save to file';

  @override
  String get backupCopyJson => 'Copy to clipboard';

  @override
  String get backupExportDone => 'Backup exported';

  @override
  String get backupExportFailed =>
      'Export failed — check storage permission or free space';

  @override
  String get backupCopyDone => 'Backup copied to clipboard';

  @override
  String backupSavedTo(String path) {
    return 'Saved to: $path';
  }

  @override
  String get backupCatSettings => 'Settings';

  @override
  String get backupCatSettingsDesc =>
      'Station, beacon, map, filters, sources, server, track history';

  @override
  String get backupCatStations => 'Stations & contacts';

  @override
  String get backupCatStationsDesc =>
      'Favourites, manual contacts and their notes';

  @override
  String get backupCatMessages => 'Messages';

  @override
  String get backupCatMessagesDesc => 'Direct messages and read positions';

  @override
  String get backupCatChats => 'Group chats';

  @override
  String get backupCatChatsDesc => 'Groups, members and read state';

  @override
  String get backupCatTranslate => 'Translation settings';

  @override
  String get backupCatTranslateDesc =>
      'Providers, keys and language preferences';

  @override
  String get backupCatHonors => 'Achievements & honours';

  @override
  String get backupCatHonorsDesc => 'Unlocks, counters and default badge';

  @override
  String backupItems(int n) {
    return '$n items';
  }

  @override
  String get backupSelectAll => 'Select all';

  @override
  String get backupNoSelection => 'Select at least one group';

  @override
  String get backupImport => 'Import backup';

  @override
  String get backupImportDesc => 'Choose a backup JSON file exported earlier';

  @override
  String get backupPickFile => 'Choose backup file';

  @override
  String get backupPaste => 'Paste from clipboard';

  @override
  String get backupPasteEmpty => 'No text in the clipboard';

  @override
  String get backupPreview => 'Backup contents';

  @override
  String backupFromVersion(String v) {
    return 'From version $v';
  }

  @override
  String backupExportedAt(String t) {
    return 'Exported $t';
  }

  @override
  String get backupImportSelected => 'Import selected';

  @override
  String get backupImportConfirmTitle => 'Import this backup?';

  @override
  String get backupImportConfirm =>
      'The selected groups will be overwritten and this cannot be undone. Consider exporting a backup of the current data first.';

  @override
  String backupImported(int n) {
    return 'Imported $n items';
  }

  @override
  String backupSkipped(int n) {
    return 'Skipped $n unknown entries';
  }

  @override
  String get backupImportNothing =>
      'The backup has no data for the selected groups';

  @override
  String get backupRestartTitle => 'Import complete';

  @override
  String get backupRestartHint =>
      'Data is saved; restart the app for everything to take effect (achievements, translation, server connection).';

  @override
  String get backupRestartNow => 'Quit app';

  @override
  String get backupLater => 'Later';

  @override
  String get backupSecurityTip =>
      'The backup contains your callsign, server passcode and API keys — keep it safe.';

  @override
  String get backupWebHint =>
      'On the web, use “copy to clipboard / paste from clipboard”.';

  @override
  String get backupErrNotJson => 'The file is not valid JSON';

  @override
  String get backupErrNotBackup => 'This is not an APRSlocus backup file';

  @override
  String get backupErrSchemaNewer =>
      'The backup comes from a newer APRSlocus — update the app first';

  @override
  String get backupErrEmpty => 'The backup contains nothing to import';

  @override
  String get backupErrTooLarge =>
      'The backup is larger than 32 MB and cannot be read';

  @override
  String get backupErrRead => 'Could not read the backup file';

  @override
  String get backupErrUnsupported =>
      'Picking files is not supported here — paste from the clipboard instead';

  @override
  String get themeTitle => 'Theme';

  @override
  String get themeEntryDesc => 'Custom colours, icons and text';

  @override
  String get themeSubtitle =>
      'Make the colours, icons and common labels your own';

  @override
  String get themePresets => 'Presets & my themes';

  @override
  String get themePresetTag => 'preset';

  @override
  String get themeActive => 'In use';

  @override
  String get themePresetDefault => 'Default';

  @override
  String get themePresetOcean => 'Ocean';

  @override
  String get themePresetForest => 'Forest';

  @override
  String get themePresetMidnight => 'Midnight';

  @override
  String get themePresetSunset => 'Sunset';

  @override
  String get themePresetContrast => 'High contrast';

  @override
  String get themeBuiltinHint =>
      'Presets cannot be edited — copy one to your themes first';

  @override
  String get themeColors => 'Colours';

  @override
  String get themeColorsDesc =>
      'Overwrite colours individually; untouched ones stay default';

  @override
  String get themeRadius => 'Card corner radius';

  @override
  String get themeRadiusDesc =>
      'Applies to cards and inputs (small badges are unaffected)';

  @override
  String get themeIcons => 'Icons';

  @override
  String get themeIconsDesc => 'Replace the tab bar and settings entries icons';

  @override
  String get themeTexts => 'Text';

  @override
  String get themeTextsDesc =>
      'Overwrite common labels (buttons and error messages are deliberately excluded so the UI stays operable)';

  @override
  String get themeNew => 'New theme';

  @override
  String get themeDuplicate => 'Copy to my themes';

  @override
  String get themeRename => 'Rename';

  @override
  String get themeDelete => 'Delete theme';

  @override
  String themeDeleteConfirm(String name) {
    return 'Delete the theme “$name”? This cannot be undone.';
  }

  @override
  String get themeReset => 'Reset';

  @override
  String get themeResetAll => 'Reset this theme';

  @override
  String get themeSaved => 'Theme saved';

  @override
  String get themeNameHint => 'Theme name';

  @override
  String get themePickColor => 'Pick a colour';

  @override
  String get themePickIcon => 'Pick an icon';

  @override
  String get themePickIconSearch => 'Search icon names';

  @override
  String get themeEditText => 'Edit text';

  @override
  String get themeTextHint => 'Leave empty to reset';

  @override
  String get themeIconImport => 'Import an image';

  @override
  String get themeIconImportHint => 'PNG/JPG/WebP/GIF/BMP/SVG, up to 2 MB';

  @override
  String themeIconImportDone(String name) {
    return 'Icon imported: $name';
  }

  @override
  String get themeIconWebHint =>
      'Importing images is not available on the web — use the built-in icon library';

  @override
  String get themeIconErrFormat =>
      'Unsupported image format (PNG/JPG/WebP/GIF/BMP/SVG)';

  @override
  String get themeIconErrTooLarge =>
      'The image is larger than 2 MB — please compress it';

  @override
  String get themeIconErrFailed => 'Could not import the icon';

  @override
  String get themeIconErrUnsupported =>
      'Importing images is not supported on this platform';

  @override
  String get themeIo => 'Import & export';

  @override
  String get themeIoDesc =>
      'A theme is JSON text — shareable and hand-editable';

  @override
  String get themeExport => 'Export this theme';

  @override
  String get themeExportAll => 'Export all themes';

  @override
  String get themeImport => 'Import themes';

  @override
  String get themeImportPaste => 'Import from clipboard';

  @override
  String themeImportDone(int n) {
    return 'Imported $n themes';
  }

  @override
  String get themeErrNotJson => 'The file is not valid JSON';

  @override
  String get themeErrNotTheme => 'This is not an APRSlocus theme file';

  @override
  String get themeErrSchemaNewer =>
      'The theme comes from a newer APRSlocus — update the app first';

  @override
  String get themeErrEmpty => 'The file contains no usable theme';

  @override
  String get themeFixedPrimary =>
      'The active theme pins the primary colour — change it on the Theme page';

  @override
  String get themeTokenPrimary => 'Primary';

  @override
  String get themeTokenSurface => 'Card surface';

  @override
  String get themeTokenBackground => 'Page background';

  @override
  String get themeTokenBackgroundSoft => 'Secondary background';

  @override
  String get themeTokenTextPrimary => 'Primary text';

  @override
  String get themeTokenTextSecondary => 'Secondary text';

  @override
  String get themeTokenTextMuted => 'Muted text';

  @override
  String get themeTokenDivider => 'Divider';

  @override
  String get themeTokenSuccess => 'Success / online';

  @override
  String get themeTokenWarning => 'Warning';

  @override
  String get themeTokenDanger => 'Danger / offline';

  @override
  String get themeTokenInfo => 'Info / accent';

  @override
  String get themeBg => 'Background image';

  @override
  String get themeBgDesc =>
      'Use an image as the app backdrop; cards turn translucent automatically';

  @override
  String get themeBgPick => 'Choose image';

  @override
  String get themeBgReplace => 'Replace image';

  @override
  String get themeBgRemove => 'Remove background';

  @override
  String get themeBgOpacity => 'Opacity';

  @override
  String get themeBgOpacityDesc =>
      'Also sets the veil strength: higher shows more image and risks unreadable text';

  @override
  String get themeBgBlur => 'Blur';

  @override
  String get themeBgBlurDesc =>
      'Blurring removes photo detail so text on top stays legible';

  @override
  String get themeBgFit => 'Fill mode';

  @override
  String get themeBgFitCover => 'Cover';

  @override
  String get themeBgFitContain => 'Contain';

  @override
  String get themeBgFitStretch => 'Stretch';

  @override
  String get themeBgFitTile => 'Tile';

  @override
  String get themeBgNone => 'Not set';

  @override
  String get themeBgErrTooLarge =>
      'The background is larger than 8 MB — compress it first (icons are capped at 2 MB)';

  @override
  String get themeBgLocalOnly =>
      'The image stays on this device: the theme file records only a reference, not the image, so anyone you share it with sees the theme without a background.';

  @override
  String get themeBgDisabledHint =>
      'This theme has no background image; the backdrop is a solid colour';

  @override
  String get themeExportWithImages => 'Include images in the export';

  @override
  String themeExportWithImagesHint(String size) {
    return 'The export will carry the images themselves (about $size), so the recipient sees the same background and icons. The file is then no longer hand-editable.';
  }

  @override
  String get themeExportNoImages =>
      'This theme references no images; the export contains only colours and text';

  @override
  String get themeExportClipboardTooBig =>
      'The images are too large for the clipboard — use \"Export all themes\" to save a file instead';

  @override
  String themeImportImagesSkipped(int n) {
    return '$n image(s) were not imported (too large or unsupported)';
  }

  @override
  String get backupThemeImagesHint =>
      'The backup will embed the images your themes use. Without them, a restored theme falls back to built-in icons.';

  @override
  String get backupThemeImagesOff =>
      'Images excluded: a smaller backup, but a restored theme will be missing its background and custom icons';

  @override
  String get themeSurface => 'Card surface';

  @override
  String get themeSurfaceDesc =>
      'With a background image, how translucent cards should be';

  @override
  String get themeSurfaceAlpha => 'Opacity (lower is more see-through)';

  @override
  String get themeSurfaceAlphaDesc =>
      'Around 0.85 keeps coverage while showing the backdrop; below 0.6 text starts to smear';

  @override
  String get themeSurfaceNoBg =>
      'No background image is set, so this has no visible effect yet';

  @override
  String get themeLayout => 'Density & font';

  @override
  String get themeLayoutDesc =>
      'Affects card and input padding only, not every spacing';

  @override
  String get themeDensity => 'Density';

  @override
  String get themeDensityCompact => 'Compact';

  @override
  String get themeDensityNormal => 'Normal';

  @override
  String get themeDensityComfortable => 'Comfortable';

  @override
  String get themeDensityHint =>
      'This changes card padding; if something looks unchanged, its spacing is fixed individually';

  @override
  String get themeFont => 'Font';

  @override
  String get themeFontDefault => 'System default';

  @override
  String get themeFontSystem => 'System UI font';

  @override
  String get themeFontMono => 'Monospace';

  @override
  String get themeFontHint =>
      'Uses system-installed fonts only; if one is missing it falls back automatically (no tofu boxes)';

  @override
  String get themeTabs => 'Accent colours';

  @override
  String get themeTabsDesc =>
      'The entry-card gradient, and a per-tab accent colour';

  @override
  String get themeUniformAccent => 'Unify entry-card colours';

  @override
  String get themeAccentFrom => 'Gradient start';

  @override
  String get themeAccentTo => 'Gradient end';

  @override
  String get themeOverridden => 'Custom';

  @override
  String get themeFollowsPrimary => 'Follows primary';

  @override
  String get themeBgAlign => 'Alignment';

  @override
  String get themeAlignCenter => 'Center';

  @override
  String get themeAlignTop => 'Top';

  @override
  String get themeAlignBottom => 'Bottom';

  @override
  String get themeAlignLeft => 'Left';

  @override
  String get themeAlignRight => 'Right';

  @override
  String get themeAlignTopLeft => 'Top left';

  @override
  String get themeAlignTopRight => 'Top right';

  @override
  String get themeAlignBottomLeft => 'Bottom left';

  @override
  String get themeAlignBottomRight => 'Bottom right';

  @override
  String get themeBgScale => 'Scale';

  @override
  String get themeBgScaleDesc =>
      '1.0 = original size; zoom in to show only part of the image';

  @override
  String get themeAuthor => 'Author';

  @override
  String get themeDescription => 'Description';

  @override
  String get themeSkinInfo => 'Skin info';

  @override
  String get themeSkinInfoDesc => 'Both travel with the skin when you share it';

  @override
  String get themeAuthorHint => 'Your callsign or nickname';

  @override
  String get themeDescHint => 'One line about this skin';

  @override
  String get themePreviewSwatches => 'Preview swatches';

  @override
  String get themePresetGraphite => 'Graphite';

  @override
  String get themePresetSakura => 'Sakura';

  @override
  String get themePresetTerminal => 'Terminal';

  @override
  String get themePresetAmber => 'Amber';

  @override
  String get sysRecentLabel => 'Last heard';

  @override
  String get audioWavImportAction => 'Choose WAV file';

  @override
  String get audioWavExportToDownloads => 'Export to Downloads';

  @override
  String audioWavSavedTo(String path) {
    return 'Saved to $path';
  }

  @override
  String get audioWavCopyPath => 'Copy path';

  @override
  String get audioWavPathCopied => 'Path copied';

  @override
  String get audioWavCanceled => 'Cancelled';

  @override
  String get audioWavVerifyFailed =>
      'Self-check failed: the generated audio does not decode back';

  @override
  String get audioWavMobileHint =>
      'Android cannot write arbitrary paths: the file goes to Downloads/APRSlocusAudio — copy it to a PC for Direwolf or a radio';

  @override
  String get audioWavPickHint => 'On desktop, enter the WAV path below';

  @override
  String get audioTxLevel => 'TX level';

  @override
  String get audioTxLevelTip =>
      'Before transmitting the media volume is raised to maximum and the mic is paused; a peak that is too low or clipped means the other side cannot decode';

  @override
  String audioTxPeak(int p, String sec, int flags) {
    return 'Peak $p% · ${sec}s · preamble $flags flags';
  }

  @override
  String get audioTxLevelClip =>
      'Clipped: lower the output amplitude below 0.8 (clipping adds harmonics)';

  @override
  String get audioTxLevelLow =>
      'Low level: the other side may not decode — raise amplitude and device volume';

  @override
  String get audioWiringHint =>
      'Use an audio cable to the radio (headphone out → data/mic jack). Phone speakers roll off badly at 2200 Hz, so acoustic coupling rarely decodes. If the far end is Direwolf, first verify with the exported WAV: if that decodes, the problem is the audio path, not the protocol';

  @override
  String packetLimitRf(int bytes, int max) {
    return 'Packet $bytes B · RF frame limit $max B';
  }

  @override
  String packetLimitIs(int bytes) {
    return 'Packet $bytes B · APRS-IS line limit 512 B';
  }

  @override
  String get packetTcpipWarning =>
      'Contains TCPIP*: it is stripped on RF (that path belongs to APRS-IS)';

  @override
  String packetSent(String line) {
    return 'Handed to the link: $line';
  }

  @override
  String packetSendFailed(String err) {
    return 'Not sent: $err';
  }

  @override
  String get tncSerialBaud => 'Serial baud rate (bd)';

  @override
  String get tncSerialBaudTip =>
      'A USB serial cable and the radio data port must agree on the speed, otherwise not a single byte gets through. Common values: 9600 / 19200 / 38400 / 57600 / 115200. Bluetooth SPP has no baud rate, so this is ignored for Bluetooth devices.';

  @override
  String get tncSerialBaudHint =>
      'The new speed takes effect after reconnecting (sending the parameters reconnects once automatically)';

  @override
  String get tncSerialBaudBluetooth =>
      'A Bluetooth device is bound: Bluetooth SPP has no baud rate, so this setting has no effect';

  @override
  String get uiMaterial => 'UI material';

  @override
  String get uiMaterialDesc =>
      'Make cards, bars and dialogs translucent, with a real blur behind them';

  @override
  String get uiMaterialOff => 'Off (solid)';

  @override
  String get uiMaterialOffDesc => 'Solid surfaces, exactly as before';

  @override
  String get uiMaterialGlass => 'Frosted glass';

  @override
  String get uiMaterialGlassDesc =>
      'More transparent with a stronger blur — like Windows 11 Acrylic';

  @override
  String get uiMaterialMica => 'Mica';

  @override
  String get uiMaterialMicaDesc =>
      'More solid with a lighter blur and a tint of your accent colour — like Windows 11 Mica';

  @override
  String get uiMaterialHint =>
      'The material only affects the app\'s own surfaces (cards, bars, dialogs, map overlays) — it is not window transparency. Blur costs GPU time, so on older devices it may feel less smooth than Off.';

  @override
  String get uiMaterialBgHint =>
      'This theme uses a background image, so the material adds no backdrop of its own and only frosts the bars and overlays.';

  @override
  String get uiMaterialPreview => 'Preview';

  @override
  String get uiLayout => 'UI layout';

  @override
  String get uiLayoutDesc =>
      '2.0 uses the map as the base of the whole UI, with the other pages in a draggable card at the bottom';

  @override
  String get uiLayoutClassic => 'Classic layout (1.0)';

  @override
  String get uiLayoutClassicDesc =>
      'Side rail on wide screens, bottom navigation on narrow ones — exactly as before';

  @override
  String get uiLayoutSheet => 'Map-first (2.0)';

  @override
  String get uiLayoutSheetDesc =>
      'The map stays full-screen; stations / messages / packets / settings live in a draggable card below — swipe up or tap the handle to expand';

  @override
  String get uiLayoutHint =>
      'Takes effect immediately; both layouts keep their own settings. Map controls move up automatically as the card collapses';

  @override
  String get linkNotConnected => 'Not connected';

  @override
  String get linkTapForSettings => 'Tap to open server settings';

  @override
  String get uiMaterialGlassFull => 'Full frosted glass';

  @override
  String get uiMaterialGlassFullDesc =>
      'The most transparent and the blurriest, **including the small widgets** (map tool buttons, legend, hint pills) — the heaviest look, and the heaviest on the GPU';

  @override
  String get posAccuracy => 'Position accuracy';

  @override
  String get locationStill => 'Stationary';

  @override
  String get dataSourceAudioShort => 'Audio';

  @override
  String get historyTracks => 'Track history';

  @override
  String get historyTracksDesc =>
      'Records your own speed and distance by day, saved on this device';

  @override
  String get historyEmpty =>
      'No track history yet. It is recorded automatically once you start positioning and move.';

  @override
  String get historyTotalDistance => 'Total distance';

  @override
  String get historyMaxSpeed => 'Max speed';

  @override
  String get historyMovingTime => 'Moving time';

  @override
  String get historyPoints => 'Points';

  @override
  String get historyClearDay => 'Delete this day';

  @override
  String get historyCleared => 'Day deleted';

  @override
  String get historyClearAll => 'Clear all track history';

  @override
  String get historyClearAllConfirm =>
      'Clear all track history? This cannot be undone.';

  @override
  String get historyClearedAll => 'All track history cleared';

  @override
  String get sensorAssist => 'Sensor-assisted positioning';

  @override
  String get sensorAssistDesc =>
      'Uses the accelerometer to tell whether you are really moving and the compass to correct the heading at low speed, for more accurate track points (Android only).';

  @override
  String get historyTapDay => 'Tap a day to see the map and replay it';

  @override
  String get historyPlay => 'Play';

  @override
  String get historyPause => 'Pause';

  @override
  String get historyReplay => 'Replay';

  @override
  String get historyFollow => 'Follow';

  @override
  String get locationCoarse => 'Network fix (coarse)';

  @override
  String get locModeNetHint =>
      'Cell and Wi-Fi fixes can be hundreds of metres off. So that the \"me\" marker does not jump around, they are used only after GPS has been stale for 5 minutes; coarse fixes are never written to the track or history, and never trigger an automatic report.';

  @override
  String get tierMinDist => 'Distance (m)';

  @override
  String get tierMinDistHint =>
      'Also beacon after moving this far since the last report; 0 = off (interval only)';

  @override
  String orMoveM(String dist) {
    return 'or $dist m';
  }

  @override
  String get tierMinTurn => 'Turn (degrees)';

  @override
  String get tierMinTurnHint =>
      'Beacon once after turning this far (10–180); 0 = off. Only while moving (heading is noise when parked)';

  @override
  String orTurnDeg(String deg) {
    return 'or $deg°';
  }

  @override
  String get inputTapHint => 'Tap to type';

  @override
  String get callCommentEmpty => 'Not set · tap to type';

  @override
  String get noticeTitle => 'Announcements';

  @override
  String get noticeEmpty => 'No announcements yet';

  @override
  String get noticeLoading => 'Loading…';

  @override
  String get noticeReadMore => 'Read more';

  @override
  String noticeCached(String ago) {
    return 'Cached · $ago';
  }

  @override
  String noticeOfflineCache(String time) {
    return 'Offline copy · $time (updates automatically once online)';
  }

  @override
  String get timeJustNow => 'just now';

  @override
  String get refresh => 'Refresh';

  @override
  String get noticeEntryDesc => 'Latest announcements from the website';

  @override
  String get ossLicenseSection => 'Open source & license';

  @override
  String get creditsSection => 'Credits';

  @override
  String get guideTitle => 'Feature guide';

  @override
  String get guideGotIt => 'Got it';

  @override
  String get guideShowAgain => 'Show this guide again';

  @override
  String get guideHomeTitle => 'Home · map & stations';

  @override
  String get guideHomeBody =>
      'Tap a station for its track and details; the bottom button sends your position (connect first).';

  @override
  String get guideImmersiveTitle => 'Immersive map';

  @override
  String get guideImmersiveBody =>
      'Full-screen station view: pinch to zoom, drag to pan, “follow me” at the bottom-left, back arrow at the top-left.';

  @override
  String get guideMessagesTitle => 'Messages';

  @override
  String get guideMessagesBody =>
      'Type a callsign to start a chat; the top-right menu creates groups and sends bulletins. No replies? Check that you are connected.';

  @override
  String get guideDeviceTitle => 'Devices & data sources';

  @override
  String get guideDeviceBody =>
      'Choose where data comes from (APRS-IS / TNC / sound card) and which link transmits. Pair a Bluetooth TNC in the device sub-page first.';

  @override
  String get guideSettingsTitle => 'Settings';

  @override
  String get guideSettingsBody =>
      'Eight categories: radio, beacon, connection, display, devices, data, advanced, update. Changes take effect immediately.';

  @override
  String get guideOfflineMapTitle => 'Offline maps';

  @override
  String get guideOfflineMapBody =>
      'Select an area and download its tiles so the map keeps working without network. You can pause and resume.';

  @override
  String get guideLogTitle => 'System log';

  @override
  String get guideLogBody =>
      'Every packet and link event is recorded here — the first place to look when something is wrong. Copy the whole log from the top-right.';

  @override
  String get guideBackupTitle => 'Backup & restore';

  @override
  String get guideBackupBody =>
      'Export a settings file and restore it in one tap on a new device. Map tiles and the translation cache are not included.';

  @override
  String get guideExportAdifTitle => 'Export ADIF';

  @override
  String get guideExportAdifBody =>
      'Write the stations you received into an ADIF file for your logging software, with an optional time range and mode.';

  @override
  String get guidePacketsTitle => 'Packets';

  @override
  String get guidePacketsBody =>
      'The raw received and sent frames, useful for checking how a packet was parsed. Tap a row for the full text.';

  @override
  String get guideResetRow => 'Show all feature guides again';

  @override
  String get guideResetTitle => 'Show all feature guides again?';

  @override
  String get guideResetConfirm =>
      'This clears the “already seen” record so the tip card appears once more on each page.';

  @override
  String get guideResetButton => 'Show again';

  @override
  String get guideResetDone => 'Feature guides reset';

  @override
  String get guideStationsTitle => 'Station list';

  @override
  String get guideStationsBody =>
      'Every station you receive is listed here — search, sort and filter by distance. The list and the map share one filter.';

  @override
  String get guideTrackHistoryTitle => 'Track replay';

  @override
  String get guideTrackHistoryBody =>
      'Replay a station’s route for a given day and drag the timeline to go through it leg by leg.';

  @override
  String get guideThemeTitle => 'Theme & interface';

  @override
  String get guideThemeBody =>
      'Change colours, background image, interface material and scale — applied immediately so you can compare on the spot.';

  @override
  String get guideTranslateTitle => 'Translation';

  @override
  String get guideTranslateBody =>
      'Set the target language and the API used to translate chats. Without an API nothing is translated; this page explains what is needed.';

  @override
  String get guideAudioTitle => 'Sound-card TNC';

  @override
  String get guideAudioBody =>
      'Send and receive AFSK frames through the audio output: pick the device, set volume and gain, and use the test tone before connecting.';

  @override
  String get guideTncDeviceTitle => 'Bluetooth TNC';

  @override
  String get guideTncDeviceBody =>
      'Scan and pair your Bluetooth TNC, then pick it as the data source on the links page.';

  @override
  String get guidePkwdwplTitle => 'Waypoints interface';

  @override
  String get guidePkwdwplBody =>
      'Read waypoint sentences from the radio over a serial port (\$PKWDWPL / \$GPWPL): choose the port and baud rate, then remote stations appear on the map.';

  @override
  String get guideMoreInSettings =>
      'You can reopen this later under Settings → Show all feature guides again';

  @override
  String get beaconCoarseFix => 'Network fix · auto beacon paused';

  @override
  String get beaconCoarseHint =>
      'The current fix comes from the network (coarse, often hundreds of metres off) — automatic reports are paused and resume once GPS is back. You can still beacon manually.';

  @override
  String get locationGarmin => 'Garmin LiveTrack';

  @override
  String get hrCardTitle => 'Heart rate';

  @override
  String get hrCardSubtitle =>
      'Bluetooth heart-rate straps (standard HR service), optionally sent with your beacon';

  @override
  String get hrIncludeInBeacon => 'Send heart rate in beacon';

  @override
  String get hrIncludeHint =>
      'Adds HR=nn to the position comment (the common APRS convention; third-party maps show it as a comment). With no reading we send nothing rather than HR=0, which receivers would read as \"pulse 0\" instead of \"not measured\".';

  @override
  String hrConnected(Object name) {
    return 'Connected to $name';
  }

  @override
  String get hrWaitReading =>
      'Waiting for a reading (make sure the strap is snug)';

  @override
  String get hrSearch => 'Scan for heart-rate devices';

  @override
  String get hrScanning => 'Scanning…';

  @override
  String get hrStopScan => 'Stop scanning';

  @override
  String get hrNoDevice =>
      'No heart-rate device found. Make sure the strap is broadcasting (most straps start once the electrodes are worn) and is close to the phone.';

  @override
  String get hrConnect => 'Connect';

  @override
  String get hrDisconnect => 'Disconnect';

  @override
  String get hrForget => 'Forget device';

  @override
  String get hrNotSupported =>
      'Bluetooth heart rate is not available on this platform (available on Android / iOS)';

  @override
  String get hrConflictWithTnc =>
      'That device is used by the TNC / Waypoints Bluetooth link; it cannot be the strap too';

  @override
  String get hrStrapHint =>
      'Any strap broadcasting the standard Heart Rate service (0x180D) works — Polar H10, Garmin HRM, Magene, Coospo. TNC uses classic Bluetooth and heart rate uses BLE, so the two links do not interfere.';

  @override
  String get garminCardTitle => 'Garmin LiveTrack';

  @override
  String get garminCardSubtitle =>
      'Pull your Garmin watch activity in and beacon it';

  @override
  String get garminUrlLabel => 'Share link';

  @override
  String get garminPaste => 'Paste from clipboard';

  @override
  String get garminStart => 'Start tracking';

  @override
  String get garminStop => 'Stop tracking';

  @override
  String get garminRunning => 'Tracking';

  @override
  String garminStats(Object n, Object t) {
    return '$n points forwarded · last update $t';
  }

  @override
  String get garminBadUrl =>
      'That is not a LiveTrack link. Paste the full share URL (with /session/…/token/…)';

  @override
  String get garminNoPoints =>
      'No points yet — the activity may have just started, or the link has expired.';

  @override
  String garminError(Object error) {
    return 'Fetch failed: $error';
  }

  @override
  String get garminHowTo =>
      'How to get the link: in the Garmin Connect app open the activity → Share → pick \"APRSlocus\" (the app registers a system share target) and the link lands here and starts tracking; or copy the link and paste it above.';

  @override
  String get garminSharedToast => 'Garmin share link received';

  @override
  String get garminOpen => 'Open settings';

  @override
  String get garminWebUnsupported =>
      'Not available on the web build (browser CORS); use the Android or Windows build';

  @override
  String get hrForTncNote =>
      'Heart rate uses BLE while TNC uses classic Bluetooth, so both can be connected';

  @override
  String get garminUrlHint => 'livetrack.garmin.com/session/…/token/…';

  @override
  String get beaconGarminSource => 'Beaconing from Garmin LiveTrack';

  @override
  String beaconGarminNext(String s, String hr) {
    return 'Garmin · $s · ❤$hr';
  }

  @override
  String get posSourceLabel => 'Position source';

  @override
  String get hrSourceLabel => 'Heart-rate source';

  @override
  String get ownSourcePhoneGps => 'Phone GPS';

  @override
  String positionBeaconDetail(String grid, String detail) {
    return 'Position beacon · Grid $grid · $detail';
  }

  @override
  String beaconAttachedHr(String hr) {
    return 'HR $hr';
  }

  @override
  String get beaconAttachedNone => 'no heart rate';

  @override
  String get posSourceIdle => 'Not tracking (location off)';

  @override
  String get ownSourceGarminLive => 'Tracking (phone GPS stepped aside)';

  @override
  String get ownSourceGarminStale => 'Link set, but Garmin has no fresh points';

  @override
  String get ownSourceHrIdle => 'Not connected (tap to connect a strap)';

  @override
  String hrLineHr(String hr) {
    return 'HR $hr';
  }

  @override
  String get garminShareNoLink =>
      'No Garmin LiveTrack link found in what was shared';

  @override
  String get hrFromGarmin => 'Heart rate from Garmin LiveTrack (watch)';

  @override
  String get sourceMovedHint =>
      'Radio links (TNC, WLAN radio, audio) are enabled in Settings → Devices';

  @override
  String get posSourcePrecedence =>
      'Priority when several are available: simulated/manual › external GPS module › Garmin (while the watch has live data) › phone GPS';

  @override
  String posSourceUsing(String src) {
    return 'In use now: $src';
  }

  @override
  String get posSrcSim => 'simulated/manual';

  @override
  String get posSrcGarmin => 'Garmin LiveTrack';

  @override
  String get posSrcPhone => 'phone GPS';

  @override
  String get posSrcNone => 'no fix';

  @override
  String get garminNotStarted => 'Not tracking';

  @override
  String get garminAutoFilled => 'Share link filled in automatically';

  @override
  String get garminLinkOk => 'Link is valid';

  @override
  String get beaconForceCoarse => 'Beacon network (coarse) fixes anyway';

  @override
  String get beaconForceCoarseHint =>
      'Off by default: network fixes (cell / Wi-Fi) are often hundreds of metres off, so beaconing them announces a wrong coordinate to everyone. Turn this on only when the device has no GPS (tablet, network-only). Coarse points are still filtered the usual way for the map and track, so those do not get jumpy. Manual \"beacon now\" is unaffected.';

  @override
  String beaconCoarseForced(String s) {
    return 'Network fix (coarse) · $s';
  }

  @override
  String get beaconCoarseForcedNote => 'Beaconing a network (coarse) fix';

  @override
  String get advancedMenu => 'Advanced';

  @override
  String get aprsStatus => 'Standalone status packet';

  @override
  String get aprsStatusHint =>
      'This sends a standalone status packet (starts with `>`, carries no coordinates, and does not move you on aprs.fi) - a different APRS packet type from the comment above. Left empty, the built-in APRSlocus online frame is sent instead.';

  @override
  String get beaconAltLabel => 'Altitude (m, empty = use the fix)';

  @override
  String get beaconAltNone =>
      'Sent with the fix automatically · no altitude yet';

  @override
  String get beaconAltTip =>
      'When set, this manually entered altitude is used (more reliable: on phones without a barometer, indoors, or with network-only positioning the GPS altitude is often unusable). Left empty, the altitude from the fix is used. It is encoded as six zero-padded feet in the /A= extension. This is station altitude - a different quantity from the PHG antenna height below (above average local terrain).';

  @override
  String get beaconAltWillSend => 'Will send:';

  @override
  String get beaconAntHeightLabel => 'Antenna height (ft)';

  @override
  String get beaconGainLabel => 'Gain (dB)';

  @override
  String beaconPhgPreview(String phg) {
    return 'The packet will carry: $phg';
  }

  @override
  String get beaconPhgTip =>
      'Power, antenna height and gain share one PHG data extension: filling any of them encodes and sends all of them (the spec defines it as a single fixed 7-byte field). Power takes the largest step not exceeding the real value: 25 W reports 25, and so does 30 W, because over-reporting inflates your coverage circle. Antenna height is measured above average local terrain - a different quantity from the /A= altitude sent automatically above.';

  @override
  String get beaconPhgOverrideHint =>
      'With PHG set, speed and course (bearing) in the position packet are replaced by PHG and will not be shown.';

  @override
  String get phgTitle => 'PHG antenna';

  @override
  String get phgPower => 'Power';

  @override
  String get phgHeight => 'Height';

  @override
  String get phgGain => 'Gain';

  @override
  String get phgDirection => 'Direction';

  @override
  String get phgOmni => 'Omni';

  @override
  String get beaconPowerLabel => 'Power (W)';

  @override
  String get txButton => 'Transmit';

  @override
  String get txPartPosition => 'position packet';

  @override
  String get txPartStatus => 'status packet';

  @override
  String txSent(String parts) {
    return 'Transmitted: $parts';
  }

  @override
  String txNoFixKeptStatus(String parts) {
    return 'Sent: $parts (no fix yet - the position packet with PHG was not sent)';
  }

  @override
  String connStatusSent(String call) {
    return 'Connected · Status packet sent ($call)';
  }

  @override
  String connTncStatusSent(String arg) {
    return 'TNC connected · status packet sent ($arg)';
  }

  @override
  String connAudioStatusSent(String call) {
    return 'Sent over audio · status packet sent ($call)';
  }

  @override
  String get codeContribution => 'Code contribution';

  @override
  String get historyCharts => 'Charts';

  @override
  String get historyChartsShow => 'Show charts';

  @override
  String get historyChartsHide => 'Hide charts';

  @override
  String get historyChartHr => 'Heart rate';

  @override
  String get historyChartSpeed => 'Speed';

  @override
  String get historyChartDist => 'Distance';

  @override
  String get audioOutDevice => 'Playback device';

  @override
  String get audioInDevice => 'Capture device';

  @override
  String get audioDeviceDefault => 'System default';

  @override
  String get audioDeviceHint => 'Saved. Reconnect the audio link to apply.';

  @override
  String get tncTxSerial => 'TX serial port';

  @override
  String get tncTxSerialDefault => 'Same as RX';

  @override
  String get tncTxSerialHint =>
      'Saved. By default TX shares the RX port; a separate port avoids two handles fighting over one COM port on Windows.';

  @override
  String get beaconBarStyle => 'Beacon status bar';

  @override
  String get beaconBarClassic => 'Classic';

  @override
  String get beaconBarDetailedOption => 'Detailed';

  @override
  String get beaconBarStyleTip =>
      'Classic: one line (status + send now). Detailed: an extra line showing which tier is active, the seconds left, how many metres the distance trigger still needs, and how many degrees the turn trigger still needs — refreshed once a second.';

  @override
  String get beaconBarTierNetwork => 'Network fix · fixed interval';

  @override
  String get beaconBarTierSmart => 'Smart tier';

  @override
  String beaconBarTierSmartFrom(String speed) {
    return 'Smart tier · ≥$speed km/h';
  }

  @override
  String get beaconBarTierFixed => 'Fixed interval';

  @override
  String beaconBarTimeLeft(String time) {
    return 'Time $time';
  }

  @override
  String beaconBarDistLeft(String dist) {
    return 'Distance $dist';
  }

  @override
  String beaconBarTurnLeft(String cur, String need) {
    return 'Turn $cur° / $need°';
  }

  @override
  String beaconBarTurnLowSpeed(String speed) {
    return 'Turn on hold · needs ≥$speed km/h';
  }

  @override
  String beaconBarTurnWait(String time) {
    return 'Turn on hold · ready in $time';
  }

  @override
  String get netSymbol => 'Station icon for network fixes';

  @override
  String get netSymbolHint =>
      'Network fixes can be off by hundreds of metres to kilometres; a distinct icon makes it obvious that the position came from the network. Defaults to following your own symbol.';

  @override
  String get netSymbolFollow => 'Follow my symbol';

  @override
  String get extGpsStandby =>
      'Idle the phone GPS while an external GPS is active';

  @override
  String get extGpsStandbyTip =>
      'While an external GPS (Garmin LiveTrack) is feeding data, stop the phone location to save power; when it goes stale the phone GPS takes over automatically, and the status line and log say so. Turning this off cannot make the position wrong — the external source is already preferred.';

  @override
  String get sponsorEntry => 'Sponsors & thanks';

  @override
  String get sponsorEntryDesc =>
      'The list and how to support (servers and map traffic depend on it)';

  @override
  String get connectingGitHub => 'Connecting to GitHub';

  @override
  String get expandNotes => 'Show all';

  @override
  String get collapseNotes => 'Collapse';

  @override
  String get hrAlarmCard => 'Heart-rate alarm';

  @override
  String get hrAlarmCardSub =>
      'Warn when the reading goes out of range; call or ask nearby stations with one tap';

  @override
  String get hrAlarmEnabled => 'Enable the alarm';

  @override
  String get hrAlarmEnabledTip =>
      'It only warns — it never acts for you: calling and asking for help both require your tap (a false alarm is far more costly than a missed one). Only live readings are judged; a stale reading never triggers it.';

  @override
  String get hrAlarmHighLabel => 'Upper limit (bpm)';

  @override
  String get hrAlarmHighTip =>
      'Trigger at or above this value (80–240). This is \"clearly abnormal\", not a training zone — do not set it below 150 for ordinary exercise.';

  @override
  String get hrAlarmLowLabel => 'Lower limit (bpm)';

  @override
  String get hrAlarmLowTip =>
      'Trigger at or below this value (20–100). If your resting rate is naturally low, check with a doctor before changing it.';

  @override
  String get hrAlarmTelLabel => 'Emergency number';

  @override
  String get hrAlarmTelTip =>
      'The number dialled from the alarm; defaults to 120. Change it to 112 or a teammate\'s number as needed.';

  @override
  String get hrAlarmTitle => 'Abnormal heart rate';

  @override
  String hrAlarmBody(String bpm, String low, String high) {
    return 'Heart rate $bpm bpm is outside your $low–$high range.\n\nIf you feel unwell, call emergency services now. You can also send a help message to stations within 100 km — nearby hams will see it.';
  }

  @override
  String get hrAlarmDismiss => 'I\'m fine';

  @override
  String get hrAlarmCall => 'Call emergency';

  @override
  String get hrAlarmSendNearby => 'Ask nearby stations';

  @override
  String get hrAlarmNoDialer => 'This device cannot make calls';

  @override
  String get hrAlarmNoNearby => 'No known stations within 100 km';

  @override
  String get hrAlarmSendConfirmTitle => 'Send the request?';

  @override
  String hrAlarmSendConfirmBody(String n, String calls) {
    return 'One message will be sent to each of the nearest $n stations:\n$calls\n\nThese will show up on their devices — please confirm.';
  }

  @override
  String hrAlarmSent(String n) {
    return 'Help request sent to $n station(s)';
  }

  @override
  String hrAlarmNotif(String bpm) {
    return 'Abnormal HR $bpm bpm';
  }

  @override
  String get locExtGpsActive => 'External GPS active · phone GPS idle';

  @override
  String get locExtGpsLost => 'External GPS lost · using phone GPS';

  @override
  String get locPhoneGpsActive => 'Phone GPS took over';

  @override
  String get linkNoServer => 'No server address yet · tap to set it up';

  @override
  String get linkNoPasscode => 'No passcode yet · tap to set it up';

  @override
  String get lifeGuard => 'Life guard';

  @override
  String get lifeGuardSubtitle => 'Heart-rate alarm and help shortcuts';

  @override
  String get lifeGuardEntryDesc =>
      'Alarm on abnormal heart rate, call emergency services, ask nearby stations';

  @override
  String get lifeGuardBeta => 'Beta';

  @override
  String get lifeGuardIntroTitle => 'What this is';

  @override
  String get lifeGuardIntroBody =>
      'With an external heart-rate device connected (a BLE chest strap or Garmin LiveTrack), a reading outside your limits raises an alarm dialog and a notification. It offers two paths: call emergency services, or send a help message to nearby stations.\n\nIt only warns — it never acts for you: calling and asking for help both require your own tap. The cost of a false alarm is asymmetric: staying silent merely misses one reminder, while an automatically transmitted distress call sends people out.';

  @override
  String get lifeGuardCondTitle => 'Requirements';

  @override
  String get lifeGuardCondSubtitle => 'Only these conditions make it speak';

  @override
  String get lifeGuardCondBody =>
      '① the switch above is on; ② an external heart-rate device is connected and actually streaming; ③ the reading reaches or crosses your limits; ④ more than 3 minutes have passed since the last alarm.\n\nA stale reading never triggers it (the reading is cleared when the strap disconnects or LiveTrack stops), and the alarm clears itself once the reading returns to normal.';

  @override
  String get lifeGuardNearbyNote =>
      '\"Ask nearby stations\" is only triggered by hand from the alarm dialog: the 5 closest stations within 100 km each get a short message (`SOS HR=… position`), with one more confirmation before sending. It never broadcasts automatically and never decides for you.';

  @override
  String get lifeGuardMovedHint => 'Moved to Settings → Life guard';

  @override
  String get hrAlarmCurrent => 'Currently active';

  @override
  String get hrAlarmRangeNote =>
      'Accepted ranges: upper 80–240, lower 20–100. These are \"clearly abnormal\" lines, not training zones — do not set the upper limit below 150 for ordinary exercise.';

  @override
  String get beaconIncludeSteps => 'Steps';

  @override
  String get stepsTodayLabel => 'Today\'s steps';

  @override
  String stepsCount(String n) {
    return '$n steps';
  }

  @override
  String get stepsUnsupported => 'No step-counting sensor on this device';

  @override
  String get stepsNeedPermission => 'Permission needed';

  @override
  String get stepsGrant => 'Grant activity permission';

  @override
  String get stepsGranted => 'Granted — counting steps now';

  @override
  String get stepsDenied => 'Not granted — steps unavailable';

  @override
  String get stepsHint =>
      'Steps come from the phone\'s step counter (hardware counting, more accurate than estimating from the accelerometer). They can be sent along with the beacon (`STEPS=`), so other APRSlocus users can see you in the activity leaderboard.';

  @override
  String get sportRank => 'Activity leaderboard';

  @override
  String get sportRankDesc =>
      'Steps ranking for today (from STEPS= in beacons)';

  @override
  String get sportRankToday => 'Today';

  @override
  String get sportRankEmpty =>
      'No APRSlocus beacon with steps has been heard today.';

  @override
  String get sportRankNote =>
      '**What this actually ranks**: only what **this device has received** (the APRS-IS filter and your RF range decide who you can see), and only stations that **enabled \"steps\" in their beacon**. So it is a ranking of the neighbours you can hear, not of the whole network. Your own row comes from the phone\'s step counter.';

  @override
  String get sportRankNoSteps => 'No steps sent';

  @override
  String get sportRankMe => 'Me';

  @override
  String get sportRankEntryDesc =>
      'Steps ranking for today (only what this device received)';

  @override
  String get sportRankGateTitle => 'Share yours to see theirs';

  @override
  String get sportRankGateSubtitle => 'It\'s a two-way leaderboard';

  @override
  String get sportRankGateBody =>
      'Every number here was **sent out by someone else** (the `STEPS=` field in their beacon comment). Someone who only listens gets everyone else\'s steps without contributing their own — so this is two-way: **turn your upload on and you can see what others uploaded.**';

  @override
  String get sportRankGateWhatSent =>
      'What gets sent once you turn it on: one extra `STEPS=<today>` field in your beacon comment (non-standard, same family as `TRV:`/`ODO:`, only sent when there really are steps). Only other APRSlocus users can read it.';

  @override
  String get sportRankGateEnable => 'Turn on upload and see the board';

  @override
  String get downloadAlreadyRunning => 'A download is already running';

  @override
  String get downloadCancel => 'Cancel download';

  @override
  String get downloadCanceled => 'Download cancelled';

  @override
  String get downloadBackgroundHint =>
      'You can leave this page or put the app in the background — the download keeps going (progress also shows in the notification). It stops if the app process is killed.';

  @override
  String notifUpdateDownload(String tag, String pct) {
    return 'Downloading update $tag · $pct%';
  }

  @override
  String get notifUpdateReady =>
      'Update downloaded · open the update page to install';

  @override
  String get notifUpdateFailed => 'Update download failed';

  @override
  String get sportRankGateNoSensor =>
      'This device has no step sensor, so turning it on will **not actually send any steps** (there are none to send). It only unlocks the board — which is fine: you can see others because you accepted the same two-way rule.';

  @override
  String get stepsWaiting => 'Waiting for step data · take a few steps';

  @override
  String get crashCard => 'Crash & fall detection';

  @override
  String get crashCardSub =>
      'Judged from the phone accelerometer; warns when detected (beta)';

  @override
  String get crashEnabled => 'Enable crash/fall alerts';

  @override
  String get crashHowItWorks =>
      'There are two criteria. A **fall** needs ① a free fall first (weightlessness — total acceleration near 0), ② a landing impact, and ③ ~12 s of no motion afterwards. A **crash** has no weightlessness to rely on, so it demands a **much harder** impact (about twice the sensitivity threshold) plus the same ~12 s of stillness.\n\nWhy all this: on a single spike alone, **setting the phone down a bit firmly, speed bumps, a shake** all count — and an alert that fires several times a day is one nobody keeps. Splitting \"fall (with weightlessness)\" from \"crash (no weightlessness, must be harder)\" is exactly what keeps ordinary actions like setting the phone down from triggering. The cost is that **a light collision does not alert** — this feature is aimed at \"the person can no longer move\", not \"an impact happened\".';

  @override
  String get crashNoSensor =>
      'This device has no accelerometer, so detection is unavailable';

  @override
  String get crashPending => 'Impact detected — watching';

  @override
  String get crashFalsePositive =>
      '**It can false-alarm**: hitting a speed bump and then standing still for 12 seconds (at a red light) satisfies both stages. The first button in the alert is \"I am fine\" — dismiss it and nothing else is affected.';

  @override
  String get crashAlarmTitle => 'Possible crash or fall detected';

  @override
  String get crashAlarmBody =>
      'The phone detected a strong impact, and there has been no clear movement for about 12 seconds since.\n\nIf you are fine, just tap \"I am fine\". If you feel unwell or cannot move, call emergency services now, or send a help message to stations within 100 km.\n\n**This is a heuristic judgement, not engineering-grade crash detection**.';

  @override
  String get crashNotif => 'Life guard: possible crash detected';

  @override
  String get icomLanTitle => 'WLAN Radio Direct Link';

  @override
  String get icomLanEnable => 'Enable WLAN radio LAN link';

  @override
  String get icomLanHost => 'Radio IP';

  @override
  String get icomLanPort => 'Control port';

  @override
  String get icomLanUsername => 'Username (Network User)';

  @override
  String get icomLanPassword => 'Password (Network User)';

  @override
  String get icomLanHint =>
      'Enable remote control in the radio WLAN settings, set the Network User name/password, and keep the phone on the same subnet. WLAN radio LAN audio is fixed at 12000 Hz.';

  @override
  String get codeContributionIcomLan => 'WLAN radio link';

  @override
  String get honorCelebrateTitle => 'New honor unlocked';

  @override
  String get honorCelebrateOk => 'Awesome';

  @override
  String confirmSendToGroup(String group) {
    return 'Send to $group?';
  }

  @override
  String confirmInviteMember(String call) {
    return 'Invite $call to the group chat?';
  }

  @override
  String confirmCreateGroup(int n) {
    return 'Create the group and invite $n member(s)?';
  }

  @override
  String get choosePackage => 'Choose a package';

  @override
  String get pkgRecommended => 'Recommended';

  @override
  String get choosePackageHint =>
      'The 64-bit package covers almost every phone (this is what the in-app update fetches); _armeabi-v7a is for older 32-bit devices; _x86_64 is only for emulators / Chromebooks. Tapping a row opens that package\'s download URL.';

  @override
  String get lifeGuardStrongHint =>
      'Alarms also fire a **high-priority system notification** (sound / vibration / lock-screen banner), not just an in-app dialog — a dialog is invisible with the phone in your pocket. Please allow notifications for this app and keep this channel out of Do Not Disturb.';

  @override
  String get crashSensitivity => 'Detection sensitivity';

  @override
  String get crashSensGentle => 'Sensitive';

  @override
  String get crashSensStandard => 'Standard';

  @override
  String get crashSensFirm => 'Firm';

  @override
  String get crashSensHint =>
      'Sensitivity decides how strong an impact counts: a fall uses this threshold, a crash demands about twice it. Cycling with the phone in a pocket — use Firm; so does a bar mount. Default is Standard. Sensitivity only affects **detection** (which impact counts), not what the alarm does.';

  @override
  String get crashFallAlarmTitle => 'Possible fall detected';

  @override
  String get crashFallAlarmBody =>
      'The phone free-fell, then took a landing impact, and has shown no clear movement since for about 12 seconds — the typical acceleration signature of a fall.\n\nIf you are fine, just tap \"I am fine\". If you feel unwell or cannot move, call emergency services now, or send a help message to stations within 100 km.\n\n**This is a heuristic judgement, not engineering-grade detection**.';

  @override
  String get crashKindHint =>
      'It distinguishes a **crash** from a **fall**: a fall almost always starts with a free fall (weightlessness — total acceleration near 0) before the landing impact, whereas a vehicle crash does not. The rule is therefore: with weightlessness, label it a **fall** (use the sensitivity threshold); without it, label it a **crash** and require an impact about twice the threshold (so actions like setting the phone down do not false-alarm). This only makes the wording more accurate — both are handled exactly the same (I am fine / call / ask for help).';

  @override
  String get stationRetention => 'Station retention (days)';

  @override
  String get stationRetentionTip =>
      'Stations not heard from for longer than this are pruned automatically at startup. 0 = off (manual prune is still available). Favorites, manual contacts and your own station are never pruned.';

  @override
  String get pruneOldData => 'Prune stale stations';

  @override
  String get pruneOldDataDesc =>
      'Remove stations not heard from in a while, keeping the useful ones';

  @override
  String get pruneHint =>
      'Only ordinary stations are pruned; favorites and manual contacts are kept. Pruning cannot be undone.';

  @override
  String get pruneNone => 'Nothing to prune';

  @override
  String pruneConfirm(String n, String m) {
    return 'About to prune $m station(s) not heard from in $n days (favorites / manual contacts are kept). This cannot be undone.';
  }

  @override
  String pruneDone(String n) {
    return 'Pruned $n stale station(s)';
  }

  @override
  String get retentionOff =>
      'Auto-prune is off (retention is 0); prune manually, or set a number of days first';

  @override
  String prunePreview(String n) {
    return 'Will prune $n';
  }

  @override
  String nDays(String n) {
    return '$n days';
  }

  @override
  String get retentionDaysOff => 'Off (no auto-prune)';

  @override
  String get pruneWithin => 'Prune stations older than';

  @override
  String get pruneWithinTip =>
      'Days used by manual pruning, **independent** of the auto-prune retention above — only ordinary stations not heard from for this many days are removed.';

  @override
  String get prunePickDays => 'Choose a number of days first';

  @override
  String get factoryReset => 'Erase all data and start over';

  @override
  String get factoryResetDesc =>
      'Clears callsign and all settings too, then re-runs the first-run wizard';

  @override
  String get factoryResetIntro => 'Restores the app to a just-installed state:';

  @override
  String get factoryResetCallsign => 'Callsign and SSID';

  @override
  String get factoryResetSettings => 'All settings: server, beacon, UI, etc.';

  @override
  String get factoryResetWarn =>
      'This cannot be undone, and the first-run wizard will run again. Export a backup first.';

  @override
  String get factoryResetButton => 'Erase everything and restart';

  @override
  String get factoryResetConfirm =>
      'This clears **all settings** (callsign, server, beacon, UI) and **all data** (stations, messages, logs, tracks), then runs the first-run wizard again. This **cannot be undone**. Continue?';

  @override
  String get reportActions => 'Report';

  @override
  String get reportNow => 'Report now';

  @override
  String get reportAutoStart => 'Start auto';

  @override
  String get reportAutoStop => 'Stop auto';

  @override
  String get reportTagAuto => 'AUTO';

  @override
  String get reportTagOnce => 'ONCE';

  @override
  String get reportStatusAuto => 'Auto-reporting';

  @override
  String get reportStatusOnce => 'Single report';

  @override
  String get reportToggleHint =>
      'Tap to switch: Auto = transmit on interval / distance / turn; Single = only when you tap “Report now”. Either way you can always send one manually.';

  @override
  String get reportRfEnabledToast =>
      'RF beacon enabled — auto-reporting started';

  @override
  String get reportEnabledToast => 'Auto-report turned on';

  @override
  String get reportDisabledToast => 'Auto-report off — single report only';

  @override
  String get autoReportEntryHint =>
      'You can change this anytime from the main screen: tap the “AUTO / ONCE” button on the map (bottom-left / bottom bar) to switch, and “Report now” beside it to send immediately.';

  @override
  String backupTracks(int n) {
    return 'Includes $n days of track history';
  }

  @override
  String get sendPositionBeacon => 'Transmit position beacon';

  @override
  String get strategyMap => 'Strategy map';

  @override
  String get strategyMapHint =>
      'Share points, routes and meeting points with your group over APRS messages';

  @override
  String get strategyPickGroup => 'Pick group';

  @override
  String get strategyNeedGroup => 'Join or pick a group first';

  @override
  String get strategyNoGroup => 'Join a group to use the strategy map';

  @override
  String get strategyAddPoint => 'Point';

  @override
  String get strategyAddLine => 'Line';

  @override
  String get strategyAddCircle => 'Circle';

  @override
  String get strategyAddRally => 'Meeting point';

  @override
  String get strategyNavigate => 'Navigate';

  @override
  String get strategyEditInfo => 'Edit info';

  @override
  String get strategyDeleteItem => 'Delete';

  @override
  String get strategyClearAll => 'Clear layer';

  @override
  String get strategyClearConfirm =>
      'Clear all shared points, routes and meeting points in this group? This syncs to every teammate.';

  @override
  String get strategyLabel => 'Name';

  @override
  String get strategyLabelHint => 'Name this point (optional)';

  @override
  String get strategyRadius => 'Radius (m)';

  @override
  String get strategyRadiusHint => 'Radius in metres, e.g. 800';

  @override
  String get strategySend => 'Share';

  @override
  String get strategyShared => 'Shared to group';

  @override
  String get strategyEmpty =>
      'Layer is empty — use the tools below to drop a point or meeting point';

  @override
  String get strategySnapshot => 'Sync';

  @override
  String get strategyLineHint =>
      'Tap points on the map (at least 2), tap Done to finish';

  @override
  String get strategyNeedTwoPoints => 'A line needs at least two points';

  @override
  String strategyItemOf(String call) {
    return 'Shared by $call';
  }

  @override
  String get strategyPan => 'Pan';

  @override
  String get strategySendFailed =>
      'Shown locally, but not sent (check connection)';

  @override
  String get strategyTeammates => 'Teammate positions';

  @override
  String strategyTeammateOf(String call) {
    return 'Position of $call';
  }

  @override
  String get strategyColor => 'Color';

  @override
  String get strategyColorDefault => 'Default';

  @override
  String get strategySeeInMap => 'Tap to view on strategy map';

  @override
  String strategySharedItem(String call, String kind) {
    return '$call shared a $kind';
  }

  @override
  String get strategyRetry => 'Resend unconfirmed';

  @override
  String get strategyRetryAll => 'Resend all';

  @override
  String strategyAckPending(int n) {
    return '$n frame(s) unconfirmed — resend if RF dropped them';
  }

  @override
  String get strategyAckOk => 'A teammate confirmed delivery';

  @override
  String get strategyRetryNone => 'Nothing unconfirmed';

  @override
  String get groupRfNotice =>
      'RF mode: group chat and strategy frames are broadcast — teammates who listen on the same channel receive them. Strategy frames rely on teammate acks; resend from the strategy map if packets drop.';

  @override
  String get chatNeedConnect =>
      'Not connected — cannot send. Connect a data source first.';

  @override
  String strategyUpdatedItem(String call, String kind) {
    return '$call updated a $kind';
  }

  @override
  String strategyDeletedItem(String call, String kind) {
    return '$call deleted a $kind';
  }

  @override
  String strategyClearedMsg(String call) {
    return '$call cleared the shared layer';
  }

  @override
  String get sendLocation => 'Send location';

  @override
  String get needFixToSendLocation => 'No fix yet — cannot send a location';

  @override
  String get msgLocation => 'Location';

  @override
  String get locationTapToView => 'Tap to view on map';

  @override
  String get locationPickTitle => 'Pick a point to send';

  @override
  String get locationPickHint => 'Tap the map to choose the coordinate';

  @override
  String get locationMyPos => 'My position';

  @override
  String locationSendTo(String call) {
    return 'Send to $call';
  }

  @override
  String get chatMore => 'More';

  @override
  String get stationTapToView => 'Tap to view station';

  @override
  String get locationPickStations => 'Pick a station';

  @override
  String get locationSearchHint => 'Search callsign / alias';

  @override
  String get locationNoStation => 'No matching station';

  @override
  String get locationPrevPage => 'Prev';

  @override
  String get locationNextPage => 'Next';

  @override
  String get shareStation => 'Share station';

  @override
  String get shareStationPick => 'Send to which chat?';

  @override
  String shareStationSent(String call) {
    return 'Shared $call';
  }

  @override
  String locationPageInfo(String n, String m) {
    return 'Page $n / $m';
  }

  @override
  String get packetSource => 'Source';

  @override
  String get packetSrcLocal => 'Local';

  @override
  String get packetSrcAprsIs => 'APRS-IS';

  @override
  String get packetSrcTnc => 'TNC';

  @override
  String get packetSrcAudio => 'Soundcard';

  @override
  String get packetSrcK10 => 'K10';

  @override
  String get packetSrcK10History => 'K10 backfill';

  @override
  String get packetSrcPkwdwpl => 'Kenwood';

  @override
  String get audioTxAmplitude => 'Output amplitude (0.05–1.0)';

  @override
  String get audioTxAmplitudeTip =>
      'Relative amplitude of the TX waveform. Clipping (≥99%) creates harmonics and destroys the FSK spectrum, while too low a level starves the far end of SNR. The 0.6 default leaves ~4 dB headroom; start at 0.5–0.7 into a radio and watch the peak in TX diagnostics.';

  @override
  String get audioTxSourceRow => 'TX source';

  @override
  String get audioTxSourceYes => 'This link';

  @override
  String audioTxNotSourceWarn(String src) {
    return 'The audio link is up, but it is not the current TX source — messages and beacons go out over \"$src\". To transmit via audio, pick it as the TX source in Settings → Devices.';
  }

  @override
  String get audioTxPttHint =>
      'The audio link never keys the radio\'s PTT — it only plays AFSK audio. For the radio to actually transmit, the radio itself must be keyed: set it to VOX (voice-operated), or use a cable that keys PTT from the audio/data port. If the radio never transmits, check this first.';

  @override
  String get updateChannelAliyunHint =>
      '⚠️ Paid for by the dev team -- please use sparingly 🙏';

  @override
  String get connectingAliyun => 'Checking for updates via Aliyun OSS ☁️';

  @override
  String get icomAudioSampleRate => 'Audio sample rate';

  @override
  String get icomAudioFmtValue => '12000 Hz (LPCM 16-bit mono)';

  @override
  String get icomLanHotspotRoutingHint =>
      'After joining the radio hotspot, radio traffic is bound to that Wi-Fi LAN while mobile data stays on APRS-IS. If the system treats the hotspot as the default internet route, turn off \"auto-switch network\" in that Wi-Fi\'s advanced settings.';

  @override
  String get posSrcSpp => 'external GPS module';

  @override
  String get locationExtGps => 'external GPS (Bluetooth)';

  @override
  String get dataSourceNmeaGps => 'External GPS (Bluetooth)';

  @override
  String get dataSourceNmeaGpsDesc =>
      'Read NMEA 0183 position sentences from a GPS module and use them as this device own position (receive-only)';

  @override
  String get dataSourceNmeaGpsHint =>
      'This link supplies your own position (not other stations\' packets): it takes priority once connected, and the phone GPS takes over again 30 seconds after the module stops sending';

  @override
  String get extGpsDeviceTitle => 'External GPS';

  @override
  String get extGpsDeviceDesc =>
      'NMEA 0183 position source over Bluetooth SPP / K10 Pro BLE (Android) or serial';

  @override
  String get extGpsBindTitle => 'Device and connection';

  @override
  String get extGpsBindSubtitle =>
      'Scan paired devices and bind one (Bluetooth permission is shared with the other links)';

  @override
  String get extGpsTip =>
      'Once connected the position comes from the module first (it usually sits on the roof or by a window, so it beats the phone and the watch); the phone GPS takes over again 30 seconds after the last fix.';

  @override
  String get extGpsReadOnly =>
      'Receive-only: the module only outputs position and never transmits';

  @override
  String get extGpsStatTitle => 'Position reception';

  @override
  String extGpsStats(String rx) {
    return '$rx positions received';
  }

  @override
  String get extGpsStatNoFix => 'Valid sentences, no fix yet';

  @override
  String get extGpsStatMismatch => 'Checksum mismatches';

  @override
  String get extGpsStatRejected => 'Dropped or invalid sentences';

  @override
  String get extGpsStatIgnored => 'Other NMEA sentences (ignored)';

  @override
  String get extGpsSatellites => 'Satellites';

  @override
  String get extGpsAccuracy => 'Accuracy';

  @override
  String get extGpsWaitingFix =>
      'Connected, acquiring satellites (no usable fix yet)';

  @override
  String get extGpsSilent =>
      'Connected but no sentences at all (check power and whether another app holds the device)';

  @override
  String get extGpsLogEmpty => 'No external GPS log yet';

  @override
  String get ownSourceExtGpsLive =>
      'Module supplying position (phone GPS stood down)';

  @override
  String get deviceInUseByOther =>
      'Already used by another link, cannot bind twice';

  @override
  String get extGpsStrictChecksum => 'Strict checksum (drop mismatches)';

  @override
  String get extGpsStrictChecksumTip =>
      'On by default: a GPS module sends standard sentences, so a checksum mismatch almost always means line noise — the sentence is dropped so a single bad byte cannot skew the position. A few cheap modules really do send a wrong checksum; turn this off for those (the drop counter and log stay visible).';

  @override
  String get beaconSppSource => 'Beaconing from external GPS';

  @override
  String beaconSppNext(String s) {
    return 'External GPS · $s';
  }

  @override
  String get linkScanAction => 'Scan devices';

  @override
  String get linkConnectAction => 'Connect device';

  @override
  String get linkBoundDevice => 'Bound device';

  @override
  String get linkNotBound => 'No device bound';

  @override
  String get linkNoPaired =>
      'No device found -- pair it in the system Bluetooth settings first, or plug in the USB serial cable (OTG)';

  @override
  String get beaconIncludeSats => 'Satellites';

  @override
  String get beaconSatsNow => 'Satellites now';

  @override
  String get beaconSatsHint =>
      'The satellite count comes from whichever source is supplying position -- phone GPS (Android) or the external GPS module (GGA sentence). SAT=nn is a non-standard comment field (like STEPS=) that third-party maps only show as comment text; when the source does not provide it, nothing is sent rather than a zero.';

  @override
  String get extGpsFixTitle => 'Current fix';

  @override
  String get extGpsFixSubtitle =>
      'The latest fix the module reported -- position and age are the two numbers worth watching here';

  @override
  String get extGpsFixAge => 'Last fix';

  @override
  String get extGpsFixType => 'Fix type';

  @override
  String get extGpsFixType2d => '2D fix';

  @override
  String get extGpsFixType3d => '3D fix';

  @override
  String get extGpsFixTypeNoFix => 'No fix (per GSA)';

  @override
  String get extGpsFixTypeNone => 'Not reported (no GSA)';

  @override
  String get extGpsFixUtc => 'Module time (UTC)';

  @override
  String get extGpsFixSource => 'Trigger sentence';

  @override
  String get extGpsFixRaw => 'Latest sentence';

  @override
  String get extGpsFixHint =>
      'Accuracy is estimated from HDOP (about HDOP x 5 m), not measured; the fix type comes from GSA, so a module that only sends RMC/GGA has no such line; module time comes from the satellites and may not be synced yet.';

  @override
  String get beaconSatsUnknown =>
      'The current source does not provide a satellite count: network positioning (cell / Wi-Fi) has no satellites, and some Android devices or ROMs do not report the data.';

  @override
  String get lockMapCenter => 'Lock map center';

  @override
  String get unlockMapCenter => 'Unlock map center';

  @override
  String get partners => 'Partners';

  @override
  String get partnerAprsnetCnDesc =>
      'Beacons keep going, echoes keep answering';

  @override
  String get serverMissing => 'Not set';

  @override
  String get serverMissingWarning =>
      'No server address set · APRS-IS cannot be reached, fill one in before connecting';

  @override
  String get historyExportGpx => 'Export GPX';

  @override
  String get gpxRangeTitle => 'Choose a time range';

  @override
  String get gpxRangeToday => 'Today';

  @override
  String get gpxRangeWeek => 'Last 7 days';

  @override
  String get gpxRangeMonth => 'Last 30 days';

  @override
  String get gpxRangeYear => 'Last year';

  @override
  String get gpxRangeCustom => 'Custom range';

  @override
  String get gpxRangeEmpty => 'No track points in this range.';

  @override
  String gpxExported(String days, String points) {
    return 'Exported $days day(s), $points track point(s)';
  }

  @override
  String get gpxExportFailed =>
      'Export failed. Check storage permission or free space.';

  @override
  String gpxSavedTo(String path) {
    return 'Saved to: $path';
  }

  @override
  String get permCheckTitle => 'Permissions are off';

  @override
  String get permCheckLocation =>
      'Location is off. The map cannot show your position and nothing can be beaconed.';

  @override
  String get permCheckNotify =>
      'Notifications are off. Reminders and the life-guard alarm will not show.';

  @override
  String get searchHistoryTitle => 'Recent searches';

  @override
  String get serverHistoryTitle => 'Recent servers';

  @override
  String get serverAccountTitle => 'Account';

  @override
  String get serverAccountHint => 'The account the server gave you';

  @override
  String get serverPasswordTitle => 'Password';

  @override
  String get serverPasswordHint => 'The password the server gave you';

  @override
  String get serverAccountNote =>
      'Only servers like APRSNETCN need these. Leave both empty on a standard APRS-IS server.';

  @override
  String get acnSyncTitle => 'Sync 24h stations';

  @override
  String get acnSyncLast => 'Last sync';

  @override
  String acnSyncDone(String total, String added) {
    return 'The server had $total stations, $added of them new here';
  }

  @override
  String get acnSyncNoAccount => 'Fill in the account and password to sync.';

  @override
  String get stationSource => 'Source';

  @override
  String get acnCardTitle => 'APRSNETCN SERVER';

  @override
  String get acnCardSubtitle =>
      'A server built on the APRSNETCN SERVER protocol. It carries traffic both ways.';

  @override
  String get acnLinkSwitch => 'APRSNETCN';

  @override
  String get acnLinkStatus => 'Link status';

  @override
  String get acnLinkNote =>
      'Messages go out on the link you ticked on its card. Stations heard here are marked as coming from the server and are never gatewayed.';

  @override
  String get acnAccountNote =>
      'Account and password issued by the server. Leave both empty to receive on the passcode alone.';

  @override
  String get packetSrcAcn => 'APRSNETCN';

  @override
  String get acnLoginTitle => 'Login';

  @override
  String get acnLoginOk => 'Verified';

  @override
  String get acnLoginRejected => 'Account or password wrong';

  @override
  String get acnSyncNow => 'Sync now';

  @override
  String get acnSyncing => 'Syncing…';

  @override
  String get acnSyncHint =>
      'Pulled only when you press the button, never on connect.';

  @override
  String get sourceGroupInternet => 'Internet links';

  @override
  String get sourceGroupRadio => 'Radio links';

  @override
  String get acnPageLead =>
      'An APRS-IS server built on the APRSNETCN SERVER protocol. Its address goes in Settings → Servers, and the link can send and receive. Both links can stay online at once, each with its own feed.';

  @override
  String get acnServerProto => 'Server proto';

  @override
  String acnServerRetention(String hours) {
    return 'Positions kept $hours h';
  }

  @override
  String get acnDefaultFilter => 'Default feed';

  @override
  String get acnAllPackets => 'All packets';

  @override
  String get acnOpenMap => 'Station map';

  @override
  String get channelsSubtitle =>
      'Both servers can stay online at once; each one collects its own copy.';

  @override
  String get acnOpenSettings => 'Address and account';

  @override
  String get acnFilterTitle => 'Filter';

  @override
  String get acnFilterSubtitle =>
      'Stations inside the radius, plus the calls you list.';

  @override
  String get acnFilterRadius => 'Radius (km)';

  @override
  String get acnFilterCalls => 'Also these calls';

  @override
  String get acnFilterCallsHint => 'Callsign, press enter';

  @override
  String get txChannel => 'Send channel';

  @override
  String get txChannelHint => 'Packets go out on this link only.';

  @override
  String get translateProviderBili => 'Bilibili Index-Translate';

  @override
  String get translateProviderBiliDesc =>
      'No key, no cost. Bilibili\'s public translation model; a free endpoint with no guarantee.';

  @override
  String get translateBiliUrl => 'Endpoint';

  @override
  String get translateBiliModel => 'Model';

  @override
  String get translateBiliTip =>
      'The public endpoint may rate-limit. Point the address and model at your own deployment if you run one.';

  @override
  String get txSourcePick => 'Send on this link';

  @override
  String get acnPasscodeHint =>
      'Leave it empty to use the APRS-IS link\'s passcode';

  @override
  String get aprsIsServerTitle => 'APRS-IS server';

  @override
  String get aprsIsServerLead => 'Address, port and passcode go here.';

  @override
  String get aprsIsCardSubtitle => 'Login details and connection state';

  @override
  String get aprsIsEntryDesc => 'Address, port and passcode';

  @override
  String get txKindPosition => 'Position and status packets';

  @override
  String get notifLiveTitle => 'Live updates';

  @override
  String get notifLiveHint =>
      'On Android 16 this promotes the ongoing notification to the status bar pill; on iPhone it shows on the Dynamic Island and the lock screen. Pick what it shows below. Where the system lacks it, it stays a normal ongoing notification.';

  @override
  String get notifTitle => 'Notifications';

  @override
  String get notifStyleTitle => 'Notification style';

  @override
  String get notifStylePlain => 'Normal ongoing notification';

  @override
  String get notifStylePlainDesc =>
      'One ongoing notification in the shade; expand it to read everything.';

  @override
  String get notifStyleLive => 'Live updates';

  @override
  String get notifDiag => 'Notification check';

  @override
  String get notifDiagDesc =>
      'Shows what this phone supports for live updates and focus notifications.';

  @override
  String get notifStyleFocus => 'Xiaomi focus notification';

  @override
  String get notifStyleFocusDesc =>
      'On Xiaomi, Redmi and POCO, tries the Xiaomi focus notification (super island). Without vendor permission it falls back to live updates or a normal notification.';

  @override
  String get notifLiveTextTitle => 'Live update text';

  @override
  String get notifLiveTextDefault => 'Default';

  @override
  String get notifLiveTextCounts => 'Sent / received';

  @override
  String get notifLiveTextGrid => 'Grid';

  @override
  String get notifLiveTextCourse => 'Heading';

  @override
  String get notifLiveTextBeacon => 'Beacon countdown';

  @override
  String get notifLiveOff =>
      'Paused for now: on some systems it makes the ongoing notification disappear. It posts a normal one instead.';

  @override
  String get notifLiveTextMsgs => 'Unread messages';

  @override
  String get notifLiveTextNear => 'Nearby stations';

  @override
  String get notifLiveTextSpeed => 'Speed';

  @override
  String get notifLiveTextAlt => 'Altitude';

  @override
  String get notifLiveTextHr => 'Heart rate';

  @override
  String get notifLiveTextBatt => 'Battery';

  @override
  String get notifLiveTextTrip => 'Trip distance';

  @override
  String notifLiveNearShort(String n) {
    return '$n stn';
  }

  @override
  String get consentTitle => 'Separate consent for upload and transmit';

  @override
  String get consentLead =>
      'Before you turn on any upload or transmit feature, confirm these three points.';

  @override
  String get consentNatureTitle => 'What the data is';

  @override
  String get consentNatureBody =>
      'What you are about to upload contains movement tracks, which are sensitive personal information under China\'s Personal Information Protection Law.';

  @override
  String get consentNeedTitle => 'Why it is necessary';

  @override
  String get consentNeedBody =>
      'APRS works by sending your position to a public network. No alternative gives the same function without uploading.';

  @override
  String get consentImpactTitle => 'Impact on your rights';

  @override
  String get consentImpactBody =>
      'Data entering APRS-IS is stored by third-party servers, and some public servers keep positions for 180 days or longer. Once data is on a public network it cannot be withdrawn or deleted.';

  @override
  String get consentAgree => 'I agree';

  @override
  String get consentScopeInternet => 'APRS-IS beacon upload';

  @override
  String get consentScopeRf => 'RF beacon transmit';

  @override
  String get consentScopeIgate => 'iGate forwarding';

  @override
  String get consentAccept => 'Agree and turn on';

  @override
  String get consentCancel => 'Not now';

  @override
  String get consentPickOne => 'Tick at least one feature.';

  @override
  String get consentPickAgree => 'Tick \"I agree\" first.';

  @override
  String get consentSection => 'Separate consent';

  @override
  String get consentSectionHint =>
      'Turn one off and that feature stops sending new data at once. Data already sent cannot be taken back.';

  @override
  String get consentLogTitle => 'Consent log';

  @override
  String get consentLogEmpty => 'No entries yet.';

  @override
  String get consentLogClear => 'Clear the log';

  @override
  String get consentLogClearHint =>
      'This clears the log only. Consents you already gave stay in place.';

  @override
  String get consentLogCleared => 'Consent log cleared';

  @override
  String get consentActGrant => 'agreed';

  @override
  String get consentActRevoke => 'withdrawn';

  @override
  String get autoStartTitle => 'When I open the app';

  @override
  String get autoStartNone => 'Do nothing';

  @override
  String get autoStartConnect => 'Auto connect';

  @override
  String get autoStartReport => 'Auto report';

  @override
  String get autoStartNoneHint => 'Nothing happens when you open the app.';

  @override
  String get autoStartConnectHint =>
      'The app connects to the server when you open it. Reporting still waits for your tap.';

  @override
  String get autoStartReportHint =>
      'The app connects to the server and starts reporting the position right away.';

  @override
  String get autoStartAskTitle => 'Turn it on?';

  @override
  String get autoStartAskConnect =>
      'From now on the app connects to the server every time you open it.';

  @override
  String get autoStartAskReport =>
      'From now on the app connects to the server and starts reporting every time you open it.';

  @override
  String get autoStartAskOk => 'Turn on';

  @override
  String get autoStartAskCancel => 'Cancel';

  @override
  String get mvTitle => 'Update required';

  @override
  String mvBody(String min) {
    return 'This version is no longer supported. Update to $min or later to continue.';
  }

  @override
  String get mvCurrent => 'Current version';

  @override
  String get mvRequired => 'Minimum version';

  @override
  String get mvReason => 'Note';

  @override
  String get mvUpdate => 'Update';

  @override
  String get mvExit => 'Quit';

  @override
  String get mvChecking => 'Checking…';

  @override
  String get featureCat => 'Features';

  @override
  String get featureCatDesc => 'Modules and lite mode';

  @override
  String get featureLite => 'Lite mode';

  @override
  String get featureLiteDesc =>
      'Keep only APRS send and receive, in a bare layout.';

  @override
  String get featureModules => 'Modules';

  @override
  String get featureLiteBlocks =>
      'Modules stay off in lite mode. Turn it off to pick them.';

  @override
  String get featureWeather => 'Weather';

  @override
  String get featureTranslate => 'Translation';

  @override
  String get manualTitle => 'Manual';

  @override
  String get ssidCustom => 'Custom suffix';

  @override
  String get ssidCustomHint => '1-2 digits or letters';

  @override
  String get ssidInvalid => 'The suffix must be 1-2 digits or letters';

  @override
  String get ssidUse => 'Use this';

  @override
  String get icomTxTailLabel => 'Post-TX delay (ms)';

  @override
  String get cracCertTitle => 'Certificate lookup';

  @override
  String get cracCertName => 'Name';

  @override
  String get cracCertNumber => 'Certificate no.';

  @override
  String get cracCertId => 'ID number';

  @override
  String get cracCertPrivacy =>
      'The name and certificate number are used for this lookup only. Neither the server nor the app collects them, and the result stays on this device.';

  @override
  String get cracCertQuery => 'Look up';

  @override
  String get cracCertQuerying => 'Looking up…';

  @override
  String get cracCertResult => 'Result';

  @override
  String get cracCertNeedName => 'Enter a name first';

  @override
  String get cracCertNeedKey => 'Fill in the certificate number';

  @override
  String get cracCertNotFound => 'No record found';

  @override
  String get cracCertFailed => 'Lookup failed: ';

  @override
  String cracCertSaved(String call) {
    return 'Saved for $call';
  }

  @override
  String cracCertOtherCall(String call) {
    return 'This record is registered to $call, not to your callsign';
  }

  @override
  String get cracCertType => 'Class';

  @override
  String get cracCertCall => 'Callsign';

  @override
  String get cracCertPassDate => 'Passed on';

  @override
  String get cracCertIssueDate => 'Issued on';

  @override
  String get cracCertRegion => 'Place';

  @override
  String get cracCertValid => 'Valid until';

  @override
  String cracCertBadge(String type) {
    return '$type class licence';
  }

  @override
  String get cracCertInfo => 'Certificate';

  @override
  String get cracCertChecked => 'Checked';

  @override
  String get cracCertClear => 'Clear certificate';

  @override
  String get cracCertClearAsk =>
      'This page will stop showing the certificate. You can look it up again any time.';

  @override
  String get cracCertClearDone => 'Certificate cleared';

  @override
  String get devLockTitle => 'Developer code';

  @override
  String get devLockTip => 'Locked. Long-press and enter the code.';

  @override
  String get devLockWrong => 'Wrong code';

  @override
  String get cracCertVerified => 'Verified';

  @override
  String get gpsSampleTitle => 'GPS sampling';

  @override
  String gpsSampleSec(String s) {
    return '$s s';
  }

  @override
  String get historyRecord => 'Track history';

  @override
  String get historyEmptyOff => 'Recording is off. Turn it on above to start.';

  @override
  String get cracCertClosed => 'Not open yet';

  @override
  String get cracCertWhyRequired =>
      'The APRS-IS protocol puts the duty on the software developer to verify that users are amateur radio operators.';

  @override
  String get cracCertEntry => 'Licence check';

  @override
  String get cracCertVoluntary =>
      'Verification is voluntary. The app works the same without it.';

  @override
  String get cracCertLocal =>
      'The check runs by program, with no human review. The result comes back to this device only, and keeps just the pass and the licence class.';

  @override
  String get oobeCallInvalid =>
      'That callsign does not look right. Common forms are BG7LZQ or JA1AA.';

  @override
  String get oobeSsidInvalid => 'The SSID can be one or two letters or digits.';

  @override
  String get oobeFinishLocal => 'Finish';

  @override
  String get oobeDoneTitle => 'All set';

  @override
  String get oobeDoneLocalNote =>
      'No address, so the app stays local. Fill in a server in settings when you want to go online.';

  @override
  String oobeDoneConnectNote(String link) {
    return 'Finishing will connect to $link.';
  }

  @override
  String get oobeDoneSymbolLabel => 'Symbol';

  @override
  String get oobeDoneUnset => 'Empty';

  @override
  String get oobeDoneMap => 'Stations';

  @override
  String get oobeDoneMapDesc =>
      'Neighbouring stations are on the map and stations tabs.';

  @override
  String get oobeDoneBeacon => 'Send a beacon';

  @override
  String get oobeDoneBeaconDesc =>
      'Once connected, the start button sits at the bottom of the map page.';

  @override
  String get oobeDoneManualDesc =>
      'Settings has the manual. It covers hooking up a radio and what to check when sending fails.';

  @override
  String get oobeRestore => 'Restore from a backup';

  @override
  String get trayCloseToTray => 'Minimize to tray on close';

  @override
  String get trayMenuShow => 'Show window';

  @override
  String get trayMenuHide => 'Hide to tray';

  @override
  String get trayMenuQuit => 'Quit APRSLocus';

  @override
  String get beaconFuzz => 'Location fuzz';

  @override
  String get beaconFuzzOff => 'Off';

  @override
  String get beaconFuzz200m => '~200 m';

  @override
  String get beaconFuzz2km => '~2 km';

  @override
  String get beaconFuzz20km => '~20 km';

  @override
  String get subsTitle => 'Subscriptions';

  @override
  String get subsLead =>
      'Watch one station, one digipeater, or a word inside a packet. Matches are listed below.';

  @override
  String get subsAdd => 'Add';

  @override
  String get subsKindStation => 'Station';

  @override
  String get subsKindDigi => 'Digipeater';

  @override
  String get subsKindKeyword => 'Keyword';

  @override
  String get subsFieldStation => 'Callsign, SSID optional';

  @override
  String get subsFieldDigi => 'Digipeater or gateway callsign';

  @override
  String get subsFieldKeyword => 'A word in the packet';

  @override
  String get subsEmpty => 'Nothing watched yet';

  @override
  String get subsEmptyNote => 'Add one and matching packets show up here.';

  @override
  String get subsHitsTitle => 'Matches';

  @override
  String get subsNoHits => 'No matches yet.';

  @override
  String subsHitsCount(String n) {
    return '$n hits';
  }

  @override
  String get subsClear => 'Clear';

  @override
  String subsAdded(String v) {
    return 'Watching $v';
  }

  @override
  String subsExists(String v) {
    return '$v is already watched';
  }

  @override
  String get subsRemoved => 'Stopped watching';

  @override
  String get subsMenuOn => 'Watch this station';

  @override
  String get subsMenuOff => 'Stop watching';

  @override
  String get subsCopied => 'Packet copied';

  @override
  String get msgSendId => 'Send as';

  @override
  String msgOtherSsid(String to) {
    return 'This one arrived for another SSID. You can reply as $to or as this device.';
  }

  @override
  String get beaconIncludeLoad => 'PC CPU and memory load';

  @override
  String get myOtherSsidLabel => 'My other SSIDs';

  @override
  String get ssidCmdActivate => 'Wake';

  @override
  String get ssidCmdBeacon => 'Send beacon';

  @override
  String get ssidCmdStop => 'Stop reporting';

  @override
  String ssidCmdSent(String call, String cmd) {
    return 'Sent to $call: $cmd';
  }

  @override
  String get ssidCmdNoLink => 'No link is up, so the command cannot go out';

  @override
  String get msgRecvTitle => 'Message reception';

  @override
  String get msgRecvSsid => 'Also receive messages for my other SSIDs';

  @override
  String get subsRoleTitle => 'What it does';

  @override
  String get subsRoleSource => 'Sent by itself';

  @override
  String get subsRolePath => 'Relayed through it';

  @override
  String get subsPacketTitle => 'Packets';

  @override
  String get subsPacketAll => 'All';

  @override
  String get subsPacketBeacon => 'Beacons';

  @override
  String get subsPacketMessage => 'Messages';

  @override
  String get subsHitSource => 'sent';

  @override
  String get subsHitPath => 'relayed';

  @override
  String get myOtherSsidNone => 'No other SSID under your callsign heard yet';

  @override
  String get subsEdit => 'Edit subscription';

  @override
  String get subsNotify => 'Notifications';

  @override
  String subsNotifyTitle(String value) {
    return 'Subscription hit · $value';
  }

  @override
  String subsNotifyMore(String n) {
    return '+$n more';
  }

  @override
  String get coordFormat => 'Coordinate format';

  @override
  String get coordFormatDec => 'Decimal';

  @override
  String get coordFormatDm => 'Deg-min';

  @override
  String get coordFormatDms => 'Deg-min-sec';

  @override
  String get mapCenterCoord => 'Centre coordinates';

  @override
  String get oobeServerSkip => 'Skip, set it later in settings';

  @override
  String get advChannels => 'Per-link sending';

  @override
  String get codeContributionEncoding => 'Chinese text encoding';

  @override
  String get oobeFeatureTitle => 'Which extras do you want';

  @override
  String get oobeFeatureDesc =>
      'A module you turn off leaves the settings page. Change it later in Settings → Features.';

  @override
  String get historyOverlay => 'Track overlay';

  @override
  String get historyOverlayShare => 'Share image';

  @override
  String get historyOverlayExport => 'Export image';

  @override
  String get historyOverlayExportFailed => 'Could not export the image';

  @override
  String get historyOverlayEmpty => 'No tracks to overlay yet.';

  @override
  String get historyOverlayAll => 'Show all';

  @override
  String historyOverlaySummary(String days, String total, String km) {
    return '$days/$total days · $km';
  }

  @override
  String get powerSave => 'Power saving';

  @override
  String get powerSaveTip =>
      'GPS updates every 30 seconds and station animations stop.';

  @override
  String lowBatteryWarn(String level) {
    return 'Battery at $level%. Turn on power saving?';
  }

  @override
  String get syncTitle => 'Cloud sync';

  @override
  String get syncLead =>
      'Messages and track history live on the server, ready when you change devices.';

  @override
  String get syncAccount => 'Account';

  @override
  String get syncPassword => 'Password';

  @override
  String get syncLogin => 'Sign in';

  @override
  String get syncLogout => 'Sign out';

  @override
  String syncLoggedIn(String call) {
    return 'Signed in as $call';
  }

  @override
  String get syncNeedLogin => 'Sign in first';

  @override
  String get syncMode => 'Mode';

  @override
  String get syncModeOff => 'Off';

  @override
  String get syncModeManual => 'Manual';

  @override
  String get syncModeAuto => 'Auto';

  @override
  String get syncModeAutoHint =>
      'Auto pulls once at startup, then runs on the interval above.';

  @override
  String get syncMessages => 'Messages';

  @override
  String get syncTracks => 'Track history';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncRunDone => 'Synced';

  @override
  String get syncClear => 'Clear cloud data';

  @override
  String get syncClearHint =>
      'Removes this callsign\'s messages, tracks and backups from the server. Nothing on this device changes.';

  @override
  String get syncClearAsk => 'Clear the cloud data?';

  @override
  String get syncClearDone => 'Cloud data cleared';

  @override
  String get syncPlainHint =>
      'The connection is plain HTTP, so passwords and content are not encrypted.';

  @override
  String get syncLastAt => 'Last sync';

  @override
  String get syncNever => 'Never synced';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String syncTrackSummary(String days, String points) {
    return '$days days · $points points';
  }

  @override
  String syncMsgSummary(String n) {
    return '$n messages';
  }

  @override
  String get syncBackupElsewhere =>
      'Cloud backups are uploaded and restored from the backup page.';

  @override
  String get syncNoWeb => 'Not available on the web';

  @override
  String get syncBusy => 'Syncing';

  @override
  String get backupCloud => 'Cloud backup';

  @override
  String get backupCloudUpload => 'Upload';

  @override
  String get backupCloudRestore => 'Restore from cloud';

  @override
  String get backupCloudHint =>
      'Cloud backups leave out track history; tracks are kept by cloud sync.';

  @override
  String get backupCloudDone => 'Uploaded';

  @override
  String get backupCloudEmpty => 'No backups in the cloud yet';

  @override
  String get backupCloudFailed => 'Cloud operation failed';

  @override
  String get syncServer => 'Server';

  @override
  String get syncServerNow => 'Address in use';

  @override
  String get syncServerHint =>
      'Changing it signs you out. Nothing moves over from the old server.';

  @override
  String get syncCloudData => 'On the server';

  @override
  String get syncAccountHint =>
      'The account is the one on the server\'s access list, the same one the APRSNETCN link page uses.';

  @override
  String get syncContent => 'What syncs';

  @override
  String get syncContentHint =>
      'Turn both off and sync only signs in. Nothing is sent or pulled.';

  @override
  String get syncAutoEvery => 'Auto sync every';

  @override
  String syncEveryMin(String n) {
    return '$n min';
  }

  @override
  String get syncDevicesTitle => 'Signed-in devices';

  @override
  String get syncDeviceThis => 'This device';

  @override
  String get syncDeviceRemove => 'Remove';

  @override
  String get syncDeviceRemoved =>
      'Removed. That device has to sign in again on its next sync.';

  @override
  String get syncBackups => 'Cloud backups';

  @override
  String syncBackupsCount(String n) {
    return '$n in total';
  }

  @override
  String get syncDeviceHint =>
      'These are the devices signed in to this server. Remove one and it has to sign in again on its next sync.';

  @override
  String get syncNoServer =>
      'Fill in the APRSNETCN server address above first.';

  @override
  String get acnHttpPort => 'HTTP port';

  @override
  String updatePkgWelcomeTitle(String v) {
    return 'Welcome to $v';
  }

  @override
  String get updatePkgWelcomeBody =>
      'The new version is installed. The package is still in your Downloads folder. Keep it to install on another device, or delete it to free the space.';

  @override
  String get updatePkgInDownloads => 'In Downloads';

  @override
  String get updatePkgRemember => 'Do this from now on';

  @override
  String get updatePkgDelete => 'Delete the package';

  @override
  String get updatePkgKeep => 'Keep it';

  @override
  String get updatePkgKept => 'The package stays in Downloads';

  @override
  String get updatePkgSigOk => 'Signature verified';

  @override
  String get updatePkgSigBad =>
      'The package is signed with a different key, so it was deleted. Download it again from an official channel.';

  @override
  String get updatePkgSigUnknown =>
      'The package signature could not be read, so it was deleted. Download it again.';

  @override
  String get updatePkgNoFile =>
      'That package is not in Downloads any more. Download it again.';

  @override
  String get updatePkgAction => 'Update package';

  @override
  String get updatePkgAfterUpdate => 'After updating';

  @override
  String get updatePkgActionAsk => 'Ask each time';

  @override
  String get updatePkgActionDelete => 'Delete it';

  @override
  String get updatePkgActionKeep => 'Always keep';

  @override
  String get updatePkgSigChecking => 'Checking the signature';

  @override
  String get updatePkgSigMismatch => 'The signature does not match this device';

  @override
  String get updateSigMismatchTitle => 'Signature mismatch - cannot overwrite';

  @override
  String get updateSigMismatchHelp =>
      'This APK is signed differently from the APRSLocus installed on this phone, so Android will refuse to install it. The signing key changed in 2.2.0: if you are on 2.1.x or older, export a backup first, uninstall the old app, then install this APK.';

  @override
  String get updateSigGoBackup => 'Back up first';

  @override
  String get updatePkgSigUnchecked => 'Could not read the signature';

  @override
  String connectingChannel(String name) {
    return 'Connecting to $name';
  }

  @override
  String get updatePkgWhatsNew => 'What\'s new in this version';

  @override
  String get updatePkgWelcomeHello => 'The new version is installed.';

  @override
  String get updatePkgDeleteTitle => 'Keep the installer?';

  @override
  String get powerSaveOn => 'Power saver is on';

  @override
  String get powerSaveTurnOff => 'Turn off power saver';

  @override
  String get powerSaveNotice => 'Show it on screen';

  @override
  String get msgResend => 'Resend messages';

  @override
  String get msgResendTip => 'It goes again if no receipt comes back.';

  @override
  String get msgResendGap => 'Resend every';

  @override
  String get msgResendTimes => 'Resend attempts';

  @override
  String msgResendSeconds(String n) {
    return 'Every $n s';
  }

  @override
  String msgResendCount(String n) {
    return '$n×';
  }

  @override
  String msgResendPlan(String gap, String max) {
    return 'Resent every $gap s · up to $max×';
  }

  @override
  String msgResendWaiting(String s, String done, String max) {
    return 'Resends in $s s · $done/$max sent';
  }

  @override
  String msgResendFailed(String max) {
    return 'Resent $max× and still no receipt';
  }

  @override
  String msgResendOk(String times) {
    return 'Receipt came after $times× resend';
  }

  @override
  String get lowBatteryAsk => 'Ask when the battery is low';

  @override
  String get msgResendTapRetry => 'tap to send again';

  @override
  String get msgResendNoLink => 'No link is up right now, so it cannot go out.';

  @override
  String get msgResendStopped => 'Resend cancelled';

  @override
  String get rigLinkTitle => 'Hamlib (desktop)';

  @override
  String get rigLinkLead =>
      'Control frequency, mode and PTT through rigctld. The local rigctld can only run on Windows / Linux / macOS; a phone can connect to rigctld on a PC or Raspberry Pi on the same LAN.';

  @override
  String get rigConnection => 'Connection';

  @override
  String get rigAddr => 'Address';

  @override
  String get rigAddrHint => 'The machine running rigctld';

  @override
  String get rigStatus => 'Status';

  @override
  String get rigFreqMhz => 'Frequency (MHz)';

  @override
  String get rigMode => 'Mode';

  @override
  String get rigControl => 'Control';

  @override
  String get rigApply => 'Apply to rig';

  @override
  String get rigPttTest => 'Transmit 3 s';

  @override
  String get rigConnectNow => 'Connect';

  @override
  String get rigTxLink => 'Transmit';

  @override
  String get rigKeyTxTitle => 'Key PTT while transmitting';

  @override
  String get rigTxMode => 'TX mode';

  @override
  String get rigTxModeKeep => 'Keep current';

  @override
  String get rigTxFreq => 'Transmit frequency';

  @override
  String get rigDaemonCard => 'rigctld on this computer (desktop only)';

  @override
  String get rigDesktopOnlyHint =>
      'A phone or tablet cannot start a local rigctld. Use the Connection fields below to point at a PC or Raspberry Pi running rigctld on the same LAN; advanced users can also run rigctld in Termux and use 127.0.0.1.';

  @override
  String get rigDaemonSwitch => 'Start it from APRSLocus';

  @override
  String get rigDaemonReuse => 'Reuse a running rigctld';

  @override
  String get rigDaemonReuseHint =>
      'If the port already has rigctld, connect to it instead of starting a second process that fights over the same COM port. Other apps should use the same TCP port.';

  @override
  String get rigDaemonReused => 'Running (reused)';

  @override
  String get rigDaemonEnableHint =>
      'Only needed when enabled: model, serial port and baud rate. Not available on phones/tablets.';

  @override
  String get rigDaemonModel => 'Model number';

  @override
  String get rigDaemonDevice => 'Serial port';

  @override
  String get rigDaemonBaud => 'Baud rate';

  @override
  String get rigDaemonPickModel => 'Pick model from list';

  @override
  String get rigDaemonNoModels =>
      'No model list: check rigctld on this machine, or type the ID manually.';

  @override
  String get rigScanPorts => 'Scan serial ports';

  @override
  String get rigNoPorts => 'No serial ports found; enter one manually.';

  @override
  String get rigDaemonPtt => 'PTT method';

  @override
  String get rigAdvanced => 'Advanced (baud / PTT / port)';

  @override
  String get rigDaemonLog => 'rigctld log';

  @override
  String get rigDaemonLogEmpty => 'No output yet';

  @override
  String get rigDaemonState => 'State';

  @override
  String get rigDaemonRunning => 'Running';

  @override
  String get rigDaemonStopped => 'Not running';

  @override
  String get rigDaemonStarting => 'Starting…';

  @override
  String get rigDaemonExe => 'Binary';

  @override
  String get rigDaemonRestart => 'Restart rigctld';

  @override
  String get rigDaemonNoBinary =>
      'No rigctld found. Install Hamlib, or use the address above.';

  @override
  String get rigDaemonNoModel => 'Fill in the model number first.';

  @override
  String get rigDaemonInUse =>
      'The TCP port is occupied, but the connection test failed. Check that rigctld owns it, or choose another port.';

  @override
  String get rigDaemonExited =>
      'rigctld started and quit. Check the model and serial port.';

  @override
  String get rigDaemonPortBusy =>
      'The serial port is held by another program (Windows COM ports are exclusive). Close WSJT-X / flrig / HRD or whatever owns it, or point them all at this rigctld TCP port.';

  @override
  String get rigDaemonTimeout =>
      'rigctld is running but its port never came up.';

  @override
  String get rigDaemonFailed => 'rigctld would not start.';

  @override
  String get rigDaemonUnsupported => 'This platform cannot start rigctld.';

  @override
  String get rigDaemonPort => 'Port';

  @override
  String get ossHamlib => 'Hamlib · rig control';

  @override
  String get ossAllLicenses => 'Open-source licences';

  @override
  String get ossView => 'View';

  @override
  String get ossBundledNote =>
      'The Windows installer ships Hamlib rigctld, distributed under GPL-2.0-or-later.';

  @override
  String get onAirTitle => 'On-Air Friends';

  @override
  String get onAirOff => 'Off';

  @override
  String get onAirNoFreq => 'No frequency set';

  @override
  String get onAirNeedServer => 'Connect to an APRS server';

  @override
  String onAirFriendCount(String n) {
    return '$n friends';
  }

  @override
  String get onAirLead =>
      'The listening frequency rides in your beacon comment, so anyone running On-Air Friends sees it.';

  @override
  String get onAirEnable => 'Turn on On-Air Friends';

  @override
  String get onAirFreq => 'Listening frequency';

  @override
  String get onAirMode => 'Mode';

  @override
  String get onAirExtra => 'Extra';

  @override
  String get onAirExtraHint => 'Antenna, power; may be blank';

  @override
  String get onAirLegacyCompat => 'Legacy peer compatibility';

  @override
  String get onAirLegacyCompatHint =>
      'Also write the legacy OAF: segment so clients from 2.1.5 and earlier can read it. The comment gets longer.';

  @override
  String get onAirSave => 'Save';

  @override
  String get onAirSaved => 'Saved';

  @override
  String get onAirFreqBad => 'Write the frequency like 145.500';

  @override
  String get onAirFriends => 'Friends on air';

  @override
  String get onAirEmpty => 'Nobody with it on in the last 30 minutes.';

  @override
  String get onAirFilterFreq => 'Filter by frequency';

  @override
  String get onAirFilterAll => 'All';

  @override
  String get onAirQso => 'Set up a contact';

  @override
  String get onAirQsoHint => 'Write a line to set up the contact';

  @override
  String get onAirQsoSend => 'Send';

  @override
  String get onAirQsoSent => 'Sent';

  @override
  String get onAirQsoNoLink =>
      'No message link is up. Connect one on the Server page.';

  @override
  String get onAirTtlNote => 'Online means heard within the last 30 minutes.';

  @override
  String get satQso => 'Satellite QSO';

  @override
  String get satLead =>
      'Sync the ephemeris, pick a satellite, and the next pass goes out with your beacon.';

  @override
  String get satSync => 'Sync ephemeris';

  @override
  String get satSyncOk => 'Ephemeris updated';

  @override
  String get satSyncFail => 'Ephemeris not downloaded, try again later';

  @override
  String get satSatellite => 'Satellite';

  @override
  String get satNextPass => 'Next pass';

  @override
  String satPass(String pass, String el) {
    return '$pass · max $el°';
  }

  @override
  String get satNoPass => 'No pass within 24 hours';

  @override
  String get satNeedSync => 'Sync the ephemeris first';

  @override
  String get satEstimate =>
      'Pass times are computed from the ephemeris and may be a few minutes off.';

  @override
  String satFriend(String name, String pass) {
    return '$name $pass';
  }

  @override
  String onAirSameFreq(String n) {
    return '$n on your frequency';
  }

  @override
  String get mapOnlyOnAir => 'On-Air friends only';

  @override
  String get satAddTle => 'Add satellite';

  @override
  String get satTlePaste => 'Paste three lines: name, then the two data lines';

  @override
  String get satTleBad => 'That TLE is not valid';

  @override
  String get satDelete => 'Delete';

  @override
  String get satCustom => 'Custom';

  @override
  String get featureModeTitle => 'Modes & features';

  @override
  String get featureModeDesc =>
      'Standard, lightweight, lite and APRS satellite modes plus module switches';

  @override
  String get featureModes => 'Modes';

  @override
  String get satMode => 'APRS satellite mode';

  @override
  String get satModeDesc =>
      'Passes, Doppler and satellite frequencies; the RF path uses the satellite path (ARISS by default).';

  @override
  String get satModeOpen => 'Open satellite panel';

  @override
  String get satElevation => 'Elevation';

  @override
  String get satRange => 'Range';

  @override
  String get satRangeRate => 'Range rate';

  @override
  String get satUplink => 'Uplink';

  @override
  String get satDownlink => 'Downlink';

  @override
  String get satDoppler => 'Doppler shift';

  @override
  String get satPath => 'Satellite path';

  @override
  String get satPathHint =>
      'In satellite mode the RF path for TNC / audio uses this value (ARISS for ISS APRS).';

  @override
  String get satCopyDown => 'Copy downlink';

  @override
  String get satUseAsOnAir => 'Set as my listening frequency';

  @override
  String get satAos => 'AOS';

  @override
  String get satLos => 'LOS';

  @override
  String get satNoPosition =>
      'Wait for a position fix to compute elevation/azimuth.';

  @override
  String get satDopplerHint =>
      'Uplink is compensated to land on the nominal frequency at the satellite; downlink tracks the received frequency.';

  @override
  String get satCopied => 'Copied';

  @override
  String get satPoint => 'Point at satellite';

  @override
  String get satPointHint =>
      'Turn the phone to follow the arrow; elevation is how high to raise it.';

  @override
  String get satPointNoCompass =>
      'No compass on this device; relative direction is unavailable.';

  @override
  String get satPointBelow =>
      'The satellite is below the horizon; wait for the next pass.';

  @override
  String get satPointTurnRight => 'Turn right';

  @override
  String get satPointTurnLeft => 'Turn left';

  @override
  String get satPointAligned => 'Aligned';

  @override
  String get satPointElev => 'Raise';

  @override
  String get satPointTarget => 'Target azimuth';

  @override
  String get satMini => 'Mini window';

  @override
  String get satMiniOn => 'Mini window on - send a beacon from another app too';

  @override
  String get satMiniOff => 'Mini window closed';

  @override
  String get satMiniPermission =>
      'The mini window needs the \"display over other apps\" permission';

  @override
  String get satMiniUnsupported => 'The mini window is Android only';

  @override
  String get satMiniTip =>
      'When on, a small window floats over other apps: pass countdown, azimuth/elevation, Doppler-corrected frequencies and a one-tap beacon.';

  @override
  String get satSent => 'Sent';

  @override
  String get satCatalog => 'Satellite catalog';

  @override
  String get satPasses => 'Passes';

  @override
  String get satFavorites => 'Favorites';

  @override
  String get satFavHint =>
      'Passes only scan favorited satellites. Tap the star to add some.';

  @override
  String get satNoFavorites =>
      'No favorites yet. Star a few satellites to fill the pass list.';

  @override
  String get satFavAprs => 'Star APRS satellites';

  @override
  String get sat24h => '24 h';

  @override
  String get sat48h => '48 h';

  @override
  String get sat72h => '72 h';

  @override
  String get satAutoDoppler => 'Auto Doppler';

  @override
  String get satAutoDopplerHint =>
      'During a pass, write the Doppler-corrected downlink to the connected radio every 2 s (rigctld).';

  @override
  String get satTransponders => 'Transponders';

  @override
  String get satNoTransponders =>
      'No built-in transponder for this satellite; enter uplink/downlink manually.';

  @override
  String get satApply => 'Apply';

  @override
  String get satRigOff =>
      'Radio not connected: connect rigctld under Rig control first';

  @override
  String get satHeading => 'Heading';

  @override
  String get satPhonePitch => 'Phone tilt';

  @override
  String get satTone => 'Tone';

  @override
  String get satTune => 'Tune radio';

  @override
  String get satLinkNeeded =>
      'Satellites need a TNC / audio RF link; the current link is network.';

  @override
  String get satAosNow => 'AOS - satellite is up!';

  @override
  String get satInPass => 'In pass';

  @override
  String get satWaitAos => 'Waiting for AOS';

  @override
  String get satPassOver => 'Pass ended';

  @override
  String get onAirModeCustom => 'Custom';

  @override
  String get onAirModeCustomHint => 'Mode, e.g. FM';

  @override
  String get onAirModeBad => 'Mode takes letters, digits and + / . only';

  @override
  String get qsyRequest => 'QSY request';

  @override
  String get qsySetMine => 'Set as my listening frequency';

  @override
  String get qsySetDone => 'Set as listening frequency';

  @override
  String get qsyAuto => 'They ask for an automatic QSY (you can decline)';

  @override
  String get qsyNow => 'They ask for an immediate QSY';

  @override
  String get qsyManual => 'They ask for a manual QSY';

  @override
  String get oobeAdImport => 'Import from APRSdroid';

  @override
  String get oobeAdImportHint =>
      'Used APRSdroid before? Pick the .aprs file it exports to bring over your callsign, SSID, passcode and server at once.';

  @override
  String get oobeAdImportOk => 'Imported the APRSdroid profile';

  @override
  String get oobeAdImportBad =>
      'This is not an APRSdroid profile (choose a .aprs file)';

  @override
  String get oobeAdImportRead =>
      'Could not read the file. Please pick it again.';

  @override
  String get oobePasscodeAuto => 'Calculate passcode from callsign';

  @override
  String get oobePasscodeAutoHint =>
      'An APRS-IS passcode is derived from your callsign by a public rule; you do not need to request one. Leave it empty to receive only (-1).';

  @override
  String get oobePasscodeAutoDone => 'Filled in the passcode for your callsign';

  @override
  String get oobeChinaTitle => 'Mainland China operator (optional)';

  @override
  String get oobeChinaDesc =>
      'If you hold a CRAC licence, verify it here. On success it is saved on the Radio page and the APRS-IS passcode is generated and filled in. Skip this if you have no certificate or prefer not to verify (an empty passcode means receive-only).';

  @override
  String get oobeChinaVerify => 'Verify licence';

  @override
  String get oobeChinaConsent =>
      'I agree to send my name and certificate number for this lookup';

  @override
  String get oobeChinaDone =>
      'Verified. The passcode has been generated and filled in.';

  @override
  String get oobeChinaOtherCall =>
      'The certificate is registered to a different callsign; filled that in instead.';

  @override
  String get oobeChinaNeedCall => 'Enter your callsign above first.';

  @override
  String get settingsSearch => 'Search settings';

  @override
  String get settingsSearchEmpty => 'No settings match your search';

  @override
  String get settingsResults => 'Results';

  @override
  String get settingsSectionDaily => 'Radio & links';

  @override
  String get settingsSectionDisplay => 'Display & data';

  @override
  String get settingsSectionFeatures => 'Features';

  @override
  String get settingsSectionSystem => 'System & updates';

  @override
  String get settingsSectionSupport => 'Backup & support';

  @override
  String get themeDesc => 'Colors · icons · fonts';

  @override
  String get oobeChinaPrompt =>
      'Detected a B callsign. After verifying your CRAC licence, the app will generate and fill in the APRS-IS passcode for you.';

  @override
  String get oobeChinaVerifyFree => 'Verify licence (passcode generated)';

  @override
  String get oobeChinaSkipHint =>
      'You can continue without verifying; an empty passcode means receive-only.';

  @override
  String get oobeChinaNoService =>
      'This build has no certificate lookup service configured, so online verification is unavailable. Leave the passcode empty to receive only, or retry later on the Radio page.';

  @override
  String get settingsLayoutTitle => 'Layout';

  @override
  String get settingsLayoutList => 'List';

  @override
  String get settingsLayoutClassic => 'Classic cards';

  @override
  String get cracPasscodeGenerated =>
      'APRS-IS passcode generated from callsign';

  @override
  String get settingsContents => 'Contents';

  @override
  String get msgTxPath => 'Message path';

  @override
  String get msgTxPathTip =>
      'Direct messages, bulletins, position requests and acks use this link. Position/status beacons still follow the transmit settings above.';

  @override
  String get beaconRateSection => 'Beacon rate';

  @override
  String get beaconContentSection => 'Beacon content';

  @override
  String get beaconStatusSection => 'Status';

  @override
  String get chatNew => 'New';

  @override
  String get chatSearchHint => 'Search conversations or callsigns';

  @override
  String get chatNoResult => 'No matching conversations';

  @override
  String get telemetryWaiting => 'Waiting for telemetry';

  @override
  String get telemetryRawOnly =>
      'No parameter definitions yet; showing raw values';

  @override
  String get telemetryAnalog => 'Analog';

  @override
  String get telemetryBits => 'Digital';

  @override
  String get telemetryProject => 'Project';

  @override
  String get aprsTelemetry => 'Telemetry';

  @override
  String get startTitle => 'Get started';

  @override
  String get quickTipsTitle => 'Quick actions';

  @override
  String get tipMapGestures =>
      'Map: tap a station for details, long-press it to send a quick message, pinch to zoom.';

  @override
  String get tipChatGestures =>
      'Chats: swipe left to delete, long-press to manage, and use + for a new chat, broadcast or group.';

  @override
  String get tipMessageActions =>
      'Messages: long-press a bubble to copy, translate or resend; tap a failed bubble to retry.';

  @override
  String get tipCopyRaw =>
      'Packets / logs: long-press any row to copy the raw frame.';

  @override
  String get tipSettingsSearch =>
      'Settings: use the top search, or the contents button on a subpage to jump to a section.';

  @override
  String get tipBeacon =>
      'Send position: connect a link and get a fix first, then use the send button on the map or Messages page.';

  @override
  String get chatEmptyHint =>
      'Use + in the top-right to start a chat, or pick an existing one on the left.';

  @override
  String get chatNoConvHint =>
      'Use + in the top-right to create a chat, broadcast or group.';

  @override
  String get codeContributionK10 => 'UV-K10 Pro BLE APRS';

  @override
  String get codeContributionsSource =>
      'List from the GitHub repo · auto-updates when online';

  @override
  String get quickTexts => 'Quick texts';

  @override
  String get quickTextsHint =>
      'Tap to send immediately, long-press to fill the input';

  @override
  String get quickTextsEmpty => 'No quick texts yet — tap Manage to add one';

  @override
  String get quickTextsManage => 'Manage quick texts';

  @override
  String get quickTextsAddHint => 'Enter a quick text (up to 67 chars)';

  @override
  String get miniShowItems => 'Small window fields';

  @override
  String get miniShowItemsHint =>
      'Tick the readings shown in the small window; satellite mode still shows pass countdown, azimuth and elevation.';

  @override
  String get miniStyle => 'Window style';

  @override
  String get miniStyleStandard => 'Standard';

  @override
  String get miniStyleCompact => 'Compact';

  @override
  String get miniStyleLarge => 'Large';

  @override
  String get miniBeaconCountdown => 'TX countdown';

  @override
  String get packetLive => 'Live updates on';

  @override
  String get packetPaused => 'Live updates paused';

  @override
  String get packetResume => 'Resume live';

  @override
  String get packetCopyFiltered => 'Copy filtered results';

  @override
  String get mapSourcesTitle => 'Map data sources';

  @override
  String get mapSourcesDesc =>
      'Base maps and tiles come from the services below (vector maps are rendered on the client); thanks to them APRS stations can be seen on a map.';

  @override
  String get osMapSources => 'Map sources';

  @override
  String get osMapSourcesDesc =>
      'Amap · Tencent · Baidu · Tianditu · OpenStreetMap · CARTO · Esri · OpenTopoMap';

  @override
  String get tncFramingText => 'Radio text output (read directly)';

  @override
  String get tncFramingTextHint =>
      'Not a TNC: the radio emits two text lines (header + info body) on its PC / GPS port and the app reads them directly — no AX.25, no KISS. Receive-only; received packets still appear on the map and can be gated to APRS-IS.';

  @override
  String get onAirTtlMinutes => 'Time range (minutes)';

  @override
  String get onAirMaxKm => 'Distance range (km, 0 = unlimited)';

  @override
  String get onAirRangeHint =>
      'Only friends inside the range are shown; distance uses your position, and friends without coordinates are not filtered by distance.';

  @override
  String get gpsAdaptive => 'Slow down when still';

  @override
  String get gpsAdaptiveHint =>
      'When moving slowly or standing still, GPS sampling backs off to 5–15 s and returns to your interval once you move. Saves power and heat.';

  @override
  String get k10TxSchedule => 'Schedule';

  @override
  String get k10TxScheduleFollow => 'Follow app timer';

  @override
  String get k10TxScheduleIndependent => 'Independent timer';

  @override
  String get k10TxInterval => 'Independent interval (s)';

  @override
  String get k10TxFollowHint =>
      'Follow mode: when the app sends an automatic beacon, the K10 sends one frame on RF too; nothing extra when the app itself is already on RF.';

  @override
  String get k10TxIndependentHint =>
      'Independent mode: the K10 transmits on its own interval regardless of the app auto-report switch; the radio minimum beacon interval still applies.';

  @override
  String get k10TxFollowNeedsApp =>
      'Turn on Auto report on the home page first; the follow timer needs it.';

  @override
  String get k10TxFollowUseIndependent =>
      'The app is already transmitting on RF, so follow mode would duplicate; use the independent timer or change the transmit source.';

  @override
  String get k10TxDuplicateRf =>
      'The app RF beacon is on; adding the K10 independent timer would duplicate traffic. Turn off the RF beacon first.';

  @override
  String get k10TxMessage => 'Message';

  @override
  String get autoPerf => 'Automatic performance mode';

  @override
  String get autoPerfHint =>
      'When frames keep dropping, frosted glass and pulse animations turn off; they come back when the frame rate recovers. Turn this off to keep the current look always.';

  @override
  String get k10GuideTitle => 'K10 Pro quick guide';

  @override
  String get k10GuideConnect => 'Connect the radio';

  @override
  String get k10GuideConnectHint =>
      'Turn on the radio’s Bluetooth, close the manufacturer app if it is using the radio, then scan and connect on the device page.';

  @override
  String get k10GuidePrepare => 'Prepare radio messaging';

  @override
  String get k10GuideReadHint =>
      'Turn on Bluetooth on the radio, then connect in the app and tap “Read from radio”. If you use a data cable, enter USB programming mode on the radio.';

  @override
  String get k10GuideCallCompare => 'Callsign (app / radio)';

  @override
  String get k10GuideReceiveHint =>
      'Enable APRS reception on the APRS channel you use and check the packet count in Link topology. Use Bluetooth for live traffic and USB for settings and history.';

  @override
  String get k10GuideSeparateCalls =>
      'RF uses the radio’s callsign and SSID. APRS-IS uses the app’s login callsign. Ask the other station to reply to the radio’s full callsign.';

  @override
  String get k10GuideBeaconTitle => 'Send positions and beacons';

  @override
  String get k10GuideBeaconRadio =>
      'Wait for a fix if using the radio’s GPS. For a fixed beacon, enter latitude, longitude, and altitude. You can also sync the phone’s position over Bluetooth. Set the interval on the radio for radio-timed beacons.';

  @override
  String get k10GuideBeaconApp =>
      'For app-controlled beaconing, set the radio’s beacon interval to 0 and select app timing. Send a beacon manually and confirm reception before enabling automatic transmission.';

  @override
  String get k10GuideHistoryHint =>
      'Choose Inbox, Sent, or Beacons and reports, then tap Read radio. You can read over Bluetooth or USB and view saved records offline.';

  @override
  String get k10GuideRelayHint =>
      'Use Offline digipeater to relay on the same RF channel. For app ACKs, turn off the radio’s native auto reply and enable Offline message ACK.';

  @override
  String get k10GuideGateHint =>
      'Use a receive-only iGate to upload RF packets through a verified APRS-IS connection. Choose two-way iGate for Internet messages to local stations, then follow the consent prompts on the Devices page.';

  @override
  String get k10GuideEnableHint =>
      'For this connection, regular messages use the K10 Pro. Position reports use the route chosen in position settings.';

  @override
  String get k10GuideTest => 'Send a test message';

  @override
  String get k10GuideTestHint =>
      'Use the same APRS frequency on both radios and enable APRS reception at the other end. In Messages, enter the complete callsign and SSID, then send a short message such as hello.';

  @override
  String get k10GuidePreamble =>
      'Check the preamble in the radio’s APRS settings. Start with 300 ms for a first test.';

  @override
  String get k10GuideNativeReply =>
      'Turn off the radio’s built-in auto-reply before enabling app acknowledgments.';

  @override
  String get k10GuideHeader =>
      'Check the callsign, destination and path in the radio’s APRS settings.';

  @override
  String get k10GuideUnavailable =>
      'Radio transmission is unavailable. Check the status on the device page.';

  @override
  String get k10AdvancedTitle => 'Advanced transmission, relay and gateways';

  @override
  String get k10SmsEnable => 'Enable radio messaging for this connection';

  @override
  String get k10SmsRoute => 'Send via K10 Pro RF';

  @override
  String get k10SmsReady => 'Radio messaging is ready';

  @override
  String get k10SmsSetupHint =>
      'Open the guide to check the connection and radio messaging setup.';

  @override
  String get k10SmsBytesHint =>
      'Radio messages have a byte limit. Shorten the text or digipeater path.';

  @override
  String get k10SmsInvalid =>
      'Check the complete recipient callsign and message format.';

  @override
  String get k10SmsQueued => 'Queued for radio transmission';

  @override
  String get k10SmsAck => 'Acknowledged by the recipient';

  @override
  String get k10SmsRouteChanged =>
      'The send route changed. Check the route and send again.';

  @override
  String get k10TopoTitle => 'K10 Pro link topology';

  @override
  String get k10TopoBle => 'Bluetooth connected';

  @override
  String get k10TopoUsb => 'USB connected · Settings and history';

  @override
  String get k10TopoRf => 'Nearby RF stations';

  @override
  String get k10TopoReceiving => 'Live reception ready';

  @override
  String get k10TopoActivity => 'Link activity';

  @override
  String get k10TopoRx => 'Native packets received';

  @override
  String get k10TopoTx => 'Transmissions accepted by radio';

  @override
  String get k10TopoQueue => 'Send queue';

  @override
  String get k10TopoSubmitting => 'Submitting to the radio';

  @override
  String get k10TopoLastSms => 'Latest radio message';

  @override
  String get k10InteropTitle => 'K10 integration';

  @override
  String get k10InteropMode => 'Who beacons';

  @override
  String get k10ModeRadio => 'Radio beacons (recommended)';

  @override
  String get k10ModeApp => 'App timer (experimental)';

  @override
  String get k10AutoFeed => 'Auto-sync position to radio';

  @override
  String get k10AutoFeedHint =>
      'While connected, push the phone position into the radio every 30 s (the radio screen shows the current point); beacons still use the radio’s own interval.';

  @override
  String get k10AppModeHint =>
      'The app schedules and builds packets. The K10 transmits them. Set the radio beacon interval to 0.';

  @override
  String get rfRelayTitle => 'RF relay and feedback';

  @override
  String get rfRelayHint =>
      'TNC, audio/WLAN and K10 share relay rules. Select one RF link. Downlink uses the existing two-way iGate switch; re-enable relaying after disconnecting.';

  @override
  String get rfK10Arm => 'Allow shared relay and iGate for this connection';

  @override
  String get rfK10Hint =>
      'K10 forwarding requires app mode and a fresh read of the radio settings. Set the radio’s beacon interval to 0, then follow the consent prompts.';

  @override
  String get k10RfExtensionsHint =>
      'RF extensions apply to this connection. Internet-to-RF messages require the global two-way iGate and use the radio’s callsign on RF. Digipeating uses the original AX.25 frames.';

  @override
  String get k10RfDigi => 'Digipeater (RF → RF)';

  @override
  String get k10RfWideLimit => 'Maximum WIDE class n';

  @override
  String get k10RfWideHint =>
      'Default: WIDE1-1 only. WIDE2 through WIDE7 are available; raise the limit only in line with the local APRS digipeater plan to avoid channel congestion.';

  @override
  String get k10RfGate => 'iGate downlink (APRS-IS → RF)';

  @override
  String get k10RfAllowlist =>
      'Position callsign allowlist (comma-separated; submit to apply)';

  @override
  String get k10RfAutoAck => 'Automatic RF ACK';

  @override
  String get k10RfBeaconFeedback => 'RF beacon reception feedback';

  @override
  String get k10RfWaitIngress => 'Waiting for RF ingress (120 s)';

  @override
  String get k10RfIngress => 'RF ingress observed';

  @override
  String get k10RfNoIngress =>
      'No RF ingress observed (not proof of TX failure)';

  @override
  String get k10RfWaitAck => 'Waiting for message ACK (5 min)';

  @override
  String get k10RfAck => 'Message ACK received';

  @override
  String get k10RfRej => 'Message REJ received';

  @override
  String get k10RfNoAck => 'No ACK observed (not proof of delivery failure)';

  @override
  String get k10RfTxAccepted =>
      'Link accepted TX request (not delivery confirmation)';

  @override
  String get k10RfTxUnconfirmed =>
      'TX not confirmed; check the radio and connection';

  @override
  String get rfDigiConfirmTitle => 'Enable RF digipeating?';

  @override
  String get rfDigiConfirmBody =>
      'Packets from other stations will be repeated on RF as-is, occupying the local channel. Make sure it is legal and within your licence. Applies to this connection only.';

  @override
  String get rfForwardCallsHint =>
      'e.g. N0CALL, BG7LZQ-9 (empty = no downlink beacons)';

  @override
  String get rfBlockMode => 'Switch to App timer mode first';

  @override
  String get rfBlockLink => 'Connect the radio first';

  @override
  String get rfBlockConsent => 'RF transmit consent is missing';

  @override
  String get rfBlockNoSnapshot =>
      'Read the radio config in APRS settings first';

  @override
  String get rfBlockFirmware =>
      'Requires Chinese 8.01 firmware starting at 8.01.49 or English 8.02 firmware';

  @override
  String get rfBlockStale => 'Config is stale, read it again';

  @override
  String get rfBlockInterval => 'Set the radio beacon interval to 0';

  @override
  String get rfBlockCall => 'Set a valid callsign and SSID on the radio';

  @override
  String get rfBlockUncertain =>
      'The radio’s transmit response timed out. Read the radio APRS settings again to check the link.';

  @override
  String get clockMode => 'Clock mode';

  @override
  String get clockModeDesc =>
      'Landscape display: callsign, UTC and propagation';

  @override
  String get clockLayout => 'Layout';

  @override
  String get clockLayoutClassic => 'Classic columns';

  @override
  String get clockLayoutMinimal => 'Minimal large';

  @override
  String get clockLayoutRetro => 'Retro panel';

  @override
  String get clockStyle => 'Style';

  @override
  String get clockStyleDark => 'Deep space';

  @override
  String get clockStyleAmber => 'Amber CRT';

  @override
  String get clockShowSeconds => 'Show seconds';

  @override
  String get clockShowLocal => 'Show local time';

  @override
  String get clockShowDate => 'Show date';

  @override
  String get clockShowGrid => 'Show grid';

  @override
  String get clockShowBands => 'Show band conditions';

  @override
  String get clockShowStats => 'Show packet stats';

  @override
  String get clockApply => 'Apply';

  @override
  String get clockLayoutHamclock => 'HamClock board';

  @override
  String get clockBoardMode => 'Board mode';

  @override
  String get clockBoardStandard => 'Standard';

  @override
  String get clockBoardContest => 'Contest';

  @override
  String get clockBoardPropagation => 'Propagation';

  @override
  String get viewOnAprsTv => 'View on APRS.tv';

  @override
  String get viewOnOtherMaps => 'View on other maps';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get mapOsm => 'OpenStreetMap';

  @override
  String get mapAmap => 'AMap';

  @override
  String get mapBaidu => 'Baidu Maps';

  @override
  String get featureLight => 'Lightweight mode';

  @override
  String get featureLightDesc =>
      'Map stays on screen with simpler tabs; no draggable sheet, floating layers or floating nav.';

  @override
  String get featureLightBlocks =>
      'Modules are off in lightweight mode; switch back to standard or classic mode to choose them.';

  @override
  String get mapTools => 'Map tools';

  @override
  String get trackGroup => 'Track groups';

  @override
  String get onAirShowFriends => 'Show On-Air Friends';

  @override
  String get onAirShowFriendsHint =>
      'This only hides the On-Air Friends row on the map; listening and transmission settings are unchanged.';

  @override
  String get aprsStatusInterval => 'Status packet upload interval';

  @override
  String get aprsStatusIntervalHint =>
      '0 = no repeat uploads after connecting; the registration status packet (version and platform) is still sent on connect.';

  @override
  String get stationSourceFilter => 'Data source';

  @override
  String get stationTimeRange => 'Time range';

  @override
  String get boxProtocolTitle => 'BOX protocol document';

  @override
  String get boxProtocolHint =>
      'Serial / Bluetooth line protocol: commands, config keys, events and examples';

  @override
  String get boxProtocolOpen => 'Open protocol document';

  @override
  String get propagationLayer => 'Propagation forecast';

  @override
  String get propagationGrayline => 'Grayline';

  @override
  String get k10SetupChoose => 'What do you want to do with the radio?';

  @override
  String get k10SetupAllFeatures =>
      'All features · Messages, digipeater and beacon';

  @override
  String get k10SetupFirstSteps =>
      'Enable Bluetooth on the radio and connect to the K10 Pro. Put both radios on the same APRS frequency. Apply the setup, review the changes and wait for Bluetooth to reconnect if needed. Send a test message to the other station’s full callsign, then check Link topology for packets, the TX queue and acknowledgements.';

  @override
  String get k10SetupHowItWorks => 'How each feature works';

  @override
  String get k10TopoReady => 'Ready';

  @override
  String get k10SetupAllFeaturesHint =>
      'Use radio messaging, automatic acknowledgements, digipeating, and manual position beacons together. Digipeating follows the existing path rules. Scheduled beacons and two-way iGate are optional.';

  @override
  String get k10SetupReceive => 'See nearby stations';

  @override
  String get k10SetupMessages => 'Send radio messages from the phone';

  @override
  String get k10SetupRadioBeacon => 'Let the radio send its position';

  @override
  String get k10SetupAppBeacon => 'Send a position from the app';

  @override
  String get k10SetupDigi => 'Repeat packets offline';

  @override
  String get k10SetupAck => 'Acknowledge radio messages automatically';

  @override
  String get k10SetupReceiveGate => 'One-way gateway · Radio to Internet';

  @override
  String get k10SetupTwoWay => 'Two-way gateway · Includes local messages';

  @override
  String get k10SetupUsb => 'USB programming and history';

  @override
  String get k10SetupConfigure => 'Set up this mode';

  @override
  String get k10SetupReview => 'Review configuration changes';

  @override
  String k10SetupTakeover(String source) {
    return 'The shared radio source for repeating and gateways will switch from $source to K10 Pro.';
  }

  @override
  String get k10SetupRestartHint =>
      'The radio will be asked to restart. Leave it powered on while Bluetooth reconnects and the app verifies the settings.';

  @override
  String get k10SetupNoWrite =>
      'Only app settings are needed. The radio can stay online.';

  @override
  String get k10SetupConnectionHint =>
      'Turn on Bluetooth on the radio and close the manufacturer app if connected. Search and select your radio by its current name.';

  @override
  String get k10SetupBluetoothPermission =>
      'Allow APRSLocus to scan for and connect to Bluetooth devices.';

  @override
  String get k10SetupNetworkHint =>
      'This mode needs a verified APRS-IS login. Enter your server and login in connection settings, then connect and wait for verification.';

  @override
  String get k10SetupWaiting =>
      'Waiting for Bluetooth to reconnect after the radio restarts…';

  @override
  String get k10SetupVerifying => 'Reading back the radio settings…';

  @override
  String get k10SetupReconnectFailed =>
      'Settings were saved. Bluetooth did not return in time. Reconnect and read them when the radio is back at its home screen.';

  @override
  String get k10SetupVerifyFailed =>
      'A radio restart was requested, but the settings could not be verified. Check the Bluetooth connection and tap “Read from radio”.';

  @override
  String get k10SetupConsent =>
      'Complete the consent prompts for this mode before applying it.';

  @override
  String get k10SetupIdentity => 'Radio callsign and SSID';

  @override
  String get k10SetupIdentityHint =>
      'Leave blank to use the saved radio values. Enter the callsign separately from the SSID (0 to 15).';

  @override
  String get k10SetupUseStoredFix => 'Use the radio’s saved fixed position';

  @override
  String get k10SetupApplied =>
      'Mode applied. Open link topology to see the connection and packet counts.';

  @override
  String get k10SetupLive => 'Configured route';

  @override
  String get k10SetupPreview => 'Route preview';

  @override
  String get k10SetupManual => 'Send manually';

  @override
  String get k10SetupSendBeacon => 'Send one position beacon';

  @override
  String get k10SetupAppBeaconHint =>
      'Send the app’s current position through the radio. Send once manually or turn on the app timer. This setting turns off the radio’s own beacon timer.';

  @override
  String get k10SetupDigiHint =>
      'Repeat eligible packets on the same APRS frequency. The sending station needs a relay path such as WIDE1-1. Keep Bluetooth connected.';

  @override
  String get k10SetupAckHint =>
      'The app sends an ACK through the radio for message IDs addressed to the full radio callsign. This turns off the radio’s built-in auto-reply.';

  @override
  String get k10SetupReceiveGateHint =>
      'Upload eligible packets received by the radio through a verified APRS-IS connection.';

  @override
  String get k10SetupTwoWayHint =>
      'Upload eligible radio packets. Internet messages may go over RF to recently heard local stations under the existing gateway rules.';

  @override
  String get k10SetupReplacesRoles =>
      'This switches the K10 Pro to the selected task and restores any app routes it previously took over.';

  @override
  String get k10SetupGateShared =>
      'Other connected radio links can also upload under the app’s gateway rules.';
  @override
  String get gpsDebug => "GPS debugging";

  @override
  String get gpsDebugDesc => "Record raw fixes and filter decisions to diagnose drift or missing fixes";

  @override
  String get gpsDebugRecord => "Record detailed data";

  @override
  String get gpsDebugHint => "When on, records every raw fix, status change, coarse-fix, jump and stationary decision; keeps up to 2,000 entries for this run, ready to copy and export.";

  @override
  String get gpsDebugOpen => "Open GPS debug log";

  @override
  String get gpsDebugTitle => "GPS debug log";

  @override
  String get gpsDebugLive => "Current location status";

  @override
  String get gpsDebugService => "Location service";

  @override
  String get gpsDebugRunning => "Running";

  @override
  String get gpsDebugStopped => "Not running";

  @override
  String gpsDebugCounts(String raw, String accepted, String ignored, String track) => "Raw $raw · Accepted $accepted · Ignored $ignored · Track $track";

  @override
  String get gpsDebugEmpty => "No entries yet. Turn on the switch above and wait for a fix, or try switching apps/foreground and checking the location service.";

  @override
  String get gpsDebugOff => "Recording is off; turn on the switch above to start.";

  @override
  String get gpsDebugCheck => "Check location service";

  @override
  String get gpsDebugPrivacy => "Stored only in this device's memory; never uploaded or written to a database. Turning the switch off stops recording; clearing the log or quitting the app removes it. Entries include latitude/longitude, accuracy, speed and satellites, so check who receives them before copying or sharing.";

  @override
  String get beaconIncludePressure => "Pressure";

  @override
  String get beaconPressureHint => "Android barometer reading (hPa). When on, the beacon comment appends BARO=1013.2hPa; nothing is sent without a sensor or a reading.";

  @override
  String get themePresetNewYear => "New Year";

  @override
  String get propSectionTitle => "Additional overlays";

  @override
  String get propVhfLayer => "VHF/UHF propagation";

  @override
  String get propHfLayer => "HF grayline";

  @override
  String get propModeRx => "Receive";

  @override
  String get propModeTx => "Transmit";

  @override
  String get propLegendRxTitle => "Required remote TX";

  @override
  String get propLegendTxTitle => "RX signal margin";

  @override
  String get propLegendHfTitle => "HF propagation";

  @override
  String get propConfigTitle => "Propagation settings";

  @override
  String get propTxPower => "TX power";

  @override
  String get propRxTiers => "Receive power tiers (W)";

  @override
  String get propTabBasic => "Basic";

  @override
  String get propTabAdvanced => "Advanced";

  @override
  String get propFrequency => "Frequency (MHz)";

  @override
  String get propTxHeight => "Local antenna (m)";

  @override
  String get propRxHeight => "Remote antenna (m)";

  @override
  String get propTxGain => "Local gain (dBi)";

  @override
  String get propRxGain => "Remote gain (dBi)";

  @override
  String get propCableLoss => "Cable loss (dB)";

  @override
  String get propRxSensitivity => "RX sensitivity (dBm)";

  @override
  String get propNoiseEnv => "Noise floor";

  @override
  String get propNoiseQuietRural => "Quiet rural";

  @override
  String get propNoiseRural => "Rural";

  @override
  String get propNoiseSuburban => "Suburban";

  @override
  String get propNoiseUrban => "Urban";

  @override
  String get propRadius => "Radius";

  @override
  String get propOpacity => "Opacity";

  @override
  String get propPalette => "Palette";

  @override
  String get propPaletteStandard => "Standard";

  @override
  String get propPaletteColorblind => "Colorblind";

  @override
  String get propResetDefaults => "Reset";

  @override
  String get propTropoSub => "Sub-refraction";

  @override
  String get propTropoStd => "Standard";

  @override
  String get propTropoSuper => "Super-refraction";

  @override
  String get propTropoDuct => "Ducting";

  @override
  String get propWeatherStdHint => "Standard atmosphere";

  @override
  String get propErrDemOffline => "No cached DEM tiles";

  @override
  String get propErrDemLoad => "DEM load failed";

  @override
  String get propRetry => "Retry";

  @override
  String get propInspectLoss => "Loss";

  @override
  String get propInspectRx => "Level";

  @override
  String get propInspectReqTx => "Req TX";

  @override
  String get propApply => "Apply";
  @override
  String get propAntennaLength => 'Antenna length (cm)';
  @override
  String get propStationElevation => 'Station elevation (m ASL)';
  @override
  String get propAuto => 'Auto';
  @override
  String get propElevSourceGps => 'GPS';
  @override
  String get propElevSourceDem => 'DEM';

  @override
  String get propInvalidRange => "Out of range";

  @override
  String get propInvalidTiers => "Tiers must increase";

}
