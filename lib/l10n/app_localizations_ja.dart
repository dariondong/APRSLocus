// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'APRSlocus';

  @override
  String get ok => 'OK';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get confirm => '確認';

  @override
  String get back => '戻る';

  @override
  String get next => '次へ';

  @override
  String get finish => '完了して接続';

  @override
  String get previous => '前へ';

  @override
  String get search => '検索';

  @override
  String get settings => '設定';

  @override
  String get greetMorning => 'おはようございます、';

  @override
  String get greetNoon => 'こんにちは、';

  @override
  String get greetAfternoon => 'こんにちは、';

  @override
  String get greetEvening => 'こんばんは、';

  @override
  String get greetNight => '夜分遅くに、';

  @override
  String get about => 'アプリについて';

  @override
  String get logout => '終了';

  @override
  String get retry => '再試行';

  @override
  String get all => 'すべて';

  @override
  String get online => 'オンライン';

  @override
  String get offline => 'オフライン';

  @override
  String get moving => '移動中';

  @override
  String get emergency => '緊急';

  @override
  String get fixed => '固定';

  @override
  String get infrastructure => 'デジピーター';

  @override
  String get weather => '気象';

  @override
  String get fmo => 'FMO';

  @override
  String get mobile => '車載';

  @override
  String get favorite => 'お気に入り';

  @override
  String get grid => 'グリッド';

  @override
  String get callsign => 'コールサイン';

  @override
  String get speed => '速度';

  @override
  String get altitude => '高度';

  @override
  String get course => 'コース';

  @override
  String get distance => '距離';

  @override
  String get bearing => '方位角';

  @override
  String get lastSeen => '最終受信';

  @override
  String get latitude => '緯度';

  @override
  String get longitude => '経度';

  @override
  String get station => '局';

  @override
  String get stations => '局';

  @override
  String get messages => 'メッセージ';

  @override
  String get packets => 'パケット';

  @override
  String get map => '地図';

  @override
  String get home => 'ホーム';

  @override
  String get connection => '接続';

  @override
  String get connected => '接続済み';

  @override
  String get disconnected => '未接続';

  @override
  String get connecting => '接続中';

  @override
  String get reconnect => '再接続';

  @override
  String get server => 'サーバー';

  @override
  String get port => 'ポート';

  @override
  String get passcode => 'Passcode';

  @override
  String get beacon => '位置ビーコン';

  @override
  String get beaconInterval => '送信間隔(秒)';

  @override
  String get nextBeacon => '次回送信';

  @override
  String get beaconsSent => 'ビーコン送信回数';

  @override
  String get symCatVehicles => '車両 / 交通';

  @override
  String get symCatBuildings => '建物 / 施設';

  @override
  String get symCatNature => '気象 / 自然';

  @override
  String get symCatAirWater => '航空 / 水上';

  @override
  String get symCatComms => '通信 / その他';

  @override
  String get homeBadgeLabel => 'ホーム表示バッジ';

  @override
  String get homeBadgePickTitle => 'ホーム表示バッジを選択';

  @override
  String get homeBadgePickDesc => '獲得済みのバッジから 1 つ選び、ホームに常時表示します';

  @override
  String get simLocationHint => 'シミュレーション位置を使用（GPS 不要）';

  @override
  String get speedTierRules => '速度別ルール';

  @override
  String get restoreDefaults => '既定に戻す';

  @override
  String get speedTierDesc =>
      '速度が上がるほど送信頻度も上がります。各段ごとに間隔とアイコンを設定できます（空欄＝マイシンボル）。';

  @override
  String get speedTierShortIntervalWarn =>
      '間隔を 60 秒未満にするとサーバー負荷が大きく増えます。60 秒以上を推奨します。';

  @override
  String get addSpeedTier => '速度段を追加';

  @override
  String get maxSpeedTiers => '速度段は最大 5 個まで';

  @override
  String get iconDefaultMySymbol => 'アイコン · 既定（マイシンボル）';

  @override
  String iconNamed(String name) {
    return 'アイコン · $name';
  }

  @override
  String everyNSeconds(String sec) {
    return '$sec 秒ごと';
  }

  @override
  String get tierIdleTitle => '編集 · 停止/低速段';

  @override
  String get tierSpeedTitle => '編集 · 速度段';

  @override
  String get minSpeedKmh => '最低速度 (km/h)';

  @override
  String get intervalSeconds => '送信間隔 (秒)';

  @override
  String get idleTierDesc => '最初の移動段未満の速度はすべてこの段で送信します';

  @override
  String get intervalLabel => '間隔';

  @override
  String get unitSeconds => '秒';

  @override
  String get pickBeaconIconDesc => 'ビーコンアイコンを選択 · 「既定」＝マイシンボルを使用';

  @override
  String get defaultLabel => '既定';

  @override
  String get deleteThisTier => 'この段を削除';

  @override
  String get idleTierNotDeletable => '停止段は削除できません';

  @override
  String get errMinSpeedInt => '最低速度は 1 以上の整数で入力してください';

  @override
  String get errIntervalInt => '送信間隔は 5 秒以上の整数で入力してください';

  @override
  String get errTierDuplicate => 'この速度段は既に存在します。速度値は重複しないようにしてください';

  @override
  String get wsUrlOptional => 'WebSocket URL（任意）';

  @override
  String get countryUnrestricted => '国/地域を未選択 · 制限なし（すべての局を受信）';

  @override
  String get weatherWidget => '天気ウィジェット';

  @override
  String get groupChatLabel => 'グループチャット';

  @override
  String nItems(String n) {
    return '$n 件';
  }

  @override
  String nMessages(String n) {
    return '$n 件';
  }

  @override
  String confirmDeleteMessages(String n) {
    return 'チャット履歴 $n 件をすべて削除しますか？この操作は取り消せません。';
  }

  @override
  String get weatherSimFollowLive => 'リアルタイムに追従';

  @override
  String get wxClear => '晴れ';

  @override
  String get wxCloudy => '曇り';

  @override
  String get wxOvercast => '本曇り';

  @override
  String get wxLightRain => '小雨';

  @override
  String get wxModerateRain => '雨';

  @override
  String get wxHeavyRain => '大雨';

  @override
  String get wxStormRain => '豪雨';

  @override
  String get wxThunder => '雷雨';

  @override
  String get wxSnow => '雪';

  @override
  String get wxFog => '霧';

  @override
  String get weatherSimTitle => '天気シミュレーション（背景/演出/アドバイスのプレビュー）';

  @override
  String get weatherSimDesc =>
      '選択後、上部バーの天気カプセルをタップするとプレビューできます。「リアルタイムに追従」で実際の天気に戻ります';

  @override
  String get restartWizardConfirm =>
      '初回起動ウィザードを再開します。コールサインや受信地域などを再設定できます。\n現在の設定は失われません。ウィザード完了後もそのままご利用いただけます。';

  @override
  String get restartWizardButton => '再実行';

  @override
  String get pasteAprsPacketHint =>
      '生の APRS パケットを貼り付けてください。例：\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>テスト局';

  @override
  String beaconsSentCount(String n) {
    return '$n 回';
  }

  @override
  String get myBadgesAndAchievements => 'マイバッジと実績';

  @override
  String get quitApp => 'アプリを終了';

  @override
  String get quitAppDesc => '終了すると APRSlocus は位置送信とバックグラウンド受信を停止し、プロセスを終了します。';

  @override
  String get symCar => '自動車';

  @override
  String get openInBrowser => 'ブラウザで開く';

  @override
  String get badgeWall => 'バッジ一覧';

  @override
  String get achievementWall => '実績一覧';

  @override
  String get mapTypeCartoPositron => 'Carto Positron（軽量ベクター）';

  @override
  String get mapTypeCarto => 'Carto ライト';

  @override
  String get mapTypeCartoDark => 'Carto ダーク';

  @override
  String get mapTypeCartoVoyager => 'Carto Voyager';

  @override
  String get mapTypeOsm => 'OSM 標準';

  @override
  String get mapTypeOsmHot => 'OSM 人道';

  @override
  String get mapTypeOpenTopo => 'OpenTopo 地形';

  @override
  String get terrainGroup => '地形';

  @override
  String get mapTypeEsriTopo => 'Esri 地形(等高線)';

  @override
  String get mapTypeEsriRelief => 'Esri 陰影起伏';

  @override
  String get mapTypeEsriHillshade => 'Esri 陰影';

  @override
  String get tiandituGroup => '天地図';

  @override
  String get mapTypeTianditu => '天地図 ベクター';

  @override
  String get mapTypeTiandituImg => '天地図 衛星写真';

  @override
  String get mapTypeTiandituTer => '天地図 地形';

  @override
  String get mapTypeEsriStreet => 'Esri ストリート';

  @override
  String get mapTypeEsriSat => 'Esri 航空写真';

  @override
  String get simulatedKeepAlive => 'シミュレーション位置 · バックグラウンド維持';

  @override
  String get symCatEmergency => '緊急対応';

  @override
  String get symSmallAircraft => '小型機';

  @override
  String myPositionSet(String grid) {
    return '現在地を設定しました。グリッド $grid';
  }

  @override
  String get tierIdleShort => '停止/低速';

  @override
  String get symHouse => '住宅';

  @override
  String get symPerson => '人物';

  @override
  String get symTruck => 'トラック';

  @override
  String get symBicycle => '自転車';

  @override
  String get symRv => 'キャンピングカー';

  @override
  String get symWxStation => '気象観測局';

  @override
  String get symPolice => '警察署';

  @override
  String get symMotorcycle => 'オートバイ';

  @override
  String get symSemi => 'セミトレーラー';

  @override
  String get symVan => 'バン';

  @override
  String get symJeep => 'ジープ';

  @override
  String get symBus => 'バス';

  @override
  String get symTruckStop => 'トラックステーション';

  @override
  String get symTrain => '列車';

  @override
  String get symFireTruck => '消防車';

  @override
  String get symPoliceCar => 'パトカー';

  @override
  String get symSnowmobile => 'スノーモービル';

  @override
  String get symYagi => '八木アンテナ';

  @override
  String get symHospital => '病院';

  @override
  String get symAmbulance => '救急車';

  @override
  String get symFireStation => '消防署';

  @override
  String get symSchool => '学校';

  @override
  String get symMotel => 'モーテル';

  @override
  String get symHotel => 'ホテル';

  @override
  String get symLaptop => 'ノートPC';

  @override
  String get symPostOffice => '郵便局';

  @override
  String get symWeather => '気象';

  @override
  String get symWater => '給水所';

  @override
  String get symHurricane => 'ハリケーン';

  @override
  String get symHorse => '乗馬';

  @override
  String get symDog => '犬';

  @override
  String get symCamping => 'キャンプ';

  @override
  String get symShelter => '避難所';

  @override
  String get symRedCross => '赤十字';

  @override
  String get symFireAlarm => '火災報知';

  @override
  String get symEmergCenter => '緊急対策本部';

  @override
  String get symCmdCenter => '指揮所';

  @override
  String get symHandicap => '身体障害者';

  @override
  String get symBigAircraft => '大型機';

  @override
  String get symGlider => 'グライダー';

  @override
  String get symBalloon => '気球';

  @override
  String get symShip => '船舶';

  @override
  String get symSailboat => 'ヨット';

  @override
  String get symMobileSat => '移動衛星';

  @override
  String get symSatAntenna => '衛星アンテナ';

  @override
  String get symDigi => 'デジピーター';

  @override
  String get symDigiTower => '中継タワー';

  @override
  String get symMicE => 'Mic-E 中継';

  @override
  String get symNode => 'ノード';

  @override
  String get symDxCluster => 'DX クラスタ';

  @override
  String get symHfGateway => 'HF ゲートウェイ';

  @override
  String get symFileServer => 'ファイルサーバー';

  @override
  String get symTelephone => '電話';

  @override
  String get symGrid => 'グリッド';

  @override
  String get symXUnix => 'X/Unix';

  @override
  String get symFmoStation => 'FMO 局';

  @override
  String get filter => '受信範囲フィルター';

  @override
  String get filterRadius => 'フィルター半径 (km)';

  @override
  String get maxStations => '最大局数';

  @override
  String get receiveFilter => '受信コールサイン絞り込み';

  @override
  String get receiveCountries => '国・地域';

  @override
  String get receiveOthers => 'その他の局';

  @override
  String get darkMode => 'ダークモード';

  @override
  String get themeColor => 'テーマカラー';

  @override
  String get language => '言語';

  @override
  String get languageSystem => 'システムに従う';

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
  String get languageEs => 'スペイン語';

  @override
  String get displaySettings => '表示設定';

  @override
  String get uiScale => 'UI 拡大率';

  @override
  String get reloadUi => 'UI を再読み込み';

  @override
  String get reloadDone => '再読み込みしました';

  @override
  String get mapType => '地図の種類';

  @override
  String get customMapTitle => 'カスタム地図';

  @override
  String get customMapLibrary => 'カスタム地図を管理';

  @override
  String get customMapImportImages => 'QR コード画像を一括取り込み';

  @override
  String get customMapLibraryEmpty => '地図を追加するか、QR コードを読み取るか、画像を選択してください。';

  @override
  String customMapSkippedImages(int count) {
    return '読み取れない画像 $count 枚をスキップしました。';
  }

  @override
  String customMapImportedCount(int count) {
    return '地図ソースを $count 件追加しました。';
  }

  @override
  String get customMapEdit => 'カスタム地図を設定';

  @override
  String get customMapName => '地図名';

  @override
  String get customMapService => 'サーバーアドレス（相対パス用）';

  @override
  String get customMapTemplate => 'タイル URL テンプレート';

  @override
  String get customMapTemplateHint =>
      '完全な URL、またはサーバーアドレスとタイルパスを入力します。Ovital のプレースホルダーに対応します。';

  @override
  String get customMapServerParts => 'サブドメインの一覧または範囲（任意）';

  @override
  String get customMapProjection => '投影法と座標';

  @override
  String get customMapMercator => '全球メルカトル（WGS84）';

  @override
  String get customMapChinaMercator => '中国メルカトル（GCJ-02）';

  @override
  String get customMapGeographic => '緯度・経度（WGS84）';

  @override
  String get customMapTileSize => 'タイルサイズ';

  @override
  String get customMapMaxZoom => '地図ソースの最大ズーム';

  @override
  String get customMapScanQr => 'QR コードをスキャン';

  @override
  String get customMapQrImage => 'QR コード画像を開く';

  @override
  String get customMapPasteQr => 'QR コードの内容を貼り付け';

  @override
  String get customMapScanHint => '奥維（Ovital）の地図共有 QR コードにカメラを向けてください。';

  @override
  String get customMapInvalidQr =>
      'この QR コードは読み込めません。Ovital で共有したオンラインのカスタム地図 QR コードを使用してください。';

  @override
  String get customMapUnreadableQrImage =>
      '画像から QR コードを読み取れませんでした。16 MB 以下の鮮明な PNG または JPG 画像を選択してください。';

  @override
  String get customMapCameraError =>
      'カメラを開けません。カメラの権限を確認するか、戻って QR コード画像を選択してください。';

  @override
  String get customMapInvalidName => '地図名を入力してください。';

  @override
  String get customMapInvalidTemplate =>
      'ズーム、列、行のプレースホルダーを含む有効な HTTP(S) URL を入力してください。';

  @override
  String get customMapInvalidServerParts =>
      'サブドメインの一覧または範囲を確認してください（例 a-c、1-4）。';

  @override
  String get customMapInvalidZoom => 'メルカトルは 0～24、緯度・経度は 1～24 に対応します。';

  @override
  String get customMapDeleteTitle => 'このカスタム地図を削除しますか？';

  @override
  String get unit => '単位';

  @override
  String get coordDatum => '測地系';

  @override
  String get stationSettings => '無線局設定';

  @override
  String get connectionSettings => '接続設定';

  @override
  String get chatSettings => 'チャット設定';

  @override
  String get dataSettings => 'データ設定';

  @override
  String get advancedSettings => '詳細設定';

  @override
  String get sponsors => 'スポンサー・謝辞';

  @override
  String get sponsorsThanks => 'すべての支援者に感謝します';

  @override
  String get send => '送信';

  @override
  String get receive => '受信';

  @override
  String get clear => 'クリア';

  @override
  String get copy => 'コピー';

  @override
  String get copied => 'コピーしました';

  @override
  String get version => 'バージョン';

  @override
  String get location => '位置情報';

  @override
  String get gpsStatus => 'GPS 状態';

  @override
  String get myLocation => '自分の位置';

  @override
  String get track => '軌跡';

  @override
  String get forwardingPath => '転送経路';

  @override
  String get relatedStations => '関連局';

  @override
  String get openInMap => '地図で見る';

  @override
  String get openInOvital => 'OvitalMap で開く';

  @override
  String get ovitalOpened => 'OvitalMap に位置を表示しました';

  @override
  String get ovitalFallback =>
      'OvitalMap に接続できません。設定 → 詳細設定で Web サードパーティインターフェース（既定ポート 57699）を有効にしてください。座標はコピー済みなので、OvitalMap の検索欄に貼り付けられます。';

  @override
  String get navigate => 'ナビ';

  @override
  String get messageSent => 'メッセージを送信しました';

  @override
  String get enterMessage => 'メッセージを入力';

  @override
  String get noData => 'データなし';

  @override
  String get searchHint => 'コールサイン / 種類 / グリッド / メモ…';

  @override
  String get notFound => '局が見つかりません';

  @override
  String get totalStations => '合計';

  @override
  String get sortBy => '並べ替え';

  @override
  String get sortCall => 'コールサイン';

  @override
  String get sortRecent => '最近';

  @override
  String get sortDistance => '距離';

  @override
  String get sortStatus => '状態';

  @override
  String get typeFilter => '種類フィルター';

  @override
  String get aprslocusOnly => 'APRSlocus';

  @override
  String get confirmDelete => '削除しますか？';

  @override
  String get confirmRestartOobe =>
      '初回起動ウィザードを再度開きます。コールサインや受信地域などを再設定できます。\n現在の設定は失われません。ウィザード完了後もそのままご利用いただけます。';

  @override
  String get restartWizard => 'セットアップウィザードを再実行';

  @override
  String get restartWizardTitle => 'セットアップウィザードを再実行しますか？';

  @override
  String get oobeFilterTitle => '受信地域を選択';

  @override
  String get oobeFilterDesc => '受信する国・地域を選択してください。未選択の場合はすべての局を受信します（制限なし）';

  @override
  String get oobeWelcomeTitle => 'APRSlocus へようこそ';

  @override
  String get oobeWelcomeRealMap => 'リアルタイム地図';

  @override
  String get oobeWelcomeGps => 'GPS 位置送信';

  @override
  String get oobeWelcomeMsg => 'APRS メッセージ';

  @override
  String get oobeWelcomeIs => 'APRS-IS 接続';

  @override
  String get oobeCallTitle => 'あなたのコールサイン';

  @override
  String get oobeSymbolTitle => '局のシンボルを選択';

  @override
  String get oobeServerTitle => 'サーバー（任意）';

  @override
  String get weatherData => '気象データ';

  @override
  String get fmoInfo => 'FMO 局情報';

  @override
  String get aprslocusInfo => 'APRSlocus 情報';

  @override
  String get locationInfo => '位置情報';

  @override
  String get recentPackets => '最近のパケット';

  @override
  String get quickActions => 'クイック操作';

  @override
  String get copyCoords => '座標をコピー';

  @override
  String get copyGrid => 'グリッドをコピー';

  @override
  String get sender => '送信元';

  @override
  String get time => '時刻';

  @override
  String get message => 'メッセージ';

  @override
  String get groupChat => 'グループ';

  @override
  String get newGroup => 'グループを作成';

  @override
  String get sendTo => '送信先';

  @override
  String get filterRule => 'フィルター規則';

  @override
  String get saveAndApply => 'フィルターを保存して適用';

  @override
  String get useMyLocation => '自分の位置をフィルター中心にする';

  @override
  String get noFixYet => 'まだ測位していないため、現在地を取得できません';

  @override
  String get invalidCoords => '有効な緯度・経度・半径を入力してください';

  @override
  String get filterSaved => 'フィルターを保存して適用しました';

  @override
  String get stationsShown => '局';

  @override
  String get settingsDesc => '無線局・位置情報・リンク・データ';

  @override
  String get radioCat => '無線局';

  @override
  String get radioCatDesc => 'コールサイン · SSID · シンボル';

  @override
  String get beaconCat => '位置ビーコン送信';

  @override
  String get beaconCatDesc => 'GPS · ビーコン · 手動位置';

  @override
  String get connectionCat => 'サーバー';

  @override
  String get connectionCatDesc => '2 つの回線とフィルター範囲';

  @override
  String get displayCat => '表示';

  @override
  String get displayCatDesc => '座標 · テーマ';

  @override
  String get chatCat => 'チャット';

  @override
  String get chatCatDesc => '履歴 · 連絡先';

  @override
  String get dataCat => 'データ';

  @override
  String get dataCatDesc => 'ローカルデータの消去';

  @override
  String get advancedCat => '詳細';

  @override
  String get advancedCatDesc => 'ラボ · 開発者';

  @override
  String get updateCat => '更新';

  @override
  String get updateCatDesc => '新しいバージョンを確認';

  @override
  String get checkUpdate => '更新を確認';

  @override
  String get myStationSettings => 'マイ無線局';

  @override
  String get myStationSettingsDesc => 'コールサイン · SSID · シンボル · ビーコン';

  @override
  String get oobeWelcomeDesc => 'APRS 無線局の設定を始めましょう';

  @override
  String get oobeCallDesc => 'コールサインを入力してください';

  @override
  String get oobeSymbolDesc => 'シンボルは局の種類を表し、位置ビーコンと一緒に送信されます';

  @override
  String get oobeServerDesc =>
      '空欄のままにすると、どのサーバーにも接続しません（本機のみで動作）。本ソフトはサーバーアドレスの提供も推奨も行いません。オンラインにする場合は、ご自身が信頼するサーバーとポートを入力してください。';

  @override
  String get wizard => 'セットアップウィザード';

  @override
  String get setStep => 'ステップ';

  @override
  String get chooseSymbol => '局のシンボルを選択';

  @override
  String get settingsSubtitle => '地図座標と表示の好み';

  @override
  String get stationSettingsSubtitle => 'コールサイン・シンボル・ビーコン';

  @override
  String get connectionSettingsSubtitle => '2 つの回線は同時に接続でき、パケットは両方に 1 通ずつ届きます。';

  @override
  String get chatSettingsSubtitle => 'メッセージ履歴と連絡先';

  @override
  String get dataSettingsSubtitle => 'ローカルデータの管理';

  @override
  String get advancedSettingsSubtitle => 'ラボと開発者ツール';

  @override
  String get stationListTitle => '局リスト';

  @override
  String get filters => 'フィルター';

  @override
  String get clearAll => 'すべてクリア';

  @override
  String get statusFilter => '状態';

  @override
  String get typeGroup => '種類';

  @override
  String get appFilter => 'ソフトウェア';

  @override
  String get mapMenu => '地図メニュー';

  @override
  String get mapTypeTitle => '地図の種類';

  @override
  String get selectMapType => '地図の種類を選択';

  @override
  String get showTrails => '軌跡を表示';

  @override
  String get showStations => '局を表示';

  @override
  String get aboutTitle => 'このアプリについて';

  @override
  String get aboutSubtitle => 'APRS クライアント・位置情報と地図';

  @override
  String get author => '作者';

  @override
  String get codeContributions => 'コード貢献';

  @override
  String get codeContributionI18n => '国際化 / 英語 UI';

  @override
  String get codeContributionZhTw => '繁体字中国語 UI';

  @override
  String get icomTitleSubtitle =>
      'Icom 無線機へ LAN 直結（IC-705 / IC-9700 / IC-7610 / IC-905）。12 kHz PCM 音声と CI-V 制御';

  @override
  String get icomLinkStatusTitle => '無線機リンク状態';

  @override
  String icomLinkConnected(String model) {
    return '$model と LAN 直結しました';
  }

  @override
  String get icomLinkHandshaking => '未接続、またはハンドシェイク中';

  @override
  String icomBindHint(String model) {
    return 'オンにすると、APRS 音声の送受信元は $model の LAN 直結に束ねられます';
  }

  @override
  String get icomLinkPhase => 'リンク段階';

  @override
  String get icomRfStats => 'RF 送受信統計';

  @override
  String get icomAudioFmt => '12000 Hz（LPCM 16bit モノラル）';

  @override
  String get icomProcessing => '処理中...';

  @override
  String get icomDisconnectRadio => '無線機を切断';

  @override
  String icomConnectRadio(String model) {
    return '今すぐ $model に接続';
  }

  @override
  String get icomNetworkTitle => '無線機ネットワーク設定';

  @override
  String get icomNetworkSubtitle => '無線機プリセットを選び、IP と Network User の資格情報を設定します';

  @override
  String get icomModelPreset => '無線機プリセット';

  @override
  String get icomIpHint => '無線機の IP アドレス';

  @override
  String get icomUserHint => '無線機の Network User 名';

  @override
  String get icomPassHint => '無線機の Network User パスワード';

  @override
  String get icomCredHint =>
      'ヒント：ユーザー名とパスワードは無線機本体の Network User Setting と完全に一致させてください。';

  @override
  String get icomCivTitle => 'CI-V 制御と送信設定';

  @override
  String get icomCivSubtitle => 'PTT 自動制御・プリアンブル遅延・ビーコン設定';

  @override
  String get icomRfBeaconHint =>
      '無線機の RF で自動的にビーコン送信することを許可します（半二重。送信中は受信をミュート）。';

  @override
  String get icomTxDelayLabel => '送信プリアンブル遅延 (TX Delay, ms)';

  @override
  String get icomCivAddrLabel => '無線機の CI-V アドレス（16 進）';

  @override
  String get icomControllerAddr => 'コントローラアドレス';

  @override
  String get icomControllerAddrValue => '0xE0（既定）';

  @override
  String get icomGuideTitle => '無線機の設定ガイド';

  @override
  String get icomGuideSubtitle => 'Icom 無線機側で必要な準備手順';

  @override
  String get icomGuide1Title => 'ネットワーク接続';

  @override
  String get icomGuide1Body =>
      'IC-705 は MENU → SET → WLAN Set で Connect to Network を選んでルーターの Wi-Fi に接続するか、Access Point でスマホ直結用のホットスポットを立てます。IC-9700 / IC-7610 / IC-905 はルーターの LAN ポートに接続するか、無線ブリッジで LAN に参加させます。';

  @override
  String get icomGuide2Title => 'ネットワークユーザーを追加';

  @override
  String get icomGuide2Body =>
      'WLAN Set / Network Set → Network User Setting でユーザーを追加し（ユーザー名とパスワードを設定）、接続を許可します。';

  @override
  String get icomGuide3Title => 'CI-V アドレスとポートを確認';

  @override
  String get icomGuide3Body =>
      'MENU → SET → Connectors → CI-V で CI-V Address と制御ポートを確認します。';

  @override
  String get icomGuide4Title => 'モードと周波数を設定';

  @override
  String get icomGuide4Body => '該当バンドのモードを FM-D に設定します。';

  @override
  String get icomLogTitle => '無線機通信の診断ログ';

  @override
  String get icomLogSubtitle => 'Icom LAN 制御パケットと CI-V 通信の記録を表示';

  @override
  String get icomLogEmpty => '通信ログはまだありません';

  @override
  String get icomPhaseOpeningSockets => 'ポートを開いています…';

  @override
  String get icomPhaseDiscovering => '無線機を検出しています…';

  @override
  String get icomPhaseAuthenticating => '無線機にログインしています…';

  @override
  String get icomPhaseNegotiating => '音声ストリームをネゴシエーション中…';

  @override
  String get icomPhaseOpeningStreams => 'ストリームを開いています…';

  @override
  String get icomPhaseReady => '接続済み（音声待ち）';

  @override
  String get icomPhaseReceiving => '接続済み（受信中）';

  @override
  String get icomPhaseReconnect => '接続が切れました。再接続中…';

  @override
  String get icomPhaseFailed => '接続に失敗しました';

  @override
  String get icomPhaseUnsupported => 'このプラットフォームは IC-705 の LAN 直結に対応していません';

  @override
  String icomSwitchTitle(String model) {
    return 'WLAN 無線機（$model）';
  }

  @override
  String get icomLanAddr => '無線機アドレス';

  @override
  String icomCardActive(String model) {
    return '現在 $model の LAN 直結モードが有効です。';
  }

  @override
  String icomConnectingTo(String radio) {
    return '$radio に接続中';
  }

  @override
  String icomConnectTitle(String radio) {
    return '$radio 無線機に接続';
  }

  @override
  String icomConnectingSub(String radio, String tnc) {
    return '$radio（$tnc）に接続中…';
  }

  @override
  String icomDescHost(String host) {
    return '$host · LAN 直結で無線機を送受信・CI-V 制御';
  }

  @override
  String icomDescRadio(String radio) {
    return 'LAN 直結で $radio 無線機の送受信と制御';
  }

  @override
  String get modelIc705Desc => 'ポータブル全モード QRP 無線機（Wi-Fi AP / STA 内蔵）';

  @override
  String get modelIc9700Desc => 'VHF/UHF/1.2GHz 全モード基地局（Ethernet LAN / Wi-Fi）';

  @override
  String get modelIc7610Desc => 'HF/50MHz デュアル受信 SDR 基地局（Ethernet LAN）';

  @override
  String get modelIc905Desc => '144MHz〜10GHz 全モードマイクロ波無線機（Ethernet LAN）';

  @override
  String get modelCustomName => 'カスタム / その他 (Custom)';

  @override
  String get modelCustomDesc => 'Icom 無線機の CI-V アドレスとポートをカスタム設定';

  @override
  String get assetWindowsPackage => 'Windows インストーラー';

  @override
  String get assetApkPackage => 'APK パッケージ';

  @override
  String get honorTagPerseverance => '養生';

  @override
  String get agentMode => 'エージェントモード';

  @override
  String get agentModeDesc =>
      'AI チャットボックスを表示します。設定変更・メッセージ送信・局検索を会話で行えます（API キーはご自身で用意）';

  @override
  String get agentSettings => 'エージェント設定';

  @override
  String get agentSettingsDesc => 'API のベース URL / キー / モデルと、エージェントに許可する操作';

  @override
  String get agentEnabled => 'エージェントを有効化';

  @override
  String get agentBaseUrl => 'API ベース URL';

  @override
  String get agentApiKey => 'API キー';

  @override
  String get agentModel => 'モデル';

  @override
  String get agentPreset => 'プリセット';

  @override
  String get agentPresetCustom => 'カスタム';

  @override
  String get agentSystemPrompt => 'システムプロンプト（任意）';

  @override
  String get agentAllowSend => 'メッセージ送信を許可';

  @override
  String get agentAllowSendDesc => 'エージェントに DM・グループメッセージ・ビーコンの送信を許可';

  @override
  String get agentAllowSettings => '設定変更を許可';

  @override
  String get agentAllowSettingsDesc => 'エージェントにアプリ設定の変更を許可（オフ＝閲覧のみ）';

  @override
  String get agentTest => '接続テスト';

  @override
  String get agentTesting => 'テスト中…';

  @override
  String agentTestOk(String model) {
    return '接続に成功しました：$model';
  }

  @override
  String get agentNeedConfig => 'API ベース URL・キー・モデルを入力してください';

  @override
  String get agentChatTitle => 'エージェントアシスタント';

  @override
  String get agentInputHint => 'エージェントに依頼を入力…';

  @override
  String get agentSend => '送信';

  @override
  String get agentClear => '会話を消去';

  @override
  String get agentClearConfirm => 'この会話を消去しますか？';

  @override
  String get agentWelcome =>
      'こんにちは。APRSLocus のエージェントアシスタントです。設定変更・メッセージ送信・局検索を依頼できます。まず「エージェント設定」で API キーを設定してください。';

  @override
  String get agentThinking => '考えています…';

  @override
  String agentError(String msg) {
    return 'エラー：$msg';
  }

  @override
  String get agentConfirmTitle => 'エージェントが操作を要求しています';

  @override
  String get agentConfirmRun => '許可';

  @override
  String get agentConfirmDeny => '拒否';

  @override
  String get agentDenied => '操作を拒否しました';

  @override
  String get agentExecuted => '実行しました';

  @override
  String get agentToolResult => 'ツール結果';

  @override
  String get agentStopped => '停止しました';

  @override
  String get agentStop => '停止';

  @override
  String get agentOpenSettings => 'エージェント設定';

  @override
  String get agentNeedsEnable => 'まず実験機能で「エージェントモード」を有効にしてください';

  @override
  String agentToolCalling(String name) {
    return '実行中：$name';
  }

  @override
  String get agentMinimize => '最小化';

  @override
  String get agentApiKeyTip => 'キーは本端末にのみ保存され、APRSlocus のサーバーには送信されません。';

  @override
  String get agentPresetHint => 'API URL とモデルをすばやく入力';

  @override
  String get agentInterfaceSection => 'API 設定';

  @override
  String get agentPermissions => '権限';

  @override
  String get agentMemory => '長期記憶';

  @override
  String get agentMemoryDesc => 'エージェントに好みを会話をまたいで記憶させます';

  @override
  String get agentMemoryOn => '長期記憶を有効化';

  @override
  String get agentMemoryHint =>
      'エージェントが記憶/忘却ツールを使えます。「…を覚えて」と頼んでも可。本機にのみ保存されます。';

  @override
  String get agentMemoryEmpty => 'まだありません。「…を覚えて」と伝えると追加できます。';

  @override
  String get agentMemoryClear => 'すべての記憶を消去';

  @override
  String get agentMemoryClearConfirm => '長期記憶をすべて消去しますか？元に戻せません。';

  @override
  String get agentCompress => '会話の圧縮';

  @override
  String get agentCompressDesc => '履歴が長くなると古い会話を要約に畳み、コンテキストを節約します';

  @override
  String get agentCompressOn => '自動圧縮を有効化';

  @override
  String get agentCompressHint =>
      '約 40 件を超えると自動圧縮。要約はシステムプロンプトに残り、直近の会話は変わりません。';

  @override
  String get agentCompressNow => '今すぐ圧縮';

  @override
  String get agentCompressNothing => '圧縮する内容がありません';

  @override
  String get agentCompressDone => '会話を圧縮しました';

  @override
  String get agentAllowNetwork => 'ネットワーク要求を許可';

  @override
  String get agentAllowNetworkDesc =>
      'エージェントが HTTP リクエスト（GET / POST / PUT / DELETE…）を送れるようにします。既定はオフ。実行前に毎回確認します。';

  @override
  String get agentNoFinalAnswer =>
      'このターンの連続操作回数の上限に達し、結論を出せませんでした。「続けて」と送ると続きを実行します。';

  @override
  String get agentTool_http_request => 'ネットワーク要求';

  @override
  String get agentTool_save_memory => '情報を記憶';

  @override
  String get agentTool_list_memories => '記憶を表示';

  @override
  String get agentTool_forget_memory => '情報を忘却';

  @override
  String get huangyanTitle => '黄岩島';

  @override
  String get huangyanBadge => '隠し局 · 中国の固有の領土';

  @override
  String get huangyanTagline => '南シナ海・中沙諸島東部の環礁、中国の固有の領土';

  @override
  String get huangyanShort => '中国の固有の領土 · 南シナ海 中沙諸島東部の環礁';

  @override
  String get huangyanGrid => 'OL98gd';

  @override
  String get huangyanGeoHead => '地理';

  @override
  String get huangyanGeoBody =>
      '黄岩島（別名スカボロー礁）は南シナ海の中沙諸島東部に位置する、ほぼ二等辺三角形の大型環礁で、周囲約55km、礁原面積は約150平方キロ、長さ約15kmのラグーンを内包する。礁縁の大半は水面下にあり、干潮時に一部が海面上に現れ、中沙諸島で唯一海面上に出る島礁である。';

  @override
  String get huangyanHistoryHead => '歴史';

  @override
  String get huangyanHistory1 =>
      '中国には古くから黄岩島に関する歴史的記録がある。元代の天文学者・郭守敬は「四海測験」の命により1297年にこの海域へ観測点を設けた。以降、歴代の官製地図や航海文献は黄岩島を中国の版図に含め、海南・広東の漁民は代々この海域で操業し「黄岩」と呼んだ。西洋海図は後に Scarborough Shoal の名を用いた。';

  @override
  String get huangyanHistory2 =>
      '現代においても中国政府は黄岩島およびその周辺海域で主権と管轄を行使し続けている。1983年、中国地名委員会が標準名称「黄岩島」を正式に公布した。';

  @override
  String get huangyanHamHead => 'アマチュア無線';

  @override
  String get huangyanHamBody =>
      'アマチュア無線では、黄岩島は DXCC エンティティのコールサイン接頭辞 BS7 で知られる。1995年、中国と各国のアマチュアが BS7H の DXペディションを敢行し、この環礁が初めて世界中のログに載り、希少な DX 目的地として知られるようになった。';

  @override
  String get huangyanLegal =>
      '本カードの資料はアマチュア無線の教育・紹介のみを目的とする。黄岩島は中国の固有の領土であり、中国はその周辺海域とともに争う余地のない主権を有する。';

  @override
  String get huangyanTagReef => '珊瑚環礁';

  @override
  String get huangyanTagDxcc => 'DXCC BS7';

  @override
  String get huangyanTagAxis => '中沙諸島';

  @override
  String get huangyanFootNote => '公開された地理・歴史資料を基に、参考としてまとめたものです。';

  @override
  String get huangyanOpen => '紹介ページを開く';

  @override
  String get agentTabConnection => '接続';

  @override
  String get agentTabPermissions => '権限';

  @override
  String get agentTabAutomation => '自動化';

  @override
  String get agentSystemPromptHint => '空欄なら内蔵プロンプトを使用';

  @override
  String get agentAlwaysAllow => '常に許可';

  @override
  String get agentAlwaysAllowDesc => '許可済みのツールは確認なしで実行されます。確認バーの「常に許可」で追加できます。';

  @override
  String get agentAlwaysAllowEmpty => 'まだありません。確認バーの「常に許可」で追加できます。';

  @override
  String get agentAlwaysAllowClear => 'すべて消去';

  @override
  String get agentAutoReply => '自動返信';

  @override
  String get agentAutoReplyDesc => '新着メッセージにエージェントが自動返信します（実験的）';

  @override
  String get agentAutoReplyOn => '自動返信を有効化';

  @override
  String get agentAutoReplyHint => 'DM のみ。静音時間とクールダウンの対象。メッセージ送信の許可が必要です。';

  @override
  String get agentReplyGroups => 'グループにも返信';

  @override
  String get agentReplyGroupsDesc => 'グループでの自動発言はリスクが高いため既定でオフ';

  @override
  String get agentQuietHours => '静音時間';

  @override
  String get agentQuietHoursDesc => '例 23:00-07:00。空欄＝制限なし。この時間帯は自動返信しません。';

  @override
  String get agentTasks => 'スケジュールタスク';

  @override
  String get agentTasksDesc => '指定時刻にエージェントが指示を自動実行します';

  @override
  String get agentTasksEmpty => 'スケジュールタスクはありません';

  @override
  String get agentTaskNew => 'スケジュールタスクを追加';

  @override
  String get agentTaskPrompt => '指示';

  @override
  String get agentTaskPromptHint => '例：直近1時間に受信した局を要約';

  @override
  String get agentTaskInterval => '間隔（分）';

  @override
  String get agentTaskIntervalHint => '0 = 1 回のみ。繰り返しは最短 1 分';

  @override
  String get agentTaskCreate => '作成';

  @override
  String get agentTaskDelete => '削除';

  @override
  String agentTaskEvery(int n) {
    return '$n 分ごと';
  }

  @override
  String get agentTaskOnce => '1 回のみ';

  @override
  String agentAutoReplyPrompt(String from, String text) {
    return '【自動返信】$from からのメッセージ：$text\n読み取り専用ツール（局・メッセージなど）で事実を調べてもよいですが、設定変更や送信はしないでください。返信する一文だけを出力してください。';
  }

  @override
  String get agentTool_get_app_state => 'アプリ状態を取得';

  @override
  String get agentTool_list_groups => 'グループ一覧';

  @override
  String get agentTool_search_stations => '局を検索';

  @override
  String get agentTool_list_stations => '局を一覧';

  @override
  String get agentTool_station_detail => '局の詳細';

  @override
  String get agentTool_read_messages => 'メッセージを読む';

  @override
  String get agentTool_send_message => 'メッセージ送信';

  @override
  String get agentTool_send_beacon_now => '今すぐビーコン送信';

  @override
  String get agentTool_set_preferences => '環境設定を変更';

  @override
  String get agentTool_set_station_filters => '局フィルタを変更';

  @override
  String get agentTool_set_nickname => 'コールサイン情報を変更';

  @override
  String get agentTool_navigate => '画面を切り替え';

  @override
  String get agentTool_create_task => 'スケジュールタスク作成';

  @override
  String get agentTool_list_tasks => 'スケジュールタスク一覧';

  @override
  String get agentTool_cancel_task => 'スケジュールタスク取消';

  @override
  String get agentTool_set_connection_server => 'サーバーを変更';

  @override
  String get agentTool_set_connection_source => '接続方法を変更';

  @override
  String get agentTool_connect => '接続';

  @override
  String get agentTool_disconnect => '切断';

  @override
  String get agentTool_nearby_stations => '近くの局';

  @override
  String get agentTool_reply_message => 'メッセージに返信';

  @override
  String get agentTool_send_group_message => 'グループへ送信';

  @override
  String get agentTool_create_group => 'グループを作成';

  @override
  String get agentTool_set_task_enabled => 'タスクの一時停止/再開';

  @override
  String get agentTool_list_strategy => '戦略マップを一覧';

  @override
  String get agentTool_strategy_add_point => 'マーカーを追加';

  @override
  String get agentTool_strategy_add_rally => '集合点を追加';

  @override
  String get agentTool_strategy_add_circle => '円を追加';

  @override
  String get agentTool_strategy_add_line => '線を追加';

  @override
  String get agentTool_strategy_update => '戦略要素を編集';

  @override
  String get agentTool_strategy_delete => '戦略要素を削除';

  @override
  String get agentTool_strategy_clear => '戦略マップを消去';

  @override
  String get agentTool_strategy_request_snapshot => 'マップの再送を要求';

  @override
  String get agentTool_unknown => '操作を実行';

  @override
  String get agentMessageTasks => 'メッセージトリガー';

  @override
  String get agentMessageTasksDesc => '新着メッセージ受信時にエージェントが指示を実行します';

  @override
  String get agentMessageTasksEmpty => 'メッセージトリガーはありません';

  @override
  String get agentMessageTaskNew => 'メッセージトリガーを追加';

  @override
  String get agentMessageTaskPromptHint => '例：このメッセージ内の位置を記録する';

  @override
  String get agentMessageTaskEvery => 'メッセージ受信時';

  @override
  String agentMessageTaskRunPrompt(
    int n,
    String task,
    String from,
    String text,
  ) {
    return '【メッセージトリガー】$n 番目のメッセージトリガータスクが発火しました。\nタスク指示：$task\n受信メッセージ（$from）：$text\nこのタスク指示を実行し、結果または結論のみを出力してください。この説明は出力しないでください。';
  }

  @override
  String get agentNoticeTitle => 'エージェント利用に関する告知';

  @override
  String get agentNoticeAccept => '同意して有効化';

  @override
  String get agentNoticeDecline => '今はしない';

  @override
  String get agentNoticeBody =>
      'エージェントは、あなたとの会話内容と、それが読み取った端末内データ（局・位置・メッセージ・設定など）を、あなたが設定したサードパーティのモデルサービス（OpenAI、DeepSeek、自前のエンドポイント等）に送信して処理します。会話に国家機密・企業秘密・個人のプライバシー・機微な位置情報を含めないでください。\n\n選択したモデルサービスの適法性はご自身で確認し、データの越境移転や個人情報の処理に起因する責任を負ってください。当方は当該サービスを運営しておらず、提携・代理・協力関係もありません。\n\nエージェントは既定で読み取りのみ可能です。メッセージ送信や設定変更など副作用のある操作は、チャット欄での個別の許可と都度の確認が必要で、いつでも無効化できます。\n\n「同意して有効化」を押すと、上記を読み・理解し・受け入れたものとみなされます。';

  @override
  String get agentStreamReply => '逐次表示';

  @override
  String get agentStreamReplyDesc =>
      'モデルの生成に合わせて順次表示します。バックエンドがストリーム非対応なら一括表示に切り替わります（返答が減ることはありません）。';

  @override
  String get agentToolHistory => 'ツール操作履歴';

  @override
  String get agentToolHistoryEmpty =>
      'ツール操作の履歴はまだありません。エージェントに何か頼むと、ここに記録されます。';

  @override
  String agentToolWorking(String tool) {
    return '実行中：$tool';
  }

  @override
  String get agentToolDenied => '拒否';

  @override
  String get agentToolFailed => '失敗';

  @override
  String get codeContributionTranslation => '翻訳';

  @override
  String get dataSourceTxHint =>
      '位置/状態ビーコンは既定で接続中の全経路に送り、メッセージは「メッセージ送信経路」で選んだ経路だけを使います。';

  @override
  String get dataSourceTxBadge => '送信';

  @override
  String get dataSourceIgateHint =>
      'ゲートウェイとして使う（RF のパケットをインターネットへ中継する）には、APRS-IS と TNC／オーディオの両方を有効にして、下の「ゲートウェイ」をオンにします。';

  @override
  String get igateTitle => 'ゲートウェイ（iGate）';

  @override
  String get igateSubtitle => 'RF で受信したパケットを APRS-IS へ中継';

  @override
  String get igateEnable => 'ゲートウェイを有効化';

  @override
  String get igateHint =>
      'RF で受信したパケットを APRS-IS へ転送します（qAr/qAR とあなたのコールサインで経路を明示）。APRS-IS と RF ソース（TNC／オーディオ／K10／航点）の両方が必要です。';

  @override
  String get igateNeedRf =>
      'RF ソースがありません。上の「データソース」で TNC・オーディオ・K10・航点を有効にしてください。';

  @override
  String get igateNeedIs => 'APRS-IS が有効になっていません。上で有効にしてください。';

  @override
  String get igateTwoWay => '双方向ゲートウェイ（メッセージを RF へ転送）';

  @override
  String get igateTwoWayHint =>
      'オンにすると**実際に RF で送信**します。「最近 RF で受信した局」宛のメッセージのみ転送（位置・気象などのブロードキャストは転送しません）。オフのときは RF→IS のみ。';

  @override
  String get igateStatToIs => '転送済み → APRS-IS';

  @override
  String get igateStatToRf => '転送済み → RF';

  @override
  String get igateStatDup => '重複として破棄';

  @override
  String get igateResetStats => 'カウンタをリセット';

  @override
  String get igateStatRfSeen => 'RF 受信（件）';

  @override
  String get igateStatBlocked => 'ループ防止で拒否';

  @override
  String get igateStatOwn => '自局呼号の拒否（件）';

  @override
  String get igateAllowOwn => '自局呼号のRFパケットをアップロード';

  @override
  String get igateAllowOwnHint =>
      '既定はオフ：送信元呼号が自局呼号と一致するRFパケットは APRS-IS にアップロードしません（iGate の一般的な規則で、自分が既に送ったパケットの二重注入を防ぐため）。ただし一部の無線機（RT-950 Pro など）は APRS ビーコンを無線でしか送信せず、インターネットに届きません。この Bluetooth リンクが唯一の経路なので、この規則のままだと永久に届きません。オンにすると、そうしたパケットもアップロードされます（経路は通常どおり qAR,自局呼号）。前提：無線機が自身の送信を TNC に返していること。送信中にデバイス画面の RX フレーム数が増えるか確認してください。';

  @override
  String get igateRfDown =>
      'RF リンクが未接続のため、ゲートウェイは何も中継できません。「RF 受信」が 0 のままならパケットがそもそも届いていません。TNC／オーディオ／K10／航点の状態（シリアル速度・電源）を確認してください。';

  @override
  String get igateIsDown =>
      'APRS-IS が未接続のため、転送先がありません。接続が確立するとカウンタが動き始めます（リンク状態カードを参照）。';

  @override
  String get igateNoRfTraffic =>
      'RF でパケットを 1 件も受信していません。ゲートウェイの条件は揃っていますが**中継するものがありません**。ゲートウェイの問題ではなく、パケットがアプリに届いていません。上流を確認してください：無線機の音量とスケルチ、アンテナ、相手が実際に送信しているか、ログページに RF パケットがあるか。';

  @override
  String get igateAllRejected =>
      'RF パケットは届いていますが、すべてループ防止で拒否されました。TCPIP*/TCPXX* や q 構文を含む＝インターネット由来のため、APRS-IS に戻すと同一パケットが無限増殖します。**正常動作**です。';

  @override
  String grpSysJoined(String call) {
    return '$call がグループに参加しました';
  }

  @override
  String grpSysLeft(String call) {
    return '$call がグループを退出しました';
  }

  @override
  String grpSysJoinReq(String call) {
    return '$call が参加を希望しています';
  }

  @override
  String grpSysDeclined(String call) {
    return '$call が招待を辞退しました';
  }

  @override
  String get grpInviteTitle => 'グループへの招待';

  @override
  String grpInviteBody(String from, String name) {
    return '$from が「$name」に招待しました';
  }

  @override
  String get grpNameInvalid => 'グループ名は空にできず、コロンや改行も使えません';

  @override
  String grpNameTooLong(int max) {
    return 'グループ名は最大 $max 文字です（長すぎると招待が APRS メッセージ上限を超えます）';
  }

  @override
  String grpInviteSent(int n) {
    return '$n 名に招待を送信しました';
  }

  @override
  String get grpSelfPending => '管理者の確認待ち';

  @override
  String get deviceOverviewTitle => 'デバイス';

  @override
  String get deviceOverviewSubtitle => 'データソース・リンク状態・自己診断';

  @override
  String get deviceCurrentLink => '現在のリンク';

  @override
  String get deviceCurrentLinkDesc => '読み取り専用の要約。パラメータ変更は各サブページで';

  @override
  String get deviceEntries => 'デバイスとパラメータ';

  @override
  String get deviceEntriesDesc => 'リンクごとに 1 ページ、設定もそれぞれ独立';

  @override
  String get tncDeviceTitle => 'TNC デバイスとパラメータ';

  @override
  String get tncDeviceDesc => 'Bluetooth／シリアル接続、初期化文字列、KISS パラメータ、送信自己診断';

  @override
  String get deviceLogTitle => 'リンクログ';

  @override
  String get deviceLogDesc => '現在のソースのログを表示（TNC／オーディオで自動切替）';

  @override
  String get tncInitTitle => 'TNC 初期化文字列';

  @override
  String get tncInitSubtitle => '接続後に 1 行ずつ送信（APRSdroid の kiss.init 相当）';

  @override
  String get tncInitTip =>
      'TNC が「受信できるのに送信できない」場合はまずここを試してください。多くの Bluetooth／シリアル TNC は起動時にコマンドモードのままで、KISS ON／RESTART などを受け取って初めて KISS 転送に入ります。1 行 1 コマンド（CRLF は自動付加）。';

  @override
  String get tncInitDelay => '行ごとの間隔 (ms)';

  @override
  String get tncInitDelayTip => '行間の待ち時間。モジュールがコマンドを処理する時間が必要で、短すぎると取りこぼします';

  @override
  String get tncInitSendAction => '初期化文字列を今すぐ送信';

  @override
  String tncInitSent(int n) {
    return '初期化文字列を $n 行送信しました';
  }

  @override
  String get tncInitEmpty => '初期化文字列が未入力です';

  @override
  String get tncPushParams => '接続時に KISS パラメータを送信';

  @override
  String get tncPushParamsTip =>
      '既定はオフ（APRSdroid と同じ）。オンにすると接続時に上記の値を TNC へ送り、TNC 自身の設定を上書きします。値が不適切だと送信せず待ち続けることがあるため、一元管理したいときだけ有効にしてください。';

  @override
  String get tncTxTestTitle => '送信自己診断';

  @override
  String get tncTxTestSubtitle =>
      'テストフレームを 1 つ TNC に書き込み、問題がリンク側か TNC 側かを切り分けます';

  @override
  String get tncTxTestHint =>
      '送るのはステータスフレーム（位置情報なし）なので、aprs.fi 上で局を移動させません。ここで「書き込み済み」と出るのに送信されない場合、問題は TNC 側です。まず初期化文字列（KISS ON／RESTART）を試し、次に TxDelay とチャネルの混雑を確認してください。';

  @override
  String get tncTxTestAction => 'テストフレームを書き込む';

  @override
  String get tncTxTestOkPrefix => '書き込み済み';

  @override
  String tncTxTestOk(String n) {
    return 'TNC に書き込みました（累計 $n フレーム）。無線機が送信しない場合は TNC 側の問題です。初期化文字列を試すか TxDelay を確認してください。';
  }

  @override
  String tncTxTestFail(String err) {
    return '書き込み失敗：$err';
  }

  @override
  String get tncNeedConnected => '先に TNC へ接続してください';

  @override
  String msgLenCounter(int chars, int bytes) {
    return '$chars/67 文字 · パケット $bytes/512 バイト';
  }

  @override
  String msgOverSpecAsk(int chars) {
    return 'このメッセージは $chars 文字で、APRS 規格の上限 67 文字を超えています。多くのクライアントは表示できますが、一部のクライアント／ゲートウェイは切り捨てまたは拒否するため、相手が解釈できない可能性があります。送信しますか？';
  }

  @override
  String msgOverServerLimit(int bytes, int over) {
    return 'パケットが $bytes バイトで、APRS-IS の 1 行上限 512 バイトを超えています。サーバーがパケットごと破棄する可能性があります（ヘッダーも届きません）。約 $over バイト短くしてください。';
  }

  @override
  String get msgSendAnyway => 'それでも送信';

  @override
  String get msgSpecLimitHint =>
      'APRS 規格では 1 通のメッセージは 67 文字以内が推奨です。長すぎる文本は一部のクライアントで欠けたり解析に失敗します。';

  @override
  String get msgBlockedTooLong => '送信を中止：パケットが APRS-IS の上限を超えています';

  @override
  String get beaconRfBeaconOff => 'RF ビーコンがオフ';

  @override
  String get beaconRfEnableHint =>
      'RF ソースでの自動送信には「RF ビーコン」を明示的に有効にする必要があります。それまでは位置を自動送信しません（カウントダウンも進みません）。';

  @override
  String get beaconRfEnableAction => 'RF ビーコンを有効化';

  @override
  String get beaconRfEnabled => 'RF ビーコンを有効化しました（間隔どおり自動送信します）';

  @override
  String get beaconRfEnableWarn => '送信はあなたのコールサインで行われます。免許の範囲内で運用してください';

  @override
  String get diagTitle => 'リンク自己診断';

  @override
  String get diagSubtitle => 'プロトコル・権限・デバイスのどこに問題があるか順に確認します';

  @override
  String get diagRun => '自己診断を実行';

  @override
  String get diagRunning => '診断中…';

  @override
  String diagPassed(int n) {
    return '$n 項目合格';
  }

  @override
  String diagFailed(int n) {
    return '$n 項目失敗';
  }

  @override
  String get diagHint => 'プロトコル回路は無線機なしでも実行できます。まずソフト側を切り分け、次にデバイスと配線を確認';

  @override
  String get diagTncSection => 'TNC（KISS / AX.25）';

  @override
  String get diagAudioSection => 'オーディオ（AFSK 1200）';

  @override
  String get diagKissEscape => 'KISS エスケープ';

  @override
  String get diagKissEscapeFail => 'KISS エスケープの復元に失敗（ソフト側の問題。デバイスを替えても解決しません）';

  @override
  String get diagAx25 => 'AX.25 フレーム';

  @override
  String get diagAx25Fail => 'AX.25 符号化に失敗（パケット形式が不正）';

  @override
  String diagAx25Mismatch(String got) {
    return 'AX.25 の往復が不一致。復号結果：$got';
  }

  @override
  String get diagFcs => 'FCS 検査';

  @override
  String get diagFcsFail => 'FCS 検査が異常（1 バイト変更は拒否されるべきです）';

  @override
  String get diagTncLoopback => 'TNC プロトコル回路';

  @override
  String diagTncLoopbackOk(int len) {
    return 'KISS/AX.25 の往復が一致（$len バイト）';
  }

  @override
  String get diagAfskLoopback => 'AFSK 変復調回路';

  @override
  String diagAfskLoopbackOk(int samples, int rate) {
    return '変調→復調が一致（$samples サンプル @${rate}Hz）';
  }

  @override
  String diagAfskLoopbackFail(int n) {
    return '$n フレームを復調（期待値は 1）';
  }

  @override
  String get diagAfskLevelFail => '波形の振幅が低すぎます（ほぼ無音）';

  @override
  String get diagPlatform => 'プラットフォーム対応';

  @override
  String diagPlatformOk(String name) {
    return '利用可能 · バックエンド $name';
  }

  @override
  String get diagTncPlatformNo => 'このプラットフォームは TNC リンクに未対応です';

  @override
  String get diagAudioPlatformWarn => 'リアルタイム音声は非対応 · WAV ファイル方式は利用できます';

  @override
  String get diagNoRealtime => '非リアルタイム';

  @override
  String get diagPermission => '録音権限';

  @override
  String get diagPermissionOk => '許可済み';

  @override
  String get diagSkipped => 'スキップ（未対応プラットフォーム）';

  @override
  String get diagCapture => 'オーディオ入力';

  @override
  String diagCaptureOk(int bytes, int rate) {
    return '$bytes バイト受信 @${rate}Hz';
  }

  @override
  String get diagCaptureNoData => '音声データが届きません。入力デバイスと権限を確認してください';

  @override
  String diagCaptureFailed(String err) {
    return '入力を開始できません：$err';
  }

  @override
  String get diagSpeaker => 'スピーカー出力';

  @override
  String get diagSpeakerOk => 'テスト音を再生しました';

  @override
  String diagSpeakerFail(String err) {
    return '再生に失敗：$err';
  }

  @override
  String get diagFileIo => 'WAV ファイル入出力';

  @override
  String diagFileIoOk(int rate) {
    return '書き込み→読み出し→復調が一致 @${rate}Hz';
  }

  @override
  String diagFileWriteFail(String err) {
    return 'ファイル書き込みに失敗：$err';
  }

  @override
  String get diagFileReadFail => 'ファイル読み出しに失敗';

  @override
  String get diagFileDecodeFail =>
      'ファイル内の音声からパケットを復調できません（AFSK 1200 の録音ではない可能性）';

  @override
  String get connAudioSourceHint => 'オーディオモードではサーバー・フィルタ・KISS 設定は使いません';

  @override
  String get testTxTitle => 'テスト送信';

  @override
  String get testTxDesc => 'ステータスパケットを送信し、実際に電波に出るか確認します';

  @override
  String get testTxAction => 'テストフレームを送信';

  @override
  String get testTxSent => 'テストフレームをリンクに渡しました';

  @override
  String testTxFail(String err) {
    return 'テストフレーム送信に失敗：$err';
  }

  @override
  String get testTxNeedsConnect => '先にリンクを接続してください';

  @override
  String get testTxHint =>
      'これは**実際の送信**です（ステータスパケット、位置情報なし）。自分のコールサインと免許の範囲内で運用してください';

  @override
  String get audioStatsTitle => 'オーディオ統計';

  @override
  String audioStatRx(int n) {
    return '受信 $n フレーム';
  }

  @override
  String audioStatTx(int n) {
    return '送信 $n フレーム';
  }

  @override
  String audioStatDrop(int n) {
    return '送信中に $n バイト破棄';
  }

  @override
  String get audioRestart => 'オーディオリンクを再起動';

  @override
  String get audioTxDisabled => '「送信を許可」がオフ — 受信のみ';

  @override
  String get audioLoopbackHint =>
      '自己検査は実際に変調→復調を行います。Android では送信中マイクを一時停止します（半二重）';

  @override
  String get notifAudioConnected => 'オーディオリンク接続中';

  @override
  String get notifAudioDisconnected => 'オーディオリンク切断';

  @override
  String connConnectingAudio(String name) {
    return 'オーディオを開いています（$name）…';
  }

  @override
  String connAudioConnected(String rate) {
    return 'オーディオリンク接続 · $rate';
  }

  @override
  String connRetryAudio(int seconds) {
    return 'オーディオを開けません · $seconds秒後に再試行…';
  }

  @override
  String connRetryAudioDetail(String detail, int seconds) {
    return 'オーディオ失敗（$detail）· $seconds秒後に再試行…';
  }

  @override
  String connAudioLinkLost(int seconds) {
    return 'オーディオリンク切断 · $seconds秒後に再接続…';
  }

  @override
  String connAudioPositionSent(String call) {
    return 'オーディオ送信 · 位置を送信しました ($call)';
  }

  @override
  String get dataSourceAudio => 'オーディオ（サウンドカード）';

  @override
  String get dataSourceAudioDesc => 'マイク／スピーカーまたはサウンドカード接続で AFSK 1200 を送受信';

  @override
  String get audioSettings => 'オーディオ（サウンドカード TNC）';

  @override
  String get audioSettingsSubtitle => 'サウンドカードで AFSK 1200 パケットを送受信';

  @override
  String get audioBackend => 'オーディオバックエンド';

  @override
  String get audioBackendMode => 'オーディオエンジン';

  @override
  String get audioBackendAuto => '自動（WASAPI 優先）';

  @override
  String get audioBackendWasapi => 'WASAPI';

  @override
  String get audioBackendWinmm => 'winmm（互換モード）';

  @override
  String get audioBackendTip =>
      'WASAPI は形式の自動変換とシステムループバックに対応します。winmm は互換用のフォールバックです。';

  @override
  String get audioLoopback => 'システム再生をキャプチャ（ループバック）';

  @override
  String get audioLoopbackTip =>
      '仮想ケーブルなしで PC の再生音を取り込みます。USB 無線機/サウンドカード入力を取り込むときはオフにしてください。';

  @override
  String get audioLoopbackDeviceHint => '表示中は再生デバイス（システムループバック）です';

  @override
  String get audioBackendChanged => 'オーディオエンジンを変更しました。再接続で反映されます';

  @override
  String get audioWasapiFallback => 'WASAPI を利用できないため winmm にフォールバックしました';

  @override
  String get audioUnsupported => 'このプラットフォームはリアルタイム音声に未対応です（WAV ファイル方式は利用可）';

  @override
  String get audioNeedPermission => '録音権限（RECORD_AUDIO）が必要です。許可して再試行してください';

  @override
  String get audioCaptureTitle => 'オーディオ入力';

  @override
  String get audioCaptureDesc => 'マイク／ライン入力から AFSK 1200 を復調';

  @override
  String get audioCaptureStart => '入力を開始';

  @override
  String get audioCaptureStop => '入力を停止';

  @override
  String get audioSampleRate => 'サンプルレート';

  @override
  String get audioSampleRateTip =>
      '22050Hz はサウンドカード TNC の一般的な値です。非対応なら 44100/48000 を使用。変更すると入力が再起動します';

  @override
  String get audioLevel => '入力レベル';

  @override
  String get audioLevelTip => '信号があるとメーターが上がり、AFSK を受信すると「復調ロック」が点灯します';

  @override
  String get audioSynced => '復調ロック';

  @override
  String get audioUnlocked => '未ロック';

  @override
  String audioBadFrames(int n) {
    return '復調中断 $n 回（ノイズ／同期外れ）';
  }

  @override
  String get audioBaud => 'ビットレート';

  @override
  String get audioTones => 'トーン（マーク／スペース）';

  @override
  String get audioTxTitle => 'オーディオ送信';

  @override
  String get audioTxDesc => '送信前にチャネルを監視して衝突を避けます';

  @override
  String get audioTxEnabled => '送信を許可';

  @override
  String get audioTxEnabledTip => 'オフにすると受信のみ。ビーコンを聞くだけのときに便利です';

  @override
  String get audioTxDelayTip => '送信前のプリアンブル長。相手の復調ロックと無線機 PTT 立ち上げに必要です';

  @override
  String get audioToneMark => 'マーク周波数 (Hz)';

  @override
  String get audioToneSpace => 'スペース周波数 (Hz)';

  @override
  String get audioMarkTip => 'Bell 202 はマーク 1200Hz／スペース 2200Hz。許容は数 Hz のみです';

  @override
  String get audioSpaceTip => 'スペース音。マークと合わせて FSK シフト（標準 1000Hz）を決めます';

  @override
  String get audioBaudTip => 'VHF の APRS は常に 1200 bd（Bell 202）。300 は HF 用です';

  @override
  String get audioTxDelayLabel => '送信プリアンブル (ms)';

  @override
  String get audioTnc2Tip => '形式 SRC>DEST,PATH:info（例：BG7LZQ-9>APALOC:>TEST）';

  @override
  String get audioCsmaWait => 'チャネル空き待ち (ms)';

  @override
  String get audioCsmaWaitTip => 'チャネル使用中に待つ最大時間。0 で即時送信';

  @override
  String get audioStopTx => '送信を停止';

  @override
  String get audioWavTitle => 'WAV ファイル方式';

  @override
  String get audioWavDesc => '録音をオフライン復調、またはパケットを音声ファイルに書き出し';

  @override
  String get audioWavPath => 'ファイルパス';

  @override
  String get audioWavDecodeAction => 'この WAV を復調';

  @override
  String get audioWavExportAction => 'このパケットを書き出し';

  @override
  String get audioWavTnC2 => '書き出すパケット (TNC2)';

  @override
  String get audioWavNone => 'パケットを復調できません（AFSK 1200 の録音ではない可能性）';

  @override
  String audioWavFound(int n) {
    return '$n 件のパケットを復調';
  }

  @override
  String audioWavWritten(String path) {
    return '$path に書き出しました';
  }

  @override
  String audioWavFailed(String err) {
    return 'ファイル入出力に失敗：$err';
  }

  @override
  String connTncConnected(String arg) {
    return 'TNC 接続済み · $arg';
  }

  @override
  String connTncPositionSent(String arg) {
    return 'TNC 接続済み · 位置を送信しました ($arg)';
  }

  @override
  String connRetryTnc(int n) {
    return 'TNC 接続失敗 · $n 秒後に再試行…';
  }

  @override
  String connRetryTncDetail(String e, int n) {
    return 'TNC 接続失敗（$e）· $n 秒後に再試行…';
  }

  @override
  String connTncLinkLost(int n) {
    return 'TNC リンク切断 · $n 秒後に自動再接続…';
  }

  @override
  String get tncErrNoDevice => 'TNC デバイスが未登録';

  @override
  String get tncErrUnsupported => 'このプラットフォームは未対応';

  @override
  String get tncErrNotConnected => 'リンク未接続';

  @override
  String get tncErrOpenRead => 'デバイスを読み取り用に開けません';

  @override
  String get tncErrOpenWrite =>
      'デバイスを書き込み用に開けません。Windows の COM ポートは占有型です。他のソフトが使用していないか確認してください';

  @override
  String get tncErrBadFormat => 'パケット形式が不正';

  @override
  String get tncErrFrameTooLong => 'フレーム長が上限を超えています';

  @override
  String get tncErrTimeout => 'タイムアウト';

  @override
  String get translateMyLang => '自分の言語';

  @override
  String get translateMyLangHint => '相手からのメッセージはこれを訳先にします';

  @override
  String get translatePeerLang => '相手の言語';

  @override
  String get translatePeerUnknownHint => '相手のメッセージから自動判定します';

  @override
  String get translateLearned => '自動判定済み';

  @override
  String get translatePeerUnknown =>
      '相手の言語が不明です。翻訳設定で指定するか、相手のメッセージを数件受信すると自動判定されます';

  @override
  String get translateSideIncoming => '受信';

  @override
  String get translateSideOutgoing => '送信';

  @override
  String get translateToMeTag => '自分向け';

  @override
  String get translateToPeerTag => '相手が読む文';

  @override
  String get translateContrast => '原文と訳文を並べて表示';

  @override
  String get translateContrastTip => 'オフにすると訳文のみ表示（原文は長押しで確認できます）';

  @override
  String get translateProviderFree => '無料（キー不要）';

  @override
  String get translateProviderFreeDesc => 'すぐ使えます · 公開エンドポイントのため制限や不安定さがあります';

  @override
  String translateFreeFailed(String e) {
    return '無料エンドポイントが利用できません（$e）· 設定で Google / Baidu / カスタムに切り替えられます';
  }

  @override
  String get translateProviderAuto => '自動（推奨）';

  @override
  String get translateProviderAutoDesc =>
      '複数のキー不要エンドポイントを順に試し、実際に翻訳できた結果を採用します';

  @override
  String get translateProviderGooglePublic => 'Google 公開エンドポイント（キー不要）';

  @override
  String get translateProviderGooglePublicDesc =>
      '品質は良好ですが、レート制限（429）を受けることがあります';

  @override
  String get translateProviderMyMemory => 'MyMemory（キー不要）';

  @override
  String get translateProviderMyMemoryDesc =>
      '公式の無料 API ですが翻訳メモリであり、一致がないと原文をそのまま返します';

  @override
  String get translateProviderLibre => 'LibreTranslate（自前ホスト可）';

  @override
  String get translateProviderLibreDesc =>
      'オープンソースで自前ホストが最も確実。公共インスタンスはキーが必要で中国語非対応のことも多い';

  @override
  String get translateLibreUrl => 'インスタンス URL';

  @override
  String get translateLibreKey => 'インスタンス API キー（公共は必要、自前ホストは空で可）';

  @override
  String get translateUsedProvider => '今回の使用先';

  @override
  String get translateUntranslated =>
      'エンドポイントが実際には翻訳していません（原文を返しました）。次の候補を試しました';

  @override
  String translateAutoAllFailed(String e) {
    return 'キー不要のエンドポイントがすべて失敗しました（$e）· 設定で Google / Baidu のキーか自前インスタンスに切り替えてください';
  }

  @override
  String get translateLangUnsupported =>
      'このプロバイダはその言語への翻訳に対応していません · 「自動」か別のプロバイダをお試しください';

  @override
  String get translateLangScopeNote =>
      'プロバイダごとに対応語種が異なります（例：Baidu 標準版はインドネシア語 id に対応。ただし全方向ではありません）。非対応の場合は自動か別プロバイダを案内します';

  @override
  String get langNameZh => '中国語（簡体）';

  @override
  String get langNameZhTw => '中国語（繁体）';

  @override
  String get langNameEn => '英語';

  @override
  String get langNameJa => '日本語';

  @override
  String get langNameKo => '韓国語';

  @override
  String get langNameEs => 'スペイン語';

  @override
  String get langNameFr => 'フランス語';

  @override
  String get langNameDe => 'ドイツ語';

  @override
  String get langNameRu => 'ロシア語';

  @override
  String get langNamePt => 'ポルトガル語';

  @override
  String get langNameIt => 'イタリア語';

  @override
  String get langNameId => 'インドネシア語';

  @override
  String get langNameTh => 'タイ語';

  @override
  String get langNameVi => 'ベトナム語';

  @override
  String get langNameAr => 'アラビア語';

  @override
  String get translateOutgoing => '送信前に相手の言語へ翻訳';

  @override
  String get translateOutgoingTip =>
      'オンにすると送信時に相手の言語へ翻訳してから送信します。相手が読める言語か確認してください';

  @override
  String get translateInput => '入力を翻訳';

  @override
  String translateOutPreview(String text) {
    return '送信内容：$text';
  }

  @override
  String translateOutPreviewHint(String lang) {
    return '$lang に翻訳済み · 送信でこの内容を発信します';
  }

  @override
  String get translateOutCancel => '翻訳を取消';

  @override
  String get translateOutNeedPeer => '相手の言語が不明です。会話の翻訳設定で指定してください';

  @override
  String translateSentAs(String text) {
    return '相手の言語で送信：$text';
  }

  @override
  String translateTooLongAfter(int n) {
    return '訳文が長さ上限（$n 文字）を超えたため送信しません';
  }

  @override
  String get dateToday => '今日';

  @override
  String get dateYesterday => '昨日';

  @override
  String dateDividerFull(int y, int m, int d, String w) {
    return '$y年$m月$d日 $w';
  }

  @override
  String dateWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': '月',
      '2': '火',
      '3': '水',
      '4': '木',
      '5': '金',
      '6': '土',
      '7': '日',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get translate => '翻訳';

  @override
  String get translateText => 'テキストを翻訳';

  @override
  String get translateSettings => '翻訳設定';

  @override
  String get translateSettingsSubtitle => '翻訳プロバイダ、言語、自動翻訳';

  @override
  String get translateProvider => '翻訳プロバイダ';

  @override
  String get translateProviderGoogle => 'Google 翻訳';

  @override
  String get translateProviderBaidu => 'Baidu 翻訳';

  @override
  String get translateProviderCustom => 'カスタム';

  @override
  String get translateGoogleKey => 'Google API キー';

  @override
  String get translateGoogleKeyTip =>
      'Google Cloud Translation v2 の API キー。Google Cloud コンソールで取得してください';

  @override
  String get translateBaiduAppId => 'Baidu App ID';

  @override
  String get translateBaiduKey => 'Baidu シークレットキー';

  @override
  String get translateBaiduTip =>
      'Baidu 翻訳オープンプラットフォームで「汎用テキスト翻訳」を申請してください。キーは端末内のみに保存されます';

  @override
  String get translateCustomUrl => 'エンドポイント URL';

  @override
  String get translateCustomMethod => 'HTTP メソッド';

  @override
  String get translateCustomHeaders => 'ヘッダー (JSON)';

  @override
  String get translateCustomBody => 'ボディテンプレート';

  @override
  String translateCustomBodyTip(String text, String from, String to) {
    return '使用可能なプレースホルダ：$text 原文、$from 元の言語、$to 翻訳先の言語。GET の場合は無視されます';
  }

  @override
  String get translateCustomResultPath => '結果の JSON パス';

  @override
  String get translateCustomResultPathTip =>
      'ドット区切りのパス、配列は番号。例 data.translations.0.translatedText';

  @override
  String get translateTest => '翻訳をテスト';

  @override
  String translateTestOk(String text) {
    return 'プロバイダは利用可能：$text';
  }

  @override
  String get translateNeedConfig => '先に翻訳プロバイダを設定してください';

  @override
  String translateFailed(String e) {
    return '翻訳に失敗：$e';
  }

  @override
  String get translateTargetLang => '翻訳先';

  @override
  String get translateSourceLang => '原文の言語';

  @override
  String get translateAuto => '受信メッセージを自動翻訳';

  @override
  String get translateAutoTip => 'この会話のみに適用されます。受信メッセージだけを翻訳します';

  @override
  String get translateShowOriginal => '原文を表示';

  @override
  String get translateShowTranslation => '訳文を表示';

  @override
  String get translateRetry => '再翻訳';

  @override
  String get translateTranslating => '翻訳中…';

  @override
  String get translateCopyOriginal => '原文をコピー';

  @override
  String get translateCopyResult => '訳文をコピー';

  @override
  String get translateLangAuto => '自動検出';

  @override
  String get translateSameLang => '訳文が原文と同じです · 翻訳不要か、プロバイダが翻訳できなかった可能性があります';

  @override
  String get translateNotNeeded => '翻訳の必要がない内容です（数字 / 記号 / コールサイン）';

  @override
  String translateBubbleCount(int n) {
    return '$n 件を翻訳';
  }

  @override
  String get translatePrivacyNote =>
      '翻訳はメッセージ本文を選択した第三者のサービスへ送信します。プライバシーはご自身でご判断ください';

  @override
  String get notifTncConnected => 'TNC 接続済み';

  @override
  String get notifTncDisconnected => 'TNC 未接続';

  @override
  String get dataSourceTitle => 'データソース';

  @override
  String get dataSourceSubtitle => 'パケットの取得元';

  @override
  String get dataSourceAprsIs => 'APRS-IS';

  @override
  String get dataSourceAprsIsDesc => 'インターネット経由で世界の APRS 網に接続';

  @override
  String get dataSourceTnc => 'TNC';

  @override
  String get dataSourceTncDesc => 'Bluetooth／シリアルの TNC 経由で無線機から直接送受信';

  @override
  String get dataSourceSwitchHint => 'データソースを切り替えると現在の接続は切断されます';

  @override
  String get honorResetRow => '既読の名誉を消去';

  @override
  String get honorResetTitle => '既読の名誉を消去しますか？';

  @override
  String get honorResetConfirm => '「既読」の記録を消去します。次回起動時に、現在持っている名誉がすべて再表示されます。';

  @override
  String get honorResetButton => '消去';

  @override
  String get honorResetDone => '既読の名誉を消去しました';

  @override
  String get heatLevel => 'ヒートマップの強さ';

  @override
  String get heatLevelLow => '弱';

  @override
  String get heatLevelMid => '中';

  @override
  String get heatLevelHigh => '強';

  @override
  String get mapLabelsAlways => '地図ラベルを常に表示';

  @override
  String get mapRecent => '最近のみ';

  @override
  String get mapLabelsAlwaysDesc => '台局数やズームに関係なく、すべての局のコールサインラベルを地図に表示します。';

  @override
  String get startFromFavorites => 'お気に入りの局から始める';

  @override
  String get boxConnectAction => 'ボックスに接続';

  @override
  String get boxLinkUnsupported =>
      'このプラットフォームはボックス接続に対応していません（Bluetooth または USB シリアルが必要）';

  @override
  String get boxNoDevicePaired =>
      'デバイスが見つかりません。先にシステムの Bluetooth 設定でボックスをペアリングするか、USB シリアルケーブル（OTG）を接続してください';

  @override
  String get dataNoticeTitle => 'データとネットワークの告知';

  @override
  String get dataNoticeBody =>
      'サードパーティの APRS サーバーに接続するかどうかは、ご自身の判断です。本ソフトはサーバーアドレスの提供・運営・推奨を一切行いません。\n\n接続すると、コールサイン・位置・メッセージなどが当該サーバーと APRS-IS 網を通じて送信され、第三者が受信・保存・公開アーカイブする可能性があります。APRS は平文です。国家機密・営業秘密・個人情報・機微な位置情報を送らないでください。\n\n接続するサーバーとご自身の利用が法令に適合していることをご自身で確認し、国外移転・個人情報の処理・無線管理などに伴う責任を負っていただきます。当方はいかなるサーバーも運営しておらず、第三者サーバーとの提携・代理関係もありません。\n\n「同意して接続」を押すと、上記を読み・理解し・受け入れたものとみなします（利用規約 2.4／2.5／4.8 参照）。';

  @override
  String get dataNoticeAccept => '同意して接続';

  @override
  String get dataNoticeDecline => '今はしない';

  @override
  String get blTitle => 'この端末は利用を制限されています';

  @override
  String get agentAuthTitle => 'エージェントには認可が必要です';

  @override
  String get agentAuthBody =>
      'エージェントは一般ユーザーには公開されていません。承諾書をダウンロードして記入し、下記のメールアドレスへ送信してください。承認されると、あなたのコールサインが認可リストに追加され、アプリが公式サイトから取得します。';

  @override
  String get agentAuthCallLabel => 'この端末のコールサイン';

  @override
  String get agentAuthStep1Title => '承諾書をダウンロード';

  @override
  String get agentAuthStep1Desc => '下の「承諾書をダウンロード」をタップすると、ブラウザで承諾書全文が開きます。';

  @override
  String get agentAuthStep2Title => '記入して送信';

  @override
  String get agentAuthStep2Desc => '承諾書に記入のうえ、次の宛先へ送信してください：';

  @override
  String get agentAuthStep3Title => '審査後に再確認';

  @override
  String get agentAuthStep3Desc =>
      '承認後「再確認」をタップすると有効になります。リストはブロックリストと同じ仕組みで、公式サイトから取得します。';

  @override
  String get agentAuthDownload => '承諾書をダウンロード';

  @override
  String get agentAuthEmail => 'メールで送信';

  @override
  String get agentAuthMailTo => '申請先：';

  @override
  String get agentAuthMailSubject => 'エージェント認可申請';

  @override
  String get agentAuthMailBody =>
      'こんにちは。APRSLocus のエージェント機能の利用を申請します。承諾書の内容を正確に記入し、遵守することを約束します。私のコールサインは次のとおりです：';

  @override
  String get agentAuthRecheck => '認可を再確認';

  @override
  String get agentAuthChecking => '確認中…';

  @override
  String get agentAuthBack => '今はしない';

  @override
  String get agentAuthGranted => '認可を確認しました。エージェントを有効にしました';

  @override
  String get agentAuthStillPending => 'まだ認可を確認できません。審査中かもしれません';

  @override
  String get agentAuthHint => 'エージェント機能の利用には認可が必要です。このコールサインは認可リストにありません。';

  @override
  String get blBody =>
      '利用規約 8.2 に基づき、規約に違反する方の利用を制限・停止・終了できるものとします。この端末（コールサインまたはインストール識別子）は制限リストに含まれているため、本ソフトは利用できません。';

  @override
  String get blReason => '理由';

  @override
  String get blMatched => '一致した項目';

  @override
  String get blId => 'インストール識別子';

  @override
  String get blContact =>
      '誤りだと思われる場合は、GitHub リポジトリで Issue を作成し、上のインストール識別子を添えてください。照合できるのはそれだけです。';

  @override
  String get blRetry => '再確認';

  @override
  String get blChecking => '確認中…';

  @override
  String get donateNotice =>
      'ご支援は完全に任意です：機能・優先サポート・サービスを約束するものではなく、返金もできません。未成年の方は保護者の同意を得てからお願いします。';

  @override
  String get boxDeviceTitle => 'APRSlocusBOX';

  @override
  String get boxDeviceDesc => '小箱：接続してスマホから設定変更・位置供給・ビーコン送信';

  @override
  String get boxBindTitle => '箱の接続';

  @override
  String get boxModeTip =>
      '箱のリンクモードを bt か both にしないと Bluetooth は使えません。wifi モードでは USB シリアルで接続してください。link と bt は箱の再起動で反映されます。';

  @override
  String get boxBtLinkWarn =>
      '箱は link = wifi です：Bluetooth 管理は使えません。bt/both に変えて再起動するか、USB シリアルを使ってください。';

  @override
  String get boxBaud => 'シリアル速度（USB / デスクトップ）';

  @override
  String get boxStatTitle => '箱の状態';

  @override
  String get boxStatLinkMode => 'リンクモード';

  @override
  String get boxStatBeacon => '自動ビーコン';

  @override
  String get boxStatHost => 'APRS-IS サーバー';

  @override
  String get boxStatGps => 'GPS ボーレート';

  @override
  String get boxStatEvents => 'イベント数';

  @override
  String get boxLastEvent => '最新イベント';

  @override
  String get boxNoEventYet => 'イベントはまだありません';

  @override
  String get boxModeTitle => 'ページモード';

  @override
  String get boxModeHint =>
      '自動はボックスの設定から判別します。AI Passport カードモードはカード専用設定、汎用モードは APRS-IS / ビーコン / 無線機の設定を表示します。';

  @override
  String get boxModeLabel => 'モード';

  @override
  String get boxModeAuto => '自動';

  @override
  String get boxModeCard => 'AI Passport カードモード';

  @override
  String get boxModeGeneric => '汎用モード';

  @override
  String get boxModeCurrent => '現在のモード';

  @override
  String get boxAiDesc => 'AI Passport カード：スマートフォンがデータを送り、画面にレーダー・位置・局を表示します';

  @override
  String get boxAiSettingsTitle => 'AI Passport 専用設定';

  @override
  String get boxAiSettingsHint => '設定はカードに保存されます。項目をタップして編集し、保存するとすぐ反映されます。';

  @override
  String get boxAiName => 'デバイス名';

  @override
  String get boxAiSsid => 'SSID';

  @override
  String get boxAiBright => '画面の明るさ（20–100）';

  @override
  String get boxAiDim => '自動減光（秒、0=オフ）';

  @override
  String get boxAiDimPct => '減光時の明るさ（0–40）';

  @override
  String get boxAiSleep => '自動スリープ（秒、0=オフ）';

  @override
  String get boxAiBeep => 'ボタン音';

  @override
  String get boxAiBeepVol => 'ボタン音の音量（0–100）';

  @override
  String get boxAiPageNear => '近隣ページを表示';

  @override
  String get boxAiPageEvt => 'イベントページを表示';

  @override
  String get boxAiBle => 'Bluetooth';

  @override
  String get boxAiRadar => 'レーダー距離（km、0=自動）';

  @override
  String get boxAiRadarTip => '0 = 最遠局に合わせて自動選択、1–500 = 固定 km（範囲外の局はコンパスの縁に表示）';

  @override
  String get boxAiRadarInvalid => '0〜500 の整数を入力してください（0 = 自動）';

  @override
  String get boxCfgTitle => '箱の設定';

  @override
  String get boxCfgSubtitle => 'キー名は箱のドキュメントと同じです。項目をタップして変更します';

  @override
  String get boxCfgRead => '設定を読み込む';

  @override
  String get boxCfgEmpty => '設定はまだ読めていません — 接続してから読み込んでください';

  @override
  String get boxCfgRebootHint => 'link と bt は起動時設定です：箱の再起動で反映されます';

  @override
  String get boxCfgSent => '箱へ送信しました';

  @override
  String get boxCfgEditTitle => '設定を変更';

  @override
  String get boxCfgEditHint => 'CFG キー=値を送信します。空欄は値を消去します';

  @override
  String get boxCfgMasked => 'パスワードは表示されません：空欄なら変更なし、新しい値だけ書き込まれます';

  @override
  String get boxCfgNoChange => '変更なし（パスワードは非表示）';

  @override
  String get boxFeedTitle => '位置を箱へ供給';

  @override
  String get boxFeedSubtitle => '箱に GPS がないときに使います。供給した位置は 60 秒有効です';

  @override
  String get boxFeedAuto => '自動で位置を供給（30 秒ごと）';

  @override
  String get boxFeedSend => '現在位置を送信';

  @override
  String get boxFeedStop => '供給を停止';

  @override
  String get boxFeedNoFix => 'スマホ側にまだ位置がありません — 先にホームで測位してください';

  @override
  String get boxActTitle => '箱の操作';

  @override
  String get boxActBeacon => '今すぐビーコン';

  @override
  String get boxActStatus => 'ステータス';

  @override
  String get boxActNet => 'APRS-IS 再接続';

  @override
  String get boxActClear => '局リストを消去';

  @override
  String get boxActTest => '書式セルフテスト';

  @override
  String get boxActReboot => '箱を再起動';

  @override
  String get boxPushTitle => 'スマホの状態を箱へ';

  @override
  String get boxPushStatus => 'リアルタイム状態を送る（心拍 / 速度 / カウントダウン / 距離 / 近くの局）';

  @override
  String get boxPushHint =>
      '箱の PHONE ページに表示します。箱の画面に描くだけで電波は出しません。位置の供給とは別物です。';

  @override
  String get boxPassHint =>
      '箱の APRS-IS passcode が -1（**受信のみ**）です：送信するには下の `pass` を自分の passcode に変えてください（**SSID 無しの基本コールサイン**のものです）';

  @override
  String get boxEvtTitle => '箱のイベント';

  @override
  String get dataSourcePkwdwpl => 'ウェイポイント（Kenwood / Yaesu）';

  @override
  String get dataSourcePkwdwplDesc =>
      'Bluetooth/シリアルで無線機が出力する航点文（Kenwood \$PKWDWPL / Yaesu \$GPWPL）を読み取ります（受信のみ）';

  @override
  String get dataSourcePkwdwplHint =>
      'ウェイポイント は**受信専用**リンクです。局を受信しますが送信には使われません（送信は APRS-IS / TNC / オーディオを使用）';

  @override
  String connConnectingPkwdwpl(String arg) {
    return 'ウェイポイント に接続中（$arg）…';
  }

  @override
  String connPkwdwplConnected(String arg) {
    return 'ウェイポイント 接続済み · $arg';
  }

  @override
  String get pkwdwplDeviceTitle => 'ウェイポイント デバイス';

  @override
  String get pkwdwplDeviceDesc => '無線機のポートを登録し、航点の受信状態を確認します';

  @override
  String get k10DeviceTitle => 'Quansheng UV-K10 Pro';

  @override
  String get k10DeviceDesc => 'UV-K10 Pro：Bluetooth 受信、USB / Bluetooth 設定';

  @override
  String get k10WaitingDesc => '有効 · 無線機の接続待ち';

  @override
  String get k10Unsupported =>
      'Android の Bluetooth と Android、Linux、Windows の USB 設定に対応します';

  @override
  String get k10BindTitle => '無線機の接続';

  @override
  String get k10BindSubtitle =>
      '無線機のメニューで APRS と Bluetooth をオンにしてから、スキャンしてデバイスを選択してください';

  @override
  String get k10Hint =>
      '接続すると、無線機が受信した APRS 局が地図に自動表示されます。データが来ない場合は、現在のチャンネルに APRS 通信があるか確認し、下のログで生フレームを確認してください。';

  @override
  String get k10StatTitle => '受信統計';

  @override
  String get k10Frames => '受信フレーム';

  @override
  String get k10LastRx => '最終受信';

  @override
  String get k10RxBytes => '受信バイト';

  @override
  String get k10LastFrame => '最後のフレーム';

  @override
  String get k10NoFrame => 'APRS フレームはまだありません';

  @override
  String get k10LogEmpty => 'K10 ログはまだありません';

  @override
  String get k10AprsSettings => '無線機の APRS 設定';

  @override
  String get k10AprsModeHint => '接続後、「無線機から読み取る」をタップして現在の APRS 設定を読み込みます。';

  @override
  String get k10AprsConnect => '先にデバイス画面で無線機を接続してください。';

  @override
  String get k10AprsRead => '無線機から読み取る';

  @override
  String get k10AprsWrite => '無線機に保存';

  @override
  String get k10AprsWorking => '無線機の前の処理が進行中です。';

  @override
  String get k10AprsCommError => '無線機から有効な応答がありませんでした。接続を確認して再度読み取ってください。';

  @override
  String get k10AprsUnsupportedFirmware => 'この無線機のファームウェアまたは設定バージョンは未対応です。';

  @override
  String get k10AprsReadOnlyFirmware => 'このファームウェアでは APRS 設定を読み取れます。';

  @override
  String get k10AprsProtected =>
      '無線機に書き込みパスワードが設定されています。認証に対応した書き込みソフトを使用してください。';

  @override
  String get k10AprsEmpty =>
      '無線機から空の APRS 設定が返されました。対象の無線機に接続していることを確認し、再度読み取ってください。';

  @override
  String get k10AprsConflict => '無線機または設定が変わりました。再度読み取ってから編集してください。';

  @override
  String get k10AprsUncertain => '一部の変更が書き込まれた可能性があります。再度読み取って確認してください。';

  @override
  String k10AprsInvalid(String field) {
    return '「$field」の入力を確認してください。';
  }

  @override
  String get k10AprsSaved => '保存して読み戻しを確認しました。無線機の EXIT でホーム画面に戻ると設定が反映されます。';

  @override
  String get k10AprsWriteAndReboot => '保存して再起動';

  @override
  String get k10AprsRebootHint =>
      '保存内容を確認した後、アプリは無線機に再起動を要求し、現在の接続を切断します。スマートフォンの位置を使う場合は、再接続後に位置情報を同期してください。';

  @override
  String get k10AprsRebootSent =>
      '保存内容を確認し、再起動コマンドを送信しました。無線機がホーム画面に戻るまでお待ちください。';

  @override
  String get k10AprsRebootUnconfirmed =>
      '設定は保存されました。再起動コマンドの送信を確認できなかったため、無線機を手動で再起動して設定を反映してください。';

  @override
  String get k10UsbHint =>
      'USB データケーブルを接続し、無線機を USB プログラミングモードにします。USB で設定を読み書きできます。APRS のリアルタイム受信には Bluetooth を使用します。';

  @override
  String get k10HistoryTitle => '無線機の APRS 履歴';

  @override
  String get k10HistoryInbox => '受信箱';

  @override
  String get k10HistoryOutbox => '送信箱';

  @override
  String get k10HistoryReports => 'ビーコンとレポート';

  @override
  String get k10HistoryAuto => '接続時に履歴を取得';

  @override
  String get k10HistoryAutoPaused =>
      'Bluetooth の読み取りに失敗したため、履歴の自動取得を一時停止しました。手動で読み取りに成功すると再開します。';

  @override
  String get k10HistoryMinutes => '直近15分';

  @override
  String k10HistoryHours(int hours) {
    return '直近$hours時間';
  }

  @override
  String get k10HistoryEmpty => 'ローカル履歴はまだありません。';

  @override
  String get k10HistoryNoTime => '無線機の時刻は不明';

  @override
  String get k10HistoryLocal => '選択した分類を手動で読み込みます。履歴はこの端末に保存されます。';

  @override
  String get k10HistoryFirmware =>
      '履歴の読み込みには中国語版 8.01.49 以降の 8.01 系列と英語版 8.02 系列に対応しています。';

  @override
  String get k10HistoryFailed =>
      '履歴を読み込めないか、保存できませんでした。無線機の書き込みモードを確認してから再試行してください。';

  @override
  String get k10ChannelAprs => 'メモリーチャンネルの APRS 設定';

  @override
  String get k10ChannelNumber => 'メモリーチャンネル番号（1–999）';

  @override
  String get k10ChannelRx => 'このチャンネルで APRS を受信';

  @override
  String get k10ChannelPtt => 'PTT ビーコン（BOT 押下 / EOT 解放）';

  @override
  String get k10ChannelTxPreset => 'APRS 送信チャンネル';

  @override
  String k10ChannelCorresponding(String channel) {
    return '対応チャンネル $channel';
  }

  @override
  String get k10ChannelCurrent => '現在のチャンネル';

  @override
  String get k10AprsFinishDraft =>
      '一度に編集できる設定は一つのグループです。現在の変更を保存するか、元の値に戻してください。';

  @override
  String get k10ChannelEmpty => 'このメモリーチャンネルは空です。無線機に登録済みのチャンネル番号を入力してください。';

  @override
  String get k10UsbLineCodingFailed =>
      'K10 Pro の USB シリアルポートを設定できませんでした。無線機を USB プログラミングモードにして再接続してください。';

  @override
  String get k10AprsBeacon => 'ビーコン設定';

  @override
  String get k10AprsFormat => 'ビーコン形式';

  @override
  String get k10AprsSource => 'ビーコンの位置情報源';

  @override
  String get k10AprsNormalFormat => '標準 APRS';

  @override
  String get k10AprsRadioGps => '無線機の GPS';

  @override
  String get k10AprsFixed => 'ビーコンの固定位置';

  @override
  String get k10AprsPositionFieldsHint =>
      '以下の座標と高度は無線機に保存された固定ビーコン設定であり、無線機 GPS の現在値ではありません。無線機 GPS やスマートフォン位置を選択しても、この欄は自動更新されません。空欄は未設定または無効です。';

  @override
  String get k10AprsAppPosition => 'APP の現在の有効位置';

  @override
  String get k10AprsFillFixedPosition => 'APP の現在位置を固定ビーコンに入力';

  @override
  String get k10AprsFillFixedHint =>
      '下書きに入力するだけで、位置ソースの変更、送信、保存はしません。固定位置を使う場合は固定ビーコン位置を選んで保存してください。スマートフォン位置はソースを保存した後に同期します。';

  @override
  String get k10AprsPhone => 'スマートフォンの位置';

  @override
  String get k10AprsPhoneHint =>
      '先に位置情報源をスマートフォンに設定して保存し、APRSLocus の現在位置を同期します。無線機を再起動したら再同期してください。';

  @override
  String get k10AprsSyncPosition => '現在位置を同期';

  @override
  String get k10AprsPositionSynced => '現在位置を無線機に同期しました。';

  @override
  String get k10AprsNoFix => 'APRSLocus に有効な位置情報がありません。';

  @override
  String get k10AprsGap => 'ビーコンの最短間隔';

  @override
  String get k10AprsInterval => '定期ビーコンの間隔';

  @override
  String get k10AprsIntervalHint => '0–7200 秒、0 で定期ビーコンをオフ';

  @override
  String get k10AprsSymbol => '無線機のシンボル番号';

  @override
  String get k10AprsSidetone => '送信モニター音';

  @override
  String get k10AprsDestinationSsid => '宛先 SSID';

  @override
  String get k10AprsComment => 'ビーコンのコメント';

  @override
  String get k10AprsMessageId => 'メッセージ番号';

  @override
  String get k10AprsAutoReply => '自動応答';

  @override
  String get k10AprsReplyDelay => '自動応答の遅延';

  @override
  String get k10AprsReplyText => '自動応答の本文';

  @override
  String get k10AprsFilter => '無線機の受信フィルター';

  @override
  String get k10AprsPresets => 'APRS プリセットと送信設定';

  @override
  String get k10AprsPreset => 'プリセット周波数';

  @override
  String get k10AprsBandwidth => 'プリセット帯域幅';

  @override
  String get k10AprsPower => 'プリセット出力';

  @override
  String get k10AprsLow => '低出力';

  @override
  String get k10AprsHigh => '高出力';

  @override
  String get k10AprsPreamble => '送信プリアンブル';

  @override
  String get k10AprsTone => '送信トーンタイプ';

  @override
  String get k10AprsToneValue => '送信トーン値';

  @override
  String get k10AprsOff => 'オフ';

  @override
  String get k10AprsItem => '項目';

  @override
  String get k10TxTitle => 'Bluetooth APRS 送信';

  @override
  String get k10TxAuto => 'ビーコンを自動送信';

  @override
  String get k10TxHint =>
      'ビーコンはスマートフォンの現在位置を使用します。自動送信はアプリの間隔設定に従い、最低 30 秒間隔で、Bluetooth 切断時に停止します。無線機の送信周波数を事前に確認してください。';

  @override
  String get k10TxNativeTimer =>
      '重複送信を防ぐため、スマートフォンから自動送信する前に無線機の定時ビーコン間隔を 0 に設定して保存してください。';

  @override
  String get k10TxInvalid =>
      'コールサイン、位置、パケット長を確認してください。メッセージには左波括弧を除く印字可能な ASCII 文字を 67 文字まで使用できます。';

  @override
  String get k10TxAccepted => '無線機が送信要求を受け付けました。無線での受信は確認されていません。';

  @override
  String get k10TxRejected => '無線機が送信を拒否しました。送信チャンネル、電池残量、設定を確認してください。';

  @override
  String get k10TxUncertain => '無線機から送信の応答がありません。メッセージの送達は相手局の ACK で確認できます。';

  @override
  String get k10TxCancelled => '送信を取り消しました。';

  @override
  String get pkwdwplBindTitle => 'デバイス登録と状態';

  @override
  String get pkwdwplBindSubtitle =>
      '航点文（\$PKWDWPL / \$GPWPL）を出力するシリアル / Bluetooth ポートを選択します';

  @override
  String get pkwdwplRxOnly => '受信のみ';

  @override
  String get pkwdwplReadOnly => '受信専用 · 本機は一切送信しません';

  @override
  String get deviceConflictTitle => '2 つのリンクが同じデバイスに割り当てられています';

  @override
  String get deviceConflictDesc =>
      'TNC と ウェイポイント が同じデバイスを指すと、受信データが 2 つのリンクで分け合われます（送信はできるのに受信できない状態）。どちらかを別のデバイスに変更してください。TNC が優先され、ウェイポイント は接続を拒否します。';

  @override
  String get deviceInUseByTnc => 'TNC が使用中 — 重複して割り当てられません';

  @override
  String get deviceInUseByPkwdwpl => 'ウェイポイント が使用中 — 重複して割り当てられません';

  @override
  String rxOnlyBanner(String arg) {
    return '$arg 接続済み · 受信のみ（送信元が未接続）';
  }

  @override
  String get pkwdwplTip =>
      '無線機のメニューで PC / GPS ポートの出力形式を \"\$PKWDWPL\"（Kenwood）または \"\$GPWPL\"（Yaesu、通常 4800 8N1）に設定してください。このリンクは受信専用で、一切送信しません。';

  @override
  String get pkwdwplStrictChecksum => '厳格なチェックサム（不一致は破棄）';

  @override
  String get pkwdwplStrictChecksumTip =>
      '既定ではオフ。不一致は破棄せず記録とログのみ行います。ローカル接続での不一致はファームウェアの書式差であることが多く、すべて破棄すると画面が空になり、かえって原因を追いにくくなります。';

  @override
  String get pkwdwplErrReadOnly => '受信専用リンクのため送信できません';

  @override
  String get pkwdwplStatTitle => '航点の受信';

  @override
  String pkwdwplStats(String rx) {
    return '航点を $rx 件受信';
  }

  @override
  String get pkwdwplStatRejected => '破棄/無効な文';

  @override
  String get pkwdwplStatMismatch => 'チェックサム不一致';

  @override
  String get pkwdwplStatIgnored => 'その他の NMEA 文（無視）';

  @override
  String get pkwdwplLogEmpty => 'ウェイポイント のログはまだありません';

  @override
  String get tncBindTitle => 'Bluetooth TNC';

  @override
  String get tncBindSubtitle => '無線機側の TNC を登録して接続します';

  @override
  String get tncFraming => 'リンクフレーム形式';

  @override
  String get tncFramingKiss => '標準 KISS';

  @override
  String get tncFramingAx25 => 'AX.25 HDLC 生フレーム';

  @override
  String get tncFramingUvK10 => 'Quansheng K10 Pro（BLE 受信）';

  @override
  String get tncFramingUvK10Tip =>
      'Quansheng UV-K10 Pro の BLE データは AB CD … DC BA の独自フレームで、KISS ではありません。現在は APRS データの受信のみに対応し、送信は行いません。名前に K10 を含むデバイスを登録すると自動で切り替わります。';

  @override
  String get tncFramingTip =>
      '八重洲の DATA/PACKET など 0x7E の生フレームを出力する場合は AX.25 を選択。KISS パラメータは送信されません。';

  @override
  String get tncFramingRawHint =>
      '生フレームモード：送信タイミングは無線機側で制御されます。KISS パラメータと RETURN は無効です。';

  @override
  String get tncFramingChanged => 'フレーム形式を変更しました。再接続で反映されます';

  @override
  String get tncInitRawTip =>
      '生フレームモードでは通常、初期化文字列は不要です。無線機を DATA/PACKET モードへ切り替える必要がある場合のみ入力してください。';

  @override
  String get tncBoundDevice => '登録済みデバイス';

  @override
  String get tncNotBound => '未登録';

  @override
  String get tncScanPaired => 'デバイスをスキャン（Bluetooth ペアリング済み + USB シリアル）';

  @override
  String get tncNoPaired =>
      'デバイスが見つかりません — システムの Bluetooth 設定で TNC をペアリングするか、USB シリアルケーブル（OTG）を接続してください';

  @override
  String get tncUnbind => '登録解除';

  @override
  String get tncConnectAction => 'TNC に接続';

  @override
  String get tncRestart => 'リンクを再起動';

  @override
  String get tncSupportedNo => 'このプラットフォームは TNC リンクに未対応です';

  @override
  String get tncNeedPermission =>
      'Bluetooth 機器のスキャンには Bluetooth 権限が必要です（USB シリアルのみの場合は不要。ケーブル接続時にシステムが別途確認します）';

  @override
  String get tncOpenFailedHint =>
      'デバイスを開けません。Windows の COM ポートは占有型です。他のソフトが使用していないか確認してください';

  @override
  String tncStats(String rx, String tx) {
    return '受信 $rx フレーム · 送信 $tx フレーム';
  }

  @override
  String get tncLog => 'リンクログ';

  @override
  String get tncLogEmpty => 'ログはまだありません';

  @override
  String get kissParamsTitle => 'KISS パラメータ';

  @override
  String get kissParamsSubtitle => 'TNC に直接送るリンク層パラメータ';

  @override
  String get kissTxDelay => '送信遅延 (ms)';

  @override
  String get kissTxDelayTip =>
      'KISS TXDELAY（10ms 単位）。データ送出前に PTT が立ち上がるまでの待ち時間';

  @override
  String get kissTxTail => '送信テール (ms)';

  @override
  String get kissTxTailTip => 'KISS TXTAIL（10ms 単位）。無線機によっては末尾の保持が必要';

  @override
  String get kissPersistence => 'パーシステンス P';

  @override
  String get kissPersistenceTip =>
      'KISS PERSISTENCE（0〜255）。小さいほど譲り合い、共有チャネルの衝突を減らせます';

  @override
  String get kissSlotTime => 'スロットタイム (ms)';

  @override
  String get kissSlotTimeTip =>
      'KISS SLOTTIME（10ms 単位）。パーシステンスと共にチャネルアクセスを調整します';

  @override
  String get kissFullDuplex => '全二重';

  @override
  String get kissFullDuplexTip => 'KISS FULLDUPLEX。通常の無線機では必ずオフ（同時送受信は干渉します）';

  @override
  String get kissChannel => 'チャネル / KISS ポート';

  @override
  String get kissChannelTip => 'マルチチャネル TNC のみ複数ポート。単一チャネルの無線機は 0 のまま';

  @override
  String get kissMaxFrame => '最大フレーム長 (バイト)';

  @override
  String get kissMaxFrameTip =>
      'これを超えるパケットは送信しません（1200bd で AX.25 フレームは約 330 バイト）';

  @override
  String get kissHardwareCmd => 'ベンダーコマンド';

  @override
  String get kissHardwareVal => '値';

  @override
  String get kissHardwareTip => 'KISS SETHARDWARE (0x06)。ベンダー固有。-1 で送信しません';

  @override
  String get kissApplyParams => 'パラメータを送信';

  @override
  String get kissParamsSent => 'KISS パラメータを送信しました';

  @override
  String get kissBackToCommand => 'TNC コマンドモードへ戻る';

  @override
  String get kissBackToCommandTip =>
      'RETURN (0x0F) を送ります。多くの KISS TNC は転送を停止し、リンク再起動が必要です';

  @override
  String get rfToCall => 'ToCall（宛先コールサイン）';

  @override
  String get rfToCallTip =>
      '外部ハードウェア/無線パケットのヘッダーに入る宛先コールサイン。既定は APALOC。TNC/無線機の指定（APRS、APDW15 など）に合わせてください。APRS-IS は APALOC,TCPIP* のままです。';

  @override
  String get kissRfPath => 'RF デジピータパス';

  @override
  String get kissRfPathTip => 'オンエアで使うデジピータ（例 WIDE1-1,WIDE2-1）。空欄なら指定しません';

  @override
  String get kissRfBeacon => 'RF ビーコンを許可';

  @override
  String get kissRfBeaconTip => 'オンにすると位置を定期的に送信します。送信はご自身の免許とコールサインで行ってください';

  @override
  String get kissAutoAck => '自動 ACK';

  @override
  String get kissAutoAckTip => 'オフにすると受信メッセージに ACK を返さず、チャネルの占有を減らせます';

  @override
  String get kissAutoReconnect => '切断後に自動再接続';

  @override
  String get kissNeedConnected => '先に TNC に接続してください';

  @override
  String get tncSwitchOn => 'オン';

  @override
  String get tncSwitchOff => 'オフ';

  @override
  String get connTncSourceHint => 'TNC モードではサーバーとフィルタを使わないため、該当設定は無効です';

  @override
  String get connectTncBar => '「接続」で TNC リンクを開きます';

  @override
  String connectingToTnc(String name) {
    return 'TNC に接続中 · $name';
  }

  @override
  String get tncMsgTitle => 'RF（TNC）モード';

  @override
  String get tncMsgDesc => 'RF チャネルは共有資源のため、メッセージ機能は制限されます';

  @override
  String get tncGroupDisabled => 'RF モードではグループ配信は利用できません';

  @override
  String tncMsgLimitHint(String n) {
    return '1 通あたり $n 文字（APRS 仕様）';
  }

  @override
  String get tncMsgTooLong => 'RF モードの 1 通あたりの文字数上限を超えています';

  @override
  String get licenseSection => 'ライセンス';

  @override
  String get licenseName => 'GNU GPL v3';

  @override
  String get licenseStatement =>
      '本ソフトウェアは GNU GPL v3 に基づいて公開されています。ライセンス条項を守る限り、実行・調査・改変・再配布が可能です。改変・再配布の際は GPL v3 の該当義務を守る必要があります。本ソフトウェアはいかなる保証も伴いません。';

  @override
  String get licenseText => 'ライセンスを表示';

  @override
  String get oobeAgreeTitle => '利用規約とライセンス';

  @override
  String get oobeAgreeBody =>
      'APRSlocus へようこそ！ご利用前に以下の条項をお読みいただき、同意してください。APRS データは公開情報です。送信した時点で、世界中の APRS ネットワークに受信・保存・転送される可能性があります。';

  @override
  String get oobeAgreeCheck => '「利用規約」および GPL-3.0 ライセンスを読み、同意します';

  @override
  String get oobeAgreeNeed => '先に「利用規約」をお読みいただき、同意にチェックを入れてください';

  @override
  String get oobeDeclineExit => '同意せず終了';

  @override
  String get userAgreement => '利用規約';

  @override
  String get beaconWarnTitle => 'ビーコン間隔が短すぎます';

  @override
  String get beaconWarnBody =>
      'APRS-IS では移動局のビーコン間隔を 60 秒以上にすることが推奨されています。短すぎる送信は濫用と見なされ、サーバーから切断される場合があります。この間隔のまま使用しますか？';

  @override
  String get beaconWarnKeep => 'このまま使用';

  @override
  String get beaconWarnFix => '60 秒に戻す';

  @override
  String get features => '機能';

  @override
  String get openSource => 'オープンソース謝辞';

  @override
  String get feedback => 'フィードバック';

  @override
  String get feedbackEntryDesc => 'リポジトリで Issue';

  @override
  String get openLinkFailed => 'リンクを開けませんでした';

  @override
  String get officialWebsite => '公式サイト';

  @override
  String get projectRepo => 'リポジトリ';

  @override
  String get testMembers => 'テストメンバー';

  @override
  String get aiSupport => 'AI 計算リソース提供';

  @override
  String get copyAppInfo => 'アプリ情報をコピー';

  @override
  String get appInfoCopied => 'アプリ情報をコピーしました';

  @override
  String get shareApp => 'APRSlocus を共有';

  @override
  String get shareToSystem => 'システムへ共有';

  @override
  String get shareToSystemDesc => 'WeChat / QQ / SMS など';

  @override
  String get copyShareText => '共有テキストをコピー';

  @override
  String get openDownload => 'ダウンロードページを開く';

  @override
  String get shareTextCopied => '共有テキストをコピーしました。友達に貼り付けて送信できます';

  @override
  String get shareText =>
      'APRSlocus — アマチュア無線 APRS 追跡・地図アプリ 📡\nリアルタイムな局の追跡、メッセージの送受信、ビーコン送信。Android / Windows に対応。\n公式サイト：https://aprslocus.theez.top/\nダウンロード：https://github.com/dariondong/APRSLocus/releases';

  @override
  String get enterCallsign => 'コールサインを入力してください';

  @override
  String get enterValidCall => '有効なコールサインを入力してください';

  @override
  String get stationSettings2 => '無線局設定';

  @override
  String get beaconSettings => '位置ビーコン送信';

  @override
  String get displaySettings2 => '表示設定';

  @override
  String get chatSettings2 => 'チャット設定';

  @override
  String get dataSettings2 => 'データ設定';

  @override
  String get advancedSettings2 => '詳細設定';

  @override
  String get connectionSettings2 => 'サーバー';

  @override
  String get myCallsign => 'マイコールサイン';

  @override
  String get beaconEnabled => '自動送信';

  @override
  String get smartBeacon => 'スマートビーコン（速度別）';

  @override
  String get packetConsole => 'パケットコンソール';

  @override
  String get rawMode => '生データ';

  @override
  String get parsedMode => '解析済み';

  @override
  String get position => '位置';

  @override
  String get statusType => '状態';

  @override
  String get objectType => 'オブジェクト';

  @override
  String packetStats(Object ppm, Object rx, Object tx) {
    return '受信 $rx · 送信 $tx · $ppm/分';
  }

  @override
  String get searchPacket => 'コールサイン・宛先・生データを検索…';

  @override
  String get noMatchingPackets => '一致するパケットがありません';

  @override
  String get inject => '注入';

  @override
  String get manualInject => 'APRS パケットを手動注入';

  @override
  String get injected => 'パケットを注入しました';

  @override
  String get clearedPackets => 'パケットを消去しました';

  @override
  String get clearPackets => 'パケットを消去';

  @override
  String noPositionInfo(Object call) {
    return '$call の位置情報がありません（パケットに位置が含まれていません）';
  }

  @override
  String get copiedPacket => 'パケットをコピーしました';

  @override
  String get mapPickMode => '地図で位置を選択';

  @override
  String get mapPickDesc => '地図をタップして位置を設定';

  @override
  String foundStations(Object count, Object q) {
    return '「$q」に一致する局が $count 件';
  }

  @override
  String get tapMapHint => '地図をタップで局表示 · ピンチでズーム';

  @override
  String myLocationPanel(Object call) {
    return '自分の位置 · $call';
  }

  @override
  String get speedLabel => '速度';

  @override
  String get courseLabel => 'コース';

  @override
  String get telemetryTitle => '速度 / 高度の推移';

  @override
  String get range10m => '10 分';

  @override
  String get range30m => '30 分';

  @override
  String get range1h => '1 時間';

  @override
  String get range3h => '3 時間';

  @override
  String get rangeAll => 'すべて';

  @override
  String get beaconIntervalLabel => '送信間隔';

  @override
  String get beaconsSentLabel => '送信済み';

  @override
  String get nextBeaconLabel => '次回送信';

  @override
  String positionBeacon(Object grid) {
    return '位置ビーコン · グリッド $grid';
  }

  @override
  String get manualBeacon => '今すぐ送信';

  @override
  String get mapPickNow => '地図で選択';

  @override
  String pickedCoord(Object grid, Object lat, Object lng) {
    return '地図で位置を設定 · $lat, $lng · グリッド $grid';
  }

  @override
  String onlineCount(Object count) {
    return '$count オンライン';
  }

  @override
  String movingCount(Object count) {
    return '$count 移動';
  }

  @override
  String stationCount(Object count) {
    return '$count 局';
  }

  @override
  String get locateMe => '現在地';

  @override
  String get layerFilter => 'レイヤー';

  @override
  String get showAll => 'すべて表示';

  @override
  String get otherType => 'その他';

  @override
  String zoomLevel(Object z) {
    return 'ズーム $z';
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
  String get noStationInView => 'この地域に局がありません · タップで全表示';

  @override
  String get noStationHelp => 'この地域に局がありません · タップでヘルプ';

  @override
  String get mapHelpTitle => '地図のヘルプ';

  @override
  String get mapHelpIntro =>
      '現在の表示範囲に局がありません。考えられる原因：APRS-IS に未接続、受信範囲が狭い、近くに活動中の局がない。';

  @override
  String get mapHelpMove => '移動 / ズーム：1 本指でドラッグ、ピンチまたはホイールでズーム';

  @override
  String get mapHelpStation => '局の表示：マーカーをタップで選択・中央寄せ、ダブルタップで詳細';

  @override
  String get mapHelpLayer => 'レイヤーと地図：右上のボタンで局の種類を絞り込み、地図スタイルを切り替え';

  @override
  String get mapHelpLocate => '現在地：右下の「現在地」をタップすると自分の位置に戻ります';

  @override
  String get mapHelpSearch => '検索：上部の検索欄にコールサインを入力すると、その局へ素早く移動できます';

  @override
  String get allChangelog => 'すべての更新履歴';

  @override
  String get tapToView => 'ビーコンをダブルタップで詳細';

  @override
  String get beaconNow => '今すぐ送信';

  @override
  String get meLabel => '自分';

  @override
  String get mapZoomIn => '拡大';

  @override
  String get mapZoomOut => '縮小';

  @override
  String get mapHome => '中心に戻る';

  @override
  String get mapLocate => '現在地';

  @override
  String get mapLayers => 'レイヤー';

  @override
  String get featureLiveMap => 'オンライン地図';

  @override
  String get featureLiveMapDesc => 'GCJ-02 座標。スムーズなズームとドラッグ';

  @override
  String get featureGps => 'GPS 測位';

  @override
  String get featureGpsDesc => 'Android ネイティブ測位。Google サービス不要';

  @override
  String get featureBeacon => 'ビーコン送信';

  @override
  String get featureBeaconDesc => '内容・頻度・シンボルをカスタマイズ可能。APRS 標準形式に対応';

  @override
  String get featureMsg => 'メッセージ送受信';

  @override
  String get featureMsgDesc => 'フィード＋会話ビュー。Unicode テキストと自動応答に対応';

  @override
  String get featureAutoConnect => '自動接続';

  @override
  String get featureAutoConnectDesc => '公共サーバーへ自動接続し、バックグラウンドでもオンラインを維持';

  @override
  String get featureLayerFilter => 'レイヤーフィルター';

  @override
  String get featureLayerFilterDesc => '種類で絞り込み：移動・固定・デジピーター・気象・FMO';

  @override
  String get featureFmo => 'FMO 局';

  @override
  String get featureFmoDesc => 'FMO データを自動認識し、構造化して表示';

  @override
  String get osFlutter => 'Flutter';

  @override
  String get osFlutterDesc => 'Google のクロスプラットフォーム UI フレームワーク';

  @override
  String get osAmap => 'AMAP';

  @override
  String get osAmapDesc => '地図タイルサービス';

  @override
  String get osAprs => 'APRS-IS';

  @override
  String get osAprsDesc => '世界的な APRS データネットワーク';

  @override
  String get osHam => 'アマチュア無線';

  @override
  String get osHamDesc => 'APRS 愛好家の皆さんの貢献';

  @override
  String get authorName => 'Darion';

  @override
  String get authorCall => 'コールサイン';

  @override
  String get website => 'ウェブサイト';

  @override
  String get sponsorAuthor => '作者 BG7LZQ';

  @override
  String get sponsorAuthorItems => '授業の合間を縫って本プロジェクトを開発・維持';

  @override
  String get sponsorGroup => 'STUDENT HAMS';

  @override
  String get sponsorGroupItems => 'グループからの資金支援に感謝します';

  @override
  String get sponsorBgp => 'BG7PGW';

  @override
  String get sponsorBgpItems => 'ミーシュエビンチャン（MIXUE）1 杯のご馳走に感謝 🧋';

  @override
  String get sponsorEvery => 'すべての支援者の皆さま';

  @override
  String get sponsorEveryItems => '皆さまの支援のひとつひとつが力になります';

  @override
  String get donateWechat => 'WeChat での支援';

  @override
  String get donateWechatDesc => '長押しで QR を保存 · タップで拡大';

  @override
  String get donateAlipay => 'Alipay での支援';

  @override
  String get donateAlipayDesc => '作者に連絡して QR コードを取得してください';

  @override
  String get nonprofitNote => '本プロジェクトは非営利の学習・交流プロジェクトです。\n支援はサーバーと開発費にのみ使用します';

  @override
  String get myStation => 'マイ無線局';

  @override
  String get callSsid => 'コールサイン · SSID';

  @override
  String get ssid => 'SSID';

  @override
  String get ssidDesc => 'SSID は機器を識別するコールサインの接尾辞です（例：BG7ABC-9 の -9）';

  @override
  String get callComment => '局のメモ';

  @override
  String get callCommentHint => 'ビーコン送信時に付けるメモ';

  @override
  String get callSymbol => '局のシンボル';

  @override
  String get callSymbolDesc => 'シンボルは位置ビーコンと一緒に送信されます';

  @override
  String get autoReply => '自動応答';

  @override
  String get sendBeacon => 'ビーコンを送信';

  @override
  String get mapTypeDesc =>
      '「マップ 2.0（ベクター）」は端末側でベクターを描画するため通信量が少なく、拡大しても鮮明です。ラスター図源はオンラインタイルのため、画質は回線に依存します。';

  @override
  String get offlineLoading => '読み込み中…';

  @override
  String get offlineMap => 'オフラインマップ';

  @override
  String get offlineMapDesc => '地図タイルを事前に保存し、ネットワークなしでも地図を表示します';

  @override
  String get offlineMapFooter => 'タイルは端末内のみに保存され、送信されません。図源ごとに別々にキャッシュされます';

  @override
  String get offlineRegions => 'オフラインエリア';

  @override
  String get offlineRegionsDesc => 'ダウンロード済みの範囲はオフラインで地図表示できます';

  @override
  String get offlineNew => '新規エリア';

  @override
  String get offlineNoRegions => 'オフラインエリアがありません';

  @override
  String get offlineNoRegionsHint => '右上の「新規エリア」からよく行く場所を保存できます';

  @override
  String get offlineCacheUsage => 'タイルキャッシュ';

  @override
  String get offlineCacheUsageDesc => '地図閲覧時に自動保存。エリアを手動でダウンロードも可能';

  @override
  String get offlineClearCache => 'タイルキャッシュを全消去';

  @override
  String get offlineClearCacheConfirm => 'ダウンロード済みの地図タイルをすべて削除しますか？';

  @override
  String get offlineClearCacheConfirmBody =>
      'ダウンロード済みタイルは削除されます。エリア記録は残るため、再ダウンロードが必要です。';

  @override
  String get offlineAreaHint => '現在の表示範囲がダウンロード範囲です';

  @override
  String get offlineSource => '図源';

  @override
  String get offlineName => '名前';

  @override
  String get offlineNameHint => '例：自宅周辺';

  @override
  String get offlineStartDownload => 'ダウンロード開始';

  @override
  String get offlineStatusPending => '待機中';

  @override
  String get offlineStatusRunning => 'ダウンロード中';

  @override
  String get offlineStatusPaused => '一時停止';

  @override
  String get offlineStatusDone => '完了';

  @override
  String get offlineStatusCanceled => 'キャンセル済み';

  @override
  String get offlineStatusFailed => '失敗';

  @override
  String get offlinePause => '一時停止';

  @override
  String get offlineResume => '再開';

  @override
  String get offlineCancelDownload => 'キャンセル';

  @override
  String get offlineDeleteKeepTiles => '記録のみ削除（タイルは保持）';

  @override
  String get offlineDeleteWithTiles => '記録とタイルを削除';

  @override
  String get offlineDownloadBusy => '別のダウンロードが進行中です。完了かキャンセルを待ってください';

  @override
  String get offlineCacheSwitch => '地図タイルをキャッシュ';

  @override
  String get offlineCacheSwitchDesc => '地図閲覧時にタイルを端末へ保存し、後でオフライン表示できます';

  @override
  String get offlineOnlySwitch => 'オフラインタイルのみ';

  @override
  String get offlineOnlySwitchDesc =>
      'ネットワークからタイルを読み込みません。保存済み/キャッシュのみ使用（通信量節約）';

  @override
  String get offlineCacheDisabled => 'このプラットフォームではタイルキャッシュを利用できません';

  @override
  String get offlineSwitchFirst => '先に「地図タイルをキャッシュ」をオンにしてください';

  @override
  String get offlineOnlyWarn => '「オフラインタイルのみ」がオンです。地図が一部表示されない場合があります';

  @override
  String offlineTilesDownloaded(String n) {
    return '$n タイルを保存済み';
  }

  @override
  String offlineZoomLevels(String min, String max) {
    return 'ズーム $min–$max';
  }

  @override
  String offlineEstimate(String tiles, String size) {
    return '約 $tiles タイル · 約 $size';
  }

  @override
  String offlineTooManyTiles(String tiles) {
    return '範囲が広すぎます（約 $tiles タイル）。範囲を狭めるか最大ズームを下げてください';
  }

  @override
  String offlineDeleteRegionConfirm(String name) {
    return 'オフラインエリア「$name」を削除しますか？';
  }

  @override
  String offlineDeleteTileCount(String n) {
    return '約 $n タイルを削除します';
  }

  @override
  String offlineDeletingTiles(String done, String total) {
    return '削除中 $done/$total';
  }

  @override
  String offlineFailedCount(String n) {
    return '$n 件失敗';
  }

  @override
  String offlineTileProgress(String done, String total) {
    return '$done/$total タイル';
  }

  @override
  String get msgHistory => 'メッセージ履歴';

  @override
  String get statistics => '統計';

  @override
  String get clearData => 'データを消去';

  @override
  String get favorites => 'お気に入り / 手動';

  @override
  String get favoriteStations => 'お気に入りの局';

  @override
  String get manualStations => '手動追加した局';

  @override
  String get wgs84 => 'WGS-84';

  @override
  String get gcj02 => 'GCJ-02';

  @override
  String get onlyWgs84 => 'WGS-84 のみ';

  @override
  String get contactList => '連絡先';

  @override
  String get contactDesc => 'メッセージ・連絡先のフィルター規則';

  @override
  String get dataClearDesc => 'メッセージ・パケット・局などのローカルデータを消去';

  @override
  String get advancedDesc => 'ラボと開発者ツール';

  @override
  String get labDesc =>
      'ラボ機能はテスト中で、使用感に影響する場合があります。既定では縦向きに固定され、有効にすると横向きが使えます。';

  @override
  String get systemLog => 'システムログ';

  @override
  String get devDesc => '開発者向けデバッグツール';

  @override
  String get simData => 'デモデータを有効化（サンプル局／パケット）';

  @override
  String get rxTx => '受信 / 送信';

  @override
  String get stationCount2 => '局数';

  @override
  String get appInfo => 'アプリ情報';

  @override
  String get clearMessages => 'チャット履歴をすべて消去';

  @override
  String get clearPackets2 => 'パケットを消去';

  @override
  String get clearStations => '局リストを消去';

  @override
  String get stationListDesc => '受信した局とその軌跡（本機に保存）';

  @override
  String clearStationsConfirm(String n) {
    return 'すべての局を消去しますか？合計 $n 件。元に戻せません（メッセージ・ログ・パケットは影響を受けません）。';
  }

  @override
  String get stationsCleared => '局リストを消去しました';

  @override
  String get clearCache => 'キャッシュを消去';

  @override
  String get resetAll => 'すべての設定をリセット';

  @override
  String get resetAllDesc => '初期状態に戻す';

  @override
  String get dataPersistence => '局データの保存';

  @override
  String get autoSaveStations => '局データを自動保存';

  @override
  String get gridFormat => 'グリッド形式';

  @override
  String get coordsFormat => '座標形式';

  @override
  String get appVersion => 'バージョン';

  @override
  String get appVersionDesc => '現在のアプリバージョン';

  @override
  String get stationDetail => '局の詳細';

  @override
  String get backToTop => 'トップへ戻る';

  @override
  String get installApk => 'APRSlocus をインストール';

  @override
  String get install => 'インストール';

  @override
  String get cancelInstall => 'キャンセル';

  @override
  String get openFolder => 'フォルダを開く';

  @override
  String get browse => '参照';

  @override
  String get downloadUpdate => '更新をダウンロード';

  @override
  String get downloadNow => '今すぐダウンロード';

  @override
  String get downloading => 'ダウンロード中';

  @override
  String downloadProgress(Object p) {
    return 'ダウンロード中 $p%';
  }

  @override
  String get downloadComplete => 'ダウンロード完了';

  @override
  String get downloadFailed => 'ダウンロード失敗';

  @override
  String get installNow => '今すぐインストール';

  @override
  String get installComplete => 'インストール完了';

  @override
  String get openInstallDir => 'インストール先を開く';

  @override
  String get deletePackage => 'インストーラーを削除';

  @override
  String deletePackageConfirm(Object file) {
    return 'インストーラー $file を削除しますか？';
  }

  @override
  String get deleteAllPackages => 'すべてのインストーラーを削除';

  @override
  String deleteAllPackagesWithCount(Object count) {
    return 'すべてのインストーラーを削除（$count 件）';
  }

  @override
  String deleteAllPackagesConfirm(Object count, Object size) {
    return 'ダウンロード済みの $count 件のインストーラー（合計 $size）を削除します。よろしいですか？';
  }

  @override
  String get historyVersions => '過去のバージョン';

  @override
  String get current => '現在';

  @override
  String get newVersion => '新しいバージョン';

  @override
  String get latestVersion => '最新バージョンです';

  @override
  String get currentVersion => 'APRSlocus の現在のバージョン';

  @override
  String get checking => '新しいバージョンを確認中…';

  @override
  String get checkingGitCode => 'GitCode リポジトリを確認';

  @override
  String get updateFailed => '更新の確認に失敗しました';

  @override
  String get noUpdateFound => '最新バージョンです';

  @override
  String get newVersionFound => '新しいバージョンがあります';

  @override
  String get downloadAgain => 'インストーラーを再ダウンロード';

  @override
  String get openDownloads => 'ダウンロード先を開く';

  @override
  String get releaseNotes => '更新履歴';

  @override
  String currentVsRepo(Object local, Object remote) {
    return 'インストール済み v$local · 最新 v$remote';
  }

  @override
  String installSize(Object os, Object size) {
    return '$os インストーラーのサイズ：$size';
  }

  @override
  String get alreadyDownloaded => 'インストーラーはダウンロード済み';

  @override
  String get downloadReady => 'インストーラーをダウンロード';

  @override
  String get appInstallDir => 'インストール先';

  @override
  String get runInstaller => 'インストーラーを実行';

  @override
  String get downloadUpdateTip => '更新をダウンロードして自動的に開く';

  @override
  String get openDownloadFolder => 'ダウンロード先を開く';

  @override
  String groupBubble(String name) {
    return 'グループ · $name';
  }

  @override
  String get groupInviteTitle => 'グループ招待';

  @override
  String groupInviteFrom(String from) {
    return '$from さんがグループに招待しました';
  }

  @override
  String groupNameValue(String name) {
    return 'グループ名：$name';
  }

  @override
  String groupCallsignValue(String call) {
    return 'グループのコールサイン：$call';
  }

  @override
  String groupInviteAccepted(String name) {
    return '招待を承諾し、$name に参加しました';
  }

  @override
  String get accept => '承認';

  @override
  String groupInviteRejected(String name) {
    return '$name の招待を拒否しました';
  }

  @override
  String get reject => '拒否';

  @override
  String get appTagline => 'APRS 位置追跡';

  @override
  String gridValue(String grid) {
    return 'グリッド $grid';
  }

  @override
  String packetsPerMinute(int count) {
    return '$count/分';
  }

  @override
  String get demo => 'デモ';

  @override
  String nextBeaconIn(String time) {
    return '次回送信 $time';
  }

  @override
  String beaconCount(int count) {
    return 'ビーコン $count 回';
  }

  @override
  String beaconSentAprsIs(String grid) {
    return '位置を送信しました · グリッド $grid · APRS-IS へ送信済み';
  }

  @override
  String beaconSentDemo(String grid) {
    return '位置を送信しました · グリッド $grid · デモ';
  }

  @override
  String get getLocation => '位置情報を取得';

  @override
  String get disconnect => '切断';

  @override
  String get connectAprsIs => 'APRS-IS に接続';

  @override
  String get packetsReceived => '受信';

  @override
  String get passcodeUnverified => 'ログイン未検証';

  @override
  String get passcodeWarning =>
      'Passcode かアカウントのパスワードが違う可能性があり、メッセージの送受信が正常に行えない場合があります';

  @override
  String get goSettings => '設定へ';

  @override
  String get connectingServer => 'サーバーに接続中…';

  @override
  String get notConnectedAprsServer => 'APRS-IS サーバーに未接続';

  @override
  String connectingToServer(String server, int port) {
    return '$server:$port に接続中…';
  }

  @override
  String get connectNearbyDesc => '接続すると、近くの局の位置情報とメッセージを受信できます';

  @override
  String get connectAction => '接続';

  @override
  String get backgroundRunTip =>
      'バックグラウンド動作のヒント：バックグラウンドでの位置送信を維持するため、システム設定で APRSlocus のバックグラウンド動作を許可し、省電力最適化を無効にし、自動起動を許可してください。';

  @override
  String get connectedAprsIs => 'APRS-IS に接続しました';

  @override
  String get reselectPoint => '選び直す';

  @override
  String get disableClustering => 'クラスタリングを無効化';

  @override
  String get enableClustering => 'クラスタリングを有効化';

  @override
  String get heatmap => '局のヒートマップ';

  @override
  String get heatmapHint => '地図を縮小すると局の密度ヒートマップを表示';

  @override
  String get groupTracking => 'グループ追跡';

  @override
  String get groupTrackingHint =>
      '気になるコールサインをグループにして、大きな地図で継続的に追跡できます（車列・仲間との同行）。横向きにも対応。';

  @override
  String get newTrackGroup => '追跡グループを作成';

  @override
  String get trackGroupNameHint => 'グループ名（例：週末サイクリング）';

  @override
  String get editTrackGroup => '追跡グループを編集';

  @override
  String get deleteTrackGroup => '追跡グループを削除';

  @override
  String deleteTrackGroupConfirm(Object name) {
    return '追跡グループ「$name」を削除しますか？';
  }

  @override
  String get pickTrackMembers => 'メンバーを選択（追跡するコールサインにチェック）';

  @override
  String get saveAndTrack => '保存して追跡';

  @override
  String get trackGroupsEmptyHint =>
      '追跡グループがまだありません。「追跡グループを作成」から追跡したいコールサインのグループを作成してください。';

  @override
  String trackMemberSub(Object seen, Object type) {
    return '$type · $seen';
  }

  @override
  String get trackGroupEmpty =>
      'グループのメンバーの位置データがまだありません（未受信または未送信）。下をタップするとメンバーを編集できます。';

  @override
  String get trackActive => 'オンライン';

  @override
  String get trackWaitingPos => '位置を待機中…';

  @override
  String get offlineShort => 'オフライン';

  @override
  String get stoppedShort => '停止';

  @override
  String trackHeader(Object fixed, Object online, Object total) {
    return '$total 名 · $online オンライン · $fixed 測位済み';
  }

  @override
  String get groupChatShort => 'チャット';

  @override
  String groupChatTitle(Object name) {
    return 'グループ · $name';
  }

  @override
  String chatWithTitle(Object call) {
    return '$call とのチャット';
  }

  @override
  String get chatToGroupHint => 'グループ全体にメッセージ…';

  @override
  String chatToHint(Object call) {
    return '$call に送信…';
  }

  @override
  String get noMessagesHint => 'メッセージがありません。送ってみましょう';

  @override
  String trackModeFollow(Object call) {
    return '$call を追跡';
  }

  @override
  String get trackModeMe => '自分を追跡';

  @override
  String get trackModeFitAll => '全体表示を維持';

  @override
  String get fitAll => '全体表示';

  @override
  String get noStationsYet => '局データがありません。APRS-IS に接続すると選択できます。';

  @override
  String get noPackets => 'パケットがありません';

  @override
  String secondsAgo(int count) {
    return '$count 秒前';
  }

  @override
  String minutesAgo(int count) {
    return '$count 分前';
  }

  @override
  String hoursAgo(int count) {
    return '$count 時間前';
  }

  @override
  String daysAgo(int count) {
    return '$count 日前';
  }

  @override
  String copiedCoordsValue(String coords) {
    return '座標をコピーしました：$coords';
  }

  @override
  String copiedGridValue(String grid) {
    return 'グリッドをコピーしました：$grid';
  }

  @override
  String distanceBearing(String distance, String bearing) {
    return '自分から ${distance}km · 方位 $bearing°';
  }

  @override
  String weatherDataValue(String data) {
    return '気象データ · $data';
  }

  @override
  String get symbolLabel => 'シンボル';

  @override
  String get digipeaterTapHint => 'デジピーターをタップするとその局の詳細を開きます';

  @override
  String get copiedFmoInfo => 'FMO 情報をコピーしました';

  @override
  String get copiedAprslocusInfo => 'APRSlocus 情報をコピーしました';

  @override
  String trackPoints(int count) {
    return '軌跡（$count 点）';
  }

  @override
  String sendMessageTo(String call) {
    return '$call にメッセージ…';
  }

  @override
  String get navigationUnavailable => '地図アプリがインストールされておらず、他の地図アプリも開けませんでした';

  @override
  String stationNoData(String call) {
    return '局 $call のデータはまだ受信していません';
  }

  @override
  String get software => 'ソフトウェア';

  @override
  String get close => '閉じる';

  @override
  String get nameLabel => '名前';

  @override
  String get viewSponsorDetails => '作者とスポンサーの詳細を見る →';

  @override
  String get thanks => 'ありがとう';

  @override
  String get usageNotice =>
      '本ソフトウェアはアマチュア無線家の学習・交流目的のみに使用してください。\n現地の無線関連法規を遵守してください';

  @override
  String get licenseNotice => 'GNU GPL v3 · Copyright © BG7LZQ';

  @override
  String appInfoText(String version) {
    return 'APRSlocus v$version\n作者：BG7LZQ (Darion)\nサイト：Theez.top';
  }

  @override
  String get eggBg7lzq => 'おっと、何してるの〜';

  @override
  String get eggCuriosityWorld => '好奇心を持ち続けて、世界を探検しよう。';

  @override
  String get eggBg7pgw => '本気？';

  @override
  String get eggBg7lmw => '黙ったまま…';

  @override
  String get eggBg7osl => '度胸あるね';

  @override
  String get manualCallsignHint => 'コールサインを手動で入力して追加';

  @override
  String get noPacketReceived => 'パケットを受信していません';

  @override
  String get feedMode => 'フィード';

  @override
  String get conversationMode => 'チャット';

  @override
  String get messageFeed => 'メッセージフィード';

  @override
  String messageTotal(int count) {
    return '全 $count 件';
  }

  @override
  String get noMessages => 'メッセージがありません';

  @override
  String get copiedClipboard => 'クリップボードにコピーしました';

  @override
  String get groupShortLabel => 'グループ';

  @override
  String get conversations => 'チャット';

  @override
  String get noConversations => 'チャットがありません';

  @override
  String get groupNotFound => 'グループが存在しません';

  @override
  String get invite => '招待';

  @override
  String get manage => '管理';

  @override
  String get noGroupMessages => 'グループにメッセージがありません';

  @override
  String get selectConversation => 'チャットを選択して開始';

  @override
  String get newConversation => '新しいチャット';

  @override
  String get newConversationDesc => 'コールサインを入力して新しいチャットを開始';

  @override
  String get callsignExample => 'コールサイン（例：BG7ABC）';

  @override
  String get start => '開始';

  @override
  String get broadcastMessage => '一斉送信';

  @override
  String get noStations => '局がありません';

  @override
  String get broadcastHint => 'ヒント：各メッセージは受信者ごとに個別に送信されます';

  @override
  String broadcastSent(int count) {
    return '$count 人に一斉送信しました';
  }

  @override
  String get searchCallsign => 'コールサインを検索…';

  @override
  String get broadcastContentHint => '一斉送信する内容を入力…';

  @override
  String get groupNameHint => 'グループ名を入力';

  @override
  String get create => '作成';

  @override
  String groupCallsignLine(String call) {
    return 'グループのコールサイン：$call';
  }

  @override
  String get noMembers => 'メンバーがいません';

  @override
  String get inviteMembersHint => '下の「メンバーを招待」から追加してください';

  @override
  String get remove => '削除';

  @override
  String get inviteMembers => 'メンバーを招待';

  @override
  String get deleteGroup => 'グループを削除';

  @override
  String deleteGroupConfirm(String name) {
    return '「$name」を削除しますか？この操作は取り消せません。';
  }

  @override
  String get deleteConversation => 'チャットを削除';

  @override
  String deleteConversationConfirm(Object call) {
    return '$call とのチャット履歴を削除しますか？会話はリストからも削除されます。この操作は取り消せません。';
  }

  @override
  String clearGroupChatConfirm(Object name) {
    return '「$name」のチャット履歴を消去しますか？この操作は取り消せません。';
  }

  @override
  String memberOnlineCount(int members, int online) {
    return '$members 名 · $online オンライン';
  }

  @override
  String get leaveGroup => 'グループを退出';

  @override
  String leaveGroupConfirm(String name) {
    return '「$name」を退出しますか？このグループからのメッセージは届かなくなります。';
  }

  @override
  String leftGroup(String name) {
    return '$name を退出しました';
  }

  @override
  String get leave => '退出';

  @override
  String inviteMembersTo(String name) {
    return '$name にメンバーを招待';
  }

  @override
  String get manualCallsign => 'コールサインを手動入力';

  @override
  String inviteSent(String call) {
    return '$call に招待を送信しました';
  }

  @override
  String get noMoreOnlineStations => 'これ以上オンラインの局はありません';

  @override
  String get invited => '招待済み';

  @override
  String get tapToInvite => 'タップで招待';

  @override
  String get done => '完了';

  @override
  String get addContact => '連絡先を追加';

  @override
  String get addContactDesc => 'コールサインを入力して連絡先に追加';

  @override
  String contactAdded(String call) {
    return '連絡先 $call を追加しました';
  }

  @override
  String get add => '追加';

  @override
  String get stationary => '停止';

  @override
  String get unknown => '不明';

  @override
  String get none => 'なし';

  @override
  String get manual => '手動';

  @override
  String get management => '管理';

  @override
  String get debugLabel => 'デバッグ';

  @override
  String get information => '情報';

  @override
  String get warning => '警告';

  @override
  String get errorLabel => 'エラー';

  @override
  String countTimes(int count) {
    return '$count 回';
  }

  @override
  String countItems(int count) {
    return '$count 個';
  }

  @override
  String countEntries(int count) {
    return '$count 件';
  }

  @override
  String aprsSymbolName(String symbol) {
    String _temp0 = intl.Intl.selectLogic(symbol, {
      'car': '自動車',
      'police': '警察',
      'person': '人物',
      'digitalRepeater': 'デジピーター',
      'telephone': '電話',
      'dxCluster': 'DX クラスタ',
      'hfGateway': 'HF ゲートウェイ',
      'smallAircraft': '小型機',
      'mobileSatellite': '移動衛星',
      'disabled': '身体障害者',
      'snowmobile': 'スノーモービル',
      'redCross': '赤十字',
      'scouts': 'ボーイスカウト',
      'house': '住宅',
      'redX': '赤い ×',
      'redDot': '赤い点',
      'fire': '火災',
      'campground': 'キャンプ場',
      'motorcycle': 'オートバイ',
      'train': '列車',
      'fileServer': 'ファイルサーバー',
      'hurricane': 'ハリケーン',
      'dfTriangle': 'DF 三角',
      'postOffice': '郵便局',
      'largeAircraft': '大型機',
      'weatherStation': '気象観測局',
      'satelliteDish': '衛星アンテナ',
      'ambulance': '救急車',
      'bicycle': '自転車',
      'commandPost': '指揮所',
      'fireStation': '消防署',
      'horse': '乗馬',
      'fireTruck': '消防車',
      'glider': 'グライダー',
      'hospital': '病院',
      'fmoStation': 'FMO 局',
      'jeep': 'ジープ',
      'truck': 'トラック',
      'laptop': 'ノートPC',
      'micERepeater': 'Mic-E 中継',
      'node': 'ノード',
      'emergencyOps': '緊急対策本部',
      'dog': '犬',
      'gridSquare': 'グリッド',
      'repeaterTower': '中継タワー',
      'boat': '船舶',
      'truckStop': 'トラックステーション',
      'semiTrailer': 'セミトレーラー',
      'van': 'バン',
      'waterStation': '給水所',
      'yagi': '八木アンテナ',
      'shelter': '避難所',
      'rv': 'キャンピングカー',
      'weatherSymbol': '気象台',
      'balloon': '気球',
      'bus': 'バス',
      'shuttle': 'スペースシャトル',
      'policeCar': 'パトカー',
      'sailboat': 'ヨット',
      'school': '学校',
      'lodging': 'モーテル',
      'hotel': 'ホテル',
      'other': '不明',
    });
    return '$_temp0';
  }

  @override
  String symbolCategoryName(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'vehicles': '車両 / 交通',
      'facilities': '建物 / 施設',
      'weatherNature': '気象 / 自然',
      'emergencyRescue': '緊急対応',
      'airWater': '航空 / 水上',
      'communications': '通信 / その他',
      'other': 'その他',
    });
    return '$_temp0';
  }

  @override
  String countryName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'CN': '中国',
      'KR': '韓国',
      'JP': '日本',
      'US': 'アメリカ',
      'CA': 'カナダ',
      'GB': 'イギリス',
      'DE': 'ドイツ',
      'FR': 'フランス',
      'IT': 'イタリア',
      'ES': 'スペイン',
      'RU': 'ロシア',
      'AU': 'オーストラリア',
      'NZ': 'ニュージーランド',
      'BR': 'ブラジル',
      'AR': 'アルゼンチン',
      'MX': 'メキシコ',
      'ZA': '南アフリカ',
      'IN': 'インド',
      'TH': 'タイ',
      'SG': 'シンガポール',
      'MY': 'マレーシア',
      'ID': 'インドネシア',
      'PH': 'フィリピン',
      'TW': '台湾',
      'HK': '香港',
      'MO': 'マカオ',
      'other': '不明',
    });
    return '$_temp0';
  }

  @override
  String get locationNotFixed => '未測位';

  @override
  String get simulatedLocation => 'シミュレーション位置';

  @override
  String get savedLocation => '保存された位置';

  @override
  String get locationFailed => '測位失敗';

  @override
  String get locationStopped => '測位を停止しました';

  @override
  String get locationFixed => '測位済み';

  @override
  String get locationPermission => '位置情報の権限を許可してください…';

  @override
  String get gpsLocating => 'GPS 測位中…';

  @override
  String get webLocationUnsupported => 'Web では自動測位に対応していません。座標を手動で入力してください';

  @override
  String locationStreamError(String error) {
    return '位置情報ストリームの異常：$error';
  }

  @override
  String locationInitError(String error) {
    return '位置情報の初期化に失敗しました：$error';
  }

  @override
  String get beaconDisabled => 'オフ';

  @override
  String get waitingForLocation => '測位を待機中';

  @override
  String get imminent => 'まもなく';

  @override
  String get connTapToConnect => '未接続 · 接続ボタンで APRS-IS に接続';

  @override
  String get connManuallyDisconnected => '未接続 · 手動で切断';

  @override
  String connAutoReconnect(int seconds) {
    return '接続が切れました · $seconds 秒後に再接続…';
  }

  @override
  String connConnectingTarget(String target) {
    return '$target に接続中…';
  }

  @override
  String connOnline(String call) {
    return '接続中 · $call オンライン';
  }

  @override
  String connRetry(int seconds) {
    return '接続失敗 · $seconds 秒後に再試行…';
  }

  @override
  String connPositionSent(String call) {
    return '接続中 · 位置を送信しました（$call）';
  }

  @override
  String get connDemoBeacon => '未接続 · 位置を送信しました（シミュレーション）';

  @override
  String get connPasscodeInvalid => '接続中 · 未検証（Passcode が誤っている可能性）';

  @override
  String get mapTypeAmap => 'AMAP';

  @override
  String get mapTypeAmapSatellite => 'AMAP 衛星';

  @override
  String get mapTypeVector => 'ベクター地図';

  @override
  String get amapGroup => '国内';

  @override
  String get domesticMaps => '中国の地図';

  @override
  String get internationalMaps => '海外の地図';

  @override
  String get metricUnits => 'メートル法 (km/h, m)';

  @override
  String get coordDisplay => '座標表示';

  @override
  String mapDefaultCoord(int level) {
    return '北京 · ズーム $level';
  }

  @override
  String secondsValue(int count) {
    return '$count 秒';
  }

  @override
  String get stationSettingsDetail => 'コールサイン・SSID・シンボル・メモ';

  @override
  String get stationIdentity => '無線局の識別';

  @override
  String get aprsCallsignHint => 'APRS コールサイン（例：BV2AAA）';

  @override
  String get displayInfo => '表示情報';

  @override
  String get ssidSuffix => 'SSID 接尾辞';

  @override
  String get chooseSsidSuffix => 'SSID 接尾辞を選択';

  @override
  String get mySymbol => 'マイシンボル';

  @override
  String get moreSymbols => 'その他のシンボル';

  @override
  String get allAprsSymbols => 'APRS シンボル一覧';

  @override
  String get beaconSettingsDetail => 'GPS ソース・ビーコン・手動位置';

  @override
  String get locationSource => '位置情報のソース';

  @override
  String get useDeviceLocation => '端末の位置情報を使用';

  @override
  String get manualCoordinates => '座標を手動入力';

  @override
  String get locationMode => '測位モード';

  @override
  String get settingsLocModeSubtitle => '測位方法を選択';

  @override
  String get locModeGps => 'GPS のみ';

  @override
  String get locModeGpsDesc => '衛星のみ。省電力';

  @override
  String get locModeGpsNetwork => 'GPS ＋ ネットワーク';

  @override
  String get locModeGpsNetworkDesc => 'ネットワークは補助のみ（GPS が途切れたとき）。粗い測位は軌跡に記録しません';

  @override
  String get locModeNetwork => 'ネットワークのみ';

  @override
  String get locModeNetworkDesc => '基地局 / Wi-Fi のみ（誤差は数百 m）。最も省電力で、GPS のない端末向け';

  @override
  String get locModeNetworkHint =>
      'ネットワークのみモードでは基地局 / Wi-Fi のみで測位します。誤差は数百 m になることがあり、軌跡と履歴には**記録しません**。「粗い測位でも自動送信を強制」をオンにしない限り自動送信しません。';

  @override
  String get beaconingSection => '自動送信';

  @override
  String get beaconIntervalTip => '位置ビーコンの送信間隔（最短 5 秒）';

  @override
  String get beaconNetInterval => 'ネットワークのみの送信間隔（秒）';

  @override
  String get beaconNetIntervalTip =>
      'ネットワークのみモードでは固定間隔を使用します。基地局/Wi-Fi 測位には信頼できる速度がないため、スマートビーコン（速度 / 距離 / 旋回）は使いません';

  @override
  String get beaconContent => 'ビーコンの内容';

  @override
  String get beaconContentDesc => '位置ビーコンと一緒に送信';

  @override
  String get beaconTripMileage => '今回の走行距離';

  @override
  String get beaconTotalMileage => '累計走行距離';

  @override
  String get iosFeatureUnsupported =>
      'iOS はクラシック Bluetooth / USB シリアル接続に対応していません（MFi 認証アクセサリのみ）。この機能は有効にできません。代わりに APRS-IS を利用してください。';

  @override
  String get phoneBattery => '端末のバッテリー';

  @override
  String get locationStatus => '測位状態';

  @override
  String get relocate => '再測位';

  @override
  String get startGps => 'GPS 測位を開始';

  @override
  String get trackingBeaconing => '測位中で、位置を継続的に送信しています';

  @override
  String get manualLocation => '手動位置';

  @override
  String get latitudeHint => '緯度 39.9042';

  @override
  String get longitudeHint => '経度 116.4074';

  @override
  String get invalidLatLng => '有効な緯度・経度を入力してください';

  @override
  String myLocationSetGrid(String grid) {
    return '位置を設定しました · グリッド $grid';
  }

  @override
  String get applyCoordinates => '座標を適用';

  @override
  String get pickOnMap => '地図で選択';

  @override
  String get manualLocationHelp =>
      '自動測位できない場合は、緯度・経度を手動入力するか地図で地点を選べます。ビーコン送信と局との距離計算に使われます。';

  @override
  String get passcodeTip => 'APRS-IS のログイン用 Passcode（オンラインで生成可能）。-1 は未検証を意味します';

  @override
  String get websocketOptional => 'WebSocket URL（任意）';

  @override
  String get configChanged => '設定を変更しました';

  @override
  String get reconnectToApply => '再接続後に反映されます';

  @override
  String get reconnected => '再接続しました';

  @override
  String get connectFailedCheckConfig => '接続に失敗しました。設定を確認してください';

  @override
  String get rangeFilterDesc => '設定した範囲内の局のパケットのみ受信します';

  @override
  String get filterCenterFollows => 'フィルター中心を自分の位置に追従';

  @override
  String get radiusTip => '受信半径（km）。「保存して適用」で反映されます';

  @override
  String get maxStationsTip => 'メモリに保持する最大局数（既定は無制限。より大きな値も設定可）';

  @override
  String filterSavedRadius(String saved, int radius) {
    return '$saved · 半径 $radius km';
  }

  @override
  String get receiveFilterDesc2 => '範囲フィルターに加えて、国・地域ごと、または正確なコールサインで局を受信します';

  @override
  String get receiveCountryDesc => 'コールサインの接頭辞で、ある国・地域の局をまとめて受信';

  @override
  String get noCountriesSelected => '国・地域が未選択';

  @override
  String get receiveOthersDesc => '選択した国に一致しない特殊なコールサインの局も受信';

  @override
  String get addCountry => '国・地域を追加';

  @override
  String get chatSettingsDetail => 'メッセージ・連絡先・チャットデータ';

  @override
  String get messageCountLabel => 'メッセージ件数';

  @override
  String get manageContacts => '連絡先の管理';

  @override
  String deleteAllChatsConfirm(int count) {
    return 'チャット履歴 $count 件をすべて削除しますか？この操作は取り消せません。';
  }

  @override
  String get chatCleared => 'チャット履歴を消去しました';

  @override
  String get noContacts => '連絡先がありません';

  @override
  String get addOrFavoriteContact => '右上の「追加」をタップするか、地図で局をお気に入りに登録してください';

  @override
  String movingWithSpeed(String speed) {
    return '移動中 · $speed';
  }

  @override
  String get callsignMin3 => 'コールサインは 3 文字以上必要です';

  @override
  String get deleteContact => '連絡先を削除';

  @override
  String deleteContactConfirm(String call) {
    return '連絡先 $call を削除しますか？';
  }

  @override
  String contactDeleted(String call) {
    return '$call を削除しました';
  }

  @override
  String get dataMaintenance => 'データ管理';

  @override
  String get clearAllData => 'すべてのデータを消去';

  @override
  String get clearAllDataIntro => '以下のローカルデータをすべて削除します：';

  @override
  String get chatHistory => 'チャット履歴';

  @override
  String get logs => 'ログ';

  @override
  String get irreversibleKeepSettings => 'この操作は取り消せません。接続設定とコールサインは削除されません。';

  @override
  String get confirmClearAllData => 'すべてのデータを消去';

  @override
  String get clearAllDataConfirm => 'すべてのローカルデータを消去しますか？この操作は取り消せません。';

  @override
  String get allDataCleared => 'すべてのデータを消去しました';

  @override
  String get confirmClear => '消去する';

  @override
  String get allowLandscape => '横向き表示を許可';

  @override
  String get packetParseTest => 'パケット解析テスト';

  @override
  String get packetParseHint =>
      '生の APRS パケットを貼り付け（例：\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>テスト局）';

  @override
  String get parseAndApply => '解析して適用';

  @override
  String get oobePasscodeMissing => 'Passcode が未入力';

  @override
  String get oobePasscodeMissingDesc =>
      'Passcode は APRS-IS のログイン用検証コードで、あなたのコールサインを識別するために使われます。\n\n既定値の -1（未検証）でも接続はできますが、メッセージやグループの送受信が正常に行えません。\n\nhttps://aprs.cool/AprsPG でコールサインを入力して正しい Passcode を調べてから入力してください。';

  @override
  String get continueAnyway => 'このまま続行';

  @override
  String get fillPasscode => '入力する';

  @override
  String get oobeMapFeatureDesc => 'オンライン地図タイルで、近くの APRS 局と軌跡を表示';

  @override
  String get oobeGpsFeatureDesc => '位置を自動取得し、APRS-IS へビーコンを送信';

  @override
  String get oobeMsgFeatureDesc => '局とメッセージを送受信。自動応答に対応';

  @override
  String get oobeIsFeatureDesc => '公共サーバーに接続し、世界中の局のデータを受信';

  @override
  String get oobeBackgroundTip =>
      'ヒント：バックグラウンドでの位置送信を維持するため、システム設定で APRSlocus のバックグラウンド動作を許可し、省電力最適化を無効にし、自動起動を許可してください。';

  @override
  String get oobeNextSteps => '次の数ステップで基本設定を完了します。後から設定で変更できます。';

  @override
  String get ssidDescShort => 'SSID はコールサインの後ろに付く数字の識別子です（例：BG7ABC-9 の -9）';

  @override
  String get ssidOptional => 'SSID 接尾辞（任意）';

  @override
  String get noSsid => '接尾辞なし（基本コールサイン）';

  @override
  String fullCallsign(String call) {
    return '完全なコールサイン：$call';
  }

  @override
  String get passcodeImportant => 'Passcode は非常に重要です';

  @override
  String get passcodeImportantDesc =>
      '正しい Passcode は、グループメッセージの受信と確認応答の送信に必要です。-1 でも接続はできますが、メッセージの送受信が正常に行えません。';

  @override
  String get lookupPasscode => 'あなたの Passcode を調べる →';

  @override
  String get passcodeLookupHint => 'コールサインを入力すると取得できます（例：BV2AAA）';

  @override
  String sendToGroupHint(String group) {
    return '$group に送信…';
  }

  @override
  String sendToCallHint(String call) {
    return '$call に送信…';
  }

  @override
  String get selectMessageReply => 'メッセージを選んで返信…';

  @override
  String get broadcastShort => '一斉送信';

  @override
  String memberCount(int count) {
    return 'メンバー $count 名';
  }

  @override
  String memberCountTap(int count) {
    return '$count 名 · タップで表示';
  }

  @override
  String get stepRecipients => '宛先';

  @override
  String get stepContent => '内容';

  @override
  String get selectAllOnline => 'オンラインをすべて選択';

  @override
  String get clearSelection => '選択を解除';

  @override
  String get onlineOnly => 'オンラインのみ';

  @override
  String get noRecipients => '宛先が未選択';

  @override
  String selectedRecipients(int count) {
    return '$count 人を選択';
  }

  @override
  String sendRecipientsList(int count, String calls) {
    return '$count 人に送信します：$calls';
  }

  @override
  String get stepName => '名前';

  @override
  String get stepMembers => 'メンバー';

  @override
  String get groupChatExplain =>
      'グループはグループ用コールサインでメッセージを同報し、全メンバーが受信できます。作成するとグループ用コールサインが自動生成され、選択したメンバーに招待が送られます。';

  @override
  String get noMembersSelected => 'メンバーが未選択';

  @override
  String get memberBlocked => 'ブロック済み';

  @override
  String get memberJoined => '参加済み';

  @override
  String get memberPending => '確認待ち';

  @override
  String get memberDeclined => '拒否済み';

  @override
  String get memberLeft => '退出済み';

  @override
  String get memberTimeout => 'タイムアウト';

  @override
  String get unblock => 'ブロック解除';

  @override
  String get block => 'ブロック';

  @override
  String get groupOwner => 'グループ作成者';

  @override
  String systemMemberJoined(String call) {
    return '$call がグループに参加しました';
  }

  @override
  String systemMemberLeft(String call) {
    return '$call がグループから退出しました';
  }

  @override
  String systemInviteDeclined(String call) {
    return '$call が招待を拒否しました';
  }

  @override
  String get copyAllLogs => 'すべてのログをコピー';

  @override
  String copiedLogs(int count) {
    return 'ログ $count 件をコピーしました';
  }

  @override
  String get clearLogs => 'ログを消去';

  @override
  String get noLogs => 'ログがありません';

  @override
  String get supportProject => '皆さまの支援がプロジェクトを前へ進めます';

  @override
  String get continuousIteration => '継続的な改善';

  @override
  String get continuousIterationDesc => 'APRSlocus の機能と体験を不断に改善';

  @override
  String get sponsorSupport => 'スポンサー';

  @override
  String get sponsorMethods => '支援方法';

  @override
  String qrCodeTitle(String title) {
    return '$title の QR コード';
  }

  @override
  String get qrLoadFailed => 'QR コード画像の読み込みに失敗しました';

  @override
  String get qrSaveWechat => '画像を長押しで保存 · WeChat でスキャンして支援';

  @override
  String get tapAnywhereClose => 'どこかをタップして閉じる';

  @override
  String vectorMapLoadFailed(String error) {
    return 'ベクター地図の読み込みに失敗しました\n$error';
  }

  @override
  String get loadingVectorMap => 'ベクター地図を読み込み中…';

  @override
  String get updateChannel => '更新チャネル';

  @override
  String get updateChannelQinglingHint => '自前ミラーチャネル（清零）';

  @override
  String serverReturned(int code) {
    return 'サーバーの応答：$code';
  }

  @override
  String get invalidResponseData => '応答データの形式が不正です';

  @override
  String get noVersionsFound => 'バージョンが見つかりません';

  @override
  String get noWindowsInstaller => 'このバージョンには Windows インストーラーがありません';

  @override
  String get noApkInstaller => 'このバージョンには APK がありません';

  @override
  String get connectingEllipsis => '接続中…';

  @override
  String downloadHttpError(int code) {
    return 'ダウンロード失敗：HTTP $code';
  }

  @override
  String downloadedBytes(String received, String total) {
    return 'ダウンロード済み $received / $total';
  }

  @override
  String androidInstallHelp(String path) {
    return 'インストーラーの保存先：\n$path\n\n「インストール」をタップすると、システムのインストール確認が表示されます。\n\n「提供元不明のアプリのインストールが許可されていません」と表示された場合は、システム設定で本アプリに不明なアプリのインストールを許可してください。';
  }

  @override
  String windowsInstallHelp(String path) {
    return 'インストーラーの保存先：\n$path\n\n「今すぐ実行」をタップすると起動します。保存先フォルダを開くこともできます。';
  }

  @override
  String get openContainingFolder => '保存先フォルダを開く';

  @override
  String get runNow => '今すぐ実行';

  @override
  String get cannotRunInstaller => 'インストーラーを起動できませんでした。保存先フォルダから手動で開いてください';

  @override
  String get cannotLaunchInstaller => 'インストーラーを起動できませんでした。パッケージを手動で開いてください';

  @override
  String get openPackageManually => 'ファイルマネージャーでパッケージを開いてください';

  @override
  String cannotOpenPackage(String error) {
    return 'パッケージを開けません：$error';
  }

  @override
  String get installPermissionTitle => 'アプリのインストール許可が必要です';

  @override
  String get installPermissionDesc =>
      'APRSlocus にアプリのインストールが許可されていないようです。\n\n「設定へ」をタップし、「提供元不明のアプリ」で本アプリにインストールを許可してから、戻って再試行してください。';

  @override
  String get recheck => '再確認';

  @override
  String newVersionTitle(String version) {
    return '新しいバージョン v$version があります';
  }

  @override
  String repoLatestTitle(String version) {
    return 'リポジトリの最新 v$version';
  }

  @override
  String get checkingLatest => '最新バージョンを確認中…';

  @override
  String get connectingGitCode => 'GitCode サーバーに接続中';

  @override
  String get noReleaseNotes => '更新内容がありません';

  @override
  String noInstallerHistoryHint(String platform) {
    return 'このバージョンには $platform のインストーラーがありません。過去のバージョンからダウンロード可能なものを選んでください';
  }

  @override
  String get latestVersionLabel => '最新バージョン';

  @override
  String packageSize(String platform, String size) {
    return '$platform インストーラーのサイズ：$size';
  }

  @override
  String get updateContents => '更新内容';

  @override
  String get redownload => '再ダウンロード';

  @override
  String get downloadInstaller => 'インストーラーをダウンロード';

  @override
  String get downloadAndInstall => 'ダウンロードしてインストール';

  @override
  String get localPackageExists => 'ローカルにインストーラーがあります';

  @override
  String get packageDeleted => 'インストーラーを削除しました';

  @override
  String versionCount(int count) {
    return '$count 件';
  }

  @override
  String get noInstaller => 'インストーラーなし';

  @override
  String get download => 'ダウンロード';

  @override
  String get viewChangelog => '更新履歴を表示';

  @override
  String versionChangelog(String version) {
    return 'v$version の更新履歴';
  }

  @override
  String get gotIt => '了解';

  @override
  String get leaveAction => '退出';

  @override
  String localRepoVersion(Object latest, Object local) {
    return 'ローカル v$local · リポジトリ最新 v$latest';
  }

  @override
  String get unverified => '未検証';

  @override
  String get passcodeUnverifiedHint => '-1（未検証）';

  @override
  String get passcodeMessageWarning =>
      'APRS-IS のログイン用 Passcode。-1 ではメッセージの送受信が正常に行えません。';

  @override
  String get settingsStationIdentitySubtitle => 'コールサイン・SSID・メモ';

  @override
  String get settingsDisplayInfoSubtitle => 'マイシンボルと現在の位置';

  @override
  String get settingsLocSourceSubtitle => '座標のソースを選択';

  @override
  String get settingsBeaconSubtitle => '送信スイッチ・間隔・内容';

  @override
  String get settingsManualLocSubtitle => '測位できない場合は手動入力または地図で選択';

  @override
  String get settingsManualLocHint =>
      '自動測位できない場合は、緯度・経度を手動入力するか地図で地点を選べます。ビーコン送信と局との距離計算に使われます。';

  @override
  String get settingsConnStatusSubtitle => '接続状態と情報';

  @override
  String get settingsServerSubtitle => 'APRS-IS サーバーと Passcode';

  @override
  String get settingsFilterSubtitle => 'フィルター中心と受信半径';

  @override
  String get settingsReceivePrefSubtitle => '国・地域またはコールサインで受信';

  @override
  String get settingsGeneralSubtitle => 'テーマ・言語・座標表示';

  @override
  String get settingsMapSubtitle => '地図の種類と表示';

  @override
  String get settingsChatStatsSubtitle => 'メッセージと連絡先の統計';

  @override
  String get settingsChatManageSubtitle => '連絡先とチャットデータ';

  @override
  String get settingsClearDataSubtitle => 'ローカル記録の削除';

  @override
  String get settingsLabSubtitle => '実験的機能';

  @override
  String get settingsDevSubtitle => 'デバッグとテスト';

  @override
  String get settingsFilterHint => '設定した範囲内の局のパケットのみ受信します';

  @override
  String get settingsReceivePrefHint =>
      '範囲フィルターに加えて、国・地域ごと、または正確なコールサインで局を受信します';

  @override
  String get settingsContribCodeOptimization => 'コード最適化';

  @override
  String get eggBg2hcb => '人生ってほんとにニャンニャンだね';

  @override
  String get deviceInfoTitle => 'デバイス識別';

  @override
  String get deviceToCall => '宛先コールサイン';

  @override
  String get deviceModel => '機種';

  @override
  String get deviceClass => 'デバイス分類';

  @override
  String get deviceFilter => 'デバイスフィルター';

  @override
  String get lookupQrz => 'QRZ コールサイン';

  @override
  String get lookupAprsFi => 'aprs.fi の位置';

  @override
  String get aprsTv => 'APRS.tv';

  @override
  String get aprsTvInfo => '詳細ページ';

  @override
  String get aprsTvMap => '地図で表示';

  @override
  String get linkOpenFailed => 'リンクを開けません';

  @override
  String get beaconAutoAskTitle => '接続しました。位置を自動送信しますか？';

  @override
  String get beaconAutoAskDesc =>
      '接続後、APRSlocus が定期的に位置（ビーコン）を自動送信しますか？移動局では有効化を推奨します。メッセージ受信と周辺局の表示だけなら無効でも構いません（いつでも手動で 1 回送信できます）。';

  @override
  String get beaconAutoYes => '自動送信';

  @override
  String get beaconAutoNo => '今はしない（受信のみ）';

  @override
  String get beaconOffChip => '自動送信はオフ';

  @override
  String get quickTrackCreate => '追跡グループを作成';

  @override
  String get quickTrackHint =>
      '受信済みの局からメンバーを選ぶか、コールサインを手入力して追加できます。チャットグループを作らなくても、そのまま地図で追跡できます。';

  @override
  String get quickTrackName => 'グループ名（任意）';

  @override
  String get quickTrackPickLabel => '追跡する局を選択';

  @override
  String get quickTrackNoStations => '受信済みの局がありません。コールサインを直接入力できます（複数はカンマ区切り）';

  @override
  String get quickTrackManualHint => 'コールサインを入力（例：BG7PGW,BG7LMW）';

  @override
  String get quickTrackStart => '追跡を開始';

  @override
  String get quickTrackNeedMembers => 'コールサインを 1 つ以上選択または入力してください';

  @override
  String get weatherPanelTitle => '天気 · ハムのヒント';

  @override
  String get weatherPanelSub => '和風天気（QWeather）· 現在地';

  @override
  String get weatherRefresh => '更新';

  @override
  String get weatherPowered => 'データ提供：和風天気（QWeather）· APRSlocus';

  @override
  String get hfTitle => 'HF 伝搬';

  @override
  String get hfSixMeter => '6m バンド';

  @override
  String get hfEs => 'Es（スポラディック E）';

  @override
  String get hfAurora => 'オーロラ';

  @override
  String get hfF2 => 'F2 層';

  @override
  String get hfBand => 'バンド';

  @override
  String get hfDay => '昼';

  @override
  String get hfNight => '夜';

  @override
  String get hfNow => '現在';

  @override
  String get hfSfi => '太陽フラックス';

  @override
  String get hfKp => 'Kp 指数';

  @override
  String get hfAIndex => 'A 指数';

  @override
  String get hfSunspots => '黒点数';

  @override
  String get hfXray => 'X 線';

  @override
  String get hfSolarWind => '太陽風';

  @override
  String get hfGeomag => '地磁気';

  @override
  String get hfNoise => 'ノイズ';

  @override
  String get hfMuf => 'MUF';

  @override
  String get hfNoData => 'HF 伝搬データがありません（オンライン時に自動取得します）';

  @override
  String get hfUnavailable => 'HF 伝搬サービスを利用できません';

  @override
  String get hfQGood => '良好';

  @override
  String get hfQFair => '普通';

  @override
  String get hfQPoor => '不良';

  @override
  String get hfQClosed => '伝搬なし';

  @override
  String get hfPowered => '伝搬データ: hamqsl.com（N0NBH）· 全球平均であり現地実測ではありません';

  @override
  String get hfTipStorm =>
      '地磁気嵐（Kp≥5）：極域の HF 伝搬は大きく減衰し、極横断 DX はほぼ途絶えます。低緯度経路かローカル VHF/UHF へ';

  @override
  String get hfTipGeomagActive =>
      '地磁気がやや乱れています：高緯度の HF 伝搬は普段より不安定です。DX は呼び出し時間を多めに';

  @override
  String get hfTipLowSfi => '太陽活動が低調（SFI<100）：昼間の 15/12/10m は期待薄。40/30/20m を優先';

  @override
  String get hfTipHighSfi => '太陽活動が活発（SFI≥150）：昼間の 15/12/10m で遠距離 DX の見込み';

  @override
  String get hfTipHighNoise =>
      'ノイズフロアが高い：弱い信号は取りにくいです。帯域を狭め、RF ゲインを下げ、必要なら狭帯域モードで';

  @override
  String hfTipBandGood(String b) {
    return '$b の伝搬が良好：今はこのバンドを優先';
  }

  @override
  String hfTipBandPoor(String b) {
    return '$b の伝搬が不良：別のバンドへ、または日の出・日の入りのグレーライン待ち';
  }

  @override
  String get weatherCurLoc => '現在地';

  @override
  String get weatherNoLoc => '位置情報がありません。「マイ無線局」で位置情報を有効にしてから天気をご覧ください';

  @override
  String get weatherUnavail => '天気サービスは一時的に利用できません';

  @override
  String get weatherDataFail => '天気データの取得に失敗しました';

  @override
  String get weatherConnFail => '天気サービスへの接続に失敗しました';

  @override
  String get weatherCloud => '雲量';

  @override
  String get weatherDew => '露点';

  @override
  String get weatherHumidity => '湿度';

  @override
  String get weatherWindDir => '風向';

  @override
  String get weatherWindScale => '風力';

  @override
  String get weatherWindSpeed => '風速';

  @override
  String get weatherPressure => '気圧';

  @override
  String get weatherVis => '視程';

  @override
  String get weatherPrecip => '降水量';

  @override
  String weatherFeels(String v) {
    return '体感 $v°';
  }

  @override
  String weatherObserved(String t) {
    return '観測 $t';
  }

  @override
  String get hamTitle => 'アマチュア無線のアドバイス';

  @override
  String get hamNoData => '天気を取得すると、アンテナ設営・交信・落雷対策の安全アドバイスを表示します';

  @override
  String get hamStorm1 =>
      '雷雨時：屋外でのアンテナ設営・操作は絶対に避けてください！落雷の誘導による機器破損を防ぐため、アンテナのフィーダーを外してください';

  @override
  String get hamStorm2 => 'すでに設営済みなら速やかに撤収・倒してください。屋内での中継・短波の受信に切り替え、機器の防湿に注意';

  @override
  String get hamRain =>
      '降水あり：屋外設営時はレインカバー／防水ボックスを用意し、コネクタはテープや熱収縮チューブで密封、フィーダーに水が溜まらないように';

  @override
  String get hamCold =>
      '低温・降雪：リチウム電池の容量が大きく低下します。予備電池を多めに持参し、体で温めてください。アンテナの着氷時は SWR の変化に注意';

  @override
  String hamWind(String w) {
    return '風力 $w：アンテナには必ず支線を張って補強し、撤収時は八木・ロングワイヤを倒してください';
  }

  @override
  String hamHot(String t) {
    return '高温 $t°C：熱中症対策と水分補給を。機器は長時間のフルパワー送信による過熱を避けてください';
  }

  @override
  String hamHumid(String h) {
    return '湿度 $h%：湿気は絶縁とアンテナ効率を下げ、VHF/UHF の減衰が大きくなります。コネクタの防錆に注意';
  }

  @override
  String hamFog(String v) {
    return '視程不良（${v}km）：移動と設営は安全に。霧は大気ダクトを生みやすく、遠距離の V/U 交信のチャンスです';
  }

  @override
  String get hamGood => '天気良好、設営日和です！V/U 帯はローカル中継と直接波を試し、短波は夜間の電離層変化に注目';

  @override
  String hamWindExtra(String w) {
    return '$w の風があります。アンテナの支線補強を推奨します。野外での設営は安全に';
  }

  @override
  String get hamStorm3 =>
      '落雷が接近：アンテナのフィーダーを無線機から外し、屋外の接地端子へ移して放電させてください。電源を切りプラグを抜き、商用電源や LAN 経由のサージ侵入を防ぎます。屋外アンテナと固定電話は使用しないでください';

  @override
  String get hamStorm4 =>
      '雷雨の前後は静電ノイズ（QRN）が急増し、短波のノイズフロアが上がります。雷活動が止まってから約 30 分後に設営と送信を再開してください';

  @override
  String get hamExtreme =>
      '豪雨・極端な降水：鉄砲水・浸水・落石に注意し、河岸や低地での設営は避けてください。フィーダーの壁面取入口にはドリップループを作り、雨水が屋内に流れ込まないように';

  @override
  String hamGale(String w) {
    return '風力 $w：タワーやマストへの登攀作業は禁止です！八木・ロングワイヤは必ず倒すか下ろし、支線・アンカー・ステーを点検してください';
  }

  @override
  String get hamIce =>
      'アンテナとフィーダーの着氷は SWR を上げ、着氷荷重を増やします。フルパワーで無理に送信せず、まず支線の張力を確認し、氷が解けてから通常運用してください';

  @override
  String get hamFrost =>
      '気温 0℃ 未満：リチウム電池の容量が急減します。予備電池はポケットで保温してください。手足と顔の凍傷に注意し、カイロを持参';

  @override
  String get hamHeat2 =>
      '高温時は PA と電源が過熱でデレーティングしやすくなります。出力を下げ、連続送信時間を短くし、通風・放熱を確保してください';

  @override
  String get hamDust =>
      '砂塵時：細かい砂がコネクタやがいしに入ると漏れとノイズの原因になります。防塵キャップを使用してください。乾燥摩擦で静電気が溜まりやすいため、接地による放電に注意';

  @override
  String get hamAir =>
      '大気質不良：屋外設営時はマスクを着用し、激しい作業を控えてください。汚染物質がアンテナがいしに付着すると漏れノイズの原因になるため、撤収後に清掃を';

  @override
  String hamDew(String d) {
    return '露点差が $d℃ しかなく、空気が飽和に近い状態です：機器とフィーダーが結露しやすくなります。撤収後は温度を戻して除湿してから通電し、短絡を避けてください';
  }

  @override
  String hamUV(String u) {
    return 'UV 指数 $u と高めです：野外設営時は日焼け対策を。長時間の直射は同軸ケーブルの外被やタイラップの劣化を早めます';
  }

  @override
  String hamLowPressure(String p) {
    return '気圧が低め（$p hPa）：天気が崩れやすくなっています。長時間の野外設営では退路を確保し、最新の警報・注意報に注意してください';
  }

  @override
  String hamHighPressure(String p) {
    return '気圧が高く（$p hPa）安定：逆転層ができやすく、VHF/UHF で大気ダクトが発生する可能性があります。見通し外の遠距離直接波や中継交信を試してみてください';
  }

  @override
  String get hamGrayLine =>
      '日出・日没のグレーライン時間帯です：20/40m の短波伝搬が最良で、大陸間の DX 交信の黄金時間です';

  @override
  String get hamNight =>
      '夜間は D 層が消滅：80/40m の吸収が減りノイズも低いため、国内および夜間の長距離通信に適しています';

  @override
  String get hamRainFade =>
      '強い降水は 1.2GHz 以上の周波数帯にレインフェードの影響を与えます。マイクロ波や EME の交信は、より低いバンドに変更するか雨が弱まるのを待つことをおすすめします';

  @override
  String get hamShower =>
      'にわか雨は急に来て去ります：レインカバーを用意し、雲の動きに注意してください。撤収前に送信を止めてからフィーダーを外してください';

  @override
  String get hamLevelDanger => '安全警告';

  @override
  String get hamLevelWarn => '注意';

  @override
  String get hamLevelGood => '交信チャンス';

  @override
  String get hamLevelTip => '運用のヒント';

  @override
  String hamMore(String n) {
    return 'アドバイス $n 件をすべて表示';
  }

  @override
  String get hamLess => '折りたたむ';

  @override
  String get weatherForecast3 => '3 日間予報';

  @override
  String get weatherDaily15 => '15 日間の天気を見る';

  @override
  String get weatherDaily15Title => '15 日間の天気傾向';

  @override
  String get weatherToday => '今日';

  @override
  String get weatherTomorrow => '明日';

  @override
  String get weatherDayAfter => '明後日';

  @override
  String weatherWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': '月',
      '2': '火',
      '3': '水',
      '4': '木',
      '5': '金',
      '6': '土',
      '7': '日',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get weatherSunrise => '日の出';

  @override
  String get weatherSunset => '日の入り';

  @override
  String get weatherUV => '紫外線';

  @override
  String get weatherDetails => '詳細データ';

  @override
  String get weatherAQIPrimary => '主要汚染物質';

  @override
  String get airExcellent => '優';

  @override
  String get airGood => '良';

  @override
  String get airModerate => '軽度汚染';

  @override
  String get airUnhealthy => '中度汚染';

  @override
  String get airVeryUnhealthy => '重度汚染';

  @override
  String get airHazardous => '深刻な汚染';

  @override
  String get weatherAir => '大気質';

  @override
  String get issStation => 'ISS';

  @override
  String get applyStationFilter => '局フィルターを地図に適用';

  @override
  String get stationFilterOn => '局パネルのフィルターで表示中';

  @override
  String get stationList => '局リスト';

  @override
  String get statsPanel => '統計パネル';

  @override
  String get statsOverview => 'システム概要';

  @override
  String get statsTotalRx => '総受信数';

  @override
  String get statsTotalTx => '総送信数';

  @override
  String get statsRate => '受信レート';

  @override
  String statsPerMin(String n) {
    return '$n/分';
  }

  @override
  String get statsStationsTotal => '局の総数';

  @override
  String get statsCap => '容量上限';

  @override
  String get statsConn => '接続状態';

  @override
  String get statsConnected => '接続済み';

  @override
  String get statsDisconnected => '未接続';

  @override
  String get statsMyGrid => 'マイ大グリッド';

  @override
  String get statsAprslocusUsers => 'APRSlocus ユーザー';

  @override
  String get statsFarthest => '最遠の局';

  @override
  String get statsStatusDist => '局の状態分布';

  @override
  String get statsTypeDist => 'APRS 種類分布';

  @override
  String get statsGridDist => '大グリッド別の局分布';

  @override
  String get statsGridHint => 'Maidenhead 大グリッド（4 文字）別に局数を集計して並べ替え';

  @override
  String statsGridCount(String n) {
    return '$n グリッド';
  }

  @override
  String get statsGridEmpty => '局の位置データがありません';

  @override
  String get statsDeviceDist => 'デバイス分類分布';

  @override
  String get statsOther => 'その他の指標';

  @override
  String get statsAvgSpeed => '平均速度';

  @override
  String get statsLastHeard => '最近の受信';

  @override
  String get statsPackets => 'パケット（直近）';

  @override
  String get statsNoData => 'データなし';

  @override
  String get noStationsFiltered => '現在のフィルター条件に一致する局がありません';

  @override
  String get noStationsFilteredHint =>
      'フィルターまたは受信範囲が狭すぎます。フィルターを解除して再試行してください。受信範囲は「設定 → 受信範囲」にあります。';

  @override
  String get clearStationFilter => 'フィルターを解除';

  @override
  String get clearSearch => '検索を解除';

  @override
  String get activeConditions => '適用中の条件';

  @override
  String get statsMovingCount => '移動中の局';

  @override
  String get statsOnlineRate => 'オンライン率';

  @override
  String get statsGridCountLabel => '大グリッド数';

  @override
  String get maxPackets => 'パケット保持件数';

  @override
  String get maxPacketsTip => 'パケットページに保持する履歴件数（既定 2000。増やすとメモリを多く消費します）';

  @override
  String get maxTrackPts => '軌跡点数の上限';

  @override
  String get maxTrackPtsTip =>
      '局ごとに保持する軌跡点数（既定 300。移動軌跡をどこまで遡れるかを決めます。20m 以上の移動時のみ記録）';

  @override
  String get onlineWindow => 'オンライン判定時間（分）';

  @override
  String get onlineWindowTip => '局の最終送信からこの時間を超えるとオフラインとみなします（既定 5 分）';

  @override
  String get chatRecords => 'チャット履歴';

  @override
  String get chatRecordsCleared => 'チャット履歴を消去しました';

  @override
  String get deviceCat => 'デバイス';

  @override
  String get deviceCatDesc => 'データソース・リンク・iGate';

  @override
  String get deviceSettings2 => 'デバイス設定';

  @override
  String get deviceSettingsSubtitle => '無線機を接続';

  @override
  String get underConstruction => '工事中・未公開';

  @override
  String get underConstructionHint => 'この機能は開発中です。もうしばらくお待ちください';

  @override
  String get storageLimit => 'データ上限';

  @override
  String get storageLimitSubtitle => 'ローカルに保持するデータ量';

  @override
  String get connectionCard2 => 'APRS-IS 接続';

  @override
  String get immersiveMap => 'イマーシブマップ';

  @override
  String get immersiveMapTip => 'ナビスタイル：自分中心・進行方向を上・四隅 HUD';

  @override
  String get headingUp => '進行方向を上';

  @override
  String get northUp => '北を上';

  @override
  String get followMe => '自分を追従';

  @override
  String get beaconCountdown => '送信カウントダウン';

  @override
  String get beaconOff => 'オフ';

  @override
  String get unlocated => '未測位';

  @override
  String get platform => 'プラットフォーム';

  @override
  String get nearbyStations => '近くの局';

  @override
  String get honorWall => '栄誉ウォール';

  @override
  String get accountHonors => 'アカウントの栄誉';

  @override
  String get achievementsSection => '実績';

  @override
  String get notLit => '未点灯';

  @override
  String honorCriteriaLine(String c) {
    return '獲得条件：$c';
  }

  @override
  String get badgeFallback => 'バッジ';

  @override
  String honoredBadges(String n, String m) {
    return 'バッジ $n/$m 点灯';
  }

  @override
  String achievementsProgress(String n, String m) {
    return '実績 $n/$m';
  }

  @override
  String get beaconNotConnected => '未接続';

  @override
  String get beaconSendRejected => '位置ビーコンを送信できませんでした';

  @override
  String beaconRecordedLocally(String grid) {
    return '位置ビーコンを端末に記録しました · グリッド $grid';
  }

  @override
  String beaconQueuedForRadio(String grid) {
    return '位置ビーコンは無線送信待ちです · グリッド $grid';
  }

  @override
  String get beaconWaitingFix => '測位を待機中';

  @override
  String get beaconNeedConfirm => '送信の確認待ち';

  @override
  String get reportStartNow => '送信を開始';

  @override
  String get beaconSoon => 'まもなく';

  @override
  String beaconNextIn(String s) {
    return '次回送信まで $s';
  }

  @override
  String get beaconImminent => 'まもなく送信…';

  @override
  String get notifConnected => '接続済み';

  @override
  String get notifConnecting => '接続中';

  @override
  String get notifDisconnected => '未接続';

  @override
  String notifIcomLanConnected(String name) {
    return '$name 接続済み';
  }

  @override
  String notifIcomLanDisconnected(String name) {
    return '$name 未接続';
  }

  @override
  String notifOnline(String n) {
    return '$n オンライン';
  }

  @override
  String notifRx(String n) {
    return '受信 $n';
  }

  @override
  String notifBeacon(String v) {
    return 'ビーコン $v';
  }

  @override
  String get selectAll => 'すべて選択';

  @override
  String get deselectAll => 'すべて解除';

  @override
  String selectedCount(int n) {
    return '$n 件選択中';
  }

  @override
  String deleteSelected(int n) {
    return '削除 ($n)';
  }

  @override
  String deleteSelectedConfirm(int n) {
    return '選択した $n 件のチャットを削除しますか？この操作は取り消せません。';
  }

  @override
  String get chatManageHint => 'チャットをタップして選択（長押しでも選択可）';

  @override
  String conversationsDeleted(int n) {
    return '$n 件のチャットを削除しました';
  }

  @override
  String get stationActions => '局の操作';

  @override
  String get deleteStation => '局を削除';

  @override
  String deleteStationConfirm(String name) {
    return '局 $name を削除しますか？リストから削除されます。再度そのパケットを受信すると再表示されます。';
  }

  @override
  String get unfavorite => 'お気に入りを解除';

  @override
  String get copyCallsign => 'コールサインをコピー';

  @override
  String get callsignCopied => 'コールサインをコピーしました';

  @override
  String get stationDeleted => '局を削除しました';

  @override
  String get exportAdif => 'ADIF をエクスポート';

  @override
  String get exportAdifDesc =>
      '会話を ADIF ログファイルとしてエクスポートします。Log4OM や N3FJP などのログソフトに読み込めます';

  @override
  String get export => 'エクスポート';

  @override
  String get adifHint => '各レコードにはコールサインと最初のメッセージ時刻（UTC）のみを含みます。モードとバンドは含みません';

  @override
  String get adifNoSelection => 'エクスポートする会話を選択してください';

  @override
  String adifExported(int n) {
    return '$n 件のレコードをエクスポートしました';
  }

  @override
  String get adifExportDone => 'エクスポート完了';

  @override
  String get adifExportFailed => 'エクスポートに失敗しました。ストレージの権限や空き容量を確認してください';

  @override
  String adifSavedTo(String path) {
    return '保存先：$path';
  }

  @override
  String get adifCopyPath => 'パスをコピー';

  @override
  String get adifPathCopied => 'パスをコピーしました';

  @override
  String get chatShortLabel => '個別';

  @override
  String get adifLogFile => '会話をログファイルに保存';

  @override
  String get adifOptions => 'エクスポート設定';

  @override
  String get adifMode => 'モード（MODE）';

  @override
  String get adifNotWritten => '書き込まない';

  @override
  String get adifModePkt => 'PKT（パケット、推奨）';

  @override
  String get adifModeFm => 'FM（音声）';

  @override
  String get adifModeData => 'DATA（データ）';

  @override
  String get adifSubModeAprs => 'SUBMODE=APRS を追加';

  @override
  String get adifBand => 'バンド（BAND）';

  @override
  String get adifStripSsid => '基本コールサインのみ（-SSID を除去）';

  @override
  String get adifPreview => 'プレビュー（書き出されるレコード）';

  @override
  String get adifModeRequiredHint => '多くのログソフト（QRZ 含む）は MODE が必須で、無いと拒否されます';

  @override
  String get adifFreq => '周波数（FREQ）';

  @override
  String get adifFreqHint => '単位 MHz、空欄なら書き込みません';

  @override
  String get adifFreqInvalid => 'MHz の数値を入力してください（例 144.640）';

  @override
  String get sysTitle => 'システム状態';

  @override
  String get sysLinkOff => '未使用';

  @override
  String sysRx(String n) {
    return '受信 $n';
  }

  @override
  String sysTx(String n) {
    return '送信 $n';
  }

  @override
  String sysBeacon(String t) {
    return 'ビーコン $t';
  }

  @override
  String sysStations(String n) {
    return '局数 $n';
  }

  @override
  String get sysFixOk => '測位済み';

  @override
  String get sysLinkAudio => 'オーディオ';

  @override
  String get sysEmpty => 'APRSlocus を開いて接続すると、ここに運用状況が表示されます';

  @override
  String get backupTitle => 'バックアップと復元';

  @override
  String get backupSubtitle => '設定とデータの書き出し・読み込み';

  @override
  String get backupEntryDesc => '設定とデータを JSON にまとめる';

  @override
  String get backupDesc =>
      'バックアップは JSON ファイルで、機種変更や再インストール後に復元できます。読み込みはグループ単位で上書きされ、元に戻せません。';

  @override
  String get backupExport => 'バックアップを書き出す';

  @override
  String get backupExportDesc => '含める内容を選び、ファイル保存またはクリップボードへコピー';

  @override
  String get backupExportToFile => 'ファイルに保存';

  @override
  String get backupCopyJson => 'クリップボードにコピー';

  @override
  String get backupExportDone => 'バックアップを書き出しました';

  @override
  String get backupExportFailed => '書き出しに失敗しました。ストレージの権限や空き容量を確認してください';

  @override
  String get backupCopyDone => 'バックアップをクリップボードにコピーしました';

  @override
  String backupSavedTo(String path) {
    return '保存先：$path';
  }

  @override
  String get backupCatSettings => '設定';

  @override
  String get backupCatSettingsDesc => '局、ビーコン、地図、フィルター、接続先、サーバー、走行履歴';

  @override
  String get backupCatStations => '局とコンタクト';

  @override
  String get backupCatStationsDesc => 'お気に入り・手動追加した局とメモ';

  @override
  String get backupCatMessages => 'メッセージ履歴';

  @override
  String get backupCatMessagesDesc => '個別メッセージと既読位置';

  @override
  String get backupCatChats => 'グループチャット';

  @override
  String get backupCatChatsDesc => 'グループ、メンバー、既読状態';

  @override
  String get backupCatTranslate => '翻訳設定';

  @override
  String get backupCatTranslateDesc => '翻訳サービス、API キー、言語設定';

  @override
  String get backupCatHonors => '実績と栄誉';

  @override
  String get backupCatHonorsDesc => '解除記録、カウント、既定バッジ';

  @override
  String backupItems(int n) {
    return '$n 件';
  }

  @override
  String get backupSelectAll => 'すべて選択';

  @override
  String get backupNoSelection => 'グループを 1 つ以上選んでください';

  @override
  String get backupImport => 'バックアップを読み込む';

  @override
  String get backupImportDesc => '以前書き出した JSON バックアップを選択';

  @override
  String get backupPickFile => 'バックアップを選択';

  @override
  String get backupPaste => 'クリップボードから貼り付け';

  @override
  String get backupPasteEmpty => 'クリップボードにテキストがありません';

  @override
  String get backupPreview => 'バックアップの内容';

  @override
  String backupFromVersion(String v) {
    return '書き出し元 $v';
  }

  @override
  String backupExportedAt(String t) {
    return '書き出し日時 $t';
  }

  @override
  String get backupImportSelected => '選択した項目を読み込む';

  @override
  String get backupImportConfirmTitle => '読み込みますか？';

  @override
  String get backupImportConfirm =>
      '選択したグループは上書きされ、元に戻せません。先に現在のデータを書き出すことをおすすめします。';

  @override
  String backupImported(int n) {
    return '$n 件を読み込みました';
  }

  @override
  String backupSkipped(int n) {
    return '不明な $n 件をスキップしました';
  }

  @override
  String get backupImportNothing => '選択したグループのデータがバックアップにありません';

  @override
  String get backupRestartTitle => '読み込み完了';

  @override
  String get backupRestartHint =>
      'データは保存されました。完全に反映するにはアプリを再起動してください（実績・翻訳・サーバー接続など）。';

  @override
  String get backupRestartNow => 'アプリを終了';

  @override
  String get backupLater => 'あとで';

  @override
  String get backupSecurityTip =>
      'バックアップにはコールサイン、サーバーのパスコード、API キーが含まれます。大切に保管してください。';

  @override
  String get backupWebHint => 'Web 版では「クリップボードにコピー / 貼り付け」を使ってください。';

  @override
  String get backupErrNotJson => 'ファイルが有効な JSON ではありません';

  @override
  String get backupErrNotBackup => 'APRSlocus のバックアップではありません';

  @override
  String get backupErrSchemaNewer =>
      '新しいバージョンの APRSlocus のバックアップです。アプリを更新してください';

  @override
  String get backupErrEmpty => '読み込める内容がありません';

  @override
  String get backupErrTooLarge => 'バックアップが 32 MB を超えているため読み込めません';

  @override
  String get backupErrRead => 'バックアップを読み込めませんでした';

  @override
  String get backupErrUnsupported => 'この環境ではファイル選択が使えません。クリップボードから貼り付けてください';

  @override
  String get themeTitle => 'テーマ';

  @override
  String get themeEntryDesc => '色・アイコン・文字をカスタマイズ';

  @override
  String get themeSubtitle => '配色・アイコン・よく使う文言を自分好みに';

  @override
  String get themePresets => 'プリセットと自分のテーマ';

  @override
  String get themePresetTag => 'プリセット';

  @override
  String get themeActive => '使用中';

  @override
  String get themePresetDefault => '既定';

  @override
  String get themePresetOcean => 'オーシャン';

  @override
  String get themePresetForest => 'フォレスト';

  @override
  String get themePresetMidnight => 'ミッドナイト';

  @override
  String get themePresetSunset => 'サンセット';

  @override
  String get themePresetContrast => 'ハイコントラスト';

  @override
  String get themeBuiltinHint => 'プリセットは編集できません。自分のテーマに複製してください';

  @override
  String get themeColors => '色';

  @override
  String get themeColorsDesc => '項目ごとに上書き（未変更は既定のまま）';

  @override
  String get themeRadius => 'カードの角丸';

  @override
  String get themeRadiusDesc => 'カードと入力欄に適用（小さなバッジは対象外）';

  @override
  String get themeIcons => 'アイコン';

  @override
  String get themeIconsDesc => 'タブバーと設定入口のアイコンを変更';

  @override
  String get themeTexts => '文字';

  @override
  String get themeTextsDesc => 'よく使う文言を上書き（ボタンとエラー表示は対象外。操作不能になるのを防ぐため）';

  @override
  String get themeNew => '新しいテーマ';

  @override
  String get themeDuplicate => '自分のテーマに複製';

  @override
  String get themeRename => '名前を変更';

  @override
  String get themeDelete => 'テーマを削除';

  @override
  String themeDeleteConfirm(String name) {
    return 'テーマ「$name」を削除しますか？元に戻せません。';
  }

  @override
  String get themeReset => '既定に戻す';

  @override
  String get themeResetAll => 'このテーマをリセット';

  @override
  String get themeSaved => 'テーマを保存しました';

  @override
  String get themeNameHint => 'テーマ名';

  @override
  String get themePickColor => '色を選ぶ';

  @override
  String get themePickIcon => 'アイコンを選ぶ';

  @override
  String get themePickIconSearch => 'アイコン名で検索';

  @override
  String get themeEditText => '文字を編集';

  @override
  String get themeTextHint => '空欄で既定に戻す';

  @override
  String get themeIconImport => '画像から読み込む';

  @override
  String get themeIconImportHint => 'PNG/JPG/WebP/GIF/BMP/SVG、2MB まで';

  @override
  String themeIconImportDone(String name) {
    return 'アイコンを読み込みました：$name';
  }

  @override
  String get themeIconWebHint => 'Web 版では画像を読み込めません。内蔵アイコンを使ってください';

  @override
  String get themeIconErrFormat => '未対応の画像形式です（PNG/JPG/WebP/GIF/BMP/SVG）';

  @override
  String get themeIconErrTooLarge => '画像が 2MB を超えています。圧縮してください';

  @override
  String get themeIconErrFailed => 'アイコンの読み込みに失敗しました';

  @override
  String get themeIconErrUnsupported => 'この環境では画像の読み込みに対応していません';

  @override
  String get themeIo => '読み込みと書き出し';

  @override
  String get themeIoDesc => 'テーマは JSON テキスト。共有も手編集もできます';

  @override
  String get themeExport => 'このテーマを書き出す';

  @override
  String get themeExportAll => 'すべてのテーマを書き出す';

  @override
  String get themeImport => 'テーマを読み込む';

  @override
  String get themeImportPaste => 'クリップボードから読み込む';

  @override
  String themeImportDone(int n) {
    return '$n 件のテーマを読み込みました';
  }

  @override
  String get themeErrNotJson => 'ファイルが有効な JSON ではありません';

  @override
  String get themeErrNotTheme => 'APRSlocus のテーマファイルではありません';

  @override
  String get themeErrSchemaNewer => '新しいバージョンの APRSlocus のテーマです。アプリを更新してください';

  @override
  String get themeErrEmpty => '読み込めるテーマがありません';

  @override
  String get themeFixedPrimary => '現在のテーマがメインカラーを固定しています。「テーマ」ページで変更してください';

  @override
  String get themeTokenPrimary => 'メインカラー';

  @override
  String get themeTokenSurface => 'カード表面';

  @override
  String get themeTokenBackground => 'ページ背景';

  @override
  String get themeTokenBackgroundSoft => '副次的な背景';

  @override
  String get themeTokenTextPrimary => '本文';

  @override
  String get themeTokenTextSecondary => '副次的な文字';

  @override
  String get themeTokenTextMuted => '補助文字';

  @override
  String get themeTokenDivider => '区切り線';

  @override
  String get themeTokenSuccess => '成功・オンライン';

  @override
  String get themeTokenWarning => '警告';

  @override
  String get themeTokenDanger => '危険・オフライン';

  @override
  String get themeTokenInfo => '情報・強調';

  @override
  String get themeBg => '背景画像';

  @override
  String get themeBgDesc => '画像をアプリ全体の背景に。カードは自動的に半透明になります';

  @override
  String get themeBgPick => '画像を選ぶ';

  @override
  String get themeBgReplace => '画像を変更';

  @override
  String get themeBgRemove => '背景を削除';

  @override
  String get themeBgOpacity => '不透明度';

  @override
  String get themeBgOpacityDesc => 'マスクの濃さも兼ねます。上げるほど画像が見え、文字が読みにくくなります';

  @override
  String get themeBgBlur => 'ぼかし';

  @override
  String get themeBgBlurDesc => 'ぼかすと写真の細部が消え、上の文字が読みやすくなります';

  @override
  String get themeBgFit => '表示方法';

  @override
  String get themeBgFitCover => '全面';

  @override
  String get themeBgFitContain => '全体表示';

  @override
  String get themeBgFitStretch => '引き伸ばし';

  @override
  String get themeBgFitTile => 'タイル';

  @override
  String get themeBgNone => '未設定';

  @override
  String get themeBgErrTooLarge => '背景画像が 8MB を超えています。圧縮してください（アイコンは 2MB まで）';

  @override
  String get themeBgLocalOnly =>
      '背景画像はこの端末にのみ保存されます。テーマファイルには参照だけが記録され、画像自体は含まれないため、共有した相手には背景なしのテーマが表示されます。';

  @override
  String get themeBgDisabledHint => 'このテーマに背景画像はありません。背景は単色です';

  @override
  String get themeExportWithImages => '書き出しに画像を含める';

  @override
  String themeExportWithImagesHint(String size) {
    return '書き出しファイルに画像本体（約 $size）が含まれ、受け取った側でも同じ背景とアイコンが表示されます。その代わり手編集には向かなくなります。';
  }

  @override
  String get themeExportNoImages => 'このテーマは画像を参照していません。書き出しには色と文字だけが含まれます';

  @override
  String get themeExportClipboardTooBig =>
      '画像が大きいためクリップボードでは渡せません。「すべてのテーマを書き出す」でファイルに保存してください';

  @override
  String themeImportImagesSkipped(int n) {
    return '$n 件の画像を読み込めませんでした（大きすぎるか未対応形式）';
  }

  @override
  String get backupThemeImagesHint =>
      'バックアップにテーマが参照する画像本体を含めます。含めない場合、復元後にテーマは内蔵アイコンに戻ります。';

  @override
  String get backupThemeImagesOff =>
      '画像を含めません。バックアップは小さくなりますが、復元したテーマでは背景とカスタムアイコンが欠けます';

  @override
  String get themeSurface => 'カード表面';

  @override
  String get themeSurfaceDesc => '背景画像があるときのカードの透過度';

  @override
  String get themeSurfaceAlpha => '不透明度（低いほど透ける）';

  @override
  String get themeSurfaceAlphaDesc =>
      '0.85 前後なら下地を透かしつつ読めます。0.6 未満は文字がにじみやすくなります';

  @override
  String get themeSurfaceNoBg => '背景画像がないため、今は効果が見えません';

  @override
  String get themeLayout => '余白とフォント';

  @override
  String get themeLayoutDesc => 'カードと入力欄の余白のみ。細かな間隔は変わりません';

  @override
  String get themeDensity => '余白';

  @override
  String get themeDensityCompact => '詰める';

  @override
  String get themeDensityNormal => '標準';

  @override
  String get themeDensityComfortable => 'ゆったり';

  @override
  String get themeDensityHint => 'カードの余白を変えます。変わらない箇所は個別に固定されています';

  @override
  String get themeFont => 'フォント';

  @override
  String get themeFontDefault => 'システム既定';

  @override
  String get themeFontSystem => 'システム UI フォント';

  @override
  String get themeFontMono => '等幅';

  @override
  String get themeFontHint =>
      'システムにインストール済みのフォントのみ使用します。無い場合は自動的に代替され、豆腐にはなりません';

  @override
  String get themeTabs => 'アクセントカラー';

  @override
  String get themeTabsDesc => '入口カードのグラデーションと、タブごとのアクセントカラー';

  @override
  String get themeUniformAccent => '入口カードの配色を統一';

  @override
  String get themeAccentFrom => 'グラデ開始';

  @override
  String get themeAccentTo => 'グラデ終了';

  @override
  String get themeOverridden => 'カスタム';

  @override
  String get themeFollowsPrimary => 'メインカラーに追従';

  @override
  String get themeBgAlign => '位置';

  @override
  String get themeAlignCenter => '中央';

  @override
  String get themeAlignTop => '上';

  @override
  String get themeAlignBottom => '下';

  @override
  String get themeAlignLeft => '左';

  @override
  String get themeAlignRight => '右';

  @override
  String get themeAlignTopLeft => '左上';

  @override
  String get themeAlignTopRight => '右上';

  @override
  String get themeAlignBottomLeft => '左下';

  @override
  String get themeAlignBottomRight => '右下';

  @override
  String get themeBgScale => '拡大縮小';

  @override
  String get themeBgScaleDesc => '1.0 = 元のサイズ。拡大すると一部だけを見せられます';

  @override
  String get themeAuthor => '作者';

  @override
  String get themeDescription => '説明';

  @override
  String get themeSkinInfo => 'スキン情報';

  @override
  String get themeSkinInfoDesc => '共有すると、この 2 項も一緒に渡ります';

  @override
  String get themeAuthorHint => 'コールサインかニックネーム';

  @override
  String get themeDescHint => 'このスキンの一言説明';

  @override
  String get themePreviewSwatches => 'プレビュー色';

  @override
  String get themePresetGraphite => 'グラファイト';

  @override
  String get themePresetSakura => '桜';

  @override
  String get themePresetTerminal => 'ターミナル';

  @override
  String get themePresetAmber => 'アンバー';

  @override
  String get sysRecentLabel => '直近受信';

  @override
  String get audioWavImportAction => 'WAV ファイルを選択';

  @override
  String get audioWavExportToDownloads => 'ダウンロードへ書き出し';

  @override
  String audioWavSavedTo(String path) {
    return '保存先: $path';
  }

  @override
  String get audioWavCopyPath => 'パスをコピー';

  @override
  String get audioWavPathCopied => 'パスをコピーしました';

  @override
  String get audioWavCanceled => 'キャンセルしました';

  @override
  String get audioWavVerifyFailed => '書き出し前の自己検査に失敗：生成した音声を復調できません';

  @override
  String get audioWavMobileHint =>
      'Android では任意のパスに書けません：ダウンロード/APRSlocusAudio に保存されます（PC にコピーして Direwolf や無線機へ）';

  @override
  String get audioWavPickHint => 'デスクトップでは下に WAV パスを入力してください';

  @override
  String get audioTxLevel => '送信レベル';

  @override
  String get audioTxLevelTip =>
      '送信前にメディア音量を最大にし、マイク入力を一時停止します。ピークが低すぎてもクリップしても相手は復調できません';

  @override
  String audioTxPeak(int p, String sec, int flags) {
    return 'ピーク $p% · ${sec}s · プリアンブル $flags フラグ';
  }

  @override
  String get audioTxLevelClip => 'クリップしています：出力振幅を 0.8 未満に下げてください（高調波が出ます）';

  @override
  String get audioTxLevelLow => 'レベルが低い：相手が復調できない可能性があります。振幅と音量を上げてください';

  @override
  String get audioWiringHint =>
      '無線機へはオーディオケーブルで（イヤホン出力 → データ/マイク端子）。スマホのスピーカーは 2200Hz が大きく減衰し、音響結合ではまず復調できません。相手が Direwolf なら、まず書き出した WAV で確認を：それで復調できれば問題は音声経路であってプロトコルではありません';

  @override
  String packetLimitRf(int bytes, int max) {
    return 'パケット $bytes バイト · 無線フレーム上限 $max バイト';
  }

  @override
  String packetLimitIs(int bytes) {
    return 'パケット $bytes バイト · APRS-IS 1 行上限 512 バイト';
  }

  @override
  String get packetTcpipWarning => 'TCPIP* を含みます：無線では自動的に除去されます（APRS-IS のパス）';

  @override
  String packetSent(String line) {
    return 'リンクへ送信しました：$line';
  }

  @override
  String packetSendFailed(String err) {
    return '送信していません：$err';
  }

  @override
  String get tncSerialBaud => 'シリアル通信速度 (bd)';

  @override
  String get tncSerialBaudTip =>
      'USB シリアルケーブルと無線機のデータ端子は同じ速度にする必要があり、違うと 1 バイトも通りません。よく使う値：9600 / 19200 / 38400 / 57600 / 115200。Bluetooth SPP には速度の概念がなく、Bluetooth 機器ではこの設定は無効です。';

  @override
  String get tncSerialBaudHint =>
      '変更した速度は再接続後に有効になります（「パラメータ送信」で1 回自動的に再接続します）';

  @override
  String get tncSerialBaudBluetooth =>
      '現在バインドされているのは Bluetooth 機器です。Bluetooth SPP には速度の概念がないため、この設定は無効です';

  @override
  String get uiMaterial => '画面マテリアル';

  @override
  String get uiMaterialDesc => 'カード・バー・ダイアログを半透明にし、その背後を実際にぼかします';

  @override
  String get uiMaterialOff => 'オフ（不透明）';

  @override
  String get uiMaterialOffDesc => '表面は不透明で、従来どおりです';

  @override
  String get uiMaterialGlass => 'すりガラス';

  @override
  String get uiMaterialGlassDesc => 'より透明でぼかしが強め。Windows 11 のアクリルに近い見た目です';

  @override
  String get uiMaterialMica => 'マイカ';

  @override
  String get uiMaterialMicaDesc =>
      'より不透明でぼかしは控えめ、アクセント色がうっすら乗ります。Windows 11 のマイカに近い見た目です';

  @override
  String get uiMaterialHint =>
      'マテリアルはアプリ内の表面（カード・バー・ダイアログ・地図の重なり）だけにかかります。ウィンドウ自体の透明化ではありません。ぼかしは GPU を使うため、古い端末ではオフより動作が重くなることがあります。';

  @override
  String get uiMaterialBgHint =>
      'このテーマは背景画像を使っているため、マテリアルは独自の背景を描かず、バーと重なりだけをぼかします。';

  @override
  String get uiMaterialPreview => 'プレビュー';

  @override
  String get uiLayout => '画面レイアウト';

  @override
  String get uiLayoutDesc => '2.0 では地図を画面全体の土台にし、他のページは下部のドラッグできるカードに収めます';

  @override
  String get uiLayoutClassic => 'クラシック（1.0）';

  @override
  String get uiLayoutClassicDesc => '広い画面は左サイドバー、狭い画面は下部ナビ。従来どおりです';

  @override
  String get uiLayoutSheet => '地図ベース（2.0）';

  @override
  String get uiLayoutSheetDesc =>
      '地図は常に全画面。台站 / メッセージ / パケット / 設定は下部のドラッグできるカードに入り、上スワイプかハンドルのタップで開きます';

  @override
  String get uiLayoutHint =>
      'すぐに反映されます。両レイアウトの設定は別々に保持されます。カードを畳むと地図上のボタンが自動で上に移動します';

  @override
  String get linkNotConnected => '未接続';

  @override
  String get linkTapForSettings => 'タップしてサーバー設定を開く';

  @override
  String get uiMaterialGlassFull => 'フルすりガラス';

  @override
  String get uiMaterialGlassFullDesc =>
      '最も透明で最もぼかしが強く、**小さな部品も一緒にぼかします**（地図のツールボタン・凡例・ヒント）。見た目は最も重く、GPU 負荷も最大です';

  @override
  String get posAccuracy => '位置精度';

  @override
  String get locationStill => '静止';

  @override
  String get dataSourceAudioShort => '音声';

  @override
  String get historyTracks => '走行履歴';

  @override
  String get historyTracksDesc => '自分の速度と距離を日別に記録し、端末に保存します';

  @override
  String get historyEmpty => '走行履歴はまだありません。測位を開始して移動すると自動で記録されます。';

  @override
  String get historyTotalDistance => '総距離';

  @override
  String get historyMaxSpeed => '最高速度';

  @override
  String get historyMovingTime => '移動時間';

  @override
  String get historyPoints => '軌跡点';

  @override
  String get historyClearDay => 'この日の記録を削除';

  @override
  String get historyCleared => '記録を削除しました';

  @override
  String get historyClearAll => '走行履歴をすべて消去';

  @override
  String get historyClearAllConfirm => '走行履歴をすべて消去しますか？この操作は取り消せません。';

  @override
  String get historyClearedAll => '走行履歴をすべて消去しました';

  @override
  String get sensorAssist => 'センサー支援測位';

  @override
  String get sensorAssistDesc =>
      '加速度センサーで実際に移動しているかを判定し、コンパスで低速時の方位を補正して軌跡をより正確に記録します（Android のみ）。';

  @override
  String get historyTapDay => '日をタップすると地図とリプレイを表示します';

  @override
  String get historyPlay => '再生';

  @override
  String get historyPause => '一時停止';

  @override
  String get historyReplay => 'もう一度再生';

  @override
  String get historyFollow => '追従';

  @override
  String get locationCoarse => 'ネットワーク測位（粗）';

  @override
  String get locModeNetHint =>
      '基地局・Wi-Fi 測位は数百メートルずれることがあります。地図上の「自分」が飛び回らないよう、GPS が 5 分途切れたときだけ補助に使い、軌跡と履歴には記録せず、自動送信も行いません。';

  @override
  String get tierMinDist => '移動距離 (m)';

  @override
  String get tierMinDistHint => '前回の報告からこの距離を移動したら追加で報告します。0 = オフ（間隔のみ）';

  @override
  String orMoveM(String dist) {
    return 'または $dist m';
  }

  @override
  String get tierMinTurn => '方位変化 (度)';

  @override
  String get tierMinTurnHint =>
      'この角度を曲がったら追加で報告します（10〜180）。0 = オフ。走行中のみ有効（停車中は方位がノイズ）';

  @override
  String orTurnDeg(String deg) {
    return 'または $deg°';
  }

  @override
  String get inputTapHint => 'タップして入力';

  @override
  String get callCommentEmpty => '未設定 · タップして入力';

  @override
  String get noticeTitle => 'お知らせ';

  @override
  String get noticeEmpty => 'お知らせはありません';

  @override
  String get noticeLoading => '取得中…';

  @override
  String get noticeReadMore => '全文を読む';

  @override
  String noticeCached(String ago) {
    return 'キャッシュ · $ago';
  }

  @override
  String noticeOfflineCache(String time) {
    return 'オフラインのコピー · $time（オンラインになると自動更新）';
  }

  @override
  String get timeJustNow => 'たった今';

  @override
  String get refresh => '更新';

  @override
  String get noticeEntryDesc => '公式サイトの最新お知らせを見る';

  @override
  String get ossLicenseSection => 'オープンソースとライセンス';

  @override
  String get creditsSection => 'クレジット';

  @override
  String get guideTitle => '機能ガイド';

  @override
  String get guideGotIt => '了解しました';

  @override
  String get guideShowAgain => 'このページのガイドを再表示';

  @override
  String get guideHomeTitle => 'ホーム · 地図と局';

  @override
  String get guideHomeBody => '局をタップすると軌跡と詳細が見られます。下部のボタンで自分の位置を送信します（先に接続）。';

  @override
  String get guideImmersiveTitle => 'イマーシブマップ';

  @override
  String get guideImmersiveBody =>
      '全画面の地図です。ピンチで拡大縮小、ドラッグで移動、左下で「自分を追従」を切り替え、左上で戻ります。';

  @override
  String get guideMessagesTitle => 'メッセージ';

  @override
  String get guideMessagesBody =>
      'コールサインを入力すると会話を開始できます。右上のメニューでグループ作成・一斉送信ができます。返信が来ないときは接続状態を確認してください。';

  @override
  String get guideDeviceTitle => 'デバイスとデータソース';

  @override
  String get guideDeviceBody =>
      'データの取得元（APRS-IS / TNC / サウンドカード）と送信に使う回線を選びます。Bluetooth TNC は先にデバイスの子ページでペアリングしてください。';

  @override
  String get guideSettingsTitle => '設定';

  @override
  String get guideSettingsBody =>
      '8 つのカテゴリ：無線機、ビーコン、接続、表示、デバイス、データ、詳細、更新。変更はすぐ反映されます。';

  @override
  String get guideOfflineMapTitle => 'オフラインマップ';

  @override
  String get guideOfflineMapBody =>
      '範囲を選んでタイルを保存すると、通信がなくても地図が見られます。中断しても後から再開できます。';

  @override
  String get guideLogTitle => 'システムログ';

  @override
  String get guideLogBody =>
      '送受信パケットと回線のイベントが記録されます。不具合の切り分けはまずここから。右上で全文をコピーできます。';

  @override
  String get guideBackupTitle => 'バックアップと復元';

  @override
  String get guideBackupBody =>
      '設定ファイルを書き出せば、機種変更後にワンタップで復元できます。タイルと翻訳キャッシュは含まれません。';

  @override
  String get guideExportAdifTitle => 'ADIF 書き出し';

  @override
  String get guideExportAdifBody =>
      '受信した局の位置を ADIF ファイルに書き出し、ログソフトへ取り込めます。期間とモードを指定できます。';

  @override
  String get guidePacketsTitle => 'パケット';

  @override
  String get guidePacketsBody => '生の送受信フレーム一覧です。解析結果の確認に便利です。行をタップすると全文が見られます。';

  @override
  String get guideResetRow => 'すべての機能ガイドを再表示';

  @override
  String get guideResetTitle => 'すべての機能ガイドを再表示しますか？';

  @override
  String get guideResetConfirm => '「既読」の記録を消去すると、各ページ上部の小さなヒントがもう一度表示されます。';

  @override
  String get guideResetButton => '再表示';

  @override
  String get guideResetDone => '機能ガイドをリセットしました';

  @override
  String get guideStationsTitle => '局リスト';

  @override
  String get guideStationsBody =>
      '受信した局の一覧です。検索・並べ替え・距離での絞り込みができ、地図と同じフィルタを共有します。';

  @override
  String get guideTrackHistoryTitle => '軌跡の再生';

  @override
  String get guideTrackHistoryBody =>
      '日付ごとに局の走行ルートを再生できます。タイムラインをドラッグすると各区間を確認できます。';

  @override
  String get guideThemeTitle => 'テーマと外観';

  @override
  String get guideThemeBody =>
      '配色・背景画像・マテリアル・表示倍率を変更できます。すぐ反映されるので見比べながら調整できます。';

  @override
  String get guideTranslateTitle => '翻訳';

  @override
  String get guideTranslateBody =>
      'チャット自動翻訳の対象言語と API を設定します。API 未設定のときは翻訳されません（設定方法をこのページで案内します）。';

  @override
  String get guideAudioTitle => 'サウンドカード TNC';

  @override
  String get guideAudioBody =>
      'オーディオ入出力で AFSK フレームを送受信します。デバイスを選び音量とゲインを調整し、「テストトーン」で確認してから接続してください。';

  @override
  String get guideTncDeviceTitle => 'Bluetooth TNC';

  @override
  String get guideTncDeviceBody =>
      'Bluetooth TNC を検索してペアリングし、「回線」ページでデータソースとして選びます。';

  @override
  String get guidePkwdwplTitle => 'ウェイポイント インターフェース';

  @override
  String get guidePkwdwplBody =>
      'シリアルポート経由で無線機が出力する航点文（\$PKWDWPL / \$GPWPL）を読み取ります。ポートとボーレートを選ぶと、地図に相手局が表示されます。';

  @override
  String get guideMoreInSettings => 'あとから「設定 → すべての機能ガイドを再表示」で見られます';

  @override
  String get beaconCoarseFix => 'ネットワーク測位中 · 自動送信を停止';

  @override
  String get beaconCoarseHint =>
      '現在の測位はネットワーク由来です（粗く、数百メートルずれることも）。自動送信は停止し、GPS が戻れば再開します。手動送信は可能です。';

  @override
  String get locationGarmin => 'Garmin LiveTrack';

  @override
  String get hrCardTitle => '心拍数';

  @override
  String get hrCardSubtitle => 'Bluetooth 心拍センサー（標準 HR サービス）。ビーコンに同梱できます';

  @override
  String get hrIncludeInBeacon => 'ビーコンに心拍数を付ける';

  @override
  String get hrIncludeHint =>
      '位置コメントに HR=nn を付けます（APRS の慣例。サードパーティ地図ではコメント表示）。読み取りが無いときは HR=0 を送りません（受信側が「心拍 0」と誤解するため）。';

  @override
  String hrConnected(Object name) {
    return '$name に接続';
  }

  @override
  String get hrWaitReading => '読み取り待ち（ベルトを密着させてください）';

  @override
  String get hrSearch => '心拍デバイスを検索';

  @override
  String get hrScanning => '検索中…';

  @override
  String get hrStopScan => '検索を停止';

  @override
  String get hrNoDevice => '心拍デバイスが見つかりません。ベルトが送信中か確認し、スマホの近くに置いてください。';

  @override
  String get hrConnect => '接続';

  @override
  String get hrDisconnect => '切断';

  @override
  String get hrForget => 'デバイスを削除';

  @override
  String get hrNotSupported =>
      'この環境では Bluetooth 心拍を利用できません（Android / iOS 版で利用可能）';

  @override
  String get hrConflictWithTnc =>
      'そのデバイスは TNC / ウェイポイント の Bluetooth リンクが使用中です（兼用は不可）';

  @override
  String get hrStrapHint =>
      '標準 HR サービス（0x180D）を送信する胸／腕ベルトならどれでも（Polar H10、Garmin HRM など）。TNC はクラシック Bluetooth、心拍は BLE なので互いに干渉しません。';

  @override
  String get garminCardTitle => 'Garmin LiveTrack';

  @override
  String get garminCardSubtitle => 'Garmin ウォッチの活動位置を取り込み、ビーコンで送信';

  @override
  String get garminUrlLabel => '共有リンク';

  @override
  String get garminPaste => 'クリップボードから貼り付け';

  @override
  String get garminStart => '追跡を開始';

  @override
  String get garminStop => '追跡を停止';

  @override
  String get garminRunning => '追跡中';

  @override
  String garminStats(Object n, Object t) {
    return '$n 点を転送 · 最終更新 $t';
  }

  @override
  String get garminBadUrl =>
      'リンク形式が正しくありません（/session/…/token/… を含む URL を貼り付けてください）';

  @override
  String get garminNoPoints => 'まだ点を取得できません（開始直後か、リンク期限切れの可能性）。';

  @override
  String garminError(Object error) {
    return '取得に失敗：$error';
  }

  @override
  String get garminHowTo =>
      'リンクの取得方法：Garmin Connect アプリで活動を開く → 共有 → 「APRSlocus」を選択（システム共有先に登録済み）。リンクがここに入り追跡が始まります。';

  @override
  String get garminSharedToast => 'Garmin 共有リンクを受け取りました';

  @override
  String get garminOpen => '設定を開く';

  @override
  String get garminWebUnsupported =>
      'Web 版では利用できません（ブラウザの CORS 制限）。Android / Windows 版をご利用ください';

  @override
  String get hrForTncNote => '心拍は BLE、TNC はクラシック Bluetooth なので同時接続できます';

  @override
  String get garminUrlHint => 'livetrack.garmin.com/session/…/token/…';

  @override
  String get beaconGarminSource => 'Garmin LiveTrack から送信';

  @override
  String beaconGarminNext(String s, String hr) {
    return 'Garmin · $s · ❤$hr';
  }

  @override
  String get posSourceLabel => '位置ソース';

  @override
  String get hrSourceLabel => '心拍ソース';

  @override
  String get ownSourcePhoneGps => 'スマホ GPS';

  @override
  String positionBeaconDetail(String grid, String detail) {
    return '位置ビーコン · グリッド $grid · $detail';
  }

  @override
  String beaconAttachedHr(String hr) {
    return '心拍 $hr';
  }

  @override
  String get beaconAttachedNone => '心拍なし';

  @override
  String get posSourceIdle => '未追跡（位置情報オフ）';

  @override
  String get ownSourceGarminLive => '追跡中（スマホ GPS は待機）';

  @override
  String get ownSourceGarminStale => 'リンクは有効だが新しい点がありません';

  @override
  String get ownSourceHrIdle => '未接続（タップして接続）';

  @override
  String hrLineHr(String hr) {
    return '心拍 $hr';
  }

  @override
  String get garminShareNoLink => '共有された内容に Garmin LiveTrack のリンクが見つかりません';

  @override
  String get hrFromGarmin => '心拍は Garmin LiveTrack（ウォッチ）から';

  @override
  String get sourceMovedHint => '無線リンク（TNC・WLAN 無線機・オーディオ）は「設定 → デバイス」で有効にします';

  @override
  String get posSourcePrecedence =>
      '同時に使える場合の優先順位：シミュレート/手動 › 外付け GPS モジュール › Garmin（ウォッチにリアルタイムのデータがある間）› スマホ GPS';

  @override
  String posSourceUsing(String src) {
    return '現在使用中：$src';
  }

  @override
  String get posSrcSim => 'シミュレート/手動';

  @override
  String get posSrcGarmin => 'Garmin LiveTrack';

  @override
  String get posSrcPhone => 'スマホ GPS';

  @override
  String get posSrcNone => '未測位';

  @override
  String get garminNotStarted => '追跡していません';

  @override
  String get garminAutoFilled => '共有リンクを自動入力しました';

  @override
  String get garminLinkOk => 'リンクは有効';

  @override
  String get beaconForceCoarse => 'ネットワーク測位でも自動送信する';

  @override
  String get beaconForceCoarseHint =>
      '既定ではオフ：ネットワーク測位（基地局 / Wi-Fi）は数百メートルずれることが多く、自動送信すると誤った座標を全員に知らせることになります。GPS の無い端末（タブレットなど）でのみオンにしてください。地図と軌跡は従来どおり粗い点を除外するので乱れません。手動の「今すぐ送信」はこのスイッチの影響を受けません。';

  @override
  String beaconCoarseForced(String s) {
    return 'ネットワーク測位（粗）· $s';
  }

  @override
  String get beaconCoarseForcedNote => 'ネットワーク測位（粗）で送信中';

  @override
  String get advancedMenu => '詳細設定';

  @override
  String get aprsStatus => '独立ステータスパケット';

  @override
  String get aprsStatusHint =>
      'ここで送るのは**独立した 1 帧**のステータスパケットです（`>` で始まり、座標を含まず、aprs.fi 上の位置も動きません）。上のメモとは別種の APRS パケットです。空欄の場合は組み込みの APRSlocus オンライン フレームを送信します。';

  @override
  String get beaconAltLabel => '高度（m、空欄なら測位値）';

  @override
  String get beaconAltNone => '測位とともに自動送信 · 現在は海抜なし';

  @override
  String get beaconAltTip =>
      '入力するとその海抜を使います（気圧計の無い機種・屋内・ネットワーク測位のみの場合、GPS の海抜は使えないことが多いため）。空欄なら測位値を使います。送信時はフィート 6 桁の `/A=aaaaaa` になります。これは局の**海抜**で、下の PHG にある「アンテナ高」（周辺の平均地面からの高さ）とは別の量です。';

  @override
  String get beaconAltWillSend => '送信される値：';

  @override
  String get beaconAntHeightLabel => 'アンテナ高（フィート）';

  @override
  String get beaconGainLabel => '利得（dB）';

  @override
  String beaconPhgPreview(String phg) {
    return '電文には次が含まれます：$phg';
  }

  @override
  String get beaconPhgTip =>
      '電力・アンテナ高・利得は同一の PHG データ拡張で、いずれかに入力すると 3 つまとめて符号化・送信されます（規格上は固定 7 バイトの 1 フィールド）。電力は実値を超えない最大の段を選びます（25 W は 25、30 W も 25）—— 大きく書くと到達範囲を過大申告することになります。アンテナ高は「周辺の平均地面からの高さ」で、上で自動送信される/A= の海抜とは別の量です。';

  @override
  String get beaconPhgOverrideHint =>
      'PHG を設定すると、位置パケットの速度・コース（方位角）は PHG に置き換えられ、表示されなくなります。';

  @override
  String get phgTitle => 'PHG アンテナ';

  @override
  String get phgPower => '出力';

  @override
  String get phgHeight => '高さ';

  @override
  String get phgGain => '利得';

  @override
  String get phgDirection => '方向';

  @override
  String get phgOmni => '無指向';

  @override
  String get beaconPowerLabel => '電力（W）';

  @override
  String get txButton => '送信';

  @override
  String get txPartPosition => '位置パケット';

  @override
  String get txPartStatus => 'ステータスパケット';

  @override
  String txSent(String parts) {
    return '送信しました：$parts';
  }

  @override
  String txNoFixKeptStatus(String parts) {
    return '送信しました：$parts（測位がないため PHG 付きの位置パケットは送信されませんでした）';
  }

  @override
  String connStatusSent(String call) {
    return '接続済み · ステータスパケット送信済み ($call)';
  }

  @override
  String connTncStatusSent(String arg) {
    return 'TNC 接続済み · ステータスパケット送信済み ($arg)';
  }

  @override
  String connAudioStatusSent(String call) {
    return 'オーディオ送信済み · ステータスパケット送信済み ($call)';
  }

  @override
  String get codeContribution => 'コード貢献';

  @override
  String get historyCharts => 'グラフ';

  @override
  String get historyChartsShow => 'グラフを表示';

  @override
  String get historyChartsHide => 'グラフを隠す';

  @override
  String get historyChartHr => '心拍数';

  @override
  String get historyChartSpeed => '速度';

  @override
  String get historyChartDist => '距離';

  @override
  String get audioOutDevice => '再生デバイス';

  @override
  String get audioInDevice => '録音デバイス';

  @override
  String get audioDeviceDefault => 'システム既定';

  @override
  String get audioDeviceHint => '保存しました。音声リンクを再接続すると反映されます。';

  @override
  String get tncTxSerial => '送信シリアルポート';

  @override
  String get tncTxSerialDefault => '受信と同じ';

  @override
  String get tncTxSerialHint =>
      '保存しました。既定では受信と同じポートを使います。別ポートにすると Windows で同一 COM ポートの読み書きが競合しません。';

  @override
  String get beaconBarStyle => 'ビーコンステータスバー';

  @override
  String get beaconBarClassic => 'クラシック';

  @override
  String get beaconBarDetailedOption => '詳細';

  @override
  String get beaconBarStyleTip =>
      'クラシック：1行（状態＋今すぐ送信）。詳細：有効な段、残り秒数、距離トリガまであと何メートル、旋回トリガまであと何度を表示する行を追加（毎秒更新）。';

  @override
  String get beaconBarTierNetwork => 'ネットワーク測位・固定間隔';

  @override
  String get beaconBarTierSmart => 'スマート段';

  @override
  String beaconBarTierSmartFrom(String speed) {
    return 'スマート段 · ≥$speed km/h';
  }

  @override
  String get beaconBarTierFixed => '固定間隔';

  @override
  String beaconBarTimeLeft(String time) {
    return '時間 $time';
  }

  @override
  String beaconBarDistLeft(String dist) {
    return '距離 $dist';
  }

  @override
  String beaconBarTurnLeft(String cur, String need) {
    return '旋回 $cur° / $need°';
  }

  @override
  String beaconBarTurnLowSpeed(String speed) {
    return '旋回待機 · ≥$speed km/h が必要';
  }

  @override
  String beaconBarTurnWait(String time) {
    return '旋回待機 · $time 後に判定';
  }

  @override
  String get netSymbol => 'ネットワーク測位時の局アイコン';

  @override
  String get netSymbolHint =>
      'ネットワーク測位は数百メートル〜数キロずれることがあります。別のアイコンにすると「ネットワーク測位の位置」だと一目で分かります。既定では自分の記号に従います。';

  @override
  String get netSymbolFollow => '自分の記号に従う';

  @override
  String get extGpsStandby => '外部 GPS 優先時はスマホ GPS を待機';

  @override
  String get extGpsStandbyTip =>
      '外部 GPS（Garmin LiveTrack）が受信中はスマホの測位を止めて省電力にします。外部が失効すると自動でスマホ GPS に戻り、状態行とログにその旨を表示します。オフにしても位置は狂いません（外部優先は元々の仕様）。';

  @override
  String get sponsorEntry => 'スポンサーと謝辞';

  @override
  String get sponsorEntryDesc => 'リストと支援方法（サーバーと地図通信を支えています）';

  @override
  String get connectingGitHub => 'GitHub に接続中';

  @override
  String get expandNotes => 'すべて表示';

  @override
  String get collapseNotes => '折りたたむ';

  @override
  String get hrAlarmCard => '心拍異常アラーム';

  @override
  String get hrAlarmCardSub => '値が範囲外のときに警告し、発信や近隣局への連絡をワンタップで';

  @override
  String get hrAlarmEnabled => 'アラームを有効にする';

  @override
  String get hrAlarmEnabledTip =>
      '警告のみで、代わりに行動はしません。発信と救援依頼は必ずご自身で押してください（誤報のほうが高くつきます）。判定は最新の値のみを使い、古い値では鳴りません。';

  @override
  String get hrAlarmHighLabel => '上限（bpm）';

  @override
  String get hrAlarmHighTip =>
      'この値以上で鳴ります（80〜240）。「明らかな異常」用で、運動時の心拍域ではありません。通常は 150 未満にしないでください。';

  @override
  String get hrAlarmLowLabel => '下限（bpm）';

  @override
  String get hrAlarmLowTip => 'この値以下で鳴ります（20〜100）。安静時心拍が低い方は、変更前に医師に相談してください。';

  @override
  String get hrAlarmTelLabel => '緊急番号';

  @override
  String get hrAlarmTelTip =>
      'アラームの「発信」で使う番号。既定は 120。地域や状況に応じて 112 や仲間の番号に変更できます。';

  @override
  String get hrAlarmTitle => '心拍異常';

  @override
  String hrAlarmBody(String bpm, String low, String high) {
    return '心拍 $bpm bpm は設定した $low〜$high の範囲外です。\n\n体調が悪い場合はすぐに救急へ電話してください。100 km 以内の局に救援メッセージを送ることもできます。';
  }

  @override
  String get hrAlarmDismiss => '問題なし';

  @override
  String get hrAlarmCall => '救急へ電話';

  @override
  String get hrAlarmSendNearby => '近隣局に救援依頼';

  @override
  String get hrAlarmNoDialer => 'この端末では発信できません';

  @override
  String get hrAlarmNoNearby => '100 km 以内に既知の局がありません';

  @override
  String get hrAlarmSendConfirmTitle => '救援依頼を送信しますか';

  @override
  String hrAlarmSendConfirmBody(String n, String calls) {
    return '最も近い $n 局それぞれに1通送ります：\n$calls\n\n相手の端末に表示されます。確認してから送信してください。';
  }

  @override
  String hrAlarmSent(String n) {
    return '$n 局に救援依頼を送信しました';
  }

  @override
  String hrAlarmNotif(String bpm) {
    return '心拍異常 $bpm bpm';
  }

  @override
  String get locExtGpsActive => '外部 GPS 使用中 · スマホ GPS 待機';

  @override
  String get locExtGpsLost => '外部 GPS が失効 · スマホ GPS に切替';

  @override
  String get locPhoneGpsActive => 'スマホ GPS が引き継ぎ';

  @override
  String get linkNoServer => 'サーバーアドレスが未設定 · タップして設定';

  @override
  String get linkNoPasscode => 'パスコードが未設定 · タップして設定';

  @override
  String get lifeGuard => 'ライフガード';

  @override
  String get lifeGuardSubtitle => '心拍異常アラームと救援の入口';

  @override
  String get lifeGuardEntryDesc => '心拍異常時に警告・救急への発信・近隣局への依頼';

  @override
  String get lifeGuardBeta => 'テスト機能';

  @override
  String get lifeGuardIntroTitle => 'これは何か';

  @override
  String get lifeGuardIntroBody =>
      '外部の心拍デバイス（BLE 胸帯または Garmin LiveTrack）を接続しているとき、設定した上下限を外れると警告ダイアログと通知が出ます。警告からは救急への発信と、近隣局への救援メッセージの2つを選べます。\n\n警告のみで、代わりに行動はしません。発信と救援依頼は必ずご自身で押してください。誤報のほうが高くつくからです。';

  @override
  String get lifeGuardCondTitle => '動作条件';

  @override
  String get lifeGuardCondSubtitle => 'これらを満たすときだけ作動します';

  @override
  String get lifeGuardCondBody =>
      '① 上のスイッチがオン、② 外部心拍デバイスが接続され実際に受信中、③ 設定した上下限に達するか超えた、④ 前回の警告から3分以上経過。\n\n古い値では鳴りません（デバイス切断や LiveTrack 停止時は値が消えます）。正常に戻れば警告は自動で消えます。';

  @override
  String get lifeGuardNearbyNote =>
      '「近隣局に救援依頼」は警告ダイアログから手動でのみ実行されます。100 km 以内の**最も近い5局**に短文（`SOS HR=… 座標`）を送り、送信前に再確認します。自動でブロードキャストすることはなく、判断を代行しません。';

  @override
  String get lifeGuardMovedHint => '「設定 → ライフガード」に移動しました';

  @override
  String get hrAlarmCurrent => '現在の設定';

  @override
  String get hrAlarmRangeNote =>
      '入力範囲：上限 80〜240、下限 20〜100。これは「明らかな異常」の線で、運動時の心拍域ではありません。通常は上限を 150 未満にしないでください。';

  @override
  String get beaconIncludeSteps => '歩数';

  @override
  String get stepsTodayLabel => '今日の歩数';

  @override
  String stepsCount(String n) {
    return '$n 歩';
  }

  @override
  String get stepsUnsupported => 'この端末に歩数センサーがありません';

  @override
  String get stepsNeedPermission => '権限が必要です';

  @override
  String get stepsGrant => '「身体活動」権限を許可';

  @override
  String get stepsGranted => '許可しました。計測を開始します';

  @override
  String get stepsDenied => '未許可のため歩数は取得できません';

  @override
  String get stepsHint =>
      '歩数はスマホの歩数センサー（ハードウェア計数。加速度計からの推定より正確）から取得します。ビーコンに載せて送出でき（`STEPS=`）、相手も APRSlocus なら運動ランキングに表示されます。';

  @override
  String get sportRank => '運動ランキング';

  @override
  String get sportRankDesc => '今日の歩数ランキング（ビーコンの STEPS= より）';

  @override
  String get sportRankToday => '今日';

  @override
  String get sportRankEmpty => '今日は歩数付きの APRSlocus ビーコンを受信していません。';

  @override
  String get sportRankNote =>
      '**集計範囲の注意**：この順位は**この端末が受信したパケット**のみを対象にします（APRS-IS のフィルタと無線の受信範囲が「誰が見えるか」を決めます）。また相手が**ビーコンで「歩数」を有効にしている**必要があります。つまり「聞こえる範囲の隣人」のランキングで、ネットワーク全体ではありません。ご自身の行はスマホの歩数センサーから。';

  @override
  String get sportRankNoSteps => '歩数なし';

  @override
  String get sportRankMe => '自分';

  @override
  String get sportRankEntryDesc => '今日の歩数ランキング（この端末が受信した分のみ）';

  @override
  String get sportRankGateTitle => '自分も送信すると見られます';

  @override
  String get sportRankGateSubtitle => 'お互いが見えるランキングです';

  @override
  String get sportRankGateBody =>
      'ここにある数字はすべて**他の誰かが送信したもの**です（ビーコン備註の `STEPS=`）。受信だけの人は他人の歩数を得るのに、自分の分を出しません。そこで相互公開にしました：**自分も送信をオンにすると、他の人の分が見られます。**';

  @override
  String get sportRankGateWhatSent =>
      'オンにすると送られるもの：ビーコン備註に `STEPS=<今日の歩数>` が 1 つ増えます（`TRV:`/`ODO:` と同じ非標準フィールド。実際に歩数があるときだけ送信）。相手も APRSlocus のときだけ解釈できます。';

  @override
  String get sportRankGateEnable => '送信をオンにしてランキングを見る';

  @override
  String get downloadAlreadyRunning => 'すでにダウンロード中です';

  @override
  String get downloadCancel => 'ダウンロード中止';

  @override
  String get downloadCanceled => 'ダウンロードを中止しました';

  @override
  String get downloadBackgroundHint =>
      'この画面を離れても、アプリをバックグラウンドにしてもダウンロードは続きます（進捗は通知にも表示されます）。ただしプロセスが終了されると中断します。';

  @override
  String notifUpdateDownload(String tag, String pct) {
    return '更新 $tag をダウンロード中 · $pct%';
  }

  @override
  String get notifUpdateReady => '更新パッケージを取得済み · 更新ページからインストール';

  @override
  String get notifUpdateFailed => '更新パッケージの取得に失敗';

  @override
  String get sportRankGateNoSensor =>
      'この端末には歩数センサーがないため、オンにしても**実際には歩数を送りません**（送る歩数が無いため）。オンにすることでランキングが見られるようになります。相互公開のルールに同意した扱いです。';

  @override
  String get stepsWaiting => '歩数データ待ち · 数歩あるくと表示されます';

  @override
  String get crashCard => '衝突・転倒の検知';

  @override
  String get crashCardSub => 'スマホの加速度で判断し、検知したら通知します（テスト）';

  @override
  String get crashEnabled => '衝突・転倒の通知を有効にする';

  @override
  String get crashHowItWorks =>
      '判定は二通り。**転倒**は①まず自由落下（無重力 —— 総加速度がほぼ 0）②着地の衝撃③その後約 12 秒ほぼ動かない、のすべてが必要。**衝突**は無重力の裏付けが無いので、衝撃が**はっきり強い**こと（おおよそ感度の 2 倍）と、同じく約 12 秒動かないことを求めます。\n\nなぜここまでするか：尖峰ひとつだけだと**スマホを少し強く置く・段差・振る**が全部該当し、1 日に何度も鳴る通知は誰も見なくなります。「転倒（無重力あり）」と「衝突（無重力なし・より強い必要）」を分けるのは、まさに「スマホを置く」ような日常動作を弾くため。代償は**軽い衝突では通知しない**こと —— この機能は「人がもう動けない」ためのもので、「衝撃があった」ためのものではありません。';

  @override
  String get crashNoSensor => 'この端末に加速度センサーがないため検知できません';

  @override
  String get crashPending => '衝撃を検知 — 経過観察中';

  @override
  String get crashFalsePositive =>
      '**誤報はあります**：段差のあと赤信号で12秒止まると2段階の条件を満たします。通知の最初のボタンが「問題なし」なので、押して消せば他に影響しません。';

  @override
  String get crashAlarmTitle => '衝突または転倒の可能性を検知';

  @override
  String get crashAlarmBody =>
      'スマホが強い衝撃を検出し、その後およそ 12 秒間はっきりした動きがありません。\n\n問題なければ「大丈夫」を押してください。体調が悪い、または動けない場合は、すぐに救急へ電話するか、100km 以内の局へ救助メッセージを送ってください。\n\n**これはヒューリスティックな判定で、工学レベルの衝突検出ではありません**。';

  @override
  String get crashNotif => 'ライフガード：衝突の可能性を検知';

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
  String get honorCelebrateTitle => '新しい名誉を獲得';

  @override
  String get honorCelebrateOk => 'やった！';

  @override
  String confirmSendToGroup(String group) {
    return '$group に送信しますか？';
  }

  @override
  String confirmInviteMember(String call) {
    return '$call をグループチャットに招待しますか？';
  }

  @override
  String confirmCreateGroup(int n) {
    return 'グループを作成し、$n 名を招待しますか？';
  }

  @override
  String get choosePackage => 'パッケージを選ぶ';

  @override
  String get pkgRecommended => '推奨';

  @override
  String get choosePackageHint =>
      '64 ビット版はほとんどのスマホ向け（アプリ内更新が取得するのはこれです）。_armeabi-v7a は古い 32 ビット機、_x86_64 はエミュレータ / Chromebook 専用です。行をタップするとそのパッケージのダウンロード先を開きます。';

  @override
  String get lifeGuardStrongHint =>
      'アラームは**優先度の高いシステム通知**（音 / 振動 / ロック画面バナー）でも鳴ります。アプリ内ダイアログだけでは、ポケットの中や画面を見ていないときに気づけません。本アプリの通知を許可し、このチャンネルをサイレントにしないでください。';

  @override
  String get crashSensitivity => '検出感度';

  @override
  String get crashSensGentle => '敏感';

  @override
  String get crashSensStandard => '標準';

  @override
  String get crashSensFirm => '振動に強い';

  @override
  String get crashSensHint =>
      '感度は「どれだけ強い衝撃を数えるか」を決めます：転倒はこの閾値、衝突は約 2 倍を要求します。ポケットに入れて自転車に乗るなら「強い（firm）」、ハンドル固定も同様。既定は「標準」。感度は**検出**（どの衝撃を数えるか）だけに影響し、その後の警報動作には影響しません。';

  @override
  String get crashFallAlarmTitle => '転倒の可能性を検知';

  @override
  String get crashFallAlarmBody =>
      'スマホが自由落下した後に着地の衝撃を受け、その後およそ 12 秒間はっきりした動きがありません —— 転倒に典型的な加速度の特徴です。\n\n問題なければ「大丈夫」を押してください。体調が悪い、または動けない場合は、すぐに救急へ電話するか、100km 以内の局へ救助メッセージを送ってください。\n\n**これはヒューリスティックな判定で、工学レベルの検出ではありません**。';

  @override
  String get crashKindHint =>
      '**衝突**と**転倒**を区別します：転倒はほぼ必ず自由落下（無重力 —— 総加速度がほぼ 0）の後に着地衝撃が来ますが、車の衝突にはそれがありません。したがって判定は —— 無重力があれば「転倒」（感度の閾値を使用）、無ければ「衝突」とし、閾値の約 2 倍の衝撃を要求します（これにより「スマホを置く」などの動作は誤報しません）。これは判定をより正確に述べるだけで、両者の扱いはまったく同じです（大丈夫 / 電話 / 救助要請）。';

  @override
  String get stationRetention => '局の保持日数';

  @override
  String get stationRetentionTip =>
      'この日数を超えて受信していない局は、起動時に自動で整理されます。0 = 自動整理オフ（手動整理は可能）。お気に入り・手動追加・自分の局は整理されません。';

  @override
  String get pruneOldData => '古い局を整理';

  @override
  String get pruneOldDataDesc => 'しばらく受信していない局を削除して、必要なものだけ残す';

  @override
  String get pruneHint => '整理されるのは通常の局だけです。お気に入りと手動追加は残ります。元に戻せません。';

  @override
  String get pruneNone => '整理する局はありません';

  @override
  String pruneConfirm(String n, String m) {
    return '$n 日間受信していない局 $m 件を整理します（お気に入り・手動追加は残ります）。元に戻せません。';
  }

  @override
  String pruneDone(String n) {
    return '古い局を $n 件整理しました';
  }

  @override
  String get retentionOff => '自動整理はオフです（保持日数 0）。手動で整理するか、日数を設定してください';

  @override
  String prunePreview(String n) {
    return '$n 件を整理します';
  }

  @override
  String nDays(String n) {
    return '$n 日';
  }

  @override
  String get retentionDaysOff => 'オフ（自動整理なし）';

  @override
  String get pruneWithin => '〇日前の局を整理';

  @override
  String get pruneWithinTip =>
      '手動整理で使う日数です。上の自動整理の保持日数とは**別々**に指定でき、選んだ日数だけ再受信の無い一般局を削除します。';

  @override
  String get prunePickDays => '先に日数を選んでください';

  @override
  String get factoryReset => '全データを消去して初期化';

  @override
  String get factoryResetDesc => 'コールサインと全設定も消去し、初回ガイドをやり直します';

  @override
  String get factoryResetIntro => 'アプリを「インストール直後」の状態に戻します：';

  @override
  String get factoryResetCallsign => 'コールサインと SSID';

  @override
  String get factoryResetSettings => 'サーバー・ビーコン・表示など全設定';

  @override
  String get factoryResetWarn => '元に戻せません。初回ガイドが再実行されます。先にバックアップを書き出してください。';

  @override
  String get factoryResetButton => '全データを消去して再初期化';

  @override
  String get factoryResetConfirm =>
      'コールサイン・サーバー・ビーコン・表示などの**全設定**、および局・メッセージ・ログ・軌跡などの**全データ**を消去し、初回ガイドを再実行します。**元に戻せません**。続行しますか？';

  @override
  String get reportActions => 'レポート';

  @override
  String get reportNow => '今すぐ送信';

  @override
  String get reportAutoStart => '自動送信を開始';

  @override
  String get reportAutoStop => '自動送信を停止';

  @override
  String get reportTagAuto => '自動';

  @override
  String get reportTagOnce => '単発';

  @override
  String get reportStatusAuto => '自動送信中';

  @override
  String get reportStatusOnce => '単発送信';

  @override
  String get reportToggleHint =>
      'タップで切替：自動＝間隔 / 距離 / ターンで自動送信、単発＝「今すぐ送信」を押したときだけ送信（どちらも手動送信は可能）。';

  @override
  String get reportRfEnabledToast => 'RF ビーコンを有効化し、自動送信を開始しました';

  @override
  String get reportEnabledToast => '自動送信を開始しました';

  @override
  String get reportDisabledToast => '自動送信を停止しました（単発のみ）';

  @override
  String get autoReportEntryHint =>
      'このスイッチはメイン画面でいつでも変更できます：地図左下/下部の「自動 / 単発」ボタンをタップで切替、隣の「今すぐ送信」で即時送信します。';

  @override
  String backupTracks(int n) {
    return '$n 日分の走行履歴を含む';
  }

  @override
  String get sendPositionBeacon => '位置ビーコンを送信';

  @override
  String get strategyMap => '戦略マップ';

  @override
  String get strategyMapHint => '同じグループの仲間とポイント・ルート・集合場所を APRS メッセージで共有';

  @override
  String get strategyPickGroup => 'グループを選択';

  @override
  String get strategyNeedGroup => '先にグループに参加または選択してください';

  @override
  String get strategyNoGroup => '戦略マップを使うにはグループに参加してください';

  @override
  String get strategyAddPoint => 'ポイント';

  @override
  String get strategyAddLine => 'ライン';

  @override
  String get strategyAddCircle => '円';

  @override
  String get strategyAddRally => '集合場所';

  @override
  String get strategyNavigate => 'ナビ';

  @override
  String get strategyEditInfo => '情報を編集';

  @override
  String get strategyDeleteItem => '削除';

  @override
  String get strategyClearAll => 'レイヤーを消去';

  @override
  String get strategyClearConfirm =>
      'このグループの共有ポイント・ルート・集合場所をすべて消去しますか？全員に同期されます。';

  @override
  String get strategyLabel => '名前';

  @override
  String get strategyLabelHint => 'このポイントの名前（任意）';

  @override
  String get strategyRadius => '半径（m）';

  @override
  String get strategyRadiusHint => '半径（m）、例：800';

  @override
  String get strategySend => '共有';

  @override
  String get strategyShared => 'グループに共有しました';

  @override
  String get strategyEmpty => 'レイヤーは空です —— 下のツールでポイントや集合場所を置いてください';

  @override
  String get strategySnapshot => '同期';

  @override
  String get strategyLineHint => '地図をタップして点を置く（2 点以上）、「完了」で終了';

  @override
  String get strategyNeedTwoPoints => 'ラインには 2 点以上必要です';

  @override
  String strategyItemOf(String call) {
    return '$call が共有';
  }

  @override
  String get strategyPan => '移動';

  @override
  String get strategySendFailed => 'ローカルには表示、送信は未完了（接続を確認）';

  @override
  String get strategyTeammates => '仲間の位置';

  @override
  String strategyTeammateOf(String call) {
    return '$call の位置';
  }

  @override
  String get strategyColor => '色';

  @override
  String get strategyColorDefault => '既定';

  @override
  String get strategySeeInMap => 'タップして戦略マップを表示';

  @override
  String strategySharedItem(String call, String kind) {
    return '$call が$kindを共有しました';
  }

  @override
  String get strategyRetry => '未確認を再送';

  @override
  String get strategyRetryAll => 'すべて再送';

  @override
  String strategyAckPending(int n) {
    return '$n 件が未確認（RF で欠落したら再送）';
  }

  @override
  String get strategyAckOk => '仲間が受信を確認しました';

  @override
  String get strategyRetryNone => '未確認のフレームはありません';

  @override
  String get groupRfNotice =>
      'RF モード：グループチャットと戦略フレームはブロードキャスト送信され、同じチャンネルを守聴する仲間に届きます。戦略フレームは仲間の ACK で確認し、欠落時は戦略マップで再送します。';

  @override
  String get chatNeedConnect => 'サーバーに未接続のため送信できません。まずデータソースに接続してください。';

  @override
  String strategyUpdatedItem(String call, String kind) {
    return '$call が$kindを更新しました';
  }

  @override
  String strategyDeletedItem(String call, String kind) {
    return '$call が$kindを削除しました';
  }

  @override
  String strategyClearedMsg(String call) {
    return '$call が共有レイヤーを消去しました';
  }

  @override
  String get sendLocation => '位置を送信';

  @override
  String get needFixToSendLocation => '測位がまだないため位置を送信できません';

  @override
  String get msgLocation => '位置';

  @override
  String get locationTapToView => 'タップして地図で表示';

  @override
  String get locationPickTitle => '送る位置を地図で選択';

  @override
  String get locationPickHint => '地図をタップして座標を選択';

  @override
  String get locationMyPos => '現在地';

  @override
  String locationSendTo(String call) {
    return '$call に送信';
  }

  @override
  String get chatMore => 'その他';

  @override
  String get stationTapToView => 'タップして局を見る';

  @override
  String get locationPickStations => '局を選ぶ';

  @override
  String get locationSearchHint => 'コールサイン / 別名で検索';

  @override
  String get locationNoStation => '一致する局がありません';

  @override
  String get locationPrevPage => '前へ';

  @override
  String get locationNextPage => '次へ';

  @override
  String get shareStation => '局を共有';

  @override
  String get shareStationPick => 'どの会話に送りますか？';

  @override
  String shareStationSent(String call) {
    return '$call を共有しました';
  }

  @override
  String locationPageInfo(String n, String m) {
    return '$n / $m ページ';
  }

  @override
  String get packetSource => 'ソース';

  @override
  String get packetSrcLocal => 'ローカル';

  @override
  String get packetSrcAprsIs => 'APRS-IS';

  @override
  String get packetSrcTnc => 'TNC';

  @override
  String get packetSrcAudio => 'サウンドカード';

  @override
  String get packetSrcK10 => 'K10';

  @override
  String get packetSrcK10History => 'K10 履歴補完';

  @override
  String get packetSrcPkwdwpl => 'Kenwood';

  @override
  String get audioTxAmplitude => '出力振幅（0.05~1.0）';

  @override
  String get audioTxAmplitudeTip =>
      '送信波形の相対振幅。クリップ（≥99%）は高調波を生み FSK スペクトルを壊し、低すぎると相手のSNRが足りません。既定 0.6 は約 4dB の余裕。無線機へは 0.5~0.7 から試し、送信診断のピークを確認してください。';

  @override
  String get audioTxSourceRow => '送信ソース';

  @override
  String get audioTxSourceYes => 'このリンク';

  @override
  String audioTxNotSourceWarn(String src) {
    return '音声リンクは接続済みですが、現在の送信ソースはこれではありません — メッセージとビーコンは「$src」から送信されます。音声で送信するには「設定 → デバイス」で音声を送信ソースに選んでください。';
  }

  @override
  String get audioTxPttHint =>
      '音声リンクは無線機の PTT を押しません — AFSK 音声を再生するだけです。実際に送信させるには無線機側でキーイングが必要です：VOX（音声起動）に設定するか、音声/データ端子からの PTT に対応したケーブルを使ってください。無線機が送信しない場合はまずここを確認してください。';

  @override
  String get updateChannelAliyunHint => '⚠️ 開発チームが費用を負担しているため、控えめにご利用ください 🙏';

  @override
  String get connectingAliyun => 'Alibaba Cloud OSS で更新を確認中 ☁️';

  @override
  String get icomAudioSampleRate => 'オーディオサンプルレート';

  @override
  String get icomAudioFmtValue => '12000 Hz (LPCM 16-bit モノラル)';

  @override
  String get icomLanHotspotRoutingHint =>
      '無線機のホットスポットに接続すると、無線機の通信は Wi-Fi に、APRS-IS はモバイルデータに振り分けられます。システムがこのホットスポットを既定のインターネット経路にした場合は、その Wi-Fi の詳細設定で「自動ネットワーク切り替え」をオフにしてください。';

  @override
  String get posSrcSpp => '外付け GPS モジュール';

  @override
  String get locationExtGps => '外付け GPS（Bluetooth）';

  @override
  String get dataSourceNmeaGps => '外付け GPS（Bluetooth）';

  @override
  String get dataSourceNmeaGpsDesc =>
      'GPS モジュールが出力する NMEA 0183 の測位文を読み、この端末自身の位置として使います（受信のみ）';

  @override
  String get dataSourceNmeaGpsHint =>
      'このリンクが供給するのはこの端末の位置です（他局のパケットではありません）。接続すると優先的に使われ、モジュールの送信が 30 秒止まるとスマートフォンの GPS に戻ります';

  @override
  String get extGpsDeviceTitle => '外付け GPS';

  @override
  String get extGpsDeviceDesc =>
      'Bluetooth SPP / K10 Pro BLE (Android) / シリアル経由の NMEA 0183 位置ソース';

  @override
  String get extGpsBindTitle => 'デバイスと接続';

  @override
  String get extGpsBindSubtitle =>
      'ペアリング済みのデバイスをスキャンしてバインドします（Bluetooth 権限は他のリンクと共用）';

  @override
  String get extGpsTip =>
      '接続後はモジュールの位置を優先します（屋根や窓辺に置くことが多く、スマートフォンや時計より正確）。最後の測位から 30 秒たつとスマートフォンの GPS に戻ります。';

  @override
  String get extGpsReadOnly => '受信のみ：モジュールは位置を出力するだけで送信には関与しません';

  @override
  String get extGpsStatTitle => '測位の受信';

  @override
  String extGpsStats(String rx) {
    return '測位を $rx 件受信';
  }

  @override
  String get extGpsStatNoFix => '文は有効だが未測位';

  @override
  String get extGpsStatMismatch => 'チェックサム不一致';

  @override
  String get extGpsStatRejected => '破棄/無効な文';

  @override
  String get extGpsStatIgnored => 'その他の NMEA 文（無視）';

  @override
  String get extGpsSatellites => '衛星';

  @override
  String get extGpsAccuracy => '精度';

  @override
  String get extGpsWaitingFix => '接続済み、衛星を捕捉中（まだ有効な測位がありません）';

  @override
  String get extGpsSilent => '接続済みですが文が一切届きません（給電と、他のアプリが占有していないかを確認してください）';

  @override
  String get extGpsLogEmpty => '外付け GPS のログはまだありません';

  @override
  String get ownSourceExtGpsLive => 'モジュールが位置を供給中（スマートフォン GPS は待機）';

  @override
  String get deviceInUseByOther => '他のリンクが使用中のため重複バインドできません';

  @override
  String get extGpsStrictChecksum => '厳格なチェックサム（不一致は破棄）';

  @override
  String get extGpsStrictChecksumTip =>
      '既定でオン：GPS モジュールは規格どおりの文を送るため、チェックサム不一致はほぼ配線ノイズです。1 バイトの破損で測位がずれないよう文ごと破棄します。安価なモジュールには実際に誤ったチェックサムを送るものもあり、その場合はここをオフにしてください（破棄数とログは表示され続けます）。';

  @override
  String get beaconSppSource => '外付け GPS から送信';

  @override
  String beaconSppNext(String s) {
    return '外付け GPS · $s';
  }

  @override
  String get linkScanAction => 'デバイスをスキャン';

  @override
  String get linkConnectAction => 'デバイスに接続';

  @override
  String get linkBoundDevice => 'バインド済みデバイス';

  @override
  String get linkNotBound => '未バインド';

  @override
  String get linkNoPaired =>
      'デバイスが見つかりません · 先にシステムの Bluetooth 設定でペアリングするか、USB シリアルケーブル（OTG）を接続してください';

  @override
  String get beaconIncludeSats => '衛星数';

  @override
  String get beaconSatsNow => '現在の衛星数';

  @override
  String get beaconSatsHint =>
      '衛星数は現在位置を供給している側（スマートフォン GPS（Android）または外付け GPS モジュールの GGA）から取ります。SAT=nn は非標準のコメント欄（STEPS= と同類）で、サードパーティの地図ではコメント文字列として表示されるだけです。供給側が値を出さないときは 0 ではなく何も送りません。';

  @override
  String get extGpsFixTitle => '現在の測位';

  @override
  String get extGpsFixSubtitle => 'モジュールが最後に報告した測位 —— 座標と経過時間がこの画面で一番見るべき数字です';

  @override
  String get extGpsFixAge => '最新の測位';

  @override
  String get extGpsFixType => '測位種別';

  @override
  String get extGpsFixType2d => '2D 測位';

  @override
  String get extGpsFixType3d => '3D 測位';

  @override
  String get extGpsFixTypeNoFix => '未測位（GSA が未測位と報告）';

  @override
  String get extGpsFixTypeNone => '報告なし（GSA 未対応）';

  @override
  String get extGpsFixUtc => 'モジュール時刻（UTC）';

  @override
  String get extGpsFixSource => 'トリガー文';

  @override
  String get extGpsFixRaw => '最新の文';

  @override
  String get extGpsFixHint =>
      '精度は HDOP からの推定値（約 HDOP × 5 m）で、実測値ではありません。測位種別は GSA 文に由来するため、RMC/GGA しか出さないモジュールにはこの行がありません。モジュール時刻は衛星由来なので、まだ同期していない場合があります。';

  @override
  String get beaconSatsUnknown =>
      '現在の取得元は衛星数を提供していません。ネットワーク測位（基地局 / Wi-Fi）に衛星はなく、一部の Android 端末 / ROM もこのデータを返しません。';

  @override
  String get lockMapCenter => '地図の中心を固定';

  @override
  String get unlockMapCenter => '地図の中心の固定を解除';

  @override
  String get partners => 'パートナー';

  @override
  String get partnerAprsnetCnDesc => 'ビーコンは止まらず、こだまは消えない';

  @override
  String get serverMissing => '未設定';

  @override
  String get serverMissingWarning =>
      'サーバーアドレスが未入力 · APRS-IS に接続できません。先に入力してから接続してください';

  @override
  String get historyExportGpx => 'GPX を書き出す';

  @override
  String get gpxRangeTitle => '書き出す期間を選ぶ';

  @override
  String get gpxRangeToday => '今日';

  @override
  String get gpxRangeWeek => '過去 7 日間';

  @override
  String get gpxRangeMonth => '過去 30 日間';

  @override
  String get gpxRangeYear => '過去 1 年';

  @override
  String get gpxRangeCustom => '期間を指定';

  @override
  String get gpxRangeEmpty => 'この期間に軌跡点がありません。';

  @override
  String gpxExported(String days, String points) {
    return '$days 日分・$points 点を書き出しました';
  }

  @override
  String get gpxExportFailed => '書き出しに失敗しました。ストレージの権限や空き容量を確認してください。';

  @override
  String gpxSavedTo(String path) {
    return '保存先：$path';
  }

  @override
  String get permCheckTitle => '権限がオフになっています';

  @override
  String get permCheckLocation => '位置情報の権限がオフです。地図に自分の位置が出ず、送信もできません。';

  @override
  String get permCheckNotify => '通知の権限がオフです。リマインダーとライフアラームが表示されません。';

  @override
  String get searchHistoryTitle => '最近の検索';

  @override
  String get serverHistoryTitle => '最近接続したサーバー';

  @override
  String get serverAccountTitle => 'アカウント';

  @override
  String get serverAccountHint => 'サーバーが発行したアカウント';

  @override
  String get serverPasswordTitle => 'パスワード';

  @override
  String get serverPasswordHint => 'サーバーが発行したパスワード';

  @override
  String get serverAccountNote =>
      'APRSNETCN のようなサーバーだけが必要です。標準の APRS-IS では空のままで構いません。';

  @override
  String get acnSyncTitle => '24 時間の局を同期';

  @override
  String get acnSyncLast => '前回の同期';

  @override
  String acnSyncDone(String total, String added) {
    return 'サーバーに $total 局、新しく $added 局';
  }

  @override
  String get acnSyncNoAccount => 'アカウントとパスワードを入れると同期できます。';

  @override
  String get stationSource => 'ソース';

  @override
  String get acnCardTitle => 'APRSNETCN SERVER';

  @override
  String get acnCardSubtitle =>
      'APRSNETCN SERVER プロトコルに基づくサーバーです。送受信ともこちらで行えます。';

  @override
  String get acnLinkSwitch => 'APRSNETCN';

  @override
  String get acnLinkStatus => '回線の状態';

  @override
  String get acnLinkNote =>
      '送信は各回線のカードで選んだ回線から行います。ここで受信した局はサーバー由来として表示され、ゲートウェイ転送は行いません。';

  @override
  String get acnAccountNote =>
      'サーバーがホワイトリストの局に発行するアカウントとパスワードです。空欄なら passcode のみで受信します。';

  @override
  String get packetSrcAcn => 'APRSNETCN';

  @override
  String get acnLoginTitle => 'ログイン';

  @override
  String get acnLoginOk => '検証済み';

  @override
  String get acnLoginRejected => 'アカウントかパスワードが違います';

  @override
  String get acnSyncNow => '今すぐ同期';

  @override
  String get acnSyncing => '同期中…';

  @override
  String get acnSyncHint => 'ボタンを押したときだけ取得します。接続しても取得しません。';

  @override
  String get sourceGroupInternet => 'インターネット回線';

  @override
  String get sourceGroupRadio => '無線回線';

  @override
  String get acnPageLead =>
      'APRSNETCN SERVER プロトコルに基づく APRS-IS サーバーです。アドレスは「設定 → サーバー」に入れ、送受信のどちらもこの回線で行います。2 本の回線は同時に接続でき、それぞれ受信します。';

  @override
  String get acnServerProto => 'サーバー協定';

  @override
  String acnServerRetention(String hours) {
    return '位置は $hours 時間保持';
  }

  @override
  String get acnDefaultFilter => '既定の購読';

  @override
  String get acnAllPackets => 'すべてのパケット';

  @override
  String get acnOpenMap => '局の地図';

  @override
  String get channelsSubtitle => '2 台のサーバーを同時に接続できます。受信はそれぞれで行います。';

  @override
  String get acnOpenSettings => 'アドレスとアカウント';

  @override
  String get acnFilterTitle => '絞り込み';

  @override
  String get acnFilterSubtitle => '半径内の局と、ここに並べたコールサイン。';

  @override
  String get acnFilterRadius => '半径（km）';

  @override
  String get acnFilterCalls => 'このコールサインも';

  @override
  String get acnFilterCallsHint => 'コールサイン、Enter で追加';

  @override
  String get txChannel => '送信経路';

  @override
  String get txChannelHint => 'パケットはこの 1 回線だけから送ります。';

  @override
  String get translateProviderBili => 'Bilibili Index-Translate';

  @override
  String get translateProviderBiliDesc =>
      'キー不要で無料。Bilibili が公開している翻訳モデル。公共の窓口なので可用性は保証されません。';

  @override
  String get translateBiliUrl => 'エンドポイント';

  @override
  String get translateBiliModel => 'モデル';

  @override
  String get translateBiliTip =>
      '公共の窓口は制限がかかる場合があります。自前で立てる場合はアドレスとモデルを差し替えてください。';

  @override
  String get txSourcePick => 'この回線で送信';

  @override
  String get acnPasscodeHint => '空欄なら APRS-IS 側の passcode を使います';

  @override
  String get aprsIsServerTitle => 'APRS-IS サーバー';

  @override
  String get aprsIsServerLead => 'アドレス、ポート、passcode はここに入力します。';

  @override
  String get aprsIsCardSubtitle => 'ログイン設定と接続状態';

  @override
  String get aprsIsEntryDesc => 'アドレス、ポート、passcode';

  @override
  String get txKindPosition => '位置と状態のパケット';

  @override
  String get notifLiveTitle => 'リアルタイム通知';

  @override
  String get notifLiveHint =>
      'Android 16 では常駐通知がステータスバーのカプセルに昇格し、iPhone ではダイナミックアイランドとロック画面に出ます。何を出すかは下で選びます。未対応のときは通常の常駐通知のままです。';

  @override
  String get notifTitle => '通知';

  @override
  String get notifStyleTitle => '通知の表示スタイル';

  @override
  String get notifStylePlain => '通常の常駐通知';

  @override
  String get notifStylePlainDesc => '通知領域に常駐通知が 1 件。開くと全文が読めます。';

  @override
  String get notifStyleLive => 'リアルタイム更新';

  @override
  String get notifDiag => '通知の診断';

  @override
  String get notifDiagDesc => 'この端末がリアルタイム更新・焦点通知に対応しているかを見ます。';

  @override
  String get notifStyleFocus => 'Xiaomi 焦点通知';

  @override
  String get notifStyleFocusDesc =>
      'Xiaomi・Redmi・POCO では Xiaomi の焦点通知（スーパーアイランド）を試します。ベンダー許可がないときはリアルタイム更新か通常通知に戻ります。';

  @override
  String get notifLiveTextTitle => 'リアルタイム更新の文字';

  @override
  String get notifLiveTextDefault => '既定';

  @override
  String get notifLiveTextCounts => '送受信数';

  @override
  String get notifLiveTextGrid => 'グリッド';

  @override
  String get notifLiveTextCourse => '方位';

  @override
  String get notifLiveTextBeacon => 'ビーコンまでのカウントダウン';

  @override
  String get notifLiveOff =>
      'この項目は一時停止中です。一部の端末では常駐通知が消えてしまいます。今は通常の常駐通知として出します。';

  @override
  String get notifLiveTextMsgs => '未読メッセージ';

  @override
  String get notifLiveTextNear => '近くの局';

  @override
  String get notifLiveTextSpeed => '速度';

  @override
  String get notifLiveTextAlt => '高度';

  @override
  String get notifLiveTextHr => '心拍数';

  @override
  String get notifLiveTextBatt => 'バッテリー';

  @override
  String get notifLiveTextTrip => '今回の走行距離';

  @override
  String notifLiveNearShort(String n) {
    return '$n 局';
  }

  @override
  String get consentTitle => 'アップロードと送信の個別同意';

  @override
  String get consentLead => 'アップロードや送信を有効にする前に、次の三点を個別に確認してください。';

  @override
  String get consentNatureTitle => '情報の性質';

  @override
  String get consentNatureBody =>
      'これから送信する内容には行動履歴が含まれ、中国の個人情報保護法における機微な個人情報にあたります。';

  @override
  String get consentNeedTitle => 'なぜ必要か';

  @override
  String get consentNeedBody =>
      'APRS は位置を公開ネットワークへ送ることで機能します。送らずに同じ機能を実現する代替手段はありません。';

  @override
  String get consentImpactTitle => '個人の権利への影響';

  @override
  String get consentImpactBody =>
      'APRS-IS に入ったデータは第三者のサーバーに保存され、公開サーバーによっては位置を 180 日以上保持します。公開ネットワークに入ったデータは取り消しも削除もできません。';

  @override
  String get consentAgree => '同意する';

  @override
  String get consentScopeInternet => 'APRS-IS ビーコンのアップロード';

  @override
  String get consentScopeRf => '無線でのビーコン送信';

  @override
  String get consentScopeIgate => 'iGate 転送';

  @override
  String get consentAccept => '同意して有効にする';

  @override
  String get consentCancel => '今は有効にしない';

  @override
  String get consentPickOne => '有効にする機能を一つ以上選んでください。';

  @override
  String get consentPickAgree => '先に「同意する」にチェックしてください。';

  @override
  String get consentSection => '個別同意';

  @override
  String get consentSectionHint =>
      '一つを切ると、その機能はすぐに新しいデータを送らなくなります。送信済みのデータは取り消せません。';

  @override
  String get consentLogTitle => '同意ログ';

  @override
  String get consentLogEmpty => 'まだ記録がありません。';

  @override
  String get consentLogClear => '同意ログを消去';

  @override
  String get consentLogClearHint => 'ログだけを消します。すでに与えた同意は変わりません。';

  @override
  String get consentLogCleared => '同意ログを消去しました';

  @override
  String get consentActGrant => '同意';

  @override
  String get consentActRevoke => '撤回';

  @override
  String get autoStartTitle => 'アプリを開いたとき';

  @override
  String get autoStartNone => '何もしない';

  @override
  String get autoStartConnect => '自動接続';

  @override
  String get autoStartReport => '自動送信';

  @override
  String get autoStartNoneHint => 'アプリを開いても何もしません。';

  @override
  String get autoStartConnectHint => 'アプリを開くとサーバーに自動で接続します。送信は自分で押す必要があります。';

  @override
  String get autoStartReportHint => 'アプリを開くとサーバーに自動で接続し、そのまま位置の送信を始めます。';

  @override
  String get autoStartAskTitle => 'オンにしますか';

  @override
  String get autoStartAskConnect => 'これからアプリを開くたびにサーバーへ自動で接続します。';

  @override
  String get autoStartAskReport => 'これからアプリを開くたびにサーバーへ自動で接続し、位置の送信を始めます。';

  @override
  String get autoStartAskOk => 'オンにする';

  @override
  String get autoStartAskCancel => 'キャンセル';

  @override
  String get mvTitle => 'アップデートが必要です';

  @override
  String mvBody(String min) {
    return 'このバージョンはサポートを終了しました。$min 以降に更新すると続けて使えます。';
  }

  @override
  String get mvCurrent => '現在のバージョン';

  @override
  String get mvRequired => '最低バージョン';

  @override
  String get mvReason => '説明';

  @override
  String get mvUpdate => 'アップデートする';

  @override
  String get mvExit => 'アプリを終了';

  @override
  String get mvChecking => '確認中…';

  @override
  String get featureCat => '機能';

  @override
  String get featureCatDesc => 'モジュールと軽量モード';

  @override
  String get featureLite => '軽量モード';

  @override
  String get featureLiteDesc => 'APRS の送受信だけを残し、画面を最小限の構成にします。';

  @override
  String get featureModules => 'モジュール';

  @override
  String get featureLiteBlocks => '軽量モードではモジュールは切です。軽量モードを切ってから選んでください。';

  @override
  String get featureWeather => '天気';

  @override
  String get featureTranslate => '翻訳';

  @override
  String get manualTitle => 'マニュアル';

  @override
  String get ssidCustom => '任意のサフィックス';

  @override
  String get ssidCustomHint => '数字か英字 1〜2 文字';

  @override
  String get ssidInvalid => 'サフィックスは数字か英字 1〜2 文字です';

  @override
  String get ssidUse => 'これを使う';

  @override
  String get icomTxTailLabel => '送信後ディレイ (Post TX Delay, ms)';

  @override
  String get cracCertTitle => '操作免許の照会';

  @override
  String get cracCertName => '氏名';

  @override
  String get cracCertNumber => '免許番号';

  @override
  String get cracCertId => '身分証明書 ID';

  @override
  String get cracCertPrivacy =>
      '氏名と証明書番号はこの照会の確認にだけ使います。サーバーもアプリも収集しません。結果は本機にだけ残ります。';

  @override
  String get cracCertQuery => '照会';

  @override
  String get cracCertQuerying => '照会中…';

  @override
  String get cracCertResult => '照会結果';

  @override
  String get cracCertNeedName => '先に氏名を入れてください';

  @override
  String get cracCertNeedKey => '免許番号を入れてください';

  @override
  String get cracCertNotFound => '記録が見つかりません';

  @override
  String get cracCertFailed => '照会に失敗：';

  @override
  String cracCertSaved(String call) {
    return 'コールサイン $call に記録しました';
  }

  @override
  String cracCertOtherCall(String call) {
    return 'この記録は $call のものです。現在のコールサインには記録しません';
  }

  @override
  String get cracCertType => '免許の種類';

  @override
  String get cracCertCall => 'コールサイン';

  @override
  String get cracCertPassDate => '合格日';

  @override
  String get cracCertIssueDate => '交付日';

  @override
  String get cracCertRegion => '場所';

  @override
  String get cracCertValid => '有効期限';

  @override
  String cracCertBadge(String type) {
    return '$type 級免許';
  }

  @override
  String get cracCertInfo => '証明書';

  @override
  String get cracCertChecked => '照会日時';

  @override
  String get cracCertClear => '証明書を削除';

  @override
  String get cracCertClearAsk => '削除するとこのページの証明書表示が消えます。いつでも照会し直せます。';

  @override
  String get cracCertClearDone => '証明書を削除しました';

  @override
  String get devLockTitle => '開発者用の合言葉';

  @override
  String get devLockTip => 'ロック中。長押しで合言葉を入力';

  @override
  String get devLockWrong => '合言葉が違います';

  @override
  String get cracCertVerified => '確認済み';

  @override
  String get gpsSampleTitle => 'GPS サンプリング間隔';

  @override
  String gpsSampleSec(String s) {
    return '$s 秒';
  }

  @override
  String get historyRecord => '履歴を記録';

  @override
  String get historyEmptyOff => '記録は切っています。上のスイッチを入れると記録します。';

  @override
  String get cracCertClosed => '未公開';

  @override
  String get cracCertWhyRequired =>
      'APRS-IS プロトコルでは、利用者がアマチュア無線家であることを確認する責任と義務がソフトウェア開発者にあります。';

  @override
  String get cracCertEntry => '操作資格の確認';

  @override
  String get cracCertVoluntary => '認証は任意です。しなくても同じように使えます。';

  @override
  String get cracCertLocal =>
      '照合はプログラムが行い、人手の審査はありません。結果はこの端末にだけ戻り、通過と資格クラスだけを残します。';

  @override
  String get oobeCallInvalid => 'コールサインの形式が正しくありません。例：BG7LZQ、JA1AA。';

  @override
  String get oobeSsidInvalid => 'SSID は数字か英字の 1〜2 文字です。';

  @override
  String get oobeFinishLocal => '完了';

  @override
  String get oobeDoneTitle => '設定できました';

  @override
  String get oobeDoneLocalNote =>
      'アドレス未入力なので、いまはローカルだけで動きます。オンラインにするときは設定のサーバーに入力してください。';

  @override
  String oobeDoneConnectNote(String link) {
    return '「完了」を押すと $link に接続します。';
  }

  @override
  String get oobeDoneSymbolLabel => 'シンボル';

  @override
  String get oobeDoneUnset => '未入力';

  @override
  String get oobeDoneMap => '局を見る';

  @override
  String get oobeDoneMapDesc => '近くの局は地図と局のタブに出ます。';

  @override
  String get oobeDoneBeacon => '位置を送る';

  @override
  String get oobeDoneBeaconDesc => '接続すると、地図ページの下に開始ボタンが出ます。';

  @override
  String get oobeDoneManualDesc => '設定にマニュアルがあります。無線機のつなぎ方や送れないときの調べ方が書いてあります。';

  @override
  String get oobeRestore => 'バックアップから復元';

  @override
  String get trayCloseToTray => '閉じたらトレイに格納';

  @override
  String get trayMenuShow => 'ウィンドウを表示';

  @override
  String get trayMenuHide => 'トレイに格納';

  @override
  String get trayMenuQuit => 'APRSLocus を終了';

  @override
  String get beaconFuzz => '位置ぼかし';

  @override
  String get beaconFuzzOff => 'オフ';

  @override
  String get beaconFuzz200m => '約 200 m';

  @override
  String get beaconFuzz2km => '約 2 km';

  @override
  String get beaconFuzz20km => '約 20 km';

  @override
  String get subsTitle => '購読';

  @override
  String get subsLead => '局・デジピーター・パケット内の語を監視します。一致したものは下に残ります。';

  @override
  String get subsAdd => '購読を追加';

  @override
  String get subsKindStation => '局';

  @override
  String get subsKindDigi => 'デジ';

  @override
  String get subsKindKeyword => 'キーワード';

  @override
  String get subsFieldStation => 'コールサイン（SSID 省略可）';

  @override
  String get subsFieldDigi => 'デジかゲートウェイのコールサイン';

  @override
  String get subsFieldKeyword => 'パケットに出る語';

  @override
  String get subsEmpty => 'まだ購読はありません';

  @override
  String get subsEmptyNote => '追加すると、一致したパケットがここに出ます。';

  @override
  String get subsHitsTitle => '一致した記録';

  @override
  String get subsNoHits => 'まだ一致はありません。';

  @override
  String subsHitsCount(String n) {
    return '$n 件';
  }

  @override
  String get subsClear => '消去';

  @override
  String subsAdded(String v) {
    return '$v を購読しました';
  }

  @override
  String subsExists(String v) {
    return '$v はすでに購読済みです';
  }

  @override
  String get subsRemoved => '購読をやめました';

  @override
  String get subsMenuOn => 'この局を購読';

  @override
  String get subsMenuOff => '購読をやめる';

  @override
  String get subsCopied => 'パケットをコピーしました';

  @override
  String get msgSendId => '送信 ID';

  @override
  String msgOtherSsid(String to) {
    return 'このメッセージは別の SSID 宛てに届きました。$to でも本機 ID でも送信できます。';
  }

  @override
  String get beaconIncludeLoad => 'パソコンの CPU・メモリ使用率';

  @override
  String get myOtherSsidLabel => '自分の他の SSID';

  @override
  String get ssidCmdActivate => '起動';

  @override
  String get ssidCmdBeacon => 'ビーコン送信';

  @override
  String get ssidCmdStop => '送信停止';

  @override
  String ssidCmdSent(String call, String cmd) {
    return '$call に送信しました：$cmd';
  }

  @override
  String get ssidCmdNoLink => 'リンクが繋がっていないため送信できません';

  @override
  String get msgRecvTitle => 'メッセージ受信';

  @override
  String get msgRecvSsid => '他の SSID 宛てのメッセージも受信';

  @override
  String get subsRoleTitle => '何をするか';

  @override
  String get subsRoleSource => '自分が発信したもの';

  @override
  String get subsRolePath => '中継したもの';

  @override
  String get subsPacketTitle => 'パケット';

  @override
  String get subsPacketAll => 'すべて';

  @override
  String get subsPacketBeacon => 'ビーコン';

  @override
  String get subsPacketMessage => 'メッセージ';

  @override
  String get subsHitSource => '発信';

  @override
  String get subsHitPath => '中継';

  @override
  String get myOtherSsidNone => '同じコールサインの他の SSID はまだ受信していません';

  @override
  String get subsEdit => '購読を編集';

  @override
  String get subsNotify => '通知';

  @override
  String subsNotifyTitle(String value) {
    return '購読ヒット · $value';
  }

  @override
  String subsNotifyMore(String n) {
    return 'ほか $n 件';
  }

  @override
  String get coordFormat => '緯度経度の書式';

  @override
  String get coordFormatDec => '十進度';

  @override
  String get coordFormatDm => '度分';

  @override
  String get coordFormatDms => '度分秒';

  @override
  String get mapCenterCoord => '中心の緯度経度';

  @override
  String get oobeServerSkip => 'スキップ（あとで設定に入力）';

  @override
  String get advChannels => '送信先の詳細設定';

  @override
  String get codeContributionEncoding => '中国語エンコード';

  @override
  String get oobeFeatureTitle => '使う機能';

  @override
  String get oobeFeatureDesc => 'オフにしたモジュールは設定に出てきません。あとから「設定 → 機能」で変えられます。';

  @override
  String get historyOverlay => '履歴の重ね表示';

  @override
  String get historyOverlayShare => '画像を共有';

  @override
  String get historyOverlayExport => '画像を書き出す';

  @override
  String get historyOverlayExportFailed => '画像を書き出せませんでした';

  @override
  String get historyOverlayEmpty => '重ねて表示できる履歴がまだありません。';

  @override
  String get historyOverlayAll => 'すべて表示';

  @override
  String historyOverlaySummary(String days, String total, String km) {
    return '$days/$total 日 · $km';
  }

  @override
  String get powerSave => '省電力モード';

  @override
  String get powerSaveTip => 'GPS は 30 秒ごと、地図上の局のアニメーションも停止します。';

  @override
  String lowBatteryWarn(String level) {
    return 'バッテリー残量 $level%。省電力モードにしますか？';
  }

  @override
  String get syncTitle => 'クラウド同期';

  @override
  String get syncLead => 'メッセージと履歴はサーバーに置かれ、端末を替えても戻せます。';

  @override
  String get syncAccount => 'アカウント';

  @override
  String get syncPassword => 'パスワード';

  @override
  String get syncLogin => 'ログイン';

  @override
  String get syncLogout => 'ログアウト';

  @override
  String syncLoggedIn(String call) {
    return '$call でログイン中';
  }

  @override
  String get syncNeedLogin => '先にログイン';

  @override
  String get syncMode => '同期方法';

  @override
  String get syncModeOff => 'オフ';

  @override
  String get syncModeManual => '手動';

  @override
  String get syncModeAuto => '自動';

  @override
  String get syncModeAutoHint => '自動は起動時に一度、その後は上の間隔で動きます。';

  @override
  String get syncMessages => 'メッセージ';

  @override
  String get syncTracks => '履歴';

  @override
  String get syncNow => '今すぐ同期';

  @override
  String get syncRunDone => '同期しました';

  @override
  String get syncClear => 'クラウドのデータを消す';

  @override
  String get syncClearHint => 'サーバー上のこのコールサインのメッセージ・履歴・バックアップを消します。端末側は変わりません。';

  @override
  String get syncClearAsk => 'クラウドのデータを消しますか？';

  @override
  String get syncClearDone => 'クラウドのデータを消しました';

  @override
  String get syncPlainHint => '接続は平文 HTTP です。パスワードも内容も暗号化されません。';

  @override
  String get syncLastAt => '前回の同期';

  @override
  String get syncNever => 'まだ同期していません';

  @override
  String get syncFailed => '同期に失敗しました';

  @override
  String syncTrackSummary(String days, String points) {
    return '$days 日 · $points 点';
  }

  @override
  String syncMsgSummary(String n) {
    return '$n 件';
  }

  @override
  String get syncBackupElsewhere => 'クラウドバックアップは「バックアップと復元」ページで扱います。';

  @override
  String get syncNoWeb => 'ウェブ版では使えません';

  @override
  String get syncBusy => '同期中';

  @override
  String get backupCloud => 'クラウドバックアップ';

  @override
  String get backupCloudUpload => 'クラウドに保存';

  @override
  String get backupCloudRestore => 'クラウドから戻す';

  @override
  String get backupCloudHint => 'クラウドバックアップに履歴は含みません。履歴はクラウド同期が別に保存します。';

  @override
  String get backupCloudDone => 'クラウドに保存しました';

  @override
  String get backupCloudEmpty => 'クラウドにまだバックアップがありません';

  @override
  String get backupCloudFailed => 'クラウド操作に失敗しました';

  @override
  String get syncServer => 'サーバー';

  @override
  String get syncServerNow => '使用中のアドレス';

  @override
  String get syncServerHint => 'アドレスを変えると再ログインになります。前のサーバーのデータは移りません。';

  @override
  String get syncCloudData => 'サーバー上のデータ';

  @override
  String get syncAccountHint => 'アカウントはサーバーの許可リストにあるもの。APRSNETCN リンクのページと同じです。';

  @override
  String get syncContent => '同期する内容';

  @override
  String get syncContentHint => '両方オフにするとログインだけになり、送受信しません。';

  @override
  String get syncAutoEvery => '自動同期の間隔';

  @override
  String syncEveryMin(String n) {
    return '$n 分';
  }

  @override
  String get syncDevicesTitle => 'ログイン中の端末';

  @override
  String get syncDeviceThis => 'この端末';

  @override
  String get syncDeviceRemove => '削除';

  @override
  String get syncDeviceRemoved => '削除しました。次回の同期には再ログインが必要です。';

  @override
  String get syncBackups => 'クラウドのバックアップ';

  @override
  String syncBackupsCount(String n) {
    return '計 $n 件';
  }

  @override
  String get syncDeviceHint => 'このサーバーにログインした端末の一覧です。削除した端末は次回の同期で再ログインが必要です。';

  @override
  String get syncNoServer => '先に上の APRSNETCN サーバーのアドレスを入れてください。';

  @override
  String get acnHttpPort => 'HTTP ポート';

  @override
  String updatePkgWelcomeTitle(String v) {
    return 'バージョン $v へようこそ';
  }

  @override
  String get updatePkgWelcomeBody =>
      '新しいバージョンをインストールしました。今回のパッケージは「ダウンロード」に残っています。別の端末に入れるなら残し、容量を空けるなら削除してください。';

  @override
  String get updatePkgInDownloads => 'ダウンロード内';

  @override
  String get updatePkgRemember => '次回から同じように処理する';

  @override
  String get updatePkgDelete => 'パッケージを削除';

  @override
  String get updatePkgKeep => '残しておく';

  @override
  String get updatePkgKept => 'パッケージは「ダウンロード」に残しました';

  @override
  String get updatePkgSigOk => '署名を確認済み';

  @override
  String get updatePkgSigBad => 'パッケージの署名がこの端末と一致しないため削除しました。公式の経路から取り直してください。';

  @override
  String get updatePkgSigUnknown => 'パッケージの署名を読めなかったため削除しました。もう一度ダウンロードしてください。';

  @override
  String get updatePkgNoFile => '「ダウンロード」にこのパッケージが見つかりません。もう一度ダウンロードしてください。';

  @override
  String get updatePkgAction => '更新パッケージ';

  @override
  String get updatePkgAfterUpdate => '更新したあと';

  @override
  String get updatePkgActionAsk => '毎回たずねる';

  @override
  String get updatePkgActionDelete => '自動で削除';

  @override
  String get updatePkgActionKeep => '常に残す';

  @override
  String get updatePkgSigChecking => '署名を確認しています';

  @override
  String get updatePkgSigMismatch => '署名がこの端末と一致しません';

  @override
  String get updateSigMismatchTitle => '署名が一致しません - 上書きできません';

  @override
  String get updateSigMismatchHelp =>
      'この APK は端末にインストールされている APRSLocus と署名が異なるため、Android は上書きインストールを拒否します。2.2.0 で署名を変更しました。2.1.x 以前の場合は、先に「バックアップ」でデータを書き出し、旧版をアンインストールしてから新しい APK をインストールしてください。';

  @override
  String get updateSigGoBackup => '先にバックアップ';

  @override
  String get updatePkgSigUnchecked => '署名を読み取れません';

  @override
  String connectingChannel(String name) {
    return '$name に接続しています';
  }

  @override
  String get updatePkgWhatsNew => 'このバージョンの変更点';

  @override
  String get updatePkgWelcomeHello => '新しいバージョンをインストールしました。';

  @override
  String get updatePkgDeleteTitle => 'インストーラーを残しますか';

  @override
  String get powerSaveOn => '省電モードがオンです';

  @override
  String get powerSaveTurnOff => '省電モードをオフ';

  @override
  String get powerSaveNotice => '画面に表示する';

  @override
  String get msgResend => 'メッセージの再送';

  @override
  String get msgResendTip => '相手から受領通知が来ないときに再送します。';

  @override
  String get msgResendGap => '再送の間隔';

  @override
  String get msgResendTimes => '再送の回数';

  @override
  String msgResendSeconds(String n) {
    return '$n 秒ごと';
  }

  @override
  String msgResendCount(String n) {
    return '$n 回';
  }

  @override
  String msgResendPlan(String gap, String max) {
    return '$gap 秒ごとに再送 · 最大 $max 回';
  }

  @override
  String msgResendWaiting(String s, String done, String max) {
    return '$s 秒後に再送 · 再送済み $done/$max';
  }

  @override
  String msgResendFailed(String max) {
    return '$max 回再送したが受領通知なし';
  }

  @override
  String msgResendOk(String times) {
    return '$times 回の再送で受領通知';
  }

  @override
  String get lowBatteryAsk => 'バッテリー低下時に確認';

  @override
  String get msgResendTapRetry => 'タップで再送';

  @override
  String get msgResendNoLink => '使える回線がないため送れません。';

  @override
  String get msgResendStopped => '再送を中止';

  @override
  String get rigLinkTitle => 'Hamlib（PC専用）';

  @override
  String get rigLinkLead =>
      'rigctld 経由で周波数・モード・PTT を制御します。ローカル rigctld は Windows / Linux / macOS のみ。スマートフォンは同じ LAN 上の PC / Raspberry Pi の rigctld に接続できます。';

  @override
  String get rigConnection => '接続';

  @override
  String get rigAddr => 'アドレス';

  @override
  String get rigAddrHint => 'rigctld が動くホスト';

  @override
  String get rigStatus => '状態';

  @override
  String get rigFreqMhz => '周波数 (MHz)';

  @override
  String get rigMode => 'モード';

  @override
  String get rigControl => '操作';

  @override
  String get rigApply => '無線機に設定';

  @override
  String get rigPttTest => '3 秒送信';

  @override
  String get rigConnectNow => '接続';

  @override
  String get rigTxLink => '送信';

  @override
  String get rigKeyTxTitle => '送信中に PTT を押す';

  @override
  String get rigTxMode => '送信モード';

  @override
  String get rigTxModeKeep => '変更しない';

  @override
  String get rigTxFreq => '送信周波数';

  @override
  String get rigDaemonCard => 'ローカル rigctld（PC専用）';

  @override
  String get rigDesktopOnlyHint =>
      'スマートフォン / タブレットではローカル rigctld を起動できません。下の「接続」に同じ LAN 上の PC / Raspberry Pi を指定してください。上級者は Termux で rigctld を動かし 127.0.0.1 を指定することもできます。';

  @override
  String get rigDaemonSwitch => 'APRSLocus から起動';

  @override
  String get rigDaemonReuse => '既存の rigctld を再利用';

  @override
  String get rigDaemonReuseHint =>
      'ポートに既に rigctld がある場合は、同じ COM ポートを奪い合う二つ目のプロセスを起動せず、それに接続します。他のアプリも同じ TCP ポートへ接続してください。';

  @override
  String get rigDaemonReused => '実行中（既存を再利用）';

  @override
  String get rigDaemonEnableHint =>
      'オンにした場合のみ型番・シリアルポート・ボーレートが必要です。スマートフォン/タブレットでは使えません。';

  @override
  String get rigDaemonModel => '機種番号';

  @override
  String get rigDaemonDevice => 'シリアルポート';

  @override
  String get rigDaemonBaud => 'ボーレート';

  @override
  String get rigDaemonPickModel => '型番を一覧から選ぶ';

  @override
  String get rigDaemonNoModels => '型番一覧を取得できません。rigctld を確認するか、番号を直接入力してください。';

  @override
  String get rigScanPorts => 'シリアルポートを検索';

  @override
  String get rigNoPorts => 'シリアルポートが見つかりません。手動で入力してください。';

  @override
  String get rigDaemonPtt => 'PTT 方法';

  @override
  String get rigAdvanced => '詳細設定（ボーレート / PTT / ポート）';

  @override
  String get rigDaemonLog => 'rigctld ログ';

  @override
  String get rigDaemonLogEmpty => '出力なし';

  @override
  String get rigDaemonState => '実行状態';

  @override
  String get rigDaemonRunning => '実行中';

  @override
  String get rigDaemonStopped => '停止中';

  @override
  String get rigDaemonStarting => '起動中…';

  @override
  String get rigDaemonExe => 'プログラム';

  @override
  String get rigDaemonRestart => 'rigctld を再起動';

  @override
  String get rigDaemonNoBinary =>
      'rigctld が見つかりません。Hamlib を入れるか、上のアドレスを使ってください。';

  @override
  String get rigDaemonNoModel => '先に機種番号を入れてください。';

  @override
  String get rigDaemonInUse =>
      'TCP ポートが占有されていますが、接続テストに失敗しました。占有しているのが rigctld か確認するか、別のポートを選んでください。';

  @override
  String get rigDaemonExited => 'rigctld が起動してすぐ終了しました。機種番号かシリアルポートを確認してください。';

  @override
  String get rigDaemonPortBusy =>
      'シリアルポートが他のプログラムに占有されています（Windows の COM ポートは排他）。WSJT-X / flrig / HRD など、そのポートを使っているプログラムを終了するか、すべてこの rigctld の TCP ポートへ接続してください。';

  @override
  String get rigDaemonTimeout => 'rigctld は動いていますが、ポートに繋がりません。';

  @override
  String get rigDaemonFailed => 'rigctld が起動できません。';

  @override
  String get rigDaemonUnsupported => 'この環境では rigctld を起動できません。';

  @override
  String get rigDaemonPort => 'ポート';

  @override
  String get ossHamlib => 'Hamlib · 無線機制御';

  @override
  String get ossAllLicenses => 'オープンソースライセンス';

  @override
  String get ossView => '表示';

  @override
  String get ossBundledNote =>
      'Windows インストーラには Hamlib の rigctld が同梱されています（GPL-2.0-or-later）。';

  @override
  String get onAirTitle => 'On-Air Friends';

  @override
  String get onAirOff => 'オフ';

  @override
  String get onAirNoFreq => '周波数が未設定';

  @override
  String get onAirNeedServer => 'APRS サーバーに接続してください';

  @override
  String onAirFriendCount(String n) {
    return '$n 局';
  }

  @override
  String get onAirLead => '守聴周波数をビーコンのコメントに載せると、On-Air Friends をオンにしている人に見えます。';

  @override
  String get onAirEnable => 'On-Air Friends をオン';

  @override
  String get onAirFreq => '守聴周波数';

  @override
  String get onAirMode => 'モード';

  @override
  String get onAirExtra => '追加情報';

  @override
  String get onAirExtraHint => 'アンテナ・出力など。空でも可';

  @override
  String get onAirLegacyCompat => '旧版との互換';

  @override
  String get onAirLegacyCompatHint =>
      '旧版の OAF: セグメントも併記し、2.1.5 以前のクライアントでも読めるようにします（コメントは長くなります）。';

  @override
  String get onAirSave => '保存';

  @override
  String get onAirSaved => '保存しました';

  @override
  String get onAirFreqBad => '周波数は 145.500 のように入力';

  @override
  String get onAirFriends => 'オンエアの局';

  @override
  String get onAirEmpty => '30 分以内にオンエアの局はいません。';

  @override
  String get onAirFilterFreq => '周波数で絞り込む';

  @override
  String get onAirFilterAll => 'すべて';

  @override
  String get onAirQso => '交信の約束';

  @override
  String get onAirQsoHint => '交信の約束を一言';

  @override
  String get onAirQsoSend => '送信';

  @override
  String get onAirQsoSent => '送信しました';

  @override
  String get onAirQsoNoLink => 'メッセージのリンクが未接続です。「サーバー」で接続してください。';

  @override
  String get onAirTtlNote => '30 分以内に受信した局だけを表示します。';

  @override
  String get satQso => '衛星 QSO';

  @override
  String get satLead => '星暦を同期して衛星を選ぶと、次のパスがビーコンに付きます。';

  @override
  String get satSync => '星暦を同期';

  @override
  String get satSyncOk => '星暦を更新しました';

  @override
  String get satSyncFail => '星暦を取得できませんでした。後でもう一度';

  @override
  String get satSatellite => '衛星';

  @override
  String get satNextPass => '次のパス';

  @override
  String satPass(String pass, String el) {
    return '$pass · 最大 $el°';
  }

  @override
  String get satNoPass => '24 時間以内にパスなし';

  @override
  String get satNeedSync => '先に星暦を同期';

  @override
  String get satEstimate => 'パス時刻は星暦からの推算で、数分ずれることがあります。';

  @override
  String satFriend(String name, String pass) {
    return '$name $pass';
  }

  @override
  String onAirSameFreq(String n) {
    return '$n 局が同周波';
  }

  @override
  String get mapOnlyOnAir => 'On-Air 友台のみ';

  @override
  String get satAddTle => '衛星を追加';

  @override
  String get satTlePaste => '3 行を貼り付け：名前と 2 行のデータ';

  @override
  String get satTleBad => 'TLE の形式が違います';

  @override
  String get satDelete => '削除';

  @override
  String get satCustom => 'カスタム';

  @override
  String get featureModeTitle => 'モードと機能';

  @override
  String get featureModeDesc => '標準・軽量・簡易・APRS 衛星モードとモジュールの切り替え';

  @override
  String get featureModes => 'モード';

  @override
  String get satMode => 'APRS 衛星モード';

  @override
  String get satModeDesc => 'パス・ドップラー・衛星周波数。RF パスは衛星パス（既定 ARISS）。';

  @override
  String get satModeOpen => '衛星パネルを開く';

  @override
  String get satElevation => '仰角';

  @override
  String get satRange => '距離';

  @override
  String get satRangeRate => '距離変化率';

  @override
  String get satUplink => 'アップリンク';

  @override
  String get satDownlink => 'ダウンリンク';

  @override
  String get satDoppler => 'ドップラー補正';

  @override
  String get satPath => '衛星パス';

  @override
  String get satPathHint =>
      '衛星モードでは TNC / オーディオの RF パスをこの値にします（ISS APRS は ARISS）。';

  @override
  String get satCopyDown => 'ダウンリンクをコピー';

  @override
  String get satUseAsOnAir => '自分の受信周波数にする';

  @override
  String get satAos => '出現';

  @override
  String get satLos => '消失';

  @override
  String get satNoPosition => '位置情報が必要です。';

  @override
  String get satDopplerHint => 'アップリンクは衛星到達時に公称周波数になるよう補正し、ダウンリンクは受信周波数に追従します。';

  @override
  String get satCopied => 'コピーしました';

  @override
  String get satPoint => '衛星を指す';

  @override
  String get satPointHint => '矢印に合わせて端末を回し、仰角の高さまで持ち上げます。';

  @override
  String get satPointNoCompass => 'この端末にはコンパスがないため、相対方向を表示できません。';

  @override
  String get satPointBelow => '衛星は地平線の下です。次のパスを待ってください。';

  @override
  String get satPointTurnRight => '右へ';

  @override
  String get satPointTurnLeft => '左へ';

  @override
  String get satPointAligned => '方向一致';

  @override
  String get satPointElev => '見上げる';

  @override
  String get satPointTarget => '目標方位';

  @override
  String get satMini => 'ミニ窓';

  @override
  String get satMiniOn => 'ミニ窓を表示中 - 他のアプリからもワンタップ送信';

  @override
  String get satMiniOff => 'ミニ窓を閉じました';

  @override
  String get satMiniPermission => 'ミニ窓には「他のアプリの上に重ねて表示」権限が必要です';

  @override
  String get satMiniUnsupported => 'ミニ窓は Android のみ対応';

  @override
  String get satMiniTip =>
      'オンにすると他のアプリの上に小窓が浮かび、パスまでの残り時間・方位/仰角・ドップラー補正した周波数・ワンタップ送信が使えます。';

  @override
  String get satSent => '送信しました';

  @override
  String get satCatalog => '衛星カタログ';

  @override
  String get satPasses => 'パス一覧';

  @override
  String get satFavorites => 'お気に入り';

  @override
  String get satFavHint => 'パス一覧はお気に入りの衛星だけを計算します。☆ で追加できます。';

  @override
  String get satNoFavorites => 'お気に入りがありません。☆ で追加するとパス一覧に表示されます。';

  @override
  String get satFavAprs => 'APRS 衛星をお気に入り';

  @override
  String get sat24h => '24 時間';

  @override
  String get sat48h => '48 時間';

  @override
  String get sat72h => '72 時間';

  @override
  String get satAutoDoppler => 'ドップラー自動補正';

  @override
  String get satAutoDopplerHint =>
      'パス中は 2 秒ごとにドップラー補正したダウンリンクを無線機へ送ります（rigctld 必須）。';

  @override
  String get satTransponders => 'トランスポンダ';

  @override
  String get satNoTransponders =>
      'この衛星の内蔵トランスポンダはありません。アップリンク/ダウンリンクを手入力してください。';

  @override
  String get satApply => '適用';

  @override
  String get satRigOff => '無線機未接続：「無線機制御」で rigctld に接続してください';

  @override
  String get satHeading => '向き';

  @override
  String get satPhonePitch => '端末の仰角';

  @override
  String get satTone => 'トーン';

  @override
  String get satTune => '無線機に合わせる';

  @override
  String get satLinkNeeded => '衛星には TNC / オーディオの RF リンクが必要です（現在はネットワーク）。';

  @override
  String get satAosNow => '衛星が出現しました！';

  @override
  String get satInPass => 'パス中';

  @override
  String get satWaitAos => 'パス待ち';

  @override
  String get satPassOver => 'パス終了';

  @override
  String get onAirModeCustom => 'カスタム';

  @override
  String get onAirModeCustomHint => 'モード（例：FM）';

  @override
  String get onAirModeBad => 'モードは英数字と + / . だけ';

  @override
  String get qsyRequest => 'QSY リクエスト';

  @override
  String get qsySetMine => '自分の受信周波数にする';

  @override
  String get qsySetDone => '受信周波数に設定しました';

  @override
  String get qsyAuto => '相手が自動 QSY を要求（拒否できます）';

  @override
  String get qsyNow => '相手が即時 QSY を要求';

  @override
  String get qsyManual => '相手が手動 QSY を要求';

  @override
  String get oobeAdImport => 'APRSdroid から読み込む';

  @override
  String get oobeAdImportHint =>
      'APRSdroid を使っていましたか？書き出した .aprs ファイルを選ぶと、コールサイン・SSID・passcode・サーバーをまとめて引き継げます。';

  @override
  String get oobeAdImportOk => 'APRSdroid の設定を読み込みました';

  @override
  String get oobeAdImportBad => 'APRSdroid の設定ファイルではありません（.aprs ファイルを選んでください）';

  @override
  String get oobeAdImportRead => 'ファイルを読み込めませんでした。もう一度選択してください。';

  @override
  String get oobePasscodeAuto => 'コールサインから passcode を計算';

  @override
  String get oobePasscodeAutoHint =>
      'APRS-IS の passcode はコールサインから公開の規則で計算でき、申請は不要です。受信のみなら空欄（-1）のままで構いません。';

  @override
  String get oobePasscodeAutoDone => 'コールサインに合わせて passcode を入力しました';

  @override
  String get oobeChinaTitle => '中国本土の運用者（任意）';

  @override
  String get oobeChinaDesc =>
      '操作免許をお持ちならここで確認できます。成功すると「無線機」ページに記録され、APRS-IS passcode を自動生成して入力します。証明書がない、または確認しない場合はスキップしてください（空欄＝受信のみ）。';

  @override
  String get oobeChinaVerify => '操作免許を確認';

  @override
  String get oobeChinaConsent => '姓名と証明書番号を今回の照会に送信することに同意します';

  @override
  String get oobeChinaDone => '確認できました。passcode を自動生成して入力しました。';

  @override
  String get oobeChinaOtherCall => '証明書の登録コールサインが入力と異なるため、証明書側を入力しました。';

  @override
  String get oobeChinaNeedCall => '先に上の欄へコールサインを入力してください。';

  @override
  String get settingsSearch => '設定を検索';

  @override
  String get settingsSearchEmpty => '一致する設定がありません';

  @override
  String get settingsResults => '検索結果';

  @override
  String get settingsSectionDaily => '無線機と接続';

  @override
  String get settingsSectionDisplay => '表示とデータ';

  @override
  String get settingsSectionFeatures => '機能';

  @override
  String get settingsSectionSystem => 'システムと更新';

  @override
  String get settingsSectionSupport => 'バックアップとサポート';

  @override
  String get themeDesc => '配色 · アイコン · フォント';

  @override
  String get oobeChinaPrompt =>
      'B コールサインを検出しました。操作免許を確認すると、APRS-IS passcode を自動生成して入力します。';

  @override
  String get oobeChinaVerifyFree => '操作免許を確認（passcode 自動生成）';

  @override
  String get oobeChinaSkipHint => '確認しなくても続行できます。passcode を空欄にすると受信のみになります。';

  @override
  String get oobeChinaNoService =>
      'このビルドには操作免許の照会サービスが設定されていないため、オンライン確認はできません。passcode を空欄（受信のみ）にするか、「無線機」ページで後で再試行してください。';

  @override
  String get settingsLayoutTitle => 'レイアウト';

  @override
  String get settingsLayoutList => 'リスト';

  @override
  String get settingsLayoutClassic => 'クラシックカード';

  @override
  String get cracPasscodeGenerated => 'コールサインから APRS-IS passcode を生成しました';

  @override
  String get settingsContents => '目次';

  @override
  String get msgTxPath => 'メッセージ送信経路';

  @override
  String get msgTxPathTip =>
      'ダイレクトメッセージ、一斉送信、位置照会、ACK はこの経路から送ります。位置/状態ビーコンは上の送信設定に従います。';

  @override
  String get beaconRateSection => '送信頻度';

  @override
  String get beaconContentSection => '送信内容';

  @override
  String get beaconStatusSection => '動作状況';

  @override
  String get chatNew => '新規';

  @override
  String get chatSearchHint => '会話またはコールサインを検索';

  @override
  String get chatNoResult => '一致する会話がありません';

  @override
  String get telemetryWaiting => 'テレメトリを待機中';

  @override
  String get telemetryRawOnly => 'パラメータ定義未受信のため生値を表示';

  @override
  String get telemetryAnalog => 'アナログ';

  @override
  String get telemetryBits => 'デジタル';

  @override
  String get telemetryProject => 'プロジェクト';

  @override
  String get aprsTelemetry => 'テレメトリ';

  @override
  String get startTitle => 'はじめに';

  @override
  String get quickTipsTitle => 'よく使う操作';

  @override
  String get tipMapGestures => '地図：局をタップで詳細、長押しでクイックメッセージ、ピンチでズーム。';

  @override
  String get tipChatGestures => '会話：左スワイプで削除、長押しで管理、右上の＋で新規会話・一斉送信・グループ。';

  @override
  String get tipMessageActions => 'メッセージ：吹き出しを長押しでコピー・翻訳・再送、失敗した吹き出しをタップで再試行。';

  @override
  String get tipCopyRaw => 'パケット / ログ：任意の行を長押しで生フレームをコピー。';

  @override
  String get tipSettingsSearch => '設定：上部の検索、またはサブページ右上の目次で項目へ移動できます。';

  @override
  String get tipBeacon => '位置送信：先に回線を接続して測位し、地図またはメッセージ頁の送信ボタンを押します。';

  @override
  String get chatEmptyHint => '右上の＋で新しい会話を始めるか、左から既存の会話を選びます。';

  @override
  String get chatNoConvHint => '右上の＋から新しい会話・一斉送信・グループを作成できます。';

  @override
  String get codeContributionK10 => 'UV-K10 Pro Bluetooth APRS';

  @override
  String get codeContributionsSource => 'GitHub リポジトリから取得 · オンライン時に自動更新';

  @override
  String get quickTexts => '定型文';

  @override
  String get quickTextsHint => 'タップで即送信、長押しで入力欄に挿入';

  @override
  String get quickTextsEmpty => '定型文がありません。右の「管理」から追加';

  @override
  String get quickTextsManage => '定型文を管理';

  @override
  String get quickTextsAddHint => '定型文を入力（最大 67 文字）';

  @override
  String get miniShowItems => '小窓の表示項目';

  @override
  String get miniShowItemsHint => '小窓に表示する項目を選択。衛星モードではパスまでの残り時間・方位・仰角も表示されます。';

  @override
  String get miniStyle => '小窓のスタイル';

  @override
  String get miniStyleStandard => '標準';

  @override
  String get miniStyleCompact => 'コンパクト';

  @override
  String get miniStyleLarge => '大';

  @override
  String get miniBeaconCountdown => '送信カウントダウン';

  @override
  String get packetLive => 'リアルタイム更新中';

  @override
  String get packetPaused => 'リアルタイム更新を一時停止';

  @override
  String get packetResume => '再開';

  @override
  String get packetCopyFiltered => '絞り込み結果をコピー';

  @override
  String get mapSourcesTitle => '地図データ提供';

  @override
  String get mapSourcesDesc =>
      '地図とタイルは以下のサービスによるものです（ベクター地図はクライアント側で描画）。APRS 局を地図で見られるのはこれらのおかげです。';

  @override
  String get osMapSources => '地図ソース';

  @override
  String get osMapSourcesDesc =>
      'Amap · Tencent · Baidu · Tianditu · OpenStreetMap · CARTO · Esri · OpenTopoMap';

  @override
  String get tncFramingText => '無線機テキスト出力（直接読取）';

  @override
  String get tncFramingTextHint =>
      'TNC ではありません。無線機の PC / GPS ポートが「ヘッダ行 + 情報行」の2行テキストを直接出力し、アプリがそのまま読み取ります（AX.25 も KISS も使いません）。受信専用で、受信したパケットは地図表示とゲートウェイ転送に使えます。';

  @override
  String get onAirTtlMinutes => '時間範囲（分）';

  @override
  String get onAirMaxKm => '距離範囲（km、0 = 無制限）';

  @override
  String get onAirRangeHint => '範囲内の友台のみ表示します。距離は自局の位置で計算し、座標のない友台は距離で絞り込みません。';

  @override
  String get gpsAdaptive => '静止時に間隔を延長';

  @override
  String get gpsAdaptiveHint =>
      '低速・静止時は GPS サンプリングを 5〜15 秒に延ばし、動き出すと上の間隔に戻します。省電力・発熱対策。';

  @override
  String get k10TxSchedule => '計時方法';

  @override
  String get k10TxScheduleFollow => 'アプリのタイマーに従う';

  @override
  String get k10TxScheduleIndependent => '独立タイマー';

  @override
  String get k10TxInterval => '独立間隔（秒）';

  @override
  String get k10TxFollowHint =>
      '追従モード：アプリの自動ビーコン送信時に K10 も RF で 1 フレーム送信します。アプリ自体が RF の場合は重複送信しません。';

  @override
  String get k10TxIndependentHint =>
      '独立モード：K10 は独自の間隔で送信します（アプリの自動送信スイッチに依存しません）。無線機の最短信标間隔は引き続き適用されます。';

  @override
  String get k10TxFollowNeedsApp => '先にホームで「自動送信」をオンにしてください。追従タイマーの元になります。';

  @override
  String get k10TxFollowUseIndependent =>
      'アプリの送信元が既に RF のため、追従モードは重複送信になります。独立タイマーにするか送信元を変更してください。';

  @override
  String get k10TxDuplicateRf =>
      'アプリの「RF ビーコン」がオンのため、K10 の独立タイマーを足すと重複します。先に RF ビーコンをオフにしてください。';

  @override
  String get k10TxMessage => 'メッセージ';

  @override
  String get autoPerf => '自動パフォーマンスモード';

  @override
  String get autoPerfHint =>
      'フレーム落ちが続くと磨砂ガラスとパルスアニメを自動で止め、回復後に戻します。オフにすると現在の見た目を維持します。';

  @override
  String get k10GuideTitle => 'K10 Pro かんたんガイド';

  @override
  String get k10GuideConnect => '無線機を接続';

  @override
  String get k10GuideConnectHint =>
      '無線機の Bluetooth をオンにし、接続中のメーカーアプリを閉じてから、機器ページで K10 Pro を検索して接続します。';

  @override
  String get k10GuidePrepare => '無線メッセージの準備';

  @override
  String get k10GuideReadHint =>
      '無線機の Bluetooth をオンにし、アプリで接続して「無線機から読み取る」をタップします。データケーブルを使う場合は、無線機を USB 書き込みモードにします。';

  @override
  String get k10GuideCallCompare => 'コールサイン（アプリ / 無線機）';

  @override
  String get k10GuideReceiveHint =>
      '使用する APRS チャンネルで APRS 受信を有効にし、リンク構成画面で受信数を確認します。リアルタイムの送受信には Bluetooth、設定と履歴には USB を使えます。';

  @override
  String get k10GuideSeparateCalls =>
      'RF では無線機のコールサインと SSID、APRS-IS ではアプリのログインコールサインを使います。相手には無線機の完全なコールサイン宛てに返信してもらってください。';

  @override
  String get k10GuideBeaconTitle => '位置とビーコンを送信';

  @override
  String get k10GuideBeaconRadio =>
      '無線機の GPS を使う場合は測位を待ちます。固定ビーコンには緯度・経度・高度を入力します。スマートフォンの位置は Bluetooth で同期できます。無線機で自動送信する場合は無線機で間隔を設定します。';

  @override
  String get k10GuideBeaconApp =>
      'アプリで送信を制御する場合は無線機の定時ビーコンを 0 にして、アプリのタイマーを選びます。手動で送って受信を確認してから自動送信を有効にします。';

  @override
  String get k10GuideHistoryHint =>
      '受信箱、送信済み、またはビーコンとレポートを選び、無線機を読み取ります。Bluetooth または USB で取得でき、保存した履歴はオフラインで確認できます。';

  @override
  String get k10GuideRelayHint =>
      '同じ RF チャンネルで中継する場合はオフラインデジピーターを使います。アプリで ACK を返す場合は無線機の自動応答を切り、オフラインメッセージ ACK を有効にします。';

  @override
  String get k10GuideGateHint =>
      '受信した RF パケットを認証済み APRS-IS に送る場合は片方向 iGate を使います。インターネットから近くの局へメッセージを転送する場合は双方向 iGate を選び、デバイス画面の承認手順に従います。';

  @override
  String get k10GuideEnableHint =>
      'この接続中、通常のメッセージは K10 Pro で送信します。位置情報は位置設定で選んだ経路を使います。';

  @override
  String get k10GuideTest => 'テストメッセージを送信';

  @override
  String get k10GuideTestHint =>
      '両方の無線機で同じ APRS 周波数を使い、相手側で APRS 受信をオンにします。メッセージ画面で完全なコールサインと SSID を入力し、hello など短い文を送ります。';

  @override
  String get k10GuidePreamble =>
      '無線機の APRS プリアンブルを確認してください。初回は 300 ms を目安にします。';

  @override
  String get k10GuideNativeReply => 'アプリの受領確認を有効にする前に、無線機の自動返信をオフにしてください。';

  @override
  String get k10GuideHeader => '無線機の APRS 設定にあるコールサイン、宛先、パスを確認してください。';

  @override
  String get k10GuideUnavailable => '無線送信は利用できません。機器ページの状態を確認してください。';

  @override
  String get k10AdvancedTitle => '送信・中継・ゲートウェイの詳細';

  @override
  String get k10SmsEnable => 'この接続で無線メッセージを有効にする';

  @override
  String get k10SmsRoute => 'K10 Pro の無線で送信';

  @override
  String get k10SmsReady => '無線メッセージを送信できます';

  @override
  String get k10SmsSetupHint => 'ガイドを開いて接続と無線メッセージの設定を確認してください。';

  @override
  String get k10SmsBytesHint => '無線メッセージにはバイト数の上限があります。本文または中継パスを短くしてください。';

  @override
  String get k10SmsInvalid => '宛先の完全なコールサインとメッセージ形式を確認してください。';

  @override
  String get k10SmsQueued => '無線送信待ち';

  @override
  String get k10SmsAck => '相手から受領確認を受信';

  @override
  String get k10SmsRouteChanged => '送信経路が変わりました。確認してから再送信してください。';

  @override
  String get k10TopoTitle => 'K10 Pro 接続図';

  @override
  String get k10TopoBle => 'Bluetooth 接続済み';

  @override
  String get k10TopoUsb => 'USB 接続済み · 設定と履歴';

  @override
  String get k10TopoRf => '近くの無線局';

  @override
  String get k10TopoReceiving => 'リアルタイム受信可能';

  @override
  String get k10TopoActivity => '送受信の状況';

  @override
  String get k10TopoRx => '受信したネイティブパケット';

  @override
  String get k10TopoTx => '無線機が受け付けた送信';

  @override
  String get k10TopoQueue => '送信待ち';

  @override
  String get k10TopoSubmitting => '無線機に送信を依頼中';

  @override
  String get k10TopoLastSms => '最新の無線メッセージ';

  @override
  String get k10InteropTitle => 'K10 連携';

  @override
  String get k10InteropMode => 'ビーコン送信の主体';

  @override
  String get k10ModeRadio => '無線機が送信（推奨）';

  @override
  String get k10ModeApp => 'アプリ計時（実験）';

  @override
  String get k10AutoFeed => '位置を自動同期';

  @override
  String get k10AutoFeedHint =>
      '接続中は 30 秒ごとにスマホの位置を無線機へ書き込みます（無線機の画面に表示）。ビーコンは無線機自身の周期で送信します。';

  @override
  String get k10AppModeHint =>
      'アプリが送信時刻を決めてパケットを作り、K10 が送信します。無線機の定時ビーコン間隔は 0 に設定してください。';

  @override
  String get rfRelayTitle => 'RF 中継と受信確認';

  @override
  String get rfRelayHint =>
      'TNC、音声/WLAN、K10 は中継ルールを共有します。RF リンクを一つ選択してください。ダウンリンクは既存の双方向 iGate 設定を使用し、切断後は中継を再度有効にします。';

  @override
  String get rfK10Arm => '今回の接続で共通中継と iGate を許可';

  @override
  String get rfK10Hint =>
      'K10 の中継にはアプリモードと読み取った無線機の設定が必要です。定時ビーコンを 0 にして、承認手順に従ってください。';

  @override
  String get k10RfExtensionsHint =>
      'RF 拡張は今回の接続で有効です。インターネットから RF への転送には全体の双方向 iGate が必要で、RF では無線機のコールサインを使います。デジピーターは元の AX.25 フレームを使います。';

  @override
  String get k10RfDigi => 'デジピーター（RF → RF）';

  @override
  String get k10RfWideLimit => 'WIDE の最大クラス n';

  @override
  String get k10RfWideHint =>
      '既定は WIDE1-1 のみです。WIDE2〜WIDE7 も選択できますが、チャネル混雑を避けるため地域の APRS 中継計画に従って設定してください。';

  @override
  String get k10RfGate => 'iGate ダウンリンク（APRS-IS → RF）';

  @override
  String get k10RfAllowlist => '位置ビーコンの許可コールサイン（カンマ区切り、確定で適用）';

  @override
  String get k10RfAutoAck => 'RF 自動 ACK';

  @override
  String get k10RfBeaconFeedback => 'RF ビーコン受信確認';

  @override
  String get k10RfWaitIngress => 'RF ゲートウェイの受信を待っています（120 秒）';

  @override
  String get k10RfIngress => 'RF ゲートウェイでの受信を検出';

  @override
  String get k10RfNoIngress => 'RF ゲートウェイからの受信確認なし（送信失敗とは限りません）';

  @override
  String get k10RfWaitAck => 'メッセージ ACK を待っています（5 分）';

  @override
  String get k10RfAck => 'メッセージ ACK を受信';

  @override
  String get k10RfRej => 'メッセージ REJ を受信';

  @override
  String get k10RfNoAck => 'ACK 未確認（配信失敗とは限りません）';

  @override
  String get k10RfTxAccepted => 'リンクが送信要求を受理しました（配信確認ではありません）';

  @override
  String get k10RfTxUnconfirmed => '送信未確認。無線機と接続を確認してください';

  @override
  String get rfDigiConfirmTitle => 'RF 中継を有効にしますか？';

  @override
  String get rfDigiConfirmBody =>
      '他局のパケットをそのまま RF で中継し、ローカルチャンネルを占有します。法令と免許の範囲内か確認してください。この接続のみ有効です。';

  @override
  String get rfForwardCallsHint => '例: N0CALL, BG7LZQ-9（空 = ダウンリンクビーコンなし）';

  @override
  String get rfBlockMode => '先に「アプリ計時」へ切り替え';

  @override
  String get rfBlockLink => '先に無線機へ接続';

  @override
  String get rfBlockConsent => '「RF 送信」の同意がありません';

  @override
  String get rfBlockNoSnapshot => '先に APRS 設定で設定を読み込む';

  @override
  String get rfBlockFirmware => '中国語版 8.01.49 以降の 8.01 系列または英語版 8.02 系列が必要です';

  @override
  String get rfBlockStale => '設定が古いので再読み込み';

  @override
  String get rfBlockInterval => '無線機の定時ビーコンを 0 に設定';

  @override
  String get rfBlockCall => '無線機に有効なコールサインと SSID を設定してください';

  @override
  String get rfBlockUncertain =>
      '無線機の送信応答がタイムアウトしました。APRS 設定を再読み込みして接続を確認してください。';

  @override
  String get clockMode => 'クロックモード';

  @override
  String get clockModeDesc => '横向き表示：コールサイン・UTC・伝搬';

  @override
  String get clockLayout => 'レイアウト';

  @override
  String get clockLayoutClassic => 'クラシック2列';

  @override
  String get clockLayoutMinimal => 'ミニマル大時計';

  @override
  String get clockLayoutRetro => 'レトロパネル';

  @override
  String get clockStyle => 'スタイル';

  @override
  String get clockStyleDark => 'ディープスペース';

  @override
  String get clockStyleAmber => 'アンバー';

  @override
  String get clockShowSeconds => '秒を表示';

  @override
  String get clockShowLocal => 'ローカル時刻';

  @override
  String get clockShowDate => '日付を表示';

  @override
  String get clockShowGrid => 'グリッドを表示';

  @override
  String get clockShowBands => 'バンド状況を表示';

  @override
  String get clockShowStats => '受信統計を表示';

  @override
  String get clockApply => '適用';

  @override
  String get clockLayoutHamclock => 'HamClock ボード';

  @override
  String get clockBoardMode => 'ボードモード';

  @override
  String get clockBoardStandard => '標準';

  @override
  String get clockBoardContest => 'コンテスト';

  @override
  String get clockBoardPropagation => '伝搬';

  @override
  String get viewOnAprsTv => 'APRS.tv で見る';

  @override
  String get viewOnOtherMaps => '他の地図で見る';

  @override
  String get mapGoogle => 'Google マップ';

  @override
  String get mapOsm => 'OpenStreetMap';

  @override
  String get mapAmap => '高徳マップ';

  @override
  String get mapBaidu => '百度マップ';

  @override
  String get featureLight => '軽量モード';

  @override
  String get featureLightDesc =>
      '地図を常時表示したまま、タブだけの簡易構成。ドラッグ式パネル・浮層・フローティングナビはありません。';

  @override
  String get featureLightBlocks =>
      '軽量モードではモジュールはオフです。標準またはクラシックモードに戻してから選んでください。';

  @override
  String get mapTools => '地図ツール';

  @override
  String get trackGroup => '追跡グループ';

  @override
  String get onAirShowFriends => 'On-Air Friends を表示';

  @override
  String get onAirShowFriendsHint =>
      'オフにすると地図上の On-Air Friends 行だけを隠します。守聴・送信設定は変わりません。';

  @override
  String get aprsStatusInterval => 'ステータスパケット送信間隔';

  @override
  String get aprsStatusIntervalHint =>
      '0 = 接続後に再送しない。接続時の登録ステータスパケット（バージョンとプラットフォーム）は送信されます。';

  @override
  String get stationSourceFilter => 'データソース';

  @override
  String get stationTimeRange => '時間範囲';

  @override
  String get boxProtocolTitle => 'BOX プロトコル文書';

  @override
  String get boxProtocolHint => 'シリアル / Bluetooth 行プロトコル：コマンド、設定キー、イベント、例';

  @override
  String get boxProtocolOpen => 'プロトコル文書を開く';

  @override
  String get propagationLayer => '伝播予測';

  @override
  String get propagationGrayline => 'グレーライン';

  @override
  String get k10SetupChoose => '無線機で何をしますか？';

  @override
  String get k10SetupAllFeatures => '全機能 · メッセージ・中継・ビーコン';

  @override
  String get k10SetupFirstSteps =>
      '無線機の Bluetooth をオンにして K10 Pro に接続し、両方の無線機を同じ APRS 周波数に設定します。設定のプレビューを確認して適用し、必要に応じて再接続を待ちます。相手の完全なコールサインにテストメッセージを送り、リンク構成で受信、送信待ち、応答を確認します。';

  @override
  String get k10SetupHowItWorks => '各機能の使い方';

  @override
  String get k10TopoReady => '使用可能';

  @override
  String get k10SetupAllFeaturesHint =>
      '無線メッセージの送受信、自動応答、デジピーター、手動の位置ビーコンを併用できます。中継には現在のパス設定が適用されます。定期ビーコンと双方向 iGate は個別に有効にできます。';

  @override
  String get k10SetupReceive => '近くの局を見る';

  @override
  String get k10SetupMessages => 'スマホから無線メッセージを送る';

  @override
  String get k10SetupRadioBeacon => '無線機から位置を自動送信する';

  @override
  String get k10SetupAppBeacon => 'アプリから位置を送信する';

  @override
  String get k10SetupDigi => 'オフラインでパケットを中継する';

  @override
  String get k10SetupAck => '無線メッセージに自動応答する';

  @override
  String get k10SetupReceiveGate => '一方向ゲートウェイ · 無線からインターネットへ';

  @override
  String get k10SetupTwoWay => '双方向ゲートウェイ · 近隣局への配信あり';

  @override
  String get k10SetupUsb => 'USB 設定と履歴';

  @override
  String get k10SetupConfigure => 'このモードを設定';

  @override
  String get k10SetupReview => '設定変更を確認';

  @override
  String k10SetupTakeover(String source) {
    return '中継とゲートウェイで共用する無線機を $source から K10 Pro に切り替えます。';
  }

  @override
  String get k10SetupRestartHint =>
      '無線機を再起動します。Bluetooth が再接続され、設定の確認が終わるまで電源を入れておいてください。';

  @override
  String get k10SetupNoWrite => 'アプリ側の設定だけを適用します。無線機は接続したままで構いません。';

  @override
  String get k10SetupConnectionHint =>
      '無線機の Bluetooth をオンにし、接続中ならメーカーアプリを閉じます。検索して現在の名前で無線機を選択してください。';

  @override
  String get k10SetupBluetoothPermission =>
      'APRSLocus に Bluetooth デバイスの検索と接続を許可してください。';

  @override
  String get k10SetupNetworkHint =>
      '検証済みの APRS-IS ログインが必要です。接続設定にサーバーとログイン情報を入力して接続し、検証を待ちます。';

  @override
  String get k10SetupWaiting => '無線機の再起動後に Bluetooth が再接続されるのを待っています…';

  @override
  String get k10SetupVerifying => '無線機の設定を再読み込みしています…';

  @override
  String get k10SetupReconnectFailed =>
      '設定を書き込みましたが、Bluetooth の再接続がタイムアウトしました。無線機がホーム画面に戻ったら再接続して確認してください。';

  @override
  String get k10SetupVerifyFailed =>
      '無線機に再起動を要求しましたが、設定を確認できませんでした。Bluetooth 接続を確認して「無線機から読み取る」をタップしてください。';

  @override
  String get k10SetupConsent => '必要な利用同意を完了してから設定を適用してください。';

  @override
  String get k10SetupIdentity => '無線機のコールサインと SSID';

  @override
  String get k10SetupIdentityHint =>
      '空欄にすると無線機に保存されている値を使います。コールサインと SSID（0〜15）は別々に入力してください。';

  @override
  String get k10SetupUseStoredFix => '無線機に保存済みの固定位置を使う';

  @override
  String get k10SetupApplied => '設定を適用しました。リンク構成で接続状態とパケット数を確認できます。';

  @override
  String get k10SetupLive => '設定済みの経路';

  @override
  String get k10SetupPreview => '経路プレビュー';

  @override
  String get k10SetupManual => '手動で送信';

  @override
  String get k10SetupSendBeacon => '位置ビーコンを 1 回送信';

  @override
  String get k10SetupAppBeaconHint =>
      'アプリの現在地を無線機から送信します。手動送信かアプリのタイマーを選べます。無線機側のビーコンタイマーはオフになります。';

  @override
  String get k10SetupDigiHint =>
      '同じ APRS 周波数で中継対象のパケットを再送します。送信局には WIDE1-1 などの経路が必要です。Bluetooth 接続を維持してください。';

  @override
  String get k10SetupAckHint =>
      '無線機の完全なコールサイン宛ての ID 付きメッセージに ACK を返します。無線機内蔵の自動返信はオフになります。';

  @override
  String get k10SetupReceiveGateHint =>
      '無線機で受信した対象パケットを検証済みの APRS-IS 接続でアップロードします。';

  @override
  String get k10SetupTwoWayHint =>
      '対象の無線パケットをアップロードします。既存のゲートウェイルールを満たすインターネットのメッセージを、最近受信した近隣局に送信できます。';

  @override
  String get k10SetupReplacesRoles =>
      'K10 Pro を選んだ用途に切り替え、以前に引き継いだアプリの経路を元に戻します。';

  @override
  String get k10SetupGateShared => '接続中の他の無線リンクも既存のゲートウェイルールに従ってアップロードできます。';
  @override
  String get gpsDebug => "GPS デバッグ";

  @override
  String get gpsDebugDesc => "生の測位とフィルタ判定を記録し、位置ずれや測位不能の調査に使います";

  @override
  String get gpsDebugRecord => "詳細データを記録";

  @override
  String get gpsDebugHint => "オンにすると、各生測位・状態変化・粗位置・ジャンプ・静止判定の結果を記録します。最大 2,000 件、今回の起動中のみ有効で、コピーして書き出せます。";

  @override
  String get gpsDebugOpen => "GPS デバッグ記録を開く";

  @override
  String get gpsDebugTitle => "GPS デバッグ記録";

  @override
  String get gpsDebugLive => "現在の測位状態";

  @override
  String get gpsDebugService => "測位サービス";

  @override
  String get gpsDebugRunning => "実行中";

  @override
  String get gpsDebugStopped => "停止中";

  @override
  String gpsDebugCounts(String raw, String accepted, String ignored, String track) => "生 $raw · 採用 $accepted · 除外 $ignored · 軌跡 $track";

  @override
  String get gpsDebugEmpty => "記録はまだありません。上のスイッチを入れて測位を待つか、アプリの切り替えや測位サービスの確認をお試しください。";

  @override
  String get gpsDebugOff => "記録はオフです。上のスイッチを入れると開始します。";

  @override
  String get gpsDebugCheck => "測位サービスを確認";

  @override
  String get gpsDebugPrivacy => "この端末のメモリ内にのみ記録し、アップロードやデータベースへの保存は行いません。スイッチを切ると記録を停止し、ログを消去するかアプリを終了すると削除されます。緯度経度・精度・速度・衛星数などを含むため、コピーや共有の前に受け取り先をご確認ください。";

  @override
  String get beaconIncludePressure => "気圧";

  @override
  String get beaconPressureHint => "Android の気圧計の読み（hPa）。オンにするとビーコン備考に BARO=1013.2hPa を追加します。気圧計がない、または未取得なら送りません。";

  @override
  String get themePresetNewYear => "新年";

  @override
  String get propSectionTitle => "追加レイヤー";

  @override
  String get propVhfLayer => "VHF/UHF 伝搬";

  @override
  String get propHfLayer => "HF グレーライン";

  @override
  String get propModeRx => "受信";

  @override
  String get propModeTx => "送信";

  @override
  String get propLegendRxTitle => "必要相手出力";

  @override
  String get propLegendTxTitle => "受信マージン";

  @override
  String get propLegendHfTitle => "HF 伝搬";

  @override
  String get propConfigTitle => "伝搬パラメータ";

  @override
  String get propTxPower => "送信出力";

  @override
  String get propRxTiers => "受信出力区分 (W)";

  @override
  String get propTabBasic => "基本";

  @override
  String get propTabAdvanced => "詳細";

  @override
  String get propFrequency => "周波数 (MHz)";

  @override
  String get propTxHeight => "自局アンテナ高 (m)";

  @override
  String get propRxHeight => "相手アンテナ高 (m)";

  @override
  String get propTxGain => "自局利得 (dBi)";

  @override
  String get propRxGain => "相手利得 (dBi)";

  @override
  String get propCableLoss => "給電線損失 (dB)";

  @override
  String get propRxSensitivity => "受信感度 (dBm)";

  @override
  String get propNoiseEnv => "環境ノイズ";

  @override
  String get propNoiseQuietRural => "静寂農村";

  @override
  String get propNoiseRural => "農村";

  @override
  String get propNoiseSuburban => "郊外";

  @override
  String get propNoiseUrban => "都市";

  @override
  String get propRadius => "予測半径";

  @override
  String get propOpacity => "不透明度";

  @override
  String get propPalette => "配色";

  @override
  String get propPaletteStandard => "標準";

  @override
  String get propPaletteColorblind => "色覚対応";

  @override
  String get propResetDefaults => "初期化";

  @override
  String get propTropoSub => "亜屈折";

  @override
  String get propTropoStd => "標準大気";

  @override
  String get propTropoSuper => "超屈折";

  @override
  String get propTropoDuct => "ダクト";

  @override
  String get propWeatherStdHint => "気象なし・標準大気";

  @override
  String get propErrDemOffline => "オフライン標高なし";

  @override
  String get propErrDemLoad => "標高取得失敗";

  @override
  String get propRetry => "再試行";

  @override
  String get propInspectLoss => "損失";

  @override
  String get propInspectRx => "レベル";

  @override
  String get propInspectReqTx => "必要TX";

  @override
  String get propApply => "適用";
  @override
  String get propAntennaLength => 'アンテナ長 (cm)';
  @override
  String get propStationElevation => '設置標高 (m)';
  @override
  String get propAuto => '自動';
  @override
  String get propElevSourceGps => 'GPS';
  @override
  String get propElevSourceDem => 'DEM';

  @override
  String get propInvalidRange => "範囲外の値";

  @override
  String get propInvalidTiers => "区分は昇順が必要";

}
