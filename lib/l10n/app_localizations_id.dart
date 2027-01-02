// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'APRSlocus';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'Batal';

  @override
  String get save => 'Simpan';

  @override
  String get delete => 'Hapus';

  @override
  String get confirm => 'Konfirmasi';

  @override
  String get back => 'Kembali';

  @override
  String get next => 'Berikutnya';

  @override
  String get finish => 'Selesai & Sambungkan';

  @override
  String get previous => 'Sebelumnya';

  @override
  String get search => 'Cari';

  @override
  String get settings => 'Pengaturan';

  @override
  String get greetMorning => 'Selamat pagi, ';

  @override
  String get greetNoon => 'Selamat siang, ';

  @override
  String get greetAfternoon => 'Selamat sore, ';

  @override
  String get greetEvening => 'Selamat malam, ';

  @override
  String get greetNight => 'Selamat malam, ';

  @override
  String get about => 'Tentang';

  @override
  String get logout => 'Keluar';

  @override
  String get retry => 'Coba lagi';

  @override
  String get all => 'Semua';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get moving => 'Bergerak';

  @override
  String get emergency => 'Darurat';

  @override
  String get fixed => 'Tetap';

  @override
  String get infrastructure => 'Digipeater';

  @override
  String get weather => 'Cuaca';

  @override
  String get fmo => 'FMO';

  @override
  String get mobile => 'Mobile';

  @override
  String get favorite => 'Favorit';

  @override
  String get grid => 'Grid';

  @override
  String get callsign => 'Tanda panggil';

  @override
  String get speed => 'Kecepatan';

  @override
  String get altitude => 'Ketinggian';

  @override
  String get course => 'Arah';

  @override
  String get distance => 'Jarak';

  @override
  String get bearing => 'Azimut';

  @override
  String get lastSeen => 'Terakhir terdengar';

  @override
  String get latitude => 'Lintang';

  @override
  String get longitude => 'Bujur';

  @override
  String get station => 'Stasiun';

  @override
  String get stations => 'Stasiun';

  @override
  String get messages => 'Pesan';

  @override
  String get packets => 'Paket';

  @override
  String get map => 'Peta';

  @override
  String get home => 'Beranda';

  @override
  String get connection => 'Koneksi';

  @override
  String get connected => 'Terhubung';

  @override
  String get disconnected => 'Terputus';

  @override
  String get connecting => 'Menghubungkan';

  @override
  String get reconnect => 'Sambung ulang';

  @override
  String get server => 'Server';

  @override
  String get port => 'Port';

  @override
  String get passcode => 'Passcode';

  @override
  String get beacon => 'Beacon posisi';

  @override
  String get beaconInterval => 'Interval kirim (dtk)';

  @override
  String get nextBeacon => 'Beacon berikutnya';

  @override
  String get beaconsSent => 'Beacon terkirim';

  @override
  String get symCatVehicles => 'Kendaraan / Lalu lintas';

  @override
  String get symCatBuildings => 'Bangunan / Fasilitas';

  @override
  String get symCatNature => 'Cuaca / Alam';

  @override
  String get symCatAirWater => 'Udara / Perairan';

  @override
  String get symCatComms => 'Komunikasi / Lainnya';

  @override
  String get homeBadgeLabel => 'Lencana di beranda';

  @override
  String get homeBadgePickTitle => 'Pilih lencana untuk beranda';

  @override
  String get homeBadgePickDesc =>
      'Pilih satu lencana yang sudah diperoleh untuk ditampilkan di beranda';

  @override
  String get simLocationHint => 'Gunakan lokasi simulasi (tanpa GPS)';

  @override
  String get speedTierRules => 'Aturan tingkat kecepatan';

  @override
  String get restoreDefaults => 'Kembalikan bawaan';

  @override
  String get speedTierDesc =>
      'Semakin cepat bergerak, semakin sering lapor; tiap tingkat dapat punya interval dan ikon sendiri (kosong = simbol saya).';

  @override
  String get speedTierShortIntervalWarn =>
      'Interval di bawah 60 dtk menambah beban server secara signifikan; disarankan ≥60 dtk.';

  @override
  String get addSpeedTier => 'Tambah tingkat kecepatan';

  @override
  String get maxSpeedTiers => 'Maksimal 5 tingkat kecepatan';

  @override
  String get iconDefaultMySymbol => 'Ikon · Bawaan (simbol saya)';

  @override
  String iconNamed(String name) {
    return 'Ikon · $name';
  }

  @override
  String everyNSeconds(String sec) {
    return 'Setiap $sec dtk';
  }

  @override
  String get tierIdleTitle => 'Edit · Tingkat diam/lambat';

  @override
  String get tierSpeedTitle => 'Edit · Tingkat kecepatan';

  @override
  String get minSpeedKmh => 'Kecepatan minimum (km/j)';

  @override
  String get intervalSeconds => 'Interval kirim (dtk)';

  @override
  String get idleTierDesc =>
      'Kecepatan di bawah tingkat bergerak pertama dikirim memakai tingkat ini';

  @override
  String get intervalLabel => 'Interval';

  @override
  String get unitSeconds => 'dtk';

  @override
  String get pickBeaconIconDesc =>
      'Pilih ikon beacon · \"Bawaan\" = pakai simbol saya';

  @override
  String get defaultLabel => 'Bawaan';

  @override
  String get deleteThisTier => 'Hapus tingkat ini';

  @override
  String get idleTierNotDeletable => 'Tingkat diam tidak dapat dihapus';

  @override
  String get errMinSpeedInt => 'Kecepatan minimum harus bilangan bulat ≥ 1';

  @override
  String get errIntervalInt =>
      'Interval kirim harus bilangan bulat minimal 5 dtk';

  @override
  String get errTierDuplicate =>
      'Tingkat kecepatan itu sudah ada; nilai ambang harus berbeda';

  @override
  String get wsUrlOptional => 'URL WebSocket (opsional)';

  @override
  String get countryUnrestricted =>
      'Tanpa negara/region · tanpa batas (terima semua stasiun)';

  @override
  String get weatherWidget => 'Widget cuaca';

  @override
  String get groupChatLabel => 'Obrolan grup';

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
    return 'Hapus semua $n riwayat obrolan? Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get weatherSimFollowLive => 'Ikuti waktu nyata';

  @override
  String get wxClear => 'Cerah';

  @override
  String get wxCloudy => 'Berawan';

  @override
  String get wxOvercast => 'Mendung';

  @override
  String get wxLightRain => 'Hujan ringan';

  @override
  String get wxModerateRain => 'Hujan sedang';

  @override
  String get wxHeavyRain => 'Hujan lebat';

  @override
  String get wxStormRain => 'Hujan sangat lebat';

  @override
  String get wxThunder => 'Hujan petir';

  @override
  String get wxSnow => 'Salju';

  @override
  String get wxFog => 'Kabut';

  @override
  String get weatherSimTitle => 'Simulasi cuaca (pratinjau latar/efek/saran)';

  @override
  String get weatherSimDesc =>
      'Setelah memilih, ketuk kapsul cuaca di bilah atas untuk pratinjau; \"Ikuti waktu nyata\" mengembalikan cuaca asli';

  @override
  String get restartWizardConfirm =>
      'Panduan awal akan dibuka lagi sehingga Anda dapat mengatur ulang tanda panggil, area terima, dan lainnya.\nPengaturan Anda saat ini tetap tersimpan; lanjutkan memakai aplikasi setelah panduan selesai.';

  @override
  String get restartWizardButton => 'Jalankan lagi';

  @override
  String get pasteAprsPacketHint =>
      'Tempel paket APRS mentah, mis.:\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>Stasiun uji';

  @override
  String beaconsSentCount(String n) {
    return '$n kali';
  }

  @override
  String get myBadgesAndAchievements => 'Lencana dan pencapaian saya';

  @override
  String get quitApp => 'Keluar dari aplikasi';

  @override
  String get quitAppDesc =>
      'Keluar akan menghentikan pelaporan lokasi dan penerimaan di latar belakang, lalu mengakhiri proses.';

  @override
  String get symCar => 'Mobil';

  @override
  String get openInBrowser => 'Buka di browser';

  @override
  String get badgeWall => 'Dinding lencana';

  @override
  String get achievementWall => 'Dinding pencapaian';

  @override
  String get mapTypeCartoPositron => 'Carto Positron (vektor terang)';

  @override
  String get mapTypeCarto => 'Carto Terang';

  @override
  String get mapTypeCartoDark => 'Carto Gelap';

  @override
  String get mapTypeCartoVoyager => 'Carto Voyager';

  @override
  String get mapTypeOsm => 'OSM Standar';

  @override
  String get mapTypeOsmHot => 'OSM Humanitarian';

  @override
  String get mapTypeOpenTopo => 'OpenTopo Terrain';

  @override
  String get terrainGroup => 'Terrain';

  @override
  String get mapTypeEsriTopo => 'Esri Topo (kontur)';

  @override
  String get mapTypeEsriRelief => 'Esri relief bayangan';

  @override
  String get mapTypeEsriHillshade => 'Esri bayangan bukit';

  @override
  String get tiandituGroup => 'Tianditu';

  @override
  String get mapTypeTianditu => 'Tianditu Vektor';

  @override
  String get mapTypeTiandituImg => 'Tianditu Citra';

  @override
  String get mapTypeTiandituTer => 'Tianditu Terrain';

  @override
  String get mapTypeEsriStreet => 'Esri Streets';

  @override
  String get mapTypeEsriSat => 'Esri Citra';

  @override
  String get simulatedKeepAlive => 'Lokasi simulasi · tetap aktif';

  @override
  String get symCatEmergency => 'Tanggap darurat';

  @override
  String get symSmallAircraft => 'Pesawat kecil';

  @override
  String myPositionSet(String grid) {
    return 'Lokasi saya tersimpan, grid $grid';
  }

  @override
  String get tierIdleShort => 'Diam/lambat';

  @override
  String get symHouse => 'Rumah';

  @override
  String get symPerson => 'Orang';

  @override
  String get symTruck => 'Truk';

  @override
  String get symBicycle => 'Sepeda';

  @override
  String get symRv => 'RV';

  @override
  String get symWxStation => 'Stasiun cuaca';

  @override
  String get symPolice => 'Polisi';

  @override
  String get symMotorcycle => 'Sepeda motor';

  @override
  String get symSemi => 'Truk gandeng';

  @override
  String get symVan => 'Van';

  @override
  String get symJeep => 'Jeep';

  @override
  String get symBus => 'Bus';

  @override
  String get symTruckStop => 'Tempat istirahat truk';

  @override
  String get symTrain => 'Kereta';

  @override
  String get symFireTruck => 'Mobil pemadam';

  @override
  String get symPoliceCar => 'Mobil polisi';

  @override
  String get symSnowmobile => 'Mobil salju';

  @override
  String get symYagi => 'Antena Yagi';

  @override
  String get symHospital => 'Rumah sakit';

  @override
  String get symAmbulance => 'Ambulans';

  @override
  String get symFireStation => 'Pos pemadam';

  @override
  String get symSchool => 'Sekolah';

  @override
  String get symMotel => 'Motel';

  @override
  String get symHotel => 'Hotel';

  @override
  String get symLaptop => 'Laptop';

  @override
  String get symPostOffice => 'Kantor pos';

  @override
  String get symWeather => 'Cuaca';

  @override
  String get symWater => 'Stasiun air';

  @override
  String get symHurricane => 'Badai';

  @override
  String get symHorse => 'Berkuda';

  @override
  String get symDog => 'Anjing';

  @override
  String get symCamping => 'Berkemah';

  @override
  String get symShelter => 'Tempat berlindung';

  @override
  String get symRedCross => 'Palang merah';

  @override
  String get symFireAlarm => 'Alarm kebakaran';

  @override
  String get symEmergCenter => 'Pusat darurat';

  @override
  String get symCmdCenter => 'Pusat komando';

  @override
  String get symHandicap => 'Difabel';

  @override
  String get symBigAircraft => 'Pesawat besar';

  @override
  String get symGlider => 'Pesawat layang';

  @override
  String get symBalloon => 'Balon';

  @override
  String get symShip => 'Kapal';

  @override
  String get symSailboat => 'Kapal layar';

  @override
  String get symMobileSat => 'Satelit bergerak';

  @override
  String get symSatAntenna => 'Antena satelit';

  @override
  String get symDigi => 'Digipeater';

  @override
  String get symDigiTower => 'Menara repeater';

  @override
  String get symMicE => 'Repeater Mic-E';

  @override
  String get symNode => 'Node';

  @override
  String get symDxCluster => 'Kluster DX';

  @override
  String get symHfGateway => 'Gateway HF';

  @override
  String get symFileServer => 'Server berkas';

  @override
  String get symTelephone => 'Telepon';

  @override
  String get symGrid => 'Grid';

  @override
  String get symXUnix => 'X/Unix';

  @override
  String get symFmoStation => 'Stasiun FMO';

  @override
  String get filter => 'Filter jangkauan';

  @override
  String get filterRadius => 'Radius filter (km)';

  @override
  String get maxStations => 'Maks. stasiun';

  @override
  String get receiveFilter => 'Filter tanda panggil';

  @override
  String get receiveCountries => 'Negara/Wilayah';

  @override
  String get receiveOthers => 'Stasiun lain';

  @override
  String get darkMode => 'Mode gelap';

  @override
  String get themeColor => 'Warna tema';

  @override
  String get language => 'Bahasa';

  @override
  String get languageSystem => 'Ikuti sistem';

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
  String get languageEs => 'Spanyol';

  @override
  String get displaySettings => 'Pengaturan tampilan';

  @override
  String get uiScale => 'Skala UI';

  @override
  String get reloadUi => 'Muat ulang UI';

  @override
  String get reloadDone => 'Selesai dimuat ulang';

  @override
  String get mapType => 'Jenis peta';

  @override
  String get customMapTitle => 'Peta kustom';

  @override
  String get customMapLibrary => 'Kelola peta kustom';

  @override
  String get customMapImportImages => 'Impor beberapa gambar QR';

  @override
  String get customMapLibraryEmpty =>
      'Tambahkan sumber, pindai kode, atau pilih gambar QR.';

  @override
  String customMapSkippedImages(int count) {
    return 'Melewati $count gambar yang tidak terbaca.';
  }

  @override
  String customMapImportedCount(int count) {
    return 'Menambahkan $count sumber peta.';
  }

  @override
  String get customMapEdit => 'Atur peta kustom';

  @override
  String get customMapName => 'Nama peta';

  @override
  String get customMapService => 'Alamat server (untuk jalur relatif)';

  @override
  String get customMapTemplate => 'Templat URL ubin';

  @override
  String get customMapTemplateHint =>
      'Masukkan URL lengkap atau alamat server dan jalur ubin. Placeholder Ovital didukung.';

  @override
  String get customMapServerParts => 'Daftar atau rentang subdomain (opsional)';

  @override
  String get customMapProjection => 'Proyeksi dan koordinat';

  @override
  String get customMapMercator => 'Mercator global (WGS84)';

  @override
  String get customMapChinaMercator => 'Mercator Tiongkok (GCJ-02)';

  @override
  String get customMapGeographic => 'Lintang dan bujur (WGS84)';

  @override
  String get customMapTileSize => 'Ukuran ubin';

  @override
  String get customMapMaxZoom => 'Zoom maksimum sumber';

  @override
  String get customMapScanQr => 'Pindai kode QR';

  @override
  String get customMapQrImage => 'Buka gambar kode QR';

  @override
  String get customMapPasteQr => 'Tempel teks kode QR';

  @override
  String get customMapScanHint =>
      'Arahkan kamera ke kode QR peta yang dibagikan dari Ovital.';

  @override
  String get customMapInvalidQr =>
      'Kode QR ini tidak dapat diimpor. Gunakan kode QR peta daring kustom yang dibagikan dari Ovital.';

  @override
  String get customMapUnreadableQrImage =>
      'Kode QR tidak terbaca. Pilih gambar PNG atau JPG yang jelas dengan ukuran hingga 16 MB.';

  @override
  String get customMapCameraError =>
      'Kamera tidak dapat dibuka. Periksa izin kamera atau kembali dan pilih gambar kode QR.';

  @override
  String get customMapInvalidName => 'Masukkan nama peta.';

  @override
  String get customMapInvalidTemplate =>
      'Masukkan URL HTTP(S) valid dengan placeholder untuk zoom, kolom, dan baris.';

  @override
  String get customMapInvalidServerParts =>
      'Periksa daftar atau rentang subdomain, misalnya a-c atau 1-4.';

  @override
  String get customMapInvalidZoom =>
      'Mercator mendukung level 0–24. Lintang dan bujur mendukung 1–24.';

  @override
  String get customMapDeleteTitle => 'Hapus peta kustom ini?';

  @override
  String get unit => 'Satuan';

  @override
  String get coordDatum => 'Datum koordinat';

  @override
  String get stationSettings => 'Pengaturan stasiun';

  @override
  String get connectionSettings => 'Pengaturan koneksi';

  @override
  String get chatSettings => 'Pengaturan obrolan';

  @override
  String get dataSettings => 'Pengaturan data';

  @override
  String get advancedSettings => 'Pengaturan lanjutan';

  @override
  String get sponsors => 'Sponsor & ucapan terima kasih';

  @override
  String get sponsorsThanks => 'Terima kasih kepada setiap pendukung';

  @override
  String get send => 'Kirim';

  @override
  String get receive => 'Terima';

  @override
  String get clear => 'Hapus';

  @override
  String get copy => 'Salin';

  @override
  String get copied => 'Tersalin';

  @override
  String get version => 'Versi';

  @override
  String get location => 'Lokasi';

  @override
  String get gpsStatus => 'Status GPS';

  @override
  String get myLocation => 'Lokasi saya';

  @override
  String get track => 'Jejak';

  @override
  String get forwardingPath => 'Jalur';

  @override
  String get relatedStations => 'Stasiun terkait';

  @override
  String get openInMap => 'Lihat di peta';

  @override
  String get openInOvital => 'Buka di OvitalMap';

  @override
  String get ovitalOpened => 'Lokasi ditampilkan di OvitalMap';

  @override
  String get ovitalFallback =>
      'Tidak dapat terhubung ke OvitalMap: aktifkan antarmuka web pihak ketiga di Pengaturan → Lanjutan (port 57699). Koordinat sudah disalin; tempel di kotak pencarian OvitalMap.';

  @override
  String get navigate => 'Navigasi';

  @override
  String get messageSent => 'Pesan terkirim';

  @override
  String get enterMessage => 'Ketik pesan';

  @override
  String get noData => 'Tidak ada data';

  @override
  String get searchHint => 'Cari tanda panggil / jenis / grid / komentar…';

  @override
  String get notFound => 'Stasiun tidak ditemukan';

  @override
  String get totalStations => 'Total';

  @override
  String get sortBy => 'Urutkan';

  @override
  String get sortCall => 'Tanda panggil';

  @override
  String get sortRecent => 'Terbaru';

  @override
  String get sortDistance => 'Jarak';

  @override
  String get sortStatus => 'Status';

  @override
  String get typeFilter => 'Filter jenis';

  @override
  String get aprslocusOnly => 'APRSlocus';

  @override
  String get confirmDelete => 'Hapus ini?';

  @override
  String get confirmRestartOobe =>
      'Panduan awal akan dibuka lagi; Anda dapat mengatur ulang tanda panggil, area terima, dan lainnya.\nPengaturan saat ini tetap tersimpan; lanjutkan memakai aplikasi setelah panduan selesai.';

  @override
  String get restartWizard => 'Jalankan panduan lagi';

  @override
  String get restartWizardTitle => 'Jalankan panduan lagi?';

  @override
  String get oobeFilterTitle => 'Pilih area terima';

  @override
  String get oobeFilterDesc =>
      'Pilih negara/wilayah yang ingin diterima. Jika tidak ada yang dipilih, semua stasiun akan diterima tanpa batasan.';

  @override
  String get oobeWelcomeTitle => 'Selamat datang di APRSlocus';

  @override
  String get oobeWelcomeRealMap => 'Peta waktu nyata';

  @override
  String get oobeWelcomeGps => 'Pelaporan posisi GPS';

  @override
  String get oobeWelcomeMsg => 'Pesan APRS';

  @override
  String get oobeWelcomeIs => 'Umpan APRS-IS';

  @override
  String get oobeCallTitle => 'Tanda panggil Anda';

  @override
  String get oobeSymbolTitle => 'Pilih simbol stasiun';

  @override
  String get oobeServerTitle => 'Server (opsional)';

  @override
  String get weatherData => 'Data cuaca';

  @override
  String get fmoInfo => 'Info stasiun FMO';

  @override
  String get aprslocusInfo => 'Info APRSlocus';

  @override
  String get locationInfo => 'Lokasi';

  @override
  String get recentPackets => 'Paket terbaru';

  @override
  String get quickActions => 'Aksi cepat';

  @override
  String get copyCoords => 'Salin koordinat';

  @override
  String get copyGrid => 'Salin grid';

  @override
  String get sender => 'Pengirim';

  @override
  String get time => 'Waktu';

  @override
  String get message => 'Pesan';

  @override
  String get groupChat => 'Obrolan grup';

  @override
  String get newGroup => 'Grup baru';

  @override
  String get sendTo => 'Kirim ke';

  @override
  String get filterRule => 'Aturan filter';

  @override
  String get saveAndApply => 'Simpan & terapkan filter';

  @override
  String get useMyLocation => 'Pakai posisi saya sebagai pusat filter';

  @override
  String get noFixYet => 'Belum ada posisi; lokasi saat ini tidak tersedia';

  @override
  String get invalidCoords => 'Masukkan lintang, bujur, dan radius yang valid';

  @override
  String get filterSaved => 'Filter tersimpan dan diterapkan';

  @override
  String get stationsShown => 'Stasiun';

  @override
  String get settingsDesc => 'Stasiun, lokasi, tautan & data';

  @override
  String get radioCat => 'Stasiun';

  @override
  String get radioCatDesc => 'Tanda panggil · SSID · Simbol';

  @override
  String get beaconCat => 'Pelaporan beacon';

  @override
  String get beaconCatDesc => 'GPS · Beacon · Posisi manual';

  @override
  String get connectionCat => 'Server';

  @override
  String get connectionCatDesc => 'Dua tautan · jangkauan filter';

  @override
  String get displayCat => 'Tampilan';

  @override
  String get displayCatDesc => 'Koordinat · Tema';

  @override
  String get chatCat => 'Obrolan';

  @override
  String get chatCatDesc => 'Riwayat · Kontak';

  @override
  String get dataCat => 'Data';

  @override
  String get dataCatDesc => 'Hapus data lokal';

  @override
  String get advancedCat => 'Lanjutan';

  @override
  String get advancedCatDesc => 'Lab · Pengembang';

  @override
  String get updateCat => 'Pembaruan';

  @override
  String get updateCatDesc => 'Periksa versi baru';

  @override
  String get checkUpdate => 'Periksa pembaruan';

  @override
  String get myStationSettings => 'Stasiun saya';

  @override
  String get myStationSettingsDesc => 'Tanda panggil · SSID · Simbol · Beacon';

  @override
  String get oobeWelcomeDesc => 'Mulai mengatur stasiun APRS Anda';

  @override
  String get oobeCallDesc => 'Masukkan tanda panggil Anda';

  @override
  String get oobeSymbolDesc =>
      'Simbol menunjukkan jenis stasiun Anda dan dikirim bersama beacon posisi';

  @override
  String get oobeServerDesc =>
      'Biarkan kosong untuk tidak menyambung ke server mana pun - aplikasi hanya bekerja secara lokal. Perangkat lunak ini tidak menyediakan maupun merekomendasikan alamat server; jika ingin online, isi server dan port yang Anda percayai sendiri.';

  @override
  String get wizard => 'Panduan penyiapan';

  @override
  String get setStep => 'Langkah';

  @override
  String get chooseSymbol => 'Pilih simbol stasiun';

  @override
  String get settingsSubtitle => 'Koordinat peta & preferensi tampilan';

  @override
  String get stationSettingsSubtitle => 'Tanda panggil, simbol & beacon';

  @override
  String get connectionSettingsSubtitle =>
      'Kedua tautan bisa tersambung bersamaan, dan tiap paket diterima di keduanya.';

  @override
  String get chatSettingsSubtitle => 'Riwayat pesan & kontak';

  @override
  String get dataSettingsSubtitle => 'Manajemen data lokal';

  @override
  String get advancedSettingsSubtitle => 'Lab & alat pengembang';

  @override
  String get stationListTitle => 'Daftar stasiun';

  @override
  String get filters => 'Filter';

  @override
  String get clearAll => 'Hapus semua';

  @override
  String get statusFilter => 'Status';

  @override
  String get typeGroup => 'Jenis';

  @override
  String get appFilter => 'Perangkat lunak';

  @override
  String get mapMenu => 'Menu peta';

  @override
  String get mapTypeTitle => 'Jenis peta';

  @override
  String get selectMapType => 'Pilih jenis peta';

  @override
  String get showTrails => 'Tampilkan jejak';

  @override
  String get showStations => 'Tampilkan stasiun';

  @override
  String get aboutTitle => 'Tentang';

  @override
  String get aboutSubtitle => 'Klien APRS · pelacakan & peta';

  @override
  String get author => 'Penulis';

  @override
  String get codeContributions => 'Kontribusi kode';

  @override
  String get codeContributionI18n => 'Internasionalisasi / UI Inggris';

  @override
  String get codeContributionZhTw => 'UI Tionghoa Tradisional';

  @override
  String get icomTitleSubtitle =>
      'Radio Icom via LAN langsung (IC-705 / IC-9700 / IC-7610 / IC-905): audio PCM 12 kHz dan kontrol CI-V';

  @override
  String get icomLinkStatusTitle => 'Status tautan radio';

  @override
  String icomLinkConnected(String model) {
    return 'Tautan LAN terjalin dengan $model';
  }

  @override
  String get icomLinkHandshaking => 'Belum tersambung atau menjalin';

  @override
  String icomBindHint(String model) {
    return 'Saat aktif, sumber audio APRS langsung terikat ke tautan LAN $model';
  }

  @override
  String get icomLinkPhase => 'Fase tautan';

  @override
  String get icomRfStats => 'Statistik RF';

  @override
  String get icomAudioFmt => '12000 Hz (LPCM 16-bit mono)';

  @override
  String get icomProcessing => 'Memproses...';

  @override
  String get icomDisconnectRadio => 'Putuskan radio';

  @override
  String icomConnectRadio(String model) {
    return 'Sambungkan $model sekarang';
  }

  @override
  String get icomNetworkTitle => 'Setelan jaringan radio';

  @override
  String get icomNetworkSubtitle =>
      'Pilih preset radio lalu atur IP dan kredensial Network User';

  @override
  String get icomModelPreset => 'Preset radio';

  @override
  String get icomIpHint => 'Alamat IP radio';

  @override
  String get icomUserHint => 'Nama Network User radio';

  @override
  String get icomPassHint => 'Kata sandi Network User radio';

  @override
  String get icomCredHint =>
      'Catatan: nama pengguna dan kata sandi harus sama persis dengan Network User Setting di radio.';

  @override
  String get icomCivTitle => 'Kontrol CI-V & transmisi';

  @override
  String get icomCivSubtitle => 'Kontrol otomatis PTT, tunda TX, dan beacon';

  @override
  String get icomRfBeaconHint =>
      'Izinkan radio memancarkan beacon otomatis via RF (half-duplex: dengar dibisukan saat memancar).';

  @override
  String get icomTxDelayLabel => 'Tunda preamble TX (TX Delay, ms)';

  @override
  String get icomCivAddrLabel => 'Alamat CI-V radio (hex)';

  @override
  String get icomControllerAddr => 'Alamat pengontrol';

  @override
  String get icomControllerAddrValue => '0xE0 (bawaan)';

  @override
  String get icomGuideTitle => 'Panduan setelan radio';

  @override
  String get icomGuideSubtitle =>
      'Langkah persiapan yang diperlukan di radio Icom';

  @override
  String get icomGuide1Title => 'Koneksi jaringan';

  @override
  String get icomGuide1Body =>
      'Di IC-705, pilih Connect to Network di MENU → SET → WLAN Set untuk bergabung ke Wi-Fi router, atau Access Point untuk membuat hotspot bagi ponsel; IC-9700 / IC-7610 / IC-905 dapat tersambung ke port LAN router atau lewat jembatan nirkabel.';

  @override
  String get icomGuide2Title => 'Tambah Network User';

  @override
  String get icomGuide2Body =>
      'Masuk ke WLAN Set / Network Set → Network User Setting, tambah pengguna (dengan nama dan kata sandi) lalu izinkan koneksi.';

  @override
  String get icomGuide3Title => 'Pastikan alamat dan port CI-V';

  @override
  String get icomGuide3Body =>
      'Masuk ke MENU → SET → Connectors → CI-V dan pastikan CI-V Address serta port kontrol.';

  @override
  String get icomGuide4Title => 'Atur mode dan frekuensi';

  @override
  String get icomGuide4Body => 'Setel mode radio pada band itu ke FM-D.';

  @override
  String get icomLogTitle => 'Log diagnostik komunikasi radio';

  @override
  String get icomLogSubtitle =>
      'Lihat paket kontrol LAN Icom dan lalu lintas CI-V';

  @override
  String get icomLogEmpty => 'Belum ada log komunikasi';

  @override
  String get icomPhaseOpeningSockets => 'Membuka port…';

  @override
  String get icomPhaseDiscovering => 'Menemukan radio…';

  @override
  String get icomPhaseAuthenticating => 'Masuk ke radio…';

  @override
  String get icomPhaseNegotiating => 'Menjalin aliran audio…';

  @override
  String get icomPhaseOpeningStreams => 'Membuka aliran…';

  @override
  String get icomPhaseReady => 'Tersambung (menunggu audio)';

  @override
  String get icomPhaseReceiving => 'Tersambung (menerima)';

  @override
  String get icomPhaseReconnect => 'Tautan terputus — menyambung ulang…';

  @override
  String get icomPhaseFailed => 'Koneksi gagal';

  @override
  String get icomPhaseUnsupported =>
      'Platform ini tidak mendukung tautan LAN IC-705';

  @override
  String icomSwitchTitle(String model) {
    return 'Radio WLAN ($model)';
  }

  @override
  String get icomLanAddr => 'Alamat radio';

  @override
  String icomCardActive(String model) {
    return 'Mode LAN langsung $model sedang aktif.';
  }

  @override
  String icomConnectingTo(String radio) {
    return 'Menyambungkan ke $radio';
  }

  @override
  String icomConnectTitle(String radio) {
    return 'Sambungkan radio $radio';
  }

  @override
  String icomConnectingSub(String radio, String tnc) {
    return 'Menyambungkan ke $radio ($tnc)…';
  }

  @override
  String icomDescHost(String host) {
    return '$host · RX/TX radio via LAN langsung dan kontrol CI-V';
  }

  @override
  String icomDescRadio(String radio) {
    return 'Kirim/terima dan kontrol $radio via LAN langsung';
  }

  @override
  String get modelIc705Desc =>
      'Radio QRP portabel semua-mode (Wi-Fi AP / STA bawaan)';

  @override
  String get modelIc9700Desc =>
      'Base semua-mode VHF/UHF/1.2GHz (Ethernet LAN / Wi-Fi)';

  @override
  String get modelIc7610Desc =>
      'Base SDR penerima ganda HF/50MHz (Ethernet LAN)';

  @override
  String get modelIc905Desc =>
      'Radio gelombang mikro semua-mode 144MHz–10GHz (Ethernet LAN)';

  @override
  String get modelCustomName => 'Kustom / lainnya';

  @override
  String get modelCustomDesc => 'Alamat dan port CI-V Icom kustom';

  @override
  String get assetWindowsPackage => 'Penginstal Windows';

  @override
  String get assetApkPackage => 'Paket APK';

  @override
  String get honorTagPerseverance => 'Kebugaran';

  @override
  String get agentMode => 'Mode agen';

  @override
  String get agentModeDesc =>
      'Menampilkan kotak obrolan AI untuk mengubah setelan, mengirim pesan, dan mencari stasiun (bawa kunci API sendiri)';

  @override
  String get agentSettings => 'Setelan agen';

  @override
  String get agentSettingsDesc =>
      'URL dasar / kunci / model API dan tindakan yang diizinkan untuk agen';

  @override
  String get agentEnabled => 'Aktifkan agen';

  @override
  String get agentBaseUrl => 'URL dasar API';

  @override
  String get agentApiKey => 'Kunci API';

  @override
  String get agentModel => 'Model';

  @override
  String get agentPreset => 'Preset';

  @override
  String get agentPresetCustom => 'Kustom';

  @override
  String get agentSystemPrompt => 'Prompt sistem (opsional)';

  @override
  String get agentAllowSend => 'Izinkan mengirim pesan';

  @override
  String get agentAllowSendDesc =>
      'Izinkan agen mengirim pesan langsung, grup, dan beacon';

  @override
  String get agentAllowSettings => 'Izinkan mengubah setelan';

  @override
  String get agentAllowSettingsDesc =>
      'Izinkan agen mengubah setelan (mati = hanya baca)';

  @override
  String get agentTest => 'Uji koneksi';

  @override
  String get agentTesting => 'Menguji…';

  @override
  String agentTestOk(String model) {
    return 'Berhasil tersambung: $model';
  }

  @override
  String get agentNeedConfig => 'Isi URL dasar, kunci, dan model API';

  @override
  String get agentChatTitle => 'Asisten agen';

  @override
  String get agentInputHint => 'Beri tahu agen apa yang harus dilakukan…';

  @override
  String get agentSend => 'Kirim';

  @override
  String get agentClear => 'Hapus obrolan';

  @override
  String get agentClearConfirm => 'Hapus percakapan ini?';

  @override
  String get agentWelcome =>
      'Hai, saya asisten agen APRSLocus. Minta saya mengubah setelan, mengirim pesan, atau mencari stasiun. Atur kunci API di \"Setelan agen\" dulu.';

  @override
  String get agentThinking => 'Berpikir…';

  @override
  String agentError(String msg) {
    return 'Kesalahan: $msg';
  }

  @override
  String get agentConfirmTitle => 'Agen ingin menjalankan tindakan';

  @override
  String get agentConfirmRun => 'Izinkan';

  @override
  String get agentConfirmDeny => 'Tolak';

  @override
  String get agentDenied => 'Tindakan ditolak';

  @override
  String get agentExecuted => 'Selesai';

  @override
  String get agentToolResult => 'Hasil alat';

  @override
  String get agentStopped => 'Dihentikan';

  @override
  String get agentStop => 'Hentikan';

  @override
  String get agentOpenSettings => 'Setelan agen';

  @override
  String get agentNeedsEnable => 'Aktifkan \"Mode agen\" di fitur Lab dulu';

  @override
  String agentToolCalling(String name) {
    return 'Menjalankan: $name';
  }

  @override
  String get agentMinimize => 'Perkecil';

  @override
  String get agentApiKeyTip =>
      'Kunci hanya disimpan di perangkat ini dan tidak pernah dikirim ke server APRSlocus.';

  @override
  String get agentPresetHint => 'Isi cepat URL dan model API';

  @override
  String get agentInterfaceSection => 'Konfigurasi API';

  @override
  String get agentPermissions => 'Izin';

  @override
  String get agentMemory => 'Memori jangka panjang';

  @override
  String get agentMemoryDesc =>
      'Biarkan agen mengingat preferensi Anda antar percakapan';

  @override
  String get agentMemoryOn => 'Aktifkan memori jangka panjang';

  @override
  String get agentMemoryHint =>
      'Agen dapat memakai alat ingat/lupakan, atau cukup bilang \"ingat …\". Hanya tersimpan di perangkat ini.';

  @override
  String get agentMemoryEmpty =>
      'Belum ada memori. Bilang \"ingat …\" ke agen untuk menambah.';

  @override
  String get agentMemoryClear => 'Hapus semua memori';

  @override
  String get agentMemoryClearConfirm =>
      'Hapus semua memori jangka panjang? Tidak dapat dibatalkan.';

  @override
  String get agentCompress => 'Kompresi percakapan';

  @override
  String get agentCompressDesc =>
      'Lipat obrolan lama jadi ringkasan saat riwayat memanjang';

  @override
  String get agentCompressOn => 'Aktifkan kompresi otomatis';

  @override
  String get agentCompressHint =>
      'Mengompres di atas ~40 pesan. Ringkasan tetap di prompt sistem.';

  @override
  String get agentCompressNow => 'Kompres sekarang';

  @override
  String get agentCompressNothing => 'Tidak ada yang dikompres';

  @override
  String get agentCompressDone => 'Percakapan dikompres';

  @override
  String get agentAllowNetwork => 'Izinkan permintaan jaringan';

  @override
  String get agentAllowNetworkDesc =>
      'Biarkan agen membuat permintaan HTTP (GET / POST / PUT / DELETE…). Nonaktif secara bawaan; tiap permintaan tetap minta konfirmasi.';

  @override
  String get agentNoFinalAnswer =>
      'Batas aksi per giliran tercapai dan kesimpulan tidak bisa dibuat. Kirim \"lanjutkan\" agar ia meneruskan.';

  @override
  String get agentTool_http_request => 'Buat permintaan jaringan';

  @override
  String get agentTool_save_memory => 'Ingat sebuah fakta';

  @override
  String get agentTool_list_memories => 'Lihat memori';

  @override
  String get agentTool_forget_memory => 'Lupakan sebuah fakta';

  @override
  String get huangyanTitle => 'Pulau Huangyan';

  @override
  String get huangyanBadge => 'Stasiun tersembunyi · wilayah Tiongkok';

  @override
  String get huangyanTagline =>
      'Atol di timur Kepulauan Zhongsha, Laut Tiongkok Selatan — wilayah Tiongkok';

  @override
  String get huangyanShort =>
      'Wilayah Tiongkok · atol di timur Kepulauan Zhongsha, Laut Tiongkok Selatan';

  @override
  String get huangyanGrid => 'OL98gd';

  @override
  String get huangyanGeoHead => 'Geografi';

  @override
  String get huangyanGeoBody =>
      'Pulau Huangyan (juga dikenal sebagai Karang Scarborough) terletak di timur Kepulauan Zhongsha, Laut Tiongkok Selatan. Ini adalah atol besar berbentuk hampir segitiga sama kaki, dengan keliling sekitar 55 km dan luas terumbu sekitar 150 km², melingkupi laguna sepanjang sekitar 15 km. Sebagian besar tepi terumbu terendam; sebagian muncul saat air surut, menjadikannya satu-satunya fitur di Kepulauan Zhongsha yang muncul ke permukaan.';

  @override
  String get huangyanHistoryHead => 'Sejarah';

  @override
  String get huangyanHistory1 =>
      'Tiongkok telah memiliki catatan sejarah tentang Pulau Huangyan sejak berabad-abad lalu. Pada 1297 astronom Dinasti Yuan, Guo Shoujing, mendirikan titik pengamatan di perairan ini dalam \"survei empat laut\"; peta resmi dan dokumen pelayaran berikutnya secara konsisten menempatkannya di dalam wilayah Tiongkok, dan nelayan dari Hainan serta Guangdong turun-temurun melaut di sini dengan nama \"Huangyan\". Peta Barat kemudian memakai nama Karang Scarborough.';

  @override
  String get huangyanHistory2 =>
      'Pada masa modern, Pemerintah Tiongkok terus menjalankan kedaulatan dan yurisdiksi atas Pulau Huangyan beserta perairan di sekitarnya. Pada 1983, Komite Nama Geografi Tiongkok secara resmi mengumumkan nama baku \"Pulau Huangyan\".';

  @override
  String get huangyanHamHead => 'Radio amatir';

  @override
  String get huangyanHamBody =>
      'Dalam radio amatir, Pulau Huangyan dikenal dengan prefiks entitas DXCC BS7. Pada 1995, amatir Tiongkok dan berbagai negara menggelar ekspedisi BS7H, menampilkan atol ini untuk pertama kalinya di udara dan membuatnya dikenal sebagai tujuan DX yang langka dan dicari.';

  @override
  String get huangyanLegal =>
      'Materi pada kartu ini hanya untuk keperluan edukasi radio amatir. Pulau Huangyan adalah wilayah Tiongkok, yang atasnya dan perairan sekitarnya Tiongkok memiliki kedaulatan yang tak terbantahkan.';

  @override
  String get huangyanTagReef => 'Atol karang';

  @override
  String get huangyanTagDxcc => 'DXCC BS7';

  @override
  String get huangyanTagAxis => 'Kepulauan Zhongsha';

  @override
  String get huangyanFootNote =>
      'Disusun dari sumber geografis dan sejarah publik, hanya sebagai referensi.';

  @override
  String get huangyanOpen => 'Buka perkenalan';

  @override
  String get agentTabConnection => 'Koneksi';

  @override
  String get agentTabPermissions => 'Izin';

  @override
  String get agentTabAutomation => 'Otomatisasi';

  @override
  String get agentSystemPromptHint => 'Kosongkan untuk prompt bawaan';

  @override
  String get agentAlwaysAllow => 'Selalu izinkan';

  @override
  String get agentAlwaysAllowDesc =>
      'Alat ini berjalan tanpa bertanya. Ketuk \"Selalu izinkan\" pada bilah konfirmasi untuk menambah.';

  @override
  String get agentAlwaysAllowEmpty =>
      'Belum ada. Ketuk \"Selalu izinkan\" pada bilah konfirmasi.';

  @override
  String get agentAlwaysAllowClear => 'Hapus semua';

  @override
  String get agentAutoReply => 'Balasan otomatis';

  @override
  String get agentAutoReplyDesc =>
      'Agen membalas pesan baru secara otomatis (eksperimental)';

  @override
  String get agentAutoReplyOn => 'Aktifkan balasan otomatis';

  @override
  String get agentAutoReplyHint =>
      'Hanya pesan langsung; dibatasi jam tenang dan jeda; perlu \"Izinkan mengirim pesan\".';

  @override
  String get agentReplyGroups => 'Balas juga di grup';

  @override
  String get agentReplyGroupsDesc =>
      'Bicara otomatis di grup lebih berisiko; mati secara bawaan';

  @override
  String get agentQuietHours => 'Jam tenang';

  @override
  String get agentQuietHoursDesc =>
      'mis. 23:00-07:00; kosong = tanpa batas. Tidak membalas di rentang ini.';

  @override
  String get agentTasks => 'Tugas terjadwal';

  @override
  String get agentTasksDesc => 'Jalankan instruksi nanti secara otomatis';

  @override
  String get agentTasksEmpty => 'Belum ada tugas terjadwal';

  @override
  String get agentTaskNew => 'Tugas terjadwal baru';

  @override
  String get agentTaskPrompt => 'Instruksi';

  @override
  String get agentTaskPromptHint => 'mis. ringkas stasiun satu jam terakhir';

  @override
  String get agentTaskInterval => 'Interval (menit)';

  @override
  String get agentTaskIntervalHint => '0 = sekali; ulang min 1 menit';

  @override
  String get agentTaskCreate => 'Buat';

  @override
  String get agentTaskDelete => 'Hapus';

  @override
  String agentTaskEvery(int n) {
    return 'Setiap $n menit';
  }

  @override
  String get agentTaskOnce => 'Sekali';

  @override
  String agentAutoReplyPrompt(String from, String text) {
    return '[Balasan otomatis] $from mengirim: $text\nKamu boleh memakai alat hanya-baca (stasiun, pesan, …) untuk fakta, tapi jangan mengubah setelan atau mengirim apa pun. Keluarkan hanya pesan balasan.';
  }

  @override
  String get agentTool_get_app_state => 'Baca status aplikasi';

  @override
  String get agentTool_list_groups => 'Daftar grup';

  @override
  String get agentTool_search_stations => 'Cari stasiun';

  @override
  String get agentTool_list_stations => 'Daftar stasiun';

  @override
  String get agentTool_station_detail => 'Detail stasiun';

  @override
  String get agentTool_read_messages => 'Baca pesan';

  @override
  String get agentTool_send_message => 'Kirim pesan';

  @override
  String get agentTool_send_beacon_now => 'Kirim beacon sekarang';

  @override
  String get agentTool_set_preferences => 'Ubah preferensi';

  @override
  String get agentTool_set_station_filters => 'Ubah filter stasiun';

  @override
  String get agentTool_set_nickname => 'Ubah info callsign';

  @override
  String get agentTool_navigate => 'Ganti layar';

  @override
  String get agentTool_create_task => 'Buat tugas terjadwal';

  @override
  String get agentTool_list_tasks => 'Daftar tugas terjadwal';

  @override
  String get agentTool_cancel_task => 'Batalkan tugas terjadwal';

  @override
  String get agentTool_set_connection_server => 'Ubah alamat server';

  @override
  String get agentTool_set_connection_source => 'Ubah sumber koneksi';

  @override
  String get agentTool_connect => 'Hubungkan';

  @override
  String get agentTool_disconnect => 'Putuskan';

  @override
  String get agentTool_nearby_stations => 'Stasiun terdekat';

  @override
  String get agentTool_reply_message => 'Balas pesan';

  @override
  String get agentTool_send_group_message => 'Kirim ke grup';

  @override
  String get agentTool_create_group => 'Buat grup';

  @override
  String get agentTool_set_task_enabled => 'Jeda/lanjutkan tugas';

  @override
  String get agentTool_list_strategy => 'Daftar peta strategi';

  @override
  String get agentTool_strategy_add_point => 'Tambah penanda';

  @override
  String get agentTool_strategy_add_rally => 'Tambah titik kumpul';

  @override
  String get agentTool_strategy_add_circle => 'Tambah lingkaran';

  @override
  String get agentTool_strategy_add_line => 'Tambah garis';

  @override
  String get agentTool_strategy_update => 'Ubah elemen strategi';

  @override
  String get agentTool_strategy_delete => 'Hapus elemen strategi';

  @override
  String get agentTool_strategy_clear => 'Kosongkan peta strategi';

  @override
  String get agentTool_strategy_request_snapshot => 'Minta kirim ulang peta';

  @override
  String get agentTool_unknown => 'Jalankan tindakan';

  @override
  String get agentMessageTasks => 'Pemicu pesan';

  @override
  String get agentMessageTasksDesc =>
      'Jalankan instruksi saat pesan baru masuk';

  @override
  String get agentMessageTasksEmpty => 'Belum ada pemicu pesan';

  @override
  String get agentMessageTaskNew => 'Pemicu pesan baru';

  @override
  String get agentMessageTaskPromptHint => 'mis. catat lokasi pada pesan ini';

  @override
  String get agentMessageTaskEvery => 'Saat pesan masuk';

  @override
  String agentMessageTaskRunPrompt(
    int n,
    String task,
    String from,
    String text,
  ) {
    return '[Pemicu pesan] Tugas pemicu pesan ke-$n aktif.\nInstruksi tugas: $task\nPesan masuk dari $from: $text\nJalankan instruksi tugas dan keluarkan hanya hasil atau kesimpulannya, bukan pemberitahuan ini.';
  }

  @override
  String get agentNoticeTitle => 'Pemberitahuan agen AI';

  @override
  String get agentNoticeAccept => 'Setuju dan aktifkan';

  @override
  String get agentNoticeDecline => 'Nanti saja';

  @override
  String get agentNoticeBody =>
      'Agen mengirim percakapanmu dan data lokal yang dibacanya (stasiun, lokasi, pesan, setelan, …) ke layanan model pihak ketiga yang kamu konfigurasi (mis. OpenAI, DeepSeek, endpoint sendiri) untuk diproses. Jangan bagikan rahasia negara, rahasia dagang, privasi pribadi, atau lokasi sensitif di obrolan.\n\nKamu bertanggung jawab memastikan layanan model yang kamu pilih sah dan patuh aturan, serta menanggung konsekuensi dari transfer data lintas negara atau pemrosesan data pribadi. Kami tidak mengoperasikan layanan tersebut dan tidak memiliki afiliasi, keagenan, atau kemitraan dengannya.\n\nSecara bawaan agen hanya bisa membaca data; tindakan berdampak (mengirim pesan, mengubah setelan) butuh izin terpisah darimu dan konfirmasi tiap kali, dan kamu bisa menonaktifkan agen kapan saja.\n\nDengan menekan \"Setuju dan aktifkan\", kamu menyatakan telah membaca, memahami, dan menerima hal di atas.';

  @override
  String get agentStreamReply => 'Balasan bertahap';

  @override
  String get agentStreamReplyDesc =>
      'Tampilkan teks selagi model menulisnya. Jika backend tidak mendukung streaming, balasan penuh ditampilkan sekaligus — jumlah balasan tidak berkurang.';

  @override
  String get agentToolHistory => 'Riwayat alat';

  @override
  String get agentToolHistoryEmpty =>
      'Belum ada riwayat alat. Minta agen melakukan sesuatu dan setiap panggilan akan muncul di sini.';

  @override
  String agentToolWorking(String tool) {
    return 'Sedang berjalan: $tool';
  }

  @override
  String get agentToolDenied => 'Ditolak';

  @override
  String get agentToolFailed => 'Gagal';

  @override
  String get codeContributionTranslation => 'Terjemahan';

  @override
  String get dataSourceTxHint =>
      'Beacon posisi/status dikirim ke semua jalur terhubung secara default; pesan hanya memakai Jalur pesan yang dipilih.';

  @override
  String get dataSourceTxBadge => 'TX';

  @override
  String get dataSourceIgateHint =>
      'Untuk menjadi gateway (meneruskan paket RF ke internet), aktifkan APRS-IS dan TNC/audio, lalu nyalakan \"Gateway\" di bawah.';

  @override
  String get igateTitle => 'Gateway (iGate)';

  @override
  String get igateSubtitle => 'Teruskan paket RF ke APRS-IS';

  @override
  String get igateEnable => 'Aktifkan gateway';

  @override
  String get igateHint =>
      'Paket yang diterima di RF diteruskan ke APRS-IS, ditandai qAr/qAR dan tanda panggil Anda. Perlu APRS-IS dan sumber RF (TNC/audio/K10/waypoint) aktif.';

  @override
  String get igateNeedRf =>
      'Belum ada sumber RF: centang TNC, audio, K10, atau waypoint di \"Sumber data\" di atas.';

  @override
  String get igateNeedIs => 'APRS-IS belum aktif: centang di atas.';

  @override
  String get igateTwoWay => 'Gateway dua arah (teruskan pesan ke RF)';

  @override
  String get igateTwoWayHint =>
      'Bila aktif, ini **memancar di RF**: hanya pesan point-to-point untuk stasiun yang baru terdengar di RF yang diteruskan. Bila mati, hanya RF→IS.';

  @override
  String get igateStatToIs => 'Diteruskan → APRS-IS';

  @override
  String get igateStatToRf => 'Diteruskan → RF';

  @override
  String get igateStatDup => 'Duplikat dibuang';

  @override
  String get igateResetStats => 'Reset penghitung';

  @override
  String get igateStatRfSeen => 'Diterima di RF';

  @override
  String get igateStatBlocked => 'Ditolak proteksi loop';

  @override
  String get igateStatOwn => 'Penolakan panggilan sendiri';

  @override
  String get igateAllowOwn => 'Unggah paket RF panggilan sendiri';

  @override
  String get igateAllowOwnHint =>
      'Mati secara bawaan: paket RF yang panggilan sumbernya sama dengan panggilan Anda tidak diunggah ke APRS-IS (aturan iGate umum, agar paket yang sudah Anda kirim tidak dimasukkan dua kali). Namun sebagian radio (mis. RT-950 Pro) menghasilkan beacon APRS yang hanya dipancarkan lewat udara dan tidak pernah sampai ke internet — tautan Bluetooth ini satu-satunya jalur, sehingga aturan itu akan menahannya selamanya. Jika dinyalakan, paket tersebut juga diunggah (dengan jalur qAR,panggilan-Anda). Syarat: radio memang mengirim ulang transmisinya sendiri ke TNC — pantau penghitung frame RX di halaman perangkat saat radio memancar.';

  @override
  String get igateRfDown =>
      'Tautan RF terputus, gateway tidak dapat meneruskan apa pun. Jika “Diterima di RF” tetap 0, paket tidak sampai — periksa status TNC/audio/K10/waypoint (baud serial, perangkat menyala), bukan gateway-nya.';

  @override
  String get igateIsDown =>
      'APRS-IS belum terhubung, gateway tidak punya tujuan penerusan. Penghitung baru bergerak setelah tersambung (lihat kartu status tautan).';

  @override
  String get igateNoRfTraffic =>
      'Tidak ada paket yang terdengar di RF: kondisi gateway sudah lengkap tetapi **tidak ada yang diteruskan**. Ini bukan masalah gateway — paket tidak sampai ke aplikasi. Periksa hulu: volume dan squelch radio, antena, apakah ada yang benar-benar memancar, dan halaman log untuk lalu lintas RF apa pun.';

  @override
  String get igateAllRejected =>
      'Paket RF diterima tetapi semuanya ditolak proteksi loop: membawa TCPIP*/TCPXX* atau q-construct, artinya berasal dari internet, dan mengirimnya kembali akan memperbanyak paket yang sama. Ini **bekerja dengan benar**, bukan kerusakan.';

  @override
  String grpSysJoined(String call) {
    return '$call bergabung ke grup';
  }

  @override
  String grpSysLeft(String call) {
    return '$call keluar dari grup';
  }

  @override
  String grpSysJoinReq(String call) {
    return '$call meminta bergabung';
  }

  @override
  String grpSysDeclined(String call) {
    return '$call menolak undangan';
  }

  @override
  String get grpInviteTitle => 'Undangan grup';

  @override
  String grpInviteBody(String from, String name) {
    return '$from mengundang Anda ke \"$name\"';
  }

  @override
  String get grpNameInvalid =>
      'Nama grup tidak boleh kosong atau berisi titik dua/baris baru';

  @override
  String grpNameTooLong(int max) {
    return 'Nama grup maksimal $max karakter (lebih panjang membuat undangan melebihi batas pesan APRS)';
  }

  @override
  String grpInviteSent(int n) {
    return 'Undangan dikirim ke $n anggota';
  }

  @override
  String get grpSelfPending => 'Menunggu pemilik grup';

  @override
  String get deviceOverviewTitle => 'Perangkat';

  @override
  String get deviceOverviewSubtitle =>
      'Sumber data, status tautan, dan uji mandiri';

  @override
  String get deviceCurrentLink => 'Tautan saat ini';

  @override
  String get deviceCurrentLinkDesc =>
      'Ringkasan hanya-baca — ubah parameter di sub-halaman';

  @override
  String get deviceEntries => 'Perangkat & parameter';

  @override
  String get deviceEntriesDesc =>
      'Satu sub-halaman per tautan, setelannya masing-masing';

  @override
  String get tncDeviceTitle => 'Perangkat & parameter TNC';

  @override
  String get tncDeviceDesc =>
      'Binding Bluetooth/serial, string init, parameter KISS, uji pancar';

  @override
  String get deviceLogTitle => 'Log tautan';

  @override
  String get deviceLogDesc =>
      'Menampilkan log sumber saat ini (TNC / audio otomatis)';

  @override
  String get tncInitTitle => 'String init TNC';

  @override
  String get tncInitSubtitle =>
      'Dikirim baris demi baris setelah terhubung (setara kiss.init APRSdroid)';

  @override
  String get tncInitTip =>
      'Bila TNC menerima tetapi tidak memancar, coba di sini dulu: banyak modul TNC Bluetooth/serial menyala dalam mode perintah dan perlu KISS ON / RESTART agar mau meneruskan dalam KISS. Satu perintah per baris (CRLF ditambahkan otomatis).';

  @override
  String get tncInitDelay => 'Jeda per baris (ms)';

  @override
  String get tncInitDelayTip =>
      'Jeda antar baris. Modul butuh waktu memproses perintah; terlalu singkat bisa terlewat';

  @override
  String get tncInitSendAction => 'Kirim string init sekarang';

  @override
  String tncInitSent(int n) {
    return '$n baris init terkirim';
  }

  @override
  String get tncInitEmpty => 'String init belum diisi';

  @override
  String get tncPushParams => 'Kirim parameter KISS saat terhubung';

  @override
  String get tncPushParamsTip =>
      'Mati secara bawaan (sama seperti APRSdroid). Bila aktif, nilai di atas dikirim ke TNC saat terhubung dan menimpa konfigurasinya — nilai yang tidak cocok bisa membuatnya terus menunggu tanpa memancar, jadi aktifkan hanya bila ingin dikelola terpusat.';

  @override
  String get tncTxTestTitle => 'Uji pancar';

  @override
  String get tncTxTestSubtitle =>
      'Menulis satu bingkai uji ke TNC untuk memisahkan masalah tautan vs TNC';

  @override
  String get tncTxTestHint =>
      'Yang dikirim adalah bingkai status (tanpa koordinat), jadi tidak memindahkan stasiun Anda di aprs.fi. Bila tertulis \"tertulis\" tetapi tetap tidak memancar, masalahnya di sisi TNC: coba string init (KISS ON / RESTART) dulu, lalu periksa TxDelay dan okupansi kanal.';

  @override
  String get tncTxTestAction => 'Tulis bingkai uji';

  @override
  String get tncTxTestOkPrefix => 'Tertulis';

  @override
  String tncTxTestOk(String n) {
    return 'Tertulis ke TNC (total $n bingkai). Bila radio tetap tidak memancar, masalahnya di sisi TNC: coba string init atau periksa TxDelay.';
  }

  @override
  String tncTxTestFail(String err) {
    return 'Tidak tertulis: $err';
  }

  @override
  String get tncNeedConnected => 'Hubungkan TNC dulu';

  @override
  String msgLenCounter(int chars, int bytes) {
    return '$chars/67 karakter · total $bytes/512 byte';
  }

  @override
  String msgOverSpecAsk(int chars) {
    return 'Pesan ini $chars karakter, melebihi batas spesifikasi APRS yaitu 67. Sebagian besar klien masih bisa menampilkannya, tetapi sebagian klien/gateway memotong atau menolaknya, sehingga stasiun lawan mungkin tidak dapat mengurainya. Tetap kirim?';
  }

  @override
  String msgOverServerLimit(int bytes, int over) {
    return 'Paket berukuran $bytes byte, melebihi batas 512 byte per baris APRS-IS. Server mungkin membuang seluruh paket (bahkan header tidak sampai). Mohon perpendek sekitar $over byte.';
  }

  @override
  String get msgSendAnyway => 'Tetap kirim';

  @override
  String get msgSpecLimitHint =>
      'Spesifikasi APRS menyarankan pesan di bawah 67 karakter: teks yang lebih panjang dapat terpotong atau gagal diurai di sebagian klien.';

  @override
  String get msgBlockedTooLong =>
      'Pengiriman diblokir: paket melebihi batas APRS-IS';

  @override
  String get beaconRfBeaconOff => 'Beacon RF mati';

  @override
  String get beaconRfEnableHint =>
      'Pemancaran otomatis pada sumber RF memerlukan sakelar \"Beacon RF\". Sebelum itu posisi tidak dipancarkan otomatis (hitung mundur juga tidak berjalan).';

  @override
  String get beaconRfEnableAction => 'Aktifkan beacon RF';

  @override
  String get beaconRfEnabled => 'Beacon RF aktif — akan memancar sesuai jadwal';

  @override
  String get beaconRfEnableWarn =>
      'Pemancaran memakai tanda panggil Anda — patuhi lisensi';

  @override
  String get diagTitle => 'Uji mandiri tautan';

  @override
  String get diagSubtitle =>
      'Memeriksa protokol, izin, dan perangkat lapis demi lapis';

  @override
  String get diagRun => 'Jalankan uji';

  @override
  String get diagRunning => 'Menguji…';

  @override
  String diagPassed(int n) {
    return '$n lulus';
  }

  @override
  String diagFailed(int n) {
    return '$n gagal';
  }

  @override
  String get diagHint =>
      'Uji protokol bisa jalan tanpa radio: pastikan perangkat lunak dulu, lalu cek perangkat dan kabel';

  @override
  String get diagTncSection => 'TNC (KISS / AX.25)';

  @override
  String get diagAudioSection => 'Audio (AFSK 1200)';

  @override
  String get diagKissEscape => 'Escape KISS';

  @override
  String get diagKissEscapeFail =>
      'Gagal membalik escape KISS (masalah perangkat lunak — ganti perangkat tidak membantu)';

  @override
  String get diagAx25 => 'Pembingkaian AX.25';

  @override
  String get diagAx25Fail => 'Pengodean AX.25 gagal (format paket salah)';

  @override
  String diagAx25Mismatch(String got) {
    return 'Hasil bolak-balik AX.25 tidak cocok: $got';
  }

  @override
  String get diagFcs => 'Pemeriksaan FCS';

  @override
  String get diagFcsFail =>
      'Pemeriksaan FCS salah (perubahan satu byte harus ditolak)';

  @override
  String get diagTncLoopback => 'Loop protokol TNC';

  @override
  String diagTncLoopbackOk(int len) {
    return 'Bolak-balik KISS/AX.25 identik ($len byte)';
  }

  @override
  String get diagAfskLoopback => 'Loop modem AFSK';

  @override
  String diagAfskLoopbackOk(int samples, int rate) {
    return 'Modulasi → demodulasi identik ($samples sampel @${rate}Hz)';
  }

  @override
  String diagAfskLoopbackFail(int n) {
    return '$n bingkai terdekode — seharusnya 1';
  }

  @override
  String get diagAfskLevelFail =>
      'Level gelombang terlalu rendah (hampir senyap)';

  @override
  String get diagPlatform => 'Dukungan platform';

  @override
  String diagPlatformOk(String name) {
    return 'Tersedia · backend $name';
  }

  @override
  String get diagTncPlatformNo => 'Tautan TNC tidak didukung di platform ini';

  @override
  String get diagAudioPlatformWarn =>
      'Tanpa audio waktu-nyata — mode berkas WAV tetap tersedia';

  @override
  String get diagNoRealtime => 'bukan waktu-nyata';

  @override
  String get diagPermission => 'Izin mikrofon';

  @override
  String get diagPermissionOk => 'Diberikan';

  @override
  String get diagSkipped => 'Dilewati (platform tidak didukung)';

  @override
  String get diagCapture => 'Penangkapan audio';

  @override
  String diagCaptureOk(int bytes, int rate) {
    return 'Menerima $bytes byte @${rate}Hz';
  }

  @override
  String get diagCaptureNoData =>
      'Tidak ada data audio — periksa perangkat masukan dan izin';

  @override
  String diagCaptureFailed(String err) {
    return 'Gagal memulai penangkapan: $err';
  }

  @override
  String get diagSpeaker => 'Keluaran speaker';

  @override
  String get diagSpeakerOk => 'Nada uji diputar';

  @override
  String diagSpeakerFail(String err) {
    return 'Pemutaran gagal: $err';
  }

  @override
  String get diagFileIo => 'I/O berkas WAV';

  @override
  String diagFileIoOk(int rate) {
    return 'Tulis → baca → dekode identik @${rate}Hz';
  }

  @override
  String diagFileWriteFail(String err) {
    return 'Gagal menulis berkas: $err';
  }

  @override
  String get diagFileReadFail => 'Gagal membaca berkas';

  @override
  String get diagFileDecodeFail =>
      'Tidak ada paket terdekode dari berkas (mungkin bukan rekaman AFSK 1200)';

  @override
  String get connAudioSourceHint =>
      'Mode audio tidak memakai server, filter, atau setelan KISS';

  @override
  String get testTxTitle => 'Uji pancar';

  @override
  String get testTxDesc =>
      'Mengirim paket status untuk membuktikan tautan benar-benar ke udara';

  @override
  String get testTxAction => 'Pancarkan bingkai uji';

  @override
  String get testTxSent => 'Bingkai uji diberikan ke tautan';

  @override
  String testTxFail(String err) {
    return 'Bingkai uji gagal: $err';
  }

  @override
  String get testTxNeedsConnect => 'Hubungkan tautan dulu';

  @override
  String get testTxHint =>
      'Ini **benar-benar memancar** (paket status, tanpa koordinat). Pastikan sesuai lisensi dan tanda panggil Anda';

  @override
  String get audioStatsTitle => 'Statistik audio';

  @override
  String audioStatRx(int n) {
    return '$n bingkai diterima';
  }

  @override
  String audioStatTx(int n) {
    return '$n bingkai terkirim';
  }

  @override
  String audioStatDrop(int n) {
    return '$n byte dibuang saat memancar';
  }

  @override
  String get audioRestart => 'Mulai ulang tautan audio';

  @override
  String get audioTxDisabled => '\"Izinkan pancar\" mati — hanya menerima';

  @override
  String get audioLoopbackHint =>
      'Pemeriksaan benar-benar melakukan modulasi→demodulasi; di Android mikrofon dijeda saat mengirim (half duplex)';

  @override
  String get notifAudioConnected => 'Tautan audio aktif';

  @override
  String get notifAudioDisconnected => 'Tautan audio terputus';

  @override
  String connConnectingAudio(String name) {
    return 'Membuka audio ($name)…';
  }

  @override
  String connAudioConnected(String rate) {
    return 'Tautan audio aktif · $rate';
  }

  @override
  String connRetryAudio(int seconds) {
    return 'Gagal membuka audio · coba lagi dalam ${seconds}s…';
  }

  @override
  String connRetryAudioDetail(String detail, int seconds) {
    return 'Audio gagal ($detail) · coba lagi dalam ${seconds}s…';
  }

  @override
  String connAudioLinkLost(int seconds) {
    return 'Tautan audio terputus · menyambung ulang dalam ${seconds}s…';
  }

  @override
  String connAudioPositionSent(String call) {
    return 'Terkirim via audio · posisi terkirim ($call)';
  }

  @override
  String get dataSourceAudio => 'Audio (kartu suara)';

  @override
  String get dataSourceAudioDesc =>
      'AFSK 1200 ke/dari radio lewat mic/speaker atau kabel kartu suara';

  @override
  String get audioSettings => 'Audio (TNC kartu suara)';

  @override
  String get audioSettingsSubtitle =>
      'Kirim/terima paket AFSK 1200 dengan kartu suara';

  @override
  String get audioBackend => 'Backend audio';

  @override
  String get audioBackendMode => 'Mesin audio';

  @override
  String get audioBackendAuto => 'Otomatis (utamakan WASAPI)';

  @override
  String get audioBackendWasapi => 'WASAPI';

  @override
  String get audioBackendWinmm => 'winmm (kompatibilitas)';

  @override
  String get audioBackendTip =>
      'WASAPI mengonversi format perangkat dan mendukung loopback sistem; winmm hanya cadangan kompatibilitas.';

  @override
  String get audioLoopback => 'Tangkap pemutaran sistem (loopback)';

  @override
  String get audioLoopbackTip =>
      'Merekam suara yang sedang diputar komputer tanpa kabel virtual; matikan saat menangkap input radio atau kartu suara USB.';

  @override
  String get audioLoopbackDeviceHint =>
      'Daftar ini menampilkan perangkat pemutaran (loopback sistem)';

  @override
  String get audioBackendChanged =>
      'Mesin audio diubah; sambungkan ulang untuk menerapkan';

  @override
  String get audioWasapiFallback => 'WASAPI tidak tersedia; beralih ke winmm';

  @override
  String get audioUnsupported =>
      'Audio waktu-nyata tidak didukung di platform ini (mode berkas WAV tersedia)';

  @override
  String get audioNeedPermission =>
      'Izin mikrofon (RECORD_AUDIO) diperlukan — berikan lalu coba lagi';

  @override
  String get audioCaptureTitle => 'Penangkapan audio';

  @override
  String get audioCaptureDesc => 'Demodulasi AFSK 1200 dari masukan mic/line';

  @override
  String get audioCaptureStart => 'Mulai tangkap';

  @override
  String get audioCaptureStop => 'Hentikan';

  @override
  String get audioSampleRate => 'Laju sampel';

  @override
  String get audioSampleRateTip =>
      '22050Hz adalah nilai umum TNC kartu suara; pakai 44100/48000 bila tidak didukung. Mengubahnya memulai ulang penangkapan';

  @override
  String get audioLevel => 'Level masukan';

  @override
  String get audioLevelTip =>
      'Meter naik saat ada sinyal; \"Demod terkunci\" menyala saat AFSK terdeteksi';

  @override
  String get audioSynced => 'Demod terkunci';

  @override
  String get audioUnlocked => 'Tidak terkunci';

  @override
  String audioBadFrames(int n) {
    return '$n dekode dibatalkan (derau/kehilangan sinkron)';
  }

  @override
  String get audioBaud => 'Laju bit';

  @override
  String get audioTones => 'Nada (mark/space)';

  @override
  String get audioTxTitle => 'Pemancaran audio';

  @override
  String get audioTxDesc =>
      'Mendengarkan sebelum memancar untuk menghindari tabrakan';

  @override
  String get audioTxEnabled => 'Izinkan pancar';

  @override
  String get audioTxEnabledTip =>
      'Jika mati, hanya menerima — praktis bila hanya ingin memantau beacon';

  @override
  String get audioTxDelayTip =>
      'Panjang preamble: memberi waktu demod lawan mengunci dan PTT radio aktif';

  @override
  String get audioToneMark => 'Nada mark (Hz)';

  @override
  String get audioToneSpace => 'Nada space (Hz)';

  @override
  String get audioMarkTip =>
      'Bell 202 menetapkan mark 1200Hz / space 2200Hz; toleransinya hanya beberapa Hz';

  @override
  String get audioSpaceTip =>
      'Nada space. Bersama mark menentukan shift FSK (nominal 1000Hz)';

  @override
  String get audioBaudTip =>
      'APRS di VHF selalu 1200 bd (Bell 202); 300 untuk HF';

  @override
  String get audioTxDelayLabel => 'Preamble Tx (ms)';

  @override
  String get audioTnc2Tip =>
      'Format SRC>DEST,PATH:info, mis. BG7LZQ-9>APALOC:>TEST';

  @override
  String get audioCsmaWait => 'Tunggu kanal bebas (ms)';

  @override
  String get audioCsmaWaitTip =>
      'Berapa lama menunggu saat kanal sibuk; 0 = langsung pancar';

  @override
  String get audioStopTx => 'Hentikan pancar';

  @override
  String get audioWavTitle => 'Mode berkas WAV';

  @override
  String get audioWavDesc =>
      'Dekode rekaman secara offline, atau ekspor paket sebagai audio';

  @override
  String get audioWavPath => 'Jalur berkas';

  @override
  String get audioWavDecodeAction => 'Dekode WAV ini';

  @override
  String get audioWavExportAction => 'Ekspor paket ini';

  @override
  String get audioWavTnC2 => 'Paket untuk ekspor (TNC2)';

  @override
  String get audioWavNone =>
      'Tidak ada paket terdekode (mungkin bukan rekaman AFSK 1200)';

  @override
  String audioWavFound(int n) {
    return '$n paket terdekode';
  }

  @override
  String audioWavWritten(String path) {
    return 'Ditulis ke $path';
  }

  @override
  String audioWavFailed(String err) {
    return 'Gagal baca/tulis berkas: $err';
  }

  @override
  String connTncConnected(String arg) {
    return 'TNC terhubung · $arg';
  }

  @override
  String connTncPositionSent(String arg) {
    return 'TNC terhubung · posisi terkirim ($arg)';
  }

  @override
  String connRetryTnc(int n) {
    return 'Koneksi TNC gagal · mencoba lagi dalam ${n}s…';
  }

  @override
  String connRetryTncDetail(String e, int n) {
    return 'Koneksi TNC gagal ($e) · mencoba lagi dalam ${n}s…';
  }

  @override
  String connTncLinkLost(int n) {
    return 'Tautan TNC terputus · menyambung ulang dalam ${n}s…';
  }

  @override
  String get tncErrNoDevice => 'belum ada perangkat TNC';

  @override
  String get tncErrUnsupported => 'tidak didukung di platform ini';

  @override
  String get tncErrNotConnected => 'tautan belum tersambung';

  @override
  String get tncErrOpenRead => 'tidak bisa membuka perangkat untuk membaca';

  @override
  String get tncErrOpenWrite =>
      'tidak bisa membuka perangkat untuk menulis — port COM Windows bersifat eksklusif; periksa aplikasi lain';

  @override
  String get tncErrBadFormat => 'paket tidak valid';

  @override
  String get tncErrFrameTooLong => 'bingkai melebihi batas ukuran';

  @override
  String get tncErrTimeout => 'waktu habis';

  @override
  String get translateMyLang => 'Bahasa saya';

  @override
  String get translateMyLangHint =>
      'Pesan dari lawan bicara diterjemahkan ke bahasa ini';

  @override
  String get translatePeerLang => 'Bahasa lawan bicara';

  @override
  String get translatePeerUnknownHint => 'Dikenali otomatis dari pesan mereka';

  @override
  String get translateLearned => 'Terdeteksi otomatis';

  @override
  String get translatePeerUnknown =>
      'Bahasa lawan bicara belum diketahui — atur di pengaturan terjemahan, atau akan terdeteksi setelah beberapa pesan mereka';

  @override
  String get translateSideIncoming => 'diterima';

  @override
  String get translateSideOutgoing => 'terkirim';

  @override
  String get translateToMeTag => 'untuk saya';

  @override
  String get translateToPeerTag => 'yang mereka baca';

  @override
  String get translateContrast => 'Tampilkan asli dan terjemahan bersama';

  @override
  String get translateContrastTip =>
      'Jika mati hanya terjemahan yang tampil (aslinya lewat tekan lama)';

  @override
  String get translateProviderFree => 'Gratis (tanpa kunci)';

  @override
  String get translateProviderFreeDesc =>
      'Langsung pakai · memakai endpoint publik yang bisa dibatasi atau tidak stabil';

  @override
  String translateFreeFailed(String e) {
    return 'Endpoint gratis sedang tidak tersedia ($e) · ganti ke Google / Baidu / kustom di pengaturan';
  }

  @override
  String get translateProviderAuto => 'Otomatis (disarankan)';

  @override
  String get translateProviderAutoDesc =>
      'Mencoba beberapa endpoint tanpa kunci dan memakai hasil terjemahan pertama yang válid';

  @override
  String get translateProviderGooglePublic =>
      'Endpoint publik Google (tanpa kunci)';

  @override
  String get translateProviderGooglePublicDesc =>
      'Kualitas baik, tetapi bisa dibatasi (teramati 429)';

  @override
  String get translateProviderMyMemory => 'MyMemory (tanpa kunci)';

  @override
  String get translateProviderMyMemoryDesc =>
      'API gratis resmi, tetapi berupa memori terjemahan: mengembalikan teks asli bila tidak ada kecocokan';

  @override
  String get translateProviderLibre => 'LibreTranslate (bisa self-host)';

  @override
  String get translateProviderLibreDesc =>
      'Open source; paling andal bila di-self-host. Instans publik kini butuh kunci dan sering tanpa bahasa Tionghoa';

  @override
  String get translateLibreUrl => 'URL instans';

  @override
  String get translateLibreKey =>
      'Kunci API instans (perlu untuk publik; kosongkan bila self-host)';

  @override
  String get translateUsedProvider => 'Yang dipakai';

  @override
  String get translateUntranslated =>
      'Endpoint tidak benar-benar menerjemahkan (mengembalikan teks asli) — mencoba yang berikutnya';

  @override
  String translateAutoAllFailed(String e) {
    return 'Semua endpoint tanpa kunci gagal ($e) · beralih ke kunci Google/Baidu atau instans sendiri di pengaturan';
  }

  @override
  String get translateLangUnsupported =>
      'Penyedia ini tidak bisa menerjemahkan ke bahasa itu · coba “Otomatis” atau penyedia lain';

  @override
  String get translateLangScopeNote =>
      'Cakupan bahasa tiap penyedia berbeda (mis. Baidu standar mendukung bahasa Indonesia “id”, tetapi tidak semua arah) — bila tidak didukung, aplikasi menyarankan Otomatis atau penyedia lain';

  @override
  String get langNameZh => 'Tionghoa Sederhana';

  @override
  String get langNameZhTw => 'Tionghoa Tradisional';

  @override
  String get langNameEn => 'Inggris';

  @override
  String get langNameJa => 'Jepang';

  @override
  String get langNameKo => 'Korea';

  @override
  String get langNameEs => 'Spanyol';

  @override
  String get langNameFr => 'Prancis';

  @override
  String get langNameDe => 'Jerman';

  @override
  String get langNameRu => 'Rusia';

  @override
  String get langNamePt => 'Portugis';

  @override
  String get langNameIt => 'Italia';

  @override
  String get langNameId => 'Indonesia';

  @override
  String get langNameTh => 'Thai';

  @override
  String get langNameVi => 'Vietnam';

  @override
  String get langNameAr => 'Arab';

  @override
  String get translateOutgoing =>
      'Terjemahkan ke bahasa mereka sebelum mengirim';

  @override
  String get translateOutgoingTip =>
      'Jika aktif, teks diterjemahkan ke bahasa mereka sebelum dikirim — pastikan mereka bisa membacanya';

  @override
  String get translateInput => 'Terjemahkan isi';

  @override
  String translateOutPreview(String text) {
    return 'Akan dikirim: $text';
  }

  @override
  String translateOutPreviewHint(String lang) {
    return 'Diterjemahkan ke $lang · ketuk kirim untuk mengirim ini';
  }

  @override
  String get translateOutCancel => 'Batalkan terjemahan';

  @override
  String get translateOutNeedPeer =>
      'Bahasa mereka belum diketahui — atur di pengaturan terjemahan percakapan';

  @override
  String translateSentAs(String text) {
    return 'Dikirim dalam bahasa mereka: $text';
  }

  @override
  String translateTooLongAfter(int n) {
    return 'Terjemahan melebihi batas panjang ($n karakter) — tidak dikirim';
  }

  @override
  String get dateToday => 'Hari ini';

  @override
  String get dateYesterday => 'Kemarin';

  @override
  String dateDividerFull(int y, int m, int d, String w) {
    return '$d/$m/$y $w';
  }

  @override
  String dateWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': 'Sen',
      '2': 'Sel',
      '3': 'Rab',
      '4': 'Kam',
      '5': 'Jum',
      '6': 'Sab',
      '7': 'Min',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get translate => 'Terjemahkan';

  @override
  String get translateText => 'Terjemahkan teks';

  @override
  String get translateSettings => 'Pengaturan terjemahan';

  @override
  String get translateSettingsSubtitle =>
      'Penyedia, bahasa, dan terjemahan otomatis';

  @override
  String get translateProvider => 'Penyedia';

  @override
  String get translateProviderGoogle => 'Google Terjemahan';

  @override
  String get translateProviderBaidu => 'Baidu Terjemahan';

  @override
  String get translateProviderCustom => 'Kustom';

  @override
  String get translateGoogleKey => 'Kunci API Google';

  @override
  String get translateGoogleKeyTip =>
      'Kunci API untuk Google Cloud Translation v2 — buat di konsol Google Cloud';

  @override
  String get translateBaiduAppId => 'App ID Baidu';

  @override
  String get translateBaiduKey => 'Kunci rahasia Baidu';

  @override
  String get translateBaiduTip =>
      'Ajukan terjemahan teks umum di platform Baidu Translate; kunci hanya disimpan di perangkat ini';

  @override
  String get translateCustomUrl => 'URL endpoint';

  @override
  String get translateCustomMethod => 'Metode HTTP';

  @override
  String get translateCustomHeaders => 'Header (JSON)';

  @override
  String get translateCustomBody => 'Templat body';

  @override
  String translateCustomBodyTip(String text, String from, String to) {
    return 'Placeholder: $text, $from, $to. Diabaikan bila metode GET';
  }

  @override
  String get translateCustomResultPath => 'Jalur JSON hasil';

  @override
  String get translateCustomResultPathTip =>
      'Jalur dengan titik dan indeks larik, mis. data.translations.0.translatedText';

  @override
  String get translateTest => 'Uji terjemahan';

  @override
  String translateTestOk(String text) {
    return 'Penyedia berfungsi: $text';
  }

  @override
  String get translateNeedConfig =>
      'Konfigurasikan penyedia terjemahan lebih dulu';

  @override
  String translateFailed(String e) {
    return 'Terjemahan gagal: $e';
  }

  @override
  String get translateTargetLang => 'Terjemahkan ke';

  @override
  String get translateSourceLang => 'Bahasa sumber';

  @override
  String get translateAuto => 'Terjemahkan pesan masuk otomatis';

  @override
  String get translateAutoTip =>
      'Berlaku hanya untuk percakapan ini; hanya menerjemahkan pesan masuk';

  @override
  String get translateShowOriginal => 'Tampilkan asli';

  @override
  String get translateShowTranslation => 'Tampilkan terjemahan';

  @override
  String get translateRetry => 'Terjemahkan ulang';

  @override
  String get translateTranslating => 'Menerjemahkan…';

  @override
  String get translateCopyOriginal => 'Salin asli';

  @override
  String get translateCopyResult => 'Salin terjemahan';

  @override
  String get translateLangAuto => 'Deteksi otomatis';

  @override
  String get translateSameLang =>
      'Terjemahan sama dengan aslinya · mungkin tidak perlu diterjemahkan, atau penyedia gagal';

  @override
  String get translateNotNeeded =>
      'Tidak ada yang perlu diterjemahkan (angka / simbol / tanda panggil)';

  @override
  String translateBubbleCount(int n) {
    return '$n diterjemahkan';
  }

  @override
  String get translatePrivacyNote =>
      'Terjemahan mengirim teks pesan ke penyedia pihak ketiga pilihan Anda; pertimbangkan privasi';

  @override
  String get notifTncConnected => 'TNC terhubung';

  @override
  String get notifTncDisconnected => 'TNC terputus';

  @override
  String get dataSourceTitle => 'Sumber data';

  @override
  String get dataSourceSubtitle => 'Dari mana paket berasal';

  @override
  String get dataSourceAprsIs => 'APRS-IS';

  @override
  String get dataSourceAprsIsDesc => 'Jaringan APRS global lewat internet';

  @override
  String get dataSourceTnc => 'TNC';

  @override
  String get dataSourceTncDesc =>
      'Kirim dan terima lewat udara via TNC Bluetooth atau serial';

  @override
  String get dataSourceSwitchHint =>
      'Mengganti sumber data akan memutus koneksi saat ini';

  @override
  String get honorResetRow => 'Hapus kehormatan yang dibaca';

  @override
  String get honorResetTitle => 'Hapus kehormatan yang dibaca?';

  @override
  String get honorResetConfirm =>
      'Menghapus catatan “sudah dibaca” sehingga semua kehormatan yang sudah Anda miliki ditampilkan lagi saat berikutnya.';

  @override
  String get honorResetButton => 'Hapus';

  @override
  String get honorResetDone => 'Kehormatan yang dibaca dihapus';

  @override
  String get heatLevel => 'Tingkat peta panas';

  @override
  String get heatLevelLow => 'Ringan';

  @override
  String get heatLevelMid => 'Sedang';

  @override
  String get heatLevelHigh => 'Kuat';

  @override
  String get mapLabelsAlways => 'Selalu tampilkan label peta';

  @override
  String get mapRecent => 'Tampilkan terbaru';

  @override
  String get mapLabelsAlwaysDesc =>
      'Selalu tampilkan label callsign setiap stasiun di peta, berapa pun jumlah stasiun atau tingkat zoom.';

  @override
  String get startFromFavorites => 'Mulai dari stasiun favorit';

  @override
  String get boxConnectAction => 'Sambung kotak';

  @override
  String get boxLinkUnsupported =>
      'Tautan kotak tidak didukung di platform ini (perlu Bluetooth atau serial USB)';

  @override
  String get boxNoDevicePaired =>
      'Perangkat tidak ditemukan - pasangkan kotak di pengaturan Bluetooth sistem, atau tancapkan kabel serial USB (OTG)';

  @override
  String get dataNoticeTitle => 'Pemberitahuan Data & Jaringan';

  @override
  String get dataNoticeBody =>
      'Menyambung ke server APRS pihak ketiga adalah pilihan Anda sendiri. Perangkat lunak ini tidak menyediakan, mengoperasikan, maupun merekomendasikan alamat server apa pun.\n\nSetelah tersambung, callsign, posisi, pesan, dan konten lain Anda mengalir melalui server tersebut dan jaringan APRS-IS, dan dapat diterima, disimpan, atau diarsipkan secara publik oleh pihak lain. APRS bersifat terbuka: jangan kirim rahasia negara, rahasia dagang, data pribadi, atau informasi lokasi yang sensitif.\n\nAnda harus memastikan server yang Anda sambungi dan penggunaan Anda sah, dan Anda menanggung tanggung jawab atas transfer data lintas negara, pemrosesan data pribadi, dan regulasi radio. Kami tidak mengoperasikan server apa pun dan tidak memiliki afiliasi, agensi, atau kerja sama dengan server pihak ketiga mana pun.\n\nDengan menekan \"Setuju dan sambung\", Anda menyatakan telah membaca, memahami, dan menerima hal di atas (lihat Pasal 2.4, 2.5, dan 4.8 Ketentuan Penggunaan).';

  @override
  String get dataNoticeAccept => 'Setuju dan sambung';

  @override
  String get dataNoticeDecline => 'Jangan dulu';

  @override
  String get blTitle => 'Perangkat ini telah dibatasi';

  @override
  String get agentAuthTitle => 'Agen memerlukan otorisasi';

  @override
  String get agentAuthBody =>
      'Agen tidak terbuka untuk pengguna umum. Unduh dan isi surat pernyataan, lalu kirim ke alamat surel di bawah. Setelah disetujui, callsign Anda ditambahkan ke daftar otorisasi, yang diambil aplikasi dari situs resmi.';

  @override
  String get agentAuthCallLabel => 'Callsign perangkat ini';

  @override
  String get agentAuthStep1Title => 'Unduh surat pernyataan';

  @override
  String get agentAuthStep1Desc =>
      'Ketuk \"Unduh surat pernyataan\" di bawah untuk membuka surat resmi di peramban.';

  @override
  String get agentAuthStep2Title => 'Isi dan kirim';

  @override
  String get agentAuthStep2Desc =>
      'Setelah mengisinya dengan benar, kirim surel ke:';

  @override
  String get agentAuthStep3Title => 'Tunggu peninjauan, lalu periksa lagi';

  @override
  String get agentAuthStep3Desc =>
      'Setelah disetujui, ketuk \"Periksa lagi\" untuk mengaktifkan. Daftar ini memakai arsitektur yang sama dengan daftar blokir dan diambil dari situs resmi.';

  @override
  String get agentAuthDownload => 'Unduh surat pernyataan';

  @override
  String get agentAuthEmail => 'Kirim lewat surel';

  @override
  String get agentAuthMailTo => 'Ajukan ke:';

  @override
  String get agentAuthMailSubject => 'Permohonan otorisasi agen';

  @override
  String get agentAuthMailBody =>
      'Halo, saya ingin menggunakan fitur Agen APRSLocus. Saya telah mengisi surat pernyataan dengan benar dan menyetujui ketentuannya. Callsign saya:';

  @override
  String get agentAuthRecheck => 'Periksa otorisasi lagi';

  @override
  String get agentAuthChecking => 'Memeriksa…';

  @override
  String get agentAuthBack => 'Nanti saja';

  @override
  String get agentAuthGranted => 'Otorisasi terkonfirmasi - Agen kini aktif';

  @override
  String get agentAuthStillPending =>
      'Otorisasi belum ditemukan; permohonan Anda mungkin masih ditinjau';

  @override
  String get agentAuthHint =>
      'Fitur Agen memerlukan otorisasi; callsign ini tidak ada dalam daftar otorisasi.';

  @override
  String get blBody =>
      'Menurut Pasal 8.2 Ketentuan Penggunaan, kami dapat membatasi, menangguhkan, atau menghentikan penggunaan oleh pihak yang melanggar. Perangkat ini (callsign atau ID instalasi) ada dalam daftar pembatasan, sehingga aplikasi tidak dapat digunakan lagi.';

  @override
  String get blReason => 'Alasan';

  @override
  String get blMatched => 'Entri yang cocok';

  @override
  String get blId => 'ID instalasi';

  @override
  String get blContact =>
      'Jika menurut Anda ini keliru, buka Issue di repositori GitHub dan sertakan ID instalasi di atas - hanya itu yang bisa kami cocokkan.';

  @override
  String get blRetry => 'Periksa lagi';

  @override
  String get blChecking => 'Memeriksa…';

  @override
  String get donateNotice =>
      'Dukungan sepenuhnya sukarela: tidak menukar fitur, dukungan prioritas, atau jaminan layanan apa pun, dan tidak dapat dikembalikan. Anak di bawah umur harap meminta izin orang tua/wali.';

  @override
  String get boxDeviceTitle => 'APRSlocusBOX';

  @override
  String get boxDeviceDesc =>
      'Kotak: sambungkan untuk mengubah konfigurasi, memasok posisi, memicu beacon';

  @override
  String get boxBindTitle => 'Koneksi kotak';

  @override
  String get boxModeTip =>
      'Bluetooth hanya aktif bila mode link kotak disetel bt atau both; pada mode wifi gunakan kabel serial USB. link dan bt berlaku setelah kotak di-reboot.';

  @override
  String get boxBtLinkWarn =>
      'Kotak sedang link = wifi: manajemen Bluetooth tidak bisa dipakai. Ubah ke bt/both lalu reboot, atau pakai kabel serial USB.';

  @override
  String get boxBaud => 'Baud serial (USB / desktop)';

  @override
  String get boxStatTitle => 'Status kotak';

  @override
  String get boxStatLinkMode => 'Mode link';

  @override
  String get boxStatBeacon => 'Beacon otomatis';

  @override
  String get boxStatHost => 'Server APRS-IS';

  @override
  String get boxStatGps => 'Baud GPS';

  @override
  String get boxStatEvents => 'Jumlah peristiwa';

  @override
  String get boxLastEvent => 'Peristiwa terakhir';

  @override
  String get boxNoEventYet => 'Belum ada peristiwa';

  @override
  String get boxModeTitle => 'Mode halaman';

  @override
  String get boxModeHint =>
      'Otomatis memilih mode dari konfigurasi kotak; mode kartu AI Passport menampilkan setelan kartu, sedangkan mode umum mempertahankan setelan APRS-IS / beacon / radio.';

  @override
  String get boxModeLabel => 'Mode';

  @override
  String get boxModeAuto => 'Otomatis';

  @override
  String get boxModeCard => 'Mode kartu AI Passport';

  @override
  String get boxModeGeneric => 'Mode umum';

  @override
  String get boxModeCurrent => 'Mode saat ini';

  @override
  String get boxAiDesc =>
      'Kartu AI Passport: ponsel mengirim data, layar menampilkan radar, posisi, dan stasiun.';

  @override
  String get boxAiSettingsTitle => 'Setelan AI Passport';

  @override
  String get boxAiSettingsHint =>
      'Tersimpan di kartu. Ketuk item untuk mengubah; perubahan langsung berlaku setelah disimpan.';

  @override
  String get boxAiName => 'Nama perangkat';

  @override
  String get boxAiSsid => 'SSID';

  @override
  String get boxAiBright => 'Kecerahan layar (20–100)';

  @override
  String get boxAiDim => 'Redup otomatis (dtk, 0 = mati)';

  @override
  String get boxAiDimPct => 'Tingkat redup (0–40)';

  @override
  String get boxAiSleep => 'Tidur otomatis (dtk, 0 = mati)';

  @override
  String get boxAiBeep => 'Bunyi tombol';

  @override
  String get boxAiBeepVol => 'Volume bunyi (0–100)';

  @override
  String get boxAiPageNear => 'Tampilkan halaman Sekitar';

  @override
  String get boxAiPageEvt => 'Tampilkan halaman Peristiwa';

  @override
  String get boxAiBle => 'Bluetooth';

  @override
  String get boxAiRadar => 'Jangkauan radar (km, 0 = otomatis)';

  @override
  String get boxAiRadarTip =>
      '0 menyesuaikan stasiun terjauh; 1–500 menetapkan jangkauan tetap dan stasiun di luar tampil di tepi.';

  @override
  String get boxAiRadarInvalid =>
      'Masukkan bilangan bulat 0–500 (0 = otomatis)';

  @override
  String get boxCfgTitle => 'Konfigurasi kotak';

  @override
  String get boxCfgSubtitle =>
      'Nama kunci sama persis dengan dokumentasi kotak; ketuk item untuk mengubah';

  @override
  String get boxCfgRead => 'Baca konfigurasi';

  @override
  String get boxCfgEmpty =>
      'Konfigurasi belum terbaca — sambungkan dulu, lalu ketuk Baca konfigurasi';

  @override
  String get boxCfgRebootHint =>
      'link dan bt adalah setelan boot: reboot kotak untuk menerapkannya';

  @override
  String get boxCfgSent => 'Terkirim ke kotak';

  @override
  String get boxCfgEditTitle => 'Ubah setelan';

  @override
  String get boxCfgEditHint =>
      'Akan mengirim CFG kunci=nilai; kosongkan untuk menghapus nilai';

  @override
  String get boxCfgMasked =>
      'Kata sandi tidak ditampilkan: biarkan kosong berarti tidak berubah, isi nilai baru untuk menimpa';

  @override
  String get boxCfgNoChange => 'Tidak diubah (kata sandi tidak ditampilkan)';

  @override
  String get boxFeedTitle => 'Pasok posisi ke kotak';

  @override
  String get boxFeedSubtitle =>
      'Pakai bila kotak tidak punya GPS; posisi yang dipasok berlaku 60 detik';

  @override
  String get boxFeedAuto => 'Pasok otomatis (tiap 30 detik)';

  @override
  String get boxFeedSend => 'Kirim posisi saat ini';

  @override
  String get boxFeedStop => 'Hentikan pasokan';

  @override
  String get boxFeedNoFix =>
      'Ponsel belum punya posisi — dapatkan dulu di halaman utama';

  @override
  String get boxActTitle => 'Aksi kotak';

  @override
  String get boxActBeacon => 'Beacon sekarang';

  @override
  String get boxActStatus => 'Paket status';

  @override
  String get boxActNet => 'Sambung ulang APRS-IS';

  @override
  String get boxActClear => 'Bersihkan stasiun';

  @override
  String get boxActTest => 'Uji mandiri format';

  @override
  String get boxActReboot => 'Reboot kotak';

  @override
  String get boxPushTitle => 'Status ponsel ke kotak';

  @override
  String get boxPushStatus =>
      'Kirim status langsung (detak jantung / kecepatan / hitung mundur / jarak)';

  @override
  String get boxPushHint =>
      'Halaman PHONE kotak menampilkan ini; hanya menggambar di layar kotak, tidak dipancarkan. Terpisah dari memasok posisi.';

  @override
  String get boxPassHint =>
      'Passcode APRS-IS kotak adalah -1 (**hanya terima**): untuk memancar, ubah `pass` di bawah ke passcode Anda - passcode untuk **callsign dasar** (tanpa -SSID)';

  @override
  String get boxEvtTitle => 'Peristiwa kotak';

  @override
  String get dataSourcePkwdwpl => 'Waypoint (Kenwood / Yaesu)';

  @override
  String get dataSourcePkwdwplDesc =>
      'Baca kalimat waypoint dari radio lewat Bluetooth/serial: Kenwood \$PKWDWPL atau Yaesu \$GPWPL (hanya terima)';

  @override
  String get dataSourcePkwdwplHint =>
      'Waypoint adalah tautan **hanya terima**: menerima stasiun tetapi tidak pernah memancar (gunakan APRS-IS / TNC / audio untuk memancar)';

  @override
  String connConnectingPkwdwpl(String arg) {
    return 'Menghubungkan Waypoint ($arg)…';
  }

  @override
  String connPkwdwplConnected(String arg) {
    return 'Waypoint terhubung · $arg';
  }

  @override
  String get pkwdwplDeviceTitle => 'Perangkat Waypoint';

  @override
  String get pkwdwplDeviceDesc =>
      'Pasangkan port radio dan lihat status penerimaan waypoint';

  @override
  String get k10DeviceTitle => 'Quansheng UV-K10 Pro';

  @override
  String get k10DeviceDesc =>
      'UV-K10 Pro: penerimaan Bluetooth, pengaturan USB / Bluetooth';

  @override
  String get k10WaitingDesc => 'Aktif · menunggu radio';

  @override
  String get k10Unsupported =>
      'K10 Pro mendukung Bluetooth Android dan pengaturan USB di Android, Linux, dan Windows';

  @override
  String get k10BindTitle => 'Koneksi radio';

  @override
  String get k10BindSubtitle =>
      'Aktifkan APRS dan Bluetooth di menu radio, lalu pindai dan pilih perangkat';

  @override
  String get k10Hint =>
      'Setelah terhubung, stasiun APRS yang diterima radio muncul otomatis di peta. Jika tidak ada data, pastikan kanal saat ini memiliki lalu lintas APRS dan periksa frame mentah di log.';

  @override
  String get k10StatTitle => 'Statistik penerimaan';

  @override
  String get k10Frames => 'Frame diterima';

  @override
  String get k10LastRx => 'Terakhir diterima';

  @override
  String get k10RxBytes => 'Byte diterima';

  @override
  String get k10LastFrame => 'Frame terakhir';

  @override
  String get k10NoFrame => 'Belum ada frame APRS';

  @override
  String get k10LogEmpty => 'Belum ada log K10';

  @override
  String get k10AprsSettings => 'Pengaturan APRS radio';

  @override
  String get k10AprsModeHint =>
      'Setelah tersambung, ketuk “Baca dari radio” untuk memuat pengaturan APRS saat ini.';

  @override
  String get k10AprsConnect =>
      'Hubungkan radio di halaman perangkat terlebih dahulu.';

  @override
  String get k10AprsRead => 'Baca dari radio';

  @override
  String get k10AprsWrite => 'Simpan ke radio';

  @override
  String get k10AprsWorking => 'Operasi radio sebelumnya masih berjalan.';

  @override
  String get k10AprsCommError =>
      'Radio tidak memberikan respons yang valid. Periksa sambungan lalu baca ulang.';

  @override
  String get k10AprsUnsupportedFirmware =>
      'Versi firmware atau pengaturan radio ini belum didukung.';

  @override
  String get k10AprsReadOnlyFirmware =>
      'Firmware ini mendukung pembacaan pengaturan APRS.';

  @override
  String get k10AprsProtected =>
      'Radio memerlukan kata sandi pemrograman. Gunakan perangkat lunak yang mendukung autentikasi.';

  @override
  String get k10AprsEmpty =>
      'Radio mengembalikan konfigurasi APRS kosong. Pastikan radio yang tersambung adalah radio yang ingin dibaca, lalu baca ulang.';

  @override
  String get k10AprsConflict =>
      'Radio atau pengaturannya berubah. Baca ulang sebelum mengedit.';

  @override
  String get k10AprsUncertain =>
      'Sebagian perubahan mungkin sudah tersimpan. Baca ulang radio untuk memeriksanya.';

  @override
  String k10AprsInvalid(String field) {
    return 'Periksa nilai untuk $field.';
  }

  @override
  String get k10AprsSaved =>
      'Tersimpan dan terverifikasi. Tekan EXIT pada radio untuk kembali ke layar utama dan menerapkan pengaturan.';

  @override
  String get k10AprsWriteAndReboot => 'Simpan dan mulai ulang';

  @override
  String get k10AprsRebootHint =>
      'Setelah memverifikasi pengaturan, aplikasi meminta radio untuk memulai ulang dan memutus koneksi aktif. Jika memakai posisi ponsel, sinkronkan lagi setelah tersambung kembali.';

  @override
  String get k10AprsRebootSent =>
      'Pengaturan terverifikasi dan perintah mulai ulang terkirim. Tunggu hingga radio kembali ke layar utama.';

  @override
  String get k10AprsRebootUnconfirmed =>
      'Pengaturan tersimpan. Pengiriman perintah mulai ulang belum terkonfirmasi. Mulai ulang radio secara manual untuk menerapkan pengaturan.';

  @override
  String get k10UsbHint =>
      'Hubungkan kabel data USB dan buka pemrograman USB pada radio. USB bisa membaca dan menulis pengaturan. Penerimaan APRS langsung memakai Bluetooth.';

  @override
  String get k10HistoryTitle => 'Riwayat APRS radio';

  @override
  String get k10HistoryInbox => 'Kotak masuk';

  @override
  String get k10HistoryOutbox => 'Kotak keluar';

  @override
  String get k10HistoryReports => 'Suar dan laporan';

  @override
  String get k10HistoryAuto => 'Ambil saat tersambung';

  @override
  String get k10HistoryAutoPaused =>
      'Pengambilan riwayat otomatis dijeda karena pembacaan Bluetooth gagal. Fitur ini dilanjutkan setelah pembacaan manual berhasil.';

  @override
  String get k10HistoryMinutes => '15 menit terakhir';

  @override
  String k10HistoryHours(int hours) {
    return '$hours jam terakhir';
  }

  @override
  String get k10HistoryEmpty => 'Belum ada riwayat lokal.';

  @override
  String get k10HistoryNoTime => 'Waktu radio tidak diketahui';

  @override
  String get k10HistoryLocal =>
      'Baca kategori yang dipilih secara manual. Rekaman disimpan di perangkat ini.';

  @override
  String get k10HistoryFirmware =>
      'Riwayat radio mendukung firmware Tiongkok 8.01 mulai 8.01.49 dan firmware Inggris 8.02.';

  @override
  String get k10HistoryFailed =>
      'Gagal membaca atau menyimpan riwayat. Periksa mode pemrograman radio, lalu coba lagi.';

  @override
  String get k10ChannelAprs => 'Pengaturan APRS kanal memori';

  @override
  String get k10ChannelNumber => 'Nomor kanal memori (1–999)';

  @override
  String get k10ChannelRx => 'Terima APRS pada kanal ini';

  @override
  String get k10ChannelPtt => 'Suar PTT (BOT saat ditekan / EOT saat dilepas)';

  @override
  String get k10ChannelTxPreset => 'Saluran pemancaran APRS';

  @override
  String k10ChannelCorresponding(String channel) {
    return 'Saluran terkait $channel';
  }

  @override
  String get k10ChannelCurrent => 'Kanal saat ini';

  @override
  String get k10AprsFinishDraft =>
      'Edit satu kelompok pengaturan setiap kali. Simpan perubahan saat ini atau kembalikan nilai aslinya.';

  @override
  String get k10ChannelEmpty =>
      'Kanal memori ini kosong. Masukkan nomor kanal yang sudah diprogram pada radio.';

  @override
  String get k10UsbLineCodingFailed =>
      'Port serial USB K10 Pro gagal dikonfigurasi. Aktifkan mode pemrograman USB pada radio, lalu sambungkan kembali.';

  @override
  String get k10AprsBeacon => 'Pengaturan suar';

  @override
  String get k10AprsFormat => 'Format suar';

  @override
  String get k10AprsSource => 'Sumber posisi suar';

  @override
  String get k10AprsNormalFormat => 'APRS standar';

  @override
  String get k10AprsRadioGps => 'GPS radio';

  @override
  String get k10AprsFixed => 'Posisi suar tetap';

  @override
  String get k10AprsPositionFieldsHint =>
      'Koordinat dan ketinggian ini adalah pengaturan beacon tetap yang disimpan radio, bukan pembacaan GPS radio langsung. Memilih GPS radio atau posisi ponsel tidak memperbarui kolom ini. Kosong berarti belum diatur atau tidak valid.';

  @override
  String get k10AprsAppPosition => 'Posisi APP valid saat ini';

  @override
  String get k10AprsFillFixedPosition => 'Isi beacon tetap dari posisi APP';

  @override
  String get k10AprsFillFixedHint =>
      'Hanya mengisi draf: tidak mengubah sumber, memancarkan, atau menyimpan. Untuk beacon tetap, pilih Posisi suar tetap lalu simpan. Untuk posisi ponsel, pilih sumber tersebut, simpan, lalu sinkronkan.';

  @override
  String get k10AprsPhone => 'Posisi ponsel';

  @override
  String get k10AprsPhoneHint =>
      'Simpan ponsel sebagai sumber posisi, lalu sinkronkan posisi APRSLocus saat ini. Ulangi setelah radio dinyalakan ulang.';

  @override
  String get k10AprsSyncPosition => 'Sinkronkan posisi saat ini';

  @override
  String get k10AprsPositionSynced => 'Posisi saat ini disinkronkan ke radio.';

  @override
  String get k10AprsNoFix => 'APRSLocus belum memiliki posisi yang valid.';

  @override
  String get k10AprsGap => 'Jeda minimum suar';

  @override
  String get k10AprsInterval => 'Interval suar berkala';

  @override
  String get k10AprsIntervalHint => '0–7200 dtk, 0 menonaktifkan suar berkala';

  @override
  String get k10AprsSymbol => 'Indeks simbol radio';

  @override
  String get k10AprsSidetone => 'Nada monitor paket';

  @override
  String get k10AprsDestinationSsid => 'SSID tujuan';

  @override
  String get k10AprsComment => 'Komentar suar';

  @override
  String get k10AprsMessageId => 'ID pesan';

  @override
  String get k10AprsAutoReply => 'Balasan otomatis';

  @override
  String get k10AprsReplyDelay => 'Jeda balasan otomatis';

  @override
  String get k10AprsReplyText => 'Teks balasan otomatis';

  @override
  String get k10AprsFilter => 'Filter penerimaan radio';

  @override
  String get k10AprsPresets => 'Prasetel APRS dan pengaturan TX';

  @override
  String get k10AprsPreset => 'Frekuensi prasetel';

  @override
  String get k10AprsBandwidth => 'Lebar pita prasetel';

  @override
  String get k10AprsPower => 'Daya prasetel';

  @override
  String get k10AprsLow => 'Rendah';

  @override
  String get k10AprsHigh => 'Tinggi';

  @override
  String get k10AprsPreamble => 'Preambul TX';

  @override
  String get k10AprsTone => 'Jenis nada TX';

  @override
  String get k10AprsToneValue => 'Nilai nada TX';

  @override
  String get k10AprsOff => 'Nonaktif';

  @override
  String get k10AprsItem => 'Item';

  @override
  String get k10TxTitle => 'Transmisi APRS Bluetooth';

  @override
  String get k10TxAuto => 'Kirim beacon secara otomatis';

  @override
  String get k10TxHint =>
      'Beacon memakai posisi ponsel saat ini. Transmisi otomatis mengikuti interval aplikasi, minimal 30 detik, dan berhenti saat Bluetooth terputus. Periksa frekuensi pancar radio terlebih dahulu.';

  @override
  String get k10TxNativeTimer =>
      'Agar beacon tidak terkirim dua kali, atur interval beacon radio ke 0 dan simpan sebelum mengaktifkan transmisi otomatis dari ponsel.';

  @override
  String get k10TxInvalid =>
      'Periksa tanda panggil, posisi, atau panjang paket. Pesan maksimal 67 karakter ASCII yang dapat dicetak, tanpa kurung kurawal buka.';

  @override
  String get k10TxAccepted =>
      'Radio menerima permintaan transmisi. Penerimaan melalui radio belum dikonfirmasi.';

  @override
  String get k10TxRejected =>
      'Radio menolak transmisi. Periksa kanal pancar, baterai, dan pengaturannya.';

  @override
  String get k10TxUncertain =>
      'Radio tidak mengonfirmasi pengiriman ini. Lihat ACK penerima untuk memastikan pesan diterima.';

  @override
  String get k10TxCancelled => 'Transmisi dibatalkan.';

  @override
  String get pkwdwplBindTitle => 'Pemasangan perangkat dan status';

  @override
  String get pkwdwplBindSubtitle =>
      'Pilih port serial atau Bluetooth yang mengeluarkan kalimat waypoint (\$PKWDWPL / \$GPWPL)';

  @override
  String get pkwdwplRxOnly => 'Hanya terima';

  @override
  String get pkwdwplReadOnly =>
      'Hanya terima · perangkat ini tidak memancarkan apa pun';

  @override
  String get deviceConflictTitle => 'Dua tautan terikat ke perangkat yang sama';

  @override
  String get deviceConflictDesc =>
      'Bila TNC dan Waypoint menunjuk perangkat yang sama, data terima dibagi antara keduanya — gejalanya \"bisa kirim tetapi tidak bisa terima\". Gantilah salah satunya ke perangkat lain. TNC diprioritaskan: Waypoint akan menolak terhubung.';

  @override
  String get deviceInUseByTnc => 'Sedang dipakai TNC — tidak bisa diikat lagi';

  @override
  String get deviceInUseByPkwdwpl =>
      'Sedang dipakai Waypoint — tidak bisa diikat lagi';

  @override
  String rxOnlyBanner(String arg) {
    return '$arg terhubung · hanya terima (sumber kirim belum aktif)';
  }

  @override
  String get pkwdwplTip =>
      'Setel format keluaran port PC / GPS di radio ke \"\$PKWDWPL\" (Kenwood) atau \"\$GPWPL\" (Yaesu, biasanya 4800 8N1). Tautan ini hanya baca dan tidak memancarkan apa pun.';

  @override
  String get pkwdwplStrictChecksum => 'Checksum ketat (buang jika tidak cocok)';

  @override
  String get pkwdwplStrictChecksumTip =>
      'Nonaktif secara bawaan: ketidakcocokan hanya ditandai dan dicatat, tidak dibuang, karena pada kabel lokal hal ini biasanya berarti format firmware berbeda dari manual. Membuang semuanya akan membuat layar kosong dan jauh lebih sulit ditelusuri.';

  @override
  String get pkwdwplErrReadOnly => 'tautan hanya terima tidak dapat memancar';

  @override
  String get pkwdwplStatTitle => 'Penerimaan waypoint';

  @override
  String pkwdwplStats(String rx) {
    return '$rx waypoint diterima';
  }

  @override
  String get pkwdwplStatRejected => 'Kalimat dibuang atau tidak valid';

  @override
  String get pkwdwplStatMismatch => 'Ketidakcocokan checksum';

  @override
  String get pkwdwplStatIgnored => 'Kalimat NMEA lain (diabaikan)';

  @override
  String get pkwdwplLogEmpty => 'Belum ada log Waypoint';

  @override
  String get tncBindTitle => 'TNC Bluetooth';

  @override
  String get tncBindSubtitle => 'Pasangkan dan hubungkan TNC di radio Anda';

  @override
  String get tncFraming => 'Format bingkai tautan';

  @override
  String get tncFramingKiss => 'KISS standar';

  @override
  String get tncFramingAx25 => 'AX.25 HDLC mentah';

  @override
  String get tncFramingUvK10 => 'Quansheng K10 Pro (baca BLE)';

  @override
  String get tncFramingUvK10Tip =>
      'Quansheng UV-K10 Pro mengirim bingkai BLE khusus AB CD … DC BA, bukan KISS; mode ini hanya membaca data APRS dan tidak memancar. Saat perangkat dengan nama mengandung K10 dipasangkan, mode ini dipilih otomatis.';

  @override
  String get tncFramingTip =>
      'Pilih AX.25 jika radio mengeluarkan bingkai 0x7E mentah (mis. Yaesu DATA/PACKET); parameter KISS tidak dikirim.';

  @override
  String get tncFramingRawHint =>
      'Mode bingkai mentah: waktu pancar diatur radio; parameter KISS dan RETURN dinonaktifkan.';

  @override
  String get tncFramingChanged =>
      'Format bingkai diubah; sambungkan ulang untuk menerapkan';

  @override
  String get tncInitRawTip =>
      'Mode bingkai mentah biasanya tidak memerlukan string inisialisasi; isi hanya jika radio harus masuk mode DATA/PACKET terlebih dahulu.';

  @override
  String get tncBoundDevice => 'Perangkat terpasang';

  @override
  String get tncNotBound => 'Belum ada perangkat';

  @override
  String get tncScanPaired =>
      'Pindai perangkat (Bluetooth tertaut + serial USB)';

  @override
  String get tncNoPaired =>
      'Perangkat tidak ditemukan — tautkan TNC di pengaturan Bluetooth sistem, atau colokkan kabel serial USB (OTG)';

  @override
  String get tncUnbind => 'Lepas';

  @override
  String get tncConnectAction => 'Hubungkan TNC';

  @override
  String get tncRestart => 'Mulai ulang tautan';

  @override
  String get tncSupportedNo => 'Tautan TNC belum didukung di platform ini';

  @override
  String get tncNeedPermission =>
      'Izin Bluetooth diperlukan untuk memindai perangkat Bluetooth; abaikan jika hanya memakai serial USB — sistem memintanya sendiri saat kabel dicolokkan';

  @override
  String get tncOpenFailedHint =>
      'Gagal membuka perangkat — port COM Windows bersifat eksklusif; pastikan tidak dipakai aplikasi lain';

  @override
  String tncStats(String rx, String tx) {
    return '$rx bingkai diterima · $tx terkirim';
  }

  @override
  String get tncLog => 'Log tautan';

  @override
  String get tncLogEmpty => 'Belum ada log';

  @override
  String get kissParamsTitle => 'Parameter KISS';

  @override
  String get kissParamsSubtitle =>
      'Pengaturan lapisan tautan yang dikirim langsung ke TNC';

  @override
  String get kissTxDelay => 'Tunda TX (ms)';

  @override
  String get kissTxDelayTip =>
      'KISS TXDELAY dalam satuan 10 ms — waktu PTT sebelum data dikirim';

  @override
  String get kissTxTail => 'Ekor TX (ms)';

  @override
  String get kissTxTailTip =>
      'KISS TXTAIL dalam satuan 10 ms — sebagian radio perlu ekor agar terdengar utuh';

  @override
  String get kissPersistence => 'Persistensi';

  @override
  String get kissPersistenceTip =>
      'KISS PERSISTENCE, 0–255 — makin kecil makin sopan dan mengurangi tabrakan di kanal bersama';

  @override
  String get kissSlotTime => 'Waktu slot (ms)';

  @override
  String get kissSlotTimeTip =>
      'KISS SLOTTIME dalam satuan 10 ms — bekerja bersama persistensi mengatur akses kanal';

  @override
  String get kissFullDuplex => 'Dupleks penuh';

  @override
  String get kissFullDuplexTip =>
      'KISS FULLDUPLEX — matikan untuk radio biasa (TX/RX bersamaan saling mengganggu)';

  @override
  String get kissChannel => 'Kanal / porta KISS';

  @override
  String get kissChannelTip =>
      'Hanya TNC multikanal punya beberapa port; biarkan 0 untuk radio satu kanal';

  @override
  String get kissMaxFrame => 'Ukuran bingkai maks (bita)';

  @override
  String get kissMaxFrameTip =>
      'Paket yang lebih panjang tidak dikirim (pada 1200 baud bingkai AX.25 sekitar 330 bita)';

  @override
  String get kissHardwareCmd => 'Perintah vendor';

  @override
  String get kissHardwareVal => 'Nilai';

  @override
  String get kissHardwareTip =>
      'KISS SETHARDWARE (0x06), khusus vendor; -1 berarti tidak dikirim';

  @override
  String get kissApplyParams => 'Kirim parameter';

  @override
  String get kissParamsSent => 'Parameter KISS terkirim';

  @override
  String get kissBackToCommand => 'Kembali ke mode perintah TNC';

  @override
  String get kissBackToCommandTip =>
      'Mengirim RETURN (0x0F). Sebagian besar TNC KISS berhenti meneruskan sampai tautan dimulai ulang';

  @override
  String get rfToCall => 'ToCall (tujuan)';

  @override
  String get rfToCallTip =>
      'Callsign tujuan di header paket RF/perangkat eksternal. Default APALOC; isi sesuai yang diminta TNC/radio, mis. APRS atau APDW15. APRS-IS tetap memakai APALOC,TCPIP*.';

  @override
  String get kissRfPath => 'Jalur digipeater RF';

  @override
  String get kissRfPathTip =>
      'Digipeater yang dipakai di udara, mis. WIDE1-1,WIDE2-1; kosongkan bila tidak perlu';

  @override
  String get kissRfBeacon => 'Izinkan beacon RF';

  @override
  String get kissRfBeaconTip =>
      'Hanya setelah aktif posisi dikirim lewat udara. Memancar memerlukan lisensi dan tanda panggil Anda';

  @override
  String get kissAutoAck => 'ACK otomatis';

  @override
  String get kissAutoAckTip =>
      'Jika mati, pesan masuk tidak di-ACK — kanal lebih sepi';

  @override
  String get kissAutoReconnect => 'Sambung ulang otomatis';

  @override
  String get kissNeedConnected => 'Hubungkan TNC lebih dulu';

  @override
  String get tncSwitchOn => 'Aktif';

  @override
  String get tncSwitchOff => 'Nonaktif';

  @override
  String get connTncSourceHint =>
      'Mode TNC tidak memakai server atau filter, jadi pengaturan itu dinonaktifkan';

  @override
  String get connectTncBar => 'Ketuk Hubungkan untuk membuka tautan TNC';

  @override
  String connectingToTnc(String name) {
    return 'Menghubungkan TNC · $name';
  }

  @override
  String get tncMsgTitle => 'Mode radio (TNC)';

  @override
  String get tncMsgDesc =>
      'Kanal radio dipakai bersama, jadi perpesanan dibatasi';

  @override
  String get tncGroupDisabled => 'Siaran grup tidak tersedia di mode radio';

  @override
  String tncMsgLimitHint(String n) {
    return '$n karakter per pesan (spesifikasi APRS)';
  }

  @override
  String get tncMsgTooLong => 'Melebihi batas panjang pesan untuk mode radio';

  @override
  String get licenseSection => 'Lisensi';

  @override
  String get licenseName => 'GNU GPL v3';

  @override
  String get licenseStatement =>
      'Perangkat lunak ini dirilis di bawah lisensi GNU GPL v3. Anda boleh menjalankan, mempelajari, memodifikasi, dan mendistribusikan ulang selama mematuhi ketentuan lisensi; versi modifikasi dan redistribusi wajib mematuhi kewajiban GPL v3 yang berlaku. Perangkat lunak ini disediakan tanpa jaminan apa pun.';

  @override
  String get licenseText => 'Lihat lisensi';

  @override
  String get oobeAgreeTitle => 'Perjanjian Pengguna & Lisensi';

  @override
  String get oobeAgreeBody =>
      'Selamat datang di APRSlocus! Bacalah dan setujui ketentuan berikut sebelum menggunakan aplikasi. Perlu diketahui: data APRS bersifat publik — setelah dikirim, data dapat diterima, disimpan, dan diteruskan oleh jaringan APRS sedunia.';

  @override
  String get oobeAgreeCheck =>
      'Saya telah membaca dan menyetujui Perjanjian Pengguna dan lisensi GPL-3.0';

  @override
  String get oobeAgreeNeed =>
      'Baca dan centang persetujuan Perjanjian Pengguna terlebih dahulu';

  @override
  String get oobeDeclineExit => 'Tolak dan keluar';

  @override
  String get userAgreement => 'Perjanjian Pengguna';

  @override
  String get beaconWarnTitle => 'Interval beacon terlalu pendek';

  @override
  String get beaconWarnBody =>
      'APRS-IS menyarankan interval beacon minimal 60 detik untuk stasiun bergerak. Pengiriman yang terlalu sering dapat dianggap penyalahgunaan dan menyebabkan koneksi diputus server. Tetap gunakan interval ini?';

  @override
  String get beaconWarnKeep => 'Tetap gunakan';

  @override
  String get beaconWarnFix => 'Kembalikan ke 60 dtk';

  @override
  String get features => 'Fitur';

  @override
  String get openSource => 'Ucapan terima kasih open source';

  @override
  String get feedback => 'Masukan pengguna';

  @override
  String get feedbackEntryDesc => 'Buka issue repo';

  @override
  String get openLinkFailed => 'Tidak bisa membuka tautan';

  @override
  String get officialWebsite => 'Situs resmi';

  @override
  String get projectRepo => 'Repositori';

  @override
  String get testMembers => 'Anggota penguji';

  @override
  String get aiSupport => 'Dukungan komputasi AI';

  @override
  String get copyAppInfo => 'Salin info aplikasi';

  @override
  String get appInfoCopied => 'Info aplikasi tersalin';

  @override
  String get shareApp => 'Bagikan APRSlocus';

  @override
  String get shareToSystem => 'Bagikan ke sistem';

  @override
  String get shareToSystemDesc => 'WeChat, QQ, SMS, dll.';

  @override
  String get copyShareText => 'Salin teks berbagi';

  @override
  String get openDownload => 'Buka halaman unduhan';

  @override
  String get shareTextCopied =>
      'Teks berbagi tersalin; tempel dan kirim ke teman';

  @override
  String get shareText =>
      'APRSlocus — Pelacakan & Peta APRS untuk radio amatir 📡\nPelacakan stasiun waktu nyata, pesan, dan beacon. Tersedia untuk Android / Windows.\nSitus web: https://aprslocus.theez.top/\nUnduh: https://github.com/dariondong/APRSLocus/releases';

  @override
  String get enterCallsign => 'Masukkan tanda panggil Anda';

  @override
  String get enterValidCall => 'Masukkan tanda panggil yang valid';

  @override
  String get stationSettings2 => 'Pengaturan stasiun';

  @override
  String get beaconSettings => 'Pelaporan beacon';

  @override
  String get displaySettings2 => 'Pengaturan tampilan';

  @override
  String get chatSettings2 => 'Pengaturan obrolan';

  @override
  String get dataSettings2 => 'Pengaturan data';

  @override
  String get advancedSettings2 => 'Pengaturan lanjutan';

  @override
  String get connectionSettings2 => 'Server';

  @override
  String get myCallsign => 'Tanda panggil saya';

  @override
  String get beaconEnabled => 'Lapor otomatis';

  @override
  String get smartBeacon => 'SmartBeacon (berdasarkan kecepatan)';

  @override
  String get packetConsole => 'Konsol paket';

  @override
  String get rawMode => 'Mode mentah';

  @override
  String get parsedMode => 'Mode terurai';

  @override
  String get position => 'Posisi';

  @override
  String get statusType => 'Status';

  @override
  String get objectType => 'Objek';

  @override
  String packetStats(Object ppm, Object rx, Object tx) {
    return 'Terima $rx · Kirim $tx · $ppm/mnt';
  }

  @override
  String get searchPacket => 'Cari tanda panggil, tujuan, atau data mentah…';

  @override
  String get noMatchingPackets => 'Tidak ada paket yang cocok';

  @override
  String get inject => 'Suntik';

  @override
  String get manualInject => 'Suntikkan paket APRS mentah';

  @override
  String get injected => 'Paket tersuntik';

  @override
  String get clearedPackets => 'Paket terhapus';

  @override
  String get clearPackets => 'Hapus paket';

  @override
  String noPositionInfo(Object call) {
    return 'Tidak ada info posisi untuk $call (paket tidak memuat posisi)';
  }

  @override
  String get copiedPacket => 'Paket tersalin';

  @override
  String get mapPickMode => 'Mode pemilih posisi';

  @override
  String get mapPickDesc => 'Ketuk peta untuk menetapkan posisi Anda';

  @override
  String foundStations(Object count, Object q) {
    return 'Ditemukan $count stasiun cocok “$q”';
  }

  @override
  String get tapMapHint => 'Ketuk peta untuk stasiun · cubit untuk zoom';

  @override
  String myLocationPanel(Object call) {
    return 'Lokasi saya · $call';
  }

  @override
  String get speedLabel => 'Kecepatan';

  @override
  String get courseLabel => 'Arah';

  @override
  String get telemetryTitle => 'Kecepatan / Ketinggian';

  @override
  String get range10m => '10 menit';

  @override
  String get range30m => '30 menit';

  @override
  String get range1h => '1 jam';

  @override
  String get range3h => '3 jam';

  @override
  String get rangeAll => 'Semua';

  @override
  String get beaconIntervalLabel => 'Interval';

  @override
  String get beaconsSentLabel => 'Terkirim';

  @override
  String get nextBeaconLabel => 'Berikutnya';

  @override
  String positionBeacon(Object grid) {
    return 'Beacon posisi · Grid $grid';
  }

  @override
  String get manualBeacon => 'Beacon sekarang';

  @override
  String get mapPickNow => 'Pilih di peta';

  @override
  String pickedCoord(Object grid, Object lat, Object lng) {
    return 'Posisi ditetapkan · $lat, $lng · Grid $grid';
  }

  @override
  String onlineCount(Object count) {
    return '$count online';
  }

  @override
  String movingCount(Object count) {
    return '$count bergerak';
  }

  @override
  String stationCount(Object count) {
    return '$count stasiun';
  }

  @override
  String get locateMe => 'Lokasi';

  @override
  String get layerFilter => 'Lapisan';

  @override
  String get showAll => 'Tampilkan semua';

  @override
  String get otherType => 'Lainnya';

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
      'Tidak ada stasiun di sini · ketuk untuk tampilkan semua';

  @override
  String get noStationHelp => 'Tidak ada stasiun di sini · ketuk untuk bantuan';

  @override
  String get mapHelpTitle => 'Bantuan peta';

  @override
  String get mapHelpIntro =>
      'Tidak ada stasiun dalam tampilan. Kemungkinan: belum tersambung ke APRS-IS, jangkauan terima kecil, atau tidak ada stasiun aktif di sekitar.';

  @override
  String get mapHelpMove =>
      'Geser / zoom: seret dengan satu jari, cubit atau roda gulir untuk zoom';

  @override
  String get mapHelpStation =>
      'Stasiun: ketuk penanda untuk memilih & memusatkan, ketuk dua kali untuk detail';

  @override
  String get mapHelpLayer =>
      'Lapisan & gaya: tombol kanan atas menyaring jenis stasiun / mengganti peta dasar';

  @override
  String get mapHelpLocate =>
      'Lokasi: ketuk “Lokasi” (kanan bawah) untuk kembali ke posisi Anda';

  @override
  String get mapHelpSearch =>
      'Cari: ketik tanda panggil di kotak pencarian atas untuk melompat ke stasiun itu';

  @override
  String get allChangelog => 'Semua catatan rilis';

  @override
  String get tapToView => 'Ketuk dua kali beacon untuk detail';

  @override
  String get beaconNow => 'Beacon sekarang';

  @override
  String get meLabel => 'Saya';

  @override
  String get mapZoomIn => 'Perbesar';

  @override
  String get mapZoomOut => 'Perkecil';

  @override
  String get mapHome => 'Kembali ke pusat';

  @override
  String get mapLocate => 'Lokasi';

  @override
  String get mapLayers => 'Lapisan';

  @override
  String get featureLiveMap => 'Peta daring';

  @override
  String get featureLiveMapDesc =>
      'Koordinat GCJ-02, zoom dan geser yang lancar';

  @override
  String get featureGps => 'Positioning GPS';

  @override
  String get featureGpsDesc => 'Lokasi native Android, tanpa layanan Google';

  @override
  String get featureBeacon => 'Beaconing';

  @override
  String get featureBeaconDesc =>
      'Kustomisasi isi, frekuensi, dan simbol dengan format standar APRS';

  @override
  String get featureMsg => 'Pesan';

  @override
  String get featureMsgDesc =>
      'Tampilan feed + percakapan dengan teks Unicode dan balasan otomatis';

  @override
  String get featureAutoConnect => 'Sambung otomatis';

  @override
  String get featureAutoConnectDesc =>
      'Otomatis menyambung ke server publik dan tetap online di latar belakang';

  @override
  String get featureLayerFilter => 'Filter lapisan';

  @override
  String get featureLayerFilterDesc =>
      'Filter: bergerak, tetap, digipeater, cuaca, FMO';

  @override
  String get featureFmo => 'Stasiun FMO';

  @override
  String get featureFmoDesc =>
      'Otomatis mengenali data FMO dan menampilkan detail terstruktur';

  @override
  String get osFlutter => 'Flutter';

  @override
  String get osFlutterDesc => 'Kerangka UI lintas platform dari Google';

  @override
  String get osAmap => 'AMAP';

  @override
  String get osAmapDesc => 'Layanan tile peta';

  @override
  String get osAprs => 'APRS-IS';

  @override
  String get osAprsDesc => 'Jaringan data APRS global';

  @override
  String get osHam => 'Radio amatir';

  @override
  String get osHamDesc => 'Kontribusi dari komunitas radio amatir APRS';

  @override
  String get authorName => 'Darion';

  @override
  String get authorCall => 'Tanda panggil';

  @override
  String get website => 'Situs web';

  @override
  String get sponsorAuthor => 'Penulis BG7LZQ';

  @override
  String get sponsorAuthorItems =>
      'Mengembangkan dan memelihara proyek ini di waktu luang';

  @override
  String get sponsorGroup => 'STUDENT HAMS';

  @override
  String get sponsorGroupItems => 'Terima kasih atas dukungan dana dari grup';

  @override
  String get sponsorBgp => 'BG7PGW';

  @override
  String get sponsorBgpItems => 'Terima kasih atas sponsor minuman Mixue 🧋';

  @override
  String get sponsorEvery => 'Setiap pendukung';

  @override
  String get sponsorEveryItems =>
      'Setiap dukungan Anda adalah semangat bagi kami';

  @override
  String get donateWechat => 'Donasi WeChat';

  @override
  String get donateWechatDesc =>
      'Tekan lama untuk menyimpan kode QR · ketuk untuk memperbesar';

  @override
  String get donateAlipay => 'Donasi Alipay';

  @override
  String get donateAlipayDesc => 'Hubungi penulis untuk kode QR donasi';

  @override
  String get nonprofitNote =>
      'Proyek ini bersifat non-profit untuk pembelajaran dan komunitas.\nDonasi hanya untuk biaya server dan pengembangan';

  @override
  String get myStation => 'Stasiun saya';

  @override
  String get callSsid => 'Tanda panggil · SSID';

  @override
  String get ssid => 'SSID';

  @override
  String get ssidDesc =>
      'SSID adalah akhiran tanda panggil untuk perangkat, mis. -9 pada BG7ABC-9';

  @override
  String get callComment => 'Komentar stasiun';

  @override
  String get callCommentHint => 'Komentar yang dikirim bersama beacon posisi';

  @override
  String get callSymbol => 'Simbol stasiun';

  @override
  String get callSymbolDesc => 'Simbol dikirim bersama beacon posisi';

  @override
  String get autoReply => 'Balasan otomatis';

  @override
  String get sendBeacon => 'Kirim beacon';

  @override
  String get mapTypeDesc =>
      '“Peta 2.0 (vektor)” merender vektor di perangkat sehingga hemat data dan tetap tajam saat zoom; sumber raster memakai tile daring, jadi kualitasnya bergantung jaringan.';

  @override
  String get offlineLoading => 'Memuat…';

  @override
  String get offlineMap => 'Peta offline';

  @override
  String get offlineMapDesc =>
      'Unduh ubin peta lebih dulu agar peta tetap tampil tanpa jaringan';

  @override
  String get offlineMapFooter =>
      'Ubin hanya tersimpan di perangkat ini dan tidak diunggah; tiap sumber punya cache sendiri';

  @override
  String get offlineRegions => 'Area offline';

  @override
  String get offlineRegionsDesc =>
      'Area yang diunduh dapat dilihat di peta secara offline';

  @override
  String get offlineNew => 'Area baru';

  @override
  String get offlineNoRegions => 'Belum ada area offline';

  @override
  String get offlineNoRegionsHint =>
      'Ketuk \"Area baru\" untuk mengunduh tempat yang sering Anda kunjungi';

  @override
  String get offlineCacheUsage => 'Cache ubin';

  @override
  String get offlineCacheUsageDesc =>
      'Otomatis di-cache saat menjelajah; area juga bisa diunduh manual';

  @override
  String get offlineClearCache => 'Hapus semua cache ubin';

  @override
  String get offlineClearCacheConfirm => 'Hapus semua ubin peta yang diunduh?';

  @override
  String get offlineClearCacheConfirmBody =>
      'Ubin yang diunduh akan dihapus; catatan area tetap dan perlu diunduh ulang untuk offline.';

  @override
  String get offlineAreaHint => 'Tampilan saat ini adalah area yang diunduh';

  @override
  String get offlineSource => 'Sumber peta';

  @override
  String get offlineName => 'Nama';

  @override
  String get offlineNameHint => 'mis. Sekitar rumah';

  @override
  String get offlineStartDownload => 'Mulai unduh';

  @override
  String get offlineStatusPending => 'Menunggu';

  @override
  String get offlineStatusRunning => 'Mengunduh';

  @override
  String get offlineStatusPaused => 'Dijeda';

  @override
  String get offlineStatusDone => 'Selesai';

  @override
  String get offlineStatusCanceled => 'Dibatalkan';

  @override
  String get offlineStatusFailed => 'Gagal';

  @override
  String get offlinePause => 'Jeda';

  @override
  String get offlineResume => 'Lanjutkan';

  @override
  String get offlineCancelDownload => 'Batal';

  @override
  String get offlineDeleteKeepTiles => 'Hapus catatan saja (ubin tetap ada)';

  @override
  String get offlineDeleteWithTiles => 'Hapus catatan dan ubinnya';

  @override
  String get offlineDownloadBusy =>
      'Ada unduhan lain yang berjalan — tunggu atau batalkan dulu';

  @override
  String get offlineCacheSwitch => 'Cache ubin peta';

  @override
  String get offlineCacheSwitchDesc =>
      'Simpan ubin saat menjelajah agar bisa dilihat offline nanti';

  @override
  String get offlineOnlySwitch => 'Hanya ubin offline';

  @override
  String get offlineOnlySwitchDesc =>
      'Tidak memuat ubin dari jaringan — hanya yang terunduh/ter-cache (hemat kuota)';

  @override
  String get offlineCacheDisabled =>
      'Cache ubin tidak tersedia di platform ini';

  @override
  String get offlineSwitchFirst => 'Aktifkan \"Cache ubin peta\" dulu';

  @override
  String get offlineOnlyWarn =>
      '\"Hanya ubin offline\" aktif — sebagian peta mungkin tidak tampil';

  @override
  String offlineTilesDownloaded(String n) {
    return '$n ubin terunduh';
  }

  @override
  String offlineZoomLevels(String min, String max) {
    return 'zoom $min–$max';
  }

  @override
  String offlineEstimate(String tiles, String size) {
    return 'sekitar $tiles ubin · sekitar $size';
  }

  @override
  String offlineTooManyTiles(String tiles) {
    return 'Area terlalu besar (sekitar $tiles ubin) — perkecil area atau turunkan zoom maksimum';
  }

  @override
  String offlineDeleteRegionConfirm(String name) {
    return 'Hapus area offline \"$name\"?';
  }

  @override
  String offlineDeleteTileCount(String n) {
    return 'Sekitar $n ubin akan dihapus';
  }

  @override
  String offlineDeletingTiles(String done, String total) {
    return 'Menghapus $done/$total';
  }

  @override
  String offlineFailedCount(String n) {
    return '$n gagal';
  }

  @override
  String offlineTileProgress(String done, String total) {
    return '$done/$total ubin';
  }

  @override
  String get msgHistory => 'Riwayat pesan';

  @override
  String get statistics => 'Statistik';

  @override
  String get clearData => 'Hapus data';

  @override
  String get favorites => 'Favorit / Manual';

  @override
  String get favoriteStations => 'Stasiun favorit';

  @override
  String get manualStations => 'Stasiun manual';

  @override
  String get wgs84 => 'WGS-84';

  @override
  String get gcj02 => 'GCJ-02';

  @override
  String get onlyWgs84 => 'Hanya WGS-84';

  @override
  String get contactList => 'Kontak';

  @override
  String get contactDesc => 'Aturan filter pesan/kontak';

  @override
  String get dataClearDesc =>
      'Hapus pesan, paket, stasiun, dan data lokal lainnya';

  @override
  String get advancedDesc => 'Lab & alat pengembang';

  @override
  String get labDesc =>
      'Fitur lab masih diuji dan dapat memengaruhi pengalaman. Orientasi potret dikunci secara bawaan; aktifkan ini untuk mengizinkan lanskap.';

  @override
  String get systemLog => 'Log sistem';

  @override
  String get devDesc => 'Alat debug pengembang';

  @override
  String get simData => 'Aktifkan data demo (contoh stasiun/paket)';

  @override
  String get rxTx => 'RX / TX';

  @override
  String get stationCount2 => 'Jumlah stasiun';

  @override
  String get appInfo => 'Info aplikasi';

  @override
  String get clearMessages => 'Hapus semua riwayat obrolan';

  @override
  String get clearPackets2 => 'Hapus paket';

  @override
  String get clearStations => 'Hapus daftar stasiun';

  @override
  String get stationListDesc =>
      'Stasiun yang diterima beserta jejaknya, disimpan di perangkat ini';

  @override
  String clearStationsConfirm(String n) {
    return 'Hapus semua stasiun? Total $n. Tidak dapat dibatalkan (pesan, log, dan paket tidak terpengaruh).';
  }

  @override
  String get stationsCleared => 'Daftar stasiun dihapus';

  @override
  String get clearCache => 'Hapus cache';

  @override
  String get resetAll => 'Reset semua pengaturan';

  @override
  String get resetAllDesc => 'Kembalikan ke pengaturan pabrik';

  @override
  String get dataPersistence => 'Penyimpanan stasiun';

  @override
  String get autoSaveStations => 'Simpan data stasiun otomatis';

  @override
  String get gridFormat => 'Format grid';

  @override
  String get coordsFormat => 'Format koordinat';

  @override
  String get appVersion => 'Versi';

  @override
  String get appVersionDesc => 'Versi aplikasi saat ini';

  @override
  String get stationDetail => 'Detail stasiun';

  @override
  String get backToTop => 'Kembali ke atas';

  @override
  String get installApk => 'Pasang APRSlocus';

  @override
  String get install => 'Pasang';

  @override
  String get cancelInstall => 'Batal';

  @override
  String get openFolder => 'Buka folder';

  @override
  String get browse => 'Telusuri';

  @override
  String get downloadUpdate => 'Unduh pembaruan';

  @override
  String get downloadNow => 'Unduh sekarang';

  @override
  String get downloading => 'Mengunduh';

  @override
  String downloadProgress(Object p) {
    return 'Mengunduh $p%';
  }

  @override
  String get downloadComplete => 'Unduhan selesai';

  @override
  String get downloadFailed => 'Unduhan gagal';

  @override
  String get installNow => 'Pasang sekarang';

  @override
  String get installComplete => 'Pemasangan selesai';

  @override
  String get openInstallDir => 'Buka folder pemasangan';

  @override
  String get deletePackage => 'Hapus paket';

  @override
  String deletePackageConfirm(Object file) {
    return 'Hapus paket $file?';
  }

  @override
  String get deleteAllPackages => 'Hapus semua paket';

  @override
  String deleteAllPackagesWithCount(Object count) {
    return 'Hapus semua paket ($count)';
  }

  @override
  String deleteAllPackagesConfirm(Object count, Object size) {
    return 'Hapus $count paket terunduh ($size)? Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get historyVersions => 'Riwayat versi';

  @override
  String get current => 'Saat ini';

  @override
  String get newVersion => 'Versi baru';

  @override
  String get latestVersion => 'Anda sudah menggunakan versi terbaru';

  @override
  String get currentVersion => 'Versi APRSlocus saat ini';

  @override
  String get checking => 'Memeriksa pembaruan…';

  @override
  String get checkingGitCode => 'Memeriksa repositori GitCode';

  @override
  String get updateFailed => 'Pemeriksaan pembaruan gagal';

  @override
  String get noUpdateFound => 'Anda sudah menggunakan versi terbaru';

  @override
  String get newVersionFound => 'Versi baru tersedia';

  @override
  String get downloadAgain => 'Unduh ulang paket';

  @override
  String get openDownloads => 'Buka folder unduhan';

  @override
  String get releaseNotes => 'Catatan rilis';

  @override
  String currentVsRepo(Object local, Object remote) {
    return 'Terpasang v$local · Terbaru v$remote';
  }

  @override
  String installSize(Object os, Object size) {
    return 'Ukuran paket $os: $size';
  }

  @override
  String get alreadyDownloaded => 'Paket sudah diunduh';

  @override
  String get downloadReady => 'Unduh paket pemasangan';

  @override
  String get appInstallDir => 'Folder pemasangan';

  @override
  String get runInstaller => 'Jalankan installer';

  @override
  String get downloadUpdateTip => 'Unduh pembaruan lalu buka otomatis';

  @override
  String get openDownloadFolder => 'Buka folder unduhan';

  @override
  String groupBubble(String name) {
    return 'Grup · $name';
  }

  @override
  String get groupInviteTitle => 'Undangan obrolan grup';

  @override
  String groupInviteFrom(String from) {
    return '$from mengundang Anda ke obrolan grup';
  }

  @override
  String groupNameValue(String name) {
    return 'Nama grup: $name';
  }

  @override
  String groupCallsignValue(String call) {
    return 'Tanda panggil grup: $call';
  }

  @override
  String groupInviteAccepted(String name) {
    return 'Bergabung ke $name';
  }

  @override
  String get accept => 'Terima';

  @override
  String groupInviteRejected(String name) {
    return 'Menolak undangan ke $name';
  }

  @override
  String get reject => 'Tolak';

  @override
  String get appTagline => 'Pelacakan APRS';

  @override
  String gridValue(String grid) {
    return 'Grid $grid';
  }

  @override
  String packetsPerMinute(int count) {
    return '$count/mnt';
  }

  @override
  String get demo => 'Demo';

  @override
  String nextBeaconIn(String time) {
    return 'Beacon berikutnya $time';
  }

  @override
  String beaconCount(int count) {
    return 'Beacon $count';
  }

  @override
  String beaconSentAprsIs(String grid) {
    return 'Beacon posisi terkirim · Grid $grid · Terkirim ke APRS-IS';
  }

  @override
  String beaconSentDemo(String grid) {
    return 'Beacon posisi terkirim · Grid $grid · Demo';
  }

  @override
  String get getLocation => 'Dapatkan lokasi';

  @override
  String get disconnect => 'Putuskan';

  @override
  String get connectAprsIs => 'Sambungkan APRS-IS';

  @override
  String get packetsReceived => 'RX';

  @override
  String get passcodeUnverified => 'Login belum diverifikasi';

  @override
  String get passcodeWarning =>
      'Passcode atau kata sandi akun mungkin salah; pesan mungkin tidak berfungsi';

  @override
  String get goSettings => 'Pengaturan';

  @override
  String get connectingServer => 'Menghubungkan ke server…';

  @override
  String get notConnectedAprsServer => 'Belum tersambung ke APRS-IS';

  @override
  String connectingToServer(String server, int port) {
    return 'Menghubungkan ke $server:$port…';
  }

  @override
  String get connectNearbyDesc =>
      'Setelah tersambung, Anda menerima posisi dan pesan stasiun di sekitar';

  @override
  String get connectAction => 'Sambungkan';

  @override
  String get backgroundRunTip =>
      'Tips latar belakang: agar pelaporan posisi tetap berjalan, izinkan APRSlocus berjalan di latar belakang, nonaktifkan optimasi baterai, dan izinkan autostart.';

  @override
  String get connectedAprsIs => 'Tersambung ke APRS-IS';

  @override
  String get reselectPoint => 'Pilih ulang';

  @override
  String get disableClustering => 'Nonaktifkan pengelompokan';

  @override
  String get enableClustering => 'Aktifkan pengelompokan';

  @override
  String get heatmap => 'Peta panas stasiun';

  @override
  String get heatmapHint =>
      'Tampilkan peta panas kepadatan stasiun saat zoom diperkecil';

  @override
  String get groupTracking => 'Pelacakan grup';

  @override
  String get groupTrackingHint =>
      'Kelompokkan tanda panggil yang Anda pantau dan lacak di peta besar (konvoi / bersama teman). Mendukung lanskap.';

  @override
  String get newTrackGroup => 'Grup pelacakan baru';

  @override
  String get trackGroupNameHint => 'Nama, mis. Bersepeda Akhir Pekan';

  @override
  String get editTrackGroup => 'Edit grup pelacakan';

  @override
  String get deleteTrackGroup => 'Hapus grup pelacakan';

  @override
  String deleteTrackGroupConfirm(Object name) {
    return 'Hapus grup pelacakan “$name”?';
  }

  @override
  String get pickTrackMembers =>
      'Pilih anggota (centang tanda panggil yang dilacak)';

  @override
  String get saveAndTrack => 'Simpan & lacak';

  @override
  String get trackGroupsEmptyHint =>
      'Belum ada grup pelacakan. Ketuk “Grup pelacakan baru” untuk membuatnya.';

  @override
  String trackMemberSub(Object seen, Object type) {
    return '$type · $seen';
  }

  @override
  String get trackGroupEmpty =>
      'Anggota belum memiliki data posisi (belum diterima atau belum beacon). Ketuk di bawah untuk mengedit anggota.';

  @override
  String get trackActive => 'Online';

  @override
  String get trackWaitingPos => 'Menunggu posisi…';

  @override
  String get offlineShort => 'Offline';

  @override
  String get stoppedShort => 'Berhenti';

  @override
  String trackHeader(Object fixed, Object online, Object total) {
    return '$total anggota · $online online · $fixed terposisi';
  }

  @override
  String get groupChatShort => 'Obrolan';

  @override
  String groupChatTitle(Object name) {
    return 'Grup · $name';
  }

  @override
  String chatWithTitle(Object call) {
    return 'Obrolan dengan $call';
  }

  @override
  String get chatToGroupHint => 'Kirim pesan ke grup…';

  @override
  String chatToHint(Object call) {
    return 'Pesan ke $call…';
  }

  @override
  String get noMessagesHint => 'Belum ada pesan — sapa dulu!';

  @override
  String trackModeFollow(Object call) {
    return 'Mengikuti $call';
  }

  @override
  String get trackModeMe => 'Mengikuti saya';

  @override
  String get trackModeFitAll => 'Tetap muat semua';

  @override
  String get fitAll => 'Muat semua';

  @override
  String get noStationsYet =>
      'Belum ada data stasiun. Sambungkan ke APRS-IS untuk memilih anggota.';

  @override
  String get noPackets => 'Belum ada paket';

  @override
  String secondsAgo(int count) {
    return '$count dtk lalu';
  }

  @override
  String minutesAgo(int count) {
    return '$count mnt lalu';
  }

  @override
  String hoursAgo(int count) {
    return '$count jam lalu';
  }

  @override
  String daysAgo(int count) {
    return '$count hari lalu';
  }

  @override
  String copiedCoordsValue(String coords) {
    return 'Koordinat tersalin: $coords';
  }

  @override
  String copiedGridValue(String grid) {
    return 'Grid tersalin: $grid';
  }

  @override
  String distanceBearing(String distance, String bearing) {
    return '$distance km dari saya · Azimut $bearing°';
  }

  @override
  String weatherDataValue(String data) {
    return 'Cuaca · $data';
  }

  @override
  String get symbolLabel => 'Simbol';

  @override
  String get digipeaterTapHint =>
      'Ketuk digipeater untuk membuka detail stasiunnya';

  @override
  String get copiedFmoInfo => 'Info FMO tersalin';

  @override
  String get copiedAprslocusInfo => 'Info APRSlocus tersalin';

  @override
  String trackPoints(int count) {
    return 'Jejak ($count titik)';
  }

  @override
  String sendMessageTo(String call) {
    return 'Pesan ke $call…';
  }

  @override
  String get navigationUnavailable =>
      'Tidak ada aplikasi peta terpasang dan tidak ada aplikasi peta lain yang bisa dibuka';

  @override
  String stationNoData(String call) {
    return 'Belum ada data diterima dari $call';
  }

  @override
  String get software => 'Perangkat lunak';

  @override
  String get close => 'Tutup';

  @override
  String get nameLabel => 'Nama';

  @override
  String get viewSponsorDetails => 'Lihat detail penulis dan sponsor →';

  @override
  String get thanks => 'Terima kasih';

  @override
  String get usageNotice =>
      'Hanya untuk pembelajaran dan komunikasi radio amatir.\nPatuhi peraturan radio setempat';

  @override
  String get licenseNotice => 'GNU GPL v3 · Copyright © BG7LZQ';

  @override
  String appInfoText(String version) {
    return 'APRSlocus v$version\nPenulis: BG7LZQ (Darion)\nSitus web: Theez.top';
  }

  @override
  String get eggBg7lzq => 'Eh, kamu ngapain~';

  @override
  String get eggCuriosityWorld =>
      'Pertahankan rasa ingin tahumu, terus jelajahi dunia.';

  @override
  String get eggBg7pgw => 'Serius?';

  @override
  String get eggBg7lmw => 'Diam saja...';

  @override
  String get eggBg7osl => 'Nekat sekali';

  @override
  String get manualCallsignHint => 'Masukkan tanda panggil secara manual';

  @override
  String get noPacketReceived => 'Belum ada paket diterima';

  @override
  String get feedMode => 'Feed';

  @override
  String get conversationMode => 'Obrolan';

  @override
  String get messageFeed => 'Feed pesan';

  @override
  String messageTotal(int count) {
    return '$count pesan';
  }

  @override
  String get noMessages => 'Belum ada pesan';

  @override
  String get copiedClipboard => 'Tersalin ke papan klip';

  @override
  String get groupShortLabel => 'Grup';

  @override
  String get conversations => 'Obrolan';

  @override
  String get noConversations => 'Belum ada percakapan';

  @override
  String get groupNotFound => 'Grup tidak ditemukan';

  @override
  String get invite => 'Undang';

  @override
  String get manage => 'Kelola';

  @override
  String get noGroupMessages => 'Belum ada pesan grup';

  @override
  String get selectConversation => 'Pilih percakapan untuk mulai mengobrol';

  @override
  String get newConversation => 'Percakapan baru';

  @override
  String get newConversationDesc =>
      'Masukkan tanda panggil untuk memulai percakapan';

  @override
  String get callsignExample => 'Tanda panggil, mis. BG7ABC';

  @override
  String get start => 'Mulai';

  @override
  String get broadcastMessage => 'Pesan siaran';

  @override
  String get noStations => 'Tidak ada stasiun';

  @override
  String get broadcastHint =>
      'Setiap pesan dikirim terpisah ke setiap penerima';

  @override
  String broadcastSent(int count) {
    return 'Terkirim ke $count penerima';
  }

  @override
  String get searchCallsign => 'Cari tanda panggil…';

  @override
  String get broadcastContentHint => 'Masukkan pesan untuk disiarkan…';

  @override
  String get groupNameHint => 'Masukkan nama grup';

  @override
  String get create => 'Buat';

  @override
  String groupCallsignLine(String call) {
    return 'Tanda panggil grup: $call';
  }

  @override
  String get noMembers => 'Belum ada anggota';

  @override
  String get inviteMembersHint =>
      'Ketuk “Undang anggota” di bawah untuk menambahkan';

  @override
  String get remove => 'Hapus';

  @override
  String get inviteMembers => 'Undang anggota';

  @override
  String get deleteGroup => 'Hapus grup';

  @override
  String deleteGroupConfirm(String name) {
    return 'Hapus “$name”? Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get deleteConversation => 'Hapus obrolan';

  @override
  String deleteConversationConfirm(Object call) {
    return 'Hapus riwayat obrolan dengan $call? Obrolan juga akan dihapus dari daftar. Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String clearGroupChatConfirm(Object name) {
    return 'Hapus riwayat obrolan “$name”? Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String memberOnlineCount(int members, int online) {
    return '$members anggota · $online online';
  }

  @override
  String get leaveGroup => 'Keluar dari grup';

  @override
  String leaveGroupConfirm(String name) {
    return 'Keluar dari “$name”? Anda tidak akan menerima pesan dari grup ini.';
  }

  @override
  String leftGroup(String name) {
    return 'Keluar dari $name';
  }

  @override
  String get leave => 'Keluar';

  @override
  String inviteMembersTo(String name) {
    return 'Undang anggota ke $name';
  }

  @override
  String get manualCallsign => 'Masukkan tanda panggil manual';

  @override
  String inviteSent(String call) {
    return 'Undangan terkirim ke $call';
  }

  @override
  String get noMoreOnlineStations => 'Tidak ada lagi stasiun online';

  @override
  String get invited => 'Diundang';

  @override
  String get tapToInvite => 'Ketuk untuk mengundang';

  @override
  String get done => 'Selesai';

  @override
  String get addContact => 'Tambah kontak';

  @override
  String get addContactDesc =>
      'Masukkan tanda panggil untuk menambahkannya ke kontak';

  @override
  String contactAdded(String call) {
    return 'Kontak $call ditambahkan';
  }

  @override
  String get add => 'Tambah';

  @override
  String get stationary => 'Diam';

  @override
  String get unknown => 'Tidak diketahui';

  @override
  String get none => 'Tidak ada';

  @override
  String get manual => 'Manual';

  @override
  String get management => 'Kelola';

  @override
  String get debugLabel => 'Debug';

  @override
  String get information => 'Info';

  @override
  String get warning => 'Peringatan';

  @override
  String get errorLabel => 'Kesalahan';

  @override
  String countTimes(int count) {
    return '$count kali';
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
      'car': 'Mobil',
      'police': 'Polisi',
      'person': 'Orang',
      'digitalRepeater': 'Digipeater digital',
      'telephone': 'Telepon',
      'dxCluster': 'Kluster DX',
      'hfGateway': 'Gateway HF',
      'smallAircraft': 'Pesawat kecil',
      'mobileSatellite': 'Satelit bergerak',
      'disabled': 'Difabel',
      'snowmobile': 'Mobil salju',
      'redCross': 'Palang merah',
      'scouts': 'Pramuka',
      'house': 'Rumah',
      'redX': 'Tanda silang merah',
      'redDot': 'Titik merah',
      'fire': 'Kebakaran',
      'campground': 'Berkemah',
      'motorcycle': 'Sepeda motor',
      'train': 'Kereta',
      'fileServer': 'Server berkas',
      'hurricane': 'Badai',
      'dfTriangle': 'Segitiga DF',
      'postOffice': 'Kantor pos',
      'largeAircraft': 'Pesawat besar',
      'weatherStation': 'Stasiun cuaca',
      'satelliteDish': 'Antena satelit',
      'ambulance': 'Ambulans',
      'bicycle': 'Sepeda',
      'commandPost': 'Pusat komando',
      'fireStation': 'Pos pemadam',
      'horse': 'Berkuda',
      'fireTruck': 'Mobil pemadam',
      'glider': 'Pesawat layang',
      'hospital': 'Rumah sakit',
      'fmoStation': 'Stasiun FMO',
      'jeep': 'Jeep',
      'truck': 'Truk',
      'laptop': 'Laptop',
      'micERepeater': 'Digipeater Mic-E',
      'node': 'Node',
      'emergencyOps': 'Operasi darurat',
      'dog': 'Anjing',
      'gridSquare': 'Grid',
      'repeaterTower': 'Menara repeater',
      'boat': 'Kapal',
      'truckStop': 'Tempat istirahat truk',
      'semiTrailer': 'Truk gandeng',
      'van': 'Van',
      'waterStation': 'Stasiun air',
      'yagi': 'Antena Yagi',
      'shelter': 'Tempat berlindung',
      'rv': 'RV',
      'weatherSymbol': 'Stasiun cuaca',
      'balloon': 'Balon',
      'bus': 'Bus',
      'shuttle': 'Pesawat ulang-alik',
      'policeCar': 'Mobil polisi',
      'sailboat': 'Kapal layar',
      'school': 'Sekolah',
      'lodging': 'Penginapan',
      'hotel': 'Hotel',
      'other': 'Tidak diketahui',
    });
    return '$_temp0';
  }

  @override
  String symbolCategoryName(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'vehicles': 'Kendaraan / Lalu lintas',
      'facilities': 'Bangunan / Fasilitas',
      'weatherNature': 'Cuaca / Alam',
      'emergencyRescue': 'Tanggap darurat',
      'airWater': 'Udara / Perairan',
      'communications': 'Komunikasi / Lainnya',
      'other': 'Lainnya',
    });
    return '$_temp0';
  }

  @override
  String countryName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'CN': 'Tiongkok',
      'KR': 'Korea Selatan',
      'JP': 'Jepang',
      'US': 'Amerika Serikat',
      'CA': 'Kanada',
      'GB': 'Britania Raya',
      'DE': 'Jerman',
      'FR': 'Prancis',
      'IT': 'Italia',
      'ES': 'Spanyol',
      'RU': 'Rusia',
      'AU': 'Australia',
      'NZ': 'Selandia Baru',
      'BR': 'Brasil',
      'AR': 'Argentina',
      'MX': 'Meksiko',
      'ZA': 'Afrika Selatan',
      'IN': 'India',
      'TH': 'Thailand',
      'SG': 'Singapura',
      'MY': 'Malaysia',
      'ID': 'Indonesia',
      'PH': 'Filipina',
      'TW': 'Taiwan',
      'HK': 'Hong Kong',
      'MO': 'Makau',
      'other': 'Tidak diketahui',
    });
    return '$_temp0';
  }

  @override
  String get locationNotFixed => 'Belum ada posisi';

  @override
  String get simulatedLocation => 'Lokasi simulasi';

  @override
  String get savedLocation => 'Lokasi tersimpan';

  @override
  String get locationFailed => 'Gagal menentukan lokasi';

  @override
  String get locationStopped => 'Lokasi dihentikan';

  @override
  String get locationFixed => 'Posisi didapat';

  @override
  String get locationPermission => 'Izinkan akses lokasi…';

  @override
  String get gpsLocating => 'Mendapatkan lokasi GPS…';

  @override
  String get webLocationUnsupported =>
      'Lokasi otomatis tidak tersedia di web; masukkan koordinat manual';

  @override
  String locationStreamError(String error) {
    return 'Galat aliran lokasi: $error';
  }

  @override
  String locationInitError(String error) {
    return 'Inisialisasi lokasi gagal: $error';
  }

  @override
  String get beaconDisabled => 'Nonaktif';

  @override
  String get waitingForLocation => 'Menunggu lokasi';

  @override
  String get imminent => 'Segera';

  @override
  String get connTapToConnect =>
      'Belum tersambung · masuk APRS-IS dengan tombol sambungkan';

  @override
  String get connManuallyDisconnected => 'Belum tersambung · diputus manual';

  @override
  String connAutoReconnect(int seconds) {
    return 'Koneksi terputus · menyambung ulang dalam $seconds dtk…';
  }

  @override
  String connConnectingTarget(String target) {
    return 'Menghubungkan ke $target…';
  }

  @override
  String connOnline(String call) {
    return 'Tersambung · $call online';
  }

  @override
  String connRetry(int seconds) {
    return 'Koneksi gagal · mencoba lagi dalam $seconds dtk…';
  }

  @override
  String connPositionSent(String call) {
    return 'Tersambung · beacon posisi terkirim ($call)';
  }

  @override
  String get connDemoBeacon =>
      'Belum tersambung · beacon posisi tercatat (demo)';

  @override
  String get connPasscodeInvalid =>
      'Tersambung · belum diverifikasi (Passcode mungkin salah)';

  @override
  String get mapTypeAmap => 'AMAP';

  @override
  String get mapTypeAmapSatellite => 'AMAP Satelit';

  @override
  String get mapTypeVector => 'Peta vektor';

  @override
  String get amapGroup => 'Domestik';

  @override
  String get domesticMaps => 'Peta Tiongkok';

  @override
  String get internationalMaps => 'Peta global';

  @override
  String get metricUnits => 'Metrik (km/j, m)';

  @override
  String get coordDisplay => 'Tampilan koordinat';

  @override
  String mapDefaultCoord(int level) {
    return 'Beijing · Zoom $level';
  }

  @override
  String secondsValue(int count) {
    return '$count dtk';
  }

  @override
  String get stationSettingsDetail => 'Tanda panggil, SSID, simbol & komentar';

  @override
  String get stationIdentity => 'Identitas stasiun';

  @override
  String get aprsCallsignHint => 'Tanda panggil APRS, mis. BV2AAA';

  @override
  String get displayInfo => 'Info stasiun';

  @override
  String get ssidSuffix => 'Akhiran SSID';

  @override
  String get chooseSsidSuffix => 'Pilih akhiran SSID';

  @override
  String get mySymbol => 'Simbol saya';

  @override
  String get moreSymbols => 'Simbol lainnya';

  @override
  String get allAprsSymbols => 'Semua simbol APRS';

  @override
  String get beaconSettingsDetail => 'Sumber GPS, beacon & posisi manual';

  @override
  String get locationSource => 'Sumber lokasi';

  @override
  String get useDeviceLocation => 'Gunakan lokasi perangkat';

  @override
  String get manualCoordinates => 'Masukkan koordinat manual';

  @override
  String get locationMode => 'Mode lokasi';

  @override
  String get settingsLocModeSubtitle => 'Pilih metode lokasi';

  @override
  String get locModeGps => 'Hanya GPS';

  @override
  String get locModeGpsDesc => 'Hanya satelit, hemat baterai';

  @override
  String get locModeGpsNetwork => 'GPS + Jaringan';

  @override
  String get locModeGpsNetworkDesc =>
      'Jaringan hanya cadangan (saat GPS terputus); lokasi kasar tidak dicatat ke lintasan';

  @override
  String get locModeNetwork => 'Hanya jaringan';

  @override
  String get locModeNetworkDesc =>
      'Hanya seluler / Wi-Fi, akurasi ratusan meter; paling hemat daya, untuk perangkat tanpa GPS';

  @override
  String get locModeNetworkHint =>
      'Dalam mode hanya jaringan, lokasi hanya dari seluler / Wi-Fi: bisa meleset ratusan meter dan **tidak** dicatat ke lintasan atau riwayat. Tidak akan mengirim beacon otomatis kecuali kamu mengaktifkan “paksa laporan otomatis saat lokasi kasar”.';

  @override
  String get beaconingSection => 'Lapor otomatis';

  @override
  String get beaconIntervalTip => 'Interval beacon posisi, minimal 5 detik';

  @override
  String get beaconNetInterval => 'Interval hanya jaringan (dtk)';

  @override
  String get beaconNetIntervalTip =>
      'Dalam mode hanya jaringan dipakai interval tetap; lokasi seluler/Wi-Fi tidak punya kecepatan andal, jadi smart beacon (kecepatan / jarak / belokan) tidak dipakai';

  @override
  String get beaconContent => 'Isi beacon';

  @override
  String get beaconContentDesc => 'Dikirim bersama setiap beacon posisi';

  @override
  String get beaconTripMileage => 'Jarak perjalanan';

  @override
  String get beaconTotalMileage => 'Jarak total';

  @override
  String get iosFeatureUnsupported =>
      'iOS tidak mengizinkan tautan Bluetooth klasik / serial USB (hanya aksesori MFi), jadi fitur ini tidak dapat diaktifkan; gunakan APRS-IS lewat jaringan.';

  @override
  String get phoneBattery => 'Baterai ponsel';

  @override
  String get locationStatus => 'Status lokasi';

  @override
  String get relocate => 'Cari ulang';

  @override
  String get startGps => 'Mulai GPS';

  @override
  String get trackingBeaconing =>
      'Lokasi aktif dan beacon posisi terus dikirim';

  @override
  String get manualLocation => 'Posisi manual';

  @override
  String get latitudeHint => 'Lintang 39.9042';

  @override
  String get longitudeHint => 'Bujur 116.4074';

  @override
  String get invalidLatLng => 'Masukkan lintang dan bujur yang valid';

  @override
  String myLocationSetGrid(String grid) {
    return 'Lokasi ditetapkan · Grid $grid';
  }

  @override
  String get applyCoordinates => 'Terapkan koordinat';

  @override
  String get pickOnMap => 'Pilih di peta';

  @override
  String get manualLocationHelp =>
      'Jika lokasi otomatis tidak tersedia, masukkan koordinat atau pilih titik di peta untuk beaconing dan perhitungan jarak.';

  @override
  String get passcodeTip =>
      'Passcode login APRS-IS; buat online. Isi -1 untuk login belum diverifikasi';

  @override
  String get websocketOptional => 'URL WebSocket (opsional)';

  @override
  String get configChanged => 'Konfigurasi diubah';

  @override
  String get reconnectToApply => 'Sambung ulang untuk menerapkan';

  @override
  String get reconnected => 'Tersambung ulang';

  @override
  String get connectFailedCheckConfig => 'Koneksi gagal; periksa konfigurasi';

  @override
  String get rangeFilterDesc =>
      'Terima hanya paket stasiun dalam jangkauan yang ditentukan';

  @override
  String get filterCenterFollows => 'Ikuti lokasi saya untuk pusat filter';

  @override
  String get radiusTip =>
      'Radius terima (km); ketuk “Simpan & terapkan filter” untuk menerapkan';

  @override
  String get maxStationsTip =>
      'Jumlah maksimum stasiun di memori (bawaan tanpa batas; bisa dinaikkan)';

  @override
  String filterSavedRadius(String saved, int radius) {
    return '$saved · Radius $radius km';
  }

  @override
  String get receiveFilterDesc2 =>
      'Selain filter jangkauan, terima stasiun berdasarkan negara/wilayah atau tanda panggil persis';

  @override
  String get receiveCountryDesc =>
      'Terima semua stasiun dari suatu negara/wilayah berdasarkan prefiks tanda panggil';

  @override
  String get noCountriesSelected => 'Belum ada negara/wilayah dipilih';

  @override
  String get receiveOthersDesc =>
      'Terima stasiun dengan tanda panggil khusus yang tidak cocok dengan negara terpilih';

  @override
  String get addCountry => 'Tambah negara/wilayah';

  @override
  String get chatSettingsDetail => 'Pesan, kontak & data obrolan';

  @override
  String get messageCountLabel => 'Pesan';

  @override
  String get manageContacts => 'Kelola kontak';

  @override
  String deleteAllChatsConfirm(int count) {
    return 'Hapus semua $count riwayat obrolan? Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get chatCleared => 'Riwayat obrolan dihapus';

  @override
  String get noContacts => 'Belum ada kontak';

  @override
  String get addOrFavoriteContact =>
      'Ketuk “Tambah” di atas atau favoritkan stasiun di peta';

  @override
  String movingWithSpeed(String speed) {
    return 'Bergerak · $speed';
  }

  @override
  String get callsignMin3 => 'Tanda panggil minimal 3 karakter';

  @override
  String get deleteContact => 'Hapus kontak';

  @override
  String deleteContactConfirm(String call) {
    return 'Hapus kontak $call?';
  }

  @override
  String contactDeleted(String call) {
    return '$call dihapus';
  }

  @override
  String get dataMaintenance => 'Pemeliharaan data';

  @override
  String get clearAllData => 'Hapus semua data';

  @override
  String get clearAllDataIntro =>
      'Ini akan menghapus semua data lokal berikut:';

  @override
  String get chatHistory => 'Riwayat obrolan';

  @override
  String get logs => 'Log';

  @override
  String get irreversibleKeepSettings =>
      'Tindakan ini tidak dapat dibatalkan. Pengaturan koneksi dan tanda panggil tetap disimpan.';

  @override
  String get confirmClearAllData => 'Hapus semua data';

  @override
  String get clearAllDataConfirm =>
      'Hapus semua data lokal? Tindakan ini tidak dapat dibatalkan.';

  @override
  String get allDataCleared => 'Semua data lokal dihapus';

  @override
  String get confirmClear => 'Hapus';

  @override
  String get allowLandscape => 'Izinkan orientasi lanskap';

  @override
  String get packetParseTest => 'Tes parser paket';

  @override
  String get packetParseHint =>
      'Tempel paket APRS mentah, mis.:\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>Stasiun uji';

  @override
  String get parseAndApply => 'Parsing & terapkan';

  @override
  String get oobePasscodeMissing => 'Passcode belum diisi';

  @override
  String get oobePasscodeMissingDesc =>
      'Passcode adalah kode verifikasi login APRS-IS untuk tanda panggil Anda.\n\nNilai bawaan -1 (belum diverifikasi) dapat tersambung, tetapi pesan dan obrolan grup tidak akan berfungsi normal.\n\nCari Passcode yang benar untuk tanda panggil Anda di https://aprs.cool/AprsPG.';

  @override
  String get continueAnyway => 'Lanjutkan saja';

  @override
  String get fillPasscode => 'Isi Passcode';

  @override
  String get oobeMapFeatureDesc =>
      'Tile peta daring dengan stasiun APRS dan jejak di sekitar';

  @override
  String get oobeGpsFeatureDesc =>
      'Dapatkan lokasi Anda dan kirim beacon posisi ke APRS-IS';

  @override
  String get oobeMsgFeatureDesc =>
      'Bertukar pesan dengan stasiun, mendukung balasan otomatis';

  @override
  String get oobeIsFeatureDesc =>
      'Sambung ke server publik dan terima data stasiun APRS sedunia';

  @override
  String get oobeBackgroundTip =>
      'Tips: izinkan APRSlocus berjalan di latar belakang, nonaktifkan optimasi baterai, dan izinkan autostart agar beaconing tetap aktif.';

  @override
  String get oobeNextSteps =>
      'Selesaikan penyiapan dasar dalam beberapa langkah berikutnya. Anda dapat mengubahnya kapan saja di Pengaturan.';

  @override
  String get ssidDescShort =>
      'SSID adalah akhiran angka pada tanda panggil, mis. -9 pada BG7ABC-9';

  @override
  String get ssidOptional => 'Akhiran SSID (opsional)';

  @override
  String get noSsid => 'Tanpa akhiran (tanda panggil dasar)';

  @override
  String fullCallsign(String call) {
    return 'Tanda panggil lengkap: $call';
  }

  @override
  String get passcodeImportant => 'Passcode itu penting';

  @override
  String get passcodeImportantDesc =>
      'Passcode yang benar diperlukan untuk menerima pesan grup dan mengirim konfirmasi. -1 dapat tersambung, tetapi pesan tidak akan berfungsi normal.';

  @override
  String get lookupPasscode => 'Cari Passcode Anda →';

  @override
  String get passcodeLookupHint => 'Masukkan tanda panggil Anda, mis. BV2AAA';

  @override
  String sendToGroupHint(String group) {
    return 'Kirim ke $group…';
  }

  @override
  String sendToCallHint(String call) {
    return 'Kirim ke $call…';
  }

  @override
  String get selectMessageReply => 'Pilih pesan untuk membalas…';

  @override
  String get broadcastShort => 'Siaran';

  @override
  String memberCount(int count) {
    return '$count anggota';
  }

  @override
  String memberCountTap(int count) {
    return '$count anggota · ketuk untuk melihat';
  }

  @override
  String get stepRecipients => 'Penerima';

  @override
  String get stepContent => 'Pesan';

  @override
  String get selectAllOnline => 'Pilih semua yang online';

  @override
  String get clearSelection => 'Kosongkan pilihan';

  @override
  String get onlineOnly => 'Hanya online';

  @override
  String get noRecipients => 'Belum ada penerima dipilih';

  @override
  String selectedRecipients(int count) {
    return '$count dipilih';
  }

  @override
  String sendRecipientsList(int count, String calls) {
    return 'Mengirim ke $count: $calls';
  }

  @override
  String get stepName => 'Nama';

  @override
  String get stepMembers => 'Anggota';

  @override
  String get groupChatExplain =>
      'Obrolan grup menyiarkan ke tanda panggil grup sehingga semua anggota menerimanya. Tanda panggil grup dibuat otomatis dan undangan dikirim ke anggota yang Anda pilih.';

  @override
  String get noMembersSelected => 'Belum ada anggota dipilih';

  @override
  String get memberBlocked => 'Diblokir';

  @override
  String get memberJoined => 'Bergabung';

  @override
  String get memberPending => 'Menunggu';

  @override
  String get memberDeclined => 'Ditolak';

  @override
  String get memberLeft => 'Keluar';

  @override
  String get memberTimeout => 'Waktu habis';

  @override
  String get unblock => 'Buka blokir';

  @override
  String get block => 'Blokir';

  @override
  String get groupOwner => 'Pemilik';

  @override
  String systemMemberJoined(String call) {
    return '$call bergabung ke grup';
  }

  @override
  String systemMemberLeft(String call) {
    return '$call keluar dari grup';
  }

  @override
  String systemInviteDeclined(String call) {
    return '$call menolak undangan';
  }

  @override
  String get copyAllLogs => 'Salin semua log';

  @override
  String copiedLogs(int count) {
    return '$count entri log tersalin';
  }

  @override
  String get clearLogs => 'Hapus log';

  @override
  String get noLogs => 'Belum ada log';

  @override
  String get supportProject =>
      'Dukungan Anda membuat proyek ini melangkah lebih jauh';

  @override
  String get continuousIteration => 'Perbaikan berkelanjutan';

  @override
  String get continuousIterationDesc =>
      'Terus meningkatkan fitur dan pengalaman APRSlocus';

  @override
  String get sponsorSupport => 'Dukungan sponsor';

  @override
  String get sponsorMethods => 'Cara mendukung';

  @override
  String qrCodeTitle(String title) {
    return 'Kode QR $title';
  }

  @override
  String get qrLoadFailed => 'Gambar kode QR gagal dimuat';

  @override
  String get qrSaveWechat =>
      'Tekan lama untuk menyimpan · pindai dengan WeChat untuk mendukung';

  @override
  String get tapAnywhereClose => 'Ketuk di mana saja untuk menutup';

  @override
  String vectorMapLoadFailed(String error) {
    return 'Peta vektor gagal dimuat\n$error';
  }

  @override
  String get loadingVectorMap => 'Memuat peta vektor…';

  @override
  String get updateChannel => 'Saluran pembaruan';

  @override
  String get updateChannelQinglingHint => 'Kanal cermin mandiri (清零)';

  @override
  String serverReturned(int code) {
    return 'Server mengembalikan $code';
  }

  @override
  String get invalidResponseData => 'Format respons tidak valid';

  @override
  String get noVersionsFound => 'Tidak ada rilis ditemukan';

  @override
  String get noWindowsInstaller =>
      'Tidak ada installer Windows untuk rilis ini';

  @override
  String get noApkInstaller => 'Tidak ada APK untuk rilis ini';

  @override
  String get connectingEllipsis => 'Menghubungkan…';

  @override
  String downloadHttpError(int code) {
    return 'Unduhan gagal: HTTP $code';
  }

  @override
  String downloadedBytes(String received, String total) {
    return 'Terunduh $received / $total';
  }

  @override
  String androidInstallHelp(String path) {
    return 'Paket terunduh ke:\n$path\n\nKetuk “Pasang” untuk membuka installer sistem.\n\nJika Android memblokir aplikasi tidak dikenal, izinkan APRSlocus memasang aplikasi tidak dikenal di pengaturan sistem.';
  }

  @override
  String windowsInstallHelp(String path) {
    return 'Installer disimpan ke:\n$path\n\nKetuk “Jalankan sekarang” untuk meluncurkannya, atau buka folder penyimpanannya.';
  }

  @override
  String get openContainingFolder => 'Buka folder penyimpanan';

  @override
  String get runNow => 'Jalankan sekarang';

  @override
  String get cannotRunInstaller =>
      'Tidak dapat menjalankan installer. Buka manual dari folder penyimpanannya.';

  @override
  String get cannotLaunchInstaller =>
      'Tidak dapat meluncurkan installer. Buka paket secara manual.';

  @override
  String get openPackageManually => 'Buka paket di pengelola berkas';

  @override
  String cannotOpenPackage(String error) {
    return 'Tidak dapat membuka paket: $error';
  }

  @override
  String get installPermissionTitle => 'Izinkan pemasangan aplikasi';

  @override
  String get installPermissionDesc =>
      'APRSlocus tidak diizinkan memasang aplikasi.\n\nKetuk “Pengaturan”, izinkan aplikasi ini memasang aplikasi tidak dikenal, lalu kembali dan coba lagi.';

  @override
  String get recheck => 'Periksa lagi';

  @override
  String newVersionTitle(String version) {
    return 'Versi baru v$version tersedia';
  }

  @override
  String repoLatestTitle(String version) {
    return 'Versi terbaru repositori v$version';
  }

  @override
  String get checkingLatest => 'Memeriksa versi terbaru…';

  @override
  String get connectingGitCode => 'Menghubungkan ke GitCode';

  @override
  String get noReleaseNotes => 'Tidak ada catatan rilis';

  @override
  String noInstallerHistoryHint(String platform) {
    return 'Tidak ada paket $platform untuk rilis ini. Pilih versi yang bisa diunduh dari Riwayat.';
  }

  @override
  String get latestVersionLabel => 'Versi terbaru';

  @override
  String packageSize(String platform, String size) {
    return 'Ukuran paket $platform: $size';
  }

  @override
  String get updateContents => 'Yang baru';

  @override
  String get redownload => 'Unduh ulang';

  @override
  String get downloadInstaller => 'Unduh installer';

  @override
  String get downloadAndInstall => 'Unduh & pasang';

  @override
  String get localPackageExists => 'Paket sudah tersedia secara lokal';

  @override
  String get packageDeleted => 'Paket dihapus';

  @override
  String versionCount(int count) {
    return '$count versi';
  }

  @override
  String get noInstaller => 'Tidak ada paket';

  @override
  String get download => 'Unduh';

  @override
  String get viewChangelog => 'Lihat catatan rilis';

  @override
  String versionChangelog(String version) {
    return 'Catatan rilis v$version';
  }

  @override
  String get gotIt => 'Mengerti';

  @override
  String get leaveAction => 'Keluar';

  @override
  String localRepoVersion(Object latest, Object local) {
    return 'Lokal v$local · Repositori terbaru v$latest';
  }

  @override
  String get unverified => 'Belum diverifikasi';

  @override
  String get passcodeUnverifiedHint => '-1 (belum diverifikasi)';

  @override
  String get passcodeMessageWarning =>
      'Passcode login APRS-IS. Menggunakan -1 membuat pengiriman/penerimaan pesan tidak normal.';

  @override
  String get settingsStationIdentitySubtitle =>
      'Tanda panggil, SSID dan komentar';

  @override
  String get settingsDisplayInfoSubtitle => 'Simbol saya dan posisi saat ini';

  @override
  String get settingsLocSourceSubtitle => 'Pilih sumber posisi';

  @override
  String get settingsBeaconSubtitle => 'Sakelar, interval & isi laporan';

  @override
  String get settingsManualLocSubtitle =>
      'Input manual atau pilih di peta bila tidak ada posisi';

  @override
  String get settingsManualLocHint =>
      'Bila lokasi otomatis tidak tersedia, masukkan koordinat manual atau pilih di peta untuk pelaporan beacon dan perhitungan jarak stasiun.';

  @override
  String get settingsConnStatusSubtitle => 'Status dan info koneksi';

  @override
  String get settingsServerSubtitle => 'Server APRS-IS dan passcode';

  @override
  String get settingsFilterSubtitle => 'Pusat filter dan radius';

  @override
  String get settingsReceivePrefSubtitle =>
      'Terima berdasarkan negara/wilayah atau tanda panggil';

  @override
  String get settingsGeneralSubtitle => 'Tema, bahasa dan tampilan koordinat';

  @override
  String get settingsMapSubtitle => 'Jenis dan tampilan peta';

  @override
  String get settingsChatStatsSubtitle => 'Statistik pesan dan kontak';

  @override
  String get settingsChatManageSubtitle => 'Kontak dan data obrolan';

  @override
  String get settingsClearDataSubtitle => 'Hapus catatan lokal';

  @override
  String get settingsLabSubtitle => 'Fitur eksperimental';

  @override
  String get settingsDevSubtitle => 'Debug dan pengujian';

  @override
  String get settingsFilterHint =>
      'Hanya terima paket stasiun dalam jangkauan yang ditentukan';

  @override
  String get settingsReceivePrefHint =>
      'Selain filter jangkauan, terima stasiun berdasarkan grup negara/wilayah atau tanda panggil persis';

  @override
  String get settingsContribCodeOptimization => 'Optimasi kode';

  @override
  String get eggBg2hcb => 'Hidup ini penuh meong-meong~';

  @override
  String get deviceInfoTitle => 'Identifikasi perangkat';

  @override
  String get deviceToCall => 'To-call';

  @override
  String get deviceModel => 'Model';

  @override
  String get deviceClass => 'Kelas perangkat';

  @override
  String get deviceFilter => 'Filter perangkat';

  @override
  String get lookupQrz => 'Tanda panggil QRZ';

  @override
  String get lookupAprsFi => 'Posisi aprs.fi';

  @override
  String get aprsTv => 'APRS.tv';

  @override
  String get aprsTvInfo => 'Halaman detail';

  @override
  String get aprsTvMap => 'Lihat di peta';

  @override
  String get linkOpenFailed => 'Tidak dapat membuka tautan';

  @override
  String get beaconAutoAskTitle => 'Tersambung — laporkan posisi otomatis?';

  @override
  String get beaconAutoAskDesc =>
      'Biarkan APRSlocus otomatis melaporkan posisi Anda (beacon) saat tersambung? Disarankan untuk penggunaan bergerak. Pilih tidak untuk hanya menerima (Anda tetap bisa mengirim manual kapan saja).';

  @override
  String get beaconAutoYes => 'Lapor otomatis';

  @override
  String get beaconAutoNo => 'Hanya terima';

  @override
  String get beaconOffChip => 'Lapor otomatis nonaktif';

  @override
  String get quickTrackCreate => 'Grup pelacakan baru';

  @override
  String get quickTrackHint =>
      'Pilih stasiun yang Anda terima, atau ketik tanda panggil — lacak langsung di peta, tanpa perlu grup obrolan.';

  @override
  String get quickTrackName => 'Nama (opsional)';

  @override
  String get quickTrackPickLabel => 'Pilih stasiun untuk dilacak';

  @override
  String get quickTrackNoStations =>
      'Belum ada stasiun diterima — ketik tanda panggil di bawah (pisahkan dengan koma)';

  @override
  String get quickTrackManualHint => 'Ketik tanda panggil, mis. BG7PGW,BG7LMW';

  @override
  String get quickTrackStart => 'Mulai melacak';

  @override
  String get quickTrackNeedMembers =>
      'Pilih atau ketik minimal satu tanda panggil';

  @override
  String get weatherPanelTitle => 'Cuaca · Tips Ham';

  @override
  String get weatherPanelSub => 'QWeather · Lokasi Saat Ini';

  @override
  String get weatherRefresh => 'Segarkan';

  @override
  String get weatherPowered => 'Didukung oleh QWeather · APRSlocus';

  @override
  String get hfTitle => 'Propagasi HF';

  @override
  String get hfSixMeter => 'Band 6m';

  @override
  String get hfEs => 'Es (E sporadis)';

  @override
  String get hfAurora => 'Aurora';

  @override
  String get hfF2 => 'Lapisan F2';

  @override
  String get hfBand => 'Band';

  @override
  String get hfDay => 'Siang';

  @override
  String get hfNight => 'Malam';

  @override
  String get hfNow => 'Sekarang';

  @override
  String get hfSfi => 'Fluks surya';

  @override
  String get hfKp => 'Indeks Kp';

  @override
  String get hfAIndex => 'Indeks A';

  @override
  String get hfSunspots => 'Bintik matahari';

  @override
  String get hfXray => 'Sinar-X';

  @override
  String get hfSolarWind => 'Angin surya';

  @override
  String get hfGeomag => 'Geomag';

  @override
  String get hfNoise => 'Derau';

  @override
  String get hfMuf => 'MUF';

  @override
  String get hfNoData => 'Belum ada data HF — dimuat otomatis saat daring';

  @override
  String get hfUnavailable => 'Layanan propagasi HF tidak tersedia';

  @override
  String get hfQGood => 'Bagus';

  @override
  String get hfQFair => 'Sedang';

  @override
  String get hfQPoor => 'Buruk';

  @override
  String get hfQClosed => 'Tertutup';

  @override
  String get hfPowered =>
      'Data propagasi oleh hamqsl.com (N0NBH) · rata-rata global, bukan pengukuran lokal';

  @override
  String get hfTipStorm =>
      'Badai geomagnetik (Kp≥5): jalur HF kutub meredup parah dan DX lintas kutub hampir hilang — coba jalur lintang rendah atau VHF/UHF lokal';

  @override
  String get hfTipGeomagActive =>
      'Medan geomagnetik tidak tenang: jalur HF lintang tinggi kurang stabil — beri waktu panggil lebih lama untuk DX';

  @override
  String get hfTipLowSfi =>
      'Aktivitas surya rendah (SFI<100): 15/12/10m siang kurang hidup — utamakan 40/30/20m';

  @override
  String get hfTipHighSfi =>
      'Aktivitas surya tinggi (SFI≥150): 15/12/10m siang berpeluang DX jarak jauh';

  @override
  String get hfTipHighNoise =>
      'Derau tinggi: sinyal lemah sulit disalin — persempit bandwidth, turunkan gain RF, pakai mode sempit bila perlu';

  @override
  String hfTipBandGood(String b) {
    return '$b terbuka: utamakan band ini untuk memanggil';
  }

  @override
  String hfTipBandPoor(String b) {
    return '$b buruk: coba band lain, atau tunggu garis kelabu fajar/senja';
  }

  @override
  String get weatherCurLoc => 'Lokasi saat ini';

  @override
  String get weatherNoLoc =>
      'Belum ada lokasi — aktifkan lokasi di Stasiun saya untuk melihat cuaca';

  @override
  String get weatherUnavail => 'Layanan cuaca tidak tersedia';

  @override
  String get weatherDataFail => 'Gagal mengambil data cuaca';

  @override
  String get weatherConnFail => 'Koneksi layanan cuaca gagal';

  @override
  String get weatherCloud => 'Awan';

  @override
  String get weatherDew => 'Titik embun';

  @override
  String get weatherHumidity => 'Kelembapan';

  @override
  String get weatherWindDir => 'Arah angin';

  @override
  String get weatherWindScale => 'Kekuatan angin';

  @override
  String get weatherWindSpeed => 'Kecepatan angin';

  @override
  String get weatherPressure => 'Tekanan';

  @override
  String get weatherVis => 'Jarak pandang';

  @override
  String get weatherPrecip => 'Presipitasi';

  @override
  String weatherFeels(String v) {
    return 'Terasa $v°';
  }

  @override
  String weatherObserved(String t) {
    return 'Diamati $t';
  }

  @override
  String get hamTitle => 'Tips radio amatir';

  @override
  String get hamNoData =>
      'Setelah cuaca dimuat, tips tentang pemasangan antena, operasi, dan keamanan petir akan muncul';

  @override
  String get hamStorm1 =>
      'Cuaca badai petir: JANGAN memasang atau mengoperasikan antena di luar ruangan! Lepaskan kabel feeder untuk menghindari kerusakan akibat lonjakan petir';

  @override
  String get hamStorm2 =>
      'Jika sudah terpasang, segera turunkan; beralih ke mendengarkan repeater / HF di dalam ruangan dan jaga peralatan tetap kering';

  @override
  String get hamRain =>
      'Presipitasi: bawa penutup hujan / kotak kering, segel konektor dengan selotip atau heat-shrink, dan pastikan kabel feeder tidak tergenang';

  @override
  String get hamCold =>
      'Dingin / salju: kapasitas baterai Li-ion turun — bawa baterai cadangan, simpan tetap hangat; perhatikan SWR bila terbentuk es pada antena';

  @override
  String hamWind(String w) {
    return 'Angin $w: pasang guy dan kokohkan antena; turunkan beam / long wire saat beres-beres';
  }

  @override
  String hamHot(String t) {
    return 'Panas $t°C: cukupi cairan; hindari transmisi daya penuh yang terlalu lama agar perangkat tidak panas berlebih';
  }

  @override
  String hamHumid(String h) {
    return 'Kelembapan $h%: uap air menurunkan isolasi dan efisiensi antena; rugi VHF/UHF lebih besar; jaga konektor bebas karat';
  }

  @override
  String hamFog(String v) {
    return 'Jarak pandang rendah ($v km): berkendara hati-hati; kabut dapat membentuk ducting — coba kontak VHF/UHF jarak jauh';
  }

  @override
  String get hamGood =>
      'Cuaca bagus untuk beroperasi! Coba repeater / simplex di VHF-UHF; ionosfer HF berubah pada malam hari';

  @override
  String hamWindExtra(String w) {
    return 'Angin $w: tetap pasang guy pada antena dan utamakan keselamatan di lapangan';
  }

  @override
  String get hamStorm3 =>
      'Petir mendekat: lepaskan kabel feeder antena dari rig, pindahkan ke pembumian di luar untuk melepas muatan, matikan dan cabut listrik agar lonjakan tidak masuk lewat AC atau LAN; jangan gunakan antena luar atau telepon kabel';

  @override
  String get hamStorm4 =>
      'QRN melonjak di sekitar badai petir dan noise floor HF naik; tunggu sekitar 30 menit setelah petir berhenti sebelum memasang antena dan memancar lagi';

  @override
  String get hamExtreme =>
      'Hujan sangat lebat: waspadai banjir bandang, genangan, dan batu jatuh — jangan memasang di tepi sungai atau tanah rendah; buat drip loop di tempat feeder masuk dinding';

  @override
  String hamGale(String w) {
    return 'Kekuatan angin $w: JANGAN memanjat tower atau tiang! Turunkan atau baringkan Yagi dan long wire, serta periksa guy, angkur, dan stay tiang';
  }

  @override
  String get hamIce =>
      'Es pada antena dan feeder menaikkan SWR dan menambah beban es: jangan memaksa daya penuh, periksa ketegangan guy dulu, dan tunggu es mencair sebelum operasi normal';

  @override
  String get hamFrost =>
      'Di bawah 0℃: kapasitas baterai litium turun tajam — simpan cadangan tetap hangat di kantong; waspadai radang dingin pada tangan dan wajah, bawa penghangat tangan';

  @override
  String get hamHeat2 =>
      'Panas membuat PA dan PSU mengalami derating: turunkan daya, perpendek transmisi berkelanjutan, dan pastikan ventilasi memadai';

  @override
  String get hamDust =>
      'Badai debu: pasir halus di konektor dan isolator menyebabkan kebocoran dan noise — gunakan penutup debu; gesekan kering menimbulkan listrik statis, jadi pastikan pembumian yang baik';

  @override
  String get hamAir =>
      'Kualitas udara buruk: kenakan masker di luar dan batasi aktivitas berat; lapisan polutan pada isolator antena menambah noise bocor, jadi bersihkan setelah selesai';

  @override
  String hamDew(String d) {
    return 'Selisih titik embun hanya $d℃ — udara mendekati jenuh: peralatan dan feeder bisa berembun; biarkan peralatan menghangat dan kering sebelum dinyalakan untuk menghindari korsleting';
  }

  @override
  String hamUV(String u) {
    return 'Indeks UV $u (tinggi): lindungi diri dari sengatan matahari saat kerja lapangan — paparan lama juga mempercepat penuaan jaket coax dan cable tie';
  }

  @override
  String hamLowPressure(String p) {
    return 'Tekanan rendah ($p hPa): cuaca cenderung tidak stabil — untuk sesi lapangan yang panjang, siapkan jalur evakuasi dan pantau peringatan terdekat';
  }

  @override
  String hamHighPressure(String p) {
    return 'Tekanan tinggi dan stabil ($p hPa): inversi mudah terbentuk dan ducting troposfer VHF/UHF mungkin terjadi — coba kontak langsung atau via repeater di luar jangkauan pandang';
  }

  @override
  String get hamGrayLine =>
      'Anda berada di grey line matahari terbit/terbenam: propagasi HF 20/40m memuncak sekarang — jendela emas untuk DX jarak jauh';

  @override
  String get hamNight =>
      'Lapisan D menghilang pada malam hari: absorpsi 80/40m turun dengan noise lebih rendah — bagus untuk komunikasi regional dan jarak jauh malam hari';

  @override
  String get hamRainFade =>
      'Hujan lebat menyebabkan rain fade di atas 1.2GHz: untuk microwave dan EME, turunkan ke band lebih rendah atau tunggu hujan reda';

  @override
  String get hamShower =>
      'Hujan lokal cepat datang dan pergi: bawa penutup hujan, perhatikan pergerakan awan, dan hentikan transmisi sebelum melepas feeder';

  @override
  String get hamLevelDanger => 'Keselamatan';

  @override
  String get hamLevelWarn => 'Perhatian';

  @override
  String get hamLevelGood => 'Propagasi';

  @override
  String get hamLevelTip => 'Tips';

  @override
  String hamMore(String n) {
    return 'Tampilkan semua $n tips';
  }

  @override
  String get hamLess => 'Ringkas';

  @override
  String get weatherForecast3 => 'Prakiraan 3 Hari';

  @override
  String get weatherDaily15 => 'Lihat cuaca 15 hari';

  @override
  String get weatherDaily15Title => 'Tren Cuaca 15 Hari';

  @override
  String get weatherToday => 'Hari ini';

  @override
  String get weatherTomorrow => 'Besok';

  @override
  String get weatherDayAfter => 'Lusa';

  @override
  String weatherWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': 'Sen',
      '2': 'Sel',
      '3': 'Rab',
      '4': 'Kam',
      '5': 'Jum',
      '6': 'Sab',
      '7': 'Min',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get weatherSunrise => 'Matahari terbit';

  @override
  String get weatherSunset => 'Matahari terbenam';

  @override
  String get weatherUV => 'UV';

  @override
  String get weatherDetails => 'Detail';

  @override
  String get weatherAQIPrimary => 'Polutan utama';

  @override
  String get airExcellent => 'Sangat baik';

  @override
  String get airGood => 'Baik';

  @override
  String get airModerate => 'Polusi ringan';

  @override
  String get airUnhealthy => 'Polusi sedang';

  @override
  String get airVeryUnhealthy => 'Polusi berat';

  @override
  String get airHazardous => 'Polusi sangat berat';

  @override
  String get weatherAir => 'AQI';

  @override
  String get issStation => 'ISS';

  @override
  String get applyStationFilter => 'Terapkan filter stasiun ke peta';

  @override
  String get stationFilterOn => 'Difilter oleh panel stasiun';

  @override
  String get stationList => 'Daftar stasiun';

  @override
  String get statsPanel => 'Statistik';

  @override
  String get statsOverview => 'Ringkasan sistem';

  @override
  String get statsTotalRx => 'Paket RX';

  @override
  String get statsTotalTx => 'Paket TX';

  @override
  String get statsRate => 'Laju';

  @override
  String statsPerMin(String n) {
    return '$n/mnt';
  }

  @override
  String get statsStationsTotal => 'Stasiun';

  @override
  String get statsCap => 'Kapasitas';

  @override
  String get statsConn => 'Tautan';

  @override
  String get statsConnected => 'Tersambung';

  @override
  String get statsDisconnected => 'Offline';

  @override
  String get statsMyGrid => 'Grid saya';

  @override
  String get statsAprslocusUsers => 'Pengguna APRSlocus';

  @override
  String get statsFarthest => 'Terjauh';

  @override
  String get statsStatusDist => 'Rincian status';

  @override
  String get statsTypeDist => 'Rincian jenis';

  @override
  String get statsGridDist => 'Rincian grid';

  @override
  String get statsGridHint =>
      'Stasiun per field Maidenhead (4 karakter), diurutkan';

  @override
  String statsGridCount(String n) {
    return '$n grid';
  }

  @override
  String get statsGridEmpty => 'Belum ada posisi stasiun';

  @override
  String get statsDeviceDist => 'Kelas perangkat';

  @override
  String get statsOther => 'Metrik lainnya';

  @override
  String get statsAvgSpeed => 'Rata-rata kecepatan';

  @override
  String get statsLastHeard => 'Terakhir terdengar';

  @override
  String get statsPackets => 'Paket (terbaru)';

  @override
  String get statsNoData => 'Tidak ada data';

  @override
  String get noStationsFiltered =>
      'Tidak ada stasiun yang cocok dengan filter saat ini';

  @override
  String get noStationsFilteredHint =>
      'Filter atau jangkauan terima terlalu sempit. Kosongkan filter untuk mencoba lagi; jangkauan terima ada di Pengaturan.';

  @override
  String get clearStationFilter => 'Kosongkan filter';

  @override
  String get clearSearch => 'Kosongkan pencarian';

  @override
  String get activeConditions => 'Kondisi aktif';

  @override
  String get statsMovingCount => 'Bergerak';

  @override
  String get statsOnlineRate => 'Rasio online';

  @override
  String get statsGridCountLabel => 'Jumlah grid';

  @override
  String get maxPackets => 'Batas riwayat paket';

  @override
  String get maxPacketsTip =>
      'Berapa paket yang disimpan di halaman paket (bawaan 2000; lebih tinggi memakai lebih banyak memori)';

  @override
  String get maxTrackPts => 'Batas titik jejak';

  @override
  String get maxTrackPtsTip =>
      'Titik jejak per stasiun (bawaan 300; menentukan seberapa jauh jejak bisa ditelusuri; titik dicatat hanya setelah bergerak 20 m)';

  @override
  String get onlineWindow => 'Jendela online (menit)';

  @override
  String get onlineWindowTip =>
      'Stasiun tanpa laporan lebih lama dari ini dianggap offline (bawaan 5 menit)';

  @override
  String get chatRecords => 'Riwayat obrolan';

  @override
  String get chatRecordsCleared => 'Riwayat obrolan dihapus';

  @override
  String get deviceCat => 'Perangkat';

  @override
  String get deviceCatDesc => 'Sumber data · tautan · iGate';

  @override
  String get deviceSettings2 => 'Pengaturan perangkat';

  @override
  String get deviceSettingsSubtitle => 'Sambungkan peralatan radio Anda';

  @override
  String get underConstruction => 'Sedang dibangun — belum tersedia';

  @override
  String get underConstructionHint => 'Fitur ini masih dikembangkan. Nantikan.';

  @override
  String get storageLimit => 'Batas data';

  @override
  String get storageLimitSubtitle => 'Berapa banyak data yang disimpan lokal';

  @override
  String get connectionCard2 => 'Koneksi APRS-IS';

  @override
  String get immersiveMap => 'Peta imersif';

  @override
  String get immersiveMapTip =>
      'Gaya navigasi: berpusat pada Anda, heading-up, HUD sudut';

  @override
  String get headingUp => 'Heading ke atas';

  @override
  String get northUp => 'Utara ke atas';

  @override
  String get followMe => 'Ikuti saya';

  @override
  String get beaconCountdown => 'Beacon berikutnya';

  @override
  String get beaconOff => 'nonaktif';

  @override
  String get unlocated => 'Belum ada posisi';

  @override
  String get platform => 'Platform';

  @override
  String get nearbyStations => 'Stasiun sekitar';

  @override
  String get honorWall => 'Kehormatan';

  @override
  String get accountHonors => 'Kehormatan akun';

  @override
  String get achievementsSection => 'Pencapaian';

  @override
  String get notLit => 'Belum';

  @override
  String honorCriteriaLine(String c) {
    return 'Cara mendapatkan: $c';
  }

  @override
  String get badgeFallback => 'Lencana';

  @override
  String honoredBadges(String n, String m) {
    return '$n/$m lencana terbuka';
  }

  @override
  String achievementsProgress(String n, String m) {
    return '$n/$m pencapaian';
  }

  @override
  String get beaconNotConnected => 'Belum tersambung';

  @override
  String get beaconSendRejected => 'Beacon posisi gagal dikirim';

  @override
  String beaconRecordedLocally(String grid) {
    return 'Beacon posisi dicatat di perangkat · Grid $grid';
  }

  @override
  String beaconQueuedForRadio(String grid) {
    return 'Beacon posisi menunggu transmisi radio · Grid $grid';
  }

  @override
  String get beaconWaitingFix => 'Menunggu posisi';

  @override
  String get beaconNeedConfirm => 'Konfirmasi lapor';

  @override
  String get reportStartNow => 'Mulai lapor';

  @override
  String get beaconSoon => 'Segera';

  @override
  String beaconNextIn(String s) {
    return 'Laporan berikutnya dalam $s';
  }

  @override
  String get beaconImminent => 'Segera melapor…';

  @override
  String get notifConnected => 'Tersambung';

  @override
  String get notifConnecting => 'Menghubungkan';

  @override
  String get notifDisconnected => 'Terputus';

  @override
  String notifIcomLanConnected(String name) {
    return '$name tersambung';
  }

  @override
  String notifIcomLanDisconnected(String name) {
    return '$name terputus';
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
  String get selectAll => 'Pilih semua';

  @override
  String get deselectAll => 'Batal pilih semua';

  @override
  String selectedCount(int n) {
    return '$n dipilih';
  }

  @override
  String deleteSelected(int n) {
    return 'Hapus ($n)';
  }

  @override
  String deleteSelectedConfirm(int n) {
    return 'Hapus $n obrolan yang dipilih? Tindakan ini tidak dapat dibatalkan.';
  }

  @override
  String get chatManageHint =>
      'Ketuk obrolan untuk memilih; tekan lama juga memilih';

  @override
  String conversationsDeleted(int n) {
    return '$n obrolan dihapus';
  }

  @override
  String get stationActions => 'Tindakan stasiun';

  @override
  String get deleteStation => 'Hapus stasiun';

  @override
  String deleteStationConfirm(String name) {
    return 'Hapus stasiun $name? Stasiun akan dihapus dari daftar dan muncul kembali jika paketnya diterima lagi.';
  }

  @override
  String get unfavorite => 'Hapus dari favorit';

  @override
  String get copyCallsign => 'Salin tanda panggil';

  @override
  String get callsignCopied => 'Tanda panggil disalin';

  @override
  String get stationDeleted => 'Stasiun dihapus';

  @override
  String get exportAdif => 'Ekspor ADIF';

  @override
  String get exportAdifDesc =>
      'Ekspor obrolan sebagai berkas log ADIF, dapat diimpor ke Log4OM, N3FJP, dan sejenisnya';

  @override
  String get export => 'Ekspor';

  @override
  String get adifHint =>
      'Setiap catatan hanya berisi tanda panggil dan waktu pesan pertama (UTC); mode dan band tidak disertakan';

  @override
  String get adifNoSelection => 'Pilih setidaknya satu obrolan untuk diekspor';

  @override
  String adifExported(int n) {
    return '$n catatan diekspor';
  }

  @override
  String get adifExportDone => 'Ekspor selesai';

  @override
  String get adifExportFailed =>
      'Ekspor gagal — periksa izin penyimpanan atau ruang kosong';

  @override
  String adifSavedTo(String path) {
    return 'Disimpan ke: $path';
  }

  @override
  String get adifCopyPath => 'Salin jalur';

  @override
  String get adifPathCopied => 'Jalur disalin';

  @override
  String get chatShortLabel => 'Pribadi';

  @override
  String get adifLogFile => 'Ekspor obrolan ke berkas log';

  @override
  String get adifOptions => 'Opsi ekspor';

  @override
  String get adifMode => 'Mode (MODE)';

  @override
  String get adifNotWritten => 'Kosongkan';

  @override
  String get adifModePkt => 'PKT (paket, disarankan)';

  @override
  String get adifModeFm => 'FM (suara)';

  @override
  String get adifModeData => 'DATA (data)';

  @override
  String get adifSubModeAprs => 'Tambahkan SUBMODE=APRS';

  @override
  String get adifBand => 'Band (BAND)';

  @override
  String get adifStripSsid => 'Tulis panggilan dasar saja (hapus -SSID)';

  @override
  String get adifPreview => 'Pratinjau (catatan yang akan ditulis)';

  @override
  String get adifModeRequiredHint =>
      'Sebagian besar logbook (termasuk QRZ) mewajibkan MODE; tanpa itu akan ditolak';

  @override
  String get adifFreq => 'Frekuensi (FREQ)';

  @override
  String get adifFreqHint => 'Dalam MHz; kosongkan untuk tidak menulis';

  @override
  String get adifFreqInvalid => 'Masukkan angka dalam MHz, mis. 144.640';

  @override
  String get sysTitle => 'Status sistem';

  @override
  String get sysLinkOff => 'Nonaktif';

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
    return 'Stasiun $n';
  }

  @override
  String get sysFixOk => 'Terlokasi';

  @override
  String get sysLinkAudio => 'Audio';

  @override
  String get sysEmpty =>
      'Buka APRSlocus dan sambungkan untuk melihat status di sini';

  @override
  String get backupTitle => 'Cadangkan & pulihkan';

  @override
  String get backupSubtitle => 'Ekspor atau impor pengaturan dan data';

  @override
  String get backupEntryDesc => 'Kemas pengaturan dan data ke JSON';

  @override
  String get backupDesc =>
      'Cadangan berupa berkas JSON yang bisa dipulihkan setelah ganti perangkat atau pasang ulang. Impor menimpa per grup dan tidak bisa dibatalkan.';

  @override
  String get backupExport => 'Ekspor cadangan';

  @override
  String get backupExportDesc => 'Pilih isi, lalu simpan ke berkas atau salin';

  @override
  String get backupExportToFile => 'Simpan ke berkas';

  @override
  String get backupCopyJson => 'Salin ke papan klip';

  @override
  String get backupExportDone => 'Cadangan diekspor';

  @override
  String get backupExportFailed =>
      'Ekspor gagal — periksa izin penyimpanan atau ruang yang tersisa';

  @override
  String get backupCopyDone => 'Cadangan disalin';

  @override
  String backupSavedTo(String path) {
    return 'Disimpan ke: $path';
  }

  @override
  String get backupCatSettings => 'Pengaturan';

  @override
  String get backupCatSettingsDesc =>
      'Stasiun, beacon, peta, filter, sumber, server, riwayat lintasan';

  @override
  String get backupCatStations => 'Stasiun & kontak';

  @override
  String get backupCatStationsDesc => 'Favorit, kontak manual, dan catatannya';

  @override
  String get backupCatMessages => 'Pesan';

  @override
  String get backupCatMessagesDesc => 'Pesan langsung dan posisi baca';

  @override
  String get backupCatChats => 'Obrolan grup';

  @override
  String get backupCatChatsDesc => 'Grup, anggota, dan status baca';

  @override
  String get backupCatTranslate => 'Pengaturan terjemahan';

  @override
  String get backupCatTranslateDesc => 'Penyedia, kunci, dan preferensi bahasa';

  @override
  String get backupCatHonors => 'Pencapaian & kehormatan';

  @override
  String get backupCatHonorsDesc => 'Bukaan, penghitung, dan lencana bawaan';

  @override
  String backupItems(int n) {
    return '$n item';
  }

  @override
  String get backupSelectAll => 'Pilih semua';

  @override
  String get backupNoSelection => 'Pilih minimal satu grup';

  @override
  String get backupImport => 'Impor cadangan';

  @override
  String get backupImportDesc =>
      'Pilih berkas JSON cadangan yang pernah diekspor';

  @override
  String get backupPickFile => 'Pilih berkas cadangan';

  @override
  String get backupPaste => 'Tempel dari papan klip';

  @override
  String get backupPasteEmpty => 'Tidak ada teks di papan klip';

  @override
  String get backupPreview => 'Isi cadangan';

  @override
  String backupFromVersion(String v) {
    return 'Dari versi $v';
  }

  @override
  String backupExportedAt(String t) {
    return 'Diekspor $t';
  }

  @override
  String get backupImportSelected => 'Impor yang dipilih';

  @override
  String get backupImportConfirmTitle => 'Impor cadangan ini?';

  @override
  String get backupImportConfirm =>
      'Grup terpilih akan ditimpa dan tidak bisa dibatalkan. Sebaiknya ekspor dulu data saat ini.';

  @override
  String backupImported(int n) {
    return 'Mengimpor $n item';
  }

  @override
  String backupSkipped(int n) {
    return 'Melewati $n entri tak dikenal';
  }

  @override
  String get backupImportNothing =>
      'Cadangan tidak punya data untuk grup terpilih';

  @override
  String get backupRestartTitle => 'Impor selesai';

  @override
  String get backupRestartHint =>
      'Data tersimpan; mulai ulang aplikasi agar semuanya berlaku (pencapaian, terjemahan, koneksi server).';

  @override
  String get backupRestartNow => 'Keluar aplikasi';

  @override
  String get backupLater => 'Nanti';

  @override
  String get backupSecurityTip =>
      'Cadangan berisi callsign, passcode server, dan kunci API — simpan dengan aman.';

  @override
  String get backupWebHint =>
      'Di web, gunakan “salin / tempel dari papan klip”.';

  @override
  String get backupErrNotJson => 'Berkas bukan JSON yang valid';

  @override
  String get backupErrNotBackup => 'Ini bukan berkas cadangan APRSlocus';

  @override
  String get backupErrSchemaNewer =>
      'Cadangan berasal dari APRSlocus versi lebih baru — perbarui aplikasi dulu';

  @override
  String get backupErrEmpty => 'Cadangan tidak berisi apa pun untuk diimpor';

  @override
  String get backupErrTooLarge =>
      'Cadangan melebihi 32 MB dan tidak bisa dibaca';

  @override
  String get backupErrRead => 'Gagal membaca berkas cadangan';

  @override
  String get backupErrUnsupported =>
      'Memilih berkas tidak didukung di sini — tempel dari papan klip';

  @override
  String get themeTitle => 'Tema';

  @override
  String get themeEntryDesc => 'Sesuaikan warna, ikon, dan teks';

  @override
  String get themeSubtitle => 'Jadikan warna, ikon, dan teks umum milik Anda';

  @override
  String get themePresets => 'Preset & tema saya';

  @override
  String get themePresetTag => 'preset';

  @override
  String get themeActive => 'Sedang dipakai';

  @override
  String get themePresetDefault => 'Bawaan';

  @override
  String get themePresetOcean => 'Samudra';

  @override
  String get themePresetForest => 'Hutan';

  @override
  String get themePresetMidnight => 'Tengah malam';

  @override
  String get themePresetSunset => 'Senja';

  @override
  String get themePresetContrast => 'Kontras tinggi';

  @override
  String get themeBuiltinHint =>
      'Preset tidak bisa diubah — salin dulu ke tema Anda';

  @override
  String get themeColors => 'Warna';

  @override
  String get themeColorsDesc =>
      'Timpa warna satu per satu; sisanya tetap bawaan';

  @override
  String get themeRadius => 'Sudut kartu';

  @override
  String get themeRadiusDesc =>
      'Berlaku untuk kartu dan kolom isian (lencana kecil tidak)';

  @override
  String get themeIcons => 'Ikon';

  @override
  String get themeIconsDesc =>
      'Ganti ikon tab bawah dan pintu masuk pengaturan';

  @override
  String get themeTexts => 'Teks';

  @override
  String get themeTextsDesc =>
      'Timpa teks umum (tombol dan pesan galat sengaja dikecualikan)';

  @override
  String get themeNew => 'Tema baru';

  @override
  String get themeDuplicate => 'Salin ke tema saya';

  @override
  String get themeRename => 'Ganti nama';

  @override
  String get themeDelete => 'Hapus tema';

  @override
  String themeDeleteConfirm(String name) {
    return 'Hapus tema “$name”? Tidak bisa dibatalkan.';
  }

  @override
  String get themeReset => 'Setel ulang';

  @override
  String get themeResetAll => 'Setel ulang tema ini';

  @override
  String get themeSaved => 'Tema disimpan';

  @override
  String get themeNameHint => 'Nama tema';

  @override
  String get themePickColor => 'Pilih warna';

  @override
  String get themePickIcon => 'Pilih ikon';

  @override
  String get themePickIconSearch => 'Cari nama ikon';

  @override
  String get themeEditText => 'Ubah teks';

  @override
  String get themeTextHint => 'Kosongkan untuk menyetel ulang';

  @override
  String get themeIconImport => 'Impor gambar';

  @override
  String get themeIconImportHint => 'PNG/JPG/WebP/GIF/BMP/SVG, maks 2 MB';

  @override
  String themeIconImportDone(String name) {
    return 'Ikon diimpor: $name';
  }

  @override
  String get themeIconWebHint =>
      'Di web tidak bisa mengimpor gambar — gunakan pustaka ikon bawaan';

  @override
  String get themeIconErrFormat =>
      'Format gambar tidak didukung (PNG/JPG/WebP/GIF/BMP/SVG)';

  @override
  String get themeIconErrTooLarge => 'Gambar melebihi 2 MB — kompres dulu';

  @override
  String get themeIconErrFailed => 'Gagal mengimpor ikon';

  @override
  String get themeIconErrUnsupported =>
      'Platform ini tidak mendukung impor gambar';

  @override
  String get themeIo => 'Impor & ekspor';

  @override
  String get themeIoDesc =>
      'Tema berupa teks JSON — bisa dibagikan dan diedit manual';

  @override
  String get themeExport => 'Ekspor tema ini';

  @override
  String get themeExportAll => 'Ekspor semua tema';

  @override
  String get themeImport => 'Impor tema';

  @override
  String get themeImportPaste => 'Impor dari papan klip';

  @override
  String themeImportDone(int n) {
    return 'Mengimpor $n tema';
  }

  @override
  String get themeErrNotJson => 'Berkas bukan JSON yang valid';

  @override
  String get themeErrNotTheme => 'Ini bukan berkas tema APRSlocus';

  @override
  String get themeErrSchemaNewer =>
      'Tema berasal dari APRSlocus versi lebih baru — perbarui aplikasi dulu';

  @override
  String get themeErrEmpty => 'Berkas tidak berisi tema yang bisa dipakai';

  @override
  String get themeFixedPrimary =>
      'Tema aktif mengunci warna utama — ubah di halaman Tema';

  @override
  String get themeTokenPrimary => 'Utama';

  @override
  String get themeTokenSurface => 'Permukaan kartu';

  @override
  String get themeTokenBackground => 'Latar halaman';

  @override
  String get themeTokenBackgroundSoft => 'Latar sekunder';

  @override
  String get themeTokenTextPrimary => 'Teks utama';

  @override
  String get themeTokenTextSecondary => 'Teks sekunder';

  @override
  String get themeTokenTextMuted => 'Teks redup';

  @override
  String get themeTokenDivider => 'Pemisah';

  @override
  String get themeTokenSuccess => 'Berhasil / daring';

  @override
  String get themeTokenWarning => 'Peringatan';

  @override
  String get themeTokenDanger => 'Bahaya / luring';

  @override
  String get themeTokenInfo => 'Info / aksen';

  @override
  String get themeBg => 'Gambar latar';

  @override
  String get themeBgDesc =>
      'Pakai gambar sebagai latar; kartu otomatis jadi semi-transparan';

  @override
  String get themeBgPick => 'Pilih gambar';

  @override
  String get themeBgReplace => 'Ganti gambar';

  @override
  String get themeBgRemove => 'Hapus latar';

  @override
  String get themeBgOpacity => 'Opasitas';

  @override
  String get themeBgOpacityDesc =>
      'Sekaligus mengatur kerudung: makin tinggi makin terlihat gambarnya, makin berisiko teks tak terbaca';

  @override
  String get themeBgBlur => 'Buram';

  @override
  String get themeBgBlurDesc =>
      'Pemburaman menghapus detail foto agar teks di atasnya tetap terbaca';

  @override
  String get themeBgFit => 'Mode isian';

  @override
  String get themeBgFitCover => 'Penuh';

  @override
  String get themeBgFitContain => 'Muat';

  @override
  String get themeBgFitStretch => 'Regangkan';

  @override
  String get themeBgFitTile => 'Ubin';

  @override
  String get themeBgNone => 'Belum diatur';

  @override
  String get themeBgErrTooLarge =>
      'Latar melebihi 8 MB — kompres dulu (ikon dibatasi 2 MB)';

  @override
  String get themeBgLocalOnly =>
      'Gambar tetap di perangkat ini: berkas tema hanya mencatat referensi, bukan gambarnya, jadi penerima akan melihat tema tanpa latar.';

  @override
  String get themeBgDisabledHint =>
      'Tema ini tanpa gambar latar; latarnya warna solid';

  @override
  String get themeExportWithImages => 'Sertakan gambar saat ekspor';

  @override
  String themeExportWithImagesHint(String size) {
    return 'Ekspor akan menyertakan gambar (sekitar $size), jadi penerima melihat latar dan ikon yang sama. Berkasnya jadi tidak lagi bisa diedit manual.';
  }

  @override
  String get themeExportNoImages =>
      'Tema ini tidak memakai gambar; ekspornya hanya berisi warna dan teks';

  @override
  String get themeExportClipboardTooBig =>
      'Gambarnya terlalu besar untuk papan klip — gunakan “Ekspor semua tema” untuk menyimpan berkas';

  @override
  String themeImportImagesSkipped(int n) {
    return '$n gambar tidak diimpor (terlalu besar atau tidak didukung)';
  }

  @override
  String get backupThemeImagesHint =>
      'Cadangan akan menyertakan gambar yang dipakai tema. Tanpanya, tema yang dipulihkan kembali ke ikon bawaan.';

  @override
  String get backupThemeImagesOff =>
      'Tanpa gambar: cadangan lebih kecil, tetapi tema yang dipulihkan kehilangan latar dan ikon kustom';

  @override
  String get themeSurface => 'Permukaan kartu';

  @override
  String get themeSurfaceDesc => 'Saat ada latar, seberapa transparan kartu';

  @override
  String get themeSurfaceAlpha => 'Opasitas (makin rendah makin tembus)';

  @override
  String get themeSurfaceAlphaDesc =>
      'Sekitar 0.85 menutup sekaligus memperlihatkan latar; di bawah 0.6 teks mulai kabur';

  @override
  String get themeSurfaceNoBg =>
      'Belum ada gambar latar, jadi belum terlihat efeknya';

  @override
  String get themeLayout => 'Kerapatan & font';

  @override
  String get themeLayoutDesc =>
      'Hanya memengaruhi padding kartu dan kolom isian';

  @override
  String get themeDensity => 'Kerapatan';

  @override
  String get themeDensityCompact => 'Padat';

  @override
  String get themeDensityNormal => 'Normal';

  @override
  String get themeDensityComfortable => 'Longgar';

  @override
  String get themeDensityHint =>
      'Ini mengubah padding kartu; jika ada yang tak berubah, jaraknya ditetapkan terpisah';

  @override
  String get themeFont => 'Font';

  @override
  String get themeFontDefault => 'Bawaan sistem';

  @override
  String get themeFontSystem => 'Font antarmuka sistem';

  @override
  String get themeFontMono => 'Monospace';

  @override
  String get themeFontHint =>
      'Hanya memakai font sistem; jika tidak ada, otomatis dialihkan';

  @override
  String get themeTabs => 'Warna aksen';

  @override
  String get themeTabsDesc => 'Gradien kartu masuk dan warna aksen per tab';

  @override
  String get themeUniformAccent => 'Samakan warna kartu masuk';

  @override
  String get themeAccentFrom => 'Awal gradien';

  @override
  String get themeAccentTo => 'Akhir gradien';

  @override
  String get themeOverridden => 'Kustom';

  @override
  String get themeFollowsPrimary => 'Ikut warna utama';

  @override
  String get themeBgAlign => 'Perataan';

  @override
  String get themeAlignCenter => 'Tengah';

  @override
  String get themeAlignTop => 'Atas';

  @override
  String get themeAlignBottom => 'Bawah';

  @override
  String get themeAlignLeft => 'Kiri';

  @override
  String get themeAlignRight => 'Kanan';

  @override
  String get themeAlignTopLeft => 'Kiri atas';

  @override
  String get themeAlignTopRight => 'Kanan atas';

  @override
  String get themeAlignBottomLeft => 'Kiri bawah';

  @override
  String get themeAlignBottomRight => 'Kanan bawah';

  @override
  String get themeBgScale => 'Skala';

  @override
  String get themeBgScaleDesc =>
      '1.0 = ukuran asli; perbesar untuk menampilkan sebagian';

  @override
  String get themeAuthor => 'Penulis';

  @override
  String get themeDescription => 'Deskripsi';

  @override
  String get themeSkinInfo => 'Info skin';

  @override
  String get themeSkinInfoDesc => 'Keduanya ikut saat skin dibagikan';

  @override
  String get themeAuthorHint => 'Callsign atau nama panggilan Anda';

  @override
  String get themeDescHint => 'Satu baris tentang skin ini';

  @override
  String get themePreviewSwatches => 'Contoh warna';

  @override
  String get themePresetGraphite => 'Grafit';

  @override
  String get themePresetSakura => 'Sakura';

  @override
  String get themePresetTerminal => 'Terminal';

  @override
  String get themePresetAmber => 'Amber';

  @override
  String get sysRecentLabel => 'Terakhir diterima';

  @override
  String get audioWavImportAction => 'Pilih berkas WAV';

  @override
  String get audioWavExportToDownloads => 'Ekspor ke Unduhan';

  @override
  String audioWavSavedTo(String path) {
    return 'Disimpan ke $path';
  }

  @override
  String get audioWavCopyPath => 'Salin jalur';

  @override
  String get audioWavPathCopied => 'Jalur disalin';

  @override
  String get audioWavCanceled => 'Dibatalkan';

  @override
  String get audioWavVerifyFailed =>
      'Pemeriksaan gagal: audio yang dibuat tidak dapat didekode';

  @override
  String get audioWavMobileHint =>
      'Android tidak bisa menulis jalur bebas: berkas disimpan di Unduhan/APRSlocusAudio — salin ke PC untuk Direwolf atau radio';

  @override
  String get audioWavPickHint => 'Di desktop, isi jalur WAV di bawah';

  @override
  String get audioTxLevel => 'Level TX';

  @override
  String get audioTxLevelTip =>
      'Sebelum mengirim, volume media dinaikkan maksimum dan mikrofon dijeda; puncak terlalu rendah atau terpotong membuat lawan tidak bisa mendekode';

  @override
  String audioTxPeak(int p, String sec, int flags) {
    return 'Puncak $p% · ${sec}s · preamble $flags flag';
  }

  @override
  String get audioTxLevelClip =>
      'Terpotong: turunkan amplitudo di bawah 0.8 (menimbulkan harmonisa)';

  @override
  String get audioTxLevelLow =>
      'Level rendah: lawan mungkin tidak bisa mendekode — naikkan amplitudo dan volume';

  @override
  String get audioWiringHint =>
      'Gunakan kabel audio ke radio (keluaran headphone → konektor data/mikrofon). Speaker ponsel meredam 2200 Hz dengan buruk, jadi kopling akustik hampir tidak pernah bisa didekode. Jika lawan adalah Direwolf, uji dulu dengan WAV hasil ekspor: kalau itu bisa, masalahnya di jalur audio, bukan protokol';

  @override
  String packetLimitRf(int bytes, int max) {
    return 'Paket $bytes B · batas bingkai RF $max B';
  }

  @override
  String packetLimitIs(int bytes) {
    return 'Paket $bytes B · batas baris APRS-IS 512 B';
  }

  @override
  String get packetTcpipWarning =>
      'Mengandung TCPIP*: akan dihapus di RF (jalur itu milik APRS-IS)';

  @override
  String packetSent(String line) {
    return 'Diteruskan ke tautan: $line';
  }

  @override
  String packetSendFailed(String err) {
    return 'Tidak terkirim: $err';
  }

  @override
  String get tncSerialBaud => 'Kecepatan baud serial (bd)';

  @override
  String get tncSerialBaudTip =>
      'Kabel serial USB dan port data radio harus sama kecepatannya, kalau tidak satu byte pun tidak akan lewat. Nilai umum: 9600 / 19200 / 38400 / 57600 / 115200. Bluetooth SPP tidak punya konsep baud, jadi ini diabaikan untuk perangkat Bluetooth.';

  @override
  String get tncSerialBaudHint =>
      'Kecepatan baru berlaku setelah menghubungkan ulang (mengirim parameter akan menyambung ulang sekali secara otomatis)';

  @override
  String get tncSerialBaudBluetooth =>
      'Perangkat yang tertaut adalah Bluetooth: Bluetooth SPP tidak punya konsep baud, jadi pengaturan ini tidak berpengaruh';

  @override
  String get uiMaterial => 'Material antarmuka';

  @override
  String get uiMaterialDesc =>
      'Membuat kartu, bilah, dan dialog tembus pandang, dengan buram nyata di belakangnya';

  @override
  String get uiMaterialOff => 'Mati (padat)';

  @override
  String get uiMaterialOffDesc => 'Permukaan padat, sama seperti sebelumnya';

  @override
  String get uiMaterialGlass => 'Kaca buram';

  @override
  String get uiMaterialGlassDesc =>
      'Lebih tembus pandang dengan buram lebih kuat, seperti Acrylic Windows 11';

  @override
  String get uiMaterialMica => 'Mica';

  @override
  String get uiMaterialMicaDesc =>
      'Lebih padat dengan buram ringan dan sedikit warna aksen, seperti Mica Windows 11';

  @override
  String get uiMaterialHint =>
      'Material hanya memengaruhi permukaan aplikasi (kartu, bilah, dialog, lapisan peta); bukan transparansi jendela. Buram memakai GPU, jadi di perangkat lama mungkin terasa kurang lancar dibanding Mati.';

  @override
  String get uiMaterialBgHint =>
      'Tema ini memakai gambar latar, jadi material tidak menambah latar sendiri dan hanya membuat bilah serta lapisan menjadi buram.';

  @override
  String get uiMaterialPreview => 'Pratinjau';

  @override
  String get uiLayout => 'Tata letak antarmuka';

  @override
  String get uiLayoutDesc =>
      '2.0 memakai peta sebagai dasar seluruh antarmuka dan menaruh halaman lain di kartu yang bisa digeser di bawah';

  @override
  String get uiLayoutClassic => 'Tata letak klasik (1.0)';

  @override
  String get uiLayoutClassicDesc =>
      'Bilah samping di layar lebar, navigasi bawah di layar sempit, sama seperti sebelumnya';

  @override
  String get uiLayoutSheet => 'Peta sebagai dasar (2.0)';

  @override
  String get uiLayoutSheetDesc =>
      'Peta selalu layar penuh; stasiun / pesan / paket / pengaturan ada di kartu yang bisa digeser di bawah — geser ke atas atau ketuk pegangannya untuk membuka';

  @override
  String get uiLayoutHint =>
      'Langsung berlaku; kedua tata letak menyimpan pengaturannya sendiri. Tombol di peta otomatis naik saat kartu dilipat';

  @override
  String get linkNotConnected => 'Tidak terhubung';

  @override
  String get linkTapForSettings => 'Ketuk untuk membuka pengaturan server';

  @override
  String get uiMaterialGlassFull => 'Kaca buram penuh';

  @override
  String get uiMaterialGlassFullDesc =>
      'Paling tembus pandang dan paling buram, **termasuk widget kecil** (tombol peta, legenda, petunjuk) — tampilan paling tebal, dan paling memberatkan GPU';

  @override
  String get posAccuracy => 'Akurasi posisi';

  @override
  String get locationStill => 'Diam';

  @override
  String get dataSourceAudioShort => 'Audio';

  @override
  String get historyTracks => 'Riwayat lintasan';

  @override
  String get historyTracksDesc =>
      'Mencatat kecepatan dan jarak Anda per hari, disimpan di perangkat ini';

  @override
  String get historyEmpty =>
      'Belum ada riwayat lintasan. Akan terekam otomatis setelah penentuan posisi dan bergerak.';

  @override
  String get historyTotalDistance => 'Total jarak';

  @override
  String get historyMaxSpeed => 'Kecepatan maks.';

  @override
  String get historyMovingTime => 'Waktu bergerak';

  @override
  String get historyPoints => 'Titik';

  @override
  String get historyClearDay => 'Hapus hari ini';

  @override
  String get historyCleared => 'Hari dihapus';

  @override
  String get historyClearAll => 'Hapus semua riwayat';

  @override
  String get historyClearAllConfirm =>
      'Hapus semua riwayat lintasan? Tindakan ini tidak dapat dibatalkan.';

  @override
  String get historyClearedAll => 'Semua riwayat dihapus';

  @override
  String get sensorAssist => 'Penentuan posisi dengan sensor';

  @override
  String get sensorAssistDesc =>
      'Menggunakan akselerometer untuk mengetahui apakah benar-benar bergerak dan kompas untuk memperbaiki arah saat kecepatan rendah, agar titik lintasan lebih akurat (hanya Android).';

  @override
  String get historyTapDay =>
      'Ketuk satu hari untuk melihat peta dan putar ulang';

  @override
  String get historyPlay => 'Putar';

  @override
  String get historyPause => 'Jeda';

  @override
  String get historyReplay => 'Putar ulang';

  @override
  String get historyFollow => 'Ikuti';

  @override
  String get locationCoarse => 'Lokasi jaringan (kasar)';

  @override
  String get locModeNetHint =>
      'Lokasi seluler/Wi-Fi bisa meleset ratusan meter. Agar penanda tidak meloncat, hanya dipakai setelah GPS putus 5 menit; tidak pernah dicatat ke lintasan atau riwayat, dan tidak memicu laporan otomatis.';

  @override
  String get tierMinDist => 'Jarak (m)';

  @override
  String get tierMinDistHint =>
      'Juga lapor setelah berpindah sejauh ini sejak laporan terakhir; 0 = nonaktif (hanya interval)';

  @override
  String orMoveM(String dist) {
    return 'atau $dist m';
  }

  @override
  String get tierMinTurn => 'Belokan (derajat)';

  @override
  String get tierMinTurnHint =>
      'Lapor setelah berbelok sejauh ini (10–180); 0 = nonaktif. Hanya saat bergerak (saat berhenti, arah hanya derau)';

  @override
  String orTurnDeg(String deg) {
    return 'atau $deg°';
  }

  @override
  String get inputTapHint => 'Ketuk untuk mengetik';

  @override
  String get callCommentEmpty => 'Belum diisi · ketuk untuk mengetik';

  @override
  String get noticeTitle => 'Pengumuman';

  @override
  String get noticeEmpty => 'Belum ada pengumuman';

  @override
  String get noticeLoading => 'Memuat…';

  @override
  String get noticeReadMore => 'Baca selengkapnya';

  @override
  String noticeCached(String ago) {
    return 'Cache · $ago';
  }

  @override
  String noticeOfflineCache(String time) {
    return 'Salinan offline · $time (diperbarui otomatis saat online)';
  }

  @override
  String get timeJustNow => 'baru saja';

  @override
  String get refresh => 'Segarkan';

  @override
  String get noticeEntryDesc => 'Lihat pengumuman terbaru dari situs web';

  @override
  String get ossLicenseSection => 'Sumber terbuka & lisensi';

  @override
  String get creditsSection => 'Kredit';

  @override
  String get guideTitle => 'Panduan fitur';

  @override
  String get guideGotIt => 'Mengerti';

  @override
  String get guideShowAgain => 'Tampilkan panduan ini lagi';

  @override
  String get guideHomeTitle => 'Beranda · peta & stasiun';

  @override
  String get guideHomeBody =>
      'Ketuk stasiun untuk jejak dan detailnya; tombol bawah mengirim posisi Anda (sambungkan dulu).';

  @override
  String get guideImmersiveTitle => 'Peta imersif';

  @override
  String get guideImmersiveBody =>
      'Peta layar penuh: cubit untuk zoom, seret untuk menggeser, “ikuti saya” di kiri bawah, kembali di kiri atas.';

  @override
  String get guideMessagesTitle => 'Pesan';

  @override
  String get guideMessagesBody =>
      'Ketik callsign untuk mulai mengobrol; menu kanan atas membuat grup dan mengirim siaran. Tidak ada balasan? Periksa koneksi Anda.';

  @override
  String get guideDeviceTitle => 'Perangkat & sumber data';

  @override
  String get guideDeviceBody =>
      'Pilih sumber data (APRS-IS / TNC / kartu suara) dan tautan untuk memancar. Pasangkan TNC Bluetooth di sub-halaman perangkat.';

  @override
  String get guideSettingsTitle => 'Pengaturan';

  @override
  String get guideSettingsBody =>
      'Delapan kategori: radio, beacon, koneksi, tampilan, perangkat, data, lanjutan, pembaruan. Perubahan langsung berlaku.';

  @override
  String get guideOfflineMapTitle => 'Peta offline';

  @override
  String get guideOfflineMapBody =>
      'Pilih area lalu unduh ubinnya agar peta tetap bisa dilihat tanpa jaringan. Bisa dijeda dan dilanjutkan.';

  @override
  String get guideLogTitle => 'Log sistem';

  @override
  String get guideLogBody =>
      'Semua paket dan peristiwa tautan dicatat di sini — tempat pertama memeriksa saat ada masalah. Salin seluruh log dari kanan atas.';

  @override
  String get guideBackupTitle => 'Cadangan & pemulihan';

  @override
  String get guideBackupBody =>
      'Ekspor berkas pengaturan dan pulihkan sekali ketuk di perangkat baru. Ubin peta dan cache terjemahan tidak disertakan.';

  @override
  String get guideExportAdifTitle => 'Ekspor ADIF';

  @override
  String get guideExportAdifBody =>
      'Simpan stasiun yang Anda terima ke berkas ADIF untuk perangkat lunak log, dengan rentang waktu dan mode opsional.';

  @override
  String get guidePacketsTitle => 'Paket';

  @override
  String get guidePacketsBody =>
      'Frame mentah yang diterima dan dikirim, berguna untuk memeriksa hasil parsing. Ketuk baris untuk teks lengkapnya.';

  @override
  String get guideResetRow => 'Tampilkan semua panduan fitur lagi';

  @override
  String get guideResetTitle => 'Tampilkan semua panduan fitur lagi?';

  @override
  String get guideResetConfirm =>
      'Ini menghapus catatan “sudah dilihat” sehingga kartu petunjuk muncul lagi di tiap halaman.';

  @override
  String get guideResetButton => 'Tampilkan lagi';

  @override
  String get guideResetDone => 'Panduan fitur direset';

  @override
  String get guideStationsTitle => 'Daftar stasiun';

  @override
  String get guideStationsBody =>
      'Semua stasiun yang Anda terima ada di sini — cari, urutkan, dan filter berdasarkan jarak. Daftar dan peta berbagi satu filter.';

  @override
  String get guideTrackHistoryTitle => 'Putar ulang jejak';

  @override
  String get guideTrackHistoryBody =>
      'Putar ulang rute stasiun pada tanggal tertentu; geser garis waktu untuk menelusurinya.';

  @override
  String get guideThemeTitle => 'Tema & antarmuka';

  @override
  String get guideThemeBody =>
      'Ubah warna, gambar latar, material, dan skala antarmuka — langsung berlaku untuk dibandingkan.';

  @override
  String get guideTranslateTitle => 'Terjemahan';

  @override
  String get guideTranslateBody =>
      'Atur bahasa tujuan dan API untuk menerjemahkan obrolan. Tanpa API tidak ada terjemahan; halaman ini menjelaskan caranya.';

  @override
  String get guideAudioTitle => 'TNC kartu suara';

  @override
  String get guideAudioBody =>
      'Kirim dan terima frame AFSK lewat keluaran audio: pilih perangkat, atur volume dan gain, lalu pakai nada uji sebelum menyambung.';

  @override
  String get guideTncDeviceTitle => 'TNC Bluetooth';

  @override
  String get guideTncDeviceBody =>
      'Pindai dan pasangkan TNC Bluetooth, lalu pilih sebagai sumber data di halaman tautan.';

  @override
  String get guidePkwdwplTitle => 'Antarmuka Waypoint';

  @override
  String get guidePkwdwplBody =>
      'Baca kalimat waypoint dari radio lewat port serial (\$PKWDWPL / \$GPWPL): pilih port dan baud rate; stasiun lain akan muncul di peta.';

  @override
  String get guideMoreInSettings =>
      'Anda bisa membukanya lagi di Pengaturan → Tampilkan semua panduan fitur lagi';

  @override
  String get beaconCoarseFix => 'Lokasi jaringan · beacon otomatis dijeda';

  @override
  String get beaconCoarseHint =>
      'Posisi saat ini berasal dari jaringan (kasar, bisa meleset ratusan meter) — laporan otomatis dijeda dan lanjut setelah GPS kembali. Anda masih bisa memancarkan beacon secara manual.';

  @override
  String get locationGarmin => 'Garmin LiveTrack';

  @override
  String get hrCardTitle => 'Detak jantung';

  @override
  String get hrCardSubtitle =>
      'Chest strap Bluetooth (layanan HR standar), opsional ikut beacon';

  @override
  String get hrIncludeInBeacon => 'Kirim detak jantung di beacon';

  @override
  String get hrIncludeHint =>
      'Menambahkan HR=nn ke komentar posisi (konvensi APRS; peta pihak ketiga menampilkannya sebagai komentar). Tanpa bacaan, kami tidak mengirim HR=0.';

  @override
  String hrConnected(Object name) {
    return 'Tersambung ke $name';
  }

  @override
  String get hrWaitReading => 'Menunggu bacaan (pasang strap rapat)';

  @override
  String get hrSearch => 'Cari perangkat detak jantung';

  @override
  String get hrScanning => 'Memindai…';

  @override
  String get hrStopScan => 'Hentikan pemindaian';

  @override
  String get hrNoDevice =>
      'Tidak ada perangkat ditemukan. Pastikan strap memancarkan dan dekat dengan ponsel.';

  @override
  String get hrConnect => 'Sambungkan';

  @override
  String get hrDisconnect => 'Putuskan';

  @override
  String get hrForget => 'Lupakan perangkat';

  @override
  String get hrNotSupported =>
      'Detak jantung Bluetooth tidak tersedia di platform ini (tersedia di Android / iOS)';

  @override
  String get hrConflictWithTnc =>
      'Perangkat itu dipakai tautan Bluetooth TNC / Waypoint; tidak bisa jadi strap juga';

  @override
  String get hrStrapHint =>
      'Strap apa pun yang memancarkan layanan HR standar (0x180D) bisa dipakai. TNC memakai Bluetooth klasik dan detak jantung memakai BLE, jadi tidak saling mengganggu.';

  @override
  String get garminCardTitle => 'Garmin LiveTrack';

  @override
  String get garminCardSubtitle =>
      'Tarik aktivitas jam Garmin dan pancarkan sebagai beacon';

  @override
  String get garminUrlLabel => 'Tautan berbagi';

  @override
  String get garminPaste => 'Tempel dari papan klip';

  @override
  String get garminStart => 'Mulai lacak';

  @override
  String get garminStop => 'Hentikan lacak';

  @override
  String get garminRunning => 'Melacak';

  @override
  String garminStats(Object n, Object t) {
    return '$n titik diteruskan · terakhir $t';
  }

  @override
  String get garminBadUrl =>
      'Tautan tidak valid. Tempel URL lengkap (dengan /session/…/token/…)';

  @override
  String get garminNoPoints =>
      'Belum ada titik — aktivitas mungkin baru mulai atau tautan sudah kedaluwarsa.';

  @override
  String garminError(Object error) {
    return 'Gagal mengambil: $error';
  }

  @override
  String get garminHowTo =>
      'Cara mendapatkan tautan: di aplikasi Garmin Connect buka aktivitas → Bagikan → pilih \"APRSlocus\" (terdaftar sebagai tujuan berbagi sistem), tautan masuk ke sini.';

  @override
  String get garminSharedToast => 'Tautan Garmin diterima';

  @override
  String get garminOpen => 'Buka setelan';

  @override
  String get garminWebUnsupported =>
      'Tidak tersedia di versi web (CORS peramban); gunakan versi Android atau Windows';

  @override
  String get hrForTncNote =>
      'Detak jantung memakai BLE dan TNC Bluetooth klasik, jadi keduanya bisa tersambung';

  @override
  String get garminUrlHint => 'livetrack.garmin.com/session/…/token/…';

  @override
  String get beaconGarminSource => 'Memancarkan dari Garmin LiveTrack';

  @override
  String beaconGarminNext(String s, String hr) {
    return 'Garmin · $s · ❤$hr';
  }

  @override
  String get posSourceLabel => 'Sumber posisi';

  @override
  String get hrSourceLabel => 'Sumber detak jantung';

  @override
  String get ownSourcePhoneGps => 'GPS ponsel';

  @override
  String positionBeaconDetail(String grid, String detail) {
    return 'Beacon posisi · Grid $grid · $detail';
  }

  @override
  String beaconAttachedHr(String hr) {
    return 'HR $hr';
  }

  @override
  String get beaconAttachedNone => 'tanpa detak jantung';

  @override
  String get posSourceIdle => 'Tidak melacak (lokasi nonaktif)';

  @override
  String get ownSourceGarminLive => 'Melacak (GPS ponsel menyingkir)';

  @override
  String get ownSourceGarminStale =>
      'Tautan ada, tapi Garmin belum punya titik baru';

  @override
  String get ownSourceHrIdle => 'Belum tersambung (ketuk untuk menyambung)';

  @override
  String hrLineHr(String hr) {
    return 'HR $hr';
  }

  @override
  String get garminShareNoLink =>
      'Tidak ada tautan Garmin LiveTrack di konten yang dibagikan';

  @override
  String get hrFromGarmin => 'Detak jantung dari Garmin LiveTrack (jam)';

  @override
  String get sourceMovedHint =>
      'Tautan radio (TNC, radio WLAN, audio) diaktifkan di Setelan → Perangkat';

  @override
  String get posSourcePrecedence =>
      'Prioritas bila beberapa tersedia: simulasi/manual › modul GPS eksternal › Garmin (selama jam punya data langsung) › GPS ponsel';

  @override
  String posSourceUsing(String src) {
    return 'Sedang dipakai: $src';
  }

  @override
  String get posSrcSim => 'simulasi/manual';

  @override
  String get posSrcGarmin => 'Garmin LiveTrack';

  @override
  String get posSrcPhone => 'GPS ponsel';

  @override
  String get posSrcNone => 'belum ada posisi';

  @override
  String get garminNotStarted => 'Tidak melacak';

  @override
  String get garminAutoFilled => 'Tautan terisi otomatis';

  @override
  String get garminLinkOk => 'Tautan valid';

  @override
  String get beaconForceCoarse => 'Tetap pancarkan posisi jaringan (kasar)';

  @override
  String get beaconForceCoarseHint =>
      'Mati secara bawaan: posisi jaringan (sel / Wi-Fi) sering meleset ratusan meter, jadi memancarkannya berarti mengumumkan koordinat yang salah ke semua orang. Nyalakan hanya bila perangkat tidak punya GPS (tablet, hanya jaringan). Peta dan jejak tetap menyaring titik kasar seperti biasa, jadi tidak ikut kacau. \"Pancarkan sekarang\" manual tidak terpengaruh.';

  @override
  String beaconCoarseForced(String s) {
    return 'Posisi jaringan (kasar) · $s';
  }

  @override
  String get beaconCoarseForcedNote => 'Memancarkan posisi jaringan (kasar)';

  @override
  String get advancedMenu => 'Lanjutan';

  @override
  String get aprsStatus => 'Paket status mandiri';

  @override
  String get aprsStatusHint =>
      'Ini mengirim paket status mandiri (diawali `>`, tanpa koordinat, dan tidak memindahkan posisi Anda di aprs.fi) - jenis paket APRS yang berbeda dari komentar di atas. Bila kosong, frame online APRSlocus bawaan yang dikirim.';

  @override
  String get beaconAltLabel => 'Ketinggian (m, kosong = ikut posisi)';

  @override
  String get beaconAltNone =>
      'Ikut terkirim dengan posisi · belum ada ketinggian';

  @override
  String get beaconAltTip =>
      'Bila diisi, ketinggian manual ini yang dipakai (lebih andal: pada perangkat tanpa barometer, di dalam ruangan, atau saat hanya posisi jaringan, ketinggian GPS sering tak terpakai). Bila kosong, ketinggian dari posisi yang dipakai. Dikodekan sebagai enam digit kaki pada ekstensi /A=. Ini ketinggian stasiun, berbeda dari tinggi antena PHG.';

  @override
  String get beaconAltWillSend => 'Akan dikirim:';

  @override
  String get beaconAntHeightLabel => 'Tinggi antena (kaki)';

  @override
  String get beaconGainLabel => 'Gain (dB)';

  @override
  String beaconPhgPreview(String phg) {
    return 'Paket akan memuat: $phg';
  }

  @override
  String get beaconPhgTip =>
      'Daya, tinggi antena, dan gain berbagi satu ekstensi PHG: mengisi salah satunya akan mengodekan dan mengirim ketiganya (standar menetapkannya sebagai satu bidang tetap 7 byte). Daya memakai tingkat terbesar yang tidak melebihi nilai sebenarnya: 25 W dilaporkan 25, begitu juga 30 W, karena melaporkan berlebih membesarkan lingkaran jangkauan Anda. Tinggi antena diukur di atas permukaan tanah rata-rata - berbeda dari ketinggian /A= yang dikirim otomatis di atas.';

  @override
  String get beaconPhgOverrideHint =>
      'Jika PHG diatur, kecepatan dan arah (azimut) pada paket posisi digantikan oleh PHG dan tidak ditampilkan.';

  @override
  String get phgTitle => 'Antena PHG';

  @override
  String get phgPower => 'Daya';

  @override
  String get phgHeight => 'Tinggi';

  @override
  String get phgGain => 'Penguatan';

  @override
  String get phgDirection => 'Arah';

  @override
  String get phgOmni => 'Omni';

  @override
  String get beaconPowerLabel => 'Daya (W)';

  @override
  String get txButton => 'Kirim';

  @override
  String get txPartPosition => 'paket posisi';

  @override
  String get txPartStatus => 'paket status';

  @override
  String txSent(String parts) {
    return 'Terkirim: $parts';
  }

  @override
  String txNoFixKeptStatus(String parts) {
    return 'Terkirim: $parts (belum ada posisi - paket posisi dengan PHG tidak dikirim)';
  }

  @override
  String connStatusSent(String call) {
    return 'Terhubung · paket status terkirim ($call)';
  }

  @override
  String connTncStatusSent(String arg) {
    return 'TNC terhubung · paket status terkirim ($arg)';
  }

  @override
  String connAudioStatusSent(String call) {
    return 'Terkirim via audio · paket status terkirim ($call)';
  }

  @override
  String get codeContribution => 'Kontribusi kode';

  @override
  String get historyCharts => 'Grafik';

  @override
  String get historyChartsShow => 'Tampilkan grafik';

  @override
  String get historyChartsHide => 'Sembunyikan grafik';

  @override
  String get historyChartHr => 'Detak jantung';

  @override
  String get historyChartSpeed => 'Kecepatan';

  @override
  String get historyChartDist => 'Jarak';

  @override
  String get audioOutDevice => 'Perangkat pemutaran';

  @override
  String get audioInDevice => 'Perangkat perekaman';

  @override
  String get audioDeviceDefault => 'Bawaan sistem';

  @override
  String get audioDeviceHint =>
      'Tersimpan. Sambungkan ulang tautan audio untuk menerapkannya.';

  @override
  String get tncTxSerial => 'Port serial TX';

  @override
  String get tncTxSerialDefault => 'Sama dengan RX';

  @override
  String get tncTxSerialHint =>
      'Tersimpan. Secara bawaan TX memakai port RX; port terpisah menghindari dua handle berebut satu port COM di Windows.';

  @override
  String get beaconBarStyle => 'Bilah status beacon';

  @override
  String get beaconBarClassic => 'Klasik';

  @override
  String get beaconBarDetailedOption => 'Detail';

  @override
  String get beaconBarStyleTip =>
      'Klasik: satu baris (status + kirim sekarang). Detail: satu baris tambahan berisi tingkat aktif, sisa detik, sisa meter pemicu jarak, dan sisa derajat pemicu belokan — diperbarui tiap detik.';

  @override
  String get beaconBarTierNetwork => 'Posisi jaringan · interval tetap';

  @override
  String get beaconBarTierSmart => 'Tingkat pintar';

  @override
  String beaconBarTierSmartFrom(String speed) {
    return 'Tingkat pintar · ≥$speed km/h';
  }

  @override
  String get beaconBarTierFixed => 'Interval tetap';

  @override
  String beaconBarTimeLeft(String time) {
    return 'Waktu $time';
  }

  @override
  String beaconBarDistLeft(String dist) {
    return 'Jarak $dist';
  }

  @override
  String beaconBarTurnLeft(String cur, String need) {
    return 'Belokan $cur° / $need°';
  }

  @override
  String beaconBarTurnLowSpeed(String speed) {
    return 'Belokan ditahan · perlu ≥$speed km/h';
  }

  @override
  String beaconBarTurnWait(String time) {
    return 'Belokan ditahan · siap dalam $time';
  }

  @override
  String get netSymbol => 'Ikon stasiun untuk posisi jaringan';

  @override
  String get netSymbolHint =>
      'Posisi jaringan bisa meleset ratusan meter hingga kilometer; ikon berbeda membuat jelas bahwa posisi berasal dari jaringan. Bawaannya mengikuti simbol Anda.';

  @override
  String get netSymbolFollow => 'Ikuti simbol saya';

  @override
  String get extGpsStandby => 'Istirahatkan GPS ponsel saat ada GPS eksternal';

  @override
  String get extGpsStandbyTip =>
      'Saat GPS eksternal (Garmin LiveTrack) mengirim data, lokasi ponsel dihentikan untuk menghemat daya; bila data berhenti, GPS ponsel otomatis mengambil alih dan bilah status serta log menjelaskannya. Mematikannya tidak membuat posisi salah — sumber eksternal memang sudah diprioritaskan.';

  @override
  String get sponsorEntry => 'Sponsor & terima kasih';

  @override
  String get sponsorEntryDesc =>
      'Daftar dan cara mendukung (server dan lalu lintas peta bergantung padanya)';

  @override
  String get connectingGitHub => 'Menghubungkan ke GitHub';

  @override
  String get expandNotes => 'Tampilkan semua';

  @override
  String get collapseNotes => 'Ringkas';

  @override
  String get hrAlarmCard => 'Alarm detak jantung';

  @override
  String get hrAlarmCardSub =>
      'Beri peringatan saat bacaan di luar rentang; telepon atau minta bantuan stasiun terdekat dengan satu ketuk';

  @override
  String get hrAlarmEnabled => 'Aktifkan alarm';

  @override
  String get hrAlarmEnabledTip =>
      'Hanya memberi peringatan, tidak bertindak untuk Anda: menelepon dan meminta bantuan tetap perlu Anda tekan sendiri (alarm palsu jauh lebih mahal daripada yang terlewat). Hanya bacaan terkini yang dinilai; bacaan lama tidak memicu alarm.';

  @override
  String get hrAlarmHighLabel => 'Batas atas (bpm)';

  @override
  String get hrAlarmHighTip =>
      'Memicu pada atau di atas nilai ini (80–240). Ini \"jelas tidak normal\", bukan zona latihan — jangan set di bawah 150 untuk olahraga biasa.';

  @override
  String get hrAlarmLowLabel => 'Batas bawah (bpm)';

  @override
  String get hrAlarmLowTip =>
      'Memicu pada atau di bawah nilai ini (20–100). Jika detak istirahat Anda memang rendah, konsultasikan ke dokter sebelum mengubahnya.';

  @override
  String get hrAlarmTelLabel => 'Nomor darurat';

  @override
  String get hrAlarmTelTip =>
      'Nomor yang dihubungi dari alarm; bawaan 120. Ganti ke 112 atau nomor rekan sesuai kebutuhan.';

  @override
  String get hrAlarmTitle => 'Detak jantung tidak normal';

  @override
  String hrAlarmBody(String bpm, String low, String high) {
    return 'Detak jantung $bpm bpm di luar rentang $low–$high Anda.\n\nJika merasa tidak enak badan, segera hubungi layanan darurat. Anda juga dapat mengirim pesan bantuan ke stasiun dalam 100 km.';
  }

  @override
  String get hrAlarmDismiss => 'Saya tidak apa-apa';

  @override
  String get hrAlarmCall => 'Hubungi darurat';

  @override
  String get hrAlarmSendNearby => 'Minta bantuan stasiun terdekat';

  @override
  String get hrAlarmNoDialer => 'Perangkat ini tidak bisa menelepon';

  @override
  String get hrAlarmNoNearby => 'Tidak ada stasiun dikenal dalam 100 km';

  @override
  String get hrAlarmSendConfirmTitle => 'Kirim permintaan bantuan?';

  @override
  String hrAlarmSendConfirmBody(String n, String calls) {
    return 'Satu pesan dikirim ke masing-masing $n stasiun terdekat:\n$calls\n\nPesan akan muncul di perangkat mereka — mohon konfirmasi.';
  }

  @override
  String hrAlarmSent(String n) {
    return 'Permintaan bantuan dikirim ke $n stasiun';
  }

  @override
  String hrAlarmNotif(String bpm) {
    return 'DJ tidak normal $bpm bpm';
  }

  @override
  String get locExtGpsActive => 'GPS eksternal aktif · GPS ponsel siaga';

  @override
  String get locExtGpsLost => 'GPS eksternal hilang · memakai GPS ponsel';

  @override
  String get locPhoneGpsActive => 'GPS ponsel mengambil alih';

  @override
  String get linkNoServer => 'Alamat server belum diisi · ketuk untuk mengatur';

  @override
  String get linkNoPasscode => 'Passcode belum diisi · ketuk untuk mengatur';

  @override
  String get lifeGuard => 'Pelindung nyawa';

  @override
  String get lifeGuardSubtitle => 'Alarm detak jantung dan bantuan';

  @override
  String get lifeGuardEntryDesc =>
      'Beri peringatan saat detak tidak normal, hubungi darurat, minta bantuan stasiun terdekat';

  @override
  String get lifeGuardBeta => 'Beta';

  @override
  String get lifeGuardIntroTitle => 'Apa ini';

  @override
  String get lifeGuardIntroBody =>
      'Saat perangkat detak jantung eksternal terhubung (dada BLE atau Garmin LiveTrack), bacaan di luar batas Anda memunculkan alarm dan notifikasi. Tersedia dua jalan: hubungi darurat, atau kirim pesan bantuan ke stasiun terdekat.\n\nHanya memberi peringatan, tidak bertindak untuk Anda: menelepon dan meminta bantuan tetap perlu Anda tekan sendiri. Alarm palsu jauh lebih mahal daripada yang terlewat.';

  @override
  String get lifeGuardCondTitle => 'Syarat';

  @override
  String get lifeGuardCondSubtitle => 'Hanya syarat ini yang mengaktifkannya';

  @override
  String get lifeGuardCondBody =>
      '① sakelar di atas aktif; ② perangkat eksternal terhubung dan benar-benar mengirim data; ③ bacaan mencapai atau melewati batas Anda; ④ lebih dari 3 menit sejak alarm terakhir.\n\nBacaan lama tidak memicu alarm (dibersihkan saat dada terputus atau LiveTrack berhenti), dan alarm hilang sendiri saat bacaan kembali normal.';

  @override
  String get lifeGuardNearbyNote =>
      '\"Minta bantuan stasiun terdekat\" hanya dipicu manual dari dialog alarm: 5 stasiun terdekat dalam 100 km masing-masing menerima pesan singkat (`SOS HR=… posisi`), dengan satu konfirmasi lagi sebelum dikirim. Tidak pernah menyiarkan otomatis dan tidak memutuskan untuk Anda.';

  @override
  String get lifeGuardMovedHint =>
      'Dipindahkan ke Pengaturan → Pelindung nyawa';

  @override
  String get hrAlarmCurrent => 'Aktif saat ini';

  @override
  String get hrAlarmRangeNote =>
      'Rentang yang diterima: atas 80–240, bawah 20–100. Ini garis \"jelas tidak normal\", bukan zona latihan — jangan set batas atas di bawah 150 untuk olahraga biasa.';

  @override
  String get beaconIncludeSteps => 'Langkah';

  @override
  String get stepsTodayLabel => 'Langkah hari ini';

  @override
  String stepsCount(String n) {
    return '$n langkah';
  }

  @override
  String get stepsUnsupported => 'Perangkat ini tidak punya sensor langkah';

  @override
  String get stepsNeedPermission => 'Perlu izin';

  @override
  String get stepsGrant => 'Beri izin aktivitas';

  @override
  String get stepsGranted => 'Diberikan — mulai menghitung langkah';

  @override
  String get stepsDenied => 'Tidak diberikan — langkah tidak tersedia';

  @override
  String get stepsHint =>
      'Langkah berasal dari sensor langkah ponsel (hitungan perangkat keras, lebih akurat daripada memperkirakan lewat akselerometer). Dapat dikirim bersama beacon (`STEPS=`), sehingga pengguna APRSlocus lain bisa melihat Anda di peringkat aktivitas.';

  @override
  String get sportRank => 'Peringkat aktivitas';

  @override
  String get sportRankDesc =>
      'Peringkat langkah hari ini (dari STEPS= di beacon)';

  @override
  String get sportRankToday => 'Hari ini';

  @override
  String get sportRankEmpty =>
      'Hari ini belum ada beacon APRSlocus dengan langkah.';

  @override
  String get sportRankNote =>
      '**Apa yang sebenarnya diperingkatkan**: hanya yang **perangkat ini terima** (filter APRS-IS dan jangkauan RF menentukan siapa yang terlihat), dan hanya stasiun yang **mengaktifkan \"langkah\" di beacon-nya**. Jadi ini peringkat tetangga yang terdengar, bukan seluruh jaringan. Baris Anda sendiri berasal dari sensor langkah ponsel.';

  @override
  String get sportRankNoSteps => 'Tanpa langkah';

  @override
  String get sportRankMe => 'Saya';

  @override
  String get sportRankEntryDesc =>
      'Peringkat langkah hari ini (hanya yang diterima perangkat ini)';

  @override
  String get sportRankGateTitle => 'Bagikan milik Anda untuk melihat yang lain';

  @override
  String get sportRankGateSubtitle => 'Ini peringkat dua arah';

  @override
  String get sportRankGateBody =>
      'Setiap angka di sini **dikirim oleh orang lain** (kolom `STEPS=` di komentar beacon mereka). Yang hanya mendengarkan mendapat langkah orang lain tanpa menyumbang miliknya — jadi ini dua arah: **aktifkan pengiriman Anda dan Anda bisa melihat kiriman orang lain.**';

  @override
  String get sportRankGateWhatSent =>
      'Yang dikirim setelah diaktifkan: satu kolom tambahan `STEPS=<hari ini>` di komentar beacon (non-standar, sekeluarga `TRV:`/`ODO:`, hanya dikirim bila benar-benar ada langkah). Hanya pengguna APRSlocus lain yang bisa membacanya.';

  @override
  String get sportRankGateEnable => 'Aktifkan kirim dan lihat peringkat';

  @override
  String get downloadAlreadyRunning => 'Sudah ada unduhan berjalan';

  @override
  String get downloadCancel => 'Batalkan unduhan';

  @override
  String get downloadCanceled => 'Unduhan dibatalkan';

  @override
  String get downloadBackgroundHint =>
      'Anda boleh meninggalkan halaman ini atau menaruh aplikasi di latar belakang — unduhan tetap berjalan (progresnya juga tampil di notifikasi). Berhenti bila proses dimatikan.';

  @override
  String notifUpdateDownload(String tag, String pct) {
    return 'Mengunduh pembaruan $tag · $pct%';
  }

  @override
  String get notifUpdateReady =>
      'Pembaruan terunduh · buka halaman pembaruan untuk memasang';

  @override
  String get notifUpdateFailed => 'Unduhan pembaruan gagal';

  @override
  String get sportRankGateNoSensor =>
      'Perangkat ini tidak punya sensor langkah, jadi mengaktifkannya **tidak akan mengirim langkah** (memang tidak ada). Ini hanya membuka peringkat — dan itu wajar: Anda bisa melihat yang lain karena menerima aturan dua arah yang sama.';

  @override
  String get stepsWaiting =>
      'Menunggu data langkah · berjalan beberapa langkah';

  @override
  String get crashCard => 'Deteksi benturan & jatuh';

  @override
  String get crashCardSub =>
      'Dinilai dari akselerometer ponsel dan memberi peringatan bila terdeteksi (beta)';

  @override
  String get crashEnabled => 'Aktifkan peringatan benturan/jatuh';

  @override
  String get crashHowItWorks =>
      'Ada dua kriteria. Sebuah **jatuh** butuh ① jatuh bebas lebih dulu (tanpa bobot — percepatan total mendekati 0), ② benturan saat mendarat, dan ③ ~12 detik tanpa gerak sesudahnya. Sebuah **tabrakan** tidak punya tanpa-bobot untuk diandalkan, jadi menuntut benturan yang **jauh lebih keras** (sekitar dua kali ambang sensitivitas) plus hening ~12 detik yang sama.\n\nKenapa sejauh ini: dengan satu lonjakan saja, **meletakkan ponsel agak keras, polisi tidur, menggoyang** semuanya terhitung — dan peringatan yang berbunyi beberapa kali sehari adalah yang tak lagi dipedulikan. Memisahkan \"jatuh (ada tanpa bobot)\" dari \"tabrakan (tanpa tanpa bobot, harus lebih keras)\" justru mencegah tindakan sehari-hari seperti meletakkan ponsel memicunya. Konsekuensinya **tabrakan ringan tidak memberi peringatan** — fitur ini ditujukan untuk \"orang sudah tidak bisa bergerak\", bukan \"telah terjadi benturan\".';

  @override
  String get crashNoSensor =>
      'Perangkat ini tidak punya akselerometer, jadi tidak bisa mendeteksi';

  @override
  String get crashPending => 'Benturan terdeteksi — memantau';

  @override
  String get crashFalsePositive =>
      '**Bisa salah alarm**: melewati polisi tidur lalu berhenti 12 detik (di lampu merah) memenuhi kedua tahap. Tombol pertama pada peringatan adalah \"Saya tidak apa-apa\" — cukup ditekan dan tidak memengaruhi yang lain.';

  @override
  String get crashAlarmTitle => 'Kemungkinan benturan atau jatuh terdeteksi';

  @override
  String get crashAlarmBody =>
      'Ponsel mendeteksi benturan keras, dan tidak ada gerakan jelas selama sekitar 12 detik sesudahnya.\n\nJika Anda baik-baik saja, cukup ketuk \"Saya baik-baik saja\". Jika merasa tidak enak badan atau tidak bisa bergerak, segera hubungi layanan darurat, atau kirim pesan minta bantuan ke stasiun dalam 100 km.\n\n**Ini penilaian heuristik, bukan deteksi tabrakan sekelas rekayasa**.';

  @override
  String get crashNotif => 'Pelindung nyawa: kemungkinan benturan';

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
  String get honorCelebrateTitle => 'Kehormatan baru terbuka';

  @override
  String get honorCelebrateOk => 'Keren';

  @override
  String confirmSendToGroup(String group) {
    return 'Kirim ke $group?';
  }

  @override
  String confirmInviteMember(String call) {
    return 'Undang $call ke obrolan grup?';
  }

  @override
  String confirmCreateGroup(int n) {
    return 'Buat grup dan undang $n anggota?';
  }

  @override
  String get choosePackage => 'Pilih paket';

  @override
  String get pkgRecommended => 'Disarankan';

  @override
  String get choosePackageHint =>
      'Paket 64-bit untuk hampir semua ponsel (inilah yang diunduh pembaruan dalam aplikasi); _armeabi-v7a untuk perangkat 32-bit lama; _x86_64 hanya untuk emulator / Chromebook. Ketuk satu baris untuk membuka tautan unduhan paket itu.';

  @override
  String get lifeGuardStrongHint =>
      'Alarm juga memicu **notifikasi sistem prioritas tinggi** (bunyi / getar / spanduk layar kunci), bukan sekadar dialog dalam aplikasi — dialog tidak terlihat saat ponsel di saku. Izinkan notifikasi untuk aplikasi ini dan jangan masukkan kanal ini ke Jangan Ganggu.';

  @override
  String get crashSensitivity => 'Sensitivitas deteksi';

  @override
  String get crashSensGentle => 'Peka';

  @override
  String get crashSensStandard => 'Standar';

  @override
  String get crashSensFirm => 'Kuat';

  @override
  String get crashSensHint =>
      'Sensitivitas menentukan seberapa kuat benturan yang dihitung: jatuh memakai ambang ini, tabrakan menuntut sekitar dua kalinya. Bersepeda dengan ponsel di kantong — pakai Kuat; begitu pula pemasangan di stang. Bawaan Standar. Sensitivitas hanya memengaruhi **deteksi** (benturan mana yang dihitung), bukan tindakan alarmnya.';

  @override
  String get crashFallAlarmTitle => 'Kemungkinan terjatuh terdeteksi';

  @override
  String get crashFallAlarmBody =>
      'Ponsel jatuh bebas, lalu menerima benturan mendarat, dan sejak itu tidak ada gerakan jelas selama sekitar 12 detik — ciri percepatan khas sebuah jatuh.\n\nJika Anda baik-baik saja, cukup ketuk \"Saya baik-baik saja\". Jika merasa tidak enak badan atau tidak bisa bergerak, segera hubungi layanan darurat, atau kirim pesan minta bantuan ke stasiun dalam 100 km.\n\n**Ini penilaian heuristik, bukan deteksi sekelas rekayasa**.';

  @override
  String get crashKindHint =>
      'Membedakan **tabrakan** dari **jatuh**: jatuh hampir selalu diawali jatuh bebas (tanpa bobot — percepatan total mendekati 0) sebelum benturan mendarat, sedangkan tabrakan kendaraan tidak. Jadi aturannya: bila ada tanpa bobot, sebut **jatuh** (pakai ambang sensitivitas); bila tidak, sebut **tabrakan** dan tuntut benturan sekitar dua kali ambang (sehingga tindakan seperti meletakkan ponsel tidak salah peringatan). Ini hanya membuat penyebutan lebih akurat — keduanya ditangani sama (saya baik-baik saja / telepon / minta bantuan).';

  @override
  String get stationRetention => 'Retensi stasiun (hari)';

  @override
  String get stationRetentionTip =>
      'Stasiun yang tidak terdengar lebih lama dari ini akan dibersihkan otomatis saat mulai. 0 = nonaktif (bersihkan manual tetap tersedia). Favorit, kontak manual, dan stasiun Anda sendiri tidak pernah dibersihkan.';

  @override
  String get pruneOldData => 'Bersihkan stasiun usang';

  @override
  String get pruneOldDataDesc =>
      'Hapus stasiun yang lama tidak terdengar, sisakan yang masih berguna';

  @override
  String get pruneHint =>
      'Hanya stasiun biasa yang dibersihkan; favorit dan kontak manual dipertahankan. Tidak bisa dibatalkan.';

  @override
  String get pruneNone => 'Tidak ada yang perlu dibersihkan';

  @override
  String pruneConfirm(String n, String m) {
    return 'Akan membersihkan $m stasiun yang $n hari tidak terdengar (favorit / kontak manual dipertahankan). Tidak bisa dibatalkan.';
  }

  @override
  String pruneDone(String n) {
    return 'Membersihkan $n stasiun usang';
  }

  @override
  String get retentionOff =>
      'Pembersihan otomatis nonaktif (retensi 0); bersihkan manual, atau atur jumlah hari dulu';

  @override
  String prunePreview(String n) {
    return 'Akan membersihkan $n';
  }

  @override
  String nDays(String n) {
    return '$n hari';
  }

  @override
  String get retentionDaysOff => 'Nonaktif (tanpa bersih otomatis)';

  @override
  String get pruneWithin => 'Bersihkan stasiun lebih lama dari';

  @override
  String get pruneWithinTip =>
      'Jumlah hari untuk pembersihan manual, **terpisah** dari retensi pembersihan otomatis di atas — hanya stasiun biasa yang tidak terdengar selama itu yang dihapus.';

  @override
  String get prunePickDays => 'Pilih jumlah hari dulu';

  @override
  String get factoryReset => 'Hapus semua data dan mulai ulang';

  @override
  String get factoryResetDesc =>
      'Menghapus call sign dan semua pengaturan juga, lalu menjalankan ulang panduan awal';

  @override
  String get factoryResetIntro =>
      'Mengembalikan aplikasi ke kondisi baru dipasang:';

  @override
  String get factoryResetCallsign => 'Call sign dan SSID';

  @override
  String get factoryResetSettings =>
      'Semua pengaturan: server, beacon, antarmuka, dll.';

  @override
  String get factoryResetWarn =>
      'Tidak dapat dibatalkan, dan panduan awal akan berjalan lagi. Ekspor cadangan dulu.';

  @override
  String get factoryResetButton => 'Hapus semua dan mulai ulang';

  @override
  String get factoryResetConfirm =>
      'Menghapus **semua pengaturan** (call sign, server, beacon, antarmuka) dan **semua data** (stasiun, pesan, log, jejak), lalu menjalankan panduan awal lagi. **Tidak dapat dibatalkan**. Lanjutkan?';

  @override
  String get reportActions => 'Lapor';

  @override
  String get reportNow => 'Lapor sekarang';

  @override
  String get reportAutoStart => 'Mulai otomatis';

  @override
  String get reportAutoStop => 'Hentikan otomatis';

  @override
  String get reportTagAuto => 'AUTO';

  @override
  String get reportTagOnce => 'SEKALI';

  @override
  String get reportStatusAuto => 'Lapor otomatis';

  @override
  String get reportStatusOnce => 'Lapor sekali';

  @override
  String get reportToggleHint =>
      'Ketuk untuk beralih: Otomatis = kirim sesuai interval / jarak / belokan; Sekali = hanya saat Anda menekan \"Lapor sekarang\". Keduanya tetap bisa dikirim manual.';

  @override
  String get reportRfEnabledToast => 'Beacon RF aktif — lapor otomatis dimulai';

  @override
  String get reportEnabledToast => 'Lapor otomatis diaktifkan';

  @override
  String get reportDisabledToast => 'Lapor otomatis dimatikan — hanya sekali';

  @override
  String get autoReportEntryHint =>
      'Sakelar ini bisa diubah kapan saja di layar utama: ketuk tombol \"AUTO / SEKALI\" di peta (kiri-bawah / bilah bawah) untuk beralih, dan \"Lapor sekarang\" di sampingnya untuk kirim segera.';

  @override
  String backupTracks(int n) {
    return 'Menyertakan $n hari riwayat lintasan';
  }

  @override
  String get sendPositionBeacon => 'Pancarkan beacon posisi';

  @override
  String get strategyMap => 'Peta taktis';

  @override
  String get strategyMapHint =>
      'Bagikan titik, rute, dan titik kumpul dengan grup lewat pesan APRS';

  @override
  String get strategyPickGroup => 'Pilih grup';

  @override
  String get strategyNeedGroup => 'Gabung atau pilih grup dulu';

  @override
  String get strategyNoGroup => 'Gabung ke grup untuk memakai peta taktis';

  @override
  String get strategyAddPoint => 'Titik';

  @override
  String get strategyAddLine => 'Garis';

  @override
  String get strategyAddCircle => 'Lingkaran';

  @override
  String get strategyAddRally => 'Titik kumpul';

  @override
  String get strategyNavigate => 'Navigasi';

  @override
  String get strategyEditInfo => 'Edit info';

  @override
  String get strategyDeleteItem => 'Hapus';

  @override
  String get strategyClearAll => 'Kosongkan layer';

  @override
  String get strategyClearConfirm =>
      'Kosongkan semua titik, rute, dan titik kumpul grup ini? Ini disinkronkan ke semua anggota.';

  @override
  String get strategyLabel => 'Nama';

  @override
  String get strategyLabelHint => 'Beri nama titik ini (opsional)';

  @override
  String get strategyRadius => 'Radius (m)';

  @override
  String get strategyRadiusHint => 'Radius dalam meter, mis. 800';

  @override
  String get strategySend => 'Bagikan';

  @override
  String get strategyShared => 'Dibagikan ke grup';

  @override
  String get strategyEmpty =>
      'Layer masih kosong —— pakai alat di bawah untuk menaruh titik atau titik kumpul';

  @override
  String get strategySnapshot => 'Sinkron';

  @override
  String get strategyLineHint =>
      'Ketuk titik di peta (minimal 2), ketuk Selesai untuk mengakhiri';

  @override
  String get strategyNeedTwoPoints => 'Garis butuh minimal dua titik';

  @override
  String strategyItemOf(String call) {
    return 'Dibagikan oleh $call';
  }

  @override
  String get strategyPan => 'Geser';

  @override
  String get strategySendFailed =>
      'Tampil lokal, tapi gagal kirim (cek koneksi)';

  @override
  String get strategyTeammates => 'Posisi rekan';

  @override
  String strategyTeammateOf(String call) {
    return 'Posisi $call';
  }

  @override
  String get strategyColor => 'Warna';

  @override
  String get strategyColorDefault => 'Bawaan';

  @override
  String get strategySeeInMap => 'Ketuk untuk lihat di peta strategi';

  @override
  String strategySharedItem(String call, String kind) {
    return '$call membagikan $kind';
  }

  @override
  String get strategyRetry => 'Kirim ulang belum dikonfirmasi';

  @override
  String get strategyRetryAll => 'Kirim ulang semua';

  @override
  String strategyAckPending(int n) {
    return '$n frame belum dikonfirmasi — kirim ulang jika hilang di RF';
  }

  @override
  String get strategyAckOk => 'Rekan mengonfirmasi penerimaan';

  @override
  String get strategyRetryNone => 'Tidak ada yang belum dikonfirmasi';

  @override
  String get groupRfNotice =>
      'Mode RF: obrolan grup dan frame strategi dikirim siaran — rekan yang memantau kanal sama akan menerimanya. Frame strategi perlu konfirmasi rekan; kirim ulang jika hilang.';

  @override
  String get chatNeedConnect =>
      'Belum terhubung ke server — tidak bisa mengirim. Hubungkan sumber data dulu.';

  @override
  String strategyUpdatedItem(String call, String kind) {
    return '$call memperbarui $kind';
  }

  @override
  String strategyDeletedItem(String call, String kind) {
    return '$call menghapus $kind';
  }

  @override
  String strategyClearedMsg(String call) {
    return '$call mengosongkan lapisan bersama';
  }

  @override
  String get sendLocation => 'Kirim lokasi';

  @override
  String get needFixToSendLocation =>
      'Belum ada posisi — tidak bisa mengirim lokasi';

  @override
  String get msgLocation => 'Lokasi';

  @override
  String get locationTapToView => 'Ketuk untuk lihat di peta';

  @override
  String get locationPickTitle => 'Pilih titik untuk dikirim';

  @override
  String get locationPickHint => 'Ketuk peta untuk memilih koordinat';

  @override
  String get locationMyPos => 'Posisi saya';

  @override
  String locationSendTo(String call) {
    return 'Kirim ke $call';
  }

  @override
  String get chatMore => 'Lainnya';

  @override
  String get stationTapToView => 'Ketuk untuk lihat stasiun';

  @override
  String get locationPickStations => 'Pilih stasiun';

  @override
  String get locationSearchHint => 'Cari panggilan / alias';

  @override
  String get locationNoStation => 'Tidak ada stasiun yang cocok';

  @override
  String get locationPrevPage => 'Sebelumnya';

  @override
  String get locationNextPage => 'Berikutnya';

  @override
  String get shareStation => 'Bagikan stasiun';

  @override
  String get shareStationPick => 'Kirim ke obrolan mana?';

  @override
  String shareStationSent(String call) {
    return '$call dibagikan';
  }

  @override
  String locationPageInfo(String n, String m) {
    return 'Halaman $n / $m';
  }

  @override
  String get packetSource => 'Sumber';

  @override
  String get packetSrcLocal => 'Lokal';

  @override
  String get packetSrcAprsIs => 'APRS-IS';

  @override
  String get packetSrcTnc => 'TNC';

  @override
  String get packetSrcAudio => 'Kartu suara';

  @override
  String get packetSrcK10 => 'K10';

  @override
  String get packetSrcK10History => 'Riwayat K10';

  @override
  String get packetSrcPkwdwpl => 'Kenwood';

  @override
  String get audioTxAmplitude => 'Amplitudo keluaran (0.05–1.0)';

  @override
  String get audioTxAmplitudeTip =>
      'Amplitudo relatif gelombang TX. Clipping (≥99%) menimbulkan harmonisa dan merusak spektrum FSK; terlalu rendah membuat SNR lawan kurang. Nilai 0.6 menyisakan ~4 dB margin; coba 0.5–0.7 ke radio lalu lihat puncak di diagnostik TX.';

  @override
  String get audioTxSourceRow => 'Sumber TX';

  @override
  String get audioTxSourceYes => 'Tautan ini';

  @override
  String audioTxNotSourceWarn(String src) {
    return 'Tautan audio aktif, tetapi bukan sumber TX saat ini — pesan dan beacon keluar lewat \"$src\". Untuk memancar via audio, pilih audio sebagai sumber TX di Setelan → Perangkat.';
  }

  @override
  String get audioTxPttHint =>
      'Tautan audio tidak pernah menekan PTT radio — hanya memutar audio AFSK. Agar radio benar-benar memancar, radio sendiri harus ter-key: setel ke VOX (voice-operated), atau pakai kabel yang men-key PTT dari port audio/data. Jika radio tidak memancar, periksa ini dulu.';

  @override
  String get updateChannelAliyunHint =>
      '⚠️ Dibayar oleh tim pengembang -- mohon gunakan seperlunya 🙏';

  @override
  String get connectingAliyun => 'Memeriksa pembaruan via Aliyun OSS ☁️';

  @override
  String get icomAudioSampleRate => 'Laju sampel audio';

  @override
  String get icomAudioFmtValue => '12000 Hz (LPCM 16-bit mono)';

  @override
  String get icomLanHotspotRoutingHint =>
      'Setelah terhubung ke hotspot radio, lalu lintas radio diikat ke Wi-Fi tersebut sementara data seluler tetap untuk APRS-IS. Jika sistem menjadikan hotspot ini rute internet default, matikan \"ganti jaringan otomatis\" di pengaturan lanjutan Wi-Fi itu.';

  @override
  String get posSrcSpp => 'modul GPS eksternal';

  @override
  String get locationExtGps => 'GPS eksternal (Bluetooth)';

  @override
  String get dataSourceNmeaGps => 'GPS eksternal (Bluetooth)';

  @override
  String get dataSourceNmeaGpsDesc =>
      'Baca kalimat posisi NMEA 0183 dari modul GPS dan pakai sebagai posisi perangkat ini (hanya terima)';

  @override
  String get dataSourceNmeaGpsHint =>
      'Tautan ini memasok posisi perangkat ini (bukan paket stasiun lain): begitu tersambung ia diprioritaskan, dan GPS ponsel kembali mengambil alih 30 detik setelah modul berhenti mengirim';

  @override
  String get extGpsDeviceTitle => 'GPS eksternal';

  @override
  String get extGpsDeviceDesc =>
      'Sumber posisi NMEA 0183 lewat Bluetooth SPP / K10 Pro BLE (Android) atau serial';

  @override
  String get extGpsBindTitle => 'Perangkat dan koneksi';

  @override
  String get extGpsBindSubtitle =>
      'Pindai perangkat yang sudah dipasangkan lalu ikat (izin Bluetooth dipakai bersama tautan lain)';

  @override
  String get extGpsTip =>
      'Setelah tersambung, posisi diambil dari modul lebih dulu (biasanya dipasang di atap atau dekat jendela, sehingga lebih akurat daripada ponsel dan jam); GPS ponsel kembali mengambil alih 30 detik setelah posisi terakhir.';

  @override
  String get extGpsReadOnly =>
      'Hanya terima: modul hanya mengeluarkan posisi dan tidak ikut memancar';

  @override
  String get extGpsStatTitle => 'Penerimaan posisi';

  @override
  String extGpsStats(String rx) {
    return '$rx posisi diterima';
  }

  @override
  String get extGpsStatNoFix => 'Kalimat valid tetapi belum ada posisi';

  @override
  String get extGpsStatMismatch => 'Ketidakcocokan checksum';

  @override
  String get extGpsStatRejected => 'Kalimat dibuang atau tidak valid';

  @override
  String get extGpsStatIgnored => 'Kalimat NMEA lain (diabaikan)';

  @override
  String get extGpsSatellites => 'Satelit';

  @override
  String get extGpsAccuracy => 'Akurasi';

  @override
  String get extGpsWaitingFix =>
      'Tersambung, mencari satelit (belum ada posisi yang dapat dipakai)';

  @override
  String get extGpsSilent =>
      'Tersambung tetapi tidak ada kalimat sama sekali (periksa daya dan apakah aplikasi lain memakai perangkat itu)';

  @override
  String get extGpsLogEmpty => 'Belum ada log GPS eksternal';

  @override
  String get ownSourceExtGpsLive => 'Modul memasok posisi (GPS ponsel mundur)';

  @override
  String get deviceInUseByOther =>
      'Sudah dipakai tautan lain, tidak bisa diikat dua kali';

  @override
  String get extGpsStrictChecksum => 'Checksum ketat (buang yang tidak cocok)';

  @override
  String get extGpsStrictChecksumTip =>
      'Aktif secara bawaan: modul GPS mengirim kalimat standar, jadi ketidakcocokan checksum hampir selalu berarti derau pada jalur — kalimatnya dibuang agar satu byte rusak tidak membuat posisi melenceng. Sebagian modul murah memang mengirim checksum yang salah; matikan ini untuk modul seperti itu (penghitung pembuangan dan log tetap terlihat).';

  @override
  String get beaconSppSource => 'Memancarkan dari GPS eksternal';

  @override
  String beaconSppNext(String s) {
    return 'GPS eksternal · $s';
  }

  @override
  String get linkScanAction => 'Pindai perangkat';

  @override
  String get linkConnectAction => 'Hubungkan perangkat';

  @override
  String get linkBoundDevice => 'Perangkat terikat';

  @override
  String get linkNotBound => 'Belum ada perangkat terikat';

  @override
  String get linkNoPaired =>
      'Perangkat tidak ditemukan -- pasangkan dulu di pengaturan Bluetooth sistem, atau sambungkan kabel serial USB (OTG)';

  @override
  String get beaconIncludeSats => 'Satelit';

  @override
  String get beaconSatsNow => 'Satelit saat ini';

  @override
  String get beaconSatsHint =>
      'Jumlah satelit berasal dari sumber yang sedang memasok posisi -- GPS ponsel (Android) atau modul GPS eksternal (kalimat GGA). SAT=nn adalah kolom komentar non-standar (seperti STEPS=) yang di peta pihak ketiga hanya tampil sebagai teks komentar; bila sumbernya tidak memberi nilai, tidak ada yang dikirim, bukan angka nol.';

  @override
  String get extGpsFixTitle => 'Posisi saat ini';

  @override
  String get extGpsFixSubtitle =>
      'Posisi terakhir yang dilaporkan modul -- koordinat dan usianya dua angka yang paling layak dipantau di sini';

  @override
  String get extGpsFixAge => 'Posisi terakhir';

  @override
  String get extGpsFixType => 'Tipe posisi';

  @override
  String get extGpsFixType2d => 'Posisi 2D';

  @override
  String get extGpsFixType3d => 'Posisi 3D';

  @override
  String get extGpsFixTypeNoFix => 'Belum ada posisi (menurut GSA)';

  @override
  String get extGpsFixTypeNone => 'Tidak dilaporkan (tanpa GSA)';

  @override
  String get extGpsFixUtc => 'Waktu modul (UTC)';

  @override
  String get extGpsFixSource => 'Kalimat pemicu';

  @override
  String get extGpsFixRaw => 'Kalimat terakhir';

  @override
  String get extGpsFixHint =>
      'Akurasi diperkirakan dari HDOP (sekitar HDOP x 5 m), bukan hasil pengukuran; tipe posisi berasal dari kalimat GSA, jadi modul yang hanya mengirim RMC/GGA tidak punya baris itu; waktu modul berasal dari satelit dan mungkin belum tersinkron.';

  @override
  String get beaconSatsUnknown =>
      'Sumber saat ini tidak menyediakan jumlah satelit: lokasi jaringan (seluler / Wi-Fi) tidak punya satelit, dan sebagian perangkat atau ROM Android tidak melaporkan datanya.';

  @override
  String get lockMapCenter => 'Kunci pusat peta';

  @override
  String get unlockMapCenter => 'Buka kunci pusat peta';

  @override
  String get partners => 'Mitra';

  @override
  String get partnerAprsnetCnDesc =>
      'Beacon tak berhenti, gema tak pernah padam';

  @override
  String get serverMissing => 'Belum diisi';

  @override
  String get serverMissingWarning =>
      'Alamat server belum diisi · APRS-IS tidak bisa dihubungi, isi dulu sebelum menyambung';

  @override
  String get historyExportGpx => 'Ekspor GPX';

  @override
  String get gpxRangeTitle => 'Pilih rentang waktu';

  @override
  String get gpxRangeToday => 'Hari ini';

  @override
  String get gpxRangeWeek => '7 hari terakhir';

  @override
  String get gpxRangeMonth => '30 hari terakhir';

  @override
  String get gpxRangeYear => '1 tahun terakhir';

  @override
  String get gpxRangeCustom => 'Rentang khusus';

  @override
  String get gpxRangeEmpty => 'Tidak ada titik jejak di rentang ini.';

  @override
  String gpxExported(String days, String points) {
    return 'Mengekspor $days hari, $points titik jejak';
  }

  @override
  String get gpxExportFailed =>
      'Ekspor gagal. Periksa izin penyimpanan atau ruang kosong.';

  @override
  String gpxSavedTo(String path) {
    return 'Disimpan ke: $path';
  }

  @override
  String get permCheckTitle => 'Izin dimatikan';

  @override
  String get permCheckLocation =>
      'Izin lokasi mati: peta tidak bisa menampilkan posisi dan tidak ada yang bisa dipancarkan.';

  @override
  String get permCheckNotify =>
      'Izin notifikasi mati: pengingat dan alarm darurat tidak akan muncul.';

  @override
  String get searchHistoryTitle => 'Pencarian terakhir';

  @override
  String get serverHistoryTitle => 'Server terakhir';

  @override
  String get serverAccountTitle => 'Akun';

  @override
  String get serverAccountHint => 'Akun dari server';

  @override
  String get serverPasswordTitle => 'Kata sandi';

  @override
  String get serverPasswordHint => 'Kata sandi dari server';

  @override
  String get serverAccountNote =>
      'Hanya server seperti APRSNETCN yang memerlukannya. Di APRS-IS biasa biarkan kosong.';

  @override
  String get acnSyncTitle => 'Sinkronkan stasiun 24 jam';

  @override
  String get acnSyncLast => 'Sinkronisasi terakhir';

  @override
  String acnSyncDone(String total, String added) {
    return 'Server punya $total stasiun, $added di antaranya baru di sini';
  }

  @override
  String get acnSyncNoAccount => 'Isi akun dan kata sandi untuk menyinkronkan.';

  @override
  String get stationSource => 'Sumber';

  @override
  String get acnCardTitle => 'APRSNETCN SERVER';

  @override
  String get acnCardSubtitle =>
      'Server berbasis protokol APRSNETCN SERVER. Bisa mengirim dan menerima.';

  @override
  String get acnLinkSwitch => 'APRSNETCN';

  @override
  String get acnLinkStatus => 'Status tautan';

  @override
  String get acnLinkNote =>
      'Pesan dikirim lewat tautan yang ditandai di kartunya. Stasiun yang diterima di sini ditandai berasal dari server dan tidak diteruskan.';

  @override
  String get acnAccountNote =>
      'Akun dan kata sandi dari server. Kosongkan keduanya untuk menerima dengan passcode saja.';

  @override
  String get packetSrcAcn => 'APRSNETCN';

  @override
  String get acnLoginTitle => 'Masuk';

  @override
  String get acnLoginOk => 'Terverifikasi';

  @override
  String get acnLoginRejected => 'Akun atau kata sandi salah';

  @override
  String get acnSyncNow => 'Sinkron sekarang';

  @override
  String get acnSyncing => 'Menyinkronkan…';

  @override
  String get acnSyncHint =>
      'Hanya diambil saat tombol ditekan, tidak saat terhubung.';

  @override
  String get sourceGroupInternet => 'Tautan internet';

  @override
  String get sourceGroupRadio => 'Tautan radio';

  @override
  String get acnPageLead =>
      'Server APRS-IS berbasis protokol APRSNETCN SERVER. Alamatnya diisi di Pengaturan → Server, dan tautan ini bisa mengirim maupun menerima. Kedua tautan bisa tersambung bersamaan, masing-masing menerima sendiri.';

  @override
  String get acnServerProto => 'Protokol server';

  @override
  String acnServerRetention(String hours) {
    return 'Posisi disimpan $hours jam';
  }

  @override
  String get acnDefaultFilter => 'Langganan bawaan';

  @override
  String get acnAllPackets => 'Semua paket';

  @override
  String get acnOpenMap => 'Peta stasiun';

  @override
  String get channelsSubtitle =>
      'Kedua server bisa tersambung bersamaan; masing-masing menerima salinannya.';

  @override
  String get acnOpenSettings => 'Alamat dan akun';

  @override
  String get acnFilterTitle => 'Filter';

  @override
  String get acnFilterSubtitle =>
      'Stasiun di dalam radius, ditambah panggilan yang kamu daftar.';

  @override
  String get acnFilterRadius => 'Radius (km)';

  @override
  String get acnFilterCalls => 'Juga panggilan ini';

  @override
  String get acnFilterCallsHint => 'Panggilan, tekan enter';

  @override
  String get txChannel => 'Kanal kirim';

  @override
  String get txChannelHint => 'Paket hanya dikirim lewat tautan ini.';

  @override
  String get translateProviderBili => 'Bilibili Index-Translate';

  @override
  String get translateProviderBiliDesc =>
      'Tanpa kunci, gratis. Model terjemahan publik Bilibili; ketersediaannya tidak dijamin.';

  @override
  String get translateBiliUrl => 'Endpoint';

  @override
  String get translateBiliModel => 'Model';

  @override
  String get translateBiliTip =>
      'Endpoint publik bisa membatasi permintaan. Kalau kamu punya deployment sendiri, isi alamat dan model itu.';

  @override
  String get txSourcePick => 'Kirim lewat tautan ini';

  @override
  String get acnPasscodeHint =>
      'Kosongkan untuk memakai passcode tautan APRS-IS';

  @override
  String get aprsIsServerTitle => 'Server APRS-IS';

  @override
  String get aprsIsServerLead => 'Alamat, port, dan passcode diisi di sini.';

  @override
  String get aprsIsCardSubtitle => 'Detail login dan status koneksi';

  @override
  String get aprsIsEntryDesc => 'Alamat, port, dan passcode';

  @override
  String get txKindPosition => 'Paket posisi dan status';

  @override
  String get notifLiveTitle => 'Pembaruan langsung';

  @override
  String get notifLiveHint =>
      'Di Android 16 notifikasi tetap naik ke pil bilah status; di iPhone tampil di Dynamic Island dan layar kunci. Isi yang ditampilkan dipilih di bawah. Kalau tidak didukung, tetap notifikasi biasa.';

  @override
  String get notifTitle => 'Notifikasi';

  @override
  String get notifStyleTitle => 'Gaya notifikasi';

  @override
  String get notifStylePlain => 'Notifikasi tetap biasa';

  @override
  String get notifStylePlainDesc =>
      'Satu notifikasi tetap di panel; buka untuk membaca semuanya.';

  @override
  String get notifStyleLive => 'Pembaruan langsung';

  @override
  String get notifDiag => 'Pemeriksaan notifikasi';

  @override
  String get notifDiagDesc =>
      'Menampilkan dukungan ponsel ini untuk pembaruan langsung dan notifikasi fokus.';

  @override
  String get notifStyleFocus => 'Notifikasi fokus Xiaomi';

  @override
  String get notifStyleFocusDesc =>
      'Di Xiaomi, Redmi, dan POCO mencoba notifikasi fokus (super island). Tanpa izin vendor, kembali ke pembaruan langsung atau notifikasi biasa.';

  @override
  String get notifLiveTextTitle => 'Teks pembaruan langsung';

  @override
  String get notifLiveTextDefault => 'Bawaan';

  @override
  String get notifLiveTextCounts => 'Kirim / terima';

  @override
  String get notifLiveTextGrid => 'Grid';

  @override
  String get notifLiveTextCourse => 'Arah';

  @override
  String get notifLiveTextBeacon => 'Hitung mundur beacon';

  @override
  String get notifLiveOff =>
      'Sementara dimatikan: di sebagian sistem notifikasi permanen jadi hilang. Sekarang dikirim sebagai notifikasi biasa.';

  @override
  String get notifLiveTextMsgs => 'Pesan belum dibaca';

  @override
  String get notifLiveTextNear => 'Stasiun sekitar';

  @override
  String get notifLiveTextSpeed => 'Kecepatan';

  @override
  String get notifLiveTextAlt => 'Ketinggian';

  @override
  String get notifLiveTextHr => 'Detak jantung';

  @override
  String get notifLiveTextBatt => 'Baterai';

  @override
  String get notifLiveTextTrip => 'Jarak perjalanan';

  @override
  String notifLiveNearShort(String n) {
    return '$n stn';
  }

  @override
  String get consentTitle => 'Persetujuan terpisah untuk unggah dan kirim';

  @override
  String get consentLead =>
      'Sebelum mengaktifkan unggah atau kirim, konfirmasikan tiga hal berikut.';

  @override
  String get consentNatureTitle => 'Sifat data';

  @override
  String get consentNatureBody =>
      'Yang akan kamu unggah memuat jejak perjalanan, yang termasuk data pribadi sensitif menurut UU Perlindungan Informasi Pribadi Tiongkok.';

  @override
  String get consentNeedTitle => 'Mengapa perlu';

  @override
  String get consentNeedBody =>
      'APRS bekerja dengan mengirim posisi ke jaringan publik. Tidak ada cara lain yang memberi fungsi sama tanpa mengunggah.';

  @override
  String get consentImpactTitle => 'Dampak pada hakmu';

  @override
  String get consentImpactBody =>
      'Data yang masuk APRS-IS disimpan server pihak ketiga, dan sebagian server publik menyimpan posisi 180 hari atau lebih. Setelah masuk jaringan publik, data tidak bisa ditarik atau dihapus.';

  @override
  String get consentAgree => 'Saya setuju';

  @override
  String get consentScopeInternet => 'Unggah beacon APRS-IS';

  @override
  String get consentScopeRf => 'Kirim beacon lewat radio';

  @override
  String get consentScopeIgate => 'Penerusan iGate';

  @override
  String get consentAccept => 'Setuju dan aktifkan';

  @override
  String get consentCancel => 'Jangan dulu';

  @override
  String get consentPickOne => 'Centang minimal satu fitur.';

  @override
  String get consentPickAgree => 'Centang \"Saya setuju\" dulu.';

  @override
  String get consentSection => 'Persetujuan terpisah';

  @override
  String get consentSectionHint =>
      'Matikan satu, fitur itu langsung berhenti mengirim data baru. Data yang sudah terkirim tidak bisa ditarik.';

  @override
  String get consentLogTitle => 'Log persetujuan';

  @override
  String get consentLogEmpty => 'Belum ada catatan.';

  @override
  String get consentLogClear => 'Hapus log';

  @override
  String get consentLogClearHint =>
      'Hanya menghapus log. Persetujuan yang sudah diberikan tidak berubah.';

  @override
  String get consentLogCleared => 'Log dihapus';

  @override
  String get consentActGrant => 'setuju';

  @override
  String get consentActRevoke => 'dicabut';

  @override
  String get autoStartTitle => 'Saat aplikasi dibuka';

  @override
  String get autoStartNone => 'Tidak melakukan apa-apa';

  @override
  String get autoStartConnect => 'Sambung otomatis';

  @override
  String get autoStartReport => 'Kirim otomatis';

  @override
  String get autoStartNoneHint =>
      'Tidak ada yang terjadi saat aplikasi dibuka.';

  @override
  String get autoStartConnectHint =>
      'Aplikasi tersambung ke server saat dibuka. Pengiriman tetap menunggu ketukanmu.';

  @override
  String get autoStartReportHint =>
      'Aplikasi tersambung ke server dan langsung mulai mengirim posisi.';

  @override
  String get autoStartAskTitle => 'Aktifkan?';

  @override
  String get autoStartAskConnect =>
      'Mulai sekarang aplikasi tersambung ke server setiap kali dibuka.';

  @override
  String get autoStartAskReport =>
      'Mulai sekarang aplikasi tersambung ke server dan mulai mengirim posisi setiap kali dibuka.';

  @override
  String get autoStartAskOk => 'Aktifkan';

  @override
  String get autoStartAskCancel => 'Batal';

  @override
  String get mvTitle => 'Perlu pembaruan';

  @override
  String mvBody(String min) {
    return 'Versi ini tidak lagi didukung. Perbarui ke $min atau versi lebih baru untuk terus memakainya.';
  }

  @override
  String get mvCurrent => 'Versi saat ini';

  @override
  String get mvRequired => 'Versi minimum';

  @override
  String get mvReason => 'Catatan';

  @override
  String get mvUpdate => 'Perbarui';

  @override
  String get mvExit => 'Keluar';

  @override
  String get mvChecking => 'Memeriksa…';

  @override
  String get featureCat => 'Fitur';

  @override
  String get featureCatDesc => 'Modul dan mode ringkas';

  @override
  String get featureLite => 'Mode ringkas';

  @override
  String get featureLiteDesc =>
      'Sisakan kirim dan terima APRS saja, dengan tampilan paling sederhana.';

  @override
  String get featureModules => 'Modul';

  @override
  String get featureLiteBlocks =>
      'Dalam mode ringkas modul mati. Matikan mode ringkas dulu untuk memilih.';

  @override
  String get featureWeather => 'Cuaca';

  @override
  String get featureTranslate => 'Terjemahan';

  @override
  String get manualTitle => 'Panduan';

  @override
  String get ssidCustom => 'Sufiks sendiri';

  @override
  String get ssidCustomHint => '1-2 angka atau huruf';

  @override
  String get ssidInvalid => 'Sufiks harus 1-2 angka atau huruf';

  @override
  String get ssidUse => 'Pakai ini';

  @override
  String get icomTxTailLabel => 'Tunda pasca-TX (ms)';

  @override
  String get cracCertTitle => 'Cek sertifikat';

  @override
  String get cracCertName => 'Nama';

  @override
  String get cracCertNumber => 'No. sertifikat';

  @override
  String get cracCertId => 'Nomor identitas';

  @override
  String get cracCertPrivacy =>
      'Nama dan nomor sertifikat hanya dipakai untuk pengecekan ini. Server maupun aplikasi tidak mengumpulkannya, dan hasilnya tetap di perangkat ini.';

  @override
  String get cracCertQuery => 'Cek';

  @override
  String get cracCertQuerying => 'Memeriksa…';

  @override
  String get cracCertResult => 'Hasil';

  @override
  String get cracCertNeedName => 'Isi nama dulu';

  @override
  String get cracCertNeedKey => 'Isi nomor sertifikat';

  @override
  String get cracCertNotFound => 'Tidak ada catatan';

  @override
  String get cracCertFailed => 'Pemeriksaan gagal: ';

  @override
  String cracCertSaved(String call) {
    return 'Disimpan untuk $call';
  }

  @override
  String cracCertOtherCall(String call) {
    return 'Catatan ini milik $call, bukan panggilan Anda';
  }

  @override
  String get cracCertType => 'Kelas';

  @override
  String get cracCertCall => 'Panggilan';

  @override
  String get cracCertPassDate => 'Lulus pada';

  @override
  String get cracCertIssueDate => 'Terbit';

  @override
  String get cracCertRegion => 'Tempat';

  @override
  String get cracCertValid => 'Berlaku hingga';

  @override
  String cracCertBadge(String type) {
    return 'Lisensi kelas $type';
  }

  @override
  String get cracCertInfo => 'Sertifikat';

  @override
  String get cracCertChecked => 'Waktu cek';

  @override
  String get cracCertClear => 'Hapus sertifikat';

  @override
  String get cracCertClearAsk =>
      'Halaman ini berhenti menampilkan sertifikat. Kamu bisa cek lagi kapan saja.';

  @override
  String get cracCertClearDone => 'Sertifikat dihapus';

  @override
  String get devLockTitle => 'Kode pengembang';

  @override
  String get devLockTip => 'Terkunci. Tekan lama lalu masukkan kode.';

  @override
  String get devLockWrong => 'Kode salah';

  @override
  String get cracCertVerified => 'Terverifikasi';

  @override
  String get gpsSampleTitle => 'Sampling GPS';

  @override
  String gpsSampleSec(String s) {
    return '$s dtk';
  }

  @override
  String get historyRecord => 'Rekam riwayat';

  @override
  String get historyEmptyOff =>
      'Perekaman mati. Nyalakan sakelar di atas untuk mulai.';

  @override
  String get cracCertClosed => 'Belum dibuka';

  @override
  String get cracCertWhyRequired =>
      'Protokol APRS-IS menetapkan kewajiban pengembang perangkat lunak untuk memastikan pengguna adalah penggemar radio amatir.';

  @override
  String get cracCertEntry => 'Pemeriksaan lisensi';

  @override
  String get cracCertVoluntary =>
      'Verifikasi bersifat sukarela. Aplikasi tetap berjalan sama tanpanya.';

  @override
  String get cracCertLocal =>
      'Pemeriksaan dijalankan oleh program, tanpa tinjauan manusia. Hasilnya kembali hanya ke perangkat ini, berisi lulus dan kelas lisensi saja.';

  @override
  String get oobeCallInvalid =>
      'Tanda panggil itu sepertinya tidak tepat. Bentuk umum: BG7LZQ atau JA1AA.';

  @override
  String get oobeSsidInvalid =>
      'SSID hanya boleh satu atau dua huruf atau angka.';

  @override
  String get oobeFinishLocal => 'Selesai';

  @override
  String get oobeDoneTitle => 'Pengaturan selesai';

  @override
  String get oobeDoneLocalNote =>
      'Alamat masih kosong, jadi aplikasi jalan lokal saja. Isi server di pengaturan kalau mau online.';

  @override
  String oobeDoneConnectNote(String link) {
    return 'Setelah selesai, aplikasi menyambung ke $link.';
  }

  @override
  String get oobeDoneSymbolLabel => 'Simbol';

  @override
  String get oobeDoneUnset => 'Kosong';

  @override
  String get oobeDoneMap => 'Stasiun';

  @override
  String get oobeDoneMapDesc => 'Stasiun sekitar ada di tab peta dan stasiun.';

  @override
  String get oobeDoneBeacon => 'Kirim posisi';

  @override
  String get oobeDoneBeaconDesc =>
      'Setelah tersambung, tombol mulai ada di bawah halaman peta.';

  @override
  String get oobeDoneManualDesc =>
      'Panduan ada di pengaturan. Isinya cara menyambung perangkat dan apa yang dicek saat gagal kirim.';

  @override
  String get oobeRestore => 'Pulihkan dari cadangan';

  @override
  String get trayCloseToTray => 'Perkecil ke tray saat ditutup';

  @override
  String get trayMenuShow => 'Tampilkan jendela';

  @override
  String get trayMenuHide => 'Sembunyikan ke tray';

  @override
  String get trayMenuQuit => 'Keluar dari APRSlocus';

  @override
  String get beaconFuzz => 'Buram lokasi';

  @override
  String get beaconFuzzOff => 'Nonaktif';

  @override
  String get beaconFuzz200m => '~200 m';

  @override
  String get beaconFuzz2km => '~2 km';

  @override
  String get beaconFuzz20km => '~20 km';

  @override
  String get subsTitle => 'Langganan';

  @override
  String get subsLead =>
      'Pantau satu stasiun, satu digipeater, atau satu kata di dalam paket. Kecocokan dicatat di bawah.';

  @override
  String get subsAdd => 'Tambah';

  @override
  String get subsKindStation => 'Stasiun';

  @override
  String get subsKindDigi => 'Digipeater';

  @override
  String get subsKindKeyword => 'Kata kunci';

  @override
  String get subsFieldStation => 'Tanda panggil, SSID opsional';

  @override
  String get subsFieldDigi => 'Tanda panggil digipeater atau gateway';

  @override
  String get subsFieldKeyword => 'Kata di dalam paket';

  @override
  String get subsEmpty => 'Belum ada langganan';

  @override
  String get subsEmptyNote =>
      'Tambah satu, paket yang cocok akan muncul di sini.';

  @override
  String get subsHitsTitle => 'Catatan cocok';

  @override
  String get subsNoHits => 'Belum ada yang cocok.';

  @override
  String subsHitsCount(String n) {
    return '$n cocok';
  }

  @override
  String get subsClear => 'Hapus';

  @override
  String subsAdded(String v) {
    return 'Memantau $v';
  }

  @override
  String subsExists(String v) {
    return '$v sudah dipantau';
  }

  @override
  String get subsRemoved => 'Berhenti memantau';

  @override
  String get subsMenuOn => 'Pantau stasiun ini';

  @override
  String get subsMenuOff => 'Berhenti memantau';

  @override
  String get subsCopied => 'Paket disalin';

  @override
  String get msgSendId => 'Kirim sebagai';

  @override
  String msgOtherSsid(String to) {
    return 'Pesan ini tiba untuk SSID lain. Kamu bisa membalas sebagai $to atau sebagai perangkat ini.';
  }

  @override
  String get beaconIncludeLoad => 'Beban CPU dan memori PC';

  @override
  String get myOtherSsidLabel => 'SSID saya yang lain';

  @override
  String get ssidCmdActivate => 'Bangunkan';

  @override
  String get ssidCmdBeacon => 'Kirim beacon';

  @override
  String get ssidCmdStop => 'Hentikan kirim';

  @override
  String ssidCmdSent(String call, String cmd) {
    return 'Terkirim ke $call: $cmd';
  }

  @override
  String get ssidCmdNoLink =>
      'Tautan belum tersambung, perintah tidak terkirim';

  @override
  String get msgRecvTitle => 'Penerimaan pesan';

  @override
  String get msgRecvSsid => 'Terima juga pesan untuk SSID saya yang lain';

  @override
  String get subsRoleTitle => 'Apa yang dilakukannya';

  @override
  String get subsRoleSource => 'Dikirim sendiri';

  @override
  String get subsRolePath => 'Diteruskan lewat itu';

  @override
  String get subsPacketTitle => 'Paket';

  @override
  String get subsPacketAll => 'Semua';

  @override
  String get subsPacketBeacon => 'Beacon';

  @override
  String get subsPacketMessage => 'Pesan';

  @override
  String get subsHitSource => 'kirim';

  @override
  String get subsHitPath => 'diteruskan';

  @override
  String get myOtherSsidNone =>
      'Belum ada SSID lain dengan panggilan yang sama';

  @override
  String get subsEdit => 'Ubah langganan';

  @override
  String get subsNotify => 'Notifikasi';

  @override
  String subsNotifyTitle(String value) {
    return 'Langganan cocok · $value';
  }

  @override
  String subsNotifyMore(String n) {
    return '+$n lagi';
  }

  @override
  String get coordFormat => 'Format koordinat';

  @override
  String get coordFormatDec => 'Desimal';

  @override
  String get coordFormatDm => 'Derajat-menit';

  @override
  String get coordFormatDms => 'Derajat-menit-detik';

  @override
  String get mapCenterCoord => 'Koordinat tengah';

  @override
  String get oobeServerSkip => 'Lewati, isi nanti di pengaturan';

  @override
  String get advChannels => 'Pengaturan kirim lanjutan';

  @override
  String get codeContributionEncoding => 'Encoding Tionghoa';

  @override
  String get oobeFeatureTitle => 'Fitur mana yang dipakai';

  @override
  String get oobeFeatureDesc =>
      'Modul yang dimatikan hilang dari pengaturan. Ubah nanti di Pengaturan → Fitur';

  @override
  String get historyOverlay => 'Lapisan riwayat';

  @override
  String get historyOverlayShare => 'Bagikan gambar';

  @override
  String get historyOverlayExport => 'Ekspor gambar';

  @override
  String get historyOverlayExportFailed => 'Gagal mengekspor gambar';

  @override
  String get historyOverlayEmpty => 'Belum ada lintasan untuk dilapis.';

  @override
  String get historyOverlayAll => 'Tampilkan semua';

  @override
  String historyOverlaySummary(String days, String total, String km) {
    return '$days/$total hari · $km';
  }

  @override
  String get powerSave => 'Hemat daya';

  @override
  String get powerSaveTip =>
      'GPS mengambil posisi tiap 30 detik dan animasi peta berhenti.';

  @override
  String lowBatteryWarn(String level) {
    return 'Baterai $level%. Aktifkan hemat daya?';
  }

  @override
  String get syncTitle => 'Sinkron awan';

  @override
  String get syncLead =>
      'Pesan dan riwayat tersimpan di server dan kembali saat ganti perangkat.';

  @override
  String get syncAccount => 'Akun';

  @override
  String get syncPassword => 'Kata sandi';

  @override
  String get syncLogin => 'Masuk';

  @override
  String get syncLogout => 'Keluar';

  @override
  String syncLoggedIn(String call) {
    return 'Masuk sebagai $call';
  }

  @override
  String get syncNeedLogin => 'Masuk dulu';

  @override
  String get syncMode => 'Mode';

  @override
  String get syncModeOff => 'Mati';

  @override
  String get syncModeManual => 'Manual';

  @override
  String get syncModeAuto => 'Otomatis';

  @override
  String get syncModeAutoHint =>
      'Mode otomatis menarik sekali saat mulai, lalu mengikuti interval di atas.';

  @override
  String get syncMessages => 'Pesan';

  @override
  String get syncTracks => 'Riwayat';

  @override
  String get syncNow => 'Sinkron sekarang';

  @override
  String get syncRunDone => 'Tersinkron';

  @override
  String get syncClear => 'Hapus data awan';

  @override
  String get syncClearHint =>
      'Menghapus pesan, riwayat, dan cadangan callsign ini di server. Di perangkat tidak berubah.';

  @override
  String get syncClearAsk => 'Hapus data awan?';

  @override
  String get syncClearDone => 'Data awan dihapus';

  @override
  String get syncPlainHint =>
      'Koneksi memakai HTTP biasa, kata sandi dan isi tidak dienkripsi.';

  @override
  String get syncLastAt => 'Sinkron terakhir';

  @override
  String get syncNever => 'Belum pernah sinkron';

  @override
  String get syncFailed => 'Gagal sinkron';

  @override
  String syncTrackSummary(String days, String points) {
    return '$days hari · $points titik';
  }

  @override
  String syncMsgSummary(String n) {
    return '$n pesan';
  }

  @override
  String get syncBackupElsewhere =>
      'Cadangan awan diunggah dan dipulihkan dari halaman cadangan.';

  @override
  String get syncNoWeb => 'Tidak tersedia di web';

  @override
  String get syncBusy => 'Sedang sinkron';

  @override
  String get backupCloud => 'Cadangan awan';

  @override
  String get backupCloudUpload => 'Unggah';

  @override
  String get backupCloudRestore => 'Pulihkan';

  @override
  String get backupCloudHint =>
      'Cadangan awan tanpa riwayat; riwayat disimpan terpisah oleh sinkron awan.';

  @override
  String get backupCloudDone => 'Terunggah';

  @override
  String get backupCloudEmpty => 'Belum ada cadangan di awan';

  @override
  String get backupCloudFailed => 'Operasi awan gagal';

  @override
  String get syncServer => 'Server';

  @override
  String get syncServerNow => 'Alamat terpakai';

  @override
  String get syncServerHint =>
      'Ganti alamat berarti login ulang. Data di server lama tidak ikut pindah.';

  @override
  String get syncCloudData => 'Data di server';

  @override
  String get syncAccountHint =>
      'Akun adalah yang ada di daftar akses server, sama dengan yang dipakai halaman tautan APRSNETCN.';

  @override
  String get syncContent => 'Yang disinkronkan';

  @override
  String get syncContentHint =>
      'Kalau keduanya mati, sinkron hanya login, tanpa kirim atau tarik apa pun.';

  @override
  String get syncAutoEvery => 'Sinkron otomatis tiap';

  @override
  String syncEveryMin(String n) {
    return '$n menit';
  }

  @override
  String get syncDevicesTitle => 'Perangkat yang login';

  @override
  String get syncDeviceThis => 'Perangkat ini';

  @override
  String get syncDeviceRemove => 'Hapus';

  @override
  String get syncDeviceRemoved =>
      'Dihapus. Perangkat itu perlu login lagi saat sinkron berikutnya.';

  @override
  String get syncBackups => 'Cadangan di awan';

  @override
  String syncBackupsCount(String n) {
    return '$n total';
  }

  @override
  String get syncDeviceHint =>
      'Ini perangkat yang login ke server ini. Kalau dihapus, perangkat itu perlu login lagi saat sinkron berikutnya.';

  @override
  String get syncNoServer => 'Isi dulu alamat server APRSNETCN di atas.';

  @override
  String get acnHttpPort => 'Port HTTP';

  @override
  String updatePkgWelcomeTitle(String v) {
    return 'Selamat datang di $v';
  }

  @override
  String get updatePkgWelcomeBody =>
      'Versi baru sudah terpasang. Paketnya masih ada di folder Unduhan. Simpan untuk perangkat lain, atau hapus untuk mengosongkan ruang.';

  @override
  String get updatePkgInDownloads => 'Di folder Unduhan';

  @override
  String get updatePkgRemember => 'Selalu begitu';

  @override
  String get updatePkgDelete => 'Hapus paket';

  @override
  String get updatePkgKeep => 'Simpan';

  @override
  String get updatePkgKept => 'Paket tetap di folder Unduhan';

  @override
  String get updatePkgSigOk => 'Tanda tangan terverifikasi';

  @override
  String get updatePkgSigBad =>
      'Tanda tangan paket tidak cocok dengan perangkat ini, jadi paketnya dihapus. Unduh lagi dari saluran resmi.';

  @override
  String get updatePkgSigUnknown =>
      'Tanda tangan paket tidak terbaca, jadi paketnya dihapus. Unduh ulang.';

  @override
  String get updatePkgNoFile =>
      'Paket itu tidak ada lagi di folder Unduhan. Unduh ulang.';

  @override
  String get updatePkgAction => 'Paket pembaruan';

  @override
  String get updatePkgAfterUpdate => 'Setelah update';

  @override
  String get updatePkgActionAsk => 'Tanya tiap kali';

  @override
  String get updatePkgActionDelete => 'Hapus otomatis';

  @override
  String get updatePkgActionKeep => 'Selalu simpan';

  @override
  String get updatePkgSigChecking => 'Memeriksa tanda tangan';

  @override
  String get updatePkgSigMismatch =>
      'Tanda tangan tidak cocok dengan perangkat ini';

  @override
  String get updateSigMismatchTitle =>
      'Tanda tangan berbeda - tidak bisa menimpa';

  @override
  String get updateSigMismatchHelp =>
      'APK ini ditandatangani berbeda dari APRSLocus yang terpasang, jadi Android menolak menimpanya. Kunci tanda tangan berubah sejak 2.2.0: jika masih di 2.1.x atau lebih lama, ekspor cadangan dulu, hapus versi lama, lalu pasang APK ini.';

  @override
  String get updateSigGoBackup => 'Cadangkan dulu';

  @override
  String get updatePkgSigUnchecked => 'Tanda tangan tidak terbaca';

  @override
  String connectingChannel(String name) {
    return 'Menghubungkan ke $name';
  }

  @override
  String get updatePkgWhatsNew => 'Yang berubah di versi ini';

  @override
  String get updatePkgWelcomeHello => 'Versi baru sudah terpasang.';

  @override
  String get updatePkgDeleteTitle => 'Simpan pemasang?';

  @override
  String get powerSaveOn => 'Hemat daya aktif';

  @override
  String get powerSaveTurnOff => 'Matikan hemat daya';

  @override
  String get powerSaveNotice => 'Tampilkan di layar';

  @override
  String get msgResend => 'Kirim ulang pesan';

  @override
  String get msgResendTip => 'Dikirim ulang bila tidak ada konfirmasi.';

  @override
  String get msgResendGap => 'Kirim ulang tiap';

  @override
  String get msgResendTimes => 'Jumlah kirim ulang';

  @override
  String msgResendSeconds(String n) {
    return 'Tiap $n dtk';
  }

  @override
  String msgResendCount(String n) {
    return '$n kali';
  }

  @override
  String msgResendPlan(String gap, String max) {
    return 'Dikirim ulang tiap $gap dtk · maks $max';
  }

  @override
  String msgResendWaiting(String s, String done, String max) {
    return 'Kirim ulang dalam $s dtk · $done/$max';
  }

  @override
  String msgResendFailed(String max) {
    return 'Sudah $max× kirim ulang, belum ada konfirmasi';
  }

  @override
  String msgResendOk(String times) {
    return 'Konfirmasi masuk setelah $times× kirim ulang';
  }

  @override
  String get lowBatteryAsk => 'Tanya saat baterai lemah';

  @override
  String get msgResendTapRetry => 'ketuk untuk kirim lagi';

  @override
  String get msgResendNoLink =>
      'Tidak ada tautan aktif, jadi tidak bisa terkirim.';

  @override
  String get msgResendStopped => 'Kirim ulang dibatalkan';

  @override
  String get rigLinkTitle => 'Hamlib (PC)';

  @override
  String get rigLinkLead =>
      'Kontrol frekuensi, mode, dan PTT lewat rigctld. rigctld lokal hanya bisa di Windows / Linux / macOS; ponsel dapat terhubung ke rigctld di PC atau Raspberry Pi pada LAN yang sama.';

  @override
  String get rigConnection => 'Koneksi';

  @override
  String get rigAddr => 'Alamat';

  @override
  String get rigAddrHint => 'Mesin yang menjalankan rigctld';

  @override
  String get rigStatus => 'Status';

  @override
  String get rigFreqMhz => 'Frekuensi (MHz)';

  @override
  String get rigMode => 'Mode';

  @override
  String get rigControl => 'Kontrol';

  @override
  String get rigApply => 'Terapkan ke radio';

  @override
  String get rigPttTest => 'Pancar 3 dtk';

  @override
  String get rigConnectNow => 'Sambungkan';

  @override
  String get rigTxLink => 'Pancar';

  @override
  String get rigKeyTxTitle => 'Tekan PTT saat memancar';

  @override
  String get rigTxMode => 'Mode TX';

  @override
  String get rigTxModeKeep => 'Tetap';

  @override
  String get rigTxFreq => 'Frekuensi pancar';

  @override
  String get rigDaemonCard => 'rigctld di PC ini (khusus desktop)';

  @override
  String get rigDesktopOnlyHint =>
      'Ponsel atau tablet tidak dapat menjalankan rigctld lokal. Isi Koneksi dengan PC atau Raspberry Pi yang menjalankan rigctld di LAN yang sama; pengguna mahir dapat menjalankan rigctld di Termux dan memakai 127.0.0.1.';

  @override
  String get rigDaemonSwitch => 'Jalankan dari APRSLocus';

  @override
  String get rigDaemonReuse => 'Gunakan ulang rigctld yang berjalan';

  @override
  String get rigDaemonReuseHint =>
      'Jika port sudah memiliki rigctld, sambungkan ke sana alih-alih menjalankan proses kedua yang berebut port COM yang sama. Aplikasi lain juga harus memakai port TCP ini.';

  @override
  String get rigDaemonReused => 'Berjalan (digunakan ulang)';

  @override
  String get rigDaemonEnableHint =>
      'Hanya perlu saat diaktifkan: model, port serial, dan baud. Tidak tersedia di ponsel/tablet.';

  @override
  String get rigDaemonModel => 'Nomor model';

  @override
  String get rigDaemonDevice => 'Port serial';

  @override
  String get rigDaemonBaud => 'Baud rate';

  @override
  String get rigDaemonPickModel => 'Pilih model dari daftar';

  @override
  String get rigDaemonNoModels =>
      'Daftar model tidak terbaca: periksa rigctld atau isi nomor manual.';

  @override
  String get rigScanPorts => 'Pindai port serial';

  @override
  String get rigNoPorts => 'Port serial tidak ditemukan; isi manual.';

  @override
  String get rigDaemonPtt => 'Metode PTT';

  @override
  String get rigAdvanced => 'Lanjutan (baud / PTT / port)';

  @override
  String get rigDaemonLog => 'Log rigctld';

  @override
  String get rigDaemonLogEmpty => 'Belum ada output';

  @override
  String get rigDaemonState => 'Status';

  @override
  String get rigDaemonRunning => 'Berjalan';

  @override
  String get rigDaemonStopped => 'Tidak berjalan';

  @override
  String get rigDaemonStarting => 'Memulai…';

  @override
  String get rigDaemonExe => 'Program';

  @override
  String get rigDaemonRestart => 'Mulai ulang rigctld';

  @override
  String get rigDaemonNoBinary =>
      'rigctld tidak ditemukan. Pasang Hamlib, atau pakai alamat di atas.';

  @override
  String get rigDaemonNoModel => 'Isi dulu nomor model.';

  @override
  String get rigDaemonInUse =>
      'Port TCP terpakai, tetapi uji koneksi gagal. Pastikan yang memakai port itu rigctld, atau pilih port lain.';

  @override
  String get rigDaemonExited =>
      'rigctld sempat jalan lalu berhenti. Cek nomor model dan port serial.';

  @override
  String get rigDaemonPortBusy =>
      'Port serial sedang dipakai program lain (port COM Windows bersifat eksklusif). Tutup WSJT-X / flrig / HRD atau program yang memakainya, atau arahkan semuanya ke port TCP rigctld ini.';

  @override
  String get rigDaemonTimeout =>
      'rigctld jalan tetapi portnya tidak bisa dihubungi.';

  @override
  String get rigDaemonFailed => 'rigctld gagal dijalankan.';

  @override
  String get rigDaemonUnsupported =>
      'Platform ini tidak bisa menjalankan rigctld.';

  @override
  String get rigDaemonPort => 'Port';

  @override
  String get ossHamlib => 'Hamlib · kontrol radio';

  @override
  String get ossAllLicenses => 'Lisensi sumber terbuka';

  @override
  String get ossView => 'Lihat';

  @override
  String get ossBundledNote =>
      'Installer Windows menyertakan rigctld dari Hamlib, didistribusikan di bawah GPL-2.0-or-later.';

  @override
  String get onAirTitle => 'On-Air Friends';

  @override
  String get onAirOff => 'Mati';

  @override
  String get onAirNoFreq => 'Frekuensi belum diisi';

  @override
  String get onAirNeedServer => 'Hubungkan server APRS';

  @override
  String onAirFriendCount(String n) {
    return '$n stasiun';
  }

  @override
  String get onAirLead =>
      'Frekuensi pantau ditulis di komentar beacon, jadi terlihat oleh yang menyalakan On-Air Friends.';

  @override
  String get onAirEnable => 'Nyalakan On-Air Friends';

  @override
  String get onAirFreq => 'Frekuensi pantau';

  @override
  String get onAirMode => 'Mode';

  @override
  String get onAirExtra => 'Tambahan';

  @override
  String get onAirExtraHint => 'Antena, daya; boleh kosong';

  @override
  String get onAirLegacyCompat => 'Kompatibilitas versi lama';

  @override
  String get onAirLegacyCompatHint =>
      'Tulis juga segmen OAF: lama agar klien 2.1.5 dan sebelumnya bisa membacanya. Komentar jadi lebih panjang.';

  @override
  String get onAirSave => 'Simpan';

  @override
  String get onAirSaved => 'Tersimpan';

  @override
  String get onAirFreqBad => 'Tulis frekuensi seperti 145.500';

  @override
  String get onAirFriends => 'Stasiun daring';

  @override
  String get onAirEmpty =>
      'Tidak ada yang menyalakan ini dalam 30 menit terakhir.';

  @override
  String get onAirFilterFreq => 'Saring per frekuensi';

  @override
  String get onAirFilterAll => 'Semua';

  @override
  String get onAirQso => 'Atur kontak';

  @override
  String get onAirQsoHint => 'Tulis satu kalimat untuk mengatur kontak';

  @override
  String get onAirQsoSend => 'Kirim';

  @override
  String get onAirQsoSent => 'Terkirim';

  @override
  String get onAirQsoNoLink =>
      'Tautan pesan belum tersambung. Hubungkan satu di halaman Server.';

  @override
  String get onAirTtlNote =>
      'Daring berarti terdengar dalam 30 menit terakhir.';

  @override
  String get satQso => 'QSO satelit';

  @override
  String get satLead =>
      'Sinkronkan efemeris, pilih satelit, dan lintasan berikutnya ikut terkirim.';

  @override
  String get satSync => 'Sinkronkan efemeris';

  @override
  String get satSyncOk => 'Efemeris diperbarui';

  @override
  String get satSyncFail => 'Efemeris gagal diunduh, coba lagi nanti';

  @override
  String get satSatellite => 'Satelit';

  @override
  String get satNextPass => 'Lintasan berikutnya';

  @override
  String satPass(String pass, String el) {
    return '$pass · maks $el°';
  }

  @override
  String get satNoPass => 'Tidak ada lintasan dalam 24 jam';

  @override
  String get satNeedSync => 'Sinkronkan efemeris dulu';

  @override
  String get satEstimate =>
      'Waktu lintasan dihitung dari efemeris dan bisa meleset beberapa menit.';

  @override
  String satFriend(String name, String pass) {
    return '$name $pass';
  }

  @override
  String onAirSameFreq(String n) {
    return '$n di frekuensi sama';
  }

  @override
  String get mapOnlyOnAir => 'Hanya teman On-Air';

  @override
  String get satAddTle => 'Tambah satelit';

  @override
  String get satTlePaste => 'Tempel tiga baris: nama dan dua baris data';

  @override
  String get satTleBad => 'Format TLE salah';

  @override
  String get satDelete => 'Hapus';

  @override
  String get satCustom => 'Kustom';

  @override
  String get featureModeTitle => 'Mode & fitur';

  @override
  String get featureModeDesc =>
      'Mode standar, ringan, lite, dan satelit APRS serta sakelar modul';

  @override
  String get featureModes => 'Mode';

  @override
  String get satMode => 'Mode satelit APRS';

  @override
  String get satModeDesc =>
      'Lintasan, Doppler, dan frekuensi satelit; jalur RF memakai jalur satelit (ARISS default).';

  @override
  String get satModeOpen => 'Buka panel satelit';

  @override
  String get satElevation => 'Elevasi';

  @override
  String get satRange => 'Jarak';

  @override
  String get satRangeRate => 'Laju jarak';

  @override
  String get satUplink => 'Uplink';

  @override
  String get satDownlink => 'Downlink';

  @override
  String get satDoppler => 'Koreksi Doppler';

  @override
  String get satPath => 'Jalur satelit';

  @override
  String get satPathHint =>
      'Dalam mode satelit, jalur RF TNC / audio memakai nilai ini (ARISS untuk ISS APRS).';

  @override
  String get satCopyDown => 'Salin downlink';

  @override
  String get satUseAsOnAir => 'Jadikan frekuensi pantau saya';

  @override
  String get satAos => 'AOS';

  @override
  String get satLos => 'LOS';

  @override
  String get satNoPosition => 'Tunggu posisi untuk menghitung elevasi/azimut.';

  @override
  String get satDopplerHint =>
      'Uplink dikompensasi agar tiba di frekuensi nominal pada satelit; downlink mengikuti frekuensi yang diterima.';

  @override
  String get satCopied => 'Disalin';

  @override
  String get satPoint => 'Arahkan ke satelit';

  @override
  String get satPointHint =>
      'Putar ponsel mengikuti panah; elevasi menunjukkan seberapa tinggi mengangkatnya.';

  @override
  String get satPointNoCompass =>
      'Perangkat ini tidak punya kompas; arah relatif tidak tersedia.';

  @override
  String get satPointBelow =>
      'Satelit di bawah cakrawala; tunggu lintasan berikutnya.';

  @override
  String get satPointTurnRight => 'Putar kanan';

  @override
  String get satPointTurnLeft => 'Putar kiri';

  @override
  String get satPointAligned => 'Sudah searah';

  @override
  String get satPointElev => 'Angkat';

  @override
  String get satPointTarget => 'Azimut target';

  @override
  String get satMini => 'Jendela mini';

  @override
  String get satMiniOn => 'Jendela mini aktif: kirim beacon dari aplikasi lain';

  @override
  String get satMiniOff => 'Jendela mini ditutup';

  @override
  String get satMiniPermission =>
      'Jendela mini butuh izin \"tampil di atas aplikasi lain\"';

  @override
  String get satMiniUnsupported => 'Jendela mini hanya untuk Android';

  @override
  String get satMiniTip =>
      'Saat aktif, jendela kecil melayang di atas aplikasi lain: hitung mundur lintasan, azimut/elevasi, frekuensi terkoreksi Doppler, dan beacon sekali ketuk.';

  @override
  String get satSent => 'Terkirim';

  @override
  String get satCatalog => 'Katalog satelit';

  @override
  String get satPasses => 'Lintasan';

  @override
  String get satFavorites => 'Favorit';

  @override
  String get satFavHint =>
      'Lintasan hanya memindai satelit favorit. Ketuk bintang untuk menambah.';

  @override
  String get satNoFavorites =>
      'Belum ada favorit. Tandai beberapa satelit untuk mengisi daftar lintasan.';

  @override
  String get satFavAprs => 'Tandai satelit APRS';

  @override
  String get sat24h => '24 jam';

  @override
  String get sat48h => '48 jam';

  @override
  String get sat72h => '72 jam';

  @override
  String get satAutoDoppler => 'Doppler otomatis';

  @override
  String get satAutoDopplerHint =>
      'Saat lintasan, kirim downlink terkoreksi Doppler ke radio tiap 2 detik (rigctld).';

  @override
  String get satTransponders => 'Transponder';

  @override
  String get satNoTransponders =>
      'Tidak ada transponder bawaan; isi uplink/downlink secara manual.';

  @override
  String get satApply => 'Terapkan';

  @override
  String get satRigOff =>
      'Radio belum terhubung: sambungkan rigctld di Kontrol radio';

  @override
  String get satHeading => 'Arah';

  @override
  String get satPhonePitch => 'Kemiringan';

  @override
  String get satTone => 'Tone';

  @override
  String get satTune => 'Setel ke radio';

  @override
  String get satLinkNeeded =>
      'Satelit memerlukan tautan RF TNC / audio; tautan saat ini jaringan.';

  @override
  String get satAosNow => 'AOS, satelit muncul!';

  @override
  String get satInPass => 'Sedang lintas';

  @override
  String get satWaitAos => 'Menunggu AOS';

  @override
  String get satPassOver => 'Lintasan selesai';

  @override
  String get onAirModeCustom => 'Kustom';

  @override
  String get onAirModeCustomHint => 'Mode, mis. FM';

  @override
  String get onAirModeBad => 'Mode hanya huruf, angka dan + / .';

  @override
  String get qsyRequest => 'Permintaan QSY';

  @override
  String get qsySetMine => 'Jadikan frekuensi pantau saya';

  @override
  String get qsySetDone => 'Frekuensi pantau telah diatur';

  @override
  String get qsyAuto => 'Mereka meminta QSY otomatis (bisa ditolak)';

  @override
  String get qsyNow => 'Mereka meminta QSY segera';

  @override
  String get qsyManual => 'Mereka meminta QSY manual';

  @override
  String get oobeAdImport => 'Impor dari APRSdroid';

  @override
  String get oobeAdImportHint =>
      'Pernah memakai APRSdroid? Pilih file .aprs hasil ekspornya untuk membawa callsign, SSID, passcode, dan server sekaligus.';

  @override
  String get oobeAdImportOk => 'Profil APRSdroid diimpor';

  @override
  String get oobeAdImportBad => 'Ini bukan profil APRSdroid (pilih file .aprs)';

  @override
  String get oobeAdImportRead => 'Gagal membaca file. Silakan pilih lagi.';

  @override
  String get oobePasscodeAuto => 'Hitung passcode dari callsign';

  @override
  String get oobePasscodeAutoHint =>
      'Passcode APRS-IS dihitung dari callsign dengan aturan publik; tidak perlu mengajukan. Biarkan kosong untuk hanya menerima (-1).';

  @override
  String get oobePasscodeAutoDone => 'Passcode untuk callsign sudah diisi';

  @override
  String get oobeChinaTitle => 'Operator Tiongkok daratan (opsional)';

  @override
  String get oobeChinaDesc =>
      'Jika punya lisensi CRAC, verifikasi di sini. Jika berhasil, data disimpan di halaman Radio dan passcode APRS-IS dibuat serta diisi otomatis. Lewati jika tidak punya sertifikat atau tidak ingin memverifikasi (passcode kosong = hanya menerima).';

  @override
  String get oobeChinaVerify => 'Verifikasi lisensi';

  @override
  String get oobeChinaConsent =>
      'Saya setuju mengirim nama dan nomor sertifikat untuk pencarian ini';

  @override
  String get oobeChinaDone => 'Terverifikasi. Passcode sudah dibuat dan diisi.';

  @override
  String get oobeChinaOtherCall =>
      'Sertifikat terdaftar atas callsign lain; callsign tersebut yang diisi.';

  @override
  String get oobeChinaNeedCall => 'Isi callsign di atas terlebih dahulu.';

  @override
  String get settingsSearch => 'Cari pengaturan';

  @override
  String get settingsSearchEmpty => 'Tidak ada pengaturan yang cocok';

  @override
  String get settingsResults => 'Hasil';

  @override
  String get settingsSectionDaily => 'Radio & koneksi';

  @override
  String get settingsSectionDisplay => 'Tampilan & data';

  @override
  String get settingsSectionFeatures => 'Fitur';

  @override
  String get settingsSectionSystem => 'Sistem & pembaruan';

  @override
  String get settingsSectionSupport => 'Cadangan & bantuan';

  @override
  String get themeDesc => 'Warna · ikon · font';

  @override
  String get oobeChinaPrompt =>
      'Terdeteksi callsign B. Setelah verifikasi lisensi CRAC, aplikasi akan membuat dan mengisi passcode APRS-IS secara otomatis.';

  @override
  String get oobeChinaVerifyFree =>
      'Verifikasi lisensi (passcode dibuat otomatis)';

  @override
  String get oobeChinaSkipHint =>
      'Anda bisa lanjut tanpa verifikasi; passcode kosong berarti hanya menerima.';

  @override
  String get oobeChinaNoService =>
      'Build ini tidak memiliki layanan pencarian lisensi, jadi verifikasi online tidak tersedia. Kosongkan passcode untuk hanya menerima, atau coba lagi nanti di halaman Radio.';

  @override
  String get settingsLayoutTitle => 'Tata letak';

  @override
  String get settingsLayoutList => 'Daftar';

  @override
  String get settingsLayoutClassic => 'Kartu klasik';

  @override
  String get cracPasscodeGenerated => 'Passcode APRS-IS dibuat dari callsign';

  @override
  String get settingsContents => 'Daftar isi';

  @override
  String get msgTxPath => 'Jalur pesan';

  @override
  String get msgTxPathTip =>
      'Pesan langsung, siaran, permintaan posisi, dan ack memakai jalur ini. Beacon posisi/status tetap mengikuti pengaturan transmisi di atas.';

  @override
  String get beaconRateSection => 'Laju beacon';

  @override
  String get beaconContentSection => 'Isi beacon';

  @override
  String get beaconStatusSection => 'Status';

  @override
  String get chatNew => 'Baru';

  @override
  String get chatSearchHint => 'Cari percakapan atau callsign';

  @override
  String get chatNoResult => 'Tidak ada percakapan yang cocok';

  @override
  String get telemetryWaiting => 'Menunggu telemetri';

  @override
  String get telemetryRawOnly =>
      'Belum ada definisi parameter; menampilkan nilai mentah';

  @override
  String get telemetryAnalog => 'Analog';

  @override
  String get telemetryBits => 'Digital';

  @override
  String get telemetryProject => 'Proyek';

  @override
  String get aprsTelemetry => 'Telemetri';

  @override
  String get startTitle => 'Mulai';

  @override
  String get quickTipsTitle => 'Aksi cepat';

  @override
  String get tipMapGestures =>
      'Peta: ketuk stasiun untuk detail, tahan untuk kirim pesan cepat, cubit untuk zoom.';

  @override
  String get tipChatGestures =>
      'Obrolan: geser kiri untuk hapus, tahan untuk kelola, dan + untuk obrolan, siaran, atau grup baru.';

  @override
  String get tipMessageActions =>
      'Pesan: tahan gelembung untuk salin, terjemahkan, atau kirim ulang; ketuk yang gagal untuk mencoba lagi.';

  @override
  String get tipCopyRaw =>
      'Paket / log: tahan baris mana pun untuk menyalin frame asli.';

  @override
  String get tipSettingsSearch =>
      'Pengaturan: gunakan pencarian di atas, atau tombol daftar isi di subhalaman untuk melompat ke bagian.';

  @override
  String get tipBeacon =>
      'Kirim posisi: sambungkan tautan dan dapatkan posisi dulu, lalu tekan tombol kirim di peta atau halaman Pesan.';

  @override
  String get chatEmptyHint =>
      'Gunakan + di kanan atas untuk memulai obrolan, atau pilih yang ada di kiri.';

  @override
  String get chatNoConvHint =>
      'Gunakan + di kanan atas untuk membuat obrolan, siaran, atau grup.';

  @override
  String get codeContributionK10 => 'APRS BLE UV-K10 Pro';

  @override
  String get codeContributionsSource =>
      'Daftar diambil dari repositori GitHub · diperbarui saat daring';

  @override
  String get quickTexts => 'Teks cepat';

  @override
  String get quickTextsHint =>
      'Ketuk untuk langsung kirim, tekan lama untuk mengisi kolom';

  @override
  String get quickTextsEmpty =>
      'Belum ada teks cepat — ketuk Kelola untuk menambah';

  @override
  String get quickTextsManage => 'Kelola teks cepat';

  @override
  String get quickTextsAddHint => 'Masukkan teks cepat (maks. 67 karakter)';

  @override
  String get miniShowItems => 'Item jendela kecil';

  @override
  String get miniShowItemsHint =>
      'Pilih pembacaan di jendela kecil; mode satelit tetap menampilkan hitung mundur dan azimut/elevasi.';

  @override
  String get miniStyle => 'Gaya jendela';

  @override
  String get miniStyleStandard => 'Standar';

  @override
  String get miniStyleCompact => 'Ringkas';

  @override
  String get miniStyleLarge => 'Besar';

  @override
  String get miniBeaconCountdown => 'Hitung mundur TX';

  @override
  String get packetLive => 'Pembaruan langsung';

  @override
  String get packetPaused => 'Pembaruan langsung dijeda';

  @override
  String get packetResume => 'Lanjutkan';

  @override
  String get packetCopyFiltered => 'Salin hasil filter';

  @override
  String get mapSourcesTitle => 'Sumber data peta';

  @override
  String get mapSourcesDesc =>
      'Peta dasar dan ubin berasal dari layanan berikut (peta vektor dirender di klien); berkat mereka stasiun APRS bisa terlihat di peta.';

  @override
  String get osMapSources => 'Sumber peta';

  @override
  String get osMapSourcesDesc =>
      'Amap · Tencent · Baidu · Tianditu · OpenStreetMap · CARTO · Esri · OpenTopoMap';

  @override
  String get tncFramingText => 'Keluaran teks radio (baca langsung)';

  @override
  String get tncFramingTextHint =>
      'Ini bukan TNC: radio mengeluarkan dua baris teks (header + isi) di port PC / GPS dan aplikasi membaca langsung, tanpa AX.25 atau KISS. Hanya terima; paket tetap muncul di peta dan dapat diteruskan lewat gateway.';

  @override
  String get onAirTtlMinutes => 'Rentang waktu (menit)';

  @override
  String get onAirMaxKm => 'Rentang jarak (km, 0 = tanpa batas)';

  @override
  String get onAirRangeHint =>
      'Hanya teman dalam rentang yang ditampilkan; jarak memakai posisi Anda, dan teman tanpa koordinat tidak disaring.';

  @override
  String get gpsAdaptive => 'Perlambat saat diam';

  @override
  String get gpsAdaptiveHint =>
      'Saat lambat atau diam, sampling GPS turun ke 5–15 dtk dan kembali ke interval pilihanmu saat bergerak. Hemat daya dan panas.';

  @override
  String get k10TxSchedule => 'Penjadwalan';

  @override
  String get k10TxScheduleFollow => 'Ikuti timer aplikasi';

  @override
  String get k10TxScheduleIndependent => 'Timer mandiri';

  @override
  String get k10TxInterval => 'Interval mandiri (dtk)';

  @override
  String get k10TxFollowHint =>
      'Mode ikuti: saat aplikasi mengirim beacon otomatis, K10 juga mengirim satu frame via RF; tidak dobel bila aplikasi sudah memakai RF.';

  @override
  String get k10TxIndependentHint =>
      'Mode mandiri: K10 mengirim dengan interval sendiri, tidak bergantung sakelar laporan otomatis aplikasi; interval minimum radio tetap berlaku.';

  @override
  String get k10TxFollowNeedsApp =>
      'Aktifkan laporan otomatis di halaman utama dulu; mode ikuti membutuhkannya.';

  @override
  String get k10TxFollowUseIndependent =>
      'Aplikasi sudah memancar via RF; mode ikuti akan dobel. Pakai timer mandiri atau ganti sumber kirim.';

  @override
  String get k10TxDuplicateRf =>
      'Beacon RF aplikasi aktif; menambah timer mandiri K10 akan dobel. Matikan beacon RF dulu.';

  @override
  String get k10TxMessage => 'Pesan';

  @override
  String get autoPerf => 'Mode performa otomatis';

  @override
  String get autoPerfHint =>
      'Saat frame sering drop, kaca buram dan animasi pulsa dimatikan; pulih lagi setelah frame stabil. Matikan untuk selalu memakai tampilan saat ini.';

  @override
  String get k10GuideTitle => 'Panduan cepat K10 Pro';

  @override
  String get k10GuideConnect => 'Sambungkan radio';

  @override
  String get k10GuideConnectHint =>
      'Aktifkan Bluetooth radio dan tutup aplikasi produsen jika sedang memakai radio. Pindai dan sambungkan K10 Pro di halaman perangkat.';

  @override
  String get k10GuidePrepare => 'Siapkan pesan radio';

  @override
  String get k10GuideReadHint =>
      'Aktifkan Bluetooth pada radio, sambungkan dari aplikasi, lalu ketuk “Baca dari radio”. Jika memakai kabel data, pilih mode pemrograman USB pada radio.';

  @override
  String get k10GuideCallCompare => 'Tanda panggil (aplikasi / radio)';

  @override
  String get k10GuideReceiveHint =>
      'Aktifkan penerimaan APRS pada kanal yang digunakan dan lihat jumlah paket di topologi tautan. Gunakan Bluetooth untuk komunikasi langsung dan USB untuk pengaturan serta riwayat.';

  @override
  String get k10GuideSeparateCalls =>
      'RF memakai tanda panggil dan SSID radio. APRS-IS memakai tanda panggil masuk aplikasi. Minta stasiun lain membalas ke tanda panggil lengkap radio.';

  @override
  String get k10GuideBeaconTitle => 'Kirim posisi dan beacon';

  @override
  String get k10GuideBeaconRadio =>
      'Tunggu posisi GPS radio jika digunakan. Untuk beacon tetap, masukkan lintang, bujur, dan ketinggian. Posisi ponsel juga dapat disinkronkan melalui Bluetooth. Atur interval di radio untuk beacon yang dikirim oleh radio.';

  @override
  String get k10GuideBeaconApp =>
      'Untuk beacon yang dikendalikan aplikasi, atur interval beacon radio ke 0 dan pilih pengatur waktu aplikasi. Kirim beacon secara manual dan pastikan diterima sebelum mengaktifkan transmisi otomatis.';

  @override
  String get k10GuideHistoryHint =>
      'Pilih Kotak masuk, Terkirim, atau Beacon dan laporan, lalu ketuk Baca radio. Riwayat dapat dibaca melalui Bluetooth atau USB dan dilihat secara luring setelah disimpan.';

  @override
  String get k10GuideRelayHint =>
      'Gunakan digipeater luring untuk meneruskan paket pada kanal RF yang sama. Untuk ACK dari aplikasi, matikan balasan otomatis radio dan aktifkan ACK pesan luring.';

  @override
  String get k10GuideGateHint =>
      'Gunakan iGate hanya terima untuk mengunggah paket RF melalui koneksi APRS-IS terverifikasi. Untuk pesan Internet ke stasiun setempat, pilih iGate dua arah dan ikuti petunjuk izin di halaman Perangkat.';

  @override
  String get k10GuideEnableHint =>
      'Selama koneksi ini, pesan biasa dikirim lewat K10 Pro. Laporan posisi memakai rute yang dipilih pada pengaturan posisi.';

  @override
  String get k10GuideTest => 'Kirim pesan uji';

  @override
  String get k10GuideTestHint =>
      'Gunakan frekuensi APRS yang sama pada kedua radio dan aktifkan penerimaan APRS pada radio lawan. Di Pesan, masukkan tanda panggil dan SSID lengkap, lalu kirim teks singkat seperti hello.';

  @override
  String get k10GuidePreamble =>
      'Periksa preambel pada pengaturan APRS radio. Mulailah dengan 300 ms untuk uji pertama.';

  @override
  String get k10GuideNativeReply =>
      'Matikan balasan otomatis radio sebelum mengaktifkan konfirmasi penerimaan dari aplikasi.';

  @override
  String get k10GuideHeader =>
      'Periksa tanda panggil, tujuan, dan jalur pada pengaturan APRS radio.';

  @override
  String get k10GuideUnavailable =>
      'Pemancaran radio tidak tersedia. Periksa status pada halaman perangkat.';

  @override
  String get k10AdvancedTitle => 'Pemancaran, pengulang, dan gerbang lanjutan';

  @override
  String get k10SmsEnable => 'Aktifkan pesan radio untuk koneksi ini';

  @override
  String get k10SmsRoute => 'Kirim melalui RF K10 Pro';

  @override
  String get k10SmsReady => 'Pesan radio siap';

  @override
  String get k10SmsSetupHint =>
      'Buka panduan untuk memeriksa koneksi dan pengaturan pesan radio.';

  @override
  String get k10SmsBytesHint =>
      'Pesan radio memiliki batas bita. Pendekkan isi atau jalur pengulang.';

  @override
  String get k10SmsInvalid =>
      'Periksa tanda panggil lengkap penerima dan format pesan.';

  @override
  String get k10SmsQueued => 'Dalam antrean untuk dipancarkan';

  @override
  String get k10SmsAck => 'Dikonfirmasi oleh penerima';

  @override
  String get k10SmsRouteChanged =>
      'Rute pengiriman berubah. Periksa lalu kirim lagi.';

  @override
  String get k10TopoTitle => 'Topologi sambungan K10 Pro';

  @override
  String get k10TopoBle => 'Bluetooth tersambung';

  @override
  String get k10TopoUsb => 'USB tersambung · Pengaturan dan riwayat';

  @override
  String get k10TopoRf => 'Stasiun RF sekitar';

  @override
  String get k10TopoReceiving => 'Penerimaan langsung siap';

  @override
  String get k10TopoActivity => 'Aktivitas sambungan';

  @override
  String get k10TopoRx => 'Paket asli diterima';

  @override
  String get k10TopoTx => 'Pemancaran diterima radio';

  @override
  String get k10TopoQueue => 'Antrean pengiriman';

  @override
  String get k10TopoSubmitting => 'Mengirim permintaan ke radio';

  @override
  String get k10TopoLastSms => 'Pesan radio terakhir';

  @override
  String get k10InteropTitle => 'Integrasi K10';

  @override
  String get k10InteropMode => 'Siapa yang beacon';

  @override
  String get k10ModeRadio => 'Radio memancar (disarankan)';

  @override
  String get k10ModeApp => 'Timer aplikasi (eksperimental)';

  @override
  String get k10AutoFeed => 'Sinkron posisi otomatis';

  @override
  String get k10AutoFeedHint =>
      'Saat terhubung, posisi ponsel dikirim ke radio tiap 30 dtk (layar radio menampilkan titik); beacon tetap memakai interval radio.';

  @override
  String get k10AppModeHint =>
      'Aplikasi menjadwalkan dan menyusun paket. K10 memancarkan paket tersebut. Atur interval suar radio ke 0.';

  @override
  String get rfRelayTitle => 'Relai RF dan umpan balik';

  @override
  String get rfRelayHint =>
      'TNC, audio/WLAN dan K10 memakai aturan relai yang sama. Pilih satu tautan RF. Downlink memakai iGate dua arah yang ada; aktifkan relai kembali setelah terputus.';

  @override
  String get rfK10Arm => 'Izinkan relai dan iGate bersama pada koneksi ini';

  @override
  String get rfK10Hint =>
      'Penerusan K10 memerlukan mode aplikasi dan pengaturan radio yang baru dibaca. Atur interval beacon radio ke 0, lalu ikuti petunjuk izin.';

  @override
  String get k10RfExtensionsHint =>
      'Ekstensi RF berlaku untuk koneksi ini. Pesan Internet ke RF memerlukan iGate dua arah global dan memakai tanda panggil radio di RF. Digipeater memakai frame AX.25 asli.';

  @override
  String get k10RfDigi => 'Digipeater (RF → RF)';

  @override
  String get k10RfWideLimit => 'Kelas WIDE maksimum n';

  @override
  String get k10RfWideHint =>
      'Bawaan hanya WIDE1-1. WIDE2 hingga WIDE7 tersedia; naikkan batas hanya sesuai rencana digipeater APRS setempat agar kanal tidak padat.';

  @override
  String get k10RfGate => 'Downlink iGate (APRS-IS → RF)';

  @override
  String get k10RfAllowlist =>
      'Daftar tanda panggil posisi yang diizinkan (pisahkan koma; kirim untuk menerapkan)';

  @override
  String get k10RfAutoAck => 'ACK RF otomatis';

  @override
  String get k10RfBeaconFeedback => 'Umpan balik penerimaan beacon RF';

  @override
  String get k10RfWaitIngress => 'Menunggu penerimaan RF (120 dtk)';

  @override
  String get k10RfIngress => 'Penerimaan oleh iGate RF terdeteksi';

  @override
  String get k10RfNoIngress =>
      'Tidak ada penerimaan RF teramati (bukan bukti TX gagal)';

  @override
  String get k10RfWaitAck => 'Menunggu ACK pesan (5 mnt)';

  @override
  String get k10RfAck => 'ACK pesan diterima';

  @override
  String get k10RfRej => 'REJ pesan diterima';

  @override
  String get k10RfNoAck =>
      'ACK tidak teramati (bukan bukti pesan gagal dikirim)';

  @override
  String get k10RfTxAccepted =>
      'Tautan menerima permintaan TX (bukan konfirmasi pesan sampai)';

  @override
  String get k10RfTxUnconfirmed =>
      'TX belum terkonfirmasi; periksa radio dan koneksi';

  @override
  String get rfDigiConfirmTitle => 'Aktifkan relay RF?';

  @override
  String get rfDigiConfirmBody =>
      'Paket stasiun lain akan dipancarkan ulang via RF dan memakai kanal lokal. Pastikan legal dan sesuai lisensi Anda. Hanya untuk koneksi ini.';

  @override
  String get rfForwardCallsHint =>
      'mis. N0CALL, BG7LZQ-9 (kosong = tanpa beacon downlink)';

  @override
  String get rfBlockMode => 'Pindah ke mode Timer aplikasi dulu';

  @override
  String get rfBlockLink => 'Hubungkan radio dulu';

  @override
  String get rfBlockConsent => 'Izin pancar RF belum ada';

  @override
  String get rfBlockNoSnapshot => 'Baca konfigurasi di pengaturan APRS dulu';

  @override
  String get rfBlockFirmware =>
      'Memerlukan firmware Tiongkok 8.01 mulai 8.01.49 atau firmware Inggris 8.02';

  @override
  String get rfBlockStale => 'Konfigurasi kedaluwarsa, baca ulang';

  @override
  String get rfBlockInterval => 'Setel interval beacon radio ke 0';

  @override
  String get rfBlockCall => 'Atur tanda panggil dan SSID yang valid di radio';

  @override
  String get rfBlockUncertain =>
      'Respons pancar radio habis waktu. Baca ulang pengaturan APRS radio untuk memeriksa sambungan.';

  @override
  String get clockMode => 'Mode jam';

  @override
  String get clockModeDesc => 'Tampilan lanskap: tanda panggil, UTC, propagasi';

  @override
  String get clockLayout => 'Tata letak';

  @override
  String get clockLayoutClassic => 'Kolom klasik';

  @override
  String get clockLayoutMinimal => 'Minimal besar';

  @override
  String get clockLayoutRetro => 'Panel retro';

  @override
  String get clockStyle => 'Gaya';

  @override
  String get clockStyleDark => 'Luar angkasa';

  @override
  String get clockStyleAmber => 'Amber CRT';

  @override
  String get clockShowSeconds => 'Tampilkan detik';

  @override
  String get clockShowLocal => 'Waktu lokal';

  @override
  String get clockShowDate => 'Tampilkan tanggal';

  @override
  String get clockShowGrid => 'Tampilkan grid';

  @override
  String get clockShowBands => 'Kondisi band';

  @override
  String get clockShowStats => 'Statistik paket';

  @override
  String get clockApply => 'Terapkan';

  @override
  String get clockLayoutHamclock => 'Papan HamClock';

  @override
  String get clockBoardMode => 'Mode papan';

  @override
  String get clockBoardStandard => 'Standar';

  @override
  String get clockBoardContest => 'Kontes';

  @override
  String get clockBoardPropagation => 'Propagasi';

  @override
  String get viewOnAprsTv => 'Lihat di APRS.tv';

  @override
  String get viewOnOtherMaps => 'Lihat di peta lain';

  @override
  String get mapGoogle => 'Google Maps';

  @override
  String get mapOsm => 'OpenStreetMap';

  @override
  String get mapAmap => 'AMap';

  @override
  String get mapBaidu => 'Baidu Maps';

  @override
  String get featureLight => 'Mode ringan';

  @override
  String get featureLightDesc =>
      'Peta tetap tampil dengan tab yang lebih ringkas; tanpa panel geser, lapisan mengambang, atau navigasi mengambang.';

  @override
  String get featureLightBlocks =>
      'Di mode ringan modul nonaktif; kembali ke mode standar atau klasik untuk memilihnya.';

  @override
  String get mapTools => 'Alat peta';

  @override
  String get trackGroup => 'Grup trek';

  @override
  String get onAirShowFriends => 'Tampilkan On-Air Friends';

  @override
  String get onAirShowFriendsHint =>
      'Ini hanya menyembunyikan baris On-Air Friends di peta; pengaturan mendengarkan dan pengiriman tidak berubah.';

  @override
  String get aprsStatusInterval => 'Interval unggah paket status';

  @override
  String get aprsStatusIntervalHint =>
      '0 = tidak mengunggah ulang setelah terhubung; paket status pendaftaran (versi dan platform) tetap dikirim saat terhubung.';

  @override
  String get stationSourceFilter => 'Sumber data';

  @override
  String get stationTimeRange => 'Rentang waktu';

  @override
  String get boxProtocolTitle => 'Dokumen protokol BOX';

  @override
  String get boxProtocolHint =>
      'Protokol baris serial / Bluetooth: perintah, kunci konfigurasi, event, dan contoh';

  @override
  String get boxProtocolOpen => 'Buka dokumen protokol';

  @override
  String get propagationLayer => 'Prakiraan propagasi';

  @override
  String get propagationGrayline => 'Garis abu-abu';

  @override
  String get k10SetupChoose => 'Apa yang ingin Anda lakukan dengan radio?';

  @override
  String get k10SetupAllFeatures =>
      'Semua fungsi · Pesan, repeater, dan beacon';

  @override
  String get k10SetupFirstSteps =>
      'Aktifkan Bluetooth pada radio dan sambungkan K10 Pro. Gunakan frekuensi APRS yang sama pada kedua radio. Tinjau perubahan, terapkan konfigurasi, lalu tunggu sambungan ulang jika diperlukan. Kirim pesan uji ke tanda panggilan lengkap stasiun lain dan lihat paket, antrean, serta balasan di topologi tautan.';

  @override
  String get k10SetupHowItWorks => 'Cara memakai tiap fungsi';

  @override
  String get k10TopoReady => 'Siap';

  @override
  String get k10SetupAllFeaturesHint =>
      'Gunakan pesan radio, balasan otomatis, pengulang digital, dan beacon posisi manual secara bersamaan. Pengulangan mengikuti aturan jalur yang berlaku. Beacon terjadwal dan iGate dua arah dapat diaktifkan terpisah.';

  @override
  String get k10SetupReceive => 'Lihat stasiun sekitar';

  @override
  String get k10SetupMessages => 'Kirim pesan radio dari ponsel';

  @override
  String get k10SetupRadioBeacon => 'Biarkan radio mengirim posisi';

  @override
  String get k10SetupAppBeacon => 'Kirim posisi dari aplikasi';

  @override
  String get k10SetupDigi => 'Teruskan paket tanpa internet';

  @override
  String get k10SetupAck => 'Kirim tanda terima pesan radio otomatis';

  @override
  String get k10SetupReceiveGate => 'Gateway satu arah · Radio ke internet';

  @override
  String get k10SetupTwoWay => 'Gateway dua arah · Termasuk pesan lokal';

  @override
  String get k10SetupUsb => 'Pemrograman USB dan riwayat';

  @override
  String get k10SetupConfigure => 'Siapkan mode ini';

  @override
  String get k10SetupReview => 'Tinjau perubahan konfigurasi';

  @override
  String k10SetupTakeover(String source) {
    return 'Sumber radio untuk penerusan dan gateway akan beralih dari $source ke K10 Pro.';
  }

  @override
  String get k10SetupRestartHint =>
      'Radio akan diminta memulai ulang. Biarkan menyala hingga Bluetooth tersambung kembali dan aplikasi memverifikasi pengaturan.';

  @override
  String get k10SetupNoWrite =>
      'Hanya pengaturan aplikasi yang diperlukan. Radio dapat tetap tersambung.';

  @override
  String get k10SetupConnectionHint =>
      'Aktifkan Bluetooth radio dan tutup aplikasi pabrikan jika terhubung. Cari dan pilih radio dengan nama saat ini.';

  @override
  String get k10SetupBluetoothPermission =>
      'Izinkan APRSLocus mencari dan menyambungkan perangkat Bluetooth.';

  @override
  String get k10SetupNetworkHint =>
      'Mode ini memerlukan login APRS-IS terverifikasi. Isi server dan kredensial di pengaturan koneksi, lalu sambungkan dan tunggu verifikasi.';

  @override
  String get k10SetupWaiting =>
      'Menunggu Bluetooth tersambung kembali setelah radio dimulai ulang…';

  @override
  String get k10SetupVerifying => 'Membaca ulang pengaturan radio…';

  @override
  String get k10SetupReconnectFailed =>
      'Pengaturan disimpan. Bluetooth belum tersambung dalam batas waktu. Sambungkan dan baca ulang saat radio kembali ke layar utama.';

  @override
  String get k10SetupVerifyFailed =>
      'Radio diminta memulai ulang, tetapi pengaturannya belum dapat diverifikasi. Periksa sambungan Bluetooth dan ketuk “Baca dari radio”.';

  @override
  String get k10SetupConsent =>
      'Selesaikan persetujuan yang diperlukan sebelum menerapkan mode ini.';

  @override
  String get k10SetupIdentity => 'Tanda panggil dan SSID radio';

  @override
  String get k10SetupIdentityHint =>
      'Kosongkan untuk menggunakan nilai radio tersimpan. Masukkan tanda panggil terpisah dari SSID (0 hingga 15).';

  @override
  String get k10SetupUseStoredFix => 'Gunakan posisi tetap tersimpan di radio';

  @override
  String get k10SetupApplied =>
      'Mode diterapkan. Buka topologi untuk melihat koneksi dan jumlah paket.';

  @override
  String get k10SetupLive => 'Rute terkonfigurasi';

  @override
  String get k10SetupPreview => 'Pratinjau rute';

  @override
  String get k10SetupManual => 'Kirim secara manual';

  @override
  String get k10SetupSendBeacon => 'Kirim satu suar posisi';

  @override
  String get k10SetupAppBeaconHint =>
      'Kirim posisi aplikasi saat ini melalui radio. Kirim sekali atau aktifkan pewaktu aplikasi. Pewaktu suar radio akan dinonaktifkan.';

  @override
  String get k10SetupDigiHint =>
      'Teruskan paket yang memenuhi aturan pada frekuensi APRS yang sama. Stasiun pengirim perlu jalur seperti WIDE1-1. Biarkan Bluetooth tersambung.';

  @override
  String get k10SetupAckHint =>
      'Aplikasi mengirim ACK lewat radio untuk pesan ber-ID yang ditujukan ke tanda panggil lengkap radio. Balasan otomatis radio dinonaktifkan.';

  @override
  String get k10SetupReceiveGateHint =>
      'Unggah paket yang memenuhi aturan dari radio melalui koneksi APRS-IS terverifikasi.';

  @override
  String get k10SetupTwoWayHint =>
      'Unggah paket radio yang memenuhi aturan. Pesan internet dapat dikirim lewat radio ke stasiun lokal yang baru terdengar sesuai aturan gateway.';

  @override
  String get k10SetupReplacesRoles =>
      'Ini mengalihkan tugas K10 Pro dan memulihkan rute aplikasi yang sebelumnya diambil alih.';

  @override
  String get k10SetupGateShared =>
      'Tautan radio lain yang terhubung juga dapat mengunggah sesuai aturan gateway aplikasi.';
  @override
  String get gpsDebug => "Debug GPS";

  @override
  String get gpsDebugDesc => "Merekam posisi mentah dan keputusan filter untuk mendiagnosis pergeseran atau tidak ada sinyal";

  @override
  String get gpsDebugRecord => "Rekam data terperinci";

  @override
  String get gpsDebugHint => "Saat aktif, merekam setiap posisi mentah, perubahan status, serta keputusan posisi kasar, lompatan, dan diam; menyimpan hingga 2.000 entri selama sesi ini dan siap disalin atau diekspor.";

  @override
  String get gpsDebugOpen => "Buka catatan debug GPS";

  @override
  String get gpsDebugTitle => "Catatan debug GPS";

  @override
  String get gpsDebugLive => "Status lokasi saat ini";

  @override
  String get gpsDebugService => "Layanan lokasi";

  @override
  String get gpsDebugRunning => "Berjalan";

  @override
  String get gpsDebugStopped => "Tidak berjalan";

  @override
  String gpsDebugCounts(String raw, String accepted, String ignored, String track) => "Mentah $raw · Diterima $accepted · Diabaikan $ignored · Track $track";

  @override
  String get gpsDebugEmpty => "Belum ada catatan. Nyalakan sakelar di atas dan tunggu posisi, atau coba berpindah aplikasi dan periksa layanan lokasi.";

  @override
  String get gpsDebugOff => "Perekaman nonaktif; nyalakan sakelar di atas untuk memulai.";

  @override
  String get gpsDebugCheck => "Periksa layanan lokasi";

  @override
  String get gpsDebugPrivacy => "Hanya disimpan di memori perangkat ini; tidak pernah diunggah atau ditulis ke basis data. Mematikan sakelar menghentikan perekaman; menghapus catatan atau keluar dari aplikasi akan menghapusnya. Berisi lintang/bujur, akurasi, kecepatan, dan satelit; periksa penerimanya sebelum menyalin atau membagikan.";

  @override
  String get beaconIncludePressure => "Tekanan";

  @override
  String get beaconPressureHint => "Pembacaan barometer Android (hPa). Saat aktif, komentar beacon menambahkan BARO=1013.2hPa; tanpa sensor atau pembacaan tidak dikirim.";

  @override
  String get themePresetNewYear => "Tahun Baru";

  @override
  String get propSectionTitle => "Lapisan tambahan";

  @override
  String get propVhfLayer => "Propagasi VHF/UHF";

  @override
  String get propHfLayer => "Garis abu HF";

  @override
  String get propModeRx => "Terima";

  @override
  String get propModeTx => "Kirim";

  @override
  String get propLegendRxTitle => "Daya TX lawan";

  @override
  String get propLegendTxTitle => "Margin RX";

  @override
  String get propLegendHfTitle => "Propagasi HF";

  @override
  String get propConfigTitle => "Parameter propagasi";

  @override
  String get propTxPower => "Daya TX";

  @override
  String get propRxTiers => "Tingkat daya terima (W)";

  @override
  String get propTabBasic => "Dasar";

  @override
  String get propTabAdvanced => "Lanjutan";

  @override
  String get propFrequency => "Frekuensi (MHz)";

  @override
  String get propTxHeight => "Antena lokal (m)";

  @override
  String get propRxHeight => "Antena lawan (m)";

  @override
  String get propTxGain => "Gain lokal (dBi)";

  @override
  String get propRxGain => "Gain lawan (dBi)";

  @override
  String get propCableLoss => "Rugi kabel (dB)";

  @override
  String get propRxSensitivity => "Sensitivitas RX (dBm)";

  @override
  String get propNoiseEnv => "Derau lingkungan";

  @override
  String get propNoiseQuietRural => "Pedesaan sunyi";

  @override
  String get propNoiseRural => "Pedesaan";

  @override
  String get propNoiseSuburban => "Pinggiran kota";

  @override
  String get propNoiseUrban => "Perkotaan";

  @override
  String get propRadius => "Radius";

  @override
  String get propOpacity => "Opasitas";

  @override
  String get propPalette => "Palet";

  @override
  String get propPaletteStandard => "Standar";

  @override
  String get propPaletteColorblind => "Ramah buta warna";

  @override
  String get propResetDefaults => "Reset";

  @override
  String get propTropoSub => "Sub-refraksi";

  @override
  String get propTropoStd => "Standar";

  @override
  String get propTropoSuper => "Super-refraksi";

  @override
  String get propTropoDuct => "Ducting";

  @override
  String get propWeatherStdHint => "Atmosfer standar";

  @override
  String get propErrDemOffline => "Tanpa ubin DEM";

  @override
  String get propErrDemLoad => "Gagal muat DEM";

  @override
  String get propRetry => "Coba lagi";

  @override
  String get propInspectLoss => "Rugi";

  @override
  String get propInspectRx => "Level";

  @override
  String get propInspectReqTx => "TX perlu";

  @override
  String get propApply => "Terapkan";
  @override
  String get propAntennaLength => 'Panjang antena (cm)';
  @override
  String get propStationElevation => 'Elevasi stasiun (m)';
  @override
  String get propAuto => 'Otomatis';
  @override
  String get propElevSourceGps => 'GPS';
  @override
  String get propElevSourceDem => 'DEM';

  @override
  String get propInvalidRange => "Di luar rentang";

  @override
  String get propInvalidTiers => "Tingkat harus naik";

}
