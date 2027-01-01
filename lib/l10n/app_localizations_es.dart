// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appName => 'APRSlocus';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Cancelar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get back => 'Atrás';

  @override
  String get next => 'Siguiente';

  @override
  String get finish => 'Finalizar y conectar';

  @override
  String get previous => 'Anterior';

  @override
  String get search => 'Buscar';

  @override
  String get settings => 'Ajustes';

  @override
  String get greetMorning => 'Buenos días, ';

  @override
  String get greetNoon => 'Buen mediodía, ';

  @override
  String get greetAfternoon => 'Buenas tardes, ';

  @override
  String get greetEvening => 'Buenas noches, ';

  @override
  String get greetNight => 'Hola, ';

  @override
  String get about => 'Acerca de';

  @override
  String get logout => 'Salir';

  @override
  String get retry => 'Reintentar';

  @override
  String get all => 'Todo';

  @override
  String get online => 'En línea';

  @override
  String get offline => 'Sin conexión';

  @override
  String get moving => 'En movimiento';

  @override
  String get emergency => 'Emergencia';

  @override
  String get fixed => 'Fijo';

  @override
  String get infrastructure => 'Digipeater';

  @override
  String get weather => 'Meteorología';

  @override
  String get fmo => 'FMO';

  @override
  String get mobile => 'Móvil';

  @override
  String get favorite => 'Favorito';

  @override
  String get grid => 'Cuadrícula';

  @override
  String get callsign => 'Indicativo';

  @override
  String get speed => 'Velocidad';

  @override
  String get altitude => 'Altitud';

  @override
  String get course => 'Rumbo';

  @override
  String get distance => 'Distancia';

  @override
  String get bearing => 'Azimut';

  @override
  String get lastSeen => 'Última señal';

  @override
  String get latitude => 'Latitud';

  @override
  String get longitude => 'Longitud';

  @override
  String get station => 'Estación';

  @override
  String get stations => 'Estaciones';

  @override
  String get messages => 'Mensajes';

  @override
  String get packets => 'Paquetes';

  @override
  String get map => 'Mapa';

  @override
  String get home => 'Inicio';

  @override
  String get connection => 'Conexión';

  @override
  String get connected => 'Conectado';

  @override
  String get disconnected => 'Sin conexión';

  @override
  String get connecting => 'Conectando';

  @override
  String get reconnect => 'Reconectar';

  @override
  String get server => 'Servidor';

  @override
  String get port => 'Puerto';

  @override
  String get passcode => 'Passcode';

  @override
  String get beacon => 'Baliza de posición';

  @override
  String get beaconInterval => 'Intervalo de baliza (s)';

  @override
  String get nextBeacon => 'Próxima baliza';

  @override
  String get beaconsSent => 'Balizas enviadas';

  @override
  String get symCatVehicles => 'Vehículos / Tráfico';

  @override
  String get symCatBuildings => 'Edificios / Servicios';

  @override
  String get symCatNature => 'Meteorología / Naturaleza';

  @override
  String get symCatAirWater => 'Aire / Agua';

  @override
  String get symCatComms => 'Comunicaciones / Otros';

  @override
  String get homeBadgeLabel => 'Insignia en inicio';

  @override
  String get homeBadgePickTitle => 'Elegir insignia para el inicio';

  @override
  String get homeBadgePickDesc =>
      'Elige una de tus insignias para mostrarla en el inicio';

  @override
  String get simLocationHint => 'Usar una ubicación simulada (sin GPS)';

  @override
  String get speedTierRules => 'Niveles de velocidad';

  @override
  String get restoreDefaults => 'Restaurar valores predeterminados';

  @override
  String get speedTierDesc =>
      'Cuanto más rápido te mueves, más a menudo se reporta; cada nivel puede tener su propio intervalo e icono (vacío = mi símbolo).';

  @override
  String get speedTierShortIntervalWarn =>
      'Intervalos inferiores a 60 s aumentan notablemente la carga del servidor; se recomiendan 60 s o más.';

  @override
  String get addSpeedTier => 'Añadir nivel de velocidad';

  @override
  String get maxSpeedTiers => 'Máximo 5 niveles de velocidad';

  @override
  String get iconDefaultMySymbol => 'Icono · Predeterminado (mi símbolo)';

  @override
  String iconNamed(String name) {
    return 'Icono · $name';
  }

  @override
  String everyNSeconds(String sec) {
    return 'Cada $sec s';
  }

  @override
  String get tierIdleTitle => 'Editar · Nivel reposo/baja velocidad';

  @override
  String get tierSpeedTitle => 'Editar · Nivel de velocidad';

  @override
  String get minSpeedKmh => 'Velocidad mínima (km/h)';

  @override
  String get intervalSeconds => 'Intervalo de reporte (s)';

  @override
  String get idleTierDesc =>
      'Las velocidades por debajo del primer nivel móvil se reportan con este nivel';

  @override
  String get intervalLabel => 'Intervalo';

  @override
  String get unitSeconds => 's';

  @override
  String get pickBeaconIconDesc =>
      'Elige un icono de baliza · «Predeterminado» mantiene mi símbolo';

  @override
  String get defaultLabel => 'Predeterminado';

  @override
  String get deleteThisTier => 'Eliminar este nivel';

  @override
  String get idleTierNotDeletable => 'El nivel de reposo no se puede eliminar';

  @override
  String get errMinSpeedInt => 'La velocidad mínima debe ser un entero ≥ 1';

  @override
  String get errIntervalInt =>
      'El intervalo debe ser un entero de al menos 5 s';

  @override
  String get errTierDuplicate =>
      'Ese nivel ya existe; los umbrales deben ser distintos';

  @override
  String get wsUrlOptional => 'URL de WebSocket (opcional)';

  @override
  String get countryUnrestricted =>
      'Sin país seleccionado · sin restricción (todas las estaciones)';

  @override
  String get weatherWidget => 'Widget del tiempo';

  @override
  String get groupChatLabel => 'Chats grupales';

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
    return '¿Eliminar los $n mensajes de chat? Esta acción no se puede deshacer.';
  }

  @override
  String get weatherSimFollowLive => 'Seguir en vivo';

  @override
  String get wxClear => 'Despejado';

  @override
  String get wxCloudy => 'Nublado';

  @override
  String get wxOvercast => 'Cubierto';

  @override
  String get wxLightRain => 'Lluvia ligera';

  @override
  String get wxModerateRain => 'Lluvia moderada';

  @override
  String get wxHeavyRain => 'Lluvia fuerte';

  @override
  String get wxStormRain => 'Lluvia torrencial';

  @override
  String get wxThunder => 'Tormenta eléctrica';

  @override
  String get wxSnow => 'Nieve';

  @override
  String get wxFog => 'Niebla';

  @override
  String get weatherSimTitle =>
      'Simulación del tiempo (vista previa de fondo/efectos/consejos)';

  @override
  String get weatherSimDesc =>
      'Tras elegir, toca la píldora del tiempo en la barra superior para previsualizar; «Seguir en vivo» restaura el tiempo real';

  @override
  String get restartWizardConfirm =>
      'Se abrirá de nuevo el asistente inicial para configurar indicativo, región de recepción, etc.\nTus ajustes actuales se conservan; podrás seguir usando la app al terminar.';

  @override
  String get restartWizardButton => 'Ejecutar de nuevo';

  @override
  String get pasteAprsPacketHint =>
      'Pega un paquete APRS sin procesar, p. ej.\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>Estación de prueba';

  @override
  String beaconsSentCount(String n) {
    return '$n';
  }

  @override
  String get myBadgesAndAchievements => 'Mis insignias y logros';

  @override
  String get quitApp => 'Salir de la app';

  @override
  String get quitAppDesc =>
      'Al salir, APRSlocus detiene el reporte de ubicación y la recepción en segundo plano, y finaliza el proceso.';

  @override
  String get symCar => 'Coche';

  @override
  String get openInBrowser => 'Abrir en el navegador';

  @override
  String get badgeWall => 'Muro de insignias';

  @override
  String get achievementWall => 'Muro de logros';

  @override
  String get mapTypeCartoPositron => 'Carto Positron (vector claro)';

  @override
  String get mapTypeCarto => 'Carto claro';

  @override
  String get mapTypeCartoDark => 'Carto oscuro';

  @override
  String get mapTypeCartoVoyager => 'Carto Voyager';

  @override
  String get mapTypeOsm => 'OSM estándar';

  @override
  String get mapTypeOsmHot => 'OSM humanitario';

  @override
  String get mapTypeOpenTopo => 'OpenTopo terreno';

  @override
  String get terrainGroup => 'Terreno';

  @override
  String get mapTypeEsriTopo => 'Esri topo (curvas)';

  @override
  String get mapTypeEsriRelief => 'Esri relieve sombreado';

  @override
  String get mapTypeEsriHillshade => 'Esri sombreado';

  @override
  String get tiandituGroup => 'Tianditu';

  @override
  String get mapTypeTianditu => 'Tianditu vectorial';

  @override
  String get mapTypeTiandituImg => 'Tianditu imágenes';

  @override
  String get mapTypeTiandituTer => 'Tianditu terreno';

  @override
  String get mapTypeEsriStreet => 'Esri calles';

  @override
  String get mapTypeEsriSat => 'Esri imágenes';

  @override
  String get simulatedKeepAlive => 'Ubicación simulada · keep-alive';

  @override
  String get symCatEmergency => 'Emergencias';

  @override
  String get symSmallAircraft => 'Avioneta';

  @override
  String myPositionSet(String grid) {
    return 'Mi posición establecida, cuadrícula $grid';
  }

  @override
  String get tierIdleShort => 'Reposo/baja velocidad';

  @override
  String get symHouse => 'Casa';

  @override
  String get symPerson => 'Persona';

  @override
  String get symTruck => 'Camión';

  @override
  String get symBicycle => 'Bicicleta';

  @override
  String get symRv => 'Autocaravana';

  @override
  String get symWxStation => 'Estación meteorológica';

  @override
  String get symPolice => 'Policía';

  @override
  String get symMotorcycle => 'Moto';

  @override
  String get symSemi => 'Semirremolque';

  @override
  String get symVan => 'Furgoneta';

  @override
  String get symJeep => 'Jeep';

  @override
  String get symBus => 'Autobús';

  @override
  String get symTruckStop => 'Área de camiones';

  @override
  String get symTrain => 'Tren';

  @override
  String get symFireTruck => 'Camión de bomberos';

  @override
  String get symPoliceCar => 'Coche de policía';

  @override
  String get symSnowmobile => 'Moto de nieve';

  @override
  String get symYagi => 'Yagi';

  @override
  String get symHospital => 'Hospital';

  @override
  String get symAmbulance => 'Ambulancia';

  @override
  String get symFireStation => 'Parque de bomberos';

  @override
  String get symSchool => 'Escuela';

  @override
  String get symMotel => 'Motel';

  @override
  String get symHotel => 'Hotel';

  @override
  String get symLaptop => 'Portátil';

  @override
  String get symPostOffice => 'Oficina de correos';

  @override
  String get symWeather => 'Meteorología';

  @override
  String get symWater => 'Punto de agua';

  @override
  String get symHurricane => 'Huracán';

  @override
  String get symHorse => 'A caballo';

  @override
  String get symDog => 'Perro';

  @override
  String get symCamping => 'Acampada';

  @override
  String get symShelter => 'Refugio';

  @override
  String get symRedCross => 'Cruz Roja';

  @override
  String get symFireAlarm => 'Alarma de incendios';

  @override
  String get symEmergCenter => 'Centro de emergencias';

  @override
  String get symCmdCenter => 'Centro de mando';

  @override
  String get symHandicap => 'Discapacidad';

  @override
  String get symBigAircraft => 'Avión grande';

  @override
  String get symGlider => 'Planeador';

  @override
  String get symBalloon => 'Globo';

  @override
  String get symShip => 'Barco';

  @override
  String get symSailboat => 'Velero';

  @override
  String get symMobileSat => 'Satélite móvil';

  @override
  String get symSatAntenna => 'Antena de satélite';

  @override
  String get symDigi => 'Repetidor digital';

  @override
  String get symDigiTower => 'Torre repetidora';

  @override
  String get symMicE => 'Repetidor Mic-E';

  @override
  String get symNode => 'Nodo';

  @override
  String get symDxCluster => 'Clúster DX';

  @override
  String get symHfGateway => 'Pasarela HF';

  @override
  String get symFileServer => 'Servidor de archivos';

  @override
  String get symTelephone => 'Teléfono';

  @override
  String get symGrid => 'Cuadrícula';

  @override
  String get symXUnix => 'X/Unix';

  @override
  String get symFmoStation => 'Estación FMO';

  @override
  String get filter => 'Filtro de rango';

  @override
  String get filterRadius => 'Radio (km)';

  @override
  String get maxStations => 'Máx. estaciones';

  @override
  String get receiveFilter => 'Filtro por indicativo';

  @override
  String get receiveCountries => 'Países';

  @override
  String get receiveOthers => 'Otras estaciones';

  @override
  String get darkMode => 'Modo oscuro';

  @override
  String get themeColor => 'Color del tema';

  @override
  String get language => 'Idioma';

  @override
  String get languageSystem => 'Seguir al sistema';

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
  String get languageEs => 'Español';

  @override
  String get displaySettings => 'Ajustes de pantalla';

  @override
  String get uiScale => 'Escala de la interfaz';

  @override
  String get reloadUi => 'Recargar interfaz';

  @override
  String get reloadDone => 'Recargado';

  @override
  String get mapType => 'Tipo de mapa';

  @override
  String get customMapTitle => 'Mapa personalizado';

  @override
  String get customMapLibrary => 'Gestionar mapas personalizados';

  @override
  String get customMapImportImages => 'Importar imágenes QR en lote';

  @override
  String get customMapLibraryEmpty =>
      'Añade una fuente, escanea un código o elige imágenes QR.';

  @override
  String customMapSkippedImages(int count) {
    return 'Se omitieron $count imágenes ilegibles.';
  }

  @override
  String customMapImportedCount(int count) {
    return 'Se añadieron $count fuentes de mapas.';
  }

  @override
  String get customMapEdit => 'Configurar mapa personalizado';

  @override
  String get customMapName => 'Nombre del mapa';

  @override
  String get customMapService =>
      'Dirección del servidor (para rutas relativas)';

  @override
  String get customMapTemplate => 'Plantilla de URL de teselas';

  @override
  String get customMapTemplateHint =>
      'Introduce la URL completa o la dirección del servidor y la ruta. Se admiten variables de Ovital.';

  @override
  String get customMapServerParts => 'Lista o rango de subdominios (opcional)';

  @override
  String get customMapProjection => 'Proyección y coordenadas';

  @override
  String get customMapMercator => 'Mercator global (WGS84)';

  @override
  String get customMapChinaMercator => 'Mercator de China (GCJ-02)';

  @override
  String get customMapGeographic => 'Latitud y longitud (WGS84)';

  @override
  String get customMapTileSize => 'Tamaño de tesela';

  @override
  String get customMapMaxZoom => 'Zoom máximo de la fuente';

  @override
  String get customMapScanQr => 'Escanear código QR';

  @override
  String get customMapQrImage => 'Abrir imagen con QR';

  @override
  String get customMapPasteQr => 'Pegar contenido del QR';

  @override
  String get customMapScanHint =>
      'Apunta la cámara al QR de un mapa compartido en Ovital.';

  @override
  String get customMapInvalidQr =>
      'No se pudo importar este QR. Usa el QR de un mapa en línea personalizado compartido desde Ovital.';

  @override
  String get customMapUnreadableQrImage =>
      'No se pudo leer un QR en esta imagen. Selecciona un PNG o JPG nítido de hasta 16 MB.';

  @override
  String get customMapCameraError =>
      'No se pudo abrir la cámara. Revisa los permisos o vuelve y elige una imagen con QR.';

  @override
  String get customMapInvalidName => 'Introduce un nombre para el mapa.';

  @override
  String get customMapInvalidTemplate =>
      'Introduce una URL HTTP(S) válida con variables para el zoom, la columna y la fila.';

  @override
  String get customMapInvalidServerParts =>
      'Comprueba la lista o el rango de subdominios, por ejemplo a-c o 1-4.';

  @override
  String get customMapInvalidZoom =>
      'Mercator admite niveles de 0 a 24. Latitud y longitud admite de 1 a 24.';

  @override
  String get customMapDeleteTitle => '¿Eliminar este mapa personalizado?';

  @override
  String get unit => 'Unidad';

  @override
  String get coordDatum => 'Datum';

  @override
  String get stationSettings => 'Ajustes de estación';

  @override
  String get connectionSettings => 'Ajustes de conexión';

  @override
  String get chatSettings => 'Ajustes del chat';

  @override
  String get dataSettings => 'Ajustes de datos';

  @override
  String get advancedSettings => 'Ajustes avanzados';

  @override
  String get sponsors => 'Patrocinadores y agradecimientos';

  @override
  String get sponsorsThanks => 'Gracias a todos los que apoyan';

  @override
  String get send => 'Enviar';

  @override
  String get receive => 'Recibir';

  @override
  String get clear => 'Borrar';

  @override
  String get copy => 'Copiar';

  @override
  String get copied => 'Copiado';

  @override
  String get version => 'Versión';

  @override
  String get location => 'Ubicación';

  @override
  String get gpsStatus => 'Estado del GPS';

  @override
  String get myLocation => 'Mi ubicación';

  @override
  String get track => 'Rastro';

  @override
  String get forwardingPath => 'Ruta';

  @override
  String get relatedStations => 'Estaciones relacionadas';

  @override
  String get openInMap => 'Ver en el mapa';

  @override
  String get openInOvital => 'Abrir en OvitalMap';

  @override
  String get ovitalOpened => 'Ubicación mostrada en OvitalMap';

  @override
  String get ovitalFallback =>
      'No se pudo conectar con OvitalMap: activa la interfaz web de terceros en Ajustes → Avanzado (puerto 57699). Las coordenadas se copiaron; pégalas en el buscador de OvitalMap.';

  @override
  String get navigate => 'Navegar';

  @override
  String get messageSent => 'Mensaje enviado';

  @override
  String get enterMessage => 'Escribe un mensaje';

  @override
  String get noData => 'Sin datos';

  @override
  String get searchHint =>
      'Buscar indicativo / tipo / cuadrícula / comentario…';

  @override
  String get notFound => 'No se encontraron estaciones';

  @override
  String get totalStations => 'Total';

  @override
  String get sortBy => 'Ordenar';

  @override
  String get sortCall => 'Indicativo';

  @override
  String get sortRecent => 'Reciente';

  @override
  String get sortDistance => 'Distancia';

  @override
  String get sortStatus => 'Estado';

  @override
  String get typeFilter => 'Tipo';

  @override
  String get aprslocusOnly => 'APRSlocus';

  @override
  String get confirmDelete => '¿Eliminar este elemento?';

  @override
  String get confirmRestartOobe =>
      'Se abrirá de nuevo el asistente inicial para configurar indicativo, región de recepción, etc.\nTus ajustes actuales se conservarán.';

  @override
  String get restartWizard => 'Ejecutar de nuevo el asistente';

  @override
  String get restartWizardTitle => '¿Ejecutar de nuevo el asistente?';

  @override
  String get oobeFilterTitle => 'Elegir región de recepción';

  @override
  String get oobeFilterDesc =>
      'Marca los países o regiones que quieras recibir. Si no marcas ninguno, recibirás todas las estaciones sin restricción.';

  @override
  String get oobeWelcomeTitle => 'Te damos la bienvenida a APRSlocus';

  @override
  String get oobeWelcomeRealMap => 'Mapa en vivo';

  @override
  String get oobeWelcomeGps => 'Baliza de posición GPS';

  @override
  String get oobeWelcomeMsg => 'Mensajes APRS';

  @override
  String get oobeWelcomeIs => 'Conexión APRS-IS';

  @override
  String get oobeCallTitle => 'Tu indicativo';

  @override
  String get oobeSymbolTitle => 'Elegir símbolo de estación';

  @override
  String get oobeServerTitle => 'Servidor (opcional)';

  @override
  String get weatherData => 'Datos meteorológicos';

  @override
  String get fmoInfo => 'Información FMO';

  @override
  String get aprslocusInfo => 'Información de APRSlocus';

  @override
  String get locationInfo => 'Ubicación';

  @override
  String get recentPackets => 'Paquetes recientes';

  @override
  String get quickActions => 'Acciones rápidas';

  @override
  String get copyCoords => 'Copiar coordenadas';

  @override
  String get copyGrid => 'Copiar cuadrícula';

  @override
  String get sender => 'Remitente';

  @override
  String get time => 'Hora';

  @override
  String get message => 'Mensaje';

  @override
  String get groupChat => 'Chat grupal';

  @override
  String get newGroup => 'Nuevo grupo';

  @override
  String get sendTo => 'Enviar a';

  @override
  String get filterRule => 'Regla de filtro';

  @override
  String get saveAndApply => 'Guardar y aplicar filtro';

  @override
  String get useMyLocation => 'Usar mi ubicación como centro del filtro';

  @override
  String get noFixYet =>
      'Aún no hay posición; la ubicación actual no está disponible';

  @override
  String get invalidCoords => 'Introduce latitud, longitud y radio válidos';

  @override
  String get filterSaved => 'Filtro guardado y aplicado';

  @override
  String get stationsShown => 'Estaciones';

  @override
  String get settingsDesc => 'Estación, ubicación, enlaces y datos';

  @override
  String get radioCat => 'Estación';

  @override
  String get radioCatDesc => 'Indicativo · SSID · Símbolo';

  @override
  String get beaconCat => 'Balizamiento';

  @override
  String get beaconCatDesc => 'GPS · Baliza · Posición manual';

  @override
  String get connectionCat => 'Servidores';

  @override
  String get connectionCatDesc => 'Dos enlaces · filtro de rango';

  @override
  String get displayCat => 'Pantalla';

  @override
  String get displayCatDesc => 'Coordenadas · Tema';

  @override
  String get chatCat => 'Chat';

  @override
  String get chatCatDesc => 'Historial · Contactos';

  @override
  String get dataCat => 'Datos';

  @override
  String get dataCatDesc => 'Borrar datos locales';

  @override
  String get advancedCat => 'Avanzado';

  @override
  String get advancedCatDesc => 'Laboratorio · Desarrollador';

  @override
  String get updateCat => 'Actualización';

  @override
  String get updateCatDesc => 'Buscar nuevas versiones';

  @override
  String get checkUpdate => 'Buscar actualización';

  @override
  String get myStationSettings => 'Mi estación';

  @override
  String get myStationSettingsDesc => 'Indicativo · SSID · Símbolo · Baliza';

  @override
  String get oobeWelcomeDesc => 'Empieza a configurar tu estación APRS';

  @override
  String get oobeCallDesc => 'Introduce tu indicativo';

  @override
  String get oobeSymbolDesc =>
      'El símbolo representa el tipo de estación y se envía con las balizas de posición';

  @override
  String get oobeServerDesc =>
      'Déjalo vacío para no conectarte a ningún servidor: la app funcionará solo en local. Este software no proporciona ni recomienda ninguna dirección de servidor; si quieres conectarte, introduce un servidor y puerto que te merezcan confianza.';

  @override
  String get wizard => 'Asistente de configuración';

  @override
  String get setStep => 'Paso';

  @override
  String get chooseSymbol => 'Elegir símbolo de estación';

  @override
  String get settingsSubtitle =>
      'Coordenadas del mapa y preferencias de pantalla';

  @override
  String get stationSettingsSubtitle => 'Indicativo, símbolo y baliza';

  @override
  String get connectionSettingsSubtitle =>
      'Los dos enlaces pueden estar en línea a la vez y cada uno recibe su copia de cada paquete.';

  @override
  String get chatSettingsSubtitle => 'Historial de mensajes y contactos';

  @override
  String get dataSettingsSubtitle => 'Gestión de datos locales';

  @override
  String get advancedSettingsSubtitle =>
      'Laboratorio y herramientas de desarrollo';

  @override
  String get stationListTitle => 'Estaciones';

  @override
  String get filters => 'Filtros';

  @override
  String get clearAll => 'Borrar todo';

  @override
  String get statusFilter => 'Estado';

  @override
  String get typeGroup => 'Tipo';

  @override
  String get appFilter => 'App';

  @override
  String get mapMenu => 'Menú del mapa';

  @override
  String get mapTypeTitle => 'Tipo de mapa';

  @override
  String get selectMapType => 'Seleccionar tipo de mapa';

  @override
  String get showTrails => 'Mostrar rastros';

  @override
  String get showStations => 'Mostrar estaciones';

  @override
  String get aboutTitle => 'Acerca de';

  @override
  String get aboutSubtitle => 'Cliente APRS · seguimiento y mapa';

  @override
  String get author => 'Autor';

  @override
  String get codeContributions => 'Contribuciones de código';

  @override
  String get codeContributionI18n =>
      'Internacionalización / interfaz en inglés';

  @override
  String get codeContributionZhTw => 'Interfaz en chino tradicional';

  @override
  String get icomTitleSubtitle =>
      'Radio Icom por LAN directa (IC-705 / IC-9700 / IC-7610 / IC-905): audio PCM de 12 kHz y control CI-V';

  @override
  String get icomLinkStatusTitle => 'Estado del enlace';

  @override
  String icomLinkConnected(String model) {
    return 'Enlace LAN establecido con $model';
  }

  @override
  String get icomLinkHandshaking => 'Sin conexión o negociando';

  @override
  String icomBindHint(String model) {
    return 'Al activarlo, la fuente de audio APRS se enlaza a la conexión LAN del $model';
  }

  @override
  String get icomLinkPhase => 'Fase del enlace';

  @override
  String get icomRfStats => 'Estadísticas RF';

  @override
  String get icomAudioFmt => '12000 Hz (LPCM 16 bits mono)';

  @override
  String get icomProcessing => 'Procesando...';

  @override
  String get icomDisconnectRadio => 'Desconectar radio';

  @override
  String icomConnectRadio(String model) {
    return 'Conectar $model ahora';
  }

  @override
  String get icomNetworkTitle => 'Parámetros de red';

  @override
  String get icomNetworkSubtitle =>
      'Elige un preset de radio y configura la IP y las credenciales Network User';

  @override
  String get icomModelPreset => 'Preset de radio';

  @override
  String get icomIpHint => 'Dirección IP del radio';

  @override
  String get icomUserHint => 'Nombre de Network User del radio';

  @override
  String get icomPassHint => 'Contraseña de Network User del radio';

  @override
  String get icomCredHint =>
      'Nota: el usuario y la contraseña deben coincidir exactamente con el Network User Setting del radio.';

  @override
  String get icomCivTitle => 'Control CI-V y transmisión';

  @override
  String get icomCivSubtitle =>
      'Control automático de PTT, retardo de TX y baliza';

  @override
  String get icomRfBeaconHint =>
      'Permite que el radio balice automáticamente por RF (semidúplex: se silencia la escucha al transmitir).';

  @override
  String get icomTxDelayLabel => 'Retardo de preámbulo TX (TX Delay, ms)';

  @override
  String get icomCivAddrLabel => 'Dirección CI-V del radio (hex)';

  @override
  String get icomControllerAddr => 'Dirección del controlador';

  @override
  String get icomControllerAddrValue => '0xE0 (predeterminado)';

  @override
  String get icomGuideTitle => 'Guía de configuración del radio';

  @override
  String get icomGuideSubtitle => 'Pasos necesarios en el radio Icom';

  @override
  String get icomGuide1Title => 'Conexión de red';

  @override
  String get icomGuide1Body =>
      'En el IC-705, elige Connect to Network en MENU → SET → WLAN Set para unirte a la Wi-Fi del router, o Access Point para crear un punto de acceso para el teléfono; los IC-9700 / IC-7610 / IC-905 pueden conectarse a un puerto LAN del router o entrar por un puente inalámbrico.';

  @override
  String get icomGuide2Title => 'Añadir un Network User';

  @override
  String get icomGuide2Body =>
      'Entra en WLAN Set / Network Set → Network User Setting, añade un usuario (con usuario y contraseña) y permite la conexión.';

  @override
  String get icomGuide3Title => 'Confirma la dirección y el puerto CI-V';

  @override
  String get icomGuide3Body =>
      'Entra en MENU → SET → Connectors → CI-V y confirma la CI-V Address y el puerto de control.';

  @override
  String get icomGuide4Title => 'Configura modo y frecuencia';

  @override
  String get icomGuide4Body => 'Ajusta el modo del radio en esa banda a FM-D.';

  @override
  String get icomLogTitle => 'Registro de diagnóstico';

  @override
  String get icomLogSubtitle =>
      'Consulta los paquetes de control LAN de Icom y el tráfico CI-V';

  @override
  String get icomLogEmpty => 'Todavía no hay registro';

  @override
  String get icomPhaseOpeningSockets => 'Abriendo puertos…';

  @override
  String get icomPhaseDiscovering => 'Buscando el radio…';

  @override
  String get icomPhaseAuthenticating => 'Iniciando sesión en el radio…';

  @override
  String get icomPhaseNegotiating => 'Negociando el flujo de audio…';

  @override
  String get icomPhaseOpeningStreams => 'Abriendo flujos…';

  @override
  String get icomPhaseReady => 'Conectado (esperando audio)';

  @override
  String get icomPhaseReceiving => 'Conectado (recibiendo)';

  @override
  String get icomPhaseReconnect => 'Enlace perdido: reconectando…';

  @override
  String get icomPhaseFailed => 'Conexión fallida';

  @override
  String get icomPhaseUnsupported =>
      'Esta plataforma no admite la conexión LAN del IC-705';

  @override
  String icomSwitchTitle(String model) {
    return 'Radio WLAN ($model)';
  }

  @override
  String get icomLanAddr => 'Dirección del radio';

  @override
  String icomCardActive(String model) {
    return 'El enlace LAN directo con $model está activo ahora.';
  }

  @override
  String icomConnectingTo(String radio) {
    return 'Conectando con $radio';
  }

  @override
  String icomConnectTitle(String radio) {
    return 'Conectar radio $radio';
  }

  @override
  String icomConnectingSub(String radio, String tnc) {
    return 'Conectando con $radio ($tnc)…';
  }

  @override
  String icomDescHost(String host) {
    return '$host · RX/TX por LAN directa y control CI-V';
  }

  @override
  String icomDescRadio(String radio) {
    return 'Envía/recibe y controla el $radio por LAN directa';
  }

  @override
  String get modelIc705Desc =>
      'Radio QRP portátil multimodo (Wi-Fi AP / STA integrado)';

  @override
  String get modelIc9700Desc =>
      'Base multimodo VHF/UHF/1.2 GHz (Ethernet LAN / Wi-Fi)';

  @override
  String get modelIc7610Desc =>
      'Base SDR de doble receptor HF/50 MHz (Ethernet LAN)';

  @override
  String get modelIc905Desc =>
      'Radio de microondas multimodo 144 MHz–10 GHz (Ethernet LAN)';

  @override
  String get modelCustomName => 'Personalizado / otro';

  @override
  String get modelCustomDesc => 'Dirección y puerto CI-V personalizados';

  @override
  String get assetWindowsPackage => 'Instalador de Windows';

  @override
  String get assetApkPackage => 'Paquete APK';

  @override
  String get honorTagPerseverance => 'Bienestar';

  @override
  String get agentMode => 'Modo agente';

  @override
  String get agentModeDesc =>
      'Muestra un chat de IA que puede cambiar ajustes, enviar mensajes y buscar estaciones (con tu propia clave de API)';

  @override
  String get agentSettings => 'Ajustes del agente';

  @override
  String get agentSettingsDesc =>
      'URL base / clave / modelo de la API y qué acciones puede realizar el agente';

  @override
  String get agentEnabled => 'Activar agente';

  @override
  String get agentBaseUrl => 'URL base de la API';

  @override
  String get agentApiKey => 'Clave de API';

  @override
  String get agentModel => 'Modelo';

  @override
  String get agentPreset => 'Preajuste';

  @override
  String get agentPresetCustom => 'Personalizado';

  @override
  String get agentSystemPrompt => 'Prompt del sistema (opcional)';

  @override
  String get agentAllowSend => 'Permitir enviar mensajes';

  @override
  String get agentAllowSendDesc =>
      'Permite al agente enviar mensajes directos, de grupo y balizas';

  @override
  String get agentAllowSettings => 'Permitir cambiar ajustes';

  @override
  String get agentAllowSettingsDesc =>
      'Permite al agente cambiar ajustes (desactivado = solo lectura)';

  @override
  String get agentTest => 'Probar conexión';

  @override
  String get agentTesting => 'Probando…';

  @override
  String agentTestOk(String model) {
    return 'Conexión correcta: $model';
  }

  @override
  String get agentNeedConfig =>
      'Rellena la URL base, la clave y el modelo de la API';

  @override
  String get agentChatTitle => 'Asistente de IA';

  @override
  String get agentInputHint => 'Dile al agente qué hacer…';

  @override
  String get agentSend => 'Enviar';

  @override
  String get agentClear => 'Borrar chat';

  @override
  String get agentClearConfirm => '¿Borrar esta conversación?';

  @override
  String get agentWelcome =>
      'Hola, soy el asistente de IA de APRSLocus. Pídeme cambiar ajustes, enviar mensajes o buscar estaciones. Configura tu clave de API en «Ajustes del agente».';

  @override
  String get agentThinking => 'Pensando…';

  @override
  String agentError(String msg) {
    return 'Error: $msg';
  }

  @override
  String get agentConfirmTitle => 'El agente quiere ejecutar una acción';

  @override
  String get agentConfirmRun => 'Permitir';

  @override
  String get agentConfirmDeny => 'Denegar';

  @override
  String get agentDenied => 'Acción denegada';

  @override
  String get agentExecuted => 'Hecho';

  @override
  String get agentToolResult => 'Resultado';

  @override
  String get agentStopped => 'Detenido';

  @override
  String get agentStop => 'Detener';

  @override
  String get agentOpenSettings => 'Ajustes del agente';

  @override
  String get agentNeedsEnable =>
      'Activa «Modo agente» en Funciones de laboratorio primero';

  @override
  String agentToolCalling(String name) {
    return 'Ejecutando: $name';
  }

  @override
  String get agentMinimize => 'Minimizar';

  @override
  String get agentApiKeyTip =>
      'La clave se guarda solo en este dispositivo y nunca se envía a los servidores de APRSlocus.';

  @override
  String get agentPresetHint => 'Rellena rápidamente la URL y el modelo';

  @override
  String get agentInterfaceSection => 'Configuración de la API';

  @override
  String get agentPermissions => 'Permisos';

  @override
  String get agentMemory => 'Memoria a largo plazo';

  @override
  String get agentMemoryDesc =>
      'Permite al agente recordar tus preferencias entre chats';

  @override
  String get agentMemoryOn => 'Activar memoria a largo plazo';

  @override
  String get agentMemoryHint =>
      'El agente puede usar las herramientas de recordar/olvidar, o basta con decir «recuerda…». Solo en este dispositivo.';

  @override
  String get agentMemoryEmpty =>
      'Aún no hay memorias. Dile al agente «recuerda…» para añadir una.';

  @override
  String get agentMemoryClear => 'Borrar todas las memorias';

  @override
  String get agentMemoryClearConfirm =>
      '¿Borrar todas las memorias? No se puede deshacer.';

  @override
  String get agentCompress => 'Compresión de conversación';

  @override
  String get agentCompressDesc =>
      'Pliega turnos antiguos en un resumen cuando crece el historial';

  @override
  String get agentCompressOn => 'Activar compresión automática';

  @override
  String get agentCompressHint =>
      'Comprime a partir de ~40 mensajes. El resumen queda en el prompt del sistema.';

  @override
  String get agentCompressNow => 'Comprimir ahora';

  @override
  String get agentCompressNothing => 'Nada que comprimir';

  @override
  String get agentCompressDone => 'Conversación comprimida';

  @override
  String get agentAllowNetwork => 'Permitir solicitudes de red';

  @override
  String get agentAllowNetworkDesc =>
      'Permite al agente hacer solicitudes HTTP (GET / POST / PUT / DELETE…). Desactivado por defecto; cada solicitud te pregunta antes.';

  @override
  String get agentNoFinalAnswer =>
      'Se alcanzó el límite de acciones por turno y no se pudo dar una conclusión. Envía «continúa» para que siga.';

  @override
  String get agentTool_http_request => 'Hacer una solicitud de red';

  @override
  String get agentTool_save_memory => 'Recordar un dato';

  @override
  String get agentTool_list_memories => 'Ver memorias';

  @override
  String get agentTool_forget_memory => 'Olvidar un dato';

  @override
  String get huangyanTitle => 'Isla Huangyan';

  @override
  String get huangyanBadge => 'Estación oculta · territorio de China';

  @override
  String get huangyanTagline =>
      'Un atolón en el este de las islas Zhongsha, mar de China Meridional — territorio de China';

  @override
  String get huangyanShort =>
      'Territorio de China · atolón en el este de las islas Zhongsha, mar de China Meridional';

  @override
  String get huangyanGrid => 'OL98gd';

  @override
  String get huangyanGeoHead => 'Geografía';

  @override
  String get huangyanGeoBody =>
      'La isla Huangyan (también conocida como arrecife Scarborough) se encuentra en el este de las islas Zhongsha, en el mar de China Meridional. Es un gran atolón de forma casi triangular isósceles, con un perímetro de unos 55 km y una superficie de arrecife de unos 150 km², que encierra una laguna de unos 15 km de largo. La mayor parte del borde está sumergida; parte emerge en marea baja, lo que lo convierte en el único elemento de las islas Zhongsha que aflora.';

  @override
  String get huangyanHistoryHead => 'Historia';

  @override
  String get huangyanHistory1 =>
      'China posee registros históricos de la isla Huangyan desde hace siglos. En 1297 el astrónomo de la dinastía Yuan Guo Shoujing estableció un punto de observación en estas aguas durante el «levantamiento de los cuatro mares»; los mapas oficiales y documentos náuticos posteriores la situaron de forma constante dentro del territorio chino, y los pescadores de Hainan y Guangdong faenan estas aguas desde generaciones con el nombre de «Huangyan». Las cartas occidentales adoptaron después el nombre de arrecife Scarborough.';

  @override
  String get huangyanHistory2 =>
      'En la época moderna, el Gobierno chino ha ejercido de forma continua su soberanía y jurisdicción sobre la isla Huangyan y sus aguas adyacentes. En 1983, el Comité de Nombres Geográficos de China publicó oficialmente el nombre estándar «isla Huangyan».';

  @override
  String get huangyanHamHead => 'Radioafición';

  @override
  String get huangyanHamBody =>
      'En radioafición, la isla Huangyan es conocida por el prefijo de entidad DXCC BS7. En 1995 aficionados chinos e internacionales realizaron la expedición BS7H, poniendo el atolón en el aire por primera vez y ganándose la reputación de destino DX raro y codiciado.';

  @override
  String get huangyanLegal =>
      'El material de esta tarjeta se ofrece únicamente con fines divulgativos sobre radioafición. La isla Huangyan es territorio chino, sobre el que China tiene soberanía indiscutible, al igual que sobre sus aguas adyacentes.';

  @override
  String get huangyanTagReef => 'Atolón de coral';

  @override
  String get huangyanTagDxcc => 'DXCC BS7';

  @override
  String get huangyanTagAxis => 'Islas Zhongsha';

  @override
  String get huangyanFootNote =>
      'Recopilado de fuentes geográficas e históricas públicas solo como referencia.';

  @override
  String get huangyanOpen => 'Abrir la introducción';

  @override
  String get agentTabConnection => 'Conexión';

  @override
  String get agentTabPermissions => 'Permisos';

  @override
  String get agentTabAutomation => 'Automatización';

  @override
  String get agentSystemPromptHint =>
      'Déjalo vacío para usar el prompt integrado';

  @override
  String get agentAlwaysAllow => 'Permitir siempre';

  @override
  String get agentAlwaysAllowDesc =>
      'Estas herramientas se ejecutan sin preguntar. Pulsa «Permitir siempre» para añadir una.';

  @override
  String get agentAlwaysAllowEmpty =>
      'Ninguna aún. Pulsa «Permitir siempre» en una barra de confirmación.';

  @override
  String get agentAlwaysAllowClear => 'Borrar todo';

  @override
  String get agentAutoReply => 'Respuesta automática';

  @override
  String get agentAutoReplyDesc =>
      'El agente responde solo a los mensajes nuevos (experimental)';

  @override
  String get agentAutoReplyOn => 'Activar respuesta automática';

  @override
  String get agentAutoReplyHint =>
      'Solo mensajes directos; sujeto a horas de silencio y enfriamiento; requiere «Permitir enviar mensajes».';

  @override
  String get agentReplyGroups => 'Responder también en grupos';

  @override
  String get agentReplyGroupsDesc =>
      'Hablar automáticamente en grupos es más arriesgado; desactivado por defecto';

  @override
  String get agentQuietHours => 'Horas de silencio';

  @override
  String get agentQuietHoursDesc =>
      'p. ej. 23:00-07:00; vacío = sin límite. No responde en esa franja.';

  @override
  String get agentTasks => 'Tareas programadas';

  @override
  String get agentTasksDesc =>
      'Ejecuta una instrucción más tarde automáticamente';

  @override
  String get agentTasksEmpty => 'Aún no hay tareas programadas';

  @override
  String get agentTaskNew => 'Nueva tarea programada';

  @override
  String get agentTaskPrompt => 'Instrucción';

  @override
  String get agentTaskPromptHint =>
      'p. ej. resume las estaciones de la última hora';

  @override
  String get agentTaskInterval => 'Intervalo (minutos)';

  @override
  String get agentTaskIntervalHint => '0 = una vez; repetir mínimo 1 min';

  @override
  String get agentTaskCreate => 'Crear';

  @override
  String get agentTaskDelete => 'Eliminar';

  @override
  String agentTaskEvery(int n) {
    return 'Cada $n min';
  }

  @override
  String get agentTaskOnce => 'Una vez';

  @override
  String agentAutoReplyPrompt(String from, String text) {
    return '[Respuesta automática] $from te escribió: $text\nPuedes usar herramientas de solo lectura (estaciones, mensajes…) para obtener datos, pero no cambies ajustes ni envíes nada. Escribe solo el mensaje a responder.';
  }

  @override
  String get agentTool_get_app_state => 'Leer estado de la app';

  @override
  String get agentTool_list_groups => 'Listar grupos';

  @override
  String get agentTool_search_stations => 'Buscar estaciones';

  @override
  String get agentTool_list_stations => 'Listar estaciones';

  @override
  String get agentTool_station_detail => 'Detalles de estación';

  @override
  String get agentTool_read_messages => 'Leer mensajes';

  @override
  String get agentTool_send_message => 'Enviar mensaje';

  @override
  String get agentTool_send_beacon_now => 'Enviar baliza ahora';

  @override
  String get agentTool_set_preferences => 'Cambiar preferencias';

  @override
  String get agentTool_set_station_filters => 'Cambiar filtros de estaciones';

  @override
  String get agentTool_set_nickname => 'Cambiar datos de indicativo';

  @override
  String get agentTool_navigate => 'Cambiar de pantalla';

  @override
  String get agentTool_create_task => 'Crear tarea programada';

  @override
  String get agentTool_list_tasks => 'Listar tareas programadas';

  @override
  String get agentTool_cancel_task => 'Cancelar tarea programada';

  @override
  String get agentTool_set_connection_server => 'Cambiar servidor';

  @override
  String get agentTool_set_connection_source => 'Cambiar fuente de conexión';

  @override
  String get agentTool_connect => 'Conectar';

  @override
  String get agentTool_disconnect => 'Desconectar';

  @override
  String get agentTool_nearby_stations => 'Estaciones cercanas';

  @override
  String get agentTool_reply_message => 'Responder mensaje';

  @override
  String get agentTool_send_group_message => 'Enviar a grupo';

  @override
  String get agentTool_create_group => 'Crear grupo';

  @override
  String get agentTool_set_task_enabled => 'Pausar/reanudar tarea';

  @override
  String get agentTool_list_strategy => 'Listar capa de estrategia';

  @override
  String get agentTool_strategy_add_point => 'Añadir marca';

  @override
  String get agentTool_strategy_add_rally => 'Añadir punto de reunión';

  @override
  String get agentTool_strategy_add_circle => 'Añadir círculo';

  @override
  String get agentTool_strategy_add_line => 'Añadir línea';

  @override
  String get agentTool_strategy_update => 'Editar elemento de estrategia';

  @override
  String get agentTool_strategy_delete => 'Eliminar elemento de estrategia';

  @override
  String get agentTool_strategy_clear => 'Borrar capa de estrategia';

  @override
  String get agentTool_strategy_request_snapshot => 'Pedir reenvío del mapa';

  @override
  String get agentTool_unknown => 'Ejecutar acción';

  @override
  String get agentMessageTasks => 'Disparadores por mensaje';

  @override
  String get agentMessageTasksDesc =>
      'Ejecuta una instrucción al recibir un mensaje nuevo';

  @override
  String get agentMessageTasksEmpty => 'Aún no hay disparadores por mensaje';

  @override
  String get agentMessageTaskNew => 'Nuevo disparador por mensaje';

  @override
  String get agentMessageTaskPromptHint =>
      'p. ej. anota la ubicación de este mensaje';

  @override
  String get agentMessageTaskEvery => 'Al recibir un mensaje';

  @override
  String agentMessageTaskRunPrompt(
    int n,
    String task,
    String from,
    String text,
  ) {
    return '[Disparador por mensaje] Se activó tu tarea disparadora n.º $n.\nInstrucción: $task\nMensaje entrante de $from: $text\nEjecuta la instrucción y muestra solo el resultado o la conclusión, no este aviso.';
  }

  @override
  String get agentNoticeTitle => 'Aviso sobre el agente de IA';

  @override
  String get agentNoticeAccept => 'Aceptar y activar';

  @override
  String get agentNoticeDecline => 'Ahora no';

  @override
  String get agentNoticeBody =>
      'El agente envía tu conversación y los datos locales que lee (estaciones, ubicación, mensajes, ajustes…) al servicio de modelo de terceros que configures (p. ej. OpenAI, DeepSeek, un endpoint propio) para su procesamiento. No compartas secretos de Estado, secretos comerciales, privacidad personal ni ubicaciones sensibles en el chat.\n\nEres responsable de confirmar que el servicio de modelo que elijas sea lícito y cumpla la normativa, y asumes las consecuencias de cualquier transferencia transfronteriza de datos o tratamiento de datos personales. No operamos dicho servicio ni tenemos afiliación, agencia o sociedad con él.\n\nPor defecto el agente solo puede leer datos; las acciones con efectos (enviar mensajes, cambiar ajustes) requieren tu autorización por separado y confirmación en cada caso, y puedes desactivar el agente cuando quieras.\n\nAl pulsar «Aceptar y activar» declaras haber leído, entendido y aceptado lo anterior.';

  @override
  String get agentStreamReply => 'Respuesta progresiva';

  @override
  String get agentStreamReplyDesc =>
      'Muestra el texto mientras el modelo lo escribe. Si el backend no admite streaming, se muestra la respuesta completa de una vez (nunca menos respuestas).';

  @override
  String get agentToolHistory => 'Historial de herramientas';

  @override
  String get agentToolHistoryEmpty =>
      'Aún no hay actividad de herramientas. Pídele algo al agente y cada llamada aparecerá aquí.';

  @override
  String agentToolWorking(String tool) {
    return 'En curso: $tool';
  }

  @override
  String get agentToolDenied => 'Denegado';

  @override
  String get agentToolFailed => 'Falló';

  @override
  String get codeContributionTranslation => 'Traducción';

  @override
  String get dataSourceTxHint =>
      'Los beacons de posición/estado se envían a todos los enlaces conectados por defecto; los mensajes usan solo la Ruta de mensajes elegida.';

  @override
  String get dataSourceTxBadge => 'TX';

  @override
  String get dataSourceIgateHint =>
      'Para actuar como pasarela (reenviar paquetes de RF a internet), activa APRS-IS y TNC/audio, y luego enciende «Pasarela» abajo.';

  @override
  String get igateTitle => 'Pasarela (iGate)';

  @override
  String get igateSubtitle => 'Reenvía a APRS-IS los paquetes oídos por RF';

  @override
  String get igateEnable => 'Activar pasarela';

  @override
  String get igateHint =>
      'Los paquetes oídos por RF se reenvían a APRS-IS, marcados con qAr/qAR y tu indicativo. Requiere APRS-IS y una fuente de RF (TNC/audio/K10/puntos de ruta) activas.';

  @override
  String get igateNeedRf =>
      'Falta una fuente de RF: marca TNC, audio, K10 o puntos de ruta en «Fuente de datos» arriba.';

  @override
  String get igateNeedIs => 'APRS-IS no está activo: márcalo arriba.';

  @override
  String get igateTwoWay => 'Pasarela bidireccional (reenviar mensajes a RF)';

  @override
  String get igateTwoWayHint =>
      'Si está activo, **transmite por RF**: solo mensajes punto a punto destinados a una estación oída recientemente por RF. Si está desactivado, solo RF→IS.';

  @override
  String get igateStatToIs => 'Reenviados → APRS-IS';

  @override
  String get igateStatToRf => 'Reenviados → RF';

  @override
  String get igateStatDup => 'Duplicados descartados';

  @override
  String get igateResetStats => 'Reiniciar contadores';

  @override
  String get igateStatRfSeen => 'Oídos por RF';

  @override
  String get igateStatBlocked => 'Rechazados por anti-bucle';

  @override
  String get igateStatOwn => 'Rechazos por indicativo propio';

  @override
  String get igateAllowOwn => 'Subir paquetes RF del indicativo propio';

  @override
  String get igateAllowOwnHint =>
      'Desactivado por defecto: los paquetes RF cuyo indicativo de origen es el tuyo no se suben a APRS-IS (regla habitual de iGate, para no reinyectar lo que ya enviaste). Pero algunas radios (p. ej. RT-950 Pro) emiten balizas APRS solo por radio y nunca llegan a internet; este enlace Bluetooth es su única vía, así que la regla las dejaría fuera para siempre. Al activarlo, esos paquetes también se suben (con la ruta qAR,tu-indicativo). Requisito: que la radio reenvíe sus propias transmisiones al TNC — observa el contador de tramas RX en la página del dispositivo mientras transmite.';

  @override
  String get igateRfDown =>
      'El enlace de RF está caído: la pasarela no puede reenviar nada. Si «Oídos por RF» sigue en 0, no llega ningún paquete — revisa el estado del TNC/audio/K10/puntos de ruta (velocidad serie, equipo encendido), no la pasarela.';

  @override
  String get igateIsDown =>
      'APRS-IS no está conectado: la pasarela no tiene a dónde reenviar. Los contadores empezarán a subir cuando se conecte (ver la tarjeta de estado del enlace).';

  @override
  String get igateNoRfTraffic =>
      'No se ha oído ningún paquete por RF: la pasarela está lista pero **no tiene nada que reenviar**. No es un problema de la pasarela: nada llega a la aplicación. Revisa el origen: volumen y silenciador del equipo, antena, si alguien está transmitiendo y el registro por si hay tráfico de RF.';

  @override
  String get igateAllRejected =>
      'Llegan paquetes de RF pero todos fueron rechazados por la protección anti-bucle: llevan TCPIP*/TCPXX* o una construcción q, es decir, vienen de internet y reenviarlos multiplicaría el mismo paquete. Esto es **funcionar correctamente**, no una avería.';

  @override
  String grpSysJoined(String call) {
    return '$call se unió al grupo';
  }

  @override
  String grpSysLeft(String call) {
    return '$call salió del grupo';
  }

  @override
  String grpSysJoinReq(String call) {
    return '$call pidió unirse';
  }

  @override
  String grpSysDeclined(String call) {
    return '$call rechazó la invitación';
  }

  @override
  String get grpInviteTitle => 'Invitación a grupo';

  @override
  String grpInviteBody(String from, String name) {
    return '$from te invitó a «$name»';
  }

  @override
  String get grpNameInvalid =>
      'El nombre del grupo no puede estar vacío ni contener dos puntos o saltos de línea';

  @override
  String grpNameTooLong(int max) {
    return 'El nombre del grupo se limita a $max caracteres (más largo hace que la invitación supere el límite de APRS)';
  }

  @override
  String grpInviteSent(int n) {
    return 'Invitación enviada a $n miembro(s)';
  }

  @override
  String get grpSelfPending => 'Esperando al propietario';

  @override
  String get deviceOverviewTitle => 'Dispositivos';

  @override
  String get deviceOverviewSubtitle =>
      'Fuente de datos, estado del enlace y autodiagnóstico';

  @override
  String get deviceCurrentLink => 'Enlace actual';

  @override
  String get deviceCurrentLinkDesc =>
      'Resumen de solo lectura: edita los parámetros en las subpáginas';

  @override
  String get deviceEntries => 'Dispositivos y parámetros';

  @override
  String get deviceEntriesDesc =>
      'Una subpágina por enlace, cada una con sus ajustes';

  @override
  String get tncDeviceTitle => 'Dispositivo y parámetros TNC';

  @override
  String get tncDeviceDesc =>
      'Emparejamiento Bluetooth/serie, cadena de inicio, parámetros KISS y autoprueba de TX';

  @override
  String get deviceLogTitle => 'Registro del enlace';

  @override
  String get deviceLogDesc =>
      'Muestra el registro de la fuente actual (TNC/audio cambia solo)';

  @override
  String get tncInitTitle => 'Cadena de inicio del TNC';

  @override
  String get tncInitSubtitle =>
      'Se envía línea a línea tras conectar (equivalente al kiss.init de APRSdroid)';

  @override
  String get tncInitTip =>
      'Si el TNC recibe pero no transmite, prueba aquí primero: muchos módulos TNC Bluetooth/serie arrancan en modo comando y necesitan KISS ON / RESTART para reenviar en KISS. Un comando por línea (se añade CRLF automáticamente).';

  @override
  String get tncInitDelay => 'Retardo por línea (ms)';

  @override
  String get tncInitDelayTip =>
      'Espera entre líneas. El módulo necesita tiempo; si es muy corto se pierden comandos';

  @override
  String get tncInitSendAction => 'Enviar cadena de inicio ahora';

  @override
  String tncInitSent(int n) {
    return '$n línea(s) de inicio enviadas';
  }

  @override
  String get tncInitEmpty => 'No hay cadena de inicio';

  @override
  String get tncPushParams => 'Enviar parámetros KISS al conectar';

  @override
  String get tncPushParamsTip =>
      'Desactivado por defecto (igual que APRSdroid). Si se activa, los valores de arriba se envían al TNC al conectar y sobrescriben su configuración; valores inadecuados pueden hacer que nunca transmita, así que actívalo solo si quieres gestionarlo de forma centralizada.';

  @override
  String get tncTxTestTitle => 'Autoprueba de TX';

  @override
  String get tncTxTestSubtitle =>
      'Escribe una trama de prueba al TNC para distinguir problemas de enlace o del TNC';

  @override
  String get tncTxTestHint =>
      'Envía una trama de estado (sin coordenadas), así que no moverá tu estación en aprs.fi. Si indica \"escrito\" pero no se transmite, el problema está en el TNC: prueba primero la cadena de inicio (KISS ON / RESTART) y luego revisa TxDelay y la ocupación del canal.';

  @override
  String get tncTxTestAction => 'Escribir trama de prueba';

  @override
  String get tncTxTestOkPrefix => 'Escrito';

  @override
  String tncTxTestOk(String n) {
    return 'Escrito en el TNC ($n tramas en total). Si la radio sigue sin transmitir, el problema está en el TNC: prueba la cadena de inicio o revisa TxDelay.';
  }

  @override
  String tncTxTestFail(String err) {
    return 'No escrito: $err';
  }

  @override
  String get tncNeedConnected => 'Conecta primero el TNC';

  @override
  String msgLenCounter(int chars, int bytes) {
    return '$chars/67 caracteres · $bytes/512 bytes en total';
  }

  @override
  String msgOverSpecAsk(int chars) {
    return 'Este mensaje tiene $chars caracteres y supera el límite de 67 de la especificación APRS. La mayoría de los clientes aún lo mostrará, pero algunos clientes/pasarelas lo truncan o rechazan, así que la otra estación podría no poder interpretarlo. ¿Enviar igualmente?';
  }

  @override
  String msgOverServerLimit(int bytes, int over) {
    return 'El paquete tiene $bytes bytes y supera el límite de 512 bytes por línea de APRS-IS. El servidor podría descartarlo por completo (ni siquiera llegaría la cabecera). Acorta unos $over bytes.';
  }

  @override
  String get msgSendAnyway => 'Enviar igualmente';

  @override
  String get msgSpecLimitHint =>
      'La especificación APRS recomienda mensajes de menos de 67 caracteres: el texto más largo puede truncarse o no interpretarse en algunos clientes.';

  @override
  String get msgBlockedTooLong =>
      'Envío bloqueado: el paquete supera el límite de APRS-IS';

  @override
  String get beaconRfBeaconOff => 'Baliza RF desactivada';

  @override
  String get beaconRfEnableHint =>
      'La transmisión automática en una fuente de RF requiere activar «Baliza RF». Hasta entonces no se transmite la posición automáticamente (ni corre la cuenta atrás).';

  @override
  String get beaconRfEnableAction => 'Activar baliza RF';

  @override
  String get beaconRfEnabled =>
      'Baliza RF activada: transmitirá según el intervalo';

  @override
  String get beaconRfEnableWarn =>
      'La transmisión usa tu indicativo: opera dentro de tu licencia';

  @override
  String get diagTitle => 'Autodiagnóstico del enlace';

  @override
  String get diagSubtitle =>
      'Comprueba protocolo, permisos y dispositivos capa por capa';

  @override
  String get diagRun => 'Ejecutar prueba';

  @override
  String get diagRunning => 'Probando…';

  @override
  String diagPassed(int n) {
    return '$n correctas';
  }

  @override
  String diagFailed(int n) {
    return '$n fallidas';
  }

  @override
  String get diagHint =>
      'Los bucles de protocolo funcionan sin radio: descarta el software y luego revisa dispositivos y cableado';

  @override
  String get diagTncSection => 'TNC (KISS / AX.25)';

  @override
  String get diagAudioSection => 'Audio (AFSK 1200)';

  @override
  String get diagKissEscape => 'Escape KISS';

  @override
  String get diagKissEscapeFail =>
      'Fallo al deshacer el escape KISS (problema de software: cambiar el dispositivo no ayuda)';

  @override
  String get diagAx25 => 'Tramado AX.25';

  @override
  String get diagAx25Fail =>
      'Fallo de codificación AX.25 (paquete mal formado)';

  @override
  String diagAx25Mismatch(String got) {
    return 'El ida y vuelta AX.25 no coincide: $got';
  }

  @override
  String get diagFcs => 'Comprobación FCS';

  @override
  String get diagFcsFail =>
      'La comprobación FCS es incorrecta (un cambio de un byte debe rechazarse)';

  @override
  String get diagTncLoopback => 'Bucle de protocolo TNC';

  @override
  String diagTncLoopbackOk(int len) {
    return 'Ida y vuelta KISS/AX.25 idéntico ($len bytes)';
  }

  @override
  String get diagAfskLoopback => 'Bucle de módem AFSK';

  @override
  String diagAfskLoopbackOk(int samples, int rate) {
    return 'Modular → demodular idéntico ($samples muestras @${rate}Hz)';
  }

  @override
  String diagAfskLoopbackFail(int n) {
    return '$n trama(s) decodificada(s): se esperaba 1';
  }

  @override
  String get diagAfskLevelFail =>
      'Nivel de onda demasiado bajo (casi silencio)';

  @override
  String get diagPlatform => 'Compatibilidad de plataforma';

  @override
  String diagPlatformOk(String name) {
    return 'Disponible · motor $name';
  }

  @override
  String get diagTncPlatformNo => 'Este sistema no admite enlaces TNC';

  @override
  String get diagAudioPlatformWarn =>
      'Sin audio en tiempo real: el modo WAV sigue disponible';

  @override
  String get diagNoRealtime => 'no en tiempo real';

  @override
  String get diagPermission => 'Permiso de micrófono';

  @override
  String get diagPermissionOk => 'Concedido';

  @override
  String get diagSkipped => 'Omitido (plataforma no compatible)';

  @override
  String get diagCapture => 'Captura de audio';

  @override
  String diagCaptureOk(int bytes, int rate) {
    return 'Recibidos $bytes bytes @${rate}Hz';
  }

  @override
  String get diagCaptureNoData =>
      'No se recibieron datos de audio: revisa el dispositivo de entrada y los permisos';

  @override
  String diagCaptureFailed(String err) {
    return 'No se pudo iniciar la captura: $err';
  }

  @override
  String get diagSpeaker => 'Salida de altavoz';

  @override
  String get diagSpeakerOk => 'Tono de prueba reproducido';

  @override
  String diagSpeakerFail(String err) {
    return 'Fallo de reproducción: $err';
  }

  @override
  String get diagFileIo => 'E/S de archivo WAV';

  @override
  String diagFileIoOk(int rate) {
    return 'Escritura → lectura → decodificación idénticas @${rate}Hz';
  }

  @override
  String diagFileWriteFail(String err) {
    return 'Fallo de escritura: $err';
  }

  @override
  String get diagFileReadFail => 'Fallo de lectura del archivo';

  @override
  String get diagFileDecodeFail =>
      'No se decodificó ningún paquete del archivo (¿no es una grabación AFSK 1200?)';

  @override
  String get connAudioSourceHint =>
      'El modo de audio no usa servidor, filtros ni ajustes KISS';

  @override
  String get testTxTitle => 'Transmisión de prueba';

  @override
  String get testTxDesc =>
      'Envía un paquete de estado para comprobar que el enlace llega al aire';

  @override
  String get testTxAction => 'Transmitir trama de prueba';

  @override
  String get testTxSent => 'Trama de prueba entregada al enlace';

  @override
  String testTxFail(String err) {
    return 'Fallo de la trama de prueba: $err';
  }

  @override
  String get testTxNeedsConnect => 'Conecta primero el enlace';

  @override
  String get testTxHint =>
      'Esto **transmite de verdad** (paquete de estado, sin coordenadas). Asegúrate de operar dentro de tu licencia e indicativo';

  @override
  String get audioStatsTitle => 'Estadísticas de audio';

  @override
  String audioStatRx(int n) {
    return '$n tramas recibidas';
  }

  @override
  String audioStatTx(int n) {
    return '$n tramas enviadas';
  }

  @override
  String audioStatDrop(int n) {
    return '$n bytes descartados durante la transmisión';
  }

  @override
  String get audioRestart => 'Reiniciar enlace de audio';

  @override
  String get audioTxDisabled =>
      '\"Permitir transmisión\" desactivado: solo recepción';

  @override
  String get audioLoopbackHint =>
      'La autocomprobación hace una ida y vuelta real de modulación→demodulación; en Android el micrófono se pausa al transmitir (semidúplex)';

  @override
  String get notifAudioConnected => 'Enlace de audio en línea';

  @override
  String get notifAudioDisconnected => 'Enlace de audio desconectado';

  @override
  String connConnectingAudio(String name) {
    return 'Abriendo audio ($name)…';
  }

  @override
  String connAudioConnected(String rate) {
    return 'Enlace de audio en línea · $rate';
  }

  @override
  String connRetryAudio(int seconds) {
    return 'No se pudo abrir el audio · reintentando en ${seconds}s…';
  }

  @override
  String connRetryAudioDetail(String detail, int seconds) {
    return 'Fallo de audio ($detail) · reintentando en ${seconds}s…';
  }

  @override
  String connAudioLinkLost(int seconds) {
    return 'Enlace de audio perdido · reconectando en ${seconds}s…';
  }

  @override
  String connAudioPositionSent(String call) {
    return 'Enviado por audio · posición transmitida ($call)';
  }

  @override
  String get dataSourceAudio => 'Audio (tarjeta de sonido)';

  @override
  String get dataSourceAudioDesc =>
      'AFSK 1200 hacia/desde una radio por micrófono/altavoz o cable de sonido';

  @override
  String get audioSettings => 'Audio (TNC de tarjeta de sonido)';

  @override
  String get audioSettingsSubtitle =>
      'Envía y recibe paquetes AFSK 1200 con la tarjeta de sonido';

  @override
  String get audioBackend => 'Motor de audio';

  @override
  String get audioBackendMode => 'Motor de audio';

  @override
  String get audioBackendAuto => 'Automático (preferir WASAPI)';

  @override
  String get audioBackendWasapi => 'WASAPI';

  @override
  String get audioBackendWinmm => 'winmm (compatibilidad)';

  @override
  String get audioBackendTip =>
      'WASAPI convierte formatos y permite la captura del sistema; winmm solo es un respaldo de compatibilidad.';

  @override
  String get audioLoopback => 'Capturar la reproducción del sistema (loopback)';

  @override
  String get audioLoopbackTip =>
      'Graba lo que reproduce el equipo sin cable virtual; desactívalo al capturar la entrada de una radio o tarjeta USB.';

  @override
  String get audioLoopbackDeviceHint =>
      'La lista muestra dispositivos de reproducción (loopback del sistema)';

  @override
  String get audioBackendChanged =>
      'Motor de audio cambiado; reconecta para aplicarlo';

  @override
  String get audioWasapiFallback => 'WASAPI no disponible; se usó winmm';

  @override
  String get audioUnsupported =>
      'Este sistema no admite audio en tiempo real (el modo WAV sí está disponible)';

  @override
  String get audioNeedPermission =>
      'Se requiere permiso de micrófono (RECORD_AUDIO): concédelo e inténtalo de nuevo';

  @override
  String get audioCaptureTitle => 'Captura de audio';

  @override
  String get audioCaptureDesc =>
      'Demodula AFSK 1200 desde la entrada de micrófono/línea';

  @override
  String get audioCaptureStart => 'Iniciar captura';

  @override
  String get audioCaptureStop => 'Detener captura';

  @override
  String get audioSampleRate => 'Frecuencia de muestreo';

  @override
  String get audioSampleRateTip =>
      '22050 Hz es lo habitual en TNC de tarjeta de sonido; usa 44100/48000 si no se admite. Cambiarlo reinicia la captura';

  @override
  String get audioLevel => 'Nivel de entrada';

  @override
  String get audioLevelTip =>
      'El medidor sube con señal; \"Demodulación sincronizada\" se ilumina al detectar AFSK';

  @override
  String get audioSynced => 'Demodulación sincronizada';

  @override
  String get audioUnlocked => 'Sin sincronizar';

  @override
  String audioBadFrames(int n) {
    return '$n decodificaciones abortadas (ruido/desincronización)';
  }

  @override
  String get audioBaud => 'Velocidad en baudios';

  @override
  String get audioTones => 'Tonos (mark/space)';

  @override
  String get audioTxTitle => 'Transmisión de audio';

  @override
  String get audioTxDesc =>
      'Escucha antes de transmitir para evitar colisiones';

  @override
  String get audioTxEnabled => 'Permitir transmisión';

  @override
  String get audioTxEnabledTip =>
      'Si está desactivado, solo recepción: útil si solo quieres escuchar balizas';

  @override
  String get audioTxDelayTip =>
      'Duración del preámbulo: da tiempo al demodulador remoto y al PTT';

  @override
  String get audioToneMark => 'Tono mark (Hz)';

  @override
  String get audioToneSpace => 'Tono space (Hz)';

  @override
  String get audioMarkTip =>
      'Bell 202 define mark 1200 Hz y space 2200 Hz; la tolerancia es de unos pocos Hz';

  @override
  String get audioSpaceTip =>
      'Tono space. Junto con mark define el desplazamiento FSK (1000 Hz nominal)';

  @override
  String get audioBaudTip =>
      'APRS en VHF es siempre 1200 bd (Bell 202); 300 bd es para HF';

  @override
  String get audioTxDelayLabel => 'Preámbulo Tx (ms)';

  @override
  String get audioTnc2Tip =>
      'Formato SRC>DEST,PATH:info, p. ej. BG7LZQ-9>APALOC:>TEST';

  @override
  String get audioCsmaWait => 'Esperar canal libre (ms)';

  @override
  String get audioCsmaWaitTip =>
      'Cuánto esperar si el canal está ocupado; 0 = transmitir de inmediato';

  @override
  String get audioStopTx => 'Detener transmisión';

  @override
  String get audioWavTitle => 'Modo de archivo WAV';

  @override
  String get audioWavDesc =>
      'Decodifica una grabación sin conexión o exporta un paquete como audio';

  @override
  String get audioWavPath => 'Ruta del archivo';

  @override
  String get audioWavDecodeAction => 'Decodificar este WAV';

  @override
  String get audioWavExportAction => 'Exportar este paquete';

  @override
  String get audioWavTnC2 => 'Paquete a exportar (TNC2)';

  @override
  String get audioWavNone =>
      'No se decodificó ningún paquete (¿no es una grabación AFSK 1200?)';

  @override
  String audioWavFound(int n) {
    return '$n paquete(s) decodificado(s)';
  }

  @override
  String audioWavWritten(String path) {
    return 'Guardado en $path';
  }

  @override
  String audioWavFailed(String err) {
    return 'Fallo de E/S: $err';
  }

  @override
  String connTncConnected(String arg) {
    return 'TNC conectado · $arg';
  }

  @override
  String connTncPositionSent(String arg) {
    return 'TNC conectado · posición enviada ($arg)';
  }

  @override
  String connRetryTnc(int n) {
    return 'Falló la conexión TNC · reintentando en ${n}s…';
  }

  @override
  String connRetryTncDetail(String e, int n) {
    return 'Falló la conexión TNC ($e) · reintentando en ${n}s…';
  }

  @override
  String connTncLinkLost(int n) {
    return 'Enlace TNC perdido · reconectando en ${n}s…';
  }

  @override
  String get tncErrNoDevice => 'ningún dispositivo TNC emparejado';

  @override
  String get tncErrUnsupported => 'no compatible con esta plataforma';

  @override
  String get tncErrNotConnected => 'enlace sin conectar';

  @override
  String get tncErrOpenRead => 'no se puede abrir el dispositivo para lectura';

  @override
  String get tncErrOpenWrite =>
      'no se puede abrir el dispositivo para escritura: los puertos COM son exclusivos; comprueba si otra app lo usa';

  @override
  String get tncErrBadFormat => 'paquete mal formado';

  @override
  String get tncErrFrameTooLong => 'la trama supera el límite de tamaño';

  @override
  String get tncErrTimeout => 'tiempo agotado';

  @override
  String get translateMyLang => 'Mi idioma';

  @override
  String get translateMyLangHint =>
      'Los mensajes recibidos se traducen a este idioma';

  @override
  String get translatePeerLang => 'Idioma de la otra parte';

  @override
  String get translatePeerUnknownHint =>
      'Se detecta automáticamente en sus mensajes';

  @override
  String get translateLearned => 'Detectado automáticamente';

  @override
  String get translatePeerUnknown =>
      'Aún no se conoce el idioma de la otra parte: indícalo en los ajustes de traducción o se detectará tras varios mensajes suyos';

  @override
  String get translateSideIncoming => 'recibido';

  @override
  String get translateSideOutgoing => 'enviado';

  @override
  String get translateToMeTag => 'para mí';

  @override
  String get translateToPeerTag => 'lo que leerán';

  @override
  String get translateContrast => 'Mostrar original y traducción juntos';

  @override
  String get translateContrastTip =>
      'Si está desactivado solo se ve la traducción (el original sigue en pulsación larga)';

  @override
  String get translateProviderFree => 'Gratis (sin clave)';

  @override
  String get translateProviderFreeDesc =>
      'Funciona sin configurar · usa un endpoint público que puede limitarse o ser inestable';

  @override
  String translateFreeFailed(String e) {
    return 'El endpoint gratuito no está disponible ($e) · cambia a Google / Baidu / personalizado en los ajustes';
  }

  @override
  String get translateProviderAuto => 'Automático (recomendado)';

  @override
  String get translateProviderAutoDesc =>
      'Prueba varios endpoints sin clave y usa la primera traducción válida';

  @override
  String get translateProviderGooglePublic =>
      'Endpoint público de Google (sin clave)';

  @override
  String get translateProviderGooglePublicDesc =>
      'Buena calidad, pero puede limitarse (se observó 429)';

  @override
  String get translateProviderMyMemory => 'MyMemory (sin clave)';

  @override
  String get translateProviderMyMemoryDesc =>
      'API gratuita oficial, pero es una memoria de traducción: devuelve el original si no hay coincidencia';

  @override
  String get translateProviderLibre => 'LibreTranslate (autoalojable)';

  @override
  String get translateProviderLibreDesc =>
      'Código abierto; lo más fiable es autoalojarlo. Las instancias públicas ya piden clave y a menudo no tienen chino';

  @override
  String get translateLibreUrl => 'URL de la instancia';

  @override
  String get translateLibreKey =>
      'Clave de API de la instancia (necesaria en públicas; vacía si es propia)';

  @override
  String get translateUsedProvider => 'Usado realmente';

  @override
  String get translateUntranslated =>
      'El endpoint no tradujo realmente (devolvió el original); se probó el siguiente';

  @override
  String translateAutoAllFailed(String e) {
    return 'Fallaron todos los endpoints sin clave ($e) · usa una clave de Google/Baidu o tu propia instancia en los ajustes';
  }

  @override
  String get translateLangUnsupported =>
      'Este proveedor no puede traducir a ese idioma · prueba «Automático» u otro proveedor';

  @override
  String get translateLangScopeNote =>
      'Cada proveedor cubre idiomas distintos (p. ej. Baidu estándar admite indonesio «id», pero no todas las direcciones) — si no se admite, la app sugiere Automático u otro proveedor';

  @override
  String get langNameZh => 'chino simplificado';

  @override
  String get langNameZhTw => 'chino tradicional';

  @override
  String get langNameEn => 'inglés';

  @override
  String get langNameJa => 'japonés';

  @override
  String get langNameKo => 'coreano';

  @override
  String get langNameEs => 'español';

  @override
  String get langNameFr => 'francés';

  @override
  String get langNameDe => 'alemán';

  @override
  String get langNameRu => 'ruso';

  @override
  String get langNamePt => 'portugués';

  @override
  String get langNameIt => 'italiano';

  @override
  String get langNameId => 'indonesio';

  @override
  String get langNameTh => 'tailandés';

  @override
  String get langNameVi => 'vietnamita';

  @override
  String get langNameAr => 'árabe';

  @override
  String get translateOutgoing => 'Traducir a su idioma antes de enviar';

  @override
  String get translateOutgoingTip =>
      'Si está activado, al enviar se traduce el texto a su idioma: comprueba que puedan leerlo';

  @override
  String get translateInput => 'Traducir lo escrito';

  @override
  String translateOutPreview(String text) {
    return 'Se enviará: $text';
  }

  @override
  String translateOutPreviewHint(String lang) {
    return 'Traducido a $lang · toca enviar para transmitir esto';
  }

  @override
  String get translateOutCancel => 'Cancelar traducción';

  @override
  String get translateOutNeedPeer =>
      'Aún no se conoce su idioma: indícalo en los ajustes de traducción de la conversación';

  @override
  String translateSentAs(String text) {
    return 'Enviado en su idioma: $text';
  }

  @override
  String translateTooLongAfter(int n) {
    return 'La traducción supera el límite ($n caracteres); no se envió';
  }

  @override
  String get dateToday => 'Hoy';

  @override
  String get dateYesterday => 'Ayer';

  @override
  String dateDividerFull(int y, int m, int d, String w) {
    return '$d/$m/$y $w';
  }

  @override
  String dateWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': 'lun',
      '2': 'mar',
      '3': 'mié',
      '4': 'jue',
      '5': 'vie',
      '6': 'sáb',
      '7': 'dom',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get translate => 'Traducir';

  @override
  String get translateText => 'Traducir texto';

  @override
  String get translateSettings => 'Ajustes de traducción';

  @override
  String get translateSettingsSubtitle =>
      'Proveedor, idiomas y traducción automática';

  @override
  String get translateProvider => 'Proveedor';

  @override
  String get translateProviderGoogle => 'Google Translate';

  @override
  String get translateProviderBaidu => 'Baidu Translate';

  @override
  String get translateProviderCustom => 'Personalizado';

  @override
  String get translateGoogleKey => 'Clave de API de Google';

  @override
  String get translateGoogleKeyTip =>
      'Clave de API de Google Cloud Translation v2: créala en la consola de Google Cloud';

  @override
  String get translateBaiduAppId => 'App ID de Baidu';

  @override
  String get translateBaiduKey => 'Clave secreta de Baidu';

  @override
  String get translateBaiduTip =>
      'Solicita traducción de texto general en la plataforma de Baidu; la clave se guarda solo en este dispositivo';

  @override
  String get translateCustomUrl => 'URL del endpoint';

  @override
  String get translateCustomMethod => 'Método HTTP';

  @override
  String get translateCustomHeaders => 'Cabeceras (JSON)';

  @override
  String get translateCustomBody => 'Plantilla del cuerpo';

  @override
  String translateCustomBodyTip(String text, String from, String to) {
    return 'Marcadores: $text, $from, $to. Se ignora con el método GET';
  }

  @override
  String get translateCustomResultPath => 'Ruta JSON del resultado';

  @override
  String get translateCustomResultPathTip =>
      'Ruta con puntos e índices de array, p. ej. data.translations.0.translatedText';

  @override
  String get translateTest => 'Probar traducción';

  @override
  String translateTestOk(String text) {
    return 'El proveedor funciona: $text';
  }

  @override
  String get translateNeedConfig =>
      'Configura primero el proveedor de traducción';

  @override
  String translateFailed(String e) {
    return 'Falló la traducción: $e';
  }

  @override
  String get translateTargetLang => 'Traducir a';

  @override
  String get translateSourceLang => 'Idioma de origen';

  @override
  String get translateAuto => 'Traducir automáticamente los mensajes entrantes';

  @override
  String get translateAutoTip =>
      'Se aplica solo a esta conversación y solo traduce los mensajes recibidos';

  @override
  String get translateShowOriginal => 'Ver original';

  @override
  String get translateShowTranslation => 'Ver traducción';

  @override
  String get translateRetry => 'Traducir de nuevo';

  @override
  String get translateTranslating => 'Traduciendo…';

  @override
  String get translateCopyOriginal => 'Copiar original';

  @override
  String get translateCopyResult => 'Copiar traducción';

  @override
  String get translateLangAuto => 'Detectar automáticamente';

  @override
  String get translateSameLang =>
      'La traducción es idéntica al original · puede que no necesite traducción o que el proveedor fallara';

  @override
  String get translateNotNeeded =>
      'Aquí no hay nada que traducir (números / símbolos / indicativos)';

  @override
  String translateBubbleCount(int n) {
    return '$n traducidos';
  }

  @override
  String get translatePrivacyNote =>
      'La traducción envía el texto de los mensajes al proveedor externo que elijas; valora la privacidad';

  @override
  String get notifTncConnected => 'TNC conectado';

  @override
  String get notifTncDisconnected => 'TNC desconectado';

  @override
  String get dataSourceTitle => 'Fuente de datos';

  @override
  String get dataSourceSubtitle => 'De dónde vienen los paquetes';

  @override
  String get dataSourceAprsIs => 'APRS-IS';

  @override
  String get dataSourceAprsIsDesc => 'Red APRS global por internet';

  @override
  String get dataSourceTnc => 'TNC';

  @override
  String get dataSourceTncDesc =>
      'Envía y recibe por radio mediante un TNC Bluetooth o serie';

  @override
  String get dataSourceSwitchHint =>
      'Cambiar la fuente de datos desconecta el enlace actual';

  @override
  String get honorResetRow => 'Borrar distinciones leídas';

  @override
  String get honorResetTitle => '¿Borrar distinciones leídas?';

  @override
  String get honorResetConfirm =>
      'Borra el registro de “leídas” para que todas las distinciones que ya tienes vuelvan a mostrarse la próxima vez.';

  @override
  String get honorResetButton => 'Borrar';

  @override
  String get honorResetDone => 'Distinciones leídas borradas';

  @override
  String get heatLevel => 'Nivel del mapa de calor';

  @override
  String get heatLevelLow => 'Suave';

  @override
  String get heatLevelMid => 'Medio';

  @override
  String get heatLevelHigh => 'Fuerte';

  @override
  String get mapLabelsAlways => 'Mostrar siempre etiquetas del mapa';

  @override
  String get mapRecent => 'Mostrar recientes';

  @override
  String get mapLabelsAlwaysDesc =>
      'Muestra la etiqueta de indicativo de cada estación en el mapa sin importar la cantidad de estaciones ni el zoom.';

  @override
  String get startFromFavorites => 'Empezar desde una estación favorita';

  @override
  String get boxConnectAction => 'Conectar caja';

  @override
  String get boxLinkUnsupported =>
      'El enlace de la caja no es compatible en esta plataforma (requiere Bluetooth o serie USB)';

  @override
  String get boxNoDevicePaired =>
      'No se encontró ningún dispositivo: empareja la caja en los ajustes de Bluetooth del sistema o conecta un cable serie USB (OTG)';

  @override
  String get dataNoticeTitle => 'Aviso de datos y red';

  @override
  String get dataNoticeBody =>
      'Conectarte a un servidor APRS de terceros es tu propia decisión. Este software no proporciona, opera ni recomienda ninguna dirección de servidor.\n\nUna vez conectado, tu indicativo, posición, mensajes y otros contenidos viajan por ese servidor y la red APRS-IS, y pueden ser recibidos, almacenados o archivados públicamente por terceros. APRS es texto plano: no envíes secretos de Estado, secretos comerciales, datos personales ni información de ubicación sensible.\n\nDebes confirmar que el servidor al que te conectas y tu uso del mismo son lícitos, y asumes la responsabilidad derivada de la transferencia transfronteriza de datos, el tratamiento de datos personales y la normativa de radio. No operamos ningún servidor ni tenemos afiliación, agencia o cooperación con servidores de terceros.\n\nAl pulsar \"Aceptar y conectar\" confirmas que has leído, entendido y aceptado lo anterior (véanse las cláusulas 2.4, 2.5 y 4.8 de los Términos de uso).';

  @override
  String get dataNoticeAccept => 'Aceptar y conectar';

  @override
  String get dataNoticeDecline => 'Ahora no';

  @override
  String get blTitle => 'Este dispositivo ha sido bloqueado';

  @override
  String get agentAuthTitle => 'El agente requiere autorización';

  @override
  String get agentAuthBody =>
      'El agente no está abierto a usuarios comunes. Descarga y completa la carta de compromiso y envíala a la dirección de abajo. Una vez aprobada, tu indicativo se añade a la lista de autorización, que la app obtiene del sitio oficial.';

  @override
  String get agentAuthCallLabel => 'Indicativo de este dispositivo';

  @override
  String get agentAuthStep1Title => 'Descarga la carta';

  @override
  String get agentAuthStep1Desc =>
      'Toca \"Descargar la carta\" abajo para abrir la carta oficial en el navegador.';

  @override
  String get agentAuthStep2Title => 'Completa y envía';

  @override
  String get agentAuthStep2Desc =>
      'Tras completarla con veracidad, envíala por correo a:';

  @override
  String get agentAuthStep3Title => 'Espera la revisión y vuelve a comprobar';

  @override
  String get agentAuthStep3Desc =>
      'Una vez aprobada, toca \"Comprobar de nuevo\" para activarlo. La lista usa la misma arquitectura que la lista de bloqueo y se obtiene del sitio oficial.';

  @override
  String get agentAuthDownload => 'Descargar la carta';

  @override
  String get agentAuthEmail => 'Enviar por correo';

  @override
  String get agentAuthMailTo => 'Solicitar a:';

  @override
  String get agentAuthMailSubject => 'Solicitud de autorización del agente';

  @override
  String get agentAuthMailBody =>
      'Hola, quiero usar la función de agente de APRSLocus. He completado la carta de compromiso con veracidad y acepto sus términos. Mi indicativo:';

  @override
  String get agentAuthRecheck => 'Comprobar autorización de nuevo';

  @override
  String get agentAuthChecking => 'Comprobando…';

  @override
  String get agentAuthBack => 'Ahora no';

  @override
  String get agentAuthGranted =>
      'Autorización confirmada: el agente ya está activado';

  @override
  String get agentAuthStillPending =>
      'Aún no se encuentra autorización; tu solicitud puede seguir en revisión';

  @override
  String get agentAuthHint =>
      'La función de agente requiere autorización; este indicativo no está en la lista de autorización.';

  @override
  String get blBody =>
      'Según la sección 8.2 de los Términos de uso, podemos restringir, suspender o terminar el uso de quien incumpla el acuerdo. Este dispositivo (indicativo o ID de instalación) figura en la lista de restricción, por lo que la app ya no puede utilizarse.';

  @override
  String get blReason => 'Motivo';

  @override
  String get blMatched => 'Entrada coincidente';

  @override
  String get blId => 'ID de instalación';

  @override
  String get blContact =>
      'Si crees que es un error, abre un Issue en el repositorio de GitHub e incluye el ID de instalación de arriba: es lo único con lo que podemos comparar.';

  @override
  String get blRetry => 'Comprobar de nuevo';

  @override
  String get blChecking => 'Comprobando…';

  @override
  String get donateNotice =>
      'Las donaciones son totalmente voluntarias: no compran ninguna función, soporte prioritario ni compromiso de servicio, y no son reembolsables. Los menores deben pedir permiso a su tutor.';

  @override
  String get boxDeviceTitle => 'APRSlocusBOX';

  @override
  String get boxDeviceDesc =>
      'La caja: conéctala para cambiar su configuración, darle posición y lanzar un beacon';

  @override
  String get boxBindTitle => 'Conexión de la caja';

  @override
  String get boxModeTip =>
      'El Bluetooth solo funciona si el modo enlace de la caja es bt o both; en modo wifi usa un cable serie USB. link y bt se aplican tras reiniciar la caja.';

  @override
  String get boxBtLinkWarn =>
      'La caja está en link = wifi: la gestión por Bluetooth no funcionará. Cámbialo a bt/both y reinicia, o usa un cable serie USB.';

  @override
  String get boxBaud => 'Velocidad serie (USB / escritorio)';

  @override
  String get boxStatTitle => 'Estado de la caja';

  @override
  String get boxStatLinkMode => 'Modo de enlace';

  @override
  String get boxStatBeacon => 'Beacon automático';

  @override
  String get boxStatHost => 'Servidor APRS-IS';

  @override
  String get boxStatGps => 'Baudios del GPS';

  @override
  String get boxStatEvents => 'Recuento de eventos';

  @override
  String get boxLastEvent => 'Último evento';

  @override
  String get boxNoEventYet => 'Aún no hay eventos';

  @override
  String get boxModeTitle => 'Modo de página';

  @override
  String get boxModeHint =>
      'Automático elige el modo según la configuración del equipo; el modo tarjeta AI Passport muestra sus ajustes propios y el modo genérico conserva los de APRS-IS / baliza / radio.';

  @override
  String get boxModeLabel => 'Modo';

  @override
  String get boxModeAuto => 'Automático';

  @override
  String get boxModeCard => 'Modo tarjeta AI Passport';

  @override
  String get boxModeGeneric => 'Modo genérico';

  @override
  String get boxModeCurrent => 'Modo actual';

  @override
  String get boxAiDesc =>
      'Tarjeta AI Passport: el teléfono envía los datos y la pantalla muestra radar, posición y estaciones.';

  @override
  String get boxAiSettingsTitle => 'Ajustes de AI Passport';

  @override
  String get boxAiSettingsHint =>
      'Se guardan en la tarjeta. Toca un elemento para editar; los cambios se aplican al guardar.';

  @override
  String get boxAiName => 'Nombre del dispositivo';

  @override
  String get boxAiSsid => 'SSID';

  @override
  String get boxAiBright => 'Brillo de pantalla (20–100)';

  @override
  String get boxAiDim => 'Atenuación automática (s, 0 = off)';

  @override
  String get boxAiDimPct => 'Nivel atenuado (0–40)';

  @override
  String get boxAiSleep => 'Apagado automático (s, 0 = off)';

  @override
  String get boxAiBeep => 'Tono de botones';

  @override
  String get boxAiBeepVol => 'Volumen del tono (0–100)';

  @override
  String get boxAiPageNear => 'Mostrar página Cerca';

  @override
  String get boxAiPageEvt => 'Mostrar página Eventos';

  @override
  String get boxAiBle => 'Bluetooth';

  @override
  String get boxAiRadar => 'Alcance del radar (km, 0 = auto)';

  @override
  String get boxAiRadarTip =>
      '0 ajusta al faro más lejano; 1–500 fija el alcance y las estaciones fuera quedan en el borde.';

  @override
  String get boxAiRadarInvalid =>
      'Introduce un número entero de 0 a 500 (0 = auto)';

  @override
  String get boxCfgTitle => 'Configuración de la caja';

  @override
  String get boxCfgSubtitle =>
      'Los nombres de clave coinciden con la documentación; toca un elemento para cambiarlo';

  @override
  String get boxCfgRead => 'Leer configuración';

  @override
  String get boxCfgEmpty =>
      'Aún no se ha leído la configuración — conecta primero y toca Leer configuración';

  @override
  String get boxCfgRebootHint =>
      'link y bt son ajustes de arranque: reinicia la caja para aplicarlos';

  @override
  String get boxCfgSent => 'Enviado a la caja';

  @override
  String get boxCfgEditTitle => 'Cambiar ajuste';

  @override
  String get boxCfgEditHint =>
      'Envía CFG clave=valor; déjalo vacío para borrar el valor';

  @override
  String get boxCfgMasked =>
      'Las contraseñas no se muestran: déjalo vacío para no cambiarla o escribe un valor nuevo';

  @override
  String get boxCfgNoChange => 'Sin cambios (la contraseña no se muestra)';

  @override
  String get boxFeedTitle => 'Enviar posición a la caja';

  @override
  String get boxFeedSubtitle =>
      'Úsalo si la caja no tiene GPS; la posición enviada vale 60 segundos';

  @override
  String get boxFeedAuto => 'Enviar automáticamente (cada 30 s)';

  @override
  String get boxFeedSend => 'Enviar posición actual';

  @override
  String get boxFeedStop => 'Dejar de enviar';

  @override
  String get boxFeedNoFix =>
      'El teléfono aún no tiene posición — consíguela primero en la página principal';

  @override
  String get boxActTitle => 'Acciones de la caja';

  @override
  String get boxActBeacon => 'Beacon ahora';

  @override
  String get boxActStatus => 'Paquete de estado';

  @override
  String get boxActNet => 'Reconectar APRS-IS';

  @override
  String get boxActClear => 'Borrar estaciones';

  @override
  String get boxActTest => 'Autoprueba de formato';

  @override
  String get boxActReboot => 'Reiniciar la caja';

  @override
  String get boxPushTitle => 'Estado del teléfono a la caja';

  @override
  String get boxPushStatus =>
      'Enviar estado en vivo (pulso / velocidad / cuenta atrás / distancia)';

  @override
  String get boxPushHint =>
      'La página PHONE de la caja muestra esto; solo se dibuja en la pantalla de la caja, nunca sale al aire. Es distinto de enviar una posición.';

  @override
  String get boxPassHint =>
      'El passcode APRS-IS de la caja es -1 (**solo recepción**): para transmitir, cambia `pass` abajo por tu passcode - el del **indicativo base** (sin el -SSID)';

  @override
  String get boxEvtTitle => 'Eventos de la caja';

  @override
  String get dataSourcePkwdwpl => 'Puntos de ruta (Kenwood / Yaesu)';

  @override
  String get dataSourcePkwdwplDesc =>
      'Lee sentencias de puntos de ruta del equipo por Bluetooth o serie: Kenwood \$PKWDWPL o Yaesu \$GPWPL (solo recepción)';

  @override
  String get dataSourcePkwdwplHint =>
      'Puntos de ruta es un enlace de **solo recepción**: recibe estaciones pero nunca transmite (para transmitir usa APRS-IS / TNC / audio)';

  @override
  String connConnectingPkwdwpl(String arg) {
    return 'Conectando a Puntos de ruta ($arg)…';
  }

  @override
  String connPkwdwplConnected(String arg) {
    return 'Puntos de ruta conectado · $arg';
  }

  @override
  String get pkwdwplDeviceTitle => 'Dispositivo Puntos de ruta';

  @override
  String get pkwdwplDeviceDesc =>
      'Vincula el puerto del equipo y revisa la recepción de puntos de ruta';

  @override
  String get k10DeviceTitle => 'Quansheng UV-K10 Pro';

  @override
  String get k10DeviceDesc =>
      'UV-K10 Pro: recepción Bluetooth y ajustes USB / Bluetooth';

  @override
  String get k10WaitingDesc => 'Activado · esperando la radio';

  @override
  String get k10Unsupported =>
      'K10 Pro admite Bluetooth en Android y ajustes USB en Android, Linux y Windows';

  @override
  String get k10BindTitle => 'Conexión de la radio';

  @override
  String get k10BindSubtitle =>
      'Activa APRS y Bluetooth en el menú de la radio, luego escanea y elige el dispositivo';

  @override
  String get k10Hint =>
      'Al conectar, las estaciones APRS que recibe la radio aparecen en el mapa automáticamente. Si no llega nada, comprueba que el canal actual tenga tráfico APRS y revisa las tramas en el registro.';

  @override
  String get k10StatTitle => 'Estadísticas de recepción';

  @override
  String get k10Frames => 'Tramas recibidas';

  @override
  String get k10LastRx => 'Última recepción';

  @override
  String get k10RxBytes => 'Bytes recibidos';

  @override
  String get k10LastFrame => 'Última trama';

  @override
  String get k10NoFrame => 'Aún no hay tramas APRS';

  @override
  String get k10LogEmpty => 'Aún no hay registro de K10';

  @override
  String get k10AprsSettings => 'Ajustes APRS de la radio';

  @override
  String get k10AprsModeHint =>
      'Una vez conectada la radio, pulsa «Leer de la radio» para cargar sus ajustes APRS actuales.';

  @override
  String get k10AprsConnect =>
      'Conecta primero la radio en la página del dispositivo.';

  @override
  String get k10AprsRead => 'Leer de la radio';

  @override
  String get k10AprsWrite => 'Guardar en la radio';

  @override
  String get k10AprsWorking =>
      'La operación anterior de la radio sigue en curso.';

  @override
  String get k10AprsCommError =>
      'La radio no devolvió una respuesta válida. Comprueba la conexión y vuelve a leer.';

  @override
  String get k10AprsUnsupportedFirmware =>
      'La versión de firmware o de ajustes de esta radio no es compatible.';

  @override
  String get k10AprsReadOnlyFirmware =>
      'Este firmware admite la lectura de los ajustes APRS.';

  @override
  String get k10AprsProtected =>
      'La radio requiere una contraseña de programación. Usa software que permita autenticarla.';

  @override
  String get k10AprsEmpty =>
      'La radio devolvió una configuración APRS vacía. Comprueba que estás conectado a la radio correcta y vuelve a leer.';

  @override
  String get k10AprsConflict =>
      'La radio o sus ajustes cambiaron. Vuelve a leer antes de editar.';

  @override
  String get k10AprsUncertain =>
      'Es posible que se hayan guardado algunos cambios. Vuelve a leer la radio para comprobarlo.';

  @override
  String k10AprsInvalid(String field) {
    return 'Revisa el valor de $field.';
  }

  @override
  String get k10AprsSaved =>
      'Guardado y verificado. Pulsa EXIT en la radio para volver a la pantalla inicial y aplicar los ajustes.';

  @override
  String get k10AprsWriteAndReboot => 'Guardar y reiniciar';

  @override
  String get k10AprsRebootHint =>
      'Tras verificar los ajustes guardados, la app solicita reiniciar la radio y cierra la conexión actual. Si usas la posición del teléfono, vuelve a sincronizarla al reconectar.';

  @override
  String get k10AprsRebootSent =>
      'Ajustes verificados. Orden de reinicio enviada. Espera a que la radio vuelva a su pantalla de inicio.';

  @override
  String get k10AprsRebootUnconfirmed =>
      'Ajustes guardados. No se pudo confirmar el envío de la orden de reinicio. Reinicia la radio manualmente para aplicar los ajustes.';

  @override
  String get k10UsbHint =>
      'Conecta un cable de datos USB y abre la programación USB en la radio. USB permite leer y escribir ajustes. La recepción APRS en directo usa Bluetooth.';

  @override
  String get k10HistoryTitle => 'Historial APRS de la radio';

  @override
  String get k10HistoryInbox => 'Recibidos';

  @override
  String get k10HistoryOutbox => 'Enviados';

  @override
  String get k10HistoryReports => 'Balizas e informes';

  @override
  String get k10HistoryAuto => 'Recuperar al conectar';

  @override
  String get k10HistoryAutoPaused =>
      'La recuperación automática del historial se pausó tras un fallo de lectura por Bluetooth. Se reanudará cuando una lectura manual tenga éxito.';

  @override
  String get k10HistoryMinutes => 'Últimos 15 min';

  @override
  String k10HistoryHours(int hours) {
    return 'Últimas $hours h';
  }

  @override
  String get k10HistoryEmpty => 'Aún no hay registros locales.';

  @override
  String get k10HistoryNoTime => 'Hora de la radio desconocida';

  @override
  String get k10HistoryLocal =>
      'Lee manualmente la categoría seleccionada. Los registros se guardan en este dispositivo.';

  @override
  String get k10HistoryFirmware =>
      'El historial admite el firmware chino 8.01 a partir de 8.01.49 y el firmware inglés 8.02.';

  @override
  String get k10HistoryFailed =>
      'No se pudo leer o guardar el historial. Comprueba el modo de programación de la radio e inténtalo de nuevo.';

  @override
  String get k10ChannelAprs => 'Ajustes APRS de un canal de memoria';

  @override
  String get k10ChannelNumber => 'Número de canal de memoria (1–999)';

  @override
  String get k10ChannelRx => 'Recibir APRS en este canal';

  @override
  String get k10ChannelPtt => 'Baliza PTT (BOT al pulsar / EOT al soltar)';

  @override
  String get k10ChannelTxPreset => 'Canal de transmisión APRS';

  @override
  String k10ChannelCorresponding(String channel) {
    return 'Canal correspondiente $channel';
  }

  @override
  String get k10ChannelCurrent => 'Canal actual';

  @override
  String get k10AprsFinishDraft =>
      'Edita un grupo a la vez. Guarda los cambios actuales o restaura sus valores originales.';

  @override
  String get k10ChannelEmpty =>
      'Este canal de memoria está vacío. Introduce el número de un canal programado en la radio.';

  @override
  String get k10UsbLineCodingFailed =>
      'No se pudo configurar el puerto serie USB del K10 Pro. Pon la radio en modo de programación USB y vuelve a conectarla.';

  @override
  String get k10AprsBeacon => 'Ajustes de baliza';

  @override
  String get k10AprsFormat => 'Formato de baliza';

  @override
  String get k10AprsSource => 'Origen de la posición de la baliza';

  @override
  String get k10AprsNormalFormat => 'APRS estándar';

  @override
  String get k10AprsRadioGps => 'GPS de la radio';

  @override
  String get k10AprsFixed => 'Posición fija de la baliza';

  @override
  String get k10AprsPositionFieldsHint =>
      'Estas coordenadas y altitud son la configuración fija guardada en la radio, no lecturas GPS en directo. Seleccionar GPS de la radio o posición del teléfono no actualiza estos campos. En blanco significa sin configurar o no válido.';

  @override
  String get k10AprsAppPosition => 'Posición válida actual de la APP';

  @override
  String get k10AprsFillFixedPosition =>
      'Rellenar baliza fija con la posición de la APP';

  @override
  String get k10AprsFillFixedHint =>
      'Solo rellena el borrador: no cambia la fuente, transmite ni guarda. Para una baliza fija, selecciona Posición fija de la baliza y guarda. Para usar el teléfono, selecciona esa fuente, guarda y sincroniza.';

  @override
  String get k10AprsPhone => 'Posición del teléfono';

  @override
  String get k10AprsPhoneHint =>
      'Guarda primero el teléfono como origen y sincroniza la posición actual de APRSLocus. Vuelve a sincronizar después de reiniciar la radio.';

  @override
  String get k10AprsSyncPosition => 'Sincronizar posición actual';

  @override
  String get k10AprsPositionSynced =>
      'La posición actual se sincronizó con la radio.';

  @override
  String get k10AprsNoFix => 'APRSLocus aún no tiene una posición válida.';

  @override
  String get k10AprsGap => 'Intervalo mínimo de baliza';

  @override
  String get k10AprsInterval => 'Intervalo de baliza periódica';

  @override
  String get k10AprsIntervalHint =>
      '0–7200 s, 0 desactiva las balizas periódicas';

  @override
  String get k10AprsSymbol => 'Índice del símbolo de la radio';

  @override
  String get k10AprsSidetone => 'Tono de monitoreo de paquetes';

  @override
  String get k10AprsDestinationSsid => 'SSID de destino';

  @override
  String get k10AprsComment => 'Comentario de baliza';

  @override
  String get k10AprsMessageId => 'Identificadores de mensaje';

  @override
  String get k10AprsAutoReply => 'Respuesta automática';

  @override
  String get k10AprsReplyDelay => 'Retardo de respuesta automática';

  @override
  String get k10AprsReplyText => 'Texto de respuesta automática';

  @override
  String get k10AprsFilter => 'Filtro de recepción de la radio';

  @override
  String get k10AprsPresets => 'Preajustes APRS y ajustes de transmisión';

  @override
  String get k10AprsPreset => 'Frecuencia preajustada';

  @override
  String get k10AprsBandwidth => 'Ancho de banda preajustado';

  @override
  String get k10AprsPower => 'Potencia preajustada';

  @override
  String get k10AprsLow => 'Baja';

  @override
  String get k10AprsHigh => 'Alta';

  @override
  String get k10AprsPreamble => 'Preámbulo de transmisión';

  @override
  String get k10AprsTone => 'Tipo de tono de transmisión';

  @override
  String get k10AprsToneValue => 'Valor de tono de transmisión';

  @override
  String get k10AprsOff => 'Desactivado';

  @override
  String get k10AprsItem => 'Elemento';

  @override
  String get k10TxTitle => 'Transmisión APRS por Bluetooth';

  @override
  String get k10TxAuto => 'Transmitir balizas automáticamente';

  @override
  String get k10TxHint =>
      'Las balizas usan la posición actual del teléfono. La transmisión automática sigue el intervalo de la aplicación, con un mínimo de 30 segundos, y se desactiva al desconectar Bluetooth. Comprueba primero la frecuencia de transmisión de la radio.';

  @override
  String get k10TxNativeTimer =>
      'Para evitar balizas duplicadas, configura el intervalo de la radio en 0 y guarda antes de activar la transmisión automática desde el teléfono.';

  @override
  String get k10TxInvalid =>
      'Comprueba el indicativo, la posición o la longitud del paquete. Los mensajes admiten hasta 67 caracteres ASCII imprimibles, sin llave de apertura.';

  @override
  String get k10TxAccepted =>
      'La radio aceptó la solicitud. No se ha confirmado la recepción por radio.';

  @override
  String get k10TxRejected =>
      'La radio rechazó la transmisión. Comprueba el canal, la batería y la configuración.';

  @override
  String get k10TxUncertain =>
      'La radio no confirmó este envío. Consulta el ACK del destinatario para saber si recibió el mensaje.';

  @override
  String get k10TxCancelled => 'Transmisión cancelada.';

  @override
  String get pkwdwplBindTitle => 'Vinculación y estado';

  @override
  String get pkwdwplBindSubtitle =>
      'Elige el puerto serie o Bluetooth que emite sentencias de puntos de ruta (\$PKWDWPL / \$GPWPL)';

  @override
  String get pkwdwplRxOnly => 'Solo recepción';

  @override
  String get pkwdwplReadOnly =>
      'Solo recepción · este equipo no transmite nada';

  @override
  String get deviceConflictTitle =>
      'Dos enlaces están vinculados al mismo dispositivo';

  @override
  String get deviceConflictDesc =>
      'Cuando TNC y Puntos de ruta apuntan al mismo dispositivo, los datos recibidos se reparten entre ambos — el síntoma es «transmite bien pero no recibe». Asigne otro dispositivo a uno de ellos. TNC tiene prioridad: Puntos de ruta se negará a conectar.';

  @override
  String get deviceInUseByTnc =>
      'En uso por TNC — no se puede vincular de nuevo';

  @override
  String get deviceInUseByPkwdwpl =>
      'En uso por Puntos de ruta — no se puede vincular de nuevo';

  @override
  String rxOnlyBanner(String arg) {
    return '$arg conectado · solo recepción (la fuente de transmisión está desconectada)';
  }

  @override
  String get pkwdwplTip =>
      'Configura el formato de salida del puerto PC / GPS del equipo como \"\$PKWDWPL\" (Kenwood) o \"\$GPWPL\" (Yaesu, normalmente 4800 8N1). Este enlace es de solo lectura y no transmite nada.';

  @override
  String get pkwdwplStrictChecksum =>
      'Suma de comprobación estricta (descarta si no coincide)';

  @override
  String get pkwdwplStrictChecksumTip =>
      'Desactivado por defecto: una discrepancia se marca y se registra en lugar de descartarse, porque en un cable local suele significar que el formato del firmware difiere del manual. Descartar todo dejaría la pantalla vacía y dificultaría mucho el diagnóstico.';

  @override
  String get pkwdwplErrReadOnly =>
      'el enlace de solo recepción no puede transmitir';

  @override
  String get pkwdwplStatTitle => 'Recepción de puntos de ruta';

  @override
  String pkwdwplStats(String rx) {
    return '$rx puntos de ruta recibidos';
  }

  @override
  String get pkwdwplStatRejected => 'Sentencias descartadas o inválidas';

  @override
  String get pkwdwplStatMismatch => 'Discrepancias de suma';

  @override
  String get pkwdwplStatIgnored => 'Otras sentencias NMEA (ignoradas)';

  @override
  String get pkwdwplLogEmpty => 'Aún no hay registro de Puntos de ruta';

  @override
  String get tncBindTitle => 'TNC Bluetooth';

  @override
  String get tncBindSubtitle => 'Empareja y conecta el TNC de tu radio';

  @override
  String get tncFraming => 'Tramado del enlace';

  @override
  String get tncFramingKiss => 'KISS estándar';

  @override
  String get tncFramingAx25 => 'AX.25 HDLC sin procesar';

  @override
  String get tncFramingUvK10 => 'Quansheng K10 Pro (lectura BLE)';

  @override
  String get tncFramingUvK10Tip =>
      'El Quansheng UV-K10 Pro envía tramas BLE propias AB CD … DC BA, no KISS; este modo solo lee datos APRS y no transmite. Al vincular un dispositivo cuyo nombre contiene K10 se cambia automáticamente.';

  @override
  String get tncFramingTip =>
      'Elige AX.25 si tu radio emite tramas 0x7E sin procesar (p. ej. Yaesu DATA/PACKET); no se envían parámetros KISS.';

  @override
  String get tncFramingRawHint =>
      'Tramado sin procesar: la temporización de TX la controla la radio; los parámetros KISS y RETURN están desactivados.';

  @override
  String get tncFramingChanged => 'Tramado cambiado; reconecta para aplicarlo';

  @override
  String get tncInitRawTip =>
      'El tramado sin procesar normalmente no necesita cadena de inicialización; rellénala solo si la radio debe entrar primero en modo DATA/PACKET.';

  @override
  String get tncBoundDevice => 'Dispositivo emparejado';

  @override
  String get tncNotBound => 'Sin dispositivo emparejado';

  @override
  String get tncScanPaired =>
      'Buscar dispositivos (Bluetooth emparejado + serie USB)';

  @override
  String get tncNoPaired =>
      'No se encontraron dispositivos: empareja el TNC en los ajustes de Bluetooth, o conecta el cable serie USB (OTG)';

  @override
  String get tncUnbind => 'Desemparejar';

  @override
  String get tncConnectAction => 'Conectar TNC';

  @override
  String get tncRestart => 'Reiniciar enlace';

  @override
  String get tncSupportedNo => 'Este sistema aún no admite enlaces TNC';

  @override
  String get tncNeedPermission =>
      'Se necesita permiso de Bluetooth para buscar dispositivos Bluetooth; ignóralo si solo usas serie USB: el sistema lo pide aparte al conectar el cable';

  @override
  String get tncOpenFailedHint =>
      'No se pudo abrir el dispositivo: los puertos COM de Windows son exclusivos; comprueba que ninguna otra app lo use';

  @override
  String tncStats(String rx, String tx) {
    return '$rx tramas recibidas · $tx enviadas';
  }

  @override
  String get tncLog => 'Registro del enlace';

  @override
  String get tncLogEmpty => 'Todavía no hay registros';

  @override
  String get kissParamsTitle => 'Parámetros KISS';

  @override
  String get kissParamsSubtitle =>
      'Ajustes de capa de enlace enviados directamente al TNC';

  @override
  String get kissTxDelay => 'Retardo de TX (ms)';

  @override
  String get kissTxDelayTip =>
      'KISS TXDELAY en unidades de 10 ms: tiempo para que el PTT se establezca';

  @override
  String get kissTxTail => 'Cola de TX (ms)';

  @override
  String get kissTxTailTip =>
      'KISS TXTAIL en unidades de 10 ms: algunas radios necesitan la cola para oírse completas';

  @override
  String get kissPersistence => 'Persistencia';

  @override
  String get kissPersistenceTip =>
      'KISS PERSISTENCE, 0-255: cuanto menor, más cede y menos colisiones en un canal compartido';

  @override
  String get kissSlotTime => 'Tiempo de ranura (ms)';

  @override
  String get kissSlotTimeTip =>
      'KISS SLOTTIME en unidades de 10 ms: junto con la persistencia regula el acceso al canal';

  @override
  String get kissFullDuplex => 'Dúplex completo';

  @override
  String get kissFullDuplexTip =>
      'KISS FULLDUPLEX: déjalo desactivado en radios normales (TX/RX simultáneos interfieren)';

  @override
  String get kissChannel => 'Canal / puerto KISS';

  @override
  String get kissChannelTip =>
      'Solo los TNC multicanal tienen varios puertos; deja 0 en radios de un canal';

  @override
  String get kissMaxFrame => 'Tamaño máximo de trama (bytes)';

  @override
  String get kissMaxFrameTip =>
      'Los paquetes más largos no se envían (a 1200 baudios una trama AX.25 ronda 330 bytes)';

  @override
  String get kissHardwareCmd => 'Comando del fabricante';

  @override
  String get kissHardwareVal => 'Valor';

  @override
  String get kissHardwareTip =>
      'KISS SETHARDWARE (0x06), específico del fabricante; -1 significa no enviar';

  @override
  String get kissApplyParams => 'Enviar parámetros';

  @override
  String get kissParamsSent => 'Parámetros KISS enviados';

  @override
  String get kissBackToCommand => 'Volver al modo de comandos del TNC';

  @override
  String get kissBackToCommandTip =>
      'Envía RETURN (0x0F). La mayoría de los TNC KISS dejan de reenviar hasta reiniciar el enlace';

  @override
  String get rfToCall => 'ToCall (destino)';

  @override
  String get rfToCallTip =>
      'Indicativo de destino en la cabecera de radio/hardware externo. Por defecto APALOC; usa el que espere el TNC/radio, p. ej. APRS o APDW15. APRS-IS sigue usando APALOC,TCPIP*.';

  @override
  String get kissRfPath => 'Ruta de digipeadores RF';

  @override
  String get kissRfPathTip =>
      'Digipeadores usados en el aire, p. ej. WIDE1-1,WIDE2-1; déjalo vacío para ninguno';

  @override
  String get kissRfBeacon => 'Permitir balizas por RF';

  @override
  String get kissRfBeaconTip =>
      'Solo entonces se transmitirán posiciones por radio. Transmitir requiere tu licencia e indicativo';

  @override
  String get kissAutoAck => 'Confirmar automáticamente';

  @override
  String get kissAutoAckTip =>
      'Si se desactiva, los mensajes entrantes no se confirman: el canal queda más libre';

  @override
  String get kissAutoReconnect => 'Reconectar automáticamente';

  @override
  String get kissNeedConnected => 'Conecta primero el TNC';

  @override
  String get tncSwitchOn => 'Activado';

  @override
  String get tncSwitchOff => 'Desactivado';

  @override
  String get connTncSourceHint =>
      'El modo TNC no usa servidor ni filtros, así que esos ajustes están desactivados';

  @override
  String get connectTncBar => 'Toca Conectar para abrir el enlace TNC';

  @override
  String connectingToTnc(String name) {
    return 'Conectando TNC · $name';
  }

  @override
  String get tncMsgTitle => 'Modo radio (TNC)';

  @override
  String get tncMsgDesc =>
      'El canal de radio es compartido, por lo que la mensajería está limitada';

  @override
  String get tncGroupDisabled =>
      'Las difusiones de grupo no están disponibles en modo radio';

  @override
  String tncMsgLimitHint(String n) {
    return '$n caracteres por mensaje (norma APRS)';
  }

  @override
  String get tncMsgTooLong =>
      'Supera el límite de longitud de mensaje en modo radio';

  @override
  String get licenseSection => 'Licencia';

  @override
  String get licenseName => 'GNU GPL v3';

  @override
  String get licenseStatement =>
      'Este software se publica bajo la licencia GNU GPL v3. Puedes ejecutarlo, estudiarlo, modificarlo y redistribuirlo conforme a los términos de la licencia; las versiones modificadas y redistribuidas deben cumplir las obligaciones aplicables de la GPL v3. Este software se ofrece sin garantía alguna.';

  @override
  String get licenseText => 'Ver licencia';

  @override
  String get oobeAgreeTitle => 'Acuerdo de usuario y licencia';

  @override
  String get oobeAgreeBody =>
      '¡Te damos la bienvenida a APRSlocus! Antes de usar la app, lee y acepta los términos siguientes. Ten en cuenta que los datos APRS son públicos: una vez enviados, pueden ser recibidos, almacenados y reenviados por la red APRS mundial.';

  @override
  String get oobeAgreeCheck =>
      'He leído y acepto el Acuerdo de usuario y la licencia GPL-3.0';

  @override
  String get oobeAgreeNeed => 'Lee y marca primero el Acuerdo de usuario';

  @override
  String get oobeDeclineExit => 'Rechazar y salir';

  @override
  String get userAgreement => 'Acuerdo de usuario';

  @override
  String get beaconWarnTitle => 'Intervalo de baliza demasiado corto';

  @override
  String get beaconWarnBody =>
      'APRS-IS recomienda un intervalo de baliza mínimo de 60 segundos para estaciones móviles. Enviar más rápido puede considerarse un abuso y provocar la desconexión. ¿Mantener este intervalo?';

  @override
  String get beaconWarnKeep => 'Mantener igualmente';

  @override
  String get beaconWarnFix => 'Poner 60 s';

  @override
  String get features => 'Funciones';

  @override
  String get openSource => 'Agradecimientos de código abierto';

  @override
  String get feedback => 'Comentarios';

  @override
  String get feedbackEntryDesc => 'Abrir un issue';

  @override
  String get openLinkFailed => 'No se pudo abrir el enlace';

  @override
  String get officialWebsite => 'Sitio web oficial';

  @override
  String get projectRepo => 'Repositorio';

  @override
  String get testMembers => 'Colaboradores de prueba';

  @override
  String get aiSupport => 'Apoyo de cómputo con IA';

  @override
  String get copyAppInfo => 'Copiar información de la app';

  @override
  String get appInfoCopied => 'Información de la app copiada';

  @override
  String get shareApp => 'Compartir APRSlocus';

  @override
  String get shareToSystem => 'Compartir en el sistema';

  @override
  String get shareToSystemDesc => 'WeChat, QQ, SMS, etc.';

  @override
  String get copyShareText => 'Copiar texto para compartir';

  @override
  String get openDownload => 'Abrir página de descarga';

  @override
  String get shareTextCopied =>
      'Texto copiado; pégalo para enviarlo a tus amigos';

  @override
  String get shareText =>
      'APRSlocus — Seguimiento y mapas APRS para radioaficionados 📡\nSeguimiento de estaciones en tiempo real, mensajería y balizas. Disponible en Android y Windows.\nWeb: https://aprslocus.theez.top/\nDescarga: https://github.com/dariondong/APRSLocus/releases';

  @override
  String get enterCallsign => 'Introduce tu indicativo';

  @override
  String get enterValidCall => 'Introduce un indicativo válido';

  @override
  String get stationSettings2 => 'Ajustes de estación';

  @override
  String get beaconSettings => 'Balizamiento';

  @override
  String get displaySettings2 => 'Ajustes de pantalla';

  @override
  String get chatSettings2 => 'Ajustes del chat';

  @override
  String get dataSettings2 => 'Ajustes de datos';

  @override
  String get advancedSettings2 => 'Ajustes avanzados';

  @override
  String get connectionSettings2 => 'Servidores';

  @override
  String get myCallsign => 'Mi indicativo';

  @override
  String get beaconEnabled => 'Reporte automático';

  @override
  String get smartBeacon => 'SmartBeacon (por velocidad)';

  @override
  String get packetConsole => 'Consola de paquetes';

  @override
  String get rawMode => 'Modo sin procesar';

  @override
  String get parsedMode => 'Modo analizado';

  @override
  String get position => 'Posición';

  @override
  String get statusType => 'Estado';

  @override
  String get objectType => 'Objeto';

  @override
  String packetStats(Object ppm, Object rx, Object tx) {
    return 'RX $rx · TX $tx · $ppm/min';
  }

  @override
  String get searchPacket => 'Buscar indicativo, destino o bruto…';

  @override
  String get noMatchingPackets => 'No hay paquetes coincidentes';

  @override
  String get inject => 'Inyectar';

  @override
  String get manualInject => 'Inyectar paquete APRS sin procesar';

  @override
  String get injected => 'Paquete inyectado';

  @override
  String get clearedPackets => 'Paquetes borrados';

  @override
  String get clearPackets => 'Borrar paquetes';

  @override
  String noPositionInfo(Object call) {
    return '$call no tiene información de posición (el paquete no incluye posición)';
  }

  @override
  String get copiedPacket => 'Paquete copiado';

  @override
  String get mapPickMode => 'Modo de selección en el mapa';

  @override
  String get mapPickDesc => 'Toca el mapa para fijar tu posición';

  @override
  String foundStations(Object count, Object q) {
    return '$count estaciones coinciden con «$q»';
  }

  @override
  String get tapMapHint =>
      'Toca el mapa para ver estaciones · pellizca para ampliar';

  @override
  String myLocationPanel(Object call) {
    return 'Mi ubicación · $call';
  }

  @override
  String get speedLabel => 'Velocidad';

  @override
  String get courseLabel => 'Rumbo';

  @override
  String get telemetryTitle => 'Cambios de velocidad / altitud';

  @override
  String get range10m => '10 min';

  @override
  String get range30m => '30 min';

  @override
  String get range1h => '1 h';

  @override
  String get range3h => '3 h';

  @override
  String get rangeAll => 'Todo';

  @override
  String get beaconIntervalLabel => 'Intervalo';

  @override
  String get beaconsSentLabel => 'Enviadas';

  @override
  String get nextBeaconLabel => 'Próxima';

  @override
  String positionBeacon(Object grid) {
    return 'Baliza de posición · Cuadrícula $grid';
  }

  @override
  String get manualBeacon => 'Balizar ahora';

  @override
  String get mapPickNow => 'Elegir en el mapa';

  @override
  String pickedCoord(Object grid, Object lat, Object lng) {
    return 'Posición fijada · $lat, $lng · Cuadrícula $grid';
  }

  @override
  String onlineCount(Object count) {
    return '$count en línea';
  }

  @override
  String movingCount(Object count) {
    return '$count en movimiento';
  }

  @override
  String stationCount(Object count) {
    return '$count estaciones';
  }

  @override
  String get locateMe => 'Localizar';

  @override
  String get layerFilter => 'Capas';

  @override
  String get showAll => 'Mostrar todo';

  @override
  String get otherType => 'Otros';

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
  String get noStationInView =>
      'No hay estaciones aquí · toca para mostrar todas';

  @override
  String get noStationHelp => 'No hay estaciones aquí · toca para ver la ayuda';

  @override
  String get mapHelpTitle => 'Ayuda del mapa';

  @override
  String get mapHelpIntro =>
      'No hay estaciones en la vista actual. Posibles motivos: sin conexión a APRS-IS, rango de recepción pequeño o ninguna estación activa cerca.';

  @override
  String get mapHelpMove =>
      'Mover / ampliar: arrastra para desplazar, pellizca o usa la rueda para ampliar';

  @override
  String get mapHelpStation =>
      'Estaciones: toca un marcador para seleccionarlo y centrarlo, doble toque para ver detalles';

  @override
  String get mapHelpLayer =>
      'Capas y estilo: los botones de arriba a la derecha filtran tipos de estación y cambian el mapa base';

  @override
  String get mapHelpLocate =>
      'Localizar: toca «Localizarme» (abajo a la derecha) para volver a tu posición';

  @override
  String get mapHelpSearch =>
      'Buscar: escribe un indicativo en el cuadro de búsqueda superior para ir a él';

  @override
  String get allChangelog => 'Todos los cambios';

  @override
  String get tapToView => 'Toca dos veces la baliza para más';

  @override
  String get beaconNow => 'Balizar ahora';

  @override
  String get meLabel => 'Yo';

  @override
  String get mapZoomIn => 'Ampliar';

  @override
  String get mapZoomOut => 'Reducir';

  @override
  String get mapHome => 'Recentrar';

  @override
  String get mapLocate => 'Localizar';

  @override
  String get mapLayers => 'Capas';

  @override
  String get featureLiveMap => 'Mapa en línea';

  @override
  String get featureLiveMapDesc =>
      'Coordenadas GCJ-02 con desplazamiento y zoom fluidos';

  @override
  String get featureGps => 'Posicionamiento GPS';

  @override
  String get featureGpsDesc =>
      'Ubicación nativa de Android, sin servicios de Google';

  @override
  String get featureBeacon => 'Balizamiento';

  @override
  String get featureBeaconDesc =>
      'Contenido, frecuencia y símbolo personalizados con formato estándar APRS';

  @override
  String get featureMsg => 'Mensajes';

  @override
  String get featureMsgDesc =>
      'Vistas de flujo y de conversación, con texto Unicode y respuesta automática';

  @override
  String get featureAutoConnect => 'Conexión automática';

  @override
  String get featureAutoConnectDesc =>
      'Se conecta automáticamente a un servidor público y permanece en línea en segundo plano';

  @override
  String get featureLayerFilter => 'Filtro de capas';

  @override
  String get featureLayerFilterDesc =>
      'Filtrar: móvil, fijo, digipeater, meteorología, FMO';

  @override
  String get featureFmo => 'Estaciones FMO';

  @override
  String get featureFmoDesc =>
      'Detecta automáticamente datos FMO y muestra información estructurada';

  @override
  String get osFlutter => 'Flutter';

  @override
  String get osFlutterDesc => 'Marco de interfaz multiplataforma de Google';

  @override
  String get osAmap => 'AMap';

  @override
  String get osAmapDesc => 'Servicio de teselas de mapa';

  @override
  String get osAprs => 'APRS-IS';

  @override
  String get osAprsDesc => 'Red mundial de datos APRS';

  @override
  String get osHam => 'Radioaficionados';

  @override
  String get osHamDesc =>
      'Aportaciones de toda la comunidad APRS de radioaficionados';

  @override
  String get authorName => 'Darion';

  @override
  String get authorCall => 'Indicativo';

  @override
  String get website => 'Sitio web';

  @override
  String get sponsorAuthor => 'Autor BG7LZQ';

  @override
  String get sponsorAuthorItems =>
      'Desarrolla y mantiene este proyecto en su tiempo libre';

  @override
  String get sponsorGroup => 'STUDENT HAMS';

  @override
  String get sponsorGroupItems => 'Gracias al grupo por su apoyo económico';

  @override
  String get sponsorBgp => 'BG7PGW';

  @override
  String get sponsorBgpItems => 'Gracias por patrocinar un Mixue 🧋';

  @override
  String get sponsorEvery => 'Todos los que apoyan';

  @override
  String get sponsorEveryItems =>
      'Cada aportación ayuda a que el proyecto siga adelante';

  @override
  String get donateWechat => 'Donación por WeChat';

  @override
  String get donateWechatDesc =>
      'Mantén pulsado para guardar el código QR · toca para ampliarlo';

  @override
  String get donateAlipay => 'Donación por Alipay';

  @override
  String get donateAlipayDesc =>
      'Contacta con el autor para obtener el código QR de donación';

  @override
  String get nonprofitNote =>
      'Este es un proyecto sin ánimo de lucro para aprender e intercambiar\nLas donaciones solo cubren los costes de servidor y desarrollo';

  @override
  String get myStation => 'Mi estación';

  @override
  String get callSsid => 'Indicativo · SSID';

  @override
  String get ssid => 'SSID';

  @override
  String get ssidDesc =>
      'El SSID es un sufijo del indicativo que identifica el equipo; p. ej., -9 en BG7ABC-9';

  @override
  String get callComment => 'Comentario de estación';

  @override
  String get callCommentHint =>
      'Comentario que se envía con las balizas de posición';

  @override
  String get callSymbol => 'Símbolo de estación';

  @override
  String get callSymbolDesc =>
      'El símbolo se envía con las balizas de posición';

  @override
  String get autoReply => 'Respuesta automática';

  @override
  String get sendBeacon => 'Enviar baliza';

  @override
  String get mapTypeDesc =>
      '«Mapa 2.0 (vectorial)» se dibuja en el dispositivo: menos datos y zoom nítido; las fuentes ráster usan teselas en línea, así que la calidad depende de la red.';

  @override
  String get offlineLoading => 'Cargando…';

  @override
  String get offlineMap => 'Mapas sin conexión';

  @override
  String get offlineMapDesc =>
      'Descargue teselas de mapa con antelación para ver el mapa sin red';

  @override
  String get offlineMapFooter =>
      'Las teselas solo se guardan en este dispositivo; cada fuente tiene su propia caché';

  @override
  String get offlineRegions => 'Zonas sin conexión';

  @override
  String get offlineRegionsDesc =>
      'Las zonas descargadas se pueden ver en el mapa sin conexión';

  @override
  String get offlineNew => 'Zona nueva';

  @override
  String get offlineNoRegions => 'Aún no hay zonas sin conexión';

  @override
  String get offlineNoRegionsHint =>
      'Toque \"Zona nueva\" para descargar los lugares que frecuenta';

  @override
  String get offlineCacheUsage => 'Caché de teselas';

  @override
  String get offlineCacheUsageDesc =>
      'Se almacena al navegar; también puede descargar zonas manualmente';

  @override
  String get offlineClearCache => 'Borrar toda la caché de teselas';

  @override
  String get offlineClearCacheConfirm =>
      '¿Borrar todas las teselas descargadas?';

  @override
  String get offlineClearCacheConfirmBody =>
      'Se eliminarán las teselas descargadas; las zonas se conservan y habrá que descargarlas de nuevo.';

  @override
  String get offlineAreaHint => 'La vista actual es la zona que se descargará';

  @override
  String get offlineSource => 'Fuente del mapa';

  @override
  String get offlineName => 'Nombre';

  @override
  String get offlineNameHint => 'p. ej. Cerca de casa';

  @override
  String get offlineStartDownload => 'Empezar descarga';

  @override
  String get offlineStatusPending => 'En espera';

  @override
  String get offlineStatusRunning => 'Descargando';

  @override
  String get offlineStatusPaused => 'En pausa';

  @override
  String get offlineStatusDone => 'Completado';

  @override
  String get offlineStatusCanceled => 'Cancelado';

  @override
  String get offlineStatusFailed => 'Falló';

  @override
  String get offlinePause => 'Pausar';

  @override
  String get offlineResume => 'Reanudar';

  @override
  String get offlineCancelDownload => 'Cancelar';

  @override
  String get offlineDeleteKeepTiles =>
      'Eliminar solo el registro (conservar teselas)';

  @override
  String get offlineDeleteWithTiles => 'Eliminar el registro y sus teselas';

  @override
  String get offlineDownloadBusy =>
      'Hay otra descarga en curso: espere o cancélela';

  @override
  String get offlineCacheSwitch => 'Guardar teselas en caché';

  @override
  String get offlineCacheSwitchDesc =>
      'Guarda las teselas al navegar para verlas luego sin conexión';

  @override
  String get offlineOnlySwitch => 'Solo teselas sin conexión';

  @override
  String get offlineOnlySwitchDesc =>
      'No carga teselas de la red: solo las descargadas o en caché (ahorra datos)';

  @override
  String get offlineCacheDisabled =>
      'La caché de teselas no está disponible en esta plataforma';

  @override
  String get offlineSwitchFirst =>
      'Active primero \"Guardar teselas en caché\"';

  @override
  String get offlineOnlyWarn =>
      '\"Solo teselas sin conexión\" está activo: puede que falten partes del mapa';

  @override
  String offlineTilesDownloaded(String n) {
    return '$n teselas descargadas';
  }

  @override
  String offlineZoomLevels(String min, String max) {
    return 'zoom $min–$max';
  }

  @override
  String offlineEstimate(String tiles, String size) {
    return 'unas $tiles teselas · unos $size';
  }

  @override
  String offlineTooManyTiles(String tiles) {
    return 'Zona demasiado grande (unas $tiles teselas): reduzca el área o el zoom máximo';
  }

  @override
  String offlineDeleteRegionConfirm(String name) {
    return '¿Eliminar la zona sin conexión \"$name\"?';
  }

  @override
  String offlineDeleteTileCount(String n) {
    return 'Se eliminarán unas $n teselas';
  }

  @override
  String offlineDeletingTiles(String done, String total) {
    return 'Eliminando $done/$total';
  }

  @override
  String offlineFailedCount(String n) {
    return '$n fallidas';
  }

  @override
  String offlineTileProgress(String done, String total) {
    return '$done/$total teselas';
  }

  @override
  String get msgHistory => 'Historial de mensajes';

  @override
  String get statistics => 'Estadísticas';

  @override
  String get clearData => 'Borrar datos';

  @override
  String get favorites => 'Favoritos / Manuales';

  @override
  String get favoriteStations => 'Estaciones favoritas';

  @override
  String get manualStations => 'Estaciones manuales';

  @override
  String get wgs84 => 'WGS-84';

  @override
  String get gcj02 => 'GCJ-02';

  @override
  String get onlyWgs84 => 'Solo WGS-84';

  @override
  String get contactList => 'Contactos';

  @override
  String get contactDesc => 'Reglas de filtrado de mensajes y contactos';

  @override
  String get dataClearDesc =>
      'Borra mensajes, paquetes, estaciones y otros datos locales';

  @override
  String get advancedDesc => 'Laboratorio y herramientas de desarrollo';

  @override
  String get labDesc =>
      'Las funciones de laboratorio están en pruebas y pueden afectar al uso. La orientación vertical está bloqueada por defecto; actívalo para permitir la horizontal.';

  @override
  String get systemLog => 'Registro del sistema';

  @override
  String get devDesc => 'Herramientas de depuración';

  @override
  String get simData =>
      'Activar datos de demostración (estaciones/paquetes de ejemplo)';

  @override
  String get rxTx => 'RX / TX';

  @override
  String get stationCount2 => 'Número de estaciones';

  @override
  String get appInfo => 'Información de la app';

  @override
  String get clearMessages => 'Borrar todo el historial de chat';

  @override
  String get clearPackets2 => 'Borrar paquetes';

  @override
  String get clearStations => 'Borrar lista de estaciones';

  @override
  String get stationListDesc =>
      'Estaciones recibidas y sus recorridos, guardados en este dispositivo';

  @override
  String clearStationsConfirm(String n) {
    return '¿Borrar todas las estaciones? $n en total. No se puede deshacer (mensajes, registros y paquetes no se ven afectados).';
  }

  @override
  String get stationsCleared => 'Lista de estaciones borrada';

  @override
  String get clearCache => 'Borrar caché';

  @override
  String get resetAll => 'Restablecer toda la configuración';

  @override
  String get resetAllDesc => 'Restablecer valores de fábrica';

  @override
  String get dataPersistence => 'Persistencia de estaciones';

  @override
  String get autoSaveStations =>
      'Guardar automáticamente los datos de estaciones';

  @override
  String get gridFormat => 'Formato de cuadrícula';

  @override
  String get coordsFormat => 'Formato de coordenadas';

  @override
  String get appVersion => 'Versión';

  @override
  String get appVersionDesc => 'Versión actual de la app';

  @override
  String get stationDetail => 'Detalle de estación';

  @override
  String get backToTop => 'Volver arriba';

  @override
  String get installApk => 'Instalar APRSlocus';

  @override
  String get install => 'Instalar';

  @override
  String get cancelInstall => 'Cancelar';

  @override
  String get openFolder => 'Abrir carpeta';

  @override
  String get browse => 'Examinar';

  @override
  String get downloadUpdate => 'Descargar actualización';

  @override
  String get downloadNow => 'Descargar ahora';

  @override
  String get downloading => 'Descargando';

  @override
  String downloadProgress(Object p) {
    return 'Descargando $p%';
  }

  @override
  String get downloadComplete => 'Descarga completada';

  @override
  String get downloadFailed => 'Error de descarga';

  @override
  String get installNow => 'Instalar ahora';

  @override
  String get installComplete => 'Instalación completada';

  @override
  String get openInstallDir => 'Abrir carpeta de instalación';

  @override
  String get deletePackage => 'Eliminar paquete';

  @override
  String deletePackageConfirm(Object file) {
    return '¿Eliminar el paquete $file?';
  }

  @override
  String get deleteAllPackages => 'Eliminar todos los paquetes';

  @override
  String deleteAllPackagesWithCount(Object count) {
    return 'Eliminar todos los paquetes ($count)';
  }

  @override
  String deleteAllPackagesConfirm(Object count, Object size) {
    return 'Se eliminarán $count paquetes descargados ($size). ¿Continuar?';
  }

  @override
  String get historyVersions => 'Historial';

  @override
  String get current => 'Actual';

  @override
  String get newVersion => 'Nueva versión';

  @override
  String get latestVersion => 'Ya tienes la última versión';

  @override
  String get currentVersion => 'Versión actual de APRSlocus';

  @override
  String get checking => 'Buscando actualizaciones…';

  @override
  String get checkingGitCode => 'Comprobando el repositorio de GitCode';

  @override
  String get updateFailed => 'Error al buscar actualizaciones';

  @override
  String get noUpdateFound => 'Ya tienes la última versión';

  @override
  String get newVersionFound => 'Nueva versión disponible';

  @override
  String get downloadAgain => 'Volver a descargar el paquete';

  @override
  String get openDownloads => 'Abrir carpeta de descargas';

  @override
  String get releaseNotes => 'Notas de la versión';

  @override
  String currentVsRepo(Object local, Object remote) {
    return 'Instalada v$local · Última en el repositorio v$remote';
  }

  @override
  String installSize(Object os, Object size) {
    return 'Tamaño del paquete $os: $size';
  }

  @override
  String get alreadyDownloaded => 'Paquete descargado';

  @override
  String get downloadReady => 'Descargar paquete de instalación';

  @override
  String get appInstallDir => 'Carpeta de instalación';

  @override
  String get runInstaller => 'Ejecutar instalador';

  @override
  String get downloadUpdateTip => 'Descargar la actualización y abrirla';

  @override
  String get openDownloadFolder => 'Abrir carpeta de descargas';

  @override
  String groupBubble(String name) {
    return 'Grupo · $name';
  }

  @override
  String get groupInviteTitle => 'Invitación a chat grupal';

  @override
  String groupInviteFrom(String from) {
    return '$from te ha invitado a un chat grupal';
  }

  @override
  String groupNameValue(String name) {
    return 'Grupo: $name';
  }

  @override
  String groupCallsignValue(String call) {
    return 'Indicativo del grupo: $call';
  }

  @override
  String groupInviteAccepted(String name) {
    return 'Te has unido a $name';
  }

  @override
  String get accept => 'Aceptar';

  @override
  String groupInviteRejected(String name) {
    return 'Has rechazado la invitación a $name';
  }

  @override
  String get reject => 'Rechazar';

  @override
  String get appTagline => 'Seguimiento APRS';

  @override
  String gridValue(String grid) {
    return 'Cuadrícula $grid';
  }

  @override
  String packetsPerMinute(int count) {
    return '$count/min';
  }

  @override
  String get demo => 'Demo';

  @override
  String nextBeaconIn(String time) {
    return 'Próxima baliza $time';
  }

  @override
  String beaconCount(int count) {
    return '$count balizas';
  }

  @override
  String beaconSentAprsIs(String grid) {
    return 'Baliza de posición enviada · Cuadrícula $grid · Enviada a APRS-IS';
  }

  @override
  String beaconSentDemo(String grid) {
    return 'Baliza de posición enviada · Cuadrícula $grid · Demo';
  }

  @override
  String get getLocation => 'Obtener ubicación';

  @override
  String get disconnect => 'Desconectar';

  @override
  String get connectAprsIs => 'Conectar APRS-IS';

  @override
  String get packetsReceived => 'RX';

  @override
  String get passcodeUnverified => 'Acceso sin verificar';

  @override
  String get passcodeWarning =>
      'Es posible que el passcode o la contraseña de la cuenta sean incorrectos; los mensajes podrían no funcionar';

  @override
  String get goSettings => 'Ajustes';

  @override
  String get connectingServer => 'Conectando al servidor…';

  @override
  String get notConnectedAprsServer => 'Sin conexión al servidor APRS-IS';

  @override
  String connectingToServer(String server, int port) {
    return 'Conectando a $server:$port…';
  }

  @override
  String get connectNearbyDesc =>
      'Conéctate para recibir posiciones y mensajes de estaciones cercanas';

  @override
  String get connectAction => 'Conectar';

  @override
  String get backgroundRunTip =>
      'Ejecución en segundo plano: para mantener el balizamiento activo, permite que APRSlocus se ejecute en segundo plano, desactiva la optimización de batería y permite el inicio automático.';

  @override
  String get connectedAprsIs => 'Conectado a APRS-IS';

  @override
  String get reselectPoint => 'Elegir de nuevo';

  @override
  String get disableClustering => 'Desactivar agrupación';

  @override
  String get enableClustering => 'Activar agrupación';

  @override
  String get heatmap => 'Mapa de calor de estaciones';

  @override
  String get heatmapHint =>
      'Mostrar un mapa de calor de densidad de estaciones al alejar';

  @override
  String get groupTracking => 'Seguimiento por grupos';

  @override
  String get groupTrackingHint =>
      'Agrupa los indicativos que te interesan y síguelos en un mapa grande (caravana / amigos). Compatible con horizontal.';

  @override
  String get newTrackGroup => 'Nuevo grupo de seguimiento';

  @override
  String get trackGroupNameHint => 'Nombre, p. ej. Ruta de fin de semana';

  @override
  String get editTrackGroup => 'Editar grupo de seguimiento';

  @override
  String get deleteTrackGroup => 'Eliminar grupo de seguimiento';

  @override
  String deleteTrackGroupConfirm(Object name) {
    return '¿Eliminar el grupo de seguimiento «$name»?';
  }

  @override
  String get pickTrackMembers =>
      'Elegir miembros (marca los indicativos que quieras seguir)';

  @override
  String get saveAndTrack => 'Guardar y seguir';

  @override
  String get trackGroupsEmptyHint =>
      'Aún no hay grupos de seguimiento. Toca «Nuevo grupo de seguimiento» para crear uno.';

  @override
  String trackMemberSub(Object seen, Object type) {
    return '$type · $seen';
  }

  @override
  String get trackGroupEmpty =>
      'Los miembros aún no tienen datos de posición (no recibidos o sin baliza).';

  @override
  String get trackActive => 'Activo';

  @override
  String get trackWaitingPos => 'Esperando posición…';

  @override
  String get offlineShort => 'Sin conexión';

  @override
  String get stoppedShort => 'Detenido';

  @override
  String trackHeader(Object fixed, Object online, Object total) {
    return '$total miembros · $online en línea · $fixed fijos';
  }

  @override
  String get groupChatShort => 'Chat';

  @override
  String groupChatTitle(Object name) {
    return 'Grupo · $name';
  }

  @override
  String chatWithTitle(Object call) {
    return 'Chat con $call';
  }

  @override
  String get chatToGroupHint => 'Envía un mensaje al grupo…';

  @override
  String chatToHint(Object call) {
    return 'Envía un mensaje a $call…';
  }

  @override
  String get noMessagesHint => 'Aún no hay mensajes; ¡saluda!';

  @override
  String trackModeFollow(Object call) {
    return 'Siguiendo a $call';
  }

  @override
  String get trackModeMe => 'Siguiéndome';

  @override
  String get trackModeFitAll => 'Vista completa';

  @override
  String get fitAll => 'Ver todo';

  @override
  String get noStationsYet =>
      'Aún no hay datos de estaciones. Conéctate a APRS-IS para elegir miembros.';

  @override
  String get noPackets => 'Aún no hay paquetes';

  @override
  String secondsAgo(int count) {
    return 'hace ${count}s';
  }

  @override
  String minutesAgo(int count) {
    return 'hace $count min';
  }

  @override
  String hoursAgo(int count) {
    return 'hace $count h';
  }

  @override
  String daysAgo(int count) {
    return 'hace $count d';
  }

  @override
  String copiedCoordsValue(String coords) {
    return 'Coordenadas copiadas: $coords';
  }

  @override
  String copiedGridValue(String grid) {
    return 'Cuadrícula copiada: $grid';
  }

  @override
  String distanceBearing(String distance, String bearing) {
    return 'A $distance km · Azimut $bearing°';
  }

  @override
  String weatherDataValue(String data) {
    return 'Meteorología · $data';
  }

  @override
  String get symbolLabel => 'Símbolo';

  @override
  String get digipeaterTapHint =>
      'Toca un digipeater para abrir los detalles de su estación';

  @override
  String get copiedFmoInfo => 'Información FMO copiada';

  @override
  String get copiedAprslocusInfo => 'Información de APRSlocus copiada';

  @override
  String trackPoints(int count) {
    return 'Rastro ($count puntos)';
  }

  @override
  String sendMessageTo(String call) {
    return 'Envía un mensaje a $call…';
  }

  @override
  String get navigationUnavailable =>
      'No hay ninguna app de mapas instalada y no se pudo abrir otra';

  @override
  String stationNoData(String call) {
    return 'Aún no se han recibido datos de $call';
  }

  @override
  String get software => 'Software';

  @override
  String get close => 'Cerrar';

  @override
  String get nameLabel => 'Nombre';

  @override
  String get viewSponsorDetails => 'Ver detalles del autor y patrocinadores →';

  @override
  String get thanks => 'Gracias';

  @override
  String get usageNotice =>
      'Solo para aprendizaje e intercambio entre radioaficionados\nCumple la normativa local de radio';

  @override
  String get licenseNotice => 'Licencia GNU GPL v3 · Copyright © BG7LZQ';

  @override
  String appInfoText(String version) {
    return 'APRSlocus v$version\nAutor: BG7LZQ (Darion)\nWeb: Theez.top';
  }

  @override
  String get eggBg7lzq => 'Oye, ¿qué haces?~';

  @override
  String get eggCuriosityWorld =>
      'Mantén tu curiosidad, sigue explorando el mundo.';

  @override
  String get eggBg7pgw => '¿En serio?';

  @override
  String get eggBg7lmw => 'Silencio absoluto...';

  @override
  String get eggBg7osl => 'Tienes mucho morro';

  @override
  String get manualCallsignHint => 'Añadir indicativo manualmente';

  @override
  String get noPacketReceived => 'No se han recibido paquetes';

  @override
  String get feedMode => 'Flujo';

  @override
  String get conversationMode => 'Chats';

  @override
  String get messageFeed => 'Flujo de mensajes';

  @override
  String messageTotal(int count) {
    return '$count mensajes';
  }

  @override
  String get noMessages => 'Aún no hay mensajes';

  @override
  String get copiedClipboard => 'Copiado al portapapeles';

  @override
  String get groupShortLabel => 'Grupo';

  @override
  String get conversations => 'Chats';

  @override
  String get noConversations => 'Aún no hay conversaciones';

  @override
  String get groupNotFound => 'Chat grupal no encontrado';

  @override
  String get invite => 'Invitar';

  @override
  String get manage => 'Gestionar';

  @override
  String get noGroupMessages => 'El grupo aún no tiene mensajes';

  @override
  String get selectConversation => 'Elige una conversación para empezar';

  @override
  String get newConversation => 'Nueva conversación';

  @override
  String get newConversationDesc =>
      'Introduce un indicativo para empezar una conversación';

  @override
  String get callsignExample => 'Indicativo, p. ej. BG7ABC';

  @override
  String get start => 'Empezar';

  @override
  String get broadcastMessage => 'Mensaje masivo';

  @override
  String get noStations => 'Sin estaciones';

  @override
  String get broadcastHint =>
      'Cada mensaje se envía por separado a cada destinatario';

  @override
  String broadcastSent(int count) {
    return 'Enviado a $count destinatarios';
  }

  @override
  String get searchCallsign => 'Buscar indicativo…';

  @override
  String get broadcastContentHint => 'Escribe el mensaje a enviar…';

  @override
  String get groupNameHint => 'Introduce el nombre del grupo';

  @override
  String get create => 'Crear';

  @override
  String groupCallsignLine(String call) {
    return 'Indicativo del grupo: $call';
  }

  @override
  String get noMembers => 'Sin miembros';

  @override
  String get inviteMembersHint => 'Toca «Invitar miembros» abajo para añadir';

  @override
  String get remove => 'Quitar';

  @override
  String get inviteMembers => 'Invitar miembros';

  @override
  String get deleteGroup => 'Eliminar grupo';

  @override
  String deleteGroupConfirm(String name) {
    return '¿Eliminar «$name»? Esta acción no se puede deshacer.';
  }

  @override
  String get deleteConversation => 'Eliminar chat';

  @override
  String deleteConversationConfirm(Object call) {
    return '¿Eliminar el historial de chat con $call? La conversación también se quitará de la lista. Esta acción no se puede deshacer.';
  }

  @override
  String clearGroupChatConfirm(Object name) {
    return '¿Borrar el historial de chat de «$name»? Esta acción no se puede deshacer.';
  }

  @override
  String memberOnlineCount(int members, int online) {
    return '$members miembros · $online en línea';
  }

  @override
  String get leaveGroup => 'Salir del grupo';

  @override
  String leaveGroupConfirm(String name) {
    return '¿Salir de «$name»? Dejarás de recibir mensajes de este grupo.';
  }

  @override
  String leftGroup(String name) {
    return 'Has salido de $name';
  }

  @override
  String get leave => 'Salir';

  @override
  String inviteMembersTo(String name) {
    return 'Invitar miembros a $name';
  }

  @override
  String get manualCallsign => 'Introducir indicativo manualmente';

  @override
  String inviteSent(String call) {
    return 'Invitación enviada a $call';
  }

  @override
  String get noMoreOnlineStations => 'No hay más estaciones en línea';

  @override
  String get invited => 'Invitado';

  @override
  String get tapToInvite => 'Toca para invitar';

  @override
  String get done => 'Hecho';

  @override
  String get addContact => 'Añadir contacto';

  @override
  String get addContactDesc =>
      'Introduce un indicativo para añadirlo a los contactos';

  @override
  String contactAdded(String call) {
    return 'Contacto añadido: $call';
  }

  @override
  String get add => 'Añadir';

  @override
  String get stationary => 'Estacionario';

  @override
  String get unknown => 'Desconocido';

  @override
  String get none => 'Ninguno';

  @override
  String get manual => 'Manual';

  @override
  String get management => 'Gestión';

  @override
  String get debugLabel => 'Depuración';

  @override
  String get information => 'Información';

  @override
  String get warning => 'Advertencia';

  @override
  String get errorLabel => 'Error';

  @override
  String countTimes(int count) {
    return '$count veces';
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
      'car': 'Coche',
      'police': 'Policía',
      'person': 'Persona',
      'digitalRepeater': 'Repetidor digital',
      'telephone': 'Teléfono',
      'dxCluster': 'Clúster DX',
      'hfGateway': 'Pasarela HF',
      'smallAircraft': 'Avioneta',
      'mobileSatellite': 'Satélite móvil',
      'disabled': 'Accesibilidad',
      'snowmobile': 'Moto de nieve',
      'redCross': 'Cruz Roja',
      'scouts': 'Scouts',
      'house': 'Casa',
      'redX': 'X roja',
      'redDot': 'Punto rojo',
      'fire': 'Fuego',
      'campground': 'Camping',
      'motorcycle': 'Moto',
      'train': 'Tren',
      'fileServer': 'Servidor de archivos',
      'hurricane': 'Huracán',
      'dfTriangle': 'Triángulo DF',
      'postOffice': 'Oficina de correos',
      'largeAircraft': 'Avión grande',
      'weatherStation': 'Estación meteorológica',
      'satelliteDish': 'Antena parabólica',
      'ambulance': 'Ambulancia',
      'bicycle': 'Bicicleta',
      'commandPost': 'Puesto de mando',
      'fireStation': 'Parque de bomberos',
      'horse': 'Caballo',
      'fireTruck': 'Camión de bomberos',
      'glider': 'Planeador',
      'hospital': 'Hospital',
      'fmoStation': 'Estación FMO',
      'jeep': 'Jeep',
      'truck': 'Camión',
      'laptop': 'Portátil',
      'micERepeater': 'Repetidor Mic-E',
      'node': 'Nodo',
      'emergencyOps': 'Operaciones de emergencia',
      'dog': 'Perro',
      'gridSquare': 'Cuadrícula',
      'repeaterTower': 'Torre repetidora',
      'boat': 'Barco',
      'truckStop': 'Área de camiones',
      'semiTrailer': 'Semirremolque',
      'van': 'Furgoneta',
      'waterStation': 'Punto de agua',
      'yagi': 'Antena Yagi',
      'shelter': 'Refugio',
      'rv': 'Autocaravana',
      'weatherSymbol': 'Estación meteorológica',
      'balloon': 'Globo',
      'bus': 'Autobús',
      'shuttle': 'Transbordador espacial',
      'policeCar': 'Coche de policía',
      'sailboat': 'Velero',
      'school': 'Escuela',
      'lodging': 'Alojamiento',
      'hotel': 'Hotel',
      'other': 'Desconocido',
    });
    return '$_temp0';
  }

  @override
  String symbolCategoryName(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'vehicles': 'Vehículos / transporte',
      'facilities': 'Edificios / servicios',
      'weatherNature': 'Meteorología / naturaleza',
      'emergencyRescue': 'Emergencias / rescate',
      'airWater': 'Aire / agua',
      'communications': 'Comunicaciones / otros',
      'other': 'Otros',
    });
    return '$_temp0';
  }

  @override
  String countryName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'CN': 'China',
      'KR': 'Corea del Sur',
      'JP': 'Japón',
      'US': 'Estados Unidos',
      'CA': 'Canadá',
      'GB': 'Reino Unido',
      'DE': 'Alemania',
      'FR': 'Francia',
      'IT': 'Italia',
      'ES': 'España',
      'RU': 'Rusia',
      'AU': 'Australia',
      'NZ': 'Nueva Zelanda',
      'BR': 'Brasil',
      'AR': 'Argentina',
      'MX': 'México',
      'ZA': 'Sudáfrica',
      'IN': 'India',
      'TH': 'Tailandia',
      'SG': 'Singapur',
      'MY': 'Malasia',
      'ID': 'Indonesia',
      'PH': 'Filipinas',
      'TW': 'Taiwán',
      'HK': 'Hong Kong',
      'MO': 'Macao',
      'other': 'Desconocido',
    });
    return '$_temp0';
  }

  @override
  String get locationNotFixed => 'Sin ubicación';

  @override
  String get simulatedLocation => 'Ubicación simulada';

  @override
  String get savedLocation => 'Ubicación guardada';

  @override
  String get locationFailed => 'Error de ubicación';

  @override
  String get locationStopped => 'Ubicación detenida';

  @override
  String get locationFixed => 'Ubicación obtenida';

  @override
  String get locationPermission => 'Concede permiso de ubicación…';

  @override
  String get gpsLocating => 'Obteniendo ubicación GPS…';

  @override
  String get webLocationUnsupported =>
      'La ubicación automática no está disponible en la web; introduce las coordenadas a mano';

  @override
  String locationStreamError(String error) {
    return 'Error en el flujo de ubicación: $error';
  }

  @override
  String locationInitError(String error) {
    return 'Error al iniciar la ubicación: $error';
  }

  @override
  String get beaconDisabled => 'Desactivado';

  @override
  String get waitingForLocation => 'Esperando ubicación';

  @override
  String get imminent => 'En breve';

  @override
  String get connTapToConnect =>
      'Sin conexión · Toca conectar para unirte a APRS-IS';

  @override
  String get connManuallyDisconnected =>
      'Sin conexión · Desconectado manualmente';

  @override
  String connAutoReconnect(int seconds) {
    return 'Conexión perdida · Reconectando en ${seconds}s…';
  }

  @override
  String connConnectingTarget(String target) {
    return 'Conectando a $target…';
  }

  @override
  String connOnline(String call) {
    return 'Conectado · $call en línea';
  }

  @override
  String connRetry(int seconds) {
    return 'Error de conexión · Reintentando en ${seconds}s…';
  }

  @override
  String connPositionSent(String call) {
    return 'Conectado · Baliza de posición enviada ($call)';
  }

  @override
  String get connDemoBeacon =>
      'Sin conexión · Baliza de posición registrada (demo)';

  @override
  String get connPasscodeInvalid =>
      'Conectado · Sin verificar (el Passcode puede ser incorrecto)';

  @override
  String get mapTypeAmap => 'AMap';

  @override
  String get mapTypeAmapSatellite => 'AMap satélite';

  @override
  String get mapTypeVector => 'Mapa vectorial';

  @override
  String get amapGroup => 'Nacional';

  @override
  String get domesticMaps => 'Mapas de China';

  @override
  String get internationalMaps => 'Mapas globales';

  @override
  String get metricUnits => 'Métrico (km/h, m)';

  @override
  String get coordDisplay => 'Visualización de coordenadas';

  @override
  String mapDefaultCoord(int level) {
    return 'Pekín · Zoom $level';
  }

  @override
  String secondsValue(int count) {
    return '$count s';
  }

  @override
  String get stationSettingsDetail => 'Indicativo, SSID, símbolo y comentario';

  @override
  String get stationIdentity => 'Identidad de la estación';

  @override
  String get aprsCallsignHint => 'Indicativo APRS, p. ej. BV2AAA';

  @override
  String get displayInfo => 'Información de estación';

  @override
  String get ssidSuffix => 'Sufijo SSID';

  @override
  String get chooseSsidSuffix => 'Elegir sufijo SSID';

  @override
  String get mySymbol => 'Mi símbolo';

  @override
  String get moreSymbols => 'Más símbolos';

  @override
  String get allAprsSymbols => 'Todos los símbolos APRS';

  @override
  String get beaconSettingsDetail => 'Fuente de GPS, baliza y ubicación manual';

  @override
  String get locationSource => 'Fuente de ubicación';

  @override
  String get useDeviceLocation => 'Usar la ubicación del dispositivo';

  @override
  String get manualCoordinates => 'Introducir coordenadas a mano';

  @override
  String get locationMode => 'Modo de ubicación';

  @override
  String get settingsLocModeSubtitle => 'Elegir método de ubicación';

  @override
  String get locModeGps => 'Solo GPS';

  @override
  String get locModeGpsDesc => 'Solo satélite; ahorra batería';

  @override
  String get locModeGpsNetwork => 'GPS + red';

  @override
  String get locModeGpsNetworkDesc =>
      'La red es solo un respaldo (si el GPS se corta); las posiciones aproximadas no se guardan en la ruta';

  @override
  String get locModeNetwork => 'Solo red';

  @override
  String get locModeNetworkDesc =>
      'Solo red móvil / Wi-Fi, precisión de cientos de metros; el más eficiente, para dispositivos sin GPS';

  @override
  String get locModeNetworkHint =>
      'En modo solo red la posición viene solo de la red móvil / Wi-Fi: puede desviarse cientos de metros y **nunca** se guarda en la ruta ni el historial. No enviará balizas automáticamente salvo que actives «forzar reporte automático con posición aproximada».';

  @override
  String get beaconingSection => 'Reporte automático';

  @override
  String get beaconIntervalTip =>
      'Intervalo de envío de la baliza de posición; mínimo 5 segundos';

  @override
  String get beaconNetInterval => 'Intervalo solo red (s)';

  @override
  String get beaconNetIntervalTip =>
      'En modo solo red se usa un intervalo fijo; las posiciones de red móvil / Wi-Fi no tienen velocidad fiable, así que no se usa el balizamiento inteligente (velocidad / distancia / giro)';

  @override
  String get beaconContent => 'Contenido de la baliza';

  @override
  String get beaconContentDesc => 'Se envía con cada baliza de posición';

  @override
  String get beaconTripMileage => 'Distancia del viaje';

  @override
  String get beaconTotalMileage => 'Distancia total';

  @override
  String get iosFeatureUnsupported =>
      'iOS no permite enlaces Bluetooth clásico / serie USB (solo accesorios MFi), así que esta función no se puede activar; usa APRS-IS por red.';

  @override
  String get phoneBattery => 'Batería del teléfono';

  @override
  String get locationStatus => 'Estado de la ubicación';

  @override
  String get relocate => 'Volver a ubicar';

  @override
  String get startGps => 'Iniciar GPS';

  @override
  String get trackingBeaconing =>
      'La ubicación está activa y se siguen enviando balizas';

  @override
  String get manualLocation => 'Ubicación manual';

  @override
  String get latitudeHint => 'Latitud 39.9042';

  @override
  String get longitudeHint => 'Longitud 116.4074';

  @override
  String get invalidLatLng => 'Introduce una latitud y longitud válidas';

  @override
  String myLocationSetGrid(String grid) {
    return 'Ubicación establecida · Cuadrícula $grid';
  }

  @override
  String get applyCoordinates => 'Aplicar coordenadas';

  @override
  String get pickOnMap => 'Elegir en el mapa';

  @override
  String get manualLocationHelp =>
      'Si la ubicación automática no está disponible, introduce coordenadas o elige un punto en el mapa para las balizas y el cálculo de distancias.';

  @override
  String get passcodeTip =>
      'Passcode de acceso a APRS-IS; puedes generarlo en línea. Usa -1 para acceso sin verificar';

  @override
  String get websocketOptional => 'URL de WebSocket (opcional)';

  @override
  String get configChanged => 'Configuración modificada';

  @override
  String get reconnectToApply => 'Reconecta para aplicarlo';

  @override
  String get reconnected => 'Reconectado';

  @override
  String get connectFailedCheckConfig =>
      'Error de conexión; comprueba la configuración';

  @override
  String get rangeFilterDesc =>
      'Recibir solo paquetes de estaciones dentro del rango configurado';

  @override
  String get filterCenterFollows =>
      'Seguir mi ubicación como centro del filtro';

  @override
  String get radiusTip =>
      'Radio de recepción (km); toca «Guardar y aplicar filtro» para aplicar';

  @override
  String get maxStationsTip =>
      'Máximo de estaciones en memoria (ilimitado por defecto; puedes aumentarlo)';

  @override
  String filterSavedRadius(String saved, int radius) {
    return '$saved · Radio $radius km';
  }

  @override
  String get receiveFilterDesc2 =>
      'Además del filtro de rango, recibe estaciones por país/región o indicativo exacto';

  @override
  String get receiveCountryDesc =>
      'Recibe todas las estaciones de un país/región por prefijo de indicativo';

  @override
  String get noCountriesSelected => 'Sin países ni regiones seleccionados';

  @override
  String get receiveOthersDesc =>
      'Recibir estaciones especiales cuyo indicativo no coincide con los países elegidos';

  @override
  String get addCountry => 'Añadir país/región';

  @override
  String get chatSettingsDetail => 'Mensajes, contactos y datos de chat';

  @override
  String get messageCountLabel => 'Mensajes';

  @override
  String get manageContacts => 'Gestionar contactos';

  @override
  String deleteAllChatsConfirm(int count) {
    return '¿Eliminar los $count mensajes de chat? Esta acción no se puede deshacer.';
  }

  @override
  String get chatCleared => 'Historial de chat borrado';

  @override
  String get noContacts => 'Sin contactos';

  @override
  String get addOrFavoriteContact =>
      'Toca «Añadir» arriba o marca una estación como favorita en el mapa';

  @override
  String movingWithSpeed(String speed) {
    return 'En movimiento · $speed';
  }

  @override
  String get callsignMin3 => 'El indicativo debe tener al menos 3 caracteres';

  @override
  String get deleteContact => 'Eliminar contacto';

  @override
  String deleteContactConfirm(String call) {
    return '¿Eliminar el contacto $call?';
  }

  @override
  String contactDeleted(String call) {
    return '$call eliminado';
  }

  @override
  String get dataMaintenance => 'Mantenimiento de datos';

  @override
  String get clearAllData => 'Borrar todos los datos';

  @override
  String get clearAllDataIntro =>
      'Esta acción eliminará todos los datos locales siguientes:';

  @override
  String get chatHistory => 'Historial de chat';

  @override
  String get logs => 'Registros';

  @override
  String get irreversibleKeepSettings =>
      'Esta acción no se puede deshacer. La configuración de conexión y el indicativo se conservarán.';

  @override
  String get confirmClearAllData => 'Borrar todos los datos';

  @override
  String get clearAllDataConfirm =>
      '¿Borrar todos los datos locales? Esta acción no se puede deshacer.';

  @override
  String get allDataCleared => 'Todos los datos locales borrados';

  @override
  String get confirmClear => 'Borrar';

  @override
  String get allowLandscape => 'Permitir orientación horizontal';

  @override
  String get packetParseTest => 'Prueba del analizador de paquetes';

  @override
  String get packetParseHint =>
      'Pega un paquete APRS sin procesar, p. ej.:\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>Estación de prueba';

  @override
  String get parseAndApply => 'Analizar y aplicar';

  @override
  String get oobePasscodeMissing => 'Passcode sin introducir';

  @override
  String get oobePasscodeMissingDesc =>
      'El Passcode es el código de verificación de APRS-IS para tu indicativo.\n\nEl valor predeterminado -1 permite una conexión sin verificar, pero los mensajes y el chat grupal no funcionarán correctamente.\n\nConsulta el Passcode correcto para tu indicativo en https://aprs.cool/AprsPG.';

  @override
  String get continueAnyway => 'Continuar igualmente';

  @override
  String get fillPasscode => 'Introducirlo';

  @override
  String get oobeMapFeatureDesc =>
      'Teselas de mapa en línea con estaciones APRS y rastros cercanos';

  @override
  String get oobeGpsFeatureDesc =>
      'Obtén tu ubicación y envía balizas de posición a APRS-IS';

  @override
  String get oobeMsgFeatureDesc =>
      'Intercambia mensajes con estaciones, con respuesta automática';

  @override
  String get oobeIsFeatureDesc =>
      'Conéctate a un servidor público y recibe datos de estaciones de todo el mundo';

  @override
  String get oobeBackgroundTip =>
      'Consejo: permite que APRSlocus se ejecute en segundo plano, desactiva la optimización de batería y permite el inicio automático para mantener el balizamiento activo.';

  @override
  String get oobeNextSteps =>
      'Completa la configuración básica en los siguientes pasos. Podrás cambiarla luego en Ajustes.';

  @override
  String get ssidDescShort =>
      'El SSID es el sufijo numérico del indicativo, como -9 en BG7ABC-9';

  @override
  String get ssidOptional => 'Sufijo SSID (opcional)';

  @override
  String get noSsid => 'Sin sufijo (indicativo base)';

  @override
  String fullCallsign(String call) {
    return 'Indicativo completo: $call';
  }

  @override
  String get passcodeImportant => 'El Passcode es importante';

  @override
  String get passcodeImportantDesc =>
      'Un Passcode correcto es necesario para recibir mensajes de grupo y enviar confirmaciones. Con -1 puedes conectarte, pero la mensajería no funcionará correctamente.';

  @override
  String get lookupPasscode => 'Consulta tu Passcode →';

  @override
  String get passcodeLookupHint => 'Introduce tu indicativo, p. ej. BV2AAA';

  @override
  String sendToGroupHint(String group) {
    return 'Enviar a $group…';
  }

  @override
  String sendToCallHint(String call) {
    return 'Enviar a $call…';
  }

  @override
  String get selectMessageReply => 'Toca un mensaje para responder…';

  @override
  String get broadcastShort => 'Masivo';

  @override
  String memberCount(int count) {
    return '$count miembros';
  }

  @override
  String memberCountTap(int count) {
    return '$count miembros · Toca para ver';
  }

  @override
  String get stepRecipients => 'Destinatarios';

  @override
  String get stepContent => 'Mensaje';

  @override
  String get selectAllOnline => 'Seleccionar todos en línea';

  @override
  String get clearSelection => 'Borrar selección';

  @override
  String get onlineOnly => 'Solo en línea';

  @override
  String get noRecipients => 'Sin destinatarios seleccionados';

  @override
  String selectedRecipients(int count) {
    return '$count seleccionados';
  }

  @override
  String sendRecipientsList(int count, String calls) {
    return 'Se enviará a $count: $calls';
  }

  @override
  String get stepName => 'Nombre';

  @override
  String get stepMembers => 'Miembros';

  @override
  String get groupChatExplain =>
      'Los chats grupales emiten a un indicativo de grupo, de modo que todos los miembros los reciben. El indicativo de grupo se genera automáticamente y se envían invitaciones a los miembros que elijas.';

  @override
  String get noMembersSelected => 'Sin miembros seleccionados';

  @override
  String get memberBlocked => 'Bloqueado';

  @override
  String get memberJoined => 'Unido';

  @override
  String get memberPending => 'Pendiente';

  @override
  String get memberDeclined => 'Rechazado';

  @override
  String get memberLeft => 'Salió';

  @override
  String get memberTimeout => 'Tiempo agotado';

  @override
  String get unblock => 'Desbloquear';

  @override
  String get block => 'Bloquear';

  @override
  String get groupOwner => 'Propietario';

  @override
  String systemMemberJoined(String call) {
    return '$call se ha unido al grupo';
  }

  @override
  String systemMemberLeft(String call) {
    return '$call ha salido del grupo';
  }

  @override
  String systemInviteDeclined(String call) {
    return '$call ha rechazado la invitación';
  }

  @override
  String get copyAllLogs => 'Copiar todos los registros';

  @override
  String copiedLogs(int count) {
    return '$count entradas de registro copiadas';
  }

  @override
  String get clearLogs => 'Borrar registros';

  @override
  String get noLogs => 'Aún no hay registros';

  @override
  String get supportProject => 'Tu apoyo ayuda al proyecto a llegar más lejos';

  @override
  String get continuousIteration => 'Mejora continua';

  @override
  String get continuousIterationDesc =>
      'Mejorando continuamente las funciones y la experiencia de APRSlocus';

  @override
  String get sponsorSupport => 'Apoyo de patrocinadores';

  @override
  String get sponsorMethods => 'Formas de apoyar';

  @override
  String qrCodeTitle(String title) {
    return 'Código QR de $title';
  }

  @override
  String get qrLoadFailed => 'No se pudo cargar la imagen del código QR';

  @override
  String get qrSaveWechat =>
      'Mantén pulsado para guardar · Escanea con WeChat para apoyar';

  @override
  String get tapAnywhereClose => 'Toca en cualquier sitio para cerrar';

  @override
  String vectorMapLoadFailed(String error) {
    return 'Error al cargar el mapa vectorial\n$error';
  }

  @override
  String get loadingVectorMap => 'Cargando mapa vectorial…';

  @override
  String get updateChannel => 'Canal de actualización';

  @override
  String get updateChannelQinglingHint => 'Canal espejo propio (清零)';

  @override
  String serverReturned(int code) {
    return 'El servidor devolvió $code';
  }

  @override
  String get invalidResponseData => 'Formato de respuesta no válido';

  @override
  String get noVersionsFound => 'No se encontraron versiones';

  @override
  String get noWindowsInstaller =>
      'Esta versión no tiene instalador para Windows';

  @override
  String get noApkInstaller => 'Esta versión no tiene APK';

  @override
  String get connectingEllipsis => 'Conectando…';

  @override
  String downloadHttpError(int code) {
    return 'Error de descarga: HTTP $code';
  }

  @override
  String downloadedBytes(String received, String total) {
    return 'Descargado $received / $total';
  }

  @override
  String androidInstallHelp(String path) {
    return 'Paquete descargado en:\n$path\n\nToca «Instalar» para abrir el instalador del sistema.\n\nSi Android bloquea aplicaciones desconocidas, permite que APRSlocus instale aplicaciones desconocidas en los ajustes del sistema.';
  }

  @override
  String windowsInstallHelp(String path) {
    return 'Instalador guardado en:\n$path\n\nToca «Ejecutar ahora» para abrirlo o abre la carpeta que lo contiene.';
  }

  @override
  String get openContainingFolder => 'Abrir carpeta contenedora';

  @override
  String get runNow => 'Ejecutar ahora';

  @override
  String get cannotRunInstaller =>
      'No se pudo iniciar el instalador; ábrelo manualmente desde la carpeta contenedora';

  @override
  String get cannotLaunchInstaller =>
      'No se pudo lanzar el instalador; abre el paquete manualmente';

  @override
  String get openPackageManually => 'Abre el paquete en un gestor de archivos';

  @override
  String cannotOpenPackage(String error) {
    return 'No se pudo abrir el paquete: $error';
  }

  @override
  String get installPermissionTitle =>
      'Permitir la instalación de aplicaciones';

  @override
  String get installPermissionDesc =>
      'APRSlocus no tiene permiso para instalar aplicaciones.\n\nToca «Ajustes», permite que esta aplicación instale aplicaciones desconocidas y vuelve a intentarlo.';

  @override
  String get recheck => 'Comprobar de nuevo';

  @override
  String newVersionTitle(String version) {
    return 'Nueva versión v$version disponible';
  }

  @override
  String repoLatestTitle(String version) {
    return 'Última versión del repositorio v$version';
  }

  @override
  String get checkingLatest => 'Comprobando la última versión…';

  @override
  String get connectingGitCode => 'Conectando al servidor de GitCode';

  @override
  String get noReleaseNotes => 'Sin notas de la versión';

  @override
  String noInstallerHistoryHint(String platform) {
    return 'No hay paquete $platform para esta versión. Elige una versión descargable en el historial.';
  }

  @override
  String get latestVersionLabel => 'Última versión';

  @override
  String packageSize(String platform, String size) {
    return 'Tamaño del paquete $platform: $size';
  }

  @override
  String get updateContents => 'Novedades';

  @override
  String get redownload => 'Volver a descargar';

  @override
  String get downloadInstaller => 'Descargar instalador';

  @override
  String get downloadAndInstall => 'Descargar e instalar';

  @override
  String get localPackageExists => 'Ya hay un paquete descargado';

  @override
  String get packageDeleted => 'Paquete eliminado';

  @override
  String versionCount(int count) {
    return '$count versiones';
  }

  @override
  String get noInstaller => 'Sin paquete';

  @override
  String get download => 'Descargar';

  @override
  String get viewChangelog => 'Ver registro de cambios';

  @override
  String versionChangelog(String version) {
    return 'Registro de cambios de v$version';
  }

  @override
  String get gotIt => 'Entendido';

  @override
  String get leaveAction => 'Salir';

  @override
  String localRepoVersion(Object latest, Object local) {
    return 'Local v$local · Última en el repositorio v$latest';
  }

  @override
  String get unverified => 'Sin verificar';

  @override
  String get passcodeUnverifiedHint => '-1 (sin verificar)';

  @override
  String get passcodeMessageWarning =>
      'Passcode de acceso a APRS-IS. Con -1 no se pueden enviar ni recibir mensajes con normalidad.';

  @override
  String get settingsStationIdentitySubtitle => 'Indicativo, SSID y comentario';

  @override
  String get settingsDisplayInfoSubtitle => 'Mi símbolo y posición actual';

  @override
  String get settingsLocSourceSubtitle => 'Elegir fuente de posición';

  @override
  String get settingsBeaconSubtitle => 'Interruptor, intervalo y contenido';

  @override
  String get settingsManualLocSubtitle =>
      'Entrada manual o punto en el mapa cuando no hay posición';

  @override
  String get settingsManualLocHint =>
      'Cuando la ubicación automática no esté disponible, introduce coordenadas o elige un punto en el mapa para las balizas y el cálculo de distancias.';

  @override
  String get settingsConnStatusSubtitle => 'Estado e información de conexión';

  @override
  String get settingsServerSubtitle => 'Servidor APRS-IS y passcode';

  @override
  String get settingsFilterSubtitle => 'Centro del filtro y radio';

  @override
  String get settingsReceivePrefSubtitle =>
      'Recibir por país/región o indicativo';

  @override
  String get settingsGeneralSubtitle =>
      'Tema, idioma y visualización de coordenadas';

  @override
  String get settingsMapSubtitle => 'Tipo de mapa y visualización';

  @override
  String get settingsChatStatsSubtitle =>
      'Estadísticas de mensajes y contactos';

  @override
  String get settingsChatManageSubtitle => 'Contactos y datos de chat';

  @override
  String get settingsClearDataSubtitle => 'Eliminar registros locales';

  @override
  String get settingsLabSubtitle => 'Funciones experimentales';

  @override
  String get settingsDevSubtitle => 'Depuración y pruebas';

  @override
  String get settingsFilterHint =>
      'Recibir solo paquetes de estaciones dentro del rango configurado';

  @override
  String get settingsReceivePrefHint =>
      'Además del filtro de rango, recibe estaciones por grupo de país/región o indicativo exacto';

  @override
  String get settingsContribCodeOptimization => 'Optimización de código';

  @override
  String get eggBg2hcb => 'La vida es muy miau-miau~';

  @override
  String get deviceInfoTitle => 'Identificación del dispositivo';

  @override
  String get deviceToCall => 'Indicativo de destino';

  @override
  String get deviceModel => 'Modelo';

  @override
  String get deviceClass => 'Clase de dispositivo';

  @override
  String get deviceFilter => 'Filtro de dispositivos';

  @override
  String get lookupQrz => 'Indicativo en QRZ';

  @override
  String get lookupAprsFi => 'Posición en aprs.fi';

  @override
  String get aprsTv => 'APRS.tv';

  @override
  String get aprsTvInfo => 'Página de detalle';

  @override
  String get aprsTvMap => 'Ver en el mapa';

  @override
  String get linkOpenFailed => 'No se pudo abrir el enlace';

  @override
  String get beaconAutoAskTitle =>
      'Conectado: ¿informar de tu posición automáticamente?';

  @override
  String get beaconAutoAskDesc =>
      '¿Quieres que APRSlocus envíe tu posición (baliza) automáticamente mientras esté conectado? Se recomienda para uso móvil. Elige no para solo recibir (podrás enviar una baliza manualmente cuando quieras).';

  @override
  String get beaconAutoYes => 'Informar automáticamente';

  @override
  String get beaconAutoNo => 'No, solo recibir';

  @override
  String get beaconOffChip => 'Informe automático desactivado';

  @override
  String get quickTrackCreate => 'Nuevo grupo de seguimiento';

  @override
  String get quickTrackHint =>
      'Elige estaciones recibidas o escribe indicativos; síguelos en el mapa directamente, sin necesidad de crear un chat grupal.';

  @override
  String get quickTrackName => 'Nombre (opcional)';

  @override
  String get quickTrackPickLabel => 'Elegir estaciones que seguir';

  @override
  String get quickTrackNoStations =>
      'Aún no hay estaciones recibidas; escribe indicativos abajo (separados por comas)';

  @override
  String get quickTrackManualHint =>
      'Escribe indicativos, p. ej. BG7PGW,BG7LMW';

  @override
  String get quickTrackStart => 'Empezar a seguir';

  @override
  String get quickTrackNeedMembers => 'Elige o escribe al menos un indicativo';

  @override
  String get weatherPanelTitle => 'Tiempo · Consejos para radioaficionados';

  @override
  String get weatherPanelSub => 'QWeather · Ubicación actual';

  @override
  String get weatherRefresh => 'Actualizar';

  @override
  String get weatherPowered => 'Datos de QWeather · APRSlocus';

  @override
  String get hfTitle => 'Propagación HF';

  @override
  String get hfSixMeter => 'Banda de 6m';

  @override
  String get hfEs => 'Es (E esporádica)';

  @override
  String get hfAurora => 'Aurora';

  @override
  String get hfF2 => 'Capa F2';

  @override
  String get hfBand => 'Banda';

  @override
  String get hfDay => 'Día';

  @override
  String get hfNight => 'Noche';

  @override
  String get hfNow => 'Ahora';

  @override
  String get hfSfi => 'Flujo solar';

  @override
  String get hfKp => 'Índice Kp';

  @override
  String get hfAIndex => 'Índice A';

  @override
  String get hfSunspots => 'Manchas solares';

  @override
  String get hfXray => 'Rayos X';

  @override
  String get hfSolarWind => 'Viento solar';

  @override
  String get hfGeomag => 'Geomag';

  @override
  String get hfNoise => 'Ruido';

  @override
  String get hfMuf => 'MUF';

  @override
  String get hfNoData => 'Aún no hay datos de HF: se cargan al conectarse';

  @override
  String get hfUnavailable =>
      'El servicio de propagación HF no está disponible';

  @override
  String get hfQGood => 'Buena';

  @override
  String get hfQFair => 'Regular';

  @override
  String get hfQPoor => 'Mala';

  @override
  String get hfQClosed => 'Cerrada';

  @override
  String get hfPowered =>
      'Datos de propagación de hamqsl.com (N0NBH) · promedio global, no medición local';

  @override
  String get hfTipStorm =>
      'Tormenta geomagnética (Kp≥5): las rutas HF polares se atenúan mucho y el DX transpolar casi desaparece; pruebe rutas de menor latitud o VHF/UHF local';

  @override
  String get hfTipGeomagActive =>
      'Campo geomagnético inquieto: las rutas HF de alta latitud son menos estables; dé más tiempo de llamada al DX';

  @override
  String get hfTipLowSfi =>
      'Actividad solar baja (SFI<100): poca vida diurna en 15/12/10m; prefiera 40/30/20m';

  @override
  String get hfTipHighSfi =>
      'Actividad solar alta (SFI≥150): 15/12/10m diurnas deberían abrir para DX de larga distancia';

  @override
  String get hfTipHighNoise =>
      'Ruido de fondo alto: las señales débiles cuestan; reduzca el ancho de banda y la ganancia de RF, use modos estrechos si hace falta';

  @override
  String hfTipBandGood(String b) {
    return '$b está abierta: prefiera esta banda para llamar';
  }

  @override
  String hfTipBandPoor(String b) {
    return '$b está mala: pruebe otra banda o espere la línea gris de amanecer/atardecer';
  }

  @override
  String get weatherCurLoc => 'Ubicación actual';

  @override
  String get weatherNoLoc =>
      'Aún sin ubicación: activa el servicio de ubicación en «Mi estación» para ver el tiempo';

  @override
  String get weatherUnavail => 'El servicio meteorológico no está disponible';

  @override
  String get weatherDataFail =>
      'No se pudieron obtener los datos meteorológicos';

  @override
  String get weatherConnFail =>
      'Error de conexión con el servicio meteorológico';

  @override
  String get weatherCloud => 'Nubosidad';

  @override
  String get weatherDew => 'Punto de rocío';

  @override
  String get weatherHumidity => 'Humedad';

  @override
  String get weatherWindDir => 'Dir. del viento';

  @override
  String get weatherWindScale => 'Fuerza';

  @override
  String get weatherWindSpeed => 'Vel. del viento';

  @override
  String get weatherPressure => 'Presión';

  @override
  String get weatherVis => 'Visibilidad';

  @override
  String get weatherPrecip => 'Precipitación';

  @override
  String weatherFeels(String v) {
    return 'Sensación $v°';
  }

  @override
  String weatherObserved(String t) {
    return 'Observado $t';
  }

  @override
  String get hamTitle => 'Consejos para radioaficionados';

  @override
  String get hamNoData =>
      'Cuando se cargue el tiempo, aparecerán consejos de seguridad para instalar antenas, operar y protegerse de los rayos';

  @override
  String get hamStorm1 =>
      'Tormenta eléctrica: ¡NO instales ni uses antenas al aire libre! Desconecta las líneas de alimentación para evitar daños por sobretensión';

  @override
  String get hamStorm2 =>
      'Si ya está instalada, retírala cuanto antes; pasa a escuchar repetidores y HF en interior y mantén el equipo seco';

  @override
  String get hamRain =>
      'Precipitación: lleva cubiertas o cajas estancas, sella los conectores con cinta o termorretráctil y evita que se acumule agua en las líneas';

  @override
  String get hamCold =>
      'Frío / nieve: la capacidad de las baterías de litio baja — lleva repuestos abrigados; vigila la ROE si se forma hielo en la antena';

  @override
  String hamWind(String w) {
    return 'Viento de fuerza $w: asegura bien las antenas con vientos; baja las direccionales y los hilos largos al recoger';
  }

  @override
  String hamHot(String t) {
    return 'Calor de $t°C: hidrátate y evita transmisiones largas a plena potencia que sobrecalienten el equipo';
  }

  @override
  String hamHumid(String h) {
    return 'Humedad del $h%: la humedad reduce el aislamiento y la eficiencia de la antena; hay más pérdidas en VHF/UHF; mantén los conectores sin óxido';
  }

  @override
  String hamFog(String v) {
    return 'Visibilidad reducida ($v km): conduce con cuidado; la niebla puede crear conductos troposféricos — prueba contactos VHF/UHF lejanos';
  }

  @override
  String get hamGood =>
      '¡Buen tiempo para operar! Prueba repetidores y simplex en VHF/UHF; en HF, sigue los cambios de ionosfera por la tarde';

  @override
  String hamWindExtra(String w) {
    return 'Con viento de fuerza $w: asegura igualmente la antena con vientos y cuidado en el campo';
  }

  @override
  String get hamStorm3 =>
      'Se acerca una tormenta: desconecta la línea de antena del equipo, llévala al exterior a una pica de tierra para descargar la estática, apaga y desenchufa la red para que las sobretensiones no entren por la alimentación o la red; no uses antenas exteriores ni teléfonos con cable';

  @override
  String get hamStorm4 =>
      'Alrededor de las tormentas aumentan los chasquidos estáticos (QRN) y sube el ruido de fondo en HF; espera unos 30 minutos tras el cese de los rayos antes de subir antenas y transmitir';

  @override
  String get hamExtreme =>
      'Lluvia torrencial o extrema: atención a riadas, agua embalsada y desprendimientos — no instales en orillas ni en zonas bajas; haz un bucle antigoteo donde la línea entra en la pared';

  @override
  String hamGale(String w) {
    return 'Viento de fuerza $w: ¡prohibido subir a torres o mástiles! Baja o tumba las direccionales y los hilos largos, y revisa vientos, anclajes y retenidas';
  }

  @override
  String get hamIce =>
      'El hielo en antenas y líneas sube la ROE y añade carga: no fuerces a plena potencia, revisa la tensión de los vientos y espera a que se derrita';

  @override
  String get hamFrost =>
      'Por debajo de 0℃: la capacidad de las baterías de litio cae en picado — lleva repuestos abrigados; cuidado con congelación en manos y cara, lleva calentadores de manos';

  @override
  String get hamHeat2 =>
      'El calor hace que amplificadores y fuentes se limiten: baja la potencia, acorta las transmisiones continuas y asegura buena ventilación';

  @override
  String get hamDust =>
      'Tormenta de polvo: la arena fina en conectores y aisladores causa fugas y ruido — usa tapas antipolvo; la fricción seca acumula estática, asegura una buena descarga a tierra';

  @override
  String get hamAir =>
      'Mala calidad del aire: usa mascarilla al aire libre y no te esfuerces de más; los contaminantes sobre los aisladores añaden ruido de fuga, limpia la antena al terminar';

  @override
  String hamDew(String d) {
    return 'Diferencia de punto de rocío de solo $d℃ — el aire está casi saturado: el equipo y las líneas pueden condensar; deja que se atemperen y sequen antes de encender para evitar cortocircuitos';
  }

  @override
  String hamUV(String u) {
    return 'Índice UV $u, alto: protégete del sol en el campo — la exposición prolongada también degrada las fundas de coaxial y las bridas';
  }

  @override
  String hamLowPressure(String p) {
    return 'Presión baja ($p hPa): el tiempo se vuelve inestable — en sesiones largas deja vía de escape y vigila los avisos cercanos';
  }

  @override
  String hamHighPressure(String p) {
    return 'Presión alta y estable ($p hPa): se forman inversiones con facilidad y puede haber conductos troposféricos en VHF/UHF — prueba contactos directos o por repetidor más allá del horizonte';
  }

  @override
  String get hamGrayLine =>
      'Estás en la línea gris del amanecer/atardecer: la propagación en HF de 20/40 m alcanza su máximo — la ventana dorada para DX de larga distancia';

  @override
  String get hamNight =>
      'De noche desaparece la capa D: baja la absorción en 80/40 m con menos ruido — ideal para comunicación regional y de larga distancia nocturna';

  @override
  String get hamRainFade =>
      'La lluvia intensa produce desvanecimiento por lluvia por encima de 1,2 GHz: para microondas y EME, baja de banda o espera a que amaine';

  @override
  String get hamShower =>
      'Los chubascos van y vienen: lleva cubierta de lluvia, vigila el movimiento de las nubes y deja de transmitir antes de quitar la línea';

  @override
  String get hamLevelDanger => 'Seguridad';

  @override
  String get hamLevelWarn => 'Precaución';

  @override
  String get hamLevelGood => 'Propagación';

  @override
  String get hamLevelTip => 'Consejo';

  @override
  String hamMore(String n) {
    return 'Mostrar los $n consejos';
  }

  @override
  String get hamLess => 'Contraer';

  @override
  String get weatherForecast3 => 'Previsión a 3 días';

  @override
  String get weatherDaily15 => 'Ver el tiempo de 15 días';

  @override
  String get weatherDaily15Title => 'Tendencia del tiempo a 15 días';

  @override
  String get weatherToday => 'Hoy';

  @override
  String get weatherTomorrow => 'Mañana';

  @override
  String get weatherDayAfter => 'Pasado mañana';

  @override
  String weatherWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': 'Lun',
      '2': 'Mar',
      '3': 'Mié',
      '4': 'Jue',
      '5': 'Vie',
      '6': 'Sáb',
      '7': 'Dom',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get weatherSunrise => 'Amanecer';

  @override
  String get weatherSunset => 'Atardecer';

  @override
  String get weatherUV => 'UV';

  @override
  String get weatherDetails => 'Datos detallados';

  @override
  String get weatherAQIPrimary => 'Principal';

  @override
  String get airExcellent => 'Excelente';

  @override
  String get airGood => 'Buena';

  @override
  String get airModerate => 'Contaminación leve';

  @override
  String get airUnhealthy => 'Contaminación moderada';

  @override
  String get airVeryUnhealthy => 'Contaminación alta';

  @override
  String get airHazardous => 'Contaminación grave';

  @override
  String get weatherAir => 'ICA';

  @override
  String get issStation => 'Estación ISS';

  @override
  String get applyStationFilter => 'Aplicar el filtro de estaciones al mapa';

  @override
  String get stationFilterOn => 'Filtrado por el panel de estaciones';

  @override
  String get stationList => 'Estaciones';

  @override
  String get statsPanel => 'Panel de estadísticas';

  @override
  String get statsOverview => 'Resumen del sistema';

  @override
  String get statsTotalRx => 'Paquetes RX';

  @override
  String get statsTotalTx => 'Paquetes TX';

  @override
  String get statsRate => 'Velocidad';

  @override
  String statsPerMin(String n) {
    return '$n/min';
  }

  @override
  String get statsStationsTotal => 'Estaciones';

  @override
  String get statsCap => 'Capacidad';

  @override
  String get statsConn => 'Enlace';

  @override
  String get statsConnected => 'Conectado';

  @override
  String get statsDisconnected => 'Sin conexión';

  @override
  String get statsMyGrid => 'Mi cuadrícula';

  @override
  String get statsAprslocusUsers => 'Usuarios de APRSlocus';

  @override
  String get statsFarthest => 'Más lejana';

  @override
  String get statsStatusDist => 'Distribución por estado';

  @override
  String get statsTypeDist => 'Distribución por tipo APRS';

  @override
  String get statsGridDist => 'Distribución por cuadrícula';

  @override
  String get statsGridHint =>
      'Estaciones por campo Maidenhead (4 caracteres), ordenadas';

  @override
  String statsGridCount(String n) {
    return '$n cuadrículas';
  }

  @override
  String get statsGridEmpty => 'Aún no hay posiciones de estaciones';

  @override
  String get statsDeviceDist => 'Clases de dispositivo';

  @override
  String get statsOther => 'Otras métricas';

  @override
  String get statsAvgSpeed => 'Velocidad media';

  @override
  String get statsLastHeard => 'Última señal';

  @override
  String get statsPackets => 'Paquetes (recientes)';

  @override
  String get statsNoData => 'Sin datos';

  @override
  String get noStationsFiltered =>
      'Ninguna estación coincide con el filtro actual';

  @override
  String get noStationsFilteredHint =>
      'El filtro o el rango de recepción son demasiado estrechos. Borra el filtro para reintentar; el rango de recepción está en Ajustes.';

  @override
  String get clearStationFilter => 'Borrar filtro';

  @override
  String get clearSearch => 'Borrar búsqueda';

  @override
  String get activeConditions => 'Condiciones activas';

  @override
  String get statsMovingCount => 'En movimiento';

  @override
  String get statsOnlineRate => 'Tasa en línea';

  @override
  String get statsGridCountLabel => 'Cuadrículas';

  @override
  String get maxPackets => 'Límite de paquetes';

  @override
  String get maxPacketsTip =>
      'Cuántos paquetes conservar en la página de paquetes (predeterminado 2000; más usa más memoria)';

  @override
  String get maxTrackPts => 'Límite de puntos de rastro';

  @override
  String get maxTrackPtsTip =>
      'Puntos de rastro por estación (predeterminado 300; determina cuánto atrás llega un rastro; solo se guarda un punto tras 20 m de movimiento)';

  @override
  String get onlineWindow => 'Ventana en línea (minutos)';

  @override
  String get onlineWindowTip =>
      'Una estación sin informar durante más de este tiempo se considera sin conexión (predeterminado 5 minutos)';

  @override
  String get chatRecords => 'Historial de chat';

  @override
  String get chatRecordsCleared => 'Historial de chat borrado';

  @override
  String get deviceCat => 'Dispositivo';

  @override
  String get deviceCatDesc => 'Fuentes · enlaces · iGate';

  @override
  String get deviceSettings2 => 'Ajustes del dispositivo';

  @override
  String get deviceSettingsSubtitle => 'Conecta tu equipo de radio';

  @override
  String get underConstruction => 'En obras — aún no disponible';

  @override
  String get underConstructionHint =>
      'Esta función aún se está desarrollando. Permanece atento.';

  @override
  String get storageLimit => 'Límites de datos';

  @override
  String get storageLimitSubtitle => 'Cuántos datos conservar localmente';

  @override
  String get connectionCard2 => 'Conexión APRS-IS';

  @override
  String get immersiveMap => 'Mapa inmersivo';

  @override
  String get immersiveMapTip =>
      'Estilo navegación: centrado en ti, rumbo arriba, HUD en las esquinas';

  @override
  String get headingUp => 'Rumbo arriba';

  @override
  String get northUp => 'Norte arriba';

  @override
  String get followMe => 'Seguirme';

  @override
  String get beaconCountdown => 'Próxima baliza';

  @override
  String get beaconOff => 'Desactivado';

  @override
  String get unlocated => 'Sin ubicación';

  @override
  String get platform => 'Plataforma';

  @override
  String get nearbyStations => 'Estaciones cercanas';

  @override
  String get honorWall => 'Honores';

  @override
  String get accountHonors => 'Honores de la cuenta';

  @override
  String get achievementsSection => 'Logros';

  @override
  String get notLit => 'Aún no';

  @override
  String honorCriteriaLine(String c) {
    return 'Cómo obtenerlo: $c';
  }

  @override
  String get badgeFallback => 'Insignia';

  @override
  String honoredBadges(String n, String m) {
    return '$n/$m insignias desbloqueadas';
  }

  @override
  String achievementsProgress(String n, String m) {
    return '$n/$m logros';
  }

  @override
  String get beaconNotConnected => 'Sin conexión';

  @override
  String get beaconSendRejected => 'No se pudo enviar la baliza de posición';

  @override
  String beaconRecordedLocally(String grid) {
    return 'Baliza de posición guardada localmente · Cuadrícula $grid';
  }

  @override
  String beaconQueuedForRadio(String grid) {
    return 'Baliza de posición en cola para transmitir por radio · Cuadrícula $grid';
  }

  @override
  String get beaconWaitingFix => 'Esperando posición';

  @override
  String get beaconNeedConfirm => 'Confirma el envío';

  @override
  String get reportStartNow => 'Iniciar reporte';

  @override
  String get beaconSoon => 'Ahora';

  @override
  String beaconNextIn(String s) {
    return 'Próximo informe en $s';
  }

  @override
  String get beaconImminent => 'Informando…';

  @override
  String get notifConnected => 'Conectado';

  @override
  String get notifConnecting => 'Conectando';

  @override
  String get notifDisconnected => 'Sin conexión';

  @override
  String notifIcomLanConnected(String name) {
    return '$name conectado';
  }

  @override
  String notifIcomLanDisconnected(String name) {
    return '$name desconectado';
  }

  @override
  String notifOnline(String n) {
    return '$n en línea';
  }

  @override
  String notifRx(String n) {
    return 'RX $n';
  }

  @override
  String notifBeacon(String v) {
    return 'Baliza $v';
  }

  @override
  String get selectAll => 'Seleccionar todo';

  @override
  String get deselectAll => 'Deseleccionar todo';

  @override
  String selectedCount(int n) {
    return '$n seleccionados';
  }

  @override
  String deleteSelected(int n) {
    return 'Eliminar ($n)';
  }

  @override
  String deleteSelectedConfirm(int n) {
    return '¿Eliminar los $n chats seleccionados? Esta acción no se puede deshacer.';
  }

  @override
  String get chatManageHint =>
      'Toca un chat para seleccionarlo; mantener pulsado también selecciona';

  @override
  String conversationsDeleted(int n) {
    return '$n chats eliminados';
  }

  @override
  String get stationActions => 'Acciones de estación';

  @override
  String get deleteStation => 'Eliminar estación';

  @override
  String deleteStationConfirm(String name) {
    return '¿Eliminar la estación $name? Se quitará de la lista; volverá a aparecer si se reciben de nuevo sus paquetes.';
  }

  @override
  String get unfavorite => 'Quitar de favoritos';

  @override
  String get copyCallsign => 'Copiar indicativo';

  @override
  String get callsignCopied => 'Indicativo copiado';

  @override
  String get stationDeleted => 'Estación eliminada';

  @override
  String get exportAdif => 'Exportar ADIF';

  @override
  String get exportAdifDesc =>
      'Exporta conversaciones como un archivo de registro ADIF, importable en Log4OM, N3FJP y similares';

  @override
  String get export => 'Exportar';

  @override
  String get adifHint =>
      'Cada registro contiene solo el indicativo y la hora del primer mensaje (UTC); se omiten el modo y la banda';

  @override
  String get adifNoSelection =>
      'Selecciona al menos una conversación para exportar';

  @override
  String adifExported(int n) {
    return '$n registros exportados';
  }

  @override
  String get adifExportDone => 'Exportación completada';

  @override
  String get adifExportFailed =>
      'Error al exportar: comprueba el permiso de almacenamiento o el espacio libre';

  @override
  String adifSavedTo(String path) {
    return 'Guardado en: $path';
  }

  @override
  String get adifCopyPath => 'Copiar ruta';

  @override
  String get adifPathCopied => 'Ruta copiada';

  @override
  String get chatShortLabel => 'Chat';

  @override
  String get adifLogFile => 'Exportar chats como archivo de registro';

  @override
  String get adifOptions => 'Opciones de exportación';

  @override
  String get adifMode => 'Modo (MODE)';

  @override
  String get adifNotWritten => 'Omitir';

  @override
  String get adifModePkt => 'PKT (paquete, recomendado)';

  @override
  String get adifModeFm => 'FM (voz)';

  @override
  String get adifModeData => 'DATA (datos)';

  @override
  String get adifSubModeAprs => 'Añadir SUBMODE=APRS';

  @override
  String get adifBand => 'Banda (BAND)';

  @override
  String get adifStripSsid => 'Escribir solo el indicativo base (sin -SSID)';

  @override
  String get adifPreview => 'Vista previa (registro que se escribirá)';

  @override
  String get adifModeRequiredHint =>
      'La mayoría de los programas de registro (incluido QRZ) exigen MODE; los registros sin él se rechazan';

  @override
  String get adifFreq => 'Frecuencia (FREQ)';

  @override
  String get adifFreqHint => 'En MHz; déjalo vacío para omitir';

  @override
  String get adifFreqInvalid => 'Introduce un número en MHz, p. ej. 144.640';

  @override
  String get sysTitle => 'Estado del sistema';

  @override
  String get sysLinkOff => 'Desactivado';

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
    return 'Baliza $t';
  }

  @override
  String sysStations(String n) {
    return 'Estaciones $n';
  }

  @override
  String get sysFixOk => 'Ubicado';

  @override
  String get sysLinkAudio => 'Audio';

  @override
  String get sysEmpty => 'Abre APRSlocus y conéctate para ver el estado aquí';

  @override
  String get backupTitle => 'Copia de seguridad';

  @override
  String get backupSubtitle => 'Exporta o importa ajustes y datos';

  @override
  String get backupEntryDesc => 'Empaqueta ajustes y datos en JSON';

  @override
  String get backupDesc =>
      'La copia es un archivo JSON que puedes restaurar al cambiar de dispositivo o reinstalar. La importación sobrescribe por grupo y no se puede deshacer.';

  @override
  String get backupExport => 'Exportar copia';

  @override
  String get backupExportDesc =>
      'Elige qué incluir y guárdalo en un archivo o cópialo';

  @override
  String get backupExportToFile => 'Guardar en archivo';

  @override
  String get backupCopyJson => 'Copiar al portapapeles';

  @override
  String get backupExportDone => 'Copia exportada';

  @override
  String get backupExportFailed =>
      'No se pudo exportar: revisa el permiso de almacenamiento o el espacio libre';

  @override
  String get backupCopyDone => 'Copia copiada al portapapeles';

  @override
  String backupSavedTo(String path) {
    return 'Guardado en: $path';
  }

  @override
  String get backupCatSettings => 'Ajustes';

  @override
  String get backupCatSettingsDesc =>
      'Estación, baliza, mapa, filtros, fuentes, servidor, historial de rutas';

  @override
  String get backupCatStations => 'Estaciones y contactos';

  @override
  String get backupCatStationsDesc =>
      'Favoritos, contactos manuales y sus notas';

  @override
  String get backupCatMessages => 'Mensajes';

  @override
  String get backupCatMessagesDesc => 'Mensajes directos y posiciones leídas';

  @override
  String get backupCatChats => 'Chats grupales';

  @override
  String get backupCatChatsDesc => 'Grupos, miembros y estado leído';

  @override
  String get backupCatTranslate => 'Ajustes de traducción';

  @override
  String get backupCatTranslateDesc =>
      'Proveedores, claves y preferencias de idioma';

  @override
  String get backupCatHonors => 'Logros y honores';

  @override
  String get backupCatHonorsDesc =>
      'Desbloqueos, contadores y insignia predeterminada';

  @override
  String backupItems(int n) {
    return '$n elementos';
  }

  @override
  String get backupSelectAll => 'Seleccionar todo';

  @override
  String get backupNoSelection => 'Selecciona al menos un grupo';

  @override
  String get backupImport => 'Importar copia';

  @override
  String get backupImportDesc => 'Elige un archivo JSON exportado antes';

  @override
  String get backupPickFile => 'Elegir archivo';

  @override
  String get backupPaste => 'Pegar del portapapeles';

  @override
  String get backupPasteEmpty => 'No hay texto en el portapapeles';

  @override
  String get backupPreview => 'Contenido de la copia';

  @override
  String backupFromVersion(String v) {
    return 'Versión de origen $v';
  }

  @override
  String backupExportedAt(String t) {
    return 'Exportado $t';
  }

  @override
  String get backupImportSelected => 'Importar selección';

  @override
  String get backupImportConfirmTitle => '¿Importar la copia?';

  @override
  String get backupImportConfirm =>
      'Los grupos seleccionados se sobrescribirán y no se puede deshacer. Se recomienda exportar antes una copia de los datos actuales.';

  @override
  String backupImported(int n) {
    return 'Se importaron $n elementos';
  }

  @override
  String backupSkipped(int n) {
    return 'Se omitieron $n entradas desconocidas';
  }

  @override
  String get backupImportNothing =>
      'La copia no tiene datos de los grupos seleccionados';

  @override
  String get backupRestartTitle => 'Importación completada';

  @override
  String get backupRestartHint =>
      'Los datos están guardados; reinicia la app para que todo surta efecto (logros, traducción, conexión).';

  @override
  String get backupRestartNow => 'Salir de la app';

  @override
  String get backupLater => 'Más tarde';

  @override
  String get backupSecurityTip =>
      'La copia incluye tu indicativo, la contraseña del servidor y claves API: guárdala bien.';

  @override
  String get backupWebHint =>
      'En la web usa «copiar / pegar del portapapeles».';

  @override
  String get backupErrNotJson => 'El archivo no es JSON válido';

  @override
  String get backupErrNotBackup => 'No es una copia de APRSlocus';

  @override
  String get backupErrSchemaNewer =>
      'La copia proviene de una versión más nueva de APRSlocus: actualiza la app primero';

  @override
  String get backupErrEmpty => 'La copia no contiene nada que importar';

  @override
  String get backupErrTooLarge =>
      'La copia supera los 32 MB y no se puede leer';

  @override
  String get backupErrRead => 'No se pudo leer la copia';

  @override
  String get backupErrUnsupported =>
      'Aquí no se pueden elegir archivos: pega desde el portapapeles';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeEntryDesc => 'Personaliza colores, iconos y texto';

  @override
  String get themeSubtitle =>
      'Haz tuyos los colores, iconos y textos habituales';

  @override
  String get themePresets => 'Preajustes y mis temas';

  @override
  String get themePresetTag => 'preajuste';

  @override
  String get themeActive => 'En uso';

  @override
  String get themePresetDefault => 'Predeterminado';

  @override
  String get themePresetOcean => 'Océano';

  @override
  String get themePresetForest => 'Bosque';

  @override
  String get themePresetMidnight => 'Medianoche';

  @override
  String get themePresetSunset => 'Atardecer';

  @override
  String get themePresetContrast => 'Alto contraste';

  @override
  String get themeBuiltinHint =>
      'Los preajustes no se editan: cópialos a tus temas';

  @override
  String get themeColors => 'Colores';

  @override
  String get themeColorsDesc =>
      'Sobrescribe colores uno a uno; el resto queda por defecto';

  @override
  String get themeRadius => 'Redondeo de tarjetas';

  @override
  String get themeRadiusDesc =>
      'Se aplica a tarjetas y campos (las insignias no cambian)';

  @override
  String get themeIcons => 'Iconos';

  @override
  String get themeIconsDesc =>
      'Cambia los iconos de las pestañas y de los ajustes';

  @override
  String get themeTexts => 'Texto';

  @override
  String get themeTextsDesc =>
      'Sobrescribe textos habituales (los botones y los mensajes de error se excluyen a propósito)';

  @override
  String get themeNew => 'Nuevo tema';

  @override
  String get themeDuplicate => 'Copiar a mis temas';

  @override
  String get themeRename => 'Renombrar';

  @override
  String get themeDelete => 'Eliminar tema';

  @override
  String themeDeleteConfirm(String name) {
    return '¿Eliminar el tema «$name»? No se puede deshacer.';
  }

  @override
  String get themeReset => 'Restablecer';

  @override
  String get themeResetAll => 'Restablecer este tema';

  @override
  String get themeSaved => 'Tema guardado';

  @override
  String get themeNameHint => 'Nombre del tema';

  @override
  String get themePickColor => 'Elegir color';

  @override
  String get themePickIcon => 'Elegir icono';

  @override
  String get themePickIconSearch => 'Buscar nombres de iconos';

  @override
  String get themeEditText => 'Editar texto';

  @override
  String get themeTextHint => 'Vacío para restablecer';

  @override
  String get themeIconImport => 'Importar imagen';

  @override
  String get themeIconImportHint => 'PNG/JPG/WebP/GIF/BMP/SVG, hasta 2 MB';

  @override
  String themeIconImportDone(String name) {
    return 'Icono importado: $name';
  }

  @override
  String get themeIconWebHint =>
      'En la web no se pueden importar imágenes: usa la biblioteca integrada';

  @override
  String get themeIconErrFormat =>
      'Formato de imagen no admitido (PNG/JPG/WebP/GIF/BMP/SVG)';

  @override
  String get themeIconErrTooLarge => 'La imagen supera los 2 MB: comprímela';

  @override
  String get themeIconErrFailed => 'No se pudo importar el icono';

  @override
  String get themeIconErrUnsupported =>
      'Esta plataforma no admite importar imágenes';

  @override
  String get themeIo => 'Importar y exportar';

  @override
  String get themeIoDesc =>
      'Un tema es texto JSON: se puede compartir y editar a mano';

  @override
  String get themeExport => 'Exportar este tema';

  @override
  String get themeExportAll => 'Exportar todos los temas';

  @override
  String get themeImport => 'Importar temas';

  @override
  String get themeImportPaste => 'Importar del portapapeles';

  @override
  String themeImportDone(int n) {
    return 'Se importaron $n temas';
  }

  @override
  String get themeErrNotJson => 'El archivo no es JSON válido';

  @override
  String get themeErrNotTheme => 'No es un archivo de tema de APRSlocus';

  @override
  String get themeErrSchemaNewer =>
      'El tema proviene de una versión más nueva de APRSlocus: actualiza la app';

  @override
  String get themeErrEmpty => 'El archivo no contiene ningún tema utilizable';

  @override
  String get themeFixedPrimary =>
      'El tema activo fija el color principal: cámbialo en la página Tema';

  @override
  String get themeTokenPrimary => 'Principal';

  @override
  String get themeTokenSurface => 'Superficie de tarjeta';

  @override
  String get themeTokenBackground => 'Fondo de página';

  @override
  String get themeTokenBackgroundSoft => 'Fondo secundario';

  @override
  String get themeTokenTextPrimary => 'Texto principal';

  @override
  String get themeTokenTextSecondary => 'Texto secundario';

  @override
  String get themeTokenTextMuted => 'Texto atenuado';

  @override
  String get themeTokenDivider => 'Separador';

  @override
  String get themeTokenSuccess => 'Éxito / en línea';

  @override
  String get themeTokenWarning => 'Aviso';

  @override
  String get themeTokenDanger => 'Peligro / sin conexión';

  @override
  String get themeTokenInfo => 'Información / acento';

  @override
  String get themeBg => 'Imagen de fondo';

  @override
  String get themeBgDesc =>
      'Usa una imagen como fondo; las tarjetas se vuelven transparentes automáticamente';

  @override
  String get themeBgPick => 'Elegir imagen';

  @override
  String get themeBgReplace => 'Cambiar imagen';

  @override
  String get themeBgRemove => 'Quitar fondo';

  @override
  String get themeBgOpacity => 'Opacidad';

  @override
  String get themeBgOpacityDesc =>
      'También define el velo: más alto muestra más imagen y arriesga la legibilidad';

  @override
  String get themeBgBlur => 'Desenfoque';

  @override
  String get themeBgBlurDesc =>
      'El desenfoque elimina detalle y hace legible el texto encima';

  @override
  String get themeBgFit => 'Modo de ajuste';

  @override
  String get themeBgFitCover => 'Cubrir';

  @override
  String get themeBgFitContain => 'Contener';

  @override
  String get themeBgFitStretch => 'Estirar';

  @override
  String get themeBgFitTile => 'Mosaico';

  @override
  String get themeBgNone => 'Sin definir';

  @override
  String get themeBgErrTooLarge =>
      'El fondo supera los 8 MB: comprímelo (los iconos tienen un límite de 2 MB)';

  @override
  String get themeBgLocalOnly =>
      'La imagen se queda en este dispositivo: el archivo de tema solo guarda una referencia, así que quien lo reciba verá el tema sin fondo.';

  @override
  String get themeBgDisabledHint =>
      'Este tema no tiene fondo: el fondo es un color sólido';

  @override
  String get themeExportWithImages => 'Incluir imágenes al exportar';

  @override
  String themeExportWithImagesHint(String size) {
    return 'La exportación incluirá las imágenes (unos $size), así que quien la reciba verá el mismo fondo e iconos. El archivo deja de ser editable a mano.';
  }

  @override
  String get themeExportNoImages =>
      'Este tema no usa imágenes: la exportación solo lleva colores y texto';

  @override
  String get themeExportClipboardTooBig =>
      'Las imágenes son demasiado grandes para el portapapeles: usa «Exportar todos los temas» para guardarlas en un archivo';

  @override
  String themeImportImagesSkipped(int n) {
    return 'No se importaron $n imagen(es) (demasiado grandes o no admitidas)';
  }

  @override
  String get backupThemeImagesHint =>
      'La copia incluirá las imágenes que usan tus temas. Sin ellas, al restaurar el tema vuelve a los iconos integrados.';

  @override
  String get backupThemeImagesOff =>
      'Sin imágenes: copia más pequeña, pero al restaurar el tema le faltarán el fondo y los iconos personalizados';

  @override
  String get themeSurface => 'Superficie de tarjeta';

  @override
  String get themeSurfaceDesc =>
      'Con imagen de fondo, cuán translúcidas son las tarjetas';

  @override
  String get themeSurfaceAlpha => 'Opacidad (más bajo = más transparente)';

  @override
  String get themeSurfaceAlphaDesc =>
      'En torno a 0.85 cubre y deja ver el fondo; por debajo de 0.6 el texto se emborrona';

  @override
  String get themeSurfaceNoBg =>
      'No hay imagen de fondo, así que aún no se nota';

  @override
  String get themeLayout => 'Densidad y tipografía';

  @override
  String get themeLayoutDesc => 'Solo afecta al relleno de tarjetas y campos';

  @override
  String get themeDensity => 'Densidad';

  @override
  String get themeDensityCompact => 'Compacta';

  @override
  String get themeDensityNormal => 'Normal';

  @override
  String get themeDensityComfortable => 'Amplia';

  @override
  String get themeDensityHint =>
      'Cambia el relleno de las tarjetas; si algo no cambia, su espaciado está fijado aparte';

  @override
  String get themeFont => 'Tipografía';

  @override
  String get themeFontDefault => 'Predeterminada';

  @override
  String get themeFontSystem => 'Fuente del sistema';

  @override
  String get themeFontMono => 'Monoespaciada';

  @override
  String get themeFontHint =>
      'Solo usa fuentes instaladas en el sistema; si falta alguna, se sustituye automáticamente';

  @override
  String get themeTabs => 'Colores de acento';

  @override
  String get themeTabsDesc =>
      'El degradado de las tarjetas y un color de acento por pestaña';

  @override
  String get themeUniformAccent => 'Unificar colores de tarjetas';

  @override
  String get themeAccentFrom => 'Inicio del degradado';

  @override
  String get themeAccentTo => 'Fin del degradado';

  @override
  String get themeOverridden => 'Personalizado';

  @override
  String get themeFollowsPrimary => 'Sigue al principal';

  @override
  String get themeBgAlign => 'Alineación';

  @override
  String get themeAlignCenter => 'Centro';

  @override
  String get themeAlignTop => 'Arriba';

  @override
  String get themeAlignBottom => 'Abajo';

  @override
  String get themeAlignLeft => 'Izquierda';

  @override
  String get themeAlignRight => 'Derecha';

  @override
  String get themeAlignTopLeft => 'Arriba izq.';

  @override
  String get themeAlignTopRight => 'Arriba der.';

  @override
  String get themeAlignBottomLeft => 'Abajo izq.';

  @override
  String get themeAlignBottomRight => 'Abajo der.';

  @override
  String get themeBgScale => 'Escala';

  @override
  String get themeBgScaleDesc =>
      '1.0 = tamaño original; amplía para mostrar solo una parte';

  @override
  String get themeAuthor => 'Autor';

  @override
  String get themeDescription => 'Descripción';

  @override
  String get themeSkinInfo => 'Información de la skin';

  @override
  String get themeSkinInfoDesc => 'Ambos viajan con la skin al compartirla';

  @override
  String get themeAuthorHint => 'Tu indicativo o apodo';

  @override
  String get themeDescHint => 'Una línea sobre esta skin';

  @override
  String get themePreviewSwatches => 'Muestras de color';

  @override
  String get themePresetGraphite => 'Grafito';

  @override
  String get themePresetSakura => 'Sakura';

  @override
  String get themePresetTerminal => 'Terminal';

  @override
  String get themePresetAmber => 'Ámbar';

  @override
  String get sysRecentLabel => 'Última recepción';

  @override
  String get audioWavImportAction => 'Elegir archivo WAV';

  @override
  String get audioWavExportToDownloads => 'Exportar a Descargas';

  @override
  String audioWavSavedTo(String path) {
    return 'Guardado en $path';
  }

  @override
  String get audioWavCopyPath => 'Copiar ruta';

  @override
  String get audioWavPathCopied => 'Ruta copiada';

  @override
  String get audioWavCanceled => 'Cancelado';

  @override
  String get audioWavVerifyFailed =>
      'Falló la autocomprobación: el audio generado no se puede decodificar';

  @override
  String get audioWavMobileHint =>
      'Android no permite rutas arbitrarias: se guarda en Descargas/APRSlocusAudio — cópialo al PC para Direwolf o la radio';

  @override
  String get audioWavPickHint => 'En escritorio, escribe la ruta del WAV abajo';

  @override
  String get audioTxLevel => 'Nivel de TX';

  @override
  String get audioTxLevelTip =>
      'Antes de transmitir se sube el volumen al máximo y se pausa el micrófono; un pico demasiado bajo o recortado impide decodificar al otro lado';

  @override
  String audioTxPeak(int p, String sec, int flags) {
    return 'Pico $p% · ${sec}s · preámbulo $flags flags';
  }

  @override
  String get audioTxLevelClip =>
      'Recortado: baja la amplitud por debajo de 0.8 (genera armónicos)';

  @override
  String get audioTxLevelLow =>
      'Nivel bajo: puede que no lo decodifiquen — sube amplitud y volumen';

  @override
  String get audioWiringHint =>
      'Usa un cable de audio hacia la radio (salida de auriculares → conector de datos/micrófono). El altavoz del móvil atenúa mucho a 2200 Hz, así que por aire casi nunca decodifica. Si el otro extremo es Direwolf, verifica primero con el WAV exportado: si eso decodifica, el problema es el audio, no el protocolo';

  @override
  String packetLimitRf(int bytes, int max) {
    return 'Paquete $bytes B · límite de trama RF $max B';
  }

  @override
  String packetLimitIs(int bytes) {
    return 'Paquete $bytes B · límite de línea APRS-IS 512 B';
  }

  @override
  String get packetTcpipWarning =>
      'Contiene TCPIP*: se elimina en RF (esa ruta es de APRS-IS)';

  @override
  String packetSent(String line) {
    return 'Entregado al enlace: $line';
  }

  @override
  String packetSendFailed(String err) {
    return 'No enviado: $err';
  }

  @override
  String get tncSerialBaud => 'Velocidad en baudios (bd)';

  @override
  String get tncSerialBaudTip =>
      'El cable serie USB y el puerto de datos de la radio deben usar la misma velocidad; si no, no pasa ni un byte. Valores habituales: 9600 / 19200 / 38400 / 57600 / 115200. Bluetooth SPP no tiene velocidad en baudios, así que se ignora en dispositivos Bluetooth.';

  @override
  String get tncSerialBaudHint =>
      'La nueva velocidad se aplica al reconectar (al enviar los parámetros se reconecta una vez automáticamente)';

  @override
  String get tncSerialBaudBluetooth =>
      'El dispositivo vinculado es Bluetooth: Bluetooth SPP no tiene velocidad en baudios, así que este ajuste no surte efecto';

  @override
  String get uiMaterial => 'Material de la interfaz';

  @override
  String get uiMaterialDesc =>
      'Hace translúcidas las tarjetas, barras y diálogos, con desenfoque real detrás';

  @override
  String get uiMaterialOff => 'Desactivado (sólido)';

  @override
  String get uiMaterialOffDesc => 'Superficies sólidas, igual que antes';

  @override
  String get uiMaterialGlass => 'Cristal esmerilado';

  @override
  String get uiMaterialGlassDesc =>
      'Más transparente y con más desenfoque, como el acrílico de Windows 11';

  @override
  String get uiMaterialMica => 'Mica';

  @override
  String get uiMaterialMicaDesc =>
      'Más sólido, con menos desenfoque y un matiz de tu color de acento, como el Mica de Windows 11';

  @override
  String get uiMaterialHint =>
      'El material solo afecta a las superficies de la app (tarjetas, barras, diálogos, capas del mapa); no es transparencia de ventana. El desenfoque consume GPU: en equipos antiguos puede ir menos fluido que con «Desactivado».';

  @override
  String get uiMaterialBgHint =>
      'Este tema usa una imagen de fondo, así que el material no añade fondo propio y solo esmerila las barras y las capas.';

  @override
  String get uiMaterialPreview => 'Vista previa';

  @override
  String get uiLayout => 'Diseño de la interfaz';

  @override
  String get uiLayoutDesc =>
      '2.0 usa el mapa como base de toda la interfaz y coloca las demás páginas en una tarjeta deslizable abajo';

  @override
  String get uiLayoutClassic => 'Diseño clásico (1.0)';

  @override
  String get uiLayoutClassicDesc =>
      'Barra lateral en pantallas anchas y navegación inferior en las estrechas, igual que antes';

  @override
  String get uiLayoutSheet => 'Mapa como base (2.0)';

  @override
  String get uiLayoutSheetDesc =>
      'El mapa ocupa toda la pantalla; estaciones / mensajes / paquetes / ajustes van en una tarjeta deslizable abajo: desliza hacia arriba o toca el asa para expandirla';

  @override
  String get uiLayoutHint =>
      'Se aplica al instante; cada diseño conserva sus propios ajustes. Los controles del mapa suben solos al plegarse la tarjeta';

  @override
  String get linkNotConnected => 'Sin conexión';

  @override
  String get linkTapForSettings => 'Toca para abrir los ajustes del servidor';

  @override
  String get uiMaterialGlassFull => 'Cristal esmerilado intenso';

  @override
  String get uiMaterialGlassFullDesc =>
      'Lo más transparente y con más desenfoque, **incluidos los widgets pequeños** (botones del mapa, leyenda, avisos): el aspecto más marcado y también el más exigente para la GPU';

  @override
  String get posAccuracy => 'Precisión de la posición';

  @override
  String get locationStill => 'Estacionario';

  @override
  String get dataSourceAudioShort => 'Audio';

  @override
  String get historyTracks => 'Historial de rutas';

  @override
  String get historyTracksDesc =>
      'Registra tu velocidad y distancia por día, guardadas en este dispositivo';

  @override
  String get historyEmpty =>
      'Aún no hay historial de rutas. Se registrará automáticamente al posicionarte y moverte.';

  @override
  String get historyTotalDistance => 'Distancia total';

  @override
  String get historyMaxSpeed => 'Velocidad máx.';

  @override
  String get historyMovingTime => 'Tiempo en movimiento';

  @override
  String get historyPoints => 'Puntos';

  @override
  String get historyClearDay => 'Eliminar este día';

  @override
  String get historyCleared => 'Día eliminado';

  @override
  String get historyClearAll => 'Borrar todo el historial';

  @override
  String get historyClearAllConfirm =>
      '¿Borrar todo el historial de rutas? No se puede deshacer.';

  @override
  String get historyClearedAll => 'Historial borrado por completo';

  @override
  String get sensorAssist => 'Posicionamiento con sensores';

  @override
  String get sensorAssistDesc =>
      'Usa el acelerómetro para saber si te mueves de verdad y la brújula para corregir el rumbo a baja velocidad, para puntos de ruta más precisos (solo Android).';

  @override
  String get historyTapDay => 'Toca un día para ver el mapa y su reproducción';

  @override
  String get historyPlay => 'Reproducir';

  @override
  String get historyPause => 'Pausar';

  @override
  String get historyReplay => 'Repetir';

  @override
  String get historyFollow => 'Seguir';

  @override
  String get locationCoarse => 'Posición de red (aproximada)';

  @override
  String get locModeNetHint =>
      'Las posiciones por red pueden desviarse cientos de metros. Para que el marcador no salte, solo se usan si el GPS lleva 5 minutos sin actualizarse; nunca se guardan en la ruta ni el historial, y nunca provocan un informe automático.';

  @override
  String get tierMinDist => 'Distancia (m)';

  @override
  String get tierMinDistHint =>
      'También reporta tras desplazarse esta distancia desde el último envío; 0 = desactivado (solo intervalo)';

  @override
  String orMoveM(String dist) {
    return 'o $dist m';
  }

  @override
  String get tierMinTurn => 'Giro (grados)';

  @override
  String get tierMinTurnHint =>
      'Reporta tras girar este ángulo (10–180); 0 = desactivado. Solo en movimiento (parado, el rumbo es ruido)';

  @override
  String orTurnDeg(String deg) {
    return 'o $deg°';
  }

  @override
  String get inputTapHint => 'Toca para escribir';

  @override
  String get callCommentEmpty => 'Sin definir · toca para escribir';

  @override
  String get noticeTitle => 'Avisos';

  @override
  String get noticeEmpty => 'Sin avisos por ahora';

  @override
  String get noticeLoading => 'Cargando…';

  @override
  String get noticeReadMore => 'Leer más';

  @override
  String noticeCached(String ago) {
    return 'En caché · $ago';
  }

  @override
  String noticeOfflineCache(String time) {
    return 'Copia sin conexión · $time (se actualiza al recuperar la red)';
  }

  @override
  String get timeJustNow => 'ahora mismo';

  @override
  String get refresh => 'Actualizar';

  @override
  String get noticeEntryDesc => 'Consulta los últimos avisos de la web';

  @override
  String get ossLicenseSection => 'Código abierto y licencia';

  @override
  String get creditsSection => 'Créditos';

  @override
  String get guideTitle => 'Guía de funciones';

  @override
  String get guideGotIt => 'Entendido';

  @override
  String get guideShowAgain => 'Ver esta guía otra vez';

  @override
  String get guideHomeTitle => 'Inicio · mapa y estaciones';

  @override
  String get guideHomeBody =>
      'Toca una estación para ver su ruta y sus datos; el botón inferior envía tu posición (conecta antes).';

  @override
  String get guideImmersiveTitle => 'Mapa inmersivo';

  @override
  String get guideImmersiveBody =>
      'Mapa a pantalla completa: pellizca para ampliar, arrastra para mover, «seguirme» abajo a la izquierda, volver arriba a la izquierda.';

  @override
  String get guideMessagesTitle => 'Mensajes';

  @override
  String get guideMessagesBody =>
      'Escribe un indicativo para chatear; el menú superior derecho crea grupos y envía boletines. ¿Sin respuestas? Comprueba que estás conectado.';

  @override
  String get guideDeviceTitle => 'Dispositivos y fuentes';

  @override
  String get guideDeviceBody =>
      'Elige de dónde vienen los datos (APRS-IS / TNC / tarjeta de sonido) y qué enlace transmite. Empareja el TNC Bluetooth en su subpágina.';

  @override
  String get guideSettingsTitle => 'Ajustes';

  @override
  String get guideSettingsBody =>
      'Ocho categorías: radio, baliza, conexión, pantalla, dispositivos, datos, avanzado, actualización. Los cambios se aplican al momento.';

  @override
  String get guideOfflineMapTitle => 'Mapas sin conexión';

  @override
  String get guideOfflineMapBody =>
      'Selecciona una zona y descarga sus teselas para ver el mapa sin red. Puedes pausar y reanudar.';

  @override
  String get guideLogTitle => 'Registro del sistema';

  @override
  String get guideLogBody =>
      'Aquí se registran los paquetes y los eventos del enlace: es lo primero que hay que mirar si algo falla. Copia todo desde arriba a la derecha.';

  @override
  String get guideBackupTitle => 'Copia y restauración';

  @override
  String get guideBackupBody =>
      'Exporta un archivo de ajustes y restáuralo con un toque en otro dispositivo. Las teselas y la caché de traducción no se incluyen.';

  @override
  String get guideExportAdifTitle => 'Exportar ADIF';

  @override
  String get guideExportAdifBody =>
      'Guarda las estaciones recibidas en un archivo ADIF para tu programa de log, con rango de fechas y modo opcionales.';

  @override
  String get guidePacketsTitle => 'Paquetes';

  @override
  String get guidePacketsBody =>
      'Las tramas originales enviadas y recibidas, útiles para comprobar cómo se interpretó un paquete. Toca una fila para ver el texto completo.';

  @override
  String get guideResetRow => 'Ver otra vez las guías de funciones';

  @override
  String get guideResetTitle => '¿Ver otra vez las guías de funciones?';

  @override
  String get guideResetConfirm =>
      'Se borra el registro de «ya visto» y la tarjeta de ayuda vuelve a aparecer en cada página.';

  @override
  String get guideResetButton => 'Mostrar otra vez';

  @override
  String get guideResetDone => 'Guías de funciones restablecidas';

  @override
  String get guideStationsTitle => 'Lista de estaciones';

  @override
  String get guideStationsBody =>
      'Aquí están todas las estaciones que recibes: busca, ordena y filtra por distancia. La lista y el mapa comparten el mismo filtro.';

  @override
  String get guideTrackHistoryTitle => 'Reproducir recorrido';

  @override
  String get guideTrackHistoryBody =>
      'Reproduce la ruta de una estación en una fecha concreta; arrastra la línea de tiempo para recorrerla.';

  @override
  String get guideThemeTitle => 'Tema e interfaz';

  @override
  String get guideThemeBody =>
      'Cambia colores, imagen de fondo, material y escala de la interfaz; se aplica al momento para comparar.';

  @override
  String get guideTranslateTitle => 'Traducción';

  @override
  String get guideTranslateBody =>
      'Configura el idioma destino y la API para traducir los chats. Sin API no hay traducción; esta página indica qué hace falta.';

  @override
  String get guideAudioTitle => 'TNC por tarjeta de sonido';

  @override
  String get guideAudioBody =>
      'Envía y recibe tramas AFSK por la salida de audio: elige el dispositivo, ajusta volumen y ganancia y usa el tono de prueba antes de conectar.';

  @override
  String get guideTncDeviceTitle => 'TNC Bluetooth';

  @override
  String get guideTncDeviceBody =>
      'Busca y empareja tu TNC Bluetooth y luego elígelo como fuente de datos en la página de enlaces.';

  @override
  String get guidePkwdwplTitle => 'Interfaz Puntos de ruta';

  @override
  String get guidePkwdwplBody =>
      'Lee sentencias de puntos de ruta del equipo por puerto serie (\$PKWDWPL / \$GPWPL): elige el puerto y la velocidad; las estaciones aparecerán en el mapa.';

  @override
  String get guideMoreInSettings =>
      'Puedes volver a verla en Ajustes → Ver otra vez las guías de funciones';

  @override
  String get beaconCoarseFix => 'Posición de red · baliza automática en pausa';

  @override
  String get beaconCoarseHint =>
      'La posición actual viene de la red (aproximada, a menudo cientos de metros) — los informes automáticos están en pausa y se reanudan al volver el GPS. Aún puedes balizar manualmente.';

  @override
  String get locationGarmin => 'Garmin LiveTrack';

  @override
  String get hrCardTitle => 'Frecuencia cardíaca';

  @override
  String get hrCardSubtitle =>
      'Bandas de pecho Bluetooth (servicio HR estándar), opcionalmente con tu baliza';

  @override
  String get hrIncludeInBeacon => 'Enviar pulso en la baliza';

  @override
  String get hrIncludeHint =>
      'Añade HR=nn al comentario de posición (convención APRS habitual; los mapas de terceros lo muestran como comentario). Sin lectura no enviamos HR=0, porque el receptor lo leería como \"pulso 0\" en vez de \"sin medir\".';

  @override
  String hrConnected(Object name) {
    return 'Conectado a $name';
  }

  @override
  String get hrWaitReading => 'Esperando lectura (ajusta la banda)';

  @override
  String get hrSearch => 'Buscar sensores de pulso';

  @override
  String get hrScanning => 'Buscando…';

  @override
  String get hrStopScan => 'Detener búsqueda';

  @override
  String get hrNoDevice =>
      'No se encontró ningún sensor. Comprueba que la banda esté emitiendo y cerca del teléfono.';

  @override
  String get hrConnect => 'Conectar';

  @override
  String get hrDisconnect => 'Desconectar';

  @override
  String get hrForget => 'Olvidar dispositivo';

  @override
  String get hrNotSupported =>
      'El pulso por Bluetooth no está disponible en esta plataforma (disponible en Android / iOS)';

  @override
  String get hrConflictWithTnc =>
      'Ese dispositivo lo usa el enlace Bluetooth de TNC / Puntos de ruta; no puede ser la banda';

  @override
  String get hrStrapHint =>
      'Sirve cualquier banda que emita el servicio HR estándar (0x180D): Polar H10, Garmin HRM. TNC usa Bluetooth clásico y el pulso usa BLE, así que no interfieren.';

  @override
  String get garminCardTitle => 'Garmin LiveTrack';

  @override
  String get garminCardSubtitle =>
      'Trae la actividad de tu reloj Garmin y balízala';

  @override
  String get garminUrlLabel => 'Enlace compartido';

  @override
  String get garminPaste => 'Pegar del portapapeles';

  @override
  String get garminStart => 'Iniciar seguimiento';

  @override
  String get garminStop => 'Detener seguimiento';

  @override
  String get garminRunning => 'Siguiendo';

  @override
  String garminStats(Object n, Object t) {
    return '$n puntos reenviados · última $t';
  }

  @override
  String get garminBadUrl =>
      'El enlace no es válido. Pega la URL completa (con /session/…/token/…)';

  @override
  String get garminNoPoints =>
      'Aún no hay puntos: puede que la actividad acabe de empezar o el enlace haya caducado.';

  @override
  String garminError(Object error) {
    return 'Fallo al obtener: $error';
  }

  @override
  String get garminHowTo =>
      'Cómo obtener el enlace: en la app Garmin Connect abre la actividad → Compartir → elige \"APRSlocus\" (la app registra un destino del sistema) y el enlace llega aquí.';

  @override
  String get garminSharedToast => 'Enlace de Garmin recibido';

  @override
  String get garminOpen => 'Abrir ajustes';

  @override
  String get garminWebUnsupported =>
      'No disponible en la versión web (CORS del navegador); usa la de Android o Windows';

  @override
  String get hrForTncNote =>
      'El pulso usa BLE y el TNC Bluetooth clásico, así que pueden conectarse a la vez';

  @override
  String get garminUrlHint => 'livetrack.garmin.com/session/…/token/…';

  @override
  String get beaconGarminSource => 'Balizando desde Garmin LiveTrack';

  @override
  String beaconGarminNext(String s, String hr) {
    return 'Garmin · $s · ❤$hr';
  }

  @override
  String get posSourceLabel => 'Fuente de posición';

  @override
  String get hrSourceLabel => 'Fuente de pulso';

  @override
  String get ownSourcePhoneGps => 'GPS del teléfono';

  @override
  String positionBeaconDetail(String grid, String detail) {
    return 'Baliza de posición · Cuadrícula $grid · $detail';
  }

  @override
  String beaconAttachedHr(String hr) {
    return 'pulso $hr';
  }

  @override
  String get beaconAttachedNone => 'sin pulso';

  @override
  String get posSourceIdle => 'Sin seguimiento (ubicación desactivada)';

  @override
  String get ownSourceGarminLive => 'Siguiendo (el GPS del teléfono cedió)';

  @override
  String get ownSourceGarminStale =>
      'Enlace configurado, pero Garmin no tiene puntos nuevos';

  @override
  String get ownSourceHrIdle => 'Sin conectar (toca para conectar)';

  @override
  String hrLineHr(String hr) {
    return 'pulso $hr';
  }

  @override
  String get garminShareNoLink =>
      'No se encontró ningún enlace de Garmin LiveTrack';

  @override
  String get hrFromGarmin => 'Pulso desde Garmin LiveTrack (reloj)';

  @override
  String get sourceMovedHint =>
      'Los enlaces de radio (TNC, radio WLAN, audio) se activan en Ajustes → Dispositivos';

  @override
  String get posSourcePrecedence =>
      'Prioridad cuando hay varias fuentes: simulada/manual › módulo GPS externo › Garmin (mientras el reloj tenga datos en vivo) › GPS del teléfono';

  @override
  String posSourceUsing(String src) {
    return 'En uso ahora: $src';
  }

  @override
  String get posSrcSim => 'simulada/manual';

  @override
  String get posSrcGarmin => 'Garmin LiveTrack';

  @override
  String get posSrcPhone => 'GPS del teléfono';

  @override
  String get posSrcNone => 'sin posición';

  @override
  String get garminNotStarted => 'Sin seguimiento';

  @override
  String get garminAutoFilled => 'Enlace rellenado automáticamente';

  @override
  String get garminLinkOk => 'Enlace válido';

  @override
  String get beaconForceCoarse =>
      'Balizar también con posición de red (gruesa)';

  @override
  String get beaconForceCoarseHint =>
      'Desactivado por defecto: la posición de red (celda / Wi-Fi) suele fallar cientos de metros, así que balizarla anuncia una coordenada errónea a todos. Actívalo solo si el dispositivo no tiene GPS (tableta, solo red). El mapa y la traza siguen filtrando los puntos gruesos como siempre, así que no se vuelven inestables. El \"balizar ahora\" manual no se ve afectado.';

  @override
  String beaconCoarseForced(String s) {
    return 'Posición de red (gruesa) · $s';
  }

  @override
  String get beaconCoarseForcedNote => 'Balizando con posición de red (gruesa)';

  @override
  String get advancedMenu => 'Avanzado';

  @override
  String get aprsStatus => 'Paquete de estado independiente';

  @override
  String get aprsStatusHint =>
      'Esto envia un paquete de estado independiente (empieza por `>`, sin coordenadas y sin moverte en aprs.fi): un tipo de paquete APRS distinto del comentario de arriba. Si se deja vacio se envia la trama de presencia integrada de APRSlocus.';

  @override
  String get beaconAltLabel => 'Altitud (m, vacio = usar la posicion)';

  @override
  String get beaconAltNone => 'Se envia con la posicion · aun sin altitud';

  @override
  String get beaconAltTip =>
      'Al rellenarlo se usa esta altitud manual (mas fiable: en telefonos sin barometro, en interiores o con posicionamiento solo de red la altitud GPS suele ser inservible). Si se deja vacio se usa la de la posicion. Se codifica como seis digitos de pies en la extension /A=. Es la altitud de la estacion, distinta de la altura de antena PHG de abajo.';

  @override
  String get beaconAltWillSend => 'Se enviara:';

  @override
  String get beaconAntHeightLabel => 'Altura de antena (pies)';

  @override
  String get beaconGainLabel => 'Ganancia (dB)';

  @override
  String beaconPhgPreview(String phg) {
    return 'El paquete incluira: $phg';
  }

  @override
  String get beaconPhgTip =>
      'Potencia, altura de antena y ganancia comparten una extension PHG: al rellenar cualquiera se codifican y envian las tres (la norma lo define como un campo fijo de 7 bytes). La potencia toma el escalon mayor que no supere el valor real: 25 W informa 25, y 30 W tambien, porque sobreinformar infla tu circulo de cobertura. La altura de antena se mide sobre el terreno medio local, una magnitud distinta de la altitud /A= que se envia automaticamente arriba.';

  @override
  String get beaconPhgOverrideHint =>
      'Al configurar PHG, la velocidad y el rumbo (azimut) del paquete de posición se sustituyen por PHG y no se muestran.';

  @override
  String get phgTitle => 'Antena PHG';

  @override
  String get phgPower => 'Potencia';

  @override
  String get phgHeight => 'Altura';

  @override
  String get phgGain => 'Ganancia';

  @override
  String get phgDirection => 'Dirección';

  @override
  String get phgOmni => 'Omni';

  @override
  String get beaconPowerLabel => 'Potencia (W)';

  @override
  String get txButton => 'Transmitir';

  @override
  String get txPartPosition => 'paquete de posicion';

  @override
  String get txPartStatus => 'paquete de estado';

  @override
  String txSent(String parts) {
    return 'Transmitido: $parts';
  }

  @override
  String txNoFixKeptStatus(String parts) {
    return 'Enviado: $parts (sin posición todavía: el paquete de posición con PHG no se envió)';
  }

  @override
  String connStatusSent(String call) {
    return 'Conectado · paquete de estado enviado ($call)';
  }

  @override
  String connTncStatusSent(String arg) {
    return 'TNC conectado · paquete de estado enviado ($arg)';
  }

  @override
  String connAudioStatusSent(String call) {
    return 'Enviado por audio · paquete de estado enviado ($call)';
  }

  @override
  String get codeContribution => 'Contribución de código';

  @override
  String get historyCharts => 'Gráficas';

  @override
  String get historyChartsShow => 'Mostrar gráficas';

  @override
  String get historyChartsHide => 'Ocultar gráficas';

  @override
  String get historyChartHr => 'Frecuencia cardíaca';

  @override
  String get historyChartSpeed => 'Velocidad';

  @override
  String get historyChartDist => 'Distancia';

  @override
  String get audioOutDevice => 'Dispositivo de reproducción';

  @override
  String get audioInDevice => 'Dispositivo de captura';

  @override
  String get audioDeviceDefault => 'Predeterminado del sistema';

  @override
  String get audioDeviceHint =>
      'Guardado. Reconecta el enlace de audio para aplicarlo.';

  @override
  String get tncTxSerial => 'Puerto serie de TX';

  @override
  String get tncTxSerialDefault => 'Igual que RX';

  @override
  String get tncTxSerialHint =>
      'Guardado. Por defecto TX comparte el puerto de RX; usar otro puerto evita que dos descriptores compitan por un COM en Windows.';

  @override
  String get beaconBarStyle => 'Barra de estado del beacon';

  @override
  String get beaconBarClassic => 'Clásica';

  @override
  String get beaconBarDetailedOption => 'Detallada';

  @override
  String get beaconBarStyleTip =>
      'Clásica: una línea (estado + enviar ahora). Detallada: una línea extra con el nivel activo, los segundos restantes, los metros que faltan para el disparo por distancia y los grados para el de giro (se actualiza cada segundo).';

  @override
  String get beaconBarTierNetwork => 'Posición por red · intervalo fijo';

  @override
  String get beaconBarTierSmart => 'Nivel inteligente';

  @override
  String beaconBarTierSmartFrom(String speed) {
    return 'Nivel inteligente · ≥$speed km/h';
  }

  @override
  String get beaconBarTierFixed => 'Intervalo fijo';

  @override
  String beaconBarTimeLeft(String time) {
    return 'Tiempo $time';
  }

  @override
  String beaconBarDistLeft(String dist) {
    return 'Distancia $dist';
  }

  @override
  String beaconBarTurnLeft(String cur, String need) {
    return 'Giro $cur° / $need°';
  }

  @override
  String beaconBarTurnLowSpeed(String speed) {
    return 'Giro en espera · requiere ≥$speed km/h';
  }

  @override
  String beaconBarTurnWait(String time) {
    return 'Giro en espera · listo en $time';
  }

  @override
  String get netSymbol => 'Icono de estación con posición por red';

  @override
  String get netSymbolHint =>
      'Las posiciones por red pueden desviarse cientos de metros o kilómetros; un icono distinto deja claro que la posición vino de la red. Por defecto sigue tu símbolo.';

  @override
  String get netSymbolFollow => 'Seguir mi símbolo';

  @override
  String get extGpsStandby =>
      'Poner en espera el GPS del teléfono mientras hay un GPS externo';

  @override
  String get extGpsStandbyTip =>
      'Mientras un GPS externo (Garmin LiveTrack) envía datos, se detiene la ubicación del teléfono para ahorrar batería; cuando deja de llegar, el GPS del teléfono vuelve automáticamente y la barra de estado y el registro lo indican. Desactivarlo no puede dar una posición errónea: el origen externo ya tiene prioridad.';

  @override
  String get sponsorEntry => 'Patrocinadores y agradecimientos';

  @override
  String get sponsorEntryDesc =>
      'La lista y cómo apoyar (los servidores y el tráfico de mapas dependen de ello)';

  @override
  String get connectingGitHub => 'Conectando con GitHub';

  @override
  String get expandNotes => 'Mostrar todo';

  @override
  String get collapseNotes => 'Contraer';

  @override
  String get hrAlarmCard => 'Alarma de frecuencia cardíaca';

  @override
  String get hrAlarmCardSub =>
      'Avisa cuando la lectura sale de rango; llamar o pedir ayuda a estaciones cercanas con un toque';

  @override
  String get hrAlarmEnabled => 'Activar la alarma';

  @override
  String get hrAlarmEnabledTip =>
      'Solo avisa, nunca actúa por ti: llamar y pedir ayuda requieren tu toque (una falsa alarma cuesta mucho más que una omitida). Solo se juzgan lecturas en vivo; una lectura antigua no la dispara.';

  @override
  String get hrAlarmHighLabel => 'Límite superior (bpm)';

  @override
  String get hrAlarmHighTip =>
      'Se dispara al alcanzar o superar este valor (80–240). Es \"claramente anormal\", no una zona de entrenamiento; no lo bajes de 150 para ejercicio normal.';

  @override
  String get hrAlarmLowLabel => 'Límite inferior (bpm)';

  @override
  String get hrAlarmLowTip =>
      'Se dispara al alcanzar o bajar de este valor (20–100). Si tu frecuencia en reposo es naturalmente baja, consulta a un médico antes de cambiarlo.';

  @override
  String get hrAlarmTelLabel => 'Número de emergencia';

  @override
  String get hrAlarmTelTip =>
      'El número que se marca desde la alarma; por defecto 120. Cámbialo a 112 o al de un compañero según necesites.';

  @override
  String get hrAlarmTitle => 'Frecuencia cardíaca anormal';

  @override
  String hrAlarmBody(String bpm, String low, String high) {
    return 'La frecuencia $bpm bpm está fuera de tu rango $low–$high.\n\nSi te sientes mal, llama ya a emergencias. También puedes enviar un mensaje de ayuda a las estaciones en 100 km.';
  }

  @override
  String get hrAlarmDismiss => 'Estoy bien';

  @override
  String get hrAlarmCall => 'Llamar a emergencias';

  @override
  String get hrAlarmSendNearby => 'Pedir ayuda a estaciones cercanas';

  @override
  String get hrAlarmNoDialer => 'Este dispositivo no puede llamar';

  @override
  String get hrAlarmNoNearby => 'No hay estaciones conocidas en 100 km';

  @override
  String get hrAlarmSendConfirmTitle => '¿Enviar la petición?';

  @override
  String hrAlarmSendConfirmBody(String n, String calls) {
    return 'Se enviará un mensaje a cada una de las $n estaciones más cercanas:\n$calls\n\nAparecerán en sus dispositivos; confirma antes de enviar.';
  }

  @override
  String hrAlarmSent(String n) {
    return 'Petición de ayuda enviada a $n estación(es)';
  }

  @override
  String hrAlarmNotif(String bpm) {
    return 'FC anormal $bpm bpm';
  }

  @override
  String get locExtGpsActive =>
      'GPS externo activo · GPS del teléfono en espera';

  @override
  String get locExtGpsLost => 'GPS externo perdido · usando el del teléfono';

  @override
  String get locPhoneGpsActive => 'El GPS del teléfono tomó el control';

  @override
  String get linkNoServer => 'Aún no hay servidor · toca para configurarlo';

  @override
  String get linkNoPasscode => 'Aún no hay código · toca para configurarlo';

  @override
  String get lifeGuard => 'Guardián vital';

  @override
  String get lifeGuardSubtitle => 'Alarma de frecuencia cardíaca y ayuda';

  @override
  String get lifeGuardEntryDesc =>
      'Avisa si la frecuencia es anormal, llama a emergencias, pide ayuda a estaciones cercanas';

  @override
  String get lifeGuardBeta => 'Beta';

  @override
  String get lifeGuardIntroTitle => 'Qué es esto';

  @override
  String get lifeGuardIntroBody =>
      'Con un dispositivo de frecuencia cardíaca externo conectado (banda BLE o Garmin LiveTrack), una lectura fuera de tus límites muestra una alarma y una notificación. Ofrece dos caminos: llamar a emergencias o enviar un mensaje de ayuda a estaciones cercanas.\n\nSolo avisa, nunca actúa por ti: llamar y pedir ayuda requieren tu toque. El coste de una falsa alarma es asimétrico: callar solo pierde un aviso, mientras que una llamada de socorro automática moviliza a personas.';

  @override
  String get lifeGuardCondTitle => 'Requisitos';

  @override
  String get lifeGuardCondSubtitle => 'Solo estas condiciones lo activan';

  @override
  String get lifeGuardCondBody =>
      '① el interruptor de arriba está activo; ② hay un dispositivo externo conectado y enviando datos; ③ la lectura alcanza o cruza tus límites; ④ han pasado más de 3 minutos desde la última alarma.\n\nUna lectura antigua no la activa (se borra al desconectarse la banda o al parar LiveTrack), y la alarma se retira sola cuando la lectura vuelve a la normalidad.';

  @override
  String get lifeGuardNearbyNote =>
      '\"Pedir ayuda a estaciones cercanas\" solo se lanza a mano desde el diálogo de alarma: las 5 estaciones más cercanas en 100 km reciben un mensaje corto (`SOS HR=… posición`), con una confirmación más antes de enviar. Nunca emite de forma automática ni decide por ti.';

  @override
  String get lifeGuardMovedHint => 'Se movió a Ajustes → Guardián vital';

  @override
  String get hrAlarmCurrent => 'Activo ahora';

  @override
  String get hrAlarmRangeNote =>
      'Rangos aceptados: superior 80–240, inferior 20–100. Son líneas de \"claramente anormal\", no zonas de entrenamiento; no pongas el límite superior por debajo de 150 para ejercicio normal.';

  @override
  String get beaconIncludeSteps => 'Pasos';

  @override
  String get stepsTodayLabel => 'Pasos de hoy';

  @override
  String stepsCount(String n) {
    return '$n pasos';
  }

  @override
  String get stepsUnsupported => 'Este dispositivo no tiene podómetro';

  @override
  String get stepsNeedPermission => 'Falta permiso';

  @override
  String get stepsGrant => 'Conceder permiso de actividad';

  @override
  String get stepsGranted => 'Concedido: contando pasos';

  @override
  String get stepsDenied => 'Sin permiso: no hay pasos';

  @override
  String get stepsHint =>
      'Los pasos vienen del podómetro del teléfono (conteo por hardware, más preciso que estimarlos con el acelerómetro). Pueden enviarse con el beacon (`STEPS=`), y otros usuarios de APRSlocus te verán en la clasificación de actividad.';

  @override
  String get sportRank => 'Clasificación de actividad';

  @override
  String get sportRankDesc =>
      'Clasificación de pasos de hoy (según STEPS= en los beacons)';

  @override
  String get sportRankToday => 'Hoy';

  @override
  String get sportRankEmpty =>
      'Hoy no se ha recibido ningún beacon de APRSlocus con pasos.';

  @override
  String get sportRankNote =>
      '**Qué clasifica esto realmente**: solo lo que **este dispositivo ha recibido** (el filtro de APRS-IS y tu alcance de RF deciden a quién ves), y solo las estaciones que **activaron \"pasos\" en su beacon**. Es una clasificación de los vecinos que oyes, no de toda la red. Tu propia fila viene del podómetro del teléfono.';

  @override
  String get sportRankNoSteps => 'Sin pasos';

  @override
  String get sportRankMe => 'Yo';

  @override
  String get sportRankEntryDesc =>
      'Clasificación de pasos de hoy (solo lo recibido por este dispositivo)';

  @override
  String get sportRankGateTitle => 'Comparte lo tuyo para ver lo demás';

  @override
  String get sportRankGateSubtitle => 'Es una clasificación mutua';

  @override
  String get sportRankGateBody =>
      'Cada número de aquí lo **envió otra persona** (el campo `STEPS=` de su comentario de beacon). Quien solo escucha obtiene los pasos de los demás sin aportar los suyos, así que es mutuo: **activa tu envío y verás lo que enviaron los demás.**';

  @override
  String get sportRankGateWhatSent =>
      'Qué se envía al activarlo: un campo extra `STEPS=<hoy>` en el comentario del beacon (no estándar, de la familia de `TRV:`/`ODO:`; solo se envía si hay pasos reales). Solo lo entienden otros usuarios de APRSlocus.';

  @override
  String get sportRankGateEnable => 'Activar envío y ver la tabla';

  @override
  String get downloadAlreadyRunning => 'Ya hay una descarga en curso';

  @override
  String get downloadCancel => 'Cancelar descarga';

  @override
  String get downloadCanceled => 'Descarga cancelada';

  @override
  String get downloadBackgroundHint =>
      'Puedes salir de esta página o poner la app en segundo plano: la descarga continúa (el progreso también aparece en la notificación). Se detiene si el sistema mata el proceso.';

  @override
  String notifUpdateDownload(String tag, String pct) {
    return 'Descargando actualización $tag · $pct%';
  }

  @override
  String get notifUpdateReady =>
      'Actualización descargada · abre la página de actualización';

  @override
  String get notifUpdateFailed => 'Fallo al descargar la actualización';

  @override
  String get sportRankGateNoSensor =>
      'Este dispositivo no tiene podómetro, así que activarlo **no enviará pasos reales** (no hay ninguno que enviar). Solo desbloquea la tabla: ves a los demás porque aceptaste la misma regla mutua.';

  @override
  String get stepsWaiting => 'Esperando datos de pasos · da unos pasos';

  @override
  String get crashCard => 'Detección de choque y caída';

  @override
  String get crashCardSub =>
      'Se juzga con el acelerómetro del teléfono y avisa al detectarlo (beta)';

  @override
  String get crashEnabled => 'Activar avisos de choque/caída';

  @override
  String get crashHowItWorks =>
      'Hay dos criterios. Una **caída** necesita ① una caída libre previa (ingravidez — aceleración total cercana a 0), ② un impacto de aterrizaje y ③ ~12 s sin movimiento después. Un **choque** no tiene ingravidez en que apoyarse, así que exige un impacto **mucho más fuerte** (unas dos veces el umbral de sensibilidad) y la misma quietud de ~12 s.\n\n¿Por qué tanto? Con un solo pico, **dejar el teléfono un poco fuerte, un badén, sacudirlo** cuentan todos, y una alerta que suena varias veces al día es una que nadie mira. Separar «caída (con ingravidez)» de «choque (sin ingravidez, más fuerte)» es justo lo que evita que acciones cotidianas como dejar el teléfono la disparen. El coste es que **una colisión leve no avisa** — esta función apunta a «la persona ya no puede moverse», no a «hubo un impacto».';

  @override
  String get crashNoSensor =>
      'Este dispositivo no tiene acelerómetro; no se puede detectar';

  @override
  String get crashPending => 'Impacto detectado — observando';

  @override
  String get crashFalsePositive =>
      '**Puede dar falsas alarmas**: pasar un badén y luego estar quieto 12 segundos (en un semáforo) cumple ambas etapas. El primer botón del aviso es \"Estoy bien\": descártalo y nada más se ve afectado.';

  @override
  String get crashAlarmTitle => 'Posible choque o caída detectado';

  @override
  String get crashAlarmBody =>
      'El teléfono detectó un impacto fuerte y no ha habido movimiento claro durante unos 12 segundos.\n\nSi estás bien, pulsa «Estoy bien». Si te encuentras mal o no puedes moverte, llama ya a emergencias, o envía un mensaje de ayuda a las estaciones en 100 km.\n\n**Esto es un juicio heurístico, no detección de choques de nivel ingenieril**.';

  @override
  String get crashNotif => 'Guardián vital: posible choque';

  @override
  String get icomLanTitle => 'IC-705 Wi-Fi (radio direct)';

  @override
  String get icomLanEnable => 'Enable IC-705 LAN link';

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
      'Enable remote control in the radio WLAN settings, set the Network User name/password, and keep the phone on the same subnet. IC-705 LAN audio is fixed at 12000 Hz.';

  @override
  String get codeContributionIcomLan => 'IC-705 radio link';

  @override
  String get honorCelebrateTitle => 'Nueva distinción desbloqueada';

  @override
  String get honorCelebrateOk => 'Genial';

  @override
  String confirmSendToGroup(String group) {
    return '¿Enviar a $group?';
  }

  @override
  String confirmInviteMember(String call) {
    return '¿Invitar a $call al chat grupal?';
  }

  @override
  String confirmCreateGroup(int n) {
    return '¿Crear el grupo e invitar a $n miembro(s)?';
  }

  @override
  String get choosePackage => 'Elegir paquete';

  @override
  String get pkgRecommended => 'Recomendado';

  @override
  String get choosePackageHint =>
      'El paquete de 64 bits sirve para casi todos los teléfonos (es el que descarga la actualización integrada); _armeabi-v7a es para equipos antiguos de 32 bits; _x86_64 solo para emuladores / Chromebooks. Toca una fila para abrir la descarga de ese paquete.';

  @override
  String get lifeGuardStrongHint =>
      'Las alarmas también emiten una **notificación de sistema de alta prioridad** (sonido / vibración / aviso en pantalla de bloqueo), no solo un diálogo dentro de la app: un diálogo es invisible con el teléfono en el bolsillo. Permite las notificaciones de la app y mantén este canal fuera de No molestar.';

  @override
  String get crashSensitivity => 'Sensibilidad de detección';

  @override
  String get crashSensGentle => 'Sensible';

  @override
  String get crashSensStandard => 'Estándar';

  @override
  String get crashSensFirm => 'Firme';

  @override
  String get crashSensHint =>
      'La sensibilidad decide qué impacto cuenta: una caída usa este umbral, un choque exige unas dos veces más. En bici con el teléfono en el bolsillo usa Firme; igual con soporte de manillar. Por defecto, Estándar. La sensibilidad solo afecta a la **detección** (qué impacto cuenta), no a lo que hace la alerta.';

  @override
  String get crashFallAlarmTitle => 'Posible caída detectada';

  @override
  String get crashFallAlarmBody =>
      'El teléfono cayó libremente, luego recibió un impacto de aterrizaje y desde entonces no muestra movimiento claro durante unos 12 segundos — la firma de aceleración típica de una caída.\n\nSi estás bien, pulsa «Estoy bien». Si te encuentras mal o no puedes moverte, llama ya a emergencias, o envía un mensaje de ayuda a las estaciones en 100 km.\n\n**Esto es un juicio heurístico, no detección de nivel ingenieril**.';

  @override
  String get crashKindHint =>
      'Distingue un **choque** de una **caída**: una caída casi siempre empieza con una caída libre (ingravidez — aceleración total cercana a 0) antes del impacto de aterrizaje, mientras que un choque de vehículo no. La regla es: con ingravidez, «caída» (usa el umbral de sensibilidad); sin ella, «choque» y exige un impacto de unas dos veces el umbral (así acciones como dejar el teléfono no se disparan). Esto solo hace más preciso el texto: ambos se tratan igual (estoy bien / llamar / pedir ayuda).';

  @override
  String get stationRetention => 'Retención de estaciones (días)';

  @override
  String get stationRetentionTip =>
      'Las estaciones sin recibir durante más de estos días se eliminan automáticamente al iniciar. 0 = desactivado (la limpieza manual sigue disponible). Los favoritos, los contactos manuales y tu propia estación nunca se eliminan.';

  @override
  String get pruneOldData => 'Limpiar estaciones obsoletas';

  @override
  String get pruneOldDataDesc =>
      'Elimina las estaciones sin recibir desde hace tiempo y conserva las útiles';

  @override
  String get pruneHint =>
      'Solo se eliminan estaciones normales; los favoritos y contactos manuales se conservan. No se puede deshacer.';

  @override
  String get pruneNone => 'No hay nada que limpiar';

  @override
  String pruneConfirm(String n, String m) {
    return 'Se eliminarán $m estación(es) sin recibir en $n días (los favoritos / contactos manuales se conservan). No se puede deshacer.';
  }

  @override
  String pruneDone(String n) {
    return 'Se eliminaron $n estación(es) obsoletas';
  }

  @override
  String get retentionOff =>
      'La limpieza automática está desactivada (retención 0); limpia manualmente o define un número de días primero';

  @override
  String prunePreview(String n) {
    return 'Se eliminarán $n';
  }

  @override
  String nDays(String n) {
    return '$n días';
  }

  @override
  String get retentionDaysOff => 'Desactivado (sin limpieza automática)';

  @override
  String get pruneWithin => 'Limpiar estaciones anteriores a';

  @override
  String get pruneWithinTip =>
      'Días que usa la limpieza manual, **independientes** de la retención automática de arriba: solo se eliminan las estaciones normales sin recibir durante esos días.';

  @override
  String get prunePickDays => 'Elige primero un número de días';

  @override
  String get factoryReset => 'Borrar todos los datos y reiniciar';

  @override
  String get factoryResetDesc =>
      'Borra también el indicativo y todos los ajustes, y reinicia el asistente inicial';

  @override
  String get factoryResetIntro =>
      'Restaura la app al estado de recién instalada:';

  @override
  String get factoryResetCallsign => 'Indicativo y SSID';

  @override
  String get factoryResetSettings =>
      'Todos los ajustes: servidor, baliza, interfaz, etc.';

  @override
  String get factoryResetWarn =>
      'No se puede deshacer y el asistente inicial volverá a ejecutarse. Exporta antes una copia de seguridad.';

  @override
  String get factoryResetButton => 'Borrar todo y reiniciar';

  @override
  String get factoryResetConfirm =>
      'Se borrarán **todos los ajustes** (indicativo, servidor, baliza, interfaz) y **todos los datos** (estaciones, mensajes, registros, trazas), y se reiniciará el asistente inicial. **No se puede deshacer**. ¿Continuar?';

  @override
  String get reportActions => 'Reportar';

  @override
  String get reportNow => 'Reportar ahora';

  @override
  String get reportAutoStart => 'Iniciar auto';

  @override
  String get reportAutoStop => 'Detener auto';

  @override
  String get reportTagAuto => 'AUTO';

  @override
  String get reportTagOnce => 'ÚNICA';

  @override
  String get reportStatusAuto => 'Reporte automático';

  @override
  String get reportStatusOnce => 'Reporte único';

  @override
  String get reportToggleHint =>
      'Toca para cambiar: Auto = transmite por intervalo / distancia / giro; Única = solo al pulsar «Reportar ahora». En ambos puedes enviar una manual.';

  @override
  String get reportRfEnabledToast =>
      'Baliza RF activada: reporte automático iniciado';

  @override
  String get reportEnabledToast => 'Reporte automático activado';

  @override
  String get reportDisabledToast =>
      'Reporte automático desactivado: solo única';

  @override
  String get autoReportEntryHint =>
      'Puedes cambiarlo en cualquier momento desde la pantalla principal: toca el botón «AUTO / ÚNICA» del mapa (abajo-izquierda / barra inferior) para alternar, y «Reportar ahora» para enviar ya.';

  @override
  String backupTracks(int n) {
    return 'Incluye $n días de historial de rutas';
  }

  @override
  String get sendPositionBeacon => 'Transmitir baliza de posición';

  @override
  String get strategyMap => 'Mapa táctico';

  @override
  String get strategyMapHint =>
      'Comparte puntos, rutas y puntos de reunión con tu grupo mediante mensajes APRS';

  @override
  String get strategyPickGroup => 'Elegir grupo';

  @override
  String get strategyNeedGroup => 'Únete o elige un grupo primero';

  @override
  String get strategyNoGroup => 'Únete a un grupo para usar el mapa táctico';

  @override
  String get strategyAddPoint => 'Punto';

  @override
  String get strategyAddLine => 'Línea';

  @override
  String get strategyAddCircle => 'Círculo';

  @override
  String get strategyAddRally => 'Punto de reunión';

  @override
  String get strategyNavigate => 'Navegar';

  @override
  String get strategyEditInfo => 'Editar datos';

  @override
  String get strategyDeleteItem => 'Eliminar';

  @override
  String get strategyClearAll => 'Vaciar capa';

  @override
  String get strategyClearConfirm =>
      '¿Vaciar todos los puntos, rutas y puntos de reunión compartidos del grupo? Se sincroniza con todo el equipo.';

  @override
  String get strategyLabel => 'Nombre';

  @override
  String get strategyLabelHint => 'Pon un nombre a este punto (opcional)';

  @override
  String get strategyRadius => 'Radio (m)';

  @override
  String get strategyRadiusHint => 'Radio en metros, p. ej. 800';

  @override
  String get strategySend => 'Compartir';

  @override
  String get strategyShared => 'Compartido al grupo';

  @override
  String get strategyEmpty =>
      'La capa está vacía: usa las herramientas de abajo para poner un punto o un punto de reunión';

  @override
  String get strategySnapshot => 'Sincronizar';

  @override
  String get strategyLineHint =>
      'Toca puntos en el mapa (mínimo 2), pulsa Listo para terminar';

  @override
  String get strategyNeedTwoPoints => 'Una línea necesita al menos dos puntos';

  @override
  String strategyItemOf(String call) {
    return 'Compartido por $call';
  }

  @override
  String get strategyPan => 'Mover';

  @override
  String get strategySendFailed =>
      'Mostrado localmente, pero no enviado (revisa la conexión)';

  @override
  String get strategyTeammates => 'Posición de compañeros';

  @override
  String strategyTeammateOf(String call) {
    return 'Posición de $call';
  }

  @override
  String get strategyColor => 'Color';

  @override
  String get strategyColorDefault => 'Predeterminado';

  @override
  String get strategySeeInMap => 'Toca para ver en el mapa estratégico';

  @override
  String strategySharedItem(String call, String kind) {
    return '$call compartió un $kind';
  }

  @override
  String get strategyRetry => 'Reenviar sin confirmar';

  @override
  String get strategyRetryAll => 'Reenviar todo';

  @override
  String strategyAckPending(int n) {
    return '$n trama(s) sin confirmar: reenvía si se perdieron por RF';
  }

  @override
  String get strategyAckOk => 'Un compañero confirmó la recepción';

  @override
  String get strategyRetryNone => 'Nada sin confirmar';

  @override
  String get groupRfNotice =>
      'Modo RF: el chat de grupo y las tramas de estrategia se emiten por difusión; los compañeros que escuchan el mismo canal las reciben. Las tramas requieren acuse de recibo; reenvíalas si se pierden.';

  @override
  String get chatNeedConnect =>
      'Sin conexión al servidor: no se puede enviar. Conecta primero una fuente de datos.';

  @override
  String strategyUpdatedItem(String call, String kind) {
    return '$call actualizó un $kind';
  }

  @override
  String strategyDeletedItem(String call, String kind) {
    return '$call eliminó un $kind';
  }

  @override
  String strategyClearedMsg(String call) {
    return '$call vació la capa compartida';
  }

  @override
  String get sendLocation => 'Enviar ubicación';

  @override
  String get needFixToSendLocation =>
      'Aún sin posición: no se puede enviar la ubicación';

  @override
  String get msgLocation => 'Ubicación';

  @override
  String get locationTapToView => 'Toca para ver en el mapa';

  @override
  String get locationPickTitle => 'Elige un punto para enviar';

  @override
  String get locationPickHint => 'Toca el mapa para elegir la coordenada';

  @override
  String get locationMyPos => 'Mi posición';

  @override
  String locationSendTo(String call) {
    return 'Enviar a $call';
  }

  @override
  String get chatMore => 'Más';

  @override
  String get stationTapToView => 'Toca para ver la estación';

  @override
  String get locationPickStations => 'Elegir estación';

  @override
  String get locationSearchHint => 'Buscar indicativo / alias';

  @override
  String get locationNoStation => 'Ninguna estación coincide';

  @override
  String get locationPrevPage => 'Ant.';

  @override
  String get locationNextPage => 'Sig.';

  @override
  String get shareStation => 'Compartir estación';

  @override
  String get shareStationPick => '¿A qué chat enviar?';

  @override
  String shareStationSent(String call) {
    return '$call compartida';
  }

  @override
  String locationPageInfo(String n, String m) {
    return 'Página $n / $m';
  }

  @override
  String get packetSource => 'Origen';

  @override
  String get packetSrcLocal => 'Local';

  @override
  String get packetSrcAprsIs => 'APRS-IS';

  @override
  String get packetSrcTnc => 'TNC';

  @override
  String get packetSrcAudio => 'Tarjeta de sonido';

  @override
  String get packetSrcK10 => 'K10';

  @override
  String get packetSrcK10History => 'Historial K10';

  @override
  String get packetSrcPkwdwpl => 'Kenwood';

  @override
  String get audioTxAmplitude => 'Amplitud de salida (0.05–1.0)';

  @override
  String get audioTxAmplitudeTip =>
      'Amplitud relativa de la onda TX. El recorte (≥99%) genera armónicos y destruye el espectro FSK; un nivel muy bajo deja al receptor sin SNR. El valor 0.6 deja ~4 dB de margen; empieza en 0.5–0.7 hacia un equipo y observa el pico en el diagnóstico de TX.';

  @override
  String get audioTxSourceRow => 'Fuente TX';

  @override
  String get audioTxSourceYes => 'Este enlace';

  @override
  String audioTxNotSourceWarn(String src) {
    return 'El enlace de audio está activo, pero no es la fuente TX actual: los mensajes y balizas salen por \"$src\". Para transmitir por audio, selecciónalo como fuente TX en Ajustes → Dispositivos.';
  }

  @override
  String get audioTxPttHint =>
      'El enlace de audio nunca acciona el PTT del equipo: solo reproduce audio AFSK. Para que el equipo transmita de verdad, debe ser el propio equipo quien se active: configúralo en VOX, o usa un cable que accione el PTT desde el puerto de audio/datos. Si el equipo no transmite, revisa esto primero.';

  @override
  String get updateChannelAliyunHint =>
      '⚠️ Lo paga el equipo de desarrollo: úsalo con moderación 🙏';

  @override
  String get connectingAliyun => 'Buscando actualizaciones vía Aliyun OSS ☁️';

  @override
  String get icomAudioSampleRate => 'Frecuencia de muestreo de audio';

  @override
  String get icomAudioFmtValue => '12000 Hz (LPCM 16 bits mono)';

  @override
  String get icomLanHotspotRoutingHint =>
      'Al unirte al punto de acceso de la radio, el tráfico de la radio se ata a esa Wi-Fi y los datos móviles siguen para APRS-IS. Si el sistema toma el punto de acceso como ruta de internet predeterminada, desactiva \"cambio automático de red\" en los ajustes avanzados de esa Wi-Fi.';

  @override
  String get posSrcSpp => 'módulo GPS externo';

  @override
  String get locationExtGps => 'GPS externo (Bluetooth)';

  @override
  String get dataSourceNmeaGps => 'GPS externo (Bluetooth)';

  @override
  String get dataSourceNmeaGpsDesc =>
      'Lee las sentencias de posición NMEA 0183 de un módulo GPS y las usa como posición de este dispositivo (solo recepción)';

  @override
  String get dataSourceNmeaGpsHint =>
      'Este enlace aporta tu propia posición (no los paquetes de otras estaciones): pasa a tener prioridad al conectar, y el GPS del teléfono vuelve a asumir 30 segundos después de que el módulo deje de enviar';

  @override
  String get extGpsDeviceTitle => 'GPS externo';

  @override
  String get extGpsDeviceDesc =>
      'Fuente de posición NMEA 0183 por Bluetooth SPP / K10 Pro BLE (Android) o serie';

  @override
  String get extGpsBindTitle => 'Dispositivo y conexión';

  @override
  String get extGpsBindSubtitle =>
      'Escanea dispositivos emparejados y vincula uno (el permiso de Bluetooth se comparte con los demás enlaces)';

  @override
  String get extGpsTip =>
      'Al conectar, la posición sale primero del módulo (suele ir en el techo o junto a una ventana, así que es más preciso que el teléfono y el reloj); el GPS del teléfono vuelve a asumir 30 segundos después de la última posición.';

  @override
  String get extGpsReadOnly =>
      'Solo recepción: el módulo solo emite posición y nunca transmite';

  @override
  String get extGpsStatTitle => 'Recepción de posición';

  @override
  String extGpsStats(String rx) {
    return '$rx posiciones recibidas';
  }

  @override
  String get extGpsStatNoFix => 'Sentencias válidas sin posición';

  @override
  String get extGpsStatMismatch => 'Discrepancias de suma';

  @override
  String get extGpsStatRejected => 'Sentencias descartadas o inválidas';

  @override
  String get extGpsStatIgnored => 'Otras sentencias NMEA (ignoradas)';

  @override
  String get extGpsSatellites => 'Satélites';

  @override
  String get extGpsAccuracy => 'Precisión';

  @override
  String get extGpsWaitingFix =>
      'Conectado, buscando satélites (aún sin posición utilizable)';

  @override
  String get extGpsSilent =>
      'Conectado pero sin ninguna sentencia (comprueba la alimentación y si otra aplicación ocupa el dispositivo)';

  @override
  String get extGpsLogEmpty => 'Aún no hay registro del GPS externo';

  @override
  String get ownSourceExtGpsLive =>
      'El módulo aporta la posición (el GPS del teléfono se aparta)';

  @override
  String get deviceInUseByOther =>
      'Ya lo usa otro enlace, no se puede vincular dos veces';

  @override
  String get extGpsStrictChecksum =>
      'Suma de verificación estricta (descartar discrepancias)';

  @override
  String get extGpsStrictChecksumTip =>
      'Activado por defecto: un módulo GPS envía sentencias estándar, así que una discrepancia de suma casi siempre significa ruido en la línea: se descarta la sentencia para que un solo byte defectuoso no desvíe la posición. Algunos módulos baratos sí envían una suma incorrecta; desactívalo en ese caso (el contador de descartes y el registro siguen visibles).';

  @override
  String get beaconSppSource => 'Balizando desde GPS externo';

  @override
  String beaconSppNext(String s) {
    return 'GPS externo · $s';
  }

  @override
  String get linkScanAction => 'Buscar dispositivos';

  @override
  String get linkConnectAction => 'Conectar dispositivo';

  @override
  String get linkBoundDevice => 'Dispositivo vinculado';

  @override
  String get linkNotBound => 'Sin dispositivo vinculado';

  @override
  String get linkNoPaired =>
      'No se encontró ningún dispositivo: empareja primero en los ajustes de Bluetooth del sistema, o conecta el cable serie USB (OTG)';

  @override
  String get beaconIncludeSats => 'Satélites';

  @override
  String get beaconSatsNow => 'Satélites ahora';

  @override
  String get beaconSatsHint =>
      'El número de satélites procede de la fuente que está aportando la posición: el GPS del teléfono (Android) o el módulo GPS externo (sentencia GGA). SAT=nn es un campo de comentario no estándar (como STEPS=) que los mapas de terceros solo muestran como texto; si la fuente no lo aporta, no se envía nada en lugar de un cero.';

  @override
  String get extGpsFixTitle => 'Posición actual';

  @override
  String get extGpsFixSubtitle =>
      'La última posición que reportó el módulo: la posición y la antigüedad son los dos datos que conviene mirar aquí';

  @override
  String get extGpsFixAge => 'Última posición';

  @override
  String get extGpsFixType => 'Tipo de posición';

  @override
  String get extGpsFixType2d => 'Posición 2D';

  @override
  String get extGpsFixType3d => 'Posición 3D';

  @override
  String get extGpsFixTypeNoFix => 'Sin posición (según GSA)';

  @override
  String get extGpsFixTypeNone => 'No lo informa (sin GSA)';

  @override
  String get extGpsFixUtc => 'Hora del módulo (UTC)';

  @override
  String get extGpsFixSource => 'Sentencia que lo produjo';

  @override
  String get extGpsFixRaw => 'Última sentencia';

  @override
  String get extGpsFixHint =>
      'La precisión se estima a partir del HDOP (unos HDOP x 5 m), no es una medida; el tipo de posición viene de la sentencia GSA, así que un módulo que solo envía RMC/GGA no tiene esa línea; la hora del módulo viene de los satélites y puede que aún no esté sincronizada.';

  @override
  String get beaconSatsUnknown =>
      'La fuente actual no proporciona el número de satélites: la ubicación por red (celda / Wi-Fi) no tiene satélites, y algunos dispositivos o ROM de Android no informan del dato.';

  @override
  String get lockMapCenter => 'Bloquear el centro del mapa';

  @override
  String get unlockMapCenter => 'Desbloquear el centro del mapa';

  @override
  String get partners => 'Socios';

  @override
  String get partnerAprsnetCnDesc =>
      'El balizamiento no se detiene, el eco no se apaga';

  @override
  String get serverMissing => 'Sin configurar';

  @override
  String get serverMissingWarning =>
      'Falta la dirección del servidor · no se puede conectar a APRS-IS, escribe una antes de conectar';

  @override
  String get historyExportGpx => 'Exportar GPX';

  @override
  String get gpxRangeTitle => 'Elige el intervalo';

  @override
  String get gpxRangeToday => 'Hoy';

  @override
  String get gpxRangeWeek => 'Últimos 7 días';

  @override
  String get gpxRangeMonth => 'Últimos 30 días';

  @override
  String get gpxRangeYear => 'Último año';

  @override
  String get gpxRangeCustom => 'Intervalo personalizado';

  @override
  String get gpxRangeEmpty => 'No hay puntos de traza en este intervalo.';

  @override
  String gpxExported(String days, String points) {
    return 'Exportados $days día(s), $points punto(s)';
  }

  @override
  String get gpxExportFailed =>
      'Falló la exportación: revisa el permiso de almacenamiento o el espacio libre.';

  @override
  String gpxSavedTo(String path) {
    return 'Guardado en: $path';
  }

  @override
  String get permCheckTitle => 'Hay permisos desactivados';

  @override
  String get permCheckLocation =>
      'El permiso de ubicación está desactivado: el mapa no puede mostrar tu posición y no se puede balizar.';

  @override
  String get permCheckNotify =>
      'El permiso de notificaciones está desactivado: no se verán los avisos ni la alarma de vida.';

  @override
  String get searchHistoryTitle => 'Búsquedas recientes';

  @override
  String get serverHistoryTitle => 'Servidores recientes';

  @override
  String get serverAccountTitle => 'Cuenta';

  @override
  String get serverAccountHint => 'La cuenta que te dio el servidor';

  @override
  String get serverPasswordTitle => 'Contraseña';

  @override
  String get serverPasswordHint => 'La contraseña que te dio el servidor';

  @override
  String get serverAccountNote =>
      'Solo servidores como APRSNETCN los necesitan. En un APRS-IS normal déjalos vacíos.';

  @override
  String get acnSyncTitle => 'Sincronizar estaciones 24 h';

  @override
  String get acnSyncLast => 'Última sincronización';

  @override
  String acnSyncDone(String total, String added) {
    return 'El servidor tenía $total estaciones, $added nuevas aquí';
  }

  @override
  String get acnSyncNoAccount =>
      'Rellena la cuenta y la contraseña para sincronizar.';

  @override
  String get stationSource => 'Origen';

  @override
  String get acnCardTitle => 'APRSNETCN SERVER';

  @override
  String get acnCardSubtitle =>
      'Servidor basado en el protocolo APRSNETCN SERVER. Lleva tráfico en los dos sentidos.';

  @override
  String get acnLinkSwitch => 'APRSNETCN';

  @override
  String get acnLinkStatus => 'Estado del enlace';

  @override
  String get acnLinkNote =>
      'Los mensajes salen por el enlace marcado en su tarjeta. Las estaciones recibidas aquí se marcan como del servidor y no se reenvían.';

  @override
  String get acnAccountNote =>
      'Cuenta y contraseña que emite el servidor. Si se dejan vacías, se recibe solo con el passcode.';

  @override
  String get packetSrcAcn => 'APRSNETCN';

  @override
  String get acnLoginTitle => 'Acceso';

  @override
  String get acnLoginOk => 'Verificado';

  @override
  String get acnLoginRejected => 'Cuenta o contraseña incorrectos';

  @override
  String get acnSyncNow => 'Sincronizar ahora';

  @override
  String get acnSyncing => 'Sincronizando…';

  @override
  String get acnSyncHint =>
      'Solo se descarga al pulsar el botón. Conectar no descarga nada.';

  @override
  String get sourceGroupInternet => 'Enlaces de internet';

  @override
  String get sourceGroupRadio => 'Enlaces de radio';

  @override
  String get acnPageLead =>
      'Un servidor APRS-IS basado en el protocolo APRSNETCN SERVER. Su dirección va en Ajustes → Servidores, y el enlace sirve para enviar y recibir. Los dos enlaces pueden estar en línea a la vez, cada uno con su propio flujo.';

  @override
  String get acnServerProto => 'Protocolo del servidor';

  @override
  String acnServerRetention(String hours) {
    return 'Posiciones $hours h';
  }

  @override
  String get acnDefaultFilter => 'Suscripción por defecto';

  @override
  String get acnAllPackets => 'Todos los paquetes';

  @override
  String get acnOpenMap => 'Mapa de estaciones';

  @override
  String get channelsSubtitle =>
      'Los dos servidores pueden estar en línea a la vez; cada uno recibe su copia.';

  @override
  String get acnOpenSettings => 'Dirección y cuenta';

  @override
  String get acnFilterTitle => 'Filtro';

  @override
  String get acnFilterSubtitle =>
      'Estaciones dentro del radio, más los indicativos que añadas.';

  @override
  String get acnFilterRadius => 'Radio (km)';

  @override
  String get acnFilterCalls => 'También estos indicativos';

  @override
  String get acnFilterCallsHint => 'Indicativo, pulsa enter';

  @override
  String get txChannel => 'Canal de envío';

  @override
  String get txChannelHint => 'Los paquetes salen solo por este enlace.';

  @override
  String get translateProviderBili => 'Bilibili Index-Translate';

  @override
  String get translateProviderBiliDesc =>
      'Sin clave y gratis. Modelo público de traducción de Bilibili; sin garantía de disponibilidad.';

  @override
  String get translateBiliUrl => 'Endpoint';

  @override
  String get translateBiliModel => 'Modelo';

  @override
  String get translateBiliTip =>
      'El punto público puede limitar el uso. Si tienes tu propio despliegue, pon ahí la dirección y el modelo.';

  @override
  String get txSourcePick => 'Enviar por este enlace';

  @override
  String get acnPasscodeHint =>
      'Déjalo vacío para usar el passcode del enlace APRS-IS';

  @override
  String get aprsIsServerTitle => 'Servidor APRS-IS';

  @override
  String get aprsIsServerLead =>
      'La dirección, el puerto y el passcode van aquí.';

  @override
  String get aprsIsCardSubtitle => 'Datos de acceso y estado de la conexión';

  @override
  String get aprsIsEntryDesc => 'Dirección, puerto y passcode';

  @override
  String get txKindPosition => 'Paquetes de posición y estado';

  @override
  String get notifLiveTitle => 'Actualizaciones en vivo';

  @override
  String get notifLiveHint =>
      'En Android 16 la notificación permanente pasa a la píldora de la barra de estado; en iPhone aparece en la Dynamic Island y en la pantalla bloqueada. Abajo eliges qué muestra. Si el sistema no lo admite, sigue siendo una notificación normal.';

  @override
  String get notifTitle => 'Notificaciones';

  @override
  String get notifStyleTitle => 'Estilo de notificación';

  @override
  String get notifStylePlain => 'Notificación permanente normal';

  @override
  String get notifStylePlainDesc =>
      'Una notificación permanente en la barra; al expandirla se lee todo.';

  @override
  String get notifStyleLive => 'Actualizaciones en vivo';

  @override
  String get notifDiag => 'Comprobación de notificaciones';

  @override
  String get notifDiagDesc =>
      'Muestra qué admite este teléfono para actualizaciones en vivo y notificaciones de foco.';

  @override
  String get notifStyleFocus => 'Notificación de foco de Xiaomi';

  @override
  String get notifStyleFocusDesc =>
      'En Xiaomi, Redmi y POCO prueba la notificación de foco (superisla). Sin permiso del fabricante vuelve a actualizaciones en vivo o a una notificación normal.';

  @override
  String get notifLiveTextTitle => 'Texto de la actualización en vivo';

  @override
  String get notifLiveTextDefault => 'Predeterminado';

  @override
  String get notifLiveTextCounts => 'Enviados / recibidos';

  @override
  String get notifLiveTextGrid => 'Cuadrícula';

  @override
  String get notifLiveTextCourse => 'Rumbo';

  @override
  String get notifLiveTextBeacon => 'Cuenta atrás del beacon';

  @override
  String get notifLiveOff =>
      'En pausa por ahora: en algunos sistemas hace desaparecer la notificación permanente. Se publica como notificación normal.';

  @override
  String get notifLiveTextMsgs => 'Mensajes sin leer';

  @override
  String get notifLiveTextNear => 'Estaciones cercanas';

  @override
  String get notifLiveTextSpeed => 'Velocidad';

  @override
  String get notifLiveTextAlt => 'Altitud';

  @override
  String get notifLiveTextHr => 'Frecuencia cardíaca';

  @override
  String get notifLiveTextBatt => 'Batería';

  @override
  String get notifLiveTextTrip => 'Distancia del viaje';

  @override
  String notifLiveNearShort(String n) {
    return '$n est';
  }

  @override
  String get consentTitle => 'Consentimiento separado para subir y transmitir';

  @override
  String get consentLead =>
      'Antes de activar cualquier función de subida o envío, confirma estos tres puntos.';

  @override
  String get consentNatureTitle => 'Qué son los datos';

  @override
  String get consentNatureBody =>
      'Lo que vas a subir contiene trayectos de desplazamiento, que son datos personales sensibles según la ley china de protección de la información personal.';

  @override
  String get consentNeedTitle => 'Por qué es necesario';

  @override
  String get consentNeedBody =>
      'APRS funciona enviando tu posición a una red pública. No hay forma de lograr lo mismo sin subirla.';

  @override
  String get consentImpactTitle => 'Impacto en tus derechos';

  @override
  String get consentImpactBody =>
      'Los datos que entran en APRS-IS los guardan servidores de terceros, y algunos servidores públicos conservan las posiciones 180 días o más. Una vez que los datos están en una red pública no se pueden retirar ni borrar.';

  @override
  String get consentAgree => 'Acepto';

  @override
  String get consentScopeInternet => 'Subida de balizas a APRS-IS';

  @override
  String get consentScopeRf => 'Envío de balizas por radio';

  @override
  String get consentScopeIgate => 'Reenvío con iGate';

  @override
  String get consentAccept => 'Aceptar y activar';

  @override
  String get consentCancel => 'Ahora no';

  @override
  String get consentPickOne => 'Marca al menos una función.';

  @override
  String get consentPickAgree => 'Marca primero \"Acepto\".';

  @override
  String get consentSection => 'Consentimiento separado';

  @override
  String get consentSectionHint =>
      'Si desactivas una, esa función deja de enviar datos nuevos de inmediato. Lo ya enviado no se puede recuperar.';

  @override
  String get consentLogTitle => 'Registro de consentimiento';

  @override
  String get consentLogEmpty => 'Todavía no hay registros.';

  @override
  String get consentLogClear => 'Borrar el registro';

  @override
  String get consentLogClearHint =>
      'Solo borra el registro. Los consentimientos ya dados no cambian.';

  @override
  String get consentLogCleared => 'Registro borrado';

  @override
  String get consentActGrant => 'aceptado';

  @override
  String get consentActRevoke => 'retirado';

  @override
  String get autoStartTitle => 'Al abrir la app';

  @override
  String get autoStartNone => 'No hacer nada';

  @override
  String get autoStartConnect => 'Conexión automática';

  @override
  String get autoStartReport => 'Reporte automático';

  @override
  String get autoStartNoneHint => 'Al abrir la app no pasa nada.';

  @override
  String get autoStartConnectHint =>
      'Al abrir la app se conecta al servidor. El reporte sigue esperando tu toque.';

  @override
  String get autoStartReportHint =>
      'Al abrir la app se conecta al servidor y empieza a reportar la posición.';

  @override
  String get autoStartAskTitle => '¿Activarlo?';

  @override
  String get autoStartAskConnect =>
      'Desde ahora la app se conecta al servidor cada vez que la abres.';

  @override
  String get autoStartAskReport =>
      'Desde ahora la app se conecta al servidor y empieza a reportar cada vez que la abres.';

  @override
  String get autoStartAskOk => 'Activar';

  @override
  String get autoStartAskCancel => 'Cancelar';

  @override
  String get mvTitle => 'Actualización necesaria';

  @override
  String mvBody(String min) {
    return 'Esta versión ya no tiene soporte. Actualiza a $min o posterior para seguir usándola.';
  }

  @override
  String get mvCurrent => 'Versión actual';

  @override
  String get mvRequired => 'Versión mínima';

  @override
  String get mvReason => 'Nota';

  @override
  String get mvUpdate => 'Actualizar';

  @override
  String get mvExit => 'Salir';

  @override
  String get mvChecking => 'Comprobando…';

  @override
  String get featureCat => 'Funciones';

  @override
  String get featureCatDesc => 'Módulos y modo ligero';

  @override
  String get featureLite => 'Modo ligero';

  @override
  String get featureLiteDesc =>
      'Deja solo el envío y la recepción de APRS, con una interfaz mínima.';

  @override
  String get featureModules => 'Módulos';

  @override
  String get featureLiteBlocks =>
      'En modo ligero los módulos están apagados. Desactívalo para elegirlos.';

  @override
  String get featureWeather => 'Tiempo';

  @override
  String get featureTranslate => 'Traducción';

  @override
  String get manualTitle => 'Manual';

  @override
  String get ssidCustom => 'Sufijo propio';

  @override
  String get ssidCustomHint => '1-2 dígitos o letras';

  @override
  String get ssidInvalid => 'El sufijo debe ser 1-2 dígitos o letras';

  @override
  String get ssidUse => 'Usar este';

  @override
  String get icomTxTailLabel => 'Retardo posterior TX (ms)';

  @override
  String get cracCertTitle => 'Consulta de certificado';

  @override
  String get cracCertName => 'Nombre';

  @override
  String get cracCertNumber => 'N.º de certificado';

  @override
  String get cracCertId => 'N.º de identidad';

  @override
  String get cracCertPrivacy =>
      'El nombre y el número de certificado se usan solo para esta consulta. Ni el servidor ni la aplicación los recogen, y el resultado queda en este dispositivo.';

  @override
  String get cracCertQuery => 'Consultar';

  @override
  String get cracCertQuerying => 'Consultando…';

  @override
  String get cracCertResult => 'Resultado';

  @override
  String get cracCertNeedName => 'Escribe un nombre primero';

  @override
  String get cracCertNeedKey => 'Rellena el n.º de certificado';

  @override
  String get cracCertNotFound => 'No se encontró ningún registro';

  @override
  String get cracCertFailed => 'Error en la consulta: ';

  @override
  String cracCertSaved(String call) {
    return 'Guardado para $call';
  }

  @override
  String cracCertOtherCall(String call) {
    return 'Este registro es de $call, no de tu indicativo';
  }

  @override
  String get cracCertType => 'Clase';

  @override
  String get cracCertCall => 'Indicativo';

  @override
  String get cracCertPassDate => 'Aprobado el';

  @override
  String get cracCertIssueDate => 'Emitido el';

  @override
  String get cracCertRegion => 'Lugar';

  @override
  String get cracCertValid => 'Válido hasta';

  @override
  String cracCertBadge(String type) {
    return 'Licencia clase $type';
  }

  @override
  String get cracCertInfo => 'Certificado';

  @override
  String get cracCertChecked => 'Consulta';

  @override
  String get cracCertClear => 'Borrar certificado';

  @override
  String get cracCertClearAsk =>
      'Esta página dejará de mostrar el certificado. Puedes consultarlo otra vez cuando quieras.';

  @override
  String get cracCertClearDone => 'Certificado borrado';

  @override
  String get devLockTitle => 'Código de desarrollador';

  @override
  String get devLockTip => 'Bloqueado. Mantén pulsado e introduce el código.';

  @override
  String get devLockWrong => 'Código incorrecto';

  @override
  String get cracCertVerified => 'Verificado';

  @override
  String get gpsSampleTitle => 'Muestreo GPS';

  @override
  String gpsSampleSec(String s) {
    return '$s s';
  }

  @override
  String get historyRecord => 'Registrar historial';

  @override
  String get historyEmptyOff =>
      'La grabación está desactivada. Actívala arriba para empezar.';

  @override
  String get cracCertClosed => 'Aún no disponible';

  @override
  String get cracCertWhyRequired =>
      'El protocolo APRS-IS pone en el desarrollador del software el deber de verificar que los usuarios sean radioaficionados.';

  @override
  String get cracCertEntry => 'Verificación de licencia';

  @override
  String get cracCertVoluntary =>
      'La verificación es voluntaria. La app funciona igual sin ella.';

  @override
  String get cracCertLocal =>
      'La comprobación la hace el programa, sin revisión humana. El resultado vuelve solo a este dispositivo y guarda únicamente si pasó y la clase.';

  @override
  String get oobeCallInvalid =>
      'Ese indicativo no parece correcto. Formatos habituales: BG7LZQ o JA1AA.';

  @override
  String get oobeSsidInvalid => 'El SSID puede ser una o dos letras o cifras.';

  @override
  String get oobeFinishLocal => 'Terminar';

  @override
  String get oobeDoneTitle => 'Configuración lista';

  @override
  String get oobeDoneLocalNote =>
      'Sin dirección, la app funciona solo en local. Para conectarte, pon un servidor en ajustes.';

  @override
  String oobeDoneConnectNote(String link) {
    return 'Al terminar se conectará a $link.';
  }

  @override
  String get oobeDoneSymbolLabel => 'Símbolo';

  @override
  String get oobeDoneUnset => 'Sin rellenar';

  @override
  String get oobeDoneMap => 'Estaciones';

  @override
  String get oobeDoneMapDesc =>
      'Las estaciones cercanas están en las pestañas de mapa y estaciones.';

  @override
  String get oobeDoneBeacon => 'Enviar baliza';

  @override
  String get oobeDoneBeaconDesc =>
      'Al conectar, el botón de inicio aparece abajo en la página del mapa.';

  @override
  String get oobeDoneManualDesc =>
      'En ajustes está el manual. Explica cómo conectar un equipo y qué revisar cuando no se envía.';

  @override
  String get oobeRestore => 'Restaurar desde una copia';

  @override
  String get trayCloseToTray => 'Minimizar a la bandeja al cerrar';

  @override
  String get trayMenuShow => 'Mostrar ventana';

  @override
  String get trayMenuHide => 'Ocultar en la bandeja';

  @override
  String get trayMenuQuit => 'Salir de APRSLocus';

  @override
  String get beaconFuzz => 'Difuminar ubicación';

  @override
  String get beaconFuzzOff => 'Desactivado';

  @override
  String get beaconFuzz200m => '~200 m';

  @override
  String get beaconFuzz2km => '~2 km';

  @override
  String get beaconFuzz20km => '~20 km';

  @override
  String get subsTitle => 'Suscripciones';

  @override
  String get subsLead =>
      'Sigue una estación, un digipeater o una palabra del paquete. Las coincidencias quedan abajo.';

  @override
  String get subsAdd => 'Añadir';

  @override
  String get subsKindStation => 'Estación';

  @override
  String get subsKindDigi => 'Digipeater';

  @override
  String get subsKindKeyword => 'Palabra';

  @override
  String get subsFieldStation => 'Indicativo, SSID opcional';

  @override
  String get subsFieldDigi => 'Indicativo del digipeater o gateway';

  @override
  String get subsFieldKeyword => 'Una palabra del paquete';

  @override
  String get subsEmpty => 'Aún no hay suscripciones';

  @override
  String get subsEmptyNote =>
      'Añade una y los paquetes coincidentes aparecerán aquí.';

  @override
  String get subsHitsTitle => 'Coincidencias';

  @override
  String get subsNoHits => 'Aún sin coincidencias.';

  @override
  String subsHitsCount(String n) {
    return '$n coincidencias';
  }

  @override
  String get subsClear => 'Borrar';

  @override
  String subsAdded(String v) {
    return 'Siguiendo $v';
  }

  @override
  String subsExists(String v) {
    return '$v ya se está siguiendo';
  }

  @override
  String get subsRemoved => 'Dejó de seguir';

  @override
  String get subsMenuOn => 'Seguir esta estación';

  @override
  String get subsMenuOff => 'Dejar de seguir';

  @override
  String get subsCopied => 'Paquete copiado';

  @override
  String get msgSendId => 'Enviar como';

  @override
  String msgOtherSsid(String to) {
    return 'Este mensaje llegó para otro SSID. Puedes responder como $to o como este equipo.';
  }

  @override
  String get beaconIncludeLoad => 'CPU y memoria del equipo';

  @override
  String get myOtherSsidLabel => 'Mis otros SSID';

  @override
  String get ssidCmdActivate => 'Activar';

  @override
  String get ssidCmdBeacon => 'Enviar baliza';

  @override
  String get ssidCmdStop => 'Detener envío';

  @override
  String ssidCmdSent(String call, String cmd) {
    return 'Enviado a $call: $cmd';
  }

  @override
  String get ssidCmdNoLink =>
      'No hay enlace activo, así que el comando no sale';

  @override
  String get msgRecvTitle => 'Recepción de mensajes';

  @override
  String get msgRecvSsid => 'Recibir también mensajes de mis otros SSID';

  @override
  String get subsRoleTitle => 'Qué hace';

  @override
  String get subsRoleSource => 'Enviado por sí mismo';

  @override
  String get subsRolePath => 'Retransmitido por él';

  @override
  String get subsPacketTitle => 'Paquetes';

  @override
  String get subsPacketAll => 'Todo';

  @override
  String get subsPacketBeacon => 'Balizas';

  @override
  String get subsPacketMessage => 'Mensajes';

  @override
  String get subsHitSource => 'enviado';

  @override
  String get subsHitPath => 'retransmitido';

  @override
  String get myOtherSsidNone => 'Aún no se ha oído otro SSID de tu indicativo';

  @override
  String get subsEdit => 'Editar suscripción';

  @override
  String get subsNotify => 'Notificaciones';

  @override
  String subsNotifyTitle(String value) {
    return 'Coincidencia · $value';
  }

  @override
  String subsNotifyMore(String n) {
    return '+$n más';
  }

  @override
  String get coordFormat => 'Formato de coordenadas';

  @override
  String get coordFormatDec => 'Decimal';

  @override
  String get coordFormatDm => 'Grados y min';

  @override
  String get coordFormatDms => 'Grados-min-seg';

  @override
  String get mapCenterCoord => 'Coordenadas del centro';

  @override
  String get oobeServerSkip => 'Saltar, lo pongo luego en ajustes';

  @override
  String get advChannels => 'Envío por enlace';

  @override
  String get codeContributionEncoding => 'Codificación china';

  @override
  String get oobeFeatureTitle => 'Qué extras quieres';

  @override
  String get oobeFeatureDesc =>
      'Un módulo apagado desaparece de los ajustes. Puedes cambiarlo en Ajustes → Funciones.';

  @override
  String get historyOverlay => 'Capas de rutas';

  @override
  String get historyOverlayShare => 'Compartir imagen';

  @override
  String get historyOverlayExport => 'Exportar imagen';

  @override
  String get historyOverlayExportFailed => 'No se pudo exportar la imagen';

  @override
  String get historyOverlayEmpty => 'Aún no hay rutas que superponer.';

  @override
  String get historyOverlayAll => 'Mostrar todo';

  @override
  String historyOverlaySummary(String days, String total, String km) {
    return '$days/$total días · $km';
  }

  @override
  String get powerSave => 'Ahorro de energía';

  @override
  String get powerSaveTip =>
      'El GPS toma una posición cada 30 s y las animaciones del mapa se detienen.';

  @override
  String lowBatteryWarn(String level) {
    return 'Batería al $level%. ¿Activar el ahorro de energía?';
  }

  @override
  String get syncTitle => 'Sincronización';

  @override
  String get syncLead =>
      'Los mensajes y el historial se guardan en el servidor y vuelven al cambiar de equipo.';

  @override
  String get syncAccount => 'Cuenta';

  @override
  String get syncPassword => 'Contraseña';

  @override
  String get syncLogin => 'Entrar';

  @override
  String get syncLogout => 'Salir';

  @override
  String syncLoggedIn(String call) {
    return 'Sesión de $call';
  }

  @override
  String get syncNeedLogin => 'Inicia sesión primero';

  @override
  String get syncMode => 'Modo';

  @override
  String get syncModeOff => 'Apagado';

  @override
  String get syncModeManual => 'Manual';

  @override
  String get syncModeAuto => 'Automático';

  @override
  String get syncModeAutoHint =>
      'El modo automático trae una vez al arrancar y luego usa el intervalo de arriba.';

  @override
  String get syncMessages => 'Mensajes';

  @override
  String get syncTracks => 'Historial';

  @override
  String get syncNow => 'Sincronizar';

  @override
  String get syncRunDone => 'Sincronizado';

  @override
  String get syncClear => 'Borrar datos en la nube';

  @override
  String get syncClearHint =>
      'Borra del servidor los mensajes, el historial y las copias de este indicativo. En el equipo no cambia nada.';

  @override
  String get syncClearAsk => '¿Borrar los datos en la nube?';

  @override
  String get syncClearDone => 'Datos en la nube borrados';

  @override
  String get syncPlainHint =>
      'La conexión es HTTP sin cifrar; la contraseña y el contenido no van cifrados.';

  @override
  String get syncLastAt => 'Última sincronización';

  @override
  String get syncNever => 'Aún no se ha sincronizado';

  @override
  String get syncFailed => 'Error de sincronización';

  @override
  String syncTrackSummary(String days, String points) {
    return '$days días · $points puntos';
  }

  @override
  String syncMsgSummary(String n) {
    return '$n mensajes';
  }

  @override
  String get syncBackupElsewhere =>
      'Las copias en la nube se suben y se recuperan en la página de copias.';

  @override
  String get syncNoWeb => 'No disponible en la web';

  @override
  String get syncBusy => 'Sincronizando';

  @override
  String get backupCloud => 'Copia en la nube';

  @override
  String get backupCloudUpload => 'Subir';

  @override
  String get backupCloudRestore => 'Recuperar';

  @override
  String get backupCloudHint =>
      'Las copias en la nube no incluyen el historial; la sincronización lo guarda aparte.';

  @override
  String get backupCloudDone => 'Subido';

  @override
  String get backupCloudEmpty => 'Aún no hay copias en la nube';

  @override
  String get backupCloudFailed => 'Error en la operación en la nube';

  @override
  String get syncServer => 'Servidor';

  @override
  String get syncServerNow => 'Dirección en uso';

  @override
  String get syncServerHint =>
      'Cambiar la dirección cierra la sesión. Los datos del servidor anterior no se mueven.';

  @override
  String get syncCloudData => 'Datos en el servidor';

  @override
  String get syncAccountHint =>
      'La cuenta es la de la lista de acceso del servidor, la misma que usa la página de la conexión APRSNETCN.';

  @override
  String get syncContent => 'Qué se sincroniza';

  @override
  String get syncContentHint =>
      'Con ambos apagados solo se inicia sesión, sin enviar ni traer nada.';

  @override
  String get syncAutoEvery => 'Sincronizar cada';

  @override
  String syncEveryMin(String n) {
    return '$n min';
  }

  @override
  String get syncDevicesTitle => 'Dispositivos con sesión';

  @override
  String get syncDeviceThis => 'Este dispositivo';

  @override
  String get syncDeviceRemove => 'Quitar';

  @override
  String get syncDeviceRemoved =>
      'Eliminado. Ese dispositivo tendrá que iniciar sesión otra vez.';

  @override
  String get syncBackups => 'Copias en la nube';

  @override
  String syncBackupsCount(String n) {
    return '$n en total';
  }

  @override
  String get syncDeviceHint =>
      'Estos son los dispositivos con sesión en este servidor. Si quitas uno, tendrá que iniciar sesión otra vez.';

  @override
  String get syncNoServer =>
      'Primero rellena arriba la dirección del servidor APRSNETCN.';

  @override
  String get acnHttpPort => 'Puerto HTTP';

  @override
  String updatePkgWelcomeTitle(String v) {
    return 'Bienvenido a $v';
  }

  @override
  String get updatePkgWelcomeBody =>
      'La nueva versión ya está instalada. El paquete sigue en la carpeta Descargas. Consérvalo para otro dispositivo o bórralo para liberar espacio.';

  @override
  String get updatePkgInDownloads => 'En Descargas';

  @override
  String get updatePkgRemember => 'Hacerlo siempre así';

  @override
  String get updatePkgDelete => 'Borrar el paquete';

  @override
  String get updatePkgKeep => 'Conservarlo';

  @override
  String get updatePkgKept => 'El paquete queda en Descargas';

  @override
  String get updatePkgSigOk => 'Firma verificada';

  @override
  String get updatePkgSigBad =>
      'La firma del paquete no coincide con la de este dispositivo, así que se borró. Descárgalo otra vez desde un canal oficial.';

  @override
  String get updatePkgSigUnknown =>
      'No se pudo leer la firma del paquete, así que se borró. Vuelve a descargarlo.';

  @override
  String get updatePkgNoFile =>
      'Ese paquete ya no está en Descargas. Descárgalo otra vez.';

  @override
  String get updatePkgAction => 'Paquete de actualización';

  @override
  String get updatePkgAfterUpdate => 'Tras actualizar';

  @override
  String get updatePkgActionAsk => 'Preguntar cada vez';

  @override
  String get updatePkgActionDelete => 'Borrarlo';

  @override
  String get updatePkgActionKeep => 'Conservar siempre';

  @override
  String get updatePkgSigChecking => 'Comprobando la firma';

  @override
  String get updatePkgSigMismatch =>
      'La firma no coincide con este dispositivo';

  @override
  String get updateSigMismatchTitle =>
      'Firma distinta: no se puede sobrescribir';

  @override
  String get updateSigMismatchHelp =>
      'Este APK tiene una firma distinta a la de APRSLocus instalada, así que Android rechazará la instalación. La clave de firma cambió en 2.2.0: si usas 2.1.x o anterior, exporta primero una copia de seguridad, desinstala la versión antigua y luego instala este APK.';

  @override
  String get updateSigGoBackup => 'Copiar primero';

  @override
  String get updatePkgSigUnchecked => 'No se pudo leer la firma';

  @override
  String connectingChannel(String name) {
    return 'Conectando con $name';
  }

  @override
  String get updatePkgWhatsNew => 'Novedades de esta versión';

  @override
  String get updatePkgWelcomeHello => 'La nueva versión ya está instalada.';

  @override
  String get updatePkgDeleteTitle => '¿Conservar el instalador?';

  @override
  String get powerSaveOn => 'El ahorro de energía está activo';

  @override
  String get powerSaveTurnOff => 'Desactivar el ahorro';

  @override
  String get powerSaveNotice => 'Mostrarlo en pantalla';

  @override
  String get msgResend => 'Reenviar mensajes';

  @override
  String get msgResendTip => 'Se reenvía si no llega acuse.';

  @override
  String get msgResendGap => 'Reenviar cada';

  @override
  String get msgResendTimes => 'Intentos';

  @override
  String msgResendSeconds(String n) {
    return 'Cada $n s';
  }

  @override
  String msgResendCount(String n) {
    return '$n veces';
  }

  @override
  String msgResendPlan(String gap, String max) {
    return 'Se reenvía cada $gap s · máx. $max';
  }

  @override
  String msgResendWaiting(String s, String done, String max) {
    return 'Reenvía en $s s · $done/$max hechos';
  }

  @override
  String msgResendFailed(String max) {
    return 'Reenviado $max veces sin acuse';
  }

  @override
  String msgResendOk(String times) {
    return 'Acuse tras $times reenvío(s)';
  }

  @override
  String get lowBatteryAsk => 'Preguntar con batería baja';

  @override
  String get msgResendTapRetry => 'toca para reenviar';

  @override
  String get msgResendNoLink =>
      'Ahora no hay enlace disponible, así que no puede salir.';

  @override
  String get msgResendStopped => 'Reenvío cancelado';

  @override
  String get rigLinkTitle => 'Hamlib (PC)';

  @override
  String get rigLinkLead =>
      'Controla frecuencia, modo y PTT mediante rigctld. El rigctld local solo funciona en Windows / Linux / macOS; un teléfono puede conectarse al rigctld de un PC o Raspberry Pi en la misma LAN.';

  @override
  String get rigConnection => 'Conexión';

  @override
  String get rigAddr => 'Dirección';

  @override
  String get rigAddrHint => 'La máquina donde corre rigctld';

  @override
  String get rigStatus => 'Estado';

  @override
  String get rigFreqMhz => 'Frecuencia (MHz)';

  @override
  String get rigMode => 'Modo';

  @override
  String get rigControl => 'Control';

  @override
  String get rigApply => 'Aplicar a la radio';

  @override
  String get rigPttTest => 'Transmitir 3 s';

  @override
  String get rigConnectNow => 'Conectar';

  @override
  String get rigTxLink => 'Transmisión';

  @override
  String get rigKeyTxTitle => 'Pulsar PTT al transmitir';

  @override
  String get rigTxMode => 'Modo TX';

  @override
  String get rigTxModeKeep => 'Mantener';

  @override
  String get rigTxFreq => 'Frecuencia de transmisión';

  @override
  String get rigDaemonCard => 'rigctld en este PC (solo escritorio)';

  @override
  String get rigDesktopOnlyHint =>
      'Un teléfono o tableta no puede iniciar un rigctld local. Usa Conexión para apuntar a un PC o Raspberry Pi con rigctld en la misma LAN; los usuarios avanzados pueden ejecutar rigctld en Termux y usar 127.0.0.1.';

  @override
  String get rigDaemonSwitch => 'Iniciarlo desde APRSLocus';

  @override
  String get rigDaemonReuse => 'Reutilizar un rigctld en ejecución';

  @override
  String get rigDaemonReuseHint =>
      'Si el puerto ya tiene rigctld, conéctate a él en lugar de iniciar un segundo proceso que pelee por el mismo puerto COM. Las demás aplicaciones deben usar el mismo puerto TCP.';

  @override
  String get rigDaemonReused => 'En ejecución (reutilizado)';

  @override
  String get rigDaemonEnableHint =>
      'Solo hace falta al activarlo: modelo, puerto serie y baudios. No disponible en móviles/tabletas.';

  @override
  String get rigDaemonModel => 'Número de modelo';

  @override
  String get rigDaemonDevice => 'Puerto serie';

  @override
  String get rigDaemonBaud => 'Velocidad';

  @override
  String get rigDaemonPickModel => 'Elegir modelo de la lista';

  @override
  String get rigDaemonNoModels =>
      'Sin lista de modelos: comprueba rigctld o escribe el número a mano.';

  @override
  String get rigScanPorts => 'Buscar puertos serie';

  @override
  String get rigNoPorts => 'No se encontraron puertos; escribe uno a mano.';

  @override
  String get rigDaemonPtt => 'Método PTT';

  @override
  String get rigAdvanced => 'Avanzado (baudios / PTT / puerto)';

  @override
  String get rigDaemonLog => 'Registro de rigctld';

  @override
  String get rigDaemonLogEmpty => 'Sin salida';

  @override
  String get rigDaemonState => 'Estado';

  @override
  String get rigDaemonRunning => 'En marcha';

  @override
  String get rigDaemonStopped => 'Detenido';

  @override
  String get rigDaemonStarting => 'Iniciando…';

  @override
  String get rigDaemonExe => 'Programa';

  @override
  String get rigDaemonRestart => 'Reiniciar rigctld';

  @override
  String get rigDaemonNoBinary =>
      'No se encontró rigctld. Instala Hamlib o usa la dirección de arriba.';

  @override
  String get rigDaemonNoModel => 'Primero pon el número de modelo.';

  @override
  String get rigDaemonInUse =>
      'El puerto TCP está ocupado, pero la prueba de conexión falló. Comprueba que sea rigctld o elige otro puerto.';

  @override
  String get rigDaemonExited =>
      'rigctld arrancó y se cerró. Revisa el modelo y el puerto serie.';

  @override
  String get rigDaemonPortBusy =>
      'El puerto serie lo ocupa otro programa (los puertos COM de Windows son exclusivos). Cierra WSJT-X / flrig / HRD o quien lo tenga, o haz que todos usen este puerto TCP de rigctld.';

  @override
  String get rigDaemonTimeout =>
      'rigctld está en marcha pero su puerto no responde.';

  @override
  String get rigDaemonFailed => 'rigctld no arranca.';

  @override
  String get rigDaemonUnsupported =>
      'Esta plataforma no puede iniciar rigctld.';

  @override
  String get rigDaemonPort => 'Puerto';

  @override
  String get ossHamlib => 'Hamlib · control de radio';

  @override
  String get ossAllLicenses => 'Licencias de código abierto';

  @override
  String get ossView => 'Ver';

  @override
  String get ossBundledNote =>
      'El instalador de Windows incluye rigctld de Hamlib, distribuido bajo GPL-2.0-or-later.';

  @override
  String get onAirTitle => 'On-Air Friends';

  @override
  String get onAirOff => 'Apagado';

  @override
  String get onAirNoFreq => 'Sin frecuencia';

  @override
  String get onAirNeedServer => 'Conecta un servidor APRS';

  @override
  String onAirFriendCount(String n) {
    return '$n estaciones';
  }

  @override
  String get onAirLead =>
      'La frecuencia de escucha va en el comentario del beacon y la ve quien tenga On-Air Friends activo.';

  @override
  String get onAirEnable => 'Activar On-Air Friends';

  @override
  String get onAirFreq => 'Frecuencia de escucha';

  @override
  String get onAirMode => 'Modo';

  @override
  String get onAirExtra => 'Extra';

  @override
  String get onAirExtraHint => 'Antena, potencia; puede ir vacío';

  @override
  String get onAirLegacyCompat => 'Compatibilidad con versiones antiguas';

  @override
  String get onAirLegacyCompatHint =>
      'También escribe el segmento OAF: antiguo para que los clientes 2.1.5 y anteriores lo lean. El comentario se alarga.';

  @override
  String get onAirSave => 'Guardar';

  @override
  String get onAirSaved => 'Guardado';

  @override
  String get onAirFreqBad => 'Escribe la frecuencia así: 145.500';

  @override
  String get onAirFriends => 'Estaciones en el aire';

  @override
  String get onAirEmpty => 'Nadie con esto activo en los últimos 30 minutos.';

  @override
  String get onAirFilterFreq => 'Filtrar por frecuencia';

  @override
  String get onAirFilterAll => 'Todo';

  @override
  String get onAirQso => 'Quedar en contacto';

  @override
  String get onAirQsoHint => 'Escribe una línea para quedar';

  @override
  String get onAirQsoSend => 'Enviar';

  @override
  String get onAirQsoSent => 'Enviado';

  @override
  String get onAirQsoNoLink =>
      'Ningún enlace de mensajes está conectado. Conecta uno en «Servidor».';

  @override
  String get onAirTtlNote =>
      'En línea significa oído en los últimos 30 minutos.';

  @override
  String get satQso => 'QSO por satélite';

  @override
  String get satLead =>
      'Sincroniza la efeméride, elige un satélite y el próximo paso sale con tu baliza.';

  @override
  String get satSync => 'Sincronizar efeméride';

  @override
  String get satSyncOk => 'Efeméride actualizada';

  @override
  String get satSyncFail =>
      'No se pudo descargar la efeméride, inténtalo más tarde';

  @override
  String get satSatellite => 'Satélite';

  @override
  String get satNextPass => 'Próximo paso';

  @override
  String satPass(String pass, String el) {
    return '$pass · máx $el°';
  }

  @override
  String get satNoPass => 'Sin paso en 24 horas';

  @override
  String get satNeedSync => 'Sincroniza la efeméride primero';

  @override
  String get satEstimate =>
      'Los pasos se calculan con la efeméride y pueden desviarse unos minutos.';

  @override
  String satFriend(String name, String pass) {
    return '$name $pass';
  }

  @override
  String onAirSameFreq(String n) {
    return '$n en tu frecuencia';
  }

  @override
  String get mapOnlyOnAir => 'Solo amigos On-Air';

  @override
  String get satAddTle => 'Añadir satélite';

  @override
  String get satTlePaste =>
      'Pega tres líneas: el nombre y las dos líneas de datos';

  @override
  String get satTleBad => 'El TLE no es válido';

  @override
  String get satDelete => 'Eliminar';

  @override
  String get satCustom => 'Personalizado';

  @override
  String get featureModeTitle => 'Modos y funciones';

  @override
  String get featureModeDesc =>
      'Modos estándar, ligero, lite y satélite APRS, y conmutadores de módulos';

  @override
  String get featureModes => 'Modos';

  @override
  String get satMode => 'Modo satélite APRS';

  @override
  String get satModeDesc =>
      'Pasos, Doppler y frecuencias; la ruta RF usa la ruta satelital (ARISS por defecto).';

  @override
  String get satModeOpen => 'Abrir panel satelital';

  @override
  String get satElevation => 'Elevación';

  @override
  String get satRange => 'Distancia';

  @override
  String get satRangeRate => 'Tasa de distancia';

  @override
  String get satUplink => 'Enlace ascendente';

  @override
  String get satDownlink => 'Enlace descendente';

  @override
  String get satDoppler => 'Corrección Doppler';

  @override
  String get satPath => 'Ruta satelital';

  @override
  String get satPathHint =>
      'En modo satélite la ruta RF de TNC / audio usa este valor (ARISS para ISS APRS).';

  @override
  String get satCopyDown => 'Copiar enlace descendente';

  @override
  String get satUseAsOnAir => 'Usar como mi frecuencia de escucha';

  @override
  String get satAos => 'AOS';

  @override
  String get satLos => 'LOS';

  @override
  String get satNoPosition =>
      'Espera una posición para calcular elevación/azimut.';

  @override
  String get satDopplerHint =>
      'El enlace ascendente se compensa para llegar a la frecuencia nominal en el satélite; el descendente sigue la frecuencia recibida.';

  @override
  String get satCopied => 'Copiado';

  @override
  String get satPoint => 'Apuntar al satélite';

  @override
  String get satPointHint =>
      'Gira el teléfono siguiendo la flecha; la elevación indica cuánto subirlo.';

  @override
  String get satPointNoCompass =>
      'Este dispositivo no tiene brújula; no se puede mostrar la dirección relativa.';

  @override
  String get satPointBelow =>
      'El satélite está bajo el horizonte; espera el siguiente paso.';

  @override
  String get satPointTurnRight => 'Gira a la derecha';

  @override
  String get satPointTurnLeft => 'Gira a la izquierda';

  @override
  String get satPointAligned => 'Alineado';

  @override
  String get satPointElev => 'Eleva';

  @override
  String get satPointTarget => 'Azimut objetivo';

  @override
  String get satMini => 'Ventana mini';

  @override
  String get satMiniOn => 'Ventana mini activa: envía balizas desde otra app';

  @override
  String get satMiniOff => 'Ventana mini cerrada';

  @override
  String get satMiniPermission =>
      'La ventana mini necesita el permiso \"mostrar sobre otras apps\"';

  @override
  String get satMiniUnsupported =>
      'La ventana mini solo está disponible en Android';

  @override
  String get satMiniTip =>
      'Al activarla, una ventana flota sobre otras apps: cuenta atrás del paso, azimut/elevación, frecuencias con Doppler y baliza en un toque.';

  @override
  String get satSent => 'Enviado';

  @override
  String get satCatalog => 'Catálogo de satélites';

  @override
  String get satPasses => 'Pasos';

  @override
  String get satFavorites => 'Favoritos';

  @override
  String get satFavHint =>
      'Los pasos solo calculan satélites favoritos. Toca la estrella para añadir.';

  @override
  String get satNoFavorites =>
      'Sin favoritos. Marca algunos satélites para llenar la lista de pasos.';

  @override
  String get satFavAprs => 'Marcar satélites APRS';

  @override
  String get sat24h => '24 h';

  @override
  String get sat48h => '48 h';

  @override
  String get sat72h => '72 h';

  @override
  String get satAutoDoppler => 'Doppler automático';

  @override
  String get satAutoDopplerHint =>
      'Durante un paso, envía el enlace descendente corregido por Doppler a la radio cada 2 s (rigctld).';

  @override
  String get satTransponders => 'Transpondedores';

  @override
  String get satNoTransponders =>
      'Sin transpondedor integrado; introduce el enlace ascendente/descendente a mano.';

  @override
  String get satApply => 'Aplicar';

  @override
  String get satRigOff =>
      'Radio no conectada: conecta rigctld en Control de radio';

  @override
  String get satHeading => 'Rumbo';

  @override
  String get satPhonePitch => 'Inclinación';

  @override
  String get satTone => 'Tono';

  @override
  String get satTune => 'Sintonizar radio';

  @override
  String get satLinkNeeded =>
      'Los satélites necesitan un enlace RF TNC / audio; el actual es de red.';

  @override
  String get satAosNow => '¡AOS, satélite visible!';

  @override
  String get satInPass => 'En paso';

  @override
  String get satWaitAos => 'Esperando AOS';

  @override
  String get satPassOver => 'Paso terminado';

  @override
  String get onAirModeCustom => 'Personalizado';

  @override
  String get onAirModeCustomHint => 'Modo, p. ej. FM';

  @override
  String get onAirModeBad => 'El modo solo admite letras, dígitos y + / .';

  @override
  String get qsyRequest => 'Solicitud QSY';

  @override
  String get qsySetMine => 'Usar como mi frecuencia de escucha';

  @override
  String get qsySetDone => 'Fijada como frecuencia de escucha';

  @override
  String get qsyAuto => 'Piden un QSY automático (puedes rechazar)';

  @override
  String get qsyNow => 'Piden un QSY inmediato';

  @override
  String get qsyManual => 'Piden un QSY manual';

  @override
  String get oobeAdImport => 'Importar desde APRSdroid';

  @override
  String get oobeAdImportHint =>
      '¿Ya usabas APRSdroid? Elige el archivo .aprs que exporta para traer el indicativo, SSID, passcode y servidor de una vez.';

  @override
  String get oobeAdImportOk => 'Se importó el perfil de APRSdroid';

  @override
  String get oobeAdImportBad =>
      'Este no es un perfil de APRSdroid (elige un archivo .aprs)';

  @override
  String get oobeAdImportRead =>
      'No se pudo leer el archivo. Vuelve a elegirlo.';

  @override
  String get oobePasscodeAuto => 'Calcular passcode desde el indicativo';

  @override
  String get oobePasscodeAutoHint =>
      'El passcode de APRS-IS se calcula a partir del indicativo con una regla pública; no hace falta solicitarlo. Déjalo vacío para solo recibir (-1).';

  @override
  String get oobePasscodeAutoDone => 'Se rellenó el passcode del indicativo';

  @override
  String get oobeChinaTitle => 'Operador de China continental (opcional)';

  @override
  String get oobeChinaDesc =>
      'Si tienes licencia CRAC, verifícala aquí. Si se valida, se guarda en la página de Radio y el passcode de APRS-IS se genera y rellena. Omítelo si no tienes certificado o prefieres no verificar (passcode vacío = solo recepción).';

  @override
  String get oobeChinaVerify => 'Verificar licencia';

  @override
  String get oobeChinaConsent =>
      'Acepto enviar mi nombre y número de certificado para esta consulta';

  @override
  String get oobeChinaDone =>
      'Verificado. El passcode se ha generado y rellenado.';

  @override
  String get oobeChinaOtherCall =>
      'El certificado está registrado con otro indicativo; se ha usado ese.';

  @override
  String get oobeChinaNeedCall => 'Escribe tu indicativo arriba primero.';

  @override
  String get settingsSearch => 'Buscar ajustes';

  @override
  String get settingsSearchEmpty => 'Ningún ajuste coincide';

  @override
  String get settingsResults => 'Resultados';

  @override
  String get settingsSectionDaily => 'Radio y enlaces';

  @override
  String get settingsSectionDisplay => 'Pantalla y datos';

  @override
  String get settingsSectionFeatures => 'Funciones';

  @override
  String get settingsSectionSystem => 'Sistema y actualizaciones';

  @override
  String get settingsSectionSupport => 'Copia y soporte';

  @override
  String get themeDesc => 'Colores · iconos · fuentes';

  @override
  String get oobeChinaPrompt =>
      'Se detectó un indicativo B. Tras verificar tu licencia CRAC, la app generará y rellenará el passcode de APRS-IS por ti.';

  @override
  String get oobeChinaVerifyFree => 'Verificar licencia (passcode generado)';

  @override
  String get oobeChinaSkipHint =>
      'Puedes continuar sin verificar; un passcode vacío significa solo recepción.';

  @override
  String get oobeChinaNoService =>
      'Esta compilación no tiene configurado el servicio de consulta de licencias, así que la verificación en línea no está disponible. Deja el passcode vacío para solo recibir o reinténtalo más tarde en la página Radio.';

  @override
  String get settingsLayoutTitle => 'Diseño';

  @override
  String get settingsLayoutList => 'Lista';

  @override
  String get settingsLayoutClassic => 'Tarjetas clásicas';

  @override
  String get cracPasscodeGenerated =>
      'Passcode de APRS-IS generado desde el indicativo';

  @override
  String get settingsContents => 'Contenido';

  @override
  String get msgTxPath => 'Ruta de mensajes';

  @override
  String get msgTxPathTip =>
      'Los mensajes directos, boletines, consultas de posición y acks usan este enlace. Los beacons de posición/estado siguen la configuración de transmisión de arriba.';

  @override
  String get beaconRateSection => 'Frecuencia';

  @override
  String get beaconContentSection => 'Contenido';

  @override
  String get beaconStatusSection => 'Estado';

  @override
  String get chatNew => 'Nuevo';

  @override
  String get chatSearchHint => 'Buscar conversaciones o indicativos';

  @override
  String get chatNoResult => 'Ninguna conversación coincide';

  @override
  String get telemetryWaiting => 'Esperando telemetría';

  @override
  String get telemetryRawOnly =>
      'Sin definiciones de parámetros; mostrando valores brutos';

  @override
  String get telemetryAnalog => 'Analógico';

  @override
  String get telemetryBits => 'Digital';

  @override
  String get telemetryProject => 'Proyecto';

  @override
  String get aprsTelemetry => 'Telemetría';

  @override
  String get startTitle => 'Empezar';

  @override
  String get quickTipsTitle => 'Acciones rápidas';

  @override
  String get tipMapGestures =>
      'Mapa: toca una estación para ver detalles, mantén pulsada para enviar un mensaje rápido y pellizca para ampliar.';

  @override
  String get tipChatGestures =>
      'Chats: desliza a la izquierda para borrar, mantén pulsado para gestionar y usa + para nuevo chat, difusión o grupo.';

  @override
  String get tipMessageActions =>
      'Mensajes: mantén pulsada una burbuja para copiar, traducir o reenviar; toca una fallida para reintentar.';

  @override
  String get tipCopyRaw =>
      'Paquetes / registros: mantén pulsada una fila para copiar la trama original.';

  @override
  String get tipSettingsSearch =>
      'Ajustes: usa la búsqueda superior o el botón de contenido de una subpágina para ir a una sección.';

  @override
  String get tipBeacon =>
      'Enviar posición: conecta un enlace y obtén una posición; luego usa el botón de envío en el mapa o Mensajes.';

  @override
  String get chatEmptyHint =>
      'Usa + arriba a la derecha para iniciar un chat o elige uno existente a la izquierda.';

  @override
  String get chatNoConvHint =>
      'Usa + arriba a la derecha para crear un chat, una difusión o un grupo.';

  @override
  String get codeContributionK10 => 'APRS BLE UV-K10 Pro';

  @override
  String get codeContributionsSource =>
      'Lista tomada del repositorio de GitHub · se actualiza al conectarse';

  @override
  String get quickTexts => 'Textos rápidos';

  @override
  String get quickTextsHint =>
      'Toca para enviar, mantén pulsado para rellenar el campo';

  @override
  String get quickTextsEmpty =>
      'Aún no hay textos rápidos: pulsa Gestionar para añadir';

  @override
  String get quickTextsManage => 'Gestionar textos rápidos';

  @override
  String get quickTextsAddHint =>
      'Escribe un texto rápido (máx. 67 caracteres)';

  @override
  String get miniShowItems => 'Campos de la ventana';

  @override
  String get miniShowItemsHint =>
      'Marca las lecturas de la ventana pequeña; en modo satélite se sigue mostrando la cuenta atrás y el azimut/elevación.';

  @override
  String get miniStyle => 'Estilo de la ventana';

  @override
  String get miniStyleStandard => 'Estándar';

  @override
  String get miniStyleCompact => 'Compacto';

  @override
  String get miniStyleLarge => 'Grande';

  @override
  String get miniBeaconCountdown => 'Cuenta atrás TX';

  @override
  String get packetLive => 'Actualización en vivo';

  @override
  String get packetPaused => 'Actualizaciones en vivo en pausa';

  @override
  String get packetResume => 'Reanudar';

  @override
  String get packetCopyFiltered => 'Copiar resultados filtrados';

  @override
  String get mapSourcesTitle => 'Fuentes de mapas';

  @override
  String get mapSourcesDesc =>
      'Los mapas base y las teselas provienen de los servicios siguientes (los mapas vectoriales se renderizan en el cliente); gracias a ellos las estaciones APRS pueden verse en un mapa.';

  @override
  String get osMapSources => 'Fuentes de mapas';

  @override
  String get osMapSourcesDesc =>
      'Amap · Tencent · Baidu · Tianditu · OpenStreetMap · CARTO · Esri · OpenTopoMap';

  @override
  String get tncFramingText => 'Salida de texto del equipo (lectura directa)';

  @override
  String get tncFramingTextHint =>
      'No es un TNC: el equipo emite dos líneas de texto (cabecera + cuerpo) por su puerto PC / GPS y la app las lee directamente, sin AX.25 ni KISS. Solo recepción; los paquetes siguen apareciendo en el mapa y pueden pasar por la pasarela.';

  @override
  String get onAirTtlMinutes => 'Rango de tiempo (min)';

  @override
  String get onAirMaxKm => 'Rango de distancia (km, 0 = sin límite)';

  @override
  String get onAirRangeHint =>
      'Solo se muestran los amigos dentro del rango; la distancia usa tu posición y los amigos sin coordenadas no se filtran.';

  @override
  String get gpsAdaptive => 'Bajar frecuencia en reposo';

  @override
  String get gpsAdaptiveHint =>
      'En reposo o a baja velocidad, el muestreo GPS baja a 5–15 s y vuelve a tu intervalo al moverte. Ahorra batería y calor.';

  @override
  String get k10TxSchedule => 'Programación';

  @override
  String get k10TxScheduleFollow => 'Seguir temporizador de la app';

  @override
  String get k10TxScheduleIndependent => 'Temporizador independiente';

  @override
  String get k10TxInterval => 'Intervalo independiente (s)';

  @override
  String get k10TxFollowHint =>
      'Modo seguir: cuando la app envía un baliza automática, el K10 envía una trama por RF; no duplica si la app ya usa RF.';

  @override
  String get k10TxIndependentHint =>
      'Modo independiente: el K10 transmite con su propio intervalo, sin depender del interruptor de autoinforme de la app; se respeta el intervalo mínimo de la radio.';

  @override
  String get k10TxFollowNeedsApp =>
      'Activa primero el informe automático en la página principal; el modo seguir lo necesita.';

  @override
  String get k10TxFollowUseIndependent =>
      'La app ya transmite por RF; el modo seguir duplicaría. Usa el temporizador independiente o cambia la fuente.';

  @override
  String get k10TxDuplicateRf =>
      'El baliza RF de la app está activo; añadir el temporizador independiente del K10 duplicaría. Desactiva el baliza RF primero.';

  @override
  String get k10TxMessage => 'Mensaje';

  @override
  String get autoPerf => 'Modo de rendimiento automático';

  @override
  String get autoPerfHint =>
      'Si caen los FPS, se desactivan el cristal esmerilado y las animaciones de pulso; se restauran al recuperarse. Desactívalo para mantener siempre el aspecto actual.';

  @override
  String get k10GuideTitle => 'Guía rápida de K10 Pro';

  @override
  String get k10GuideConnect => 'Conectar la radio';

  @override
  String get k10GuideConnectHint =>
      'Activa el Bluetooth en la radio, cierra la aplicación del fabricante si la está usando y busca y conecta la K10 Pro en la página de dispositivos.';

  @override
  String get k10GuidePrepare => 'Preparar mensajes por radio';

  @override
  String get k10GuideReadHint =>
      'Activa Bluetooth en la radio, conéctala desde la app y pulsa «Leer de la radio». Si usas un cable de datos, activa el modo de programación USB en la radio.';

  @override
  String get k10GuideCallCompare => 'Indicativo (aplicación / radio)';

  @override
  String get k10GuideReceiveHint =>
      'Activa la recepción APRS en el canal que vayas a usar y consulta el recuento de paquetes en la topología. Usa Bluetooth para el tráfico en directo y USB para los ajustes y el historial.';

  @override
  String get k10GuideSeparateCalls =>
      'En RF se usan el indicativo y el SSID de la radio. APRS-IS usa el indicativo de inicio de sesión de la app. Pide a la otra estación que responda al indicativo completo de la radio.';

  @override
  String get k10GuideBeaconTitle => 'Enviar posiciones y balizas';

  @override
  String get k10GuideBeaconRadio =>
      'Si usas el GPS de la radio, espera a que obtenga la posición. Para una baliza fija, introduce latitud, longitud y altitud. También puedes sincronizar la posición del teléfono por Bluetooth. Configura en la radio el intervalo de sus balizas.';

  @override
  String get k10GuideBeaconApp =>
      'Para controlar las balizas desde la app, pon el intervalo de la radio en 0 y activa la temporización de la app. Envía una baliza manualmente y confirma su recepción antes de activar la transmisión automática.';

  @override
  String get k10GuideHistoryHint =>
      'Elige Recibidos, Enviados o Balizas e informes y pulsa Leer radio. Puedes leer por Bluetooth o USB y consultar los registros guardados sin conexión.';

  @override
  String get k10GuideRelayHint =>
      'Usa el repetidor digital sin conexión para retransmitir en el mismo canal RF. Para los ACK de la app, desactiva la respuesta automática de la radio y activa el ACK de mensajes sin conexión.';

  @override
  String get k10GuideGateHint =>
      'Usa una iGate de solo recepción para subir paquetes RF mediante una conexión APRS-IS verificada. Para los mensajes de Internet destinados a estaciones locales, elige la iGate bidireccional y sigue los avisos de autorización en Dispositivos.';

  @override
  String get k10GuideEnableHint =>
      'En esta conexión, los mensajes normales se envían por K10 Pro. Los informes de posición usan la ruta seleccionada en sus ajustes.';

  @override
  String get k10GuideTest => 'Enviar un mensaje de prueba';

  @override
  String get k10GuideTestHint =>
      'Usa la misma frecuencia APRS en ambas radios y activa la recepción APRS en la otra. En Mensajes, introduce el indicativo y el SSID completos y envía un texto corto como hello.';

  @override
  String get k10GuidePreamble =>
      'Revisa el preámbulo en los ajustes APRS de la radio. Empieza con 300 ms para la primera prueba.';

  @override
  String get k10GuideNativeReply =>
      'Desactiva la respuesta automática de la radio antes de activar las confirmaciones de la aplicación.';

  @override
  String get k10GuideHeader =>
      'Revisa el indicativo, el destino y la ruta en los ajustes APRS de la radio.';

  @override
  String get k10GuideUnavailable =>
      'La transmisión por radio no está disponible. Revisa el estado en la página de dispositivos.';

  @override
  String get k10AdvancedTitle =>
      'Transmisión, repetición y pasarelas avanzadas';

  @override
  String get k10SmsEnable => 'Activar mensajes por radio en esta conexión';

  @override
  String get k10SmsRoute => 'Enviar por RF con K10 Pro';

  @override
  String get k10SmsReady => 'Mensajes por radio listos';

  @override
  String get k10SmsSetupHint =>
      'Abre la guía para revisar la conexión y los ajustes de mensajes por radio.';

  @override
  String get k10SmsBytesHint =>
      'Los mensajes de radio tienen un límite de bytes. Acorta el texto o la ruta de repetición.';

  @override
  String get k10SmsInvalid =>
      'Comprueba el indicativo completo del destinatario y el formato del mensaje.';

  @override
  String get k10SmsQueued => 'En cola para transmitir por radio';

  @override
  String get k10SmsAck => 'Confirmado por el destinatario';

  @override
  String get k10SmsRouteChanged =>
      'Cambió la ruta de envío. Compruébala y vuelve a enviar.';

  @override
  String get k10TopoTitle => 'Topología de enlace de K10 Pro';

  @override
  String get k10TopoBle => 'Bluetooth conectado';

  @override
  String get k10TopoUsb => 'USB conectado · Ajustes e historial';

  @override
  String get k10TopoRf => 'Estaciones RF cercanas';

  @override
  String get k10TopoReceiving => 'Recepción en directo lista';

  @override
  String get k10TopoActivity => 'Actividad del enlace';

  @override
  String get k10TopoRx => 'Paquetes nativos recibidos';

  @override
  String get k10TopoTx => 'Transmisiones aceptadas por la radio';

  @override
  String get k10TopoQueue => 'Cola de envío';

  @override
  String get k10TopoSubmitting => 'Enviando la solicitud a la radio';

  @override
  String get k10TopoLastSms => 'Último mensaje por radio';

  @override
  String get k10InteropTitle => 'Integración K10';

  @override
  String get k10InteropMode => 'Quién emite';

  @override
  String get k10ModeRadio => 'La radio emite (recomendado)';

  @override
  String get k10ModeApp => 'Temporizador de la app (experimental)';

  @override
  String get k10AutoFeed => 'Sincronizar posición automáticamente';

  @override
  String get k10AutoFeedHint =>
      'Conectado, envía la posición del móvil a la radio cada 30 s (la pantalla muestra el punto actual); el baliza sigue usando el intervalo de la radio.';

  @override
  String get k10AppModeHint =>
      'La app programa y crea los paquetes. La K10 los transmite. Ajusta a 0 el intervalo de baliza de la radio.';

  @override
  String get rfRelayTitle => 'Repetidor RF y confirmaciones';

  @override
  String get rfRelayHint =>
      'TNC, audio/WLAN y K10 comparten las reglas. Selecciona un enlace RF. La bajada usa el iGate bidireccional existente; reactiva el repetidor tras desconectar.';

  @override
  String get rfK10Arm => 'Permitir repetidor e iGate en esta conexión';

  @override
  String get rfK10Hint =>
      'La retransmisión K10 requiere el modo de la app y una lectura reciente de los ajustes de la radio. Pon el intervalo de balizas de la radio en 0 y sigue los avisos de autorización.';

  @override
  String get k10RfExtensionsHint =>
      'Las extensiones RF se aplican a esta conexión. Los mensajes de Internet a RF requieren la iGate bidireccional global y usan el indicativo de la radio en RF. La retransmisión digital usa las tramas AX.25 originales.';

  @override
  String get k10RfDigi => 'Repetidor digital (RF → RF)';

  @override
  String get k10RfWideLimit => 'Clase WIDE máxima n';

  @override
  String get k10RfWideHint =>
      'Por defecto, solo WIDE1-1. Se puede elegir WIDE2 a WIDE7; aumenta el límite solo según el plan APRS local para evitar congestión del canal.';

  @override
  String get k10RfGate => 'Bajada iGate (APRS-IS → RF)';

  @override
  String get k10RfAllowlist =>
      'Lista de distintivos autorizados para posiciones (separados por comas; confirma para aplicar)';

  @override
  String get k10RfAutoAck => 'ACK automático por RF';

  @override
  String get k10RfBeaconFeedback => 'Confirmación de recepción de balizas RF';

  @override
  String get k10RfWaitIngress => 'Esperando recepción RF (120 s)';

  @override
  String get k10RfIngress => 'Recepción por iGate RF detectada';

  @override
  String get k10RfNoIngress =>
      'No se observó recepción RF (no demuestra un fallo de transmisión)';

  @override
  String get k10RfWaitAck => 'Esperando ACK del mensaje (5 min)';

  @override
  String get k10RfAck => 'ACK del mensaje recibido';

  @override
  String get k10RfRej => 'REJ del mensaje recibido';

  @override
  String get k10RfNoAck =>
      'No se observó ACK (no demuestra un fallo de entrega)';

  @override
  String get k10RfTxAccepted =>
      'El enlace aceptó la solicitud TX (no confirma la entrega)';

  @override
  String get k10RfTxUnconfirmed =>
      'TX sin confirmar; comprueba la radio y la conexión';

  @override
  String get rfDigiConfirmTitle => '¿Activar retransmisión RF?';

  @override
  String get rfDigiConfirmBody =>
      'Se repetirán por RF paquetes de otras estaciones, ocupando el canal local. Confirma que es legal y entra en tu licencia. Solo para esta conexión.';

  @override
  String get rfForwardCallsHint =>
      'p. ej. N0CALL, BG7LZQ-9 (vacío = sin balizas de bajada)';

  @override
  String get rfBlockMode => 'Cambia a modo «App» primero';

  @override
  String get rfBlockLink => 'Conecta la radio primero';

  @override
  String get rfBlockConsent => 'Falta el consentimiento de emisión RF';

  @override
  String get rfBlockNoSnapshot =>
      'Lee la configuración en ajustes APRS primero';

  @override
  String get rfBlockFirmware =>
      'Requiere firmware chino 8.01 a partir de 8.01.49 o firmware inglés 8.02';

  @override
  String get rfBlockStale => 'Configuración desactualizada, vuelve a leerla';

  @override
  String get rfBlockInterval => 'Pon el intervalo de baliza de la radio en 0';

  @override
  String get rfBlockCall =>
      'Configura un indicativo y un SSID válidos en la radio';

  @override
  String get rfBlockUncertain =>
      'La respuesta de transmisión agotó el tiempo de espera. Vuelve a leer los ajustes APRS de la radio para comprobar el enlace.';

  @override
  String get clockMode => 'Modo reloj';

  @override
  String get clockModeDesc =>
      'Pantalla horizontal: indicativo, UTC y propagación';

  @override
  String get clockLayout => 'Diseño';

  @override
  String get clockLayoutClassic => 'Columnas clásicas';

  @override
  String get clockLayoutMinimal => 'Minimalista';

  @override
  String get clockLayoutRetro => 'Panel retro';

  @override
  String get clockStyle => 'Estilo';

  @override
  String get clockStyleDark => 'Espacio profundo';

  @override
  String get clockStyleAmber => 'Ámbar CRT';

  @override
  String get clockShowSeconds => 'Mostrar segundos';

  @override
  String get clockShowLocal => 'Hora local';

  @override
  String get clockShowDate => 'Mostrar fecha';

  @override
  String get clockShowGrid => 'Mostrar cuadrícula';

  @override
  String get clockShowBands => 'Condiciones de banda';

  @override
  String get clockShowStats => 'Estadísticas de paquetes';

  @override
  String get clockApply => 'Aplicar';

  @override
  String get clockLayoutHamclock => 'Panel HamClock';

  @override
  String get clockBoardMode => 'Modo de panel';

  @override
  String get clockBoardStandard => 'Estándar';

  @override
  String get clockBoardContest => 'Concurso';

  @override
  String get clockBoardPropagation => 'Propagación';

  @override
  String get viewOnAprsTv => 'Ver en APRS.tv';

  @override
  String get viewOnOtherMaps => 'Ver en otros mapas';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get mapOsm => 'OpenStreetMap';

  @override
  String get mapAmap => 'AMap';

  @override
  String get mapBaidu => 'Baidu Maps';

  @override
  String get featureLight => 'Modo ligero';

  @override
  String get featureLightDesc =>
      'El mapa permanece en pantalla con pestañas más simples; sin panel arrastrable, capas flotantes ni navegación flotante.';

  @override
  String get featureLightBlocks =>
      'En el modo ligero los módulos están desactivados; vuelve al modo estándar o clásico para elegirlos.';

  @override
  String get mapTools => 'Herramientas de mapa';

  @override
  String get trackGroup => 'Grupos de seguimiento';

  @override
  String get onAirShowFriends => 'Mostrar On-Air Friends';

  @override
  String get onAirShowFriendsHint =>
      'Solo oculta la fila On-Air Friends en el mapa; la escucha y el envío no cambian.';

  @override
  String get aprsStatusInterval => 'Intervalo de envío del paquete de estado';

  @override
  String get aprsStatusIntervalHint =>
      '0 = no reenviar tras conectar; el paquete de estado de registro (versión y plataforma) se sigue enviando al conectar.';

  @override
  String get stationSourceFilter => 'Fuente de datos';

  @override
  String get stationTimeRange => 'Rango de tiempo';

  @override
  String get boxProtocolTitle => 'Documento del protocolo BOX';

  @override
  String get boxProtocolHint =>
      'Protocolo de líneas serie / Bluetooth: comandos, claves de configuración, eventos y ejemplos';

  @override
  String get boxProtocolOpen => 'Abrir documento del protocolo';

  @override
  String get propagationLayer => 'Predicción de propagación';

  @override
  String get propagationGrayline => 'Línea gris';

  @override
  String get k10SetupChoose => '¿Qué deseas hacer con la radio?';

  @override
  String get k10SetupAllFeatures =>
      'Todas las funciones · Mensajes, repetidor y balizas';

  @override
  String get k10SetupFirstSteps =>
      'Activa Bluetooth en la radio y conecta el K10 Pro. Pon ambas radios en la misma frecuencia APRS. Aplica la configuración tras revisar los cambios y espera la reconexión si hace falta. Envía un mensaje de prueba al indicativo completo de la otra estación y revisa paquetes, cola y acuses en la topología.';

  @override
  String get k10SetupHowItWorks => 'Cómo funciona cada opción';

  @override
  String get k10TopoReady => 'Disponible';

  @override
  String get k10SetupAllFeaturesHint =>
      'Usa a la vez mensajes por radio, acuses automáticos, repetición digital y balizas manuales de posición. La repetición sigue las reglas de ruta existentes. Las balizas periódicas y la pasarela bidireccional son opcionales.';

  @override
  String get k10SetupReceive => 'Ver estaciones cercanas';

  @override
  String get k10SetupMessages => 'Enviar mensajes de radio desde el teléfono';

  @override
  String get k10SetupRadioBeacon => 'Dejar que la radio envíe su posición';

  @override
  String get k10SetupAppBeacon => 'Enviar una posición desde la app';

  @override
  String get k10SetupDigi => 'Repetir paquetes sin Internet';

  @override
  String get k10SetupAck => 'Confirmar mensajes de radio automáticamente';

  @override
  String get k10SetupReceiveGate =>
      'Pasarela unidireccional · Radio a Internet';

  @override
  String get k10SetupTwoWay =>
      'Pasarela bidireccional · Incluye mensajes locales';

  @override
  String get k10SetupUsb => 'Programación USB e historial';

  @override
  String get k10SetupConfigure => 'Configurar este modo';

  @override
  String get k10SetupReview => 'Revisar los cambios';

  @override
  String k10SetupTakeover(String source) {
    return 'La fuente de radio para repetición y pasarelas cambiará de $source a K10 Pro.';
  }

  @override
  String get k10SetupRestartHint =>
      'Se solicitará reiniciar la radio. Déjala encendida hasta que Bluetooth vuelva a conectarse y la app verifique los ajustes.';

  @override
  String get k10SetupNoWrite =>
      'Solo se aplican ajustes de la app. La radio puede seguir conectada.';

  @override
  String get k10SetupConnectionHint =>
      'Activa el Bluetooth de la radio y cierra la app del fabricante si está conectada. Busca la radio por su nombre actual.';

  @override
  String get k10SetupBluetoothPermission =>
      'Permite que APRSLocus busque y conecte dispositivos Bluetooth.';

  @override
  String get k10SetupNetworkHint =>
      'Se requiere una sesión APRS-IS verificada. Configura el servidor y las credenciales, conéctate y espera la verificación.';

  @override
  String get k10SetupWaiting =>
      'Esperando la reconexión Bluetooth tras el reinicio…';

  @override
  String get k10SetupVerifying => 'Volviendo a leer los ajustes de la radio…';

  @override
  String get k10SetupReconnectFailed =>
      'Se guardaron los ajustes. Bluetooth no volvió a tiempo. Reconecta y lee los ajustes cuando la radio vuelva a su pantalla principal.';

  @override
  String get k10SetupVerifyFailed =>
      'Se solicitó reiniciar la radio, pero no se pudieron verificar los ajustes. Comprueba la conexión Bluetooth y pulsa «Leer de la radio».';

  @override
  String get k10SetupConsent =>
      'Completa los consentimientos de este modo antes de aplicarlo.';

  @override
  String get k10SetupIdentity => 'Indicativo y SSID de la radio';

  @override
  String get k10SetupIdentityHint =>
      'Deja en blanco para usar los valores guardados. Introduce el indicativo por separado del SSID (0 a 15).';

  @override
  String get k10SetupUseStoredFix =>
      'Usar la posición fija guardada en la radio';

  @override
  String get k10SetupApplied =>
      'Modo aplicado. Abre la topología para ver la conexión y el recuento de paquetes.';

  @override
  String get k10SetupLive => 'Ruta configurada';

  @override
  String get k10SetupPreview => 'Vista previa de la ruta';

  @override
  String get k10SetupManual => 'Enviar manualmente';

  @override
  String get k10SetupSendBeacon => 'Enviar una baliza de posición';

  @override
  String get k10SetupAppBeaconHint =>
      'Envía la posición actual de la app por radio. Envía una vez o activa el temporizador de la app. Se desactiva el temporizador de la radio.';

  @override
  String get k10SetupDigiHint =>
      'Repite paquetes aptos en la misma frecuencia APRS. La estación emisora necesita una ruta como WIDE1-1. Mantén Bluetooth conectado.';

  @override
  String get k10SetupAckHint =>
      'La app envía un ACK por radio a mensajes con ID dirigidos al indicativo completo de la radio. Se desactiva la respuesta automática de la radio.';

  @override
  String get k10SetupReceiveGateHint =>
      'Sube paquetes aptos recibidos por radio mediante una conexión APRS-IS verificada.';

  @override
  String get k10SetupTwoWayHint =>
      'Sube paquetes aptos. Según las reglas de la pasarela, los mensajes de Internet pueden enviarse por radio a estaciones locales oídas recientemente.';

  @override
  String get k10SetupReplacesRoles =>
      'Esto cambia la tarea del K10 Pro y restaura las rutas que había asumido en la app.';

  @override
  String get k10SetupGateShared =>
      'Otros enlaces de radio conectados también pueden subir paquetes según las reglas de la pasarela.';
  @override
  String get gpsDebug => "Depuración GPS";

  @override
  String get gpsDebugDesc => "Registra posiciones brutas y decisiones del filtro para diagnosticar deriva o falta de señal";

  @override
  String get gpsDebugRecord => "Registrar datos detallados";

  @override
  String get gpsDebugHint => "Al activarse, registra cada posición bruta, cambio de estado y decisión de posición aproximada, salto o reposo; conserva hasta 2.000 entradas en esta ejecución, listas para copiar y exportar.";

  @override
  String get gpsDebugOpen => "Abrir registro de depuración GPS";

  @override
  String get gpsDebugTitle => "Registro de depuración GPS";

  @override
  String get gpsDebugLive => "Estado de ubicación actual";

  @override
  String get gpsDebugService => "Servicio de ubicación";

  @override
  String get gpsDebugRunning => "En ejecución";

  @override
  String get gpsDebugStopped => "Detenido";

  @override
  String gpsDebugCounts(String raw, String accepted, String ignored, String track) => "Bruto $raw · Aceptados $accepted · Ignorados $ignored · Traza $track";

  @override
  String get gpsDebugEmpty => "Aún no hay registros. Activa el interruptor de arriba y espera una posición, o prueba cambiar de app y revisar el servicio.";

  @override
  String get gpsDebugOff => "La grabación está desactivada; activa el interruptor de arriba para empezar.";

  @override
  String get gpsDebugCheck => "Comprobar servicio de ubicación";

  @override
  String get gpsDebugPrivacy => "Se guarda solo en la memoria de este dispositivo; nunca se sube ni se escribe en una base de datos. Al desactivar el interruptor se detiene la grabación; borrar el registro o salir de la app lo elimina. Incluye latitud/longitud, precisión, velocidad y satélites; comprueba quién lo recibe antes de copiarlo o compartirlo.";

  @override
  String get beaconIncludePressure => "Presión";

  @override
  String get beaconPressureHint => "Lectura del barómetro de Android (hPa). Al activarse, el comentario del balizamiento añade BARO=1013.2hPa; sin sensor o sin lectura no se envía.";

  @override
  String get themePresetNewYear => "Año Nuevo";

  @override
  String get propSectionTitle => "Capas adicionales";

  @override
  String get propVhfLayer => "Propagación VHF/UHF";

  @override
  String get propHfLayer => "Línea gris HF";

  @override
  String get propModeRx => "Recibir";

  @override
  String get propModeTx => "Transmitir";

  @override
  String get propLegendRxTitle => "TX remota requerida";

  @override
  String get propLegendTxTitle => "Margen RX";

  @override
  String get propLegendHfTitle => "Propagación HF";

  @override
  String get propConfigTitle => "Parámetros de propagación";

  @override
  String get propTxPower => "Potencia TX";

  @override
  String get propRxTiers => "Niveles de recepción (W)";

  @override
  String get propTabBasic => "Básico";

  @override
  String get propTabAdvanced => "Avanzado";

  @override
  String get propFrequency => "Frecuencia (MHz)";

  @override
  String get propTxHeight => "Antena local (m)";

  @override
  String get propRxHeight => "Antena remota (m)";

  @override
  String get propTxGain => "Ganancia local (dBi)";

  @override
  String get propRxGain => "Ganancia remota (dBi)";

  @override
  String get propCableLoss => "Pérdida cable (dB)";

  @override
  String get propRxSensitivity => "Sensibilidad RX (dBm)";

  @override
  String get propNoiseEnv => "Ruido ambiente";

  @override
  String get propNoiseQuietRural => "Rural silencioso";

  @override
  String get propNoiseRural => "Rural";

  @override
  String get propNoiseSuburban => "Suburbano";

  @override
  String get propNoiseUrban => "Urbano";

  @override
  String get propRadius => "Radio";

  @override
  String get propOpacity => "Opacidad";

  @override
  String get propPalette => "Paleta";

  @override
  String get propPaletteStandard => "Estándar";

  @override
  String get propPaletteColorblind => "Daltónicos";

  @override
  String get propResetDefaults => "Restablecer";

  @override
  String get propTropoSub => "Subrefracción";

  @override
  String get propTropoStd => "Estándar";

  @override
  String get propTropoSuper => "Superrefracción";

  @override
  String get propTropoDuct => "Conducto";

  @override
  String get propWeatherStdHint => "Atmósfera estándar";

  @override
  String get propErrDemOffline => "Sin teselas DEM";

  @override
  String get propErrDemLoad => "Error de DEM";

  @override
  String get propRetry => "Reintentar";

  @override
  String get propInspectLoss => "Pérdida";

  @override
  String get propInspectRx => "Nivel";

  @override
  String get propInspectReqTx => "TX req.";

  @override
  String get propApply => "Aplicar";
  @override
  String get propAntennaLength => 'Longitud de antena (cm)';
  @override
  String get propStationElevation => 'Altitud estación (m)';
  @override
  String get propAuto => 'Auto';
  @override
  String get propElevSourceGps => 'GPS';
  @override
  String get propElevSourceDem => 'DEM';

  @override
  String get propInvalidRange => "Fuera de rango";

  @override
  String get propInvalidTiers => "Niveles ascendentes";

}
