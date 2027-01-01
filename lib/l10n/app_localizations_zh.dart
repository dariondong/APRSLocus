// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appName => 'APRSlocus';

  @override
  String get ok => '确定';

  @override
  String get cancel => '取消';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get confirm => '确认';

  @override
  String get back => '返回';

  @override
  String get next => '下一步';

  @override
  String get finish => '完成并连接';

  @override
  String get previous => '上一步';

  @override
  String get search => '搜索';

  @override
  String get settings => '设置';

  @override
  String get greetMorning => '早上好，';

  @override
  String get greetNoon => '中午好，';

  @override
  String get greetAfternoon => '下午好，';

  @override
  String get greetEvening => '晚上好，';

  @override
  String get greetNight => '夜深了，';

  @override
  String get about => '关于';

  @override
  String get logout => '退出';

  @override
  String get retry => '重试';

  @override
  String get all => '全部';

  @override
  String get online => '在线';

  @override
  String get offline => '离线';

  @override
  String get moving => '移动';

  @override
  String get emergency => '紧急';

  @override
  String get fixed => '固定';

  @override
  String get infrastructure => '中继';

  @override
  String get weather => '气象';

  @override
  String get fmo => 'FMO';

  @override
  String get mobile => '车载';

  @override
  String get favorite => '收藏';

  @override
  String get grid => '网格';

  @override
  String get callsign => '呼号';

  @override
  String get speed => '速度';

  @override
  String get altitude => '高度';

  @override
  String get course => '航向';

  @override
  String get distance => '距离';

  @override
  String get bearing => '方位角';

  @override
  String get lastSeen => '最近活跃';

  @override
  String get latitude => '纬度';

  @override
  String get longitude => '经度';

  @override
  String get station => '台站';

  @override
  String get stations => '台站';

  @override
  String get messages => '消息';

  @override
  String get packets => '数据包';

  @override
  String get map => '地图';

  @override
  String get home => '首页';

  @override
  String get connection => '连接';

  @override
  String get connected => '已连接';

  @override
  String get disconnected => '未连接';

  @override
  String get connecting => '连接中';

  @override
  String get reconnect => '重新连接';

  @override
  String get server => '服务器';

  @override
  String get port => '端口';

  @override
  String get passcode => 'Passcode';

  @override
  String get beacon => '位置信标';

  @override
  String get beaconInterval => '上报间隔(秒)';

  @override
  String get nextBeacon => '下次上报';

  @override
  String get beaconsSent => '信标发送次数';

  @override
  String get symCatVehicles => '车辆 / 交通';

  @override
  String get symCatBuildings => '建筑 / 设施';

  @override
  String get symCatNature => '气象 / 自然';

  @override
  String get symCatAirWater => '飞行 / 水域';

  @override
  String get symCatComms => '通信 / 其他';

  @override
  String get homeBadgeLabel => '主页展示徽章';

  @override
  String get homeBadgePickTitle => '选择主页展示徽章';

  @override
  String get homeBadgePickDesc => '在以下已获得的徽章中选一个，作为主页常驻展示';

  @override
  String get simLocationHint => '使用模拟位置，无需 GPS';

  @override
  String get speedTierRules => '速度分档规则';

  @override
  String get restoreDefaults => '恢复默认';

  @override
  String get speedTierDesc => '速度越快上报越频繁；每档可自定义间隔与图标（留空=我的符号）。';

  @override
  String get speedTierShortIntervalWarn => '间隔低于 60 秒会显著增加服务器负载，建议 ≥60 秒。';

  @override
  String get addSpeedTier => '添加速度档';

  @override
  String get maxSpeedTiers => '最多 5 个速度档';

  @override
  String get iconDefaultMySymbol => '图标 · 默认(我的符号)';

  @override
  String iconNamed(String name) {
    return '图标 · $name';
  }

  @override
  String everyNSeconds(String sec) {
    return '每 $sec 秒';
  }

  @override
  String get tierIdleTitle => '编辑 · 静止/低速档';

  @override
  String get tierSpeedTitle => '编辑 · 速度档';

  @override
  String get minSpeedKmh => '最低速度 (km/h)';

  @override
  String get intervalSeconds => '上报间隔 (秒)';

  @override
  String get idleTierDesc => '低于第一移动档的速度都按此档上报';

  @override
  String get intervalLabel => '间隔';

  @override
  String get unitSeconds => '秒';

  @override
  String get pickBeaconIconDesc => '选择信标图标 ·「默认」= 沿用我的符号';

  @override
  String get defaultLabel => '默认';

  @override
  String get deleteThisTier => '删除此档';

  @override
  String get idleTierNotDeletable => '静止档不可删除';

  @override
  String get errMinSpeedInt => '最低速度需为 ≥1 的整数';

  @override
  String get errIntervalInt => '上报间隔需为 ≥5 秒的整数';

  @override
  String get errTierDuplicate => '该速度档已存在，速度值需互不相同';

  @override
  String get wsUrlOptional => 'WebSocket URL(可选)';

  @override
  String get countryUnrestricted => '未选择国家/地区 · 不做限制（接收全部台站）';

  @override
  String get weatherWidget => '天气组件';

  @override
  String get groupChatLabel => '群聊';

  @override
  String nItems(String n) {
    return '$n 个';
  }

  @override
  String nMessages(String n) {
    return '$n 条';
  }

  @override
  String confirmDeleteMessages(String n) {
    return '确定要删除全部 $n 条聊天记录吗？此操作不可恢复。';
  }

  @override
  String get weatherSimFollowLive => '跟随实时';

  @override
  String get wxClear => '晴';

  @override
  String get wxCloudy => '多云';

  @override
  String get wxOvercast => '阴';

  @override
  String get wxLightRain => '小雨';

  @override
  String get wxModerateRain => '中雨';

  @override
  String get wxHeavyRain => '大雨';

  @override
  String get wxStormRain => '暴雨';

  @override
  String get wxThunder => '雷阵雨';

  @override
  String get wxSnow => '雪';

  @override
  String get wxFog => '雾';

  @override
  String get weatherSimTitle => '天气模拟（预览背景/特效/建议）';

  @override
  String get weatherSimDesc => '选择后点顶栏天气胶囊预览；「跟随实时」恢复真实天气';

  @override
  String get restartWizardConfirm =>
      '将重新进入首次启动向导，可重新设置呼号、接收地区等。\\n当前设置不会丢失，完成向导后继续使用。';

  @override
  String get restartWizardButton => '重新运行';

  @override
  String get pasteAprsPacketHint =>
      '粘贴原始 APRS 包，如：\\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>测试台';

  @override
  String beaconsSentCount(String n) {
    return '$n 次';
  }

  @override
  String get myBadgesAndAchievements => '我的徽章与成就';

  @override
  String get quitApp => '退出应用';

  @override
  String get quitAppDesc => '退出后 APRSlocus 将停止定位上报与后台接收，并结束进程。';

  @override
  String get symCar => '汽车';

  @override
  String get openInBrowser => '在浏览器打开';

  @override
  String get badgeWall => '徽章墙';

  @override
  String get achievementWall => '成就墙';

  @override
  String get mapTypeCartoPositron => 'Carto Positron(浅色矢量)';

  @override
  String get mapTypeCarto => 'Carto 浅色';

  @override
  String get mapTypeCartoDark => 'Carto 深色';

  @override
  String get mapTypeCartoVoyager => 'Carto 航行者';

  @override
  String get mapTypeOsm => 'OSM 标准';

  @override
  String get mapTypeOsmHot => 'OSM 人道';

  @override
  String get mapTypeOpenTopo => 'OpenTopo 地形';

  @override
  String get terrainGroup => '地形';

  @override
  String get mapTypeEsriTopo => 'Esri 地形(等高线)';

  @override
  String get mapTypeEsriRelief => 'Esri 地形浮雕';

  @override
  String get mapTypeEsriHillshade => 'Esri 山体阴影';

  @override
  String get tiandituGroup => '天地图';

  @override
  String get mapTypeTianditu => '天地图 矢量';

  @override
  String get mapTypeTiandituImg => '天地图 影像';

  @override
  String get mapTypeTiandituTer => '天地图 地形';

  @override
  String get mapTypeEsriStreet => 'Esri 街道';

  @override
  String get mapTypeEsriSat => 'Esri 影像';

  @override
  String get simulatedKeepAlive => '模拟位置 · 后台保活';

  @override
  String get symCatEmergency => '应急救援';

  @override
  String get symSmallAircraft => '小型飞机';

  @override
  String myPositionSet(String grid) {
    return '已设置我的位置，网格 $grid';
  }

  @override
  String get tierIdleShort => '静止/低速';

  @override
  String get symHouse => '房屋';

  @override
  String get symPerson => '人';

  @override
  String get symTruck => '卡车';

  @override
  String get symBicycle => '自行车';

  @override
  String get symRv => '房车';

  @override
  String get symWxStation => '气象站';

  @override
  String get symPolice => '警局';

  @override
  String get symMotorcycle => '摩托';

  @override
  String get symSemi => '半挂车';

  @override
  String get symVan => '面包车';

  @override
  String get symJeep => '吉普';

  @override
  String get symBus => '公交';

  @override
  String get symTruckStop => '卡车停靠';

  @override
  String get symTrain => '火车';

  @override
  String get symFireTruck => '消防车';

  @override
  String get symPoliceCar => '警车';

  @override
  String get symSnowmobile => '雪地摩托';

  @override
  String get symYagi => '八木屋';

  @override
  String get symHospital => '医院';

  @override
  String get symAmbulance => '救护车';

  @override
  String get symFireStation => '消防站';

  @override
  String get symSchool => '学校';

  @override
  String get symMotel => '旅馆';

  @override
  String get symHotel => '酒店';

  @override
  String get symLaptop => '笔记本';

  @override
  String get symPostOffice => '邮局';

  @override
  String get symWeather => '气象';

  @override
  String get symWater => '供水站';

  @override
  String get symHurricane => '飓风';

  @override
  String get symHorse => '骑马';

  @override
  String get symDog => '狗';

  @override
  String get symCamping => '露营';

  @override
  String get symShelter => '避难所';

  @override
  String get symRedCross => '红十字';

  @override
  String get symFireAlarm => '火警';

  @override
  String get symEmergCenter => '应急中心';

  @override
  String get symCmdCenter => '指挥中心';

  @override
  String get symHandicap => '残障';

  @override
  String get symBigAircraft => '大型飞机';

  @override
  String get symGlider => '滑翔机';

  @override
  String get symBalloon => '气球';

  @override
  String get symShip => '船';

  @override
  String get symSailboat => '帆船';

  @override
  String get symMobileSat => '移动卫星';

  @override
  String get symSatAntenna => '卫星天线';

  @override
  String get symDigi => '数字中继';

  @override
  String get symDigiTower => '中继塔';

  @override
  String get symMicE => 'Mic-E 中继';

  @override
  String get symNode => '节点';

  @override
  String get symDxCluster => 'DX 集群';

  @override
  String get symHfGateway => 'HF 网关';

  @override
  String get symFileServer => '文件服务器';

  @override
  String get symTelephone => '电话';

  @override
  String get symGrid => '网格';

  @override
  String get symXUnix => 'X/Unix';

  @override
  String get symFmoStation => 'FMO 台站';

  @override
  String get filter => '接收范围过滤';

  @override
  String get filterRadius => '过滤半径(km)';

  @override
  String get maxStations => '最大台站数';

  @override
  String get receiveFilter => '接收呼号筛选';

  @override
  String get receiveCountries => '国家/地区';

  @override
  String get receiveOthers => '其他台站';

  @override
  String get darkMode => '深色模式';

  @override
  String get themeColor => '主题颜色';

  @override
  String get language => '语言';

  @override
  String get languageSystem => '跟随系统';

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
  String get languageEs => '西班牙语';

  @override
  String get displaySettings => '显示设置';

  @override
  String get uiScale => '界面缩放';

  @override
  String get reloadUi => '重新加载界面';

  @override
  String get reloadDone => '已重新加载';

  @override
  String get mapType => '地图类型';

  @override
  String get customMapTitle => '自定义地图';

  @override
  String get customMapLibrary => '管理自定义地图';

  @override
  String get customMapImportImages => '批量导入二维码图片';

  @override
  String get customMapLibraryEmpty => '还没有自定义图源。可添加图源、扫码或批量选择图片。';

  @override
  String customMapSkippedImages(int count) {
    return '跳过了 $count 张无法识别的图片。';
  }

  @override
  String customMapImportedCount(int count) {
    return '新增了 $count 个图源。';
  }

  @override
  String get customMapEdit => '配置自定义地图';

  @override
  String get customMapName => '图源名称';

  @override
  String get customMapService => '服务地址（填相对路径时用）';

  @override
  String get customMapTemplate => '瓦片 URL 模板';

  @override
  String get customMapTemplateHint => '填写完整 URL，或填写服务地址和瓦片路径。支持奥维占位符。';

  @override
  String get customMapServerParts => '子域列表或范围（可选）';

  @override
  String get customMapProjection => '投影与坐标';

  @override
  String get customMapMercator => '全球墨卡托（WGS84）';

  @override
  String get customMapChinaMercator => '中国墨卡托（GCJ-02）';

  @override
  String get customMapGeographic => '经纬度（WGS84）';

  @override
  String get customMapTileSize => '瓦片尺寸';

  @override
  String get customMapMaxZoom => '图源最大缩放级别';

  @override
  String get customMapScanQr => '扫描二维码';

  @override
  String get customMapQrImage => '打开二维码图片';

  @override
  String get customMapPasteQr => '粘贴二维码内容';

  @override
  String get customMapScanHint => '将相机对准奥维分享的图源二维码。';

  @override
  String get customMapInvalidQr => '无法导入此二维码。请使用奥维分享的在线自定义地图二维码。';

  @override
  String get customMapUnreadableQrImage =>
      '未能从图片读取二维码。请选择清晰的 PNG 或 JPG 图片（最多 16 MB）。';

  @override
  String get customMapCameraError => '无法打开相机。请检查相机权限，或返回并选择二维码图片。';

  @override
  String get customMapInvalidName => '请输入图源名称。';

  @override
  String get customMapInvalidTemplate =>
      '请输入有效的 HTTP(S) 瓦片地址，并包含缩放级别、列号和行号占位符。';

  @override
  String get customMapInvalidServerParts => '请检查子域列表或范围，例如 a-c 或 1-4。';

  @override
  String get customMapInvalidZoom => '墨卡托支持 0–24 级，经纬度支持 1–24 级。';

  @override
  String get customMapDeleteTitle => '删除这个自定义地图？';

  @override
  String get unit => '单位';

  @override
  String get coordDatum => '坐标基准';

  @override
  String get stationSettings => '电台设置';

  @override
  String get connectionSettings => '连接设置';

  @override
  String get chatSettings => '聊天设置';

  @override
  String get dataSettings => '数据设置';

  @override
  String get advancedSettings => '高级设置';

  @override
  String get sponsors => '赞助与鸣谢';

  @override
  String get sponsorsThanks => '感谢每一位支持者';

  @override
  String get send => '发送';

  @override
  String get receive => '接收';

  @override
  String get clear => '清除';

  @override
  String get copy => '复制';

  @override
  String get copied => '已复制';

  @override
  String get version => '版本';

  @override
  String get location => '定位';

  @override
  String get gpsStatus => 'GPS 状态';

  @override
  String get myLocation => '我的位置';

  @override
  String get track => '轨迹';

  @override
  String get forwardingPath => '转发路径';

  @override
  String get relatedStations => '相关台站';

  @override
  String get openInMap => '在地图查看';

  @override
  String get openInOvital => '在奥维地图打开';

  @override
  String get ovitalOpened => '已在奥维互动地图中定位';

  @override
  String get ovitalFallback =>
      '未能连接奥维：请先在奥维「设置 → 高级」开启 Web 第三方接口（默认端口 57699）；坐标已复制，可粘贴到奥维搜索框。';

  @override
  String get navigate => '导航';

  @override
  String get messageSent => '消息已发送';

  @override
  String get enterMessage => '输入消息';

  @override
  String get noData => '暂无数据';

  @override
  String get searchHint => '搜索呼号 / 类型 / 网格 / 备注…';

  @override
  String get notFound => '未找到台站';

  @override
  String get totalStations => '总数';

  @override
  String get sortBy => '排序';

  @override
  String get sortCall => '呼号';

  @override
  String get sortRecent => '最近';

  @override
  String get sortDistance => '距离';

  @override
  String get sortStatus => '状态';

  @override
  String get typeFilter => '类型筛选';

  @override
  String get aprslocusOnly => 'APRSlocus';

  @override
  String get confirmDelete => '确定要删除吗？';

  @override
  String get confirmRestartOobe =>
      '将重新进入首次启动向导，可重新设置呼号、接收地区等。 当前设置不会丢失，完成向导后继续使用。';

  @override
  String get restartWizard => '重新运行设置向导';

  @override
  String get restartWizardTitle => '重新运行设置向导？';

  @override
  String get oobeFilterTitle => '选择接收地区';

  @override
  String get oobeFilterDesc => '勾选要接收的国家/地区；不勾选则接收全部台站，不做限制';

  @override
  String get oobeWelcomeTitle => '欢迎使用 APRSlocus';

  @override
  String get oobeWelcomeRealMap => '实时地图';

  @override
  String get oobeWelcomeGps => 'GPS 定位上报';

  @override
  String get oobeWelcomeMsg => 'APRS 消息';

  @override
  String get oobeWelcomeIs => '接入 APRS-IS';

  @override
  String get oobeCallTitle => '你的呼号';

  @override
  String get oobeSymbolTitle => '选择台站符号';

  @override
  String get oobeServerTitle => '服务器（可选）';

  @override
  String get weatherData => '气象数据';

  @override
  String get fmoInfo => 'FMO 台站信息';

  @override
  String get aprslocusInfo => 'APRSlocus 信息';

  @override
  String get locationInfo => '位置信息';

  @override
  String get recentPackets => '最近数据包';

  @override
  String get quickActions => '快捷操作';

  @override
  String get copyCoords => '复制坐标';

  @override
  String get copyGrid => '复制网格';

  @override
  String get sender => '发送方';

  @override
  String get time => '时间';

  @override
  String get message => '消息';

  @override
  String get groupChat => '群组';

  @override
  String get newGroup => '新建群组';

  @override
  String get sendTo => '发送至';

  @override
  String get filterRule => '过滤规则';

  @override
  String get saveAndApply => '保存并应用过滤';

  @override
  String get useMyLocation => '用我的位置作为过滤中心';

  @override
  String get noFixYet => '尚未定位，无法获取当前位置';

  @override
  String get invalidCoords => '请输入有效的经纬度和半径';

  @override
  String get filterSaved => '过滤已保存并应用';

  @override
  String get stationsShown => '台站';

  @override
  String get settingsDesc => '电台、定位、链路与数据';

  @override
  String get radioCat => '电台';

  @override
  String get radioCatDesc => '呼号 · SSID · 符号';

  @override
  String get beaconCat => '定位上报';

  @override
  String get beaconCatDesc => 'GPS · 信标 · 手动定位';

  @override
  String get connectionCat => '服务器';

  @override
  String get connectionCatDesc => '两条链路与过滤范围';

  @override
  String get displayCat => '显示';

  @override
  String get displayCatDesc => '坐标 · 主题';

  @override
  String get chatCat => '聊天';

  @override
  String get chatCatDesc => '记录 · 联系人';

  @override
  String get dataCat => '数据';

  @override
  String get dataCatDesc => '清除本地数据';

  @override
  String get advancedCat => '高级';

  @override
  String get advancedCatDesc => '实验室 · 开发者';

  @override
  String get updateCat => '更新';

  @override
  String get updateCatDesc => '检查新版本';

  @override
  String get checkUpdate => '检查更新';

  @override
  String get myStationSettings => '我的电台';

  @override
  String get myStationSettingsDesc => '呼号 · SSID · 符号 · 信标';

  @override
  String get oobeWelcomeDesc => '开始配置你的 APRS 电台';

  @override
  String get oobeCallDesc => '输入你的呼号';

  @override
  String get oobeSymbolDesc => '符号代表台站类型，会随位置信标一起发送';

  @override
  String get oobeServerDesc => '留空即不连服务器，软件只在本地工作。联网时请填写你信任的服务器与端口。';

  @override
  String get wizard => '设置向导';

  @override
  String get setStep => '步骤';

  @override
  String get chooseSymbol => '选择台站符号';

  @override
  String get settingsSubtitle => '地图坐标与显示偏好';

  @override
  String get stationSettingsSubtitle => '呼号、符号与信标';

  @override
  String get connectionSettingsSubtitle => '两条链路可以同时在线，报文两边各收一份。';

  @override
  String get chatSettingsSubtitle => '消息记录与联系人';

  @override
  String get dataSettingsSubtitle => '本地数据管理';

  @override
  String get advancedSettingsSubtitle => '实验室与开发者工具';

  @override
  String get stationListTitle => '台站列表';

  @override
  String get filters => '筛选';

  @override
  String get clearAll => '全部清除';

  @override
  String get statusFilter => '状态';

  @override
  String get typeGroup => '类型';

  @override
  String get appFilter => '软件';

  @override
  String get mapMenu => '地图菜单';

  @override
  String get mapTypeTitle => '地图类型';

  @override
  String get selectMapType => '选择地图类型';

  @override
  String get showTrails => '显示轨迹';

  @override
  String get showStations => '显示台站';

  @override
  String get aboutTitle => '关于';

  @override
  String get aboutSubtitle => 'APRS 客户端 · 定位与地图';

  @override
  String get author => '作者';

  @override
  String get codeContributions => '代码贡献';

  @override
  String get codeContributionI18n => '国际化 / 英文界面';

  @override
  String get codeContributionZhTw => '繁体中文界面';

  @override
  String get icomTitleSubtitle =>
      '局域网直连 Icom 电台（IC-705 / IC-9700 / IC-7610 / IC-905），12 kHz PCM 音频与 CI-V 控制。';

  @override
  String get icomLinkStatusTitle => '电台链路状态';

  @override
  String icomLinkConnected(String model) {
    return '已与 $model 建立局域网直连';
  }

  @override
  String get icomLinkHandshaking => '未连接或正在握手';

  @override
  String icomBindHint(String model) {
    return '开启后，APRS 音频收发数据源将直接绑定至 $model 局域网直连';
  }

  @override
  String get icomLinkPhase => '链路阶段';

  @override
  String get icomRfStats => '射频收发统计';

  @override
  String get icomAudioFmt => '12000 Hz (LPCM 16-bit 单声道)';

  @override
  String get icomProcessing => '处理中...';

  @override
  String get icomDisconnectRadio => '断开电台连接';

  @override
  String icomConnectRadio(String model) {
    return '立即连接 $model';
  }

  @override
  String get icomNetworkTitle => '电台网络参数';

  @override
  String get icomNetworkSubtitle => '选择电台型号预置并配置 IP 与 Network User 凭据';

  @override
  String get icomModelPreset => '电台型号预置';

  @override
  String get icomIpHint => '电台 IP 地址';

  @override
  String get icomUserHint => '电台 Network User 名';

  @override
  String get icomPassHint => '电台 Network User 密码';

  @override
  String get icomCredHint => '提示：用户名和密码必须与电台内部 Network User Setting 完全一致。';

  @override
  String get icomCivTitle => 'CI-V 控制与发射设置';

  @override
  String get icomCivSubtitle => 'PTT 自动控制、前导延时与信标参数';

  @override
  String get icomRfBeaconHint => '是否允许通过电台射频自动周期发射信标（半双工，发射时自动静默监听）。';

  @override
  String get icomTxDelayLabel => '发射前导延迟 (TX Delay, ms)';

  @override
  String get icomCivAddrLabel => '电台 CI-V 地址 (十六进制)';

  @override
  String get icomControllerAddr => '控制器地址';

  @override
  String get icomControllerAddrValue => '0xE0 (默认)';

  @override
  String get icomGuideTitle => '电台设置指引';

  @override
  String get icomGuideSubtitle => '在 Icom 电台上的必要准备步骤';

  @override
  String get icomGuide1Title => '网络连接';

  @override
  String get icomGuide1Body =>
      'IC-705 在 MENU → SET → WLAN Set 里连路由器 Wi-Fi，或开热点给手机直连；IC-9700 / 7610 / 905 可直接接 LAN 口。';

  @override
  String get icomGuide2Title => '添加网络用户';

  @override
  String get icomGuide2Body =>
      '进入 WLAN Set / Network Set → Network User Setting，添加一个用户（设置好用户名与密码），并开启允许连接。';

  @override
  String get icomGuide3Title => '确认 CI-V 地址与端口';

  @override
  String get icomGuide3Body =>
      '进入 MENU → SET → Connectors → CI-V，确认 CI-V Address 与控制端口。';

  @override
  String get icomGuide4Title => '设置模式与频率';

  @override
  String get icomGuide4Body => '将电台对应频段模式设为 FM-D。';

  @override
  String get icomLogTitle => '电台通信诊断日志';

  @override
  String get icomLogSubtitle => '查看 Icom 局域网控制包与 CI-V 通信记录';

  @override
  String get icomLogEmpty => '暂无通信日志';

  @override
  String get icomPhaseOpeningSockets => '正在打开端口…';

  @override
  String get icomPhaseDiscovering => '正在发现电台…';

  @override
  String get icomPhaseAuthenticating => '正在登录电台…';

  @override
  String get icomPhaseNegotiating => '正在协商音频流…';

  @override
  String get icomPhaseOpeningStreams => '正在打开数据流…';

  @override
  String get icomPhaseReady => '已连接（等待音频）';

  @override
  String get icomPhaseReceiving => '已连接（接收中）';

  @override
  String get icomPhaseReconnect => '连接中断，正在重连…';

  @override
  String get icomPhaseFailed => '连接失败';

  @override
  String get icomPhaseUnsupported => '当前平台不支持 IC-705 局域网直连';

  @override
  String icomSwitchTitle(String model) {
    return 'WLAN 电台（$model）';
  }

  @override
  String get icomLanAddr => '电台地址';

  @override
  String icomCardActive(String model) {
    return '当前已启用 $model 局域网直连模式。';
  }

  @override
  String icomConnectingTo(String radio) {
    return '正在连接 $radio';
  }

  @override
  String icomConnectTitle(String radio) {
    return '连接 $radio 电台';
  }

  @override
  String icomConnectingSub(String radio, String tnc) {
    return '正在连接 $radio（$tnc）…';
  }

  @override
  String icomDescHost(String host) {
    return '$host · 局域网直连电台收发与 CI-V 控制';
  }

  @override
  String icomDescRadio(String radio) {
    return '通过局域网直连 $radio 电台收发报文与控制';
  }

  @override
  String get modelIc705Desc => '便携全模式 QRP 电台（内置 Wi-Fi AP / STA）';

  @override
  String get modelIc9700Desc => 'VHF/UHF/1.2GHz 全模式基站（以太网 LAN / Wi-Fi）';

  @override
  String get modelIc7610Desc => 'HF/50MHz 双接收 SDR 基站（以太网 LAN）';

  @override
  String get modelIc905Desc => '144MHz~10GHz 全模式微波电台（以太网 LAN）';

  @override
  String get modelCustomName => '自定义 / 其他 (Custom)';

  @override
  String get modelCustomDesc => '自定义 Icom 电台 CI-V 地址与端口';

  @override
  String get assetWindowsPackage => 'Windows 安装包';

  @override
  String get assetApkPackage => 'APK 安装包';

  @override
  String get honorTagPerseverance => '养生';

  @override
  String get agentMode => '智能体模式';

  @override
  String get agentModeDesc =>
      '开启后屏幕上出现一个 AI 聊天框，可以对话让它帮你改设置、发消息、查台站（需自行配置接口 Key）';

  @override
  String get agentSettings => '智能体设置';

  @override
  String get agentSettingsDesc => '接口地址 / Key / 模型，以及允许智能体执行哪些操作';

  @override
  String get agentEnabled => '启用智能体';

  @override
  String get agentBaseUrl => '接口地址 (Base URL)';

  @override
  String get agentApiKey => '接口 Key (API Key)';

  @override
  String get agentModel => '模型';

  @override
  String get agentPreset => '预设';

  @override
  String get agentPresetCustom => '自定义';

  @override
  String get agentSystemPrompt => '系统提示词（可选）';

  @override
  String get agentAllowSend => '允许发送消息';

  @override
  String get agentAllowSendDesc => '允许智能体代为发送私信、群消息与信标';

  @override
  String get agentAllowSettings => '允许修改设置';

  @override
  String get agentAllowSettingsDesc => '允许智能体修改应用设置（关闭后仅可查看）';

  @override
  String get agentTest => '测试连接';

  @override
  String get agentTesting => '正在测试…';

  @override
  String agentTestOk(String model) {
    return '连接成功：$model';
  }

  @override
  String get agentNeedConfig => '请先填写接口地址、Key 和模型';

  @override
  String get agentChatTitle => '智能体助手';

  @override
  String get agentInputHint => '告诉智能体你想做什么…';

  @override
  String get agentSend => '发送';

  @override
  String get agentClear => '清空对话';

  @override
  String get agentClearConfirm => '确定清空当前对话？';

  @override
  String get agentWelcome =>
      '你好，我是 APRSLocus 的智能体助手。你可以让我帮你改设置、发送消息、查看台站。请先在「智能体设置」里配置接口 Key。';

  @override
  String get agentThinking => '思考中…';

  @override
  String agentError(String msg) {
    return '出错了：$msg';
  }

  @override
  String get agentConfirmTitle => '智能体请求执行操作';

  @override
  String get agentConfirmRun => '允许';

  @override
  String get agentConfirmDeny => '拒绝';

  @override
  String get agentDenied => '已拒绝该操作';

  @override
  String get agentExecuted => '已执行';

  @override
  String get agentToolResult => '工具结果';

  @override
  String get agentStopped => '已停止';

  @override
  String get agentStop => '停止';

  @override
  String get agentOpenSettings => '智能体设置';

  @override
  String get agentNeedsEnable => '请先在实验功能中开启「智能体模式」';

  @override
  String agentToolCalling(String name) {
    return '正在执行：$name';
  }

  @override
  String get agentMinimize => '收起';

  @override
  String get agentApiKeyTip => 'Key 只保存在本机，不会上传到任何 APRSlocus 服务器。';

  @override
  String get agentPresetHint => '快速填充接口与模型';

  @override
  String get agentInterfaceSection => '接口配置';

  @override
  String get agentPermissions => '权限';

  @override
  String get agentMemory => '长期记忆';

  @override
  String get agentMemoryDesc => '让智能体跨对话记住你的偏好与常用信息';

  @override
  String get agentMemoryOn => '启用长期记忆';

  @override
  String get agentMemoryHint => '智能体可自行调用「记住 / 忘记」工具，也可由你直接说「记住…」。记忆只存在本机。';

  @override
  String get agentMemoryEmpty => '暂无记忆。对智能体说「记住…」即可添加。';

  @override
  String get agentMemoryClear => '清空全部记忆';

  @override
  String get agentMemoryClearConfirm => '确定清空全部长期记忆？此操作不可撤销。';

  @override
  String get agentCompress => '对话压缩';

  @override
  String get agentCompressDesc => '历史变长时自动把旧对话折叠成摘要，省上下文';

  @override
  String get agentCompressOn => '启用自动压缩';

  @override
  String get agentCompressHint => '超过约 40 条消息时自动压缩。摘要会保留在系统提示里，最近的对话不受影响。';

  @override
  String get agentCompressNow => '立即压缩';

  @override
  String get agentCompressNothing => '没有可压缩的内容';

  @override
  String get agentCompressDone => '已压缩对话';

  @override
  String get agentAllowNetwork => '允许联网请求';

  @override
  String get agentAllowNetworkDesc =>
      '允许智能体主动发起 HTTP 请求（GET / POST / PUT / DELETE…）。默认关闭；开启后每次请求仍需你确认。';

  @override
  String get agentNoFinalAnswer => '已达到本轮的连续操作次数上限，没能给出结论。再发一句「继续」让它接着做。';

  @override
  String get agentTool_http_request => '发起网络请求';

  @override
  String get agentTool_save_memory => '记住一条信息';

  @override
  String get agentTool_list_memories => '查看记忆';

  @override
  String get agentTool_forget_memory => '忘记一条信息';

  @override
  String get huangyanTitle => '黄岩岛';

  @override
  String get huangyanBadge => '隐藏台站 · 中国固有领土';

  @override
  String get huangyanTagline => '南海中沙群岛东部的环礁，中国固有领土';

  @override
  String get huangyanShort => '中国固有领土 · 南海中沙群岛东部环礁';

  @override
  String get huangyanGrid => 'OL98gd';

  @override
  String get huangyanGeoHead => '地理位置';

  @override
  String get huangyanGeoBody =>
      '黄岩岛（又称民主礁）位于南海中沙群岛东部，是一个呈等腰三角形的大环礁，周长约 55 公里，礁盘面积约 150 平方公里，其中包括长约 15 公里的潟湖。礁缘多数隐没于水下，退潮时可见部分礁块露出海面，是中沙群岛中唯一露出水面的岛礁。';

  @override
  String get huangyanHistoryHead => '历史由来';

  @override
  String get huangyanHistory1 =>
      '中国很早便有关于黄岩岛的历史记载。元代天文学家郭守敬奉旨「四海测验」，1297 年曾在该海域设立观测点；此后历代官方舆图与航海文献均把黄岩岛列入中国版图，海南、广东一带渔民世代在此海域捕鱼作业，并称之为「黄岩」，西方海图后沿称 Scarborough Shoal。';

  @override
  String get huangyanHistory2 =>
      '现代以来，中国政府一直对黄岩岛及其附近海域行使主权和管辖。1983 年，中国地名委员会正式公布标准名称为「黄岩岛」。';

  @override
  String get huangyanHamHead => '业余无线电';

  @override
  String get huangyanHamBody =>
      '在业余无线电领域，黄岩岛以 DXCC 实体呼号前缀 BS7 为人熟知。1995 年，中国与多国爱好者联合发起 BS7H 远征，让这片环礁首次出现在全球广播电台的日志之中，此后被称为「稀有而令人向往」的 DX 目的地。';

  @override
  String get huangyanLegal =>
      '本卡片所引资料仅用于业余无线电科普展示。黄岩岛是中国固有领土，中国对其及其附近海域拥有无可争辩的主权。';

  @override
  String get huangyanTagReef => '珊瑚环礁';

  @override
  String get huangyanTagDxcc => 'DXCC BS7';

  @override
  String get huangyanTagAxis => '中沙群岛';

  @override
  String get huangyanFootNote => '资料整理自公开地理与历史文献，仅供科普参考。';

  @override
  String get huangyanOpen => '打开介绍页';

  @override
  String get agentTabConnection => '连接';

  @override
  String get agentTabPermissions => '权限';

  @override
  String get agentTabAutomation => '自动化';

  @override
  String get agentSystemPromptHint => '留空则使用内置提示';

  @override
  String get agentAlwaysAllow => '始终允许';

  @override
  String get agentAlwaysAllowDesc => '已放行的工具，执行时不再询问。在确认条上点「始终允许」可加入此列表。';

  @override
  String get agentAlwaysAllowEmpty => '暂无。在操作确认条上点「始终允许」即可添加。';

  @override
  String get agentAlwaysAllowClear => '清除全部放行';

  @override
  String get agentAutoReply => '自动回复';

  @override
  String get agentAutoReplyDesc => '收到新消息时让智能体自动回一条（实验）';

  @override
  String get agentAutoReplyOn => '启用自动回复';

  @override
  String get agentAutoReplyHint => '仅回复私聊；受安静时段与冷却限制；需开启「允许发送消息」。';

  @override
  String get agentReplyGroups => '也回复群聊';

  @override
  String get agentReplyGroupsDesc => '群里自动说话风险更大，默认关闭';

  @override
  String get agentQuietHours => '安静时段';

  @override
  String get agentQuietHoursDesc => '形如 23:00-07:00；留空=不限。此时间段内不自动回复。';

  @override
  String get agentTasks => '定时任务';

  @override
  String get agentTasksDesc => '到点让智能体自动跑一段指令';

  @override
  String get agentTasksEmpty => '暂无定时任务';

  @override
  String get agentTaskNew => '新建定时任务';

  @override
  String get agentTaskPrompt => '指令';

  @override
  String get agentTaskPromptHint => '例如：总结最近一小时的台站';

  @override
  String get agentTaskInterval => '间隔（分钟）';

  @override
  String get agentTaskIntervalHint => '0 = 只跑一次；循环最短 1 分钟';

  @override
  String get agentTaskCreate => '创建';

  @override
  String get agentTaskDelete => '删除';

  @override
  String agentTaskEvery(int n) {
    return '每 $n 分钟';
  }

  @override
  String get agentTaskOnce => '只跑一次';

  @override
  String agentAutoReplyPrompt(String from, String text) {
    return '【自动回复】$from 发来消息：$text 你可以调用只读工具（查台站、消息等）获取事实，但不要执行任何改动设置或发送消息的操作。最终只输出要回复给对方的那一句话。';
  }

  @override
  String get agentTool_get_app_state => '读取应用状态';

  @override
  String get agentTool_list_groups => '列出群组';

  @override
  String get agentTool_search_stations => '搜索台站';

  @override
  String get agentTool_list_stations => '列出台站';

  @override
  String get agentTool_station_detail => '台站详情';

  @override
  String get agentTool_read_messages => '读取消息';

  @override
  String get agentTool_send_message => '发送消息';

  @override
  String get agentTool_send_beacon_now => '立即发送信标';

  @override
  String get agentTool_set_preferences => '修改偏好设置';

  @override
  String get agentTool_set_station_filters => '修改台站过滤';

  @override
  String get agentTool_set_nickname => '修改呼号信息';

  @override
  String get agentTool_navigate => '切换页面';

  @override
  String get agentTool_create_task => '新建定时任务';

  @override
  String get agentTool_list_tasks => '列出定时任务';

  @override
  String get agentTool_cancel_task => '取消定时任务';

  @override
  String get agentTool_set_connection_server => '修改服务器地址';

  @override
  String get agentTool_set_connection_source => '修改连接方式';

  @override
  String get agentTool_connect => '连接';

  @override
  String get agentTool_disconnect => '断开连接';

  @override
  String get agentTool_nearby_stations => '附近台站';

  @override
  String get agentTool_reply_message => '回复消息';

  @override
  String get agentTool_send_group_message => '群发消息';

  @override
  String get agentTool_create_group => '创建群组';

  @override
  String get agentTool_set_task_enabled => '暂停/恢复任务';

  @override
  String get agentTool_list_strategy => '列出策略图层';

  @override
  String get agentTool_strategy_add_point => '添加标点';

  @override
  String get agentTool_strategy_add_rally => '添加集合点';

  @override
  String get agentTool_strategy_add_circle => '添加圆圈';

  @override
  String get agentTool_strategy_add_line => '添加划线';

  @override
  String get agentTool_strategy_update => '修改策略元素';

  @override
  String get agentTool_strategy_delete => '删除策略元素';

  @override
  String get agentTool_strategy_clear => '清空策略图层';

  @override
  String get agentTool_strategy_request_snapshot => '请求重播图层';

  @override
  String get agentTool_unknown => '执行操作';

  @override
  String get agentMessageTasks => '消息触发';

  @override
  String get agentMessageTasksDesc => '收到新消息时让智能体跑一段指令';

  @override
  String get agentMessageTasksEmpty => '暂无消息触发任务';

  @override
  String get agentMessageTaskNew => '新建消息触发任务';

  @override
  String get agentMessageTaskPromptHint => '例如：把这条消息里的位置记下来';

  @override
  String get agentMessageTaskEvery => '收到消息时';

  @override
  String agentMessageTaskRunPrompt(
    int n,
    String task,
    String from,
    String text,
  ) {
    return '【消息触发】已启用你的第 $n 条消息触发任务。 任务指令：$task 本条新消息来自 $from：$text 请执行该任务指令，只输出执行结果或结论本身，不要输出这句说明。';
  }

  @override
  String get agentNoticeTitle => '智能体使用告知';

  @override
  String get agentNoticeAccept => '同意并启用';

  @override
  String get agentNoticeDecline => '暂不启用';

  @override
  String get agentNoticeBody => '智能体会把对话内容与读取到的本机数据（台站、位置、消息、设置等）发送给你配置的大模型服务。';

  @override
  String get agentStreamReply => '逐字回复';

  @override
  String get agentStreamReplyDesc => '模型边生成边显示。后端不支持流式时自动退回整段显示，不会少一句回复。';

  @override
  String get agentToolHistory => '工具操作历史';

  @override
  String get agentToolHistoryEmpty => '还没有工具操作记录。让智能体帮你做点事，这里会一条条记下来。';

  @override
  String agentToolWorking(String tool) {
    return '正在操作：$tool';
  }

  @override
  String get agentToolDenied => '已拒绝';

  @override
  String get agentToolFailed => '失败';

  @override
  String get codeContributionTranslation => '翻译';

  @override
  String get dataSourceTxHint => '位置/状态报文默认发往所有已连接链路；消息只走「消息发送路径」选中的那一条。';

  @override
  String get dataSourceTxBadge => '发射';

  @override
  String get dataSourceIgateHint =>
      '想当网关（把射频收到的报文转到互联网）就同时勾选 APRS-IS 与 TNC/音频，然后在下面打开「网关」。';

  @override
  String get igateTitle => '网关（iGate）';

  @override
  String get igateSubtitle => '把射频收到的报文送上 APRS-IS';

  @override
  String get igateEnable => '启用网关';

  @override
  String get igateHint =>
      '射频收到的报文会转发到 APRS-IS（带 qAr / qAR 与你的呼号）。需同时启用 APRS-IS 和射频来源。';

  @override
  String get igateNeedRf => '还差射频来源：勾选 TNC、音频、K10 或航点。';

  @override
  String get igateNeedIs => '还没启用 APRS-IS：请在上面勾选 APRS-IS，否则网关没有可转递的目标网络。';

  @override
  String get igateTwoWay => '双向网关（向射频转递消息）';

  @override
  String get igateTwoWayHint => '开启后会真的在射频发射：只转给最近听到的台站的点对点消息，广播不转。';

  @override
  String get igateStatToIs => '已转递 → APRS-IS（条）';

  @override
  String get igateStatToRf => '已转递 → 射频（条）';

  @override
  String get igateStatDup => '重复丢弃（条）';

  @override
  String get igateResetStats => '清空统计';

  @override
  String get igateStatRfSeen => '射频收到（条）';

  @override
  String get igateStatBlocked => '环路拒收（条）';

  @override
  String get igateStatOwn => '本机呼号拒收（条）';

  @override
  String get igateAllowOwn => '允许本机呼号的射频包上传';

  @override
  String get igateAllowOwnHint =>
      '默认关闭：本机呼号的射频包不上传 APRS-IS。个别电台只能经这条链路上网，需要时再打开。';

  @override
  String get igateRfDown => '射频链路没连上，网关无法转递。先查设备页里 TNC / 音频 / K10 / 航点是否已连接。';

  @override
  String get igateIsDown => 'APRS-IS 没连上：网关没有可转递的目标网络。等它连上（链路状态卡里能看到）后数字才会开始涨。';

  @override
  String get igateNoRfTraffic => '射频上一条报文都没收到：网关条件齐了但无报文可转。查电台音量 / 静噪、天线和日志。';

  @override
  String get igateAllRejected =>
      '收到了射频报文但全被环路防护拒收：它们带 TCPIP* / q 构造，本来就从互联网来。这是正常保护。';

  @override
  String grpSysJoined(String call) {
    return '$call 加入了群聊';
  }

  @override
  String grpSysLeft(String call) {
    return '$call 离开了群聊';
  }

  @override
  String grpSysJoinReq(String call) {
    return '$call 申请加入群聊';
  }

  @override
  String grpSysDeclined(String call) {
    return '$call 拒绝了邀请';
  }

  @override
  String get grpInviteTitle => '群聊邀请';

  @override
  String grpInviteBody(String from, String name) {
    return '$from 邀请你加入「$name」';
  }

  @override
  String get grpNameInvalid => '群名不能为空、不能包含冒号或换行';

  @override
  String grpNameTooLong(int max) {
    return '群名最长 $max 个字符（过长会让邀请报文超出 APRS 消息上限）';
  }

  @override
  String grpInviteSent(int n) {
    return '已向 $n 位成员发出邀请';
  }

  @override
  String get grpSelfPending => '等待群主确认';

  @override
  String get deviceOverviewTitle => '设备';

  @override
  String get deviceOverviewSubtitle => '数据来源、链路状态与自检';

  @override
  String get deviceCurrentLink => '当前链路';

  @override
  String get deviceCurrentLinkDesc => '只读摘要 · 改参数请进对应子页';

  @override
  String get deviceEntries => '设备与参数';

  @override
  String get deviceEntriesDesc => '每条链路一个子页，各管各的参数';

  @override
  String get tncDeviceTitle => 'TNC 设备与参数';

  @override
  String get tncDeviceDesc => '蓝牙/串口绑定、初始化串、KISS 参数与发射自检';

  @override
  String get deviceLogTitle => '链路日志';

  @override
  String get deviceLogDesc => '显示当前来源的日志（TNC / 音频自动切换）';

  @override
  String get tncInitTitle => 'TNC 初始化串';

  @override
  String get tncInitSubtitle => '连接后逐行发送（等价 APRSdroid 的 kiss.init）';

  @override
  String get tncInitTip => 'TNC 能收不能发时先试这里：很多模块上电停在命令模式，需要先收到 KISS ON、RESTART。';

  @override
  String get tncInitDelay => '行间隔 (ms)';

  @override
  String get tncInitDelayTip => '每行命令之间的等待时间。模块处理命令需要时间，太短会丢命令';

  @override
  String get tncInitSendAction => '立即发送初始化串';

  @override
  String tncInitSent(int n) {
    return '已发送 $n 行初始化串';
  }

  @override
  String get tncInitEmpty => '未填写初始化串';

  @override
  String get tncPushParams => '连接后下发 KISS 参数';

  @override
  String get tncPushParamsTip =>
      '默认关闭（与 APRSdroid 一致）。打开后连接时会把上面的参数推给 TNC，覆盖它自己的配置；参数不合适可能让它一直退避不发射。';

  @override
  String get tncTxTestTitle => '发射自检';

  @override
  String get tncTxTestSubtitle => '向 TNC 写一帧测试包，判断问题在链路还是 TNC';

  @override
  String get tncTxTestHint =>
      '发出的是状态包（不含坐标），不会移动台站位置。显示已写入却不发射，先查 KISS 初始化串与 TxDelay。';

  @override
  String get tncTxTestAction => '写入测试帧';

  @override
  String get tncTxTestOkPrefix => '已写入';

  @override
  String tncTxTestOk(String n) {
    return '已写入 TNC（累计 $n 帧）。若电台仍不发射，问题在 TNC 侧：试初始化串或检查 TxDelay。';
  }

  @override
  String tncTxTestFail(String err) {
    return '未写入：$err';
  }

  @override
  String get tncNeedConnected => '请先连接 TNC';

  @override
  String msgLenCounter(int chars, int bytes) {
    return '$chars/67 字符 · 整包 $bytes/512 字节';
  }

  @override
  String msgOverSpecAsk(int chars) {
    return '这条消息 $chars 字符，超过 APRS 规范 67 字符上限。多数客户端能读，但部分会截断或拒收。仍要发送吗？';
  }

  @override
  String msgOverServerLimit(int bytes, int over) {
    return '整包 $bytes 字节，超过 APRS-IS 单行 512 字节上限，服务器可能丢弃。请缩短约 $over 字节。';
  }

  @override
  String get msgSendAnyway => '仍要发送';

  @override
  String get msgSpecLimitHint =>
      'APRS 规范建议单条消息不超过 67 字符：超长文本在部分客户端上会显示不全或解析失败。';

  @override
  String get msgBlockedTooLong => '已阻止发送：整包超出 APRS-IS 上限';

  @override
  String get beaconRfBeaconOff => '射频信标未开启';

  @override
  String get beaconRfEnableHint => '射频来源需要先打开「射频信标」才会自动发射位置。';

  @override
  String get beaconRfEnableAction => '开启射频信标';

  @override
  String get beaconRfEnabled => '已开启射频信标，将按间隔自动发射';

  @override
  String get beaconRfEnableWarn => '发射将使用你的呼号，请在执照范围内操作';

  @override
  String get diagTitle => '链路自检';

  @override
  String get diagSubtitle => '逐层确认协议、权限、设备到底哪一环有问题';

  @override
  String get diagRun => '开始自检';

  @override
  String get diagRunning => '自检中…';

  @override
  String diagPassed(int n) {
    return '通过 $n 项';
  }

  @override
  String diagFailed(int n) {
    return '失败 $n 项';
  }

  @override
  String get diagHint => '协议回路不接电台也能跑：先确认软件层没问题，再去查设备与接线';

  @override
  String get diagTncSection => 'TNC（KISS / AX.25）';

  @override
  String get diagAudioSection => '音频（AFSK 1200）';

  @override
  String get diagKissEscape => 'KISS 转义';

  @override
  String get diagKissEscapeFail => 'KISS 转义还原失败（软件层问题，换设备也没用）';

  @override
  String get diagAx25 => 'AX.25 帧编解码';

  @override
  String get diagAx25Fail => 'AX.25 编码失败（报文格式不合法）';

  @override
  String diagAx25Mismatch(String got) {
    return 'AX.25 回路不一致，解回：$got';
  }

  @override
  String get diagFcs => 'FCS 校验';

  @override
  String get diagFcsFail => 'FCS 校验异常（改动一个字节本应被拒收）';

  @override
  String get diagTncLoopback => 'TNC 协议回路';

  @override
  String diagTncLoopbackOk(int len) {
    return 'KISS/AX.25 编解码往返一致（$len 字节）';
  }

  @override
  String get diagAfskLoopback => 'AFSK 调制解调回路';

  @override
  String diagAfskLoopbackOk(int samples, int rate) {
    return '调制→解调一致（$samples 采样 @${rate}Hz）';
  }

  @override
  String diagAfskLoopbackFail(int n) {
    return '解出 $n 帧（应为 1 帧）';
  }

  @override
  String get diagAfskLevelFail => '波形幅度过低（调制结果接近静音）';

  @override
  String get diagPlatform => '平台能力';

  @override
  String diagPlatformOk(String name) {
    return '可用 · 后端 $name';
  }

  @override
  String get diagTncPlatformNo => '当前平台不支持 TNC 链路';

  @override
  String get diagAudioPlatformWarn => '不支持实时音频 · 仍可用 WAV 文件模式';

  @override
  String get diagNoRealtime => '非实时';

  @override
  String get diagPermission => '录音权限';

  @override
  String get diagPermissionOk => '已授权';

  @override
  String get diagSkipped => '已跳过（平台不支持）';

  @override
  String get diagCapture => '音频采集';

  @override
  String diagCaptureOk(int bytes, int rate) {
    return '收到 $bytes 字节 @${rate}Hz';
  }

  @override
  String get diagCaptureNoData => '没有收到任何音频数据 · 检查输入设备与权限';

  @override
  String diagCaptureFailed(String err) {
    return '打开采集失败：$err';
  }

  @override
  String get diagSpeaker => '扬声器输出';

  @override
  String get diagSpeakerOk => '测试音已播放';

  @override
  String diagSpeakerFail(String err) {
    return '播放失败：$err';
  }

  @override
  String get diagFileIo => 'WAV 文件读写';

  @override
  String diagFileIoOk(int rate) {
    return '写入→读出→解调一致 @${rate}Hz';
  }

  @override
  String diagFileWriteFail(String err) {
    return '文件写入失败：$err';
  }

  @override
  String get diagFileReadFail => '文件读取失败';

  @override
  String get diagFileDecodeFail => '文件里的音频解不出报文（可能不是 AFSK 1200 录音）';

  @override
  String get connAudioSourceHint => '音频模式下不使用服务器、过滤器与 KISS 参数';

  @override
  String get testTxTitle => '测试发射';

  @override
  String get testTxDesc => '发一条状态报文，验证链路真的通到空中';

  @override
  String get testTxAction => '发射测试帧';

  @override
  String get testTxSent => '测试帧已交给链路';

  @override
  String testTxFail(String err) {
    return '测试帧发送失败：$err';
  }

  @override
  String get testTxNeedsConnect => '请先连接链路';

  @override
  String get testTxHint => '这是真实发射（状态报文，不含坐标），请确认在呼号与执照范围内。';

  @override
  String get audioStatsTitle => '音频统计';

  @override
  String audioStatRx(int n) {
    return '收 $n 帧';
  }

  @override
  String audioStatTx(int n) {
    return '发 $n 帧';
  }

  @override
  String audioStatDrop(int n) {
    return '发射期间丢弃 $n 字节';
  }

  @override
  String get audioRestart => '重启音频链路';

  @override
  String get audioTxDisabled => '「允许发射」已关闭，仅接收';

  @override
  String get audioLoopbackHint => '自检会真的做一次调制→解调；Android 发射时会暂停麦克风采集（半双工）';

  @override
  String get notifAudioConnected => '音频链路在线';

  @override
  String get notifAudioDisconnected => '音频链路已断开';

  @override
  String connConnectingAudio(String name) {
    return '正在打开音频（$name）…';
  }

  @override
  String connAudioConnected(String rate) {
    return '音频链路在线 · $rate';
  }

  @override
  String connRetryAudio(int seconds) {
    return '音频链路打开失败 · ${seconds}s 后重试…';
  }

  @override
  String connRetryAudioDetail(String detail, int seconds) {
    return '音频打开失败（$detail）· ${seconds}s 后重试…';
  }

  @override
  String connAudioLinkLost(int seconds) {
    return '音频链路中断 · $seconds秒后自动重连…';
  }

  @override
  String connAudioPositionSent(String call) {
    return '音频已发射 · 位置已发送 ($call)';
  }

  @override
  String get dataSourceAudio => '音频（声卡）';

  @override
  String get dataSourceAudioDesc => '用麦克风/扬声器或声卡线接电台，收发 AFSK 1200';

  @override
  String get audioSettings => '音频（声卡 TNC）';

  @override
  String get audioSettingsSubtitle => '用声卡收发 AFSK 1200 报文';

  @override
  String get audioBackend => '音频后端';

  @override
  String get audioBackendMode => '音频引擎';

  @override
  String get audioBackendAuto => '自动（优先 WASAPI）';

  @override
  String get audioBackendWasapi => 'WASAPI';

  @override
  String get audioBackendWinmm => 'winmm（兼容模式）';

  @override
  String get audioBackendTip => 'WASAPI 支持格式自动转换与系统回环；winmm 仅作兼容回退。';

  @override
  String get audioLoopback => '采集系统播放（回环）';

  @override
  String get audioLoopbackTip => '抓取电脑正在播放的声音，不需要虚拟声卡；采集 USB 电台/声卡输入时请关闭。';

  @override
  String get audioLoopbackDeviceHint => '当前列出的是播放设备（系统回环）';

  @override
  String get audioBackendChanged => '音频引擎已切换，重连后生效';

  @override
  String get audioWasapiFallback => 'WASAPI 不可用，已回退 winmm';

  @override
  String get audioUnsupported => '当前平台不支持实时音频（可用 WAV 文件模式）';

  @override
  String get audioNeedPermission => '需要录音权限（RECORD_AUDIO），请授权后重试';

  @override
  String get audioCaptureTitle => '音频采集';

  @override
  String get audioCaptureDesc => '从麦克风/线路输入解调 AFSK 1200';

  @override
  String get audioCaptureStart => '打开采集';

  @override
  String get audioCaptureStop => '停止采集';

  @override
  String get audioSampleRate => '采样率';

  @override
  String get audioSampleRateTip =>
      '22050Hz 是声卡 TNC 常用值；设备不支持就改 44100 / 48000，改完重启采集。';

  @override
  String get audioLevel => '输入电平';

  @override
  String get audioLevelTip => '有信号时电平条会抬起；收到 AFSK 时「解调锁定」会点亮';

  @override
  String get audioSynced => '解调锁定';

  @override
  String get audioUnlocked => '未锁定';

  @override
  String audioBadFrames(int n) {
    return '解码中止 $n 次（噪声/失步）';
  }

  @override
  String get audioBaud => '比特率';

  @override
  String get audioTones => '音调（标/空）';

  @override
  String get audioTxTitle => '音频发射';

  @override
  String get audioTxDesc => '发射前先听信道，避免与其它台站碰撞';

  @override
  String get audioTxEnabled => '允许发射';

  @override
  String get audioTxEnabledTip => '关闭后只接收不发射（只想听信标时最省心）';

  @override
  String get audioTxDelayTip => '发射前导时长：给对端解调器锁定时间、给电台 PTT 建立时间';

  @override
  String get audioToneMark => '标号频率 (Hz)';

  @override
  String get audioToneSpace => '空号频率 (Hz)';

  @override
  String get audioMarkTip => 'Bell 202：标号 1200Hz、空号 2200Hz，只有几 Hz 容差，别随意改。';

  @override
  String get audioSpaceTip => '空号音调。与标号音调一起决定 FSK 频偏（标准为 1000Hz）';

  @override
  String get audioBaudTip => 'VHF APRS 固定 1200 bd（Bell 202），HF 才用 300。';

  @override
  String get audioTxDelayLabel => '发射前导 (ms)';

  @override
  String get audioTnc2Tip => '格式 SRC>DEST,PATH:info，例如 BG7LZQ-9>APALOC:>TEST';

  @override
  String get audioCsmaWait => '发射前等待信道空闲 (ms)';

  @override
  String get audioCsmaWaitTip => '检测到信道占用时最多等待多久；0 = 不等待直接发射';

  @override
  String get audioStopTx => '停止发射';

  @override
  String get audioWavTitle => 'WAV 文件模式';

  @override
  String get audioWavDesc => '离线解码一段录音，或把报文导出成音频文件';

  @override
  String get audioWavPath => '文件路径';

  @override
  String get audioWavDecodeAction => '解码此 WAV';

  @override
  String get audioWavExportAction => '导出此报文';

  @override
  String get audioWavTnC2 => '待导出报文 (TNC2)';

  @override
  String get audioWavNone => '未解出报文（可能不是 AFSK 1200 录音）';

  @override
  String audioWavFound(int n) {
    return '解出 $n 条报文';
  }

  @override
  String audioWavWritten(String path) {
    return '已写入 $path';
  }

  @override
  String audioWavFailed(String err) {
    return '文件读写失败：$err';
  }

  @override
  String connTncConnected(String arg) {
    return 'TNC 已连接 · $arg';
  }

  @override
  String connTncPositionSent(String arg) {
    return 'TNC 已连接 · 位置已发送 ($arg)';
  }

  @override
  String connRetryTnc(int n) {
    return 'TNC 连接失败 · ${n}s 后重试…';
  }

  @override
  String connRetryTncDetail(String e, int n) {
    return 'TNC 连接失败（$e）· ${n}s 后重试…';
  }

  @override
  String connTncLinkLost(int n) {
    return 'TNC 链路断开 · $n秒后自动重连…';
  }

  @override
  String get tncErrNoDevice => '未绑定 TNC 设备';

  @override
  String get tncErrUnsupported => '当前平台不支持';

  @override
  String get tncErrNotConnected => '链路未连接';

  @override
  String get tncErrOpenRead => '无法打开设备（读）';

  @override
  String get tncErrOpenWrite => '无法打开设备（写）， Windows 的 COM 口是独占设备，检查是否被其他软件占用';

  @override
  String get tncErrBadFormat => '报文格式不合法';

  @override
  String get tncErrFrameTooLong => '帧长超出上限';

  @override
  String get tncErrTimeout => '连接超时';

  @override
  String get translateMyLang => '我的语言';

  @override
  String get translateMyLangHint => '对方发来的消息翻成它';

  @override
  String get translatePeerLang => '对方的语言';

  @override
  String get translatePeerUnknownHint => '收到对方消息后由翻译接口自动识别';

  @override
  String get translateLearned => '已自动识别';

  @override
  String get translatePeerUnknown => '还不知道对方使用什么语言 · 先在翻译设置里指定，或收几条对方消息后会自动识别';

  @override
  String get translateSideIncoming => '对方发来';

  @override
  String get translateSideOutgoing => '我发出';

  @override
  String get translateToMeTag => '译给我看';

  @override
  String get translateToPeerTag => '对方将读到';

  @override
  String get translateContrast => '对照显示原文与译文';

  @override
  String get translateContrastTip => '关闭后只显示译文（原文仍可通过长按查看）';

  @override
  String get translateProviderFree => '免费接口（无需密钥）';

  @override
  String get translateProviderFreeDesc => '开箱即用 · 使用公开端点，可能被限流或不稳定';

  @override
  String translateFreeFailed(String e) {
    return '免费接口暂时不可用（$e）· 可在设置里改用 Google / 百度 / 自定义接口';
  }

  @override
  String get translateProviderAuto => '自动（推荐）';

  @override
  String get translateProviderAutoDesc => '依次尝试多个免密钥接口，取第一个真正翻译成功的结果';

  @override
  String get translateProviderGooglePublic => 'Google 公开端点（免密钥）';

  @override
  String get translateProviderGooglePublicDesc => '质量较好，但可能被限流（实测会返回 429）';

  @override
  String get translateProviderMyMemory => 'MyMemory（免密钥）';

  @override
  String get translateProviderMyMemoryDesc => '官方免费接口，但本质是翻译记忆库：无匹配语料时会返回原文';

  @override
  String get translateProviderLibre => 'LibreTranslate（可自建）';

  @override
  String get translateProviderLibreDesc => '开源、可自建最可靠；公共实例现已要求密钥且常不支持中文';

  @override
  String get translateLibreUrl => '实例地址';

  @override
  String get translateLibreKey => '实例 API Key（公共实例需要，自建可留空）';

  @override
  String get translateUsedProvider => '本次实际使用';

  @override
  String get translateUntranslated => '接口没有真正翻译（返回了原文）· 已自动尝试下一个接口';

  @override
  String translateAutoAllFailed(String e) {
    return '所有免密钥接口都不可用（$e）· 建议在设置里改用 Google / 百度密钥或自建实例';
  }

  @override
  String get translateLangUnsupported => '该接口不支持翻译成这一语言 · 可改用「自动」或其它接口';

  @override
  String get translateLangScopeNote =>
      '各接口支持的语种范围不同（例如百度标准版支持印尼语 id，但并非所有方向都支持）· 遇到不支持时会提示改用自动或其它接口';

  @override
  String get langNameZh => '简体中文';

  @override
  String get langNameZhTw => '繁体中文';

  @override
  String get langNameEn => '英语';

  @override
  String get langNameJa => '日语';

  @override
  String get langNameKo => '韩语';

  @override
  String get langNameEs => '西班牙语';

  @override
  String get langNameFr => '法语';

  @override
  String get langNameDe => '德语';

  @override
  String get langNameRu => '俄语';

  @override
  String get langNamePt => '葡萄牙语';

  @override
  String get langNameIt => '意大利语';

  @override
  String get langNameId => '印尼语';

  @override
  String get langNameTh => '泰语';

  @override
  String get langNameVi => '越南语';

  @override
  String get langNameAr => '阿拉伯语';

  @override
  String get translateOutgoing => '发送前翻译成对方的语言';

  @override
  String get translateOutgoingTip => '开启后按发送会先把内容译成对方的语言再发出；请确认对方能读懂该语言';

  @override
  String get translateInput => '翻译输入内容';

  @override
  String translateOutPreview(String text) {
    return '将发送：$text';
  }

  @override
  String translateOutPreviewHint(String lang) {
    return '已译为 $lang · 点发送即按此发出';
  }

  @override
  String get translateOutCancel => '取消翻译';

  @override
  String get translateOutNeedPeer => '还不知道对方使用什么语言 · 先在会话翻译设置里指定';

  @override
  String translateSentAs(String text) {
    return '已按对方语言发出：$text';
  }

  @override
  String translateTooLongAfter(int n) {
    return '译文超出长度上限（$n 字符），未发送';
  }

  @override
  String get dateToday => '今天';

  @override
  String get dateYesterday => '昨天';

  @override
  String dateDividerFull(int y, int m, int d, String w) {
    return '$y年$m月$d日 $w';
  }

  @override
  String dateWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': '周一',
      '2': '周二',
      '3': '周三',
      '4': '周四',
      '5': '周五',
      '6': '周六',
      '7': '周日',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get translate => '翻译';

  @override
  String get translateText => '翻译文本';

  @override
  String get translateSettings => '翻译设置';

  @override
  String get translateSettingsSubtitle => '翻译接口、语言与自动翻译';

  @override
  String get translateProvider => '翻译接口';

  @override
  String get translateProviderGoogle => 'Google 翻译';

  @override
  String get translateProviderBaidu => '百度翻译';

  @override
  String get translateProviderCustom => '自定义';

  @override
  String get translateGoogleKey => 'Google API Key';

  @override
  String get translateGoogleKeyTip =>
      'Google Cloud Translation v2 的 API Key，需要自行到 Google Cloud 控制台申请';

  @override
  String get translateBaiduAppId => '百度 App ID';

  @override
  String get translateBaiduKey => '百度密钥';

  @override
  String get translateBaiduTip => '在百度翻译开放平台申请「通用文本翻译」，密钥只保存在本机';

  @override
  String get translateCustomUrl => '接口地址';

  @override
  String get translateCustomMethod => '请求方式';

  @override
  String get translateCustomHeaders => '请求头 (JSON)';

  @override
  String get translateCustomBody => '请求体模板';

  @override
  String translateCustomBodyTip(String text, String from, String to) {
    return '可用占位符：$text 原文、$from 源语言、$to 目标语言。选择 GET 时忽略此项';
  }

  @override
  String get translateCustomResultPath => '结果字段路径';

  @override
  String get translateCustomResultPathTip =>
      '用点号表示层级，数组用序号，如 data.translations.0.translatedText';

  @override
  String get translateTest => '测试翻译';

  @override
  String translateTestOk(String text) {
    return '接口可用：$text';
  }

  @override
  String get translateNeedConfig => '请先填写翻译接口配置';

  @override
  String translateFailed(String e) {
    return '翻译失败：$e';
  }

  @override
  String get translateTargetLang => '翻译为';

  @override
  String get translateSourceLang => '原文语言';

  @override
  String get translateAuto => '自动翻译收到的消息';

  @override
  String get translateAutoTip => '仅对本会话生效；只翻译对方发来的消息';

  @override
  String get translateShowOriginal => '显示原文';

  @override
  String get translateShowTranslation => '显示译文';

  @override
  String get translateRetry => '重新翻译';

  @override
  String get translateTranslating => '正在翻译…';

  @override
  String get translateCopyOriginal => '复制原文';

  @override
  String get translateCopyResult => '复制译文';

  @override
  String get translateLangAuto => '自动检测';

  @override
  String get translateSameLang => '译文与原文相同 · 可能无需翻译，或该接口未能翻译';

  @override
  String get translateNotNeeded => '该内容无需翻译（数字 / 符号 / 呼号）';

  @override
  String translateBubbleCount(int n) {
    return '已翻译 $n 条';
  }

  @override
  String get translatePrivacyNote => '翻译会把消息文本发送到你选择的第三方接口，请自行评估隐私';

  @override
  String get notifTncConnected => 'TNC 已连接';

  @override
  String get notifTncDisconnected => 'TNC 未连接';

  @override
  String get dataSourceTitle => '数据来源';

  @override
  String get dataSourceSubtitle => '报文从哪里来';

  @override
  String get dataSourceAprsIs => 'APRS-IS';

  @override
  String get dataSourceAprsIsDesc => '通过互联网接入全球 APRS 网络';

  @override
  String get dataSourceTnc => 'TNC';

  @override
  String get dataSourceTncDesc => '通过蓝牙或串口的 TNC 与电台直接收发';

  @override
  String get dataSourceSwitchHint => '切换数据来源会断开当前连接';

  @override
  String get honorResetRow => '清除已阅读荣誉';

  @override
  String get honorResetTitle => '清除已阅读荣誉？';

  @override
  String get honorResetConfirm => '清空「已阅读」记录，下次进入会把当前已拥有的荣誉重新展示一遍。';

  @override
  String get honorResetButton => '清除';

  @override
  String get honorResetDone => '已阅读荣誉已清除';

  @override
  String get heatLevel => '热力图档位';

  @override
  String get heatLevelLow => '弱';

  @override
  String get heatLevelMid => '中';

  @override
  String get heatLevelHigh => '强';

  @override
  String get mapLabelsAlways => '始终显示地图标签';

  @override
  String get mapRecent => '只显示最近';

  @override
  String get mapLabelsAlwaysDesc => '无论台站多少、缩放多小，都在地图上显示每个台站的呼号标签。';

  @override
  String get startFromFavorites => '从收藏台站开始';

  @override
  String get boxConnectAction => '连接盒子';

  @override
  String get boxLinkUnsupported => '当前平台暂不支持盒子链路（需要蓝牙或 USB 串口）';

  @override
  String get boxNoDevicePaired => '未找到设备 · 先到系统蓝牙设置里配对盒子，或插上 USB 串口线（OTG）';

  @override
  String get dataNoticeTitle => '数据与网络使用告知';

  @override
  String get dataNoticeBody =>
      '连接第三方 APRS 服务器是您自己的选择。本软件不提供、不运营、也不推荐任何服务器地址。 连接后，您的呼号、位置、消息等内容会经该服务器与 APRS-IS 网络传输，可能被他人接收、存储或公开存档；APRS 是明文的，请勿发送国家秘密、商业秘密、个人隐私或敏感位置信息。 请自行确认所连接的服务器以及您的使用行为合法合规，并自行承担因数据出境、个人信息处理、无线电管理等产生的责任。我们不运营任何服务器，与任何第三方服务器之间也不存在隶属、代理或合作关系。 点击「同意并连接」表示您已阅读、理解并接受上述内容（详见《用户协议》第 2.4、2.5、4.8 条）。';

  @override
  String get dataNoticeAccept => '同意并连接';

  @override
  String get dataNoticeDecline => '暂不连接';

  @override
  String get blTitle => '本设备已被限制使用';

  @override
  String get agentAuthTitle => '智能体需要授权';

  @override
  String get agentAuthBody =>
      '智能体不对普通用户开放。请下载并填写承诺书，发送到下方邮箱；审核通过后，你的呼号会被加入授权名单，软件会从官网自动拉取。';

  @override
  String get agentAuthCallLabel => '本机呼号';

  @override
  String get agentAuthStep1Title => '下载承诺书';

  @override
  String get agentAuthStep1Desc => '点下方「下载承诺书」，用浏览器打开官方承诺书全文。';

  @override
  String get agentAuthStep2Title => '填写并发送';

  @override
  String get agentAuthStep2Desc => '如实填写承诺书后，把邮件发送到：';

  @override
  String get agentAuthStep3Title => '等待审核并重新检查';

  @override
  String get agentAuthStep3Desc => '审核通过后点「重新检查」即可启用；名单与封禁名单同一套架构，从官网拉取。';

  @override
  String get agentAuthDownload => '下载承诺书';

  @override
  String get agentAuthEmail => '用邮件发送';

  @override
  String get agentAuthMailTo => '申请邮箱：';

  @override
  String get agentAuthMailSubject => '智能体授权申请';

  @override
  String get agentAuthMailBody =>
      '你好，我申请使用 APRSLocus 智能体功能，并已按承诺书内容如实填写、承诺遵守相关约定。我的呼号如下：';

  @override
  String get agentAuthRecheck => '重新检查授权';

  @override
  String get agentAuthChecking => '正在检查…';

  @override
  String get agentAuthBack => '暂不启用';

  @override
  String get agentAuthGranted => '已获授权，智能体已启用';

  @override
  String get agentAuthStillPending => '暂未查到授权，可能仍在审核中';

  @override
  String get agentAuthHint => '智能体功能需要授权后才能使用，本机呼号不在授权名单中。';

  @override
  String get blBody =>
      '依据《用户协议》第 8.2 条，我们有权限制、暂停或终止违反协议者的使用。本设备（呼号或安装标识）已被列入限制名单，因此无法继续使用本软件。';

  @override
  String get blReason => '原因';

  @override
  String get blMatched => '命中项';

  @override
  String get blId => '本机安装标识';

  @override
  String get blContact =>
      '如果你认为这是误判，请通过 GitHub 仓库提交 Issue，并附上上面的安装标识，那是我们核对时的唯一依据。';

  @override
  String get blRetry => '重新检查';

  @override
  String get blChecking => '正在检查…';

  @override
  String get donateNotice =>
      '赞赏完全出于自愿：不换取任何功能、优先支持或服务承诺，且不予退还；未成年人请在监护人同意后再进行。';

  @override
  String get boxDeviceTitle => 'APRSlocusBOX';

  @override
  String get boxDeviceDesc => '小盒子：连上后用手机改配置、喂位置、发信标';

  @override
  String get boxBindTitle => '盒子连接';

  @override
  String get boxModeTip => '盒子链路模式要先设成 bt 或 both 才能用蓝牙；wifi 模式请用 USB 串口。改完重启。';

  @override
  String get boxBtLinkWarn =>
      '盒子当前 link = wifi，蓝牙不可用：改成 bt / both 并重启，或插 USB 串口。';

  @override
  String get boxBaud => '串口线速（USB / 桌面）';

  @override
  String get boxStatTitle => '盒子状态';

  @override
  String get boxStatLinkMode => '链路模式';

  @override
  String get boxStatBeacon => '自动信标';

  @override
  String get boxStatHost => 'APRS-IS 服务器';

  @override
  String get boxStatGps => 'GPS 波特率';

  @override
  String get boxStatEvents => '事件计数';

  @override
  String get boxLastEvent => '最近事件';

  @override
  String get boxNoEventYet => '还没有事件';

  @override
  String get boxModeTitle => '页面模式';

  @override
  String get boxModeHint =>
      '自动识别会按盒子配置选择；AI Passport 卡片模式显示卡片专项设置，通用模式保留 APRS-IS / 信标 / 电台设置。';

  @override
  String get boxModeLabel => '模式';

  @override
  String get boxModeAuto => '自动识别';

  @override
  String get boxModeCard => 'AI Passport 卡片模式';

  @override
  String get boxModeGeneric => '通用模式';

  @override
  String get boxModeCurrent => '当前模式';

  @override
  String get boxAiDesc => 'AI Passport 卡片：手机推送数据，屏幕显示雷达、位置与台站';

  @override
  String get boxAiSettingsTitle => 'AI Passport 专项设置';

  @override
  String get boxAiSettingsHint => '配置保存在卡片上；点一项修改，保存后立即生效。';

  @override
  String get boxAiName => '设备名称';

  @override
  String get boxAiSsid => 'SSID';

  @override
  String get boxAiBright => '屏幕亮度（20–100）';

  @override
  String get boxAiDim => '自动变暗（秒，0=关）';

  @override
  String get boxAiDimPct => '变暗亮度（0–40）';

  @override
  String get boxAiSleep => '自动息屏（秒，0=关）';

  @override
  String get boxAiBeep => '按键提示音';

  @override
  String get boxAiBeepVol => '提示音音量（0–100）';

  @override
  String get boxAiPageNear => '显示附近页';

  @override
  String get boxAiPageEvt => '显示事件页';

  @override
  String get boxAiBle => '蓝牙';

  @override
  String get boxAiRadar => '雷达量程（km，0=自动）';

  @override
  String get boxAiRadarTip => '0 = 按最远台站自动选档；1–500 = 固定公里数，超出的台站贴在罗盘边缘。';

  @override
  String get boxAiRadarInvalid => '请输入 0–500 的整数（0 = 自动）';

  @override
  String get boxCfgTitle => '盒子配置';

  @override
  String get boxCfgSubtitle => '键名与盒子文档逐字一致，点一项即可修改';

  @override
  String get boxCfgRead => '读取配置';

  @override
  String get boxCfgEmpty => '还没读到配置，先连接，再点「读取配置」';

  @override
  String get boxCfgRebootHint => 'link 与 bt 是开机设置：改完必须重启盒子才生效';

  @override
  String get boxCfgSent => '已发送到盒子';

  @override
  String get boxCfgEditTitle => '修改配置项';

  @override
  String get boxCfgEditHint => '会发送 CFG 键=值；留空表示清空该值';

  @override
  String get boxCfgMasked => '密码不回显：留空表示不改，只有填了新值才会写入';

  @override
  String get boxCfgNoChange => '未修改（密码不回显）';

  @override
  String get boxFeedTitle => '把位置喂给盒子';

  @override
  String get boxFeedSubtitle => '盒子没有 GPS 时用它；喂进去的位置 60 秒内有效';

  @override
  String get boxFeedAuto => '自动喂位置（30 秒一次）';

  @override
  String get boxFeedSend => '发送当前位置';

  @override
  String get boxFeedStop => '停止喂位置';

  @override
  String get boxFeedNoFix => '手机还没有定位，先在主页拿到定位';

  @override
  String get boxActTitle => '盒子动作';

  @override
  String get boxActBeacon => '立即信标';

  @override
  String get boxActStatus => '状态报文';

  @override
  String get boxActNet => '重连 APRS-IS';

  @override
  String get boxActClear => '清空台站';

  @override
  String get boxActTest => '格式自检';

  @override
  String get boxActReboot => '重启盒子';

  @override
  String get boxPushTitle => '手机状态给盒子';

  @override
  String get boxPushStatus => '推送实时状态（心率 / 速度 / 倒计时 / 里程 / 附近台站）';

  @override
  String get boxPushHint => '只写盒子屏幕，不上射频；与「喂位置」是两件事。';

  @override
  String get boxPassHint =>
      '盒子 passcode 是 -1（只收不发）。要发射就改成基础呼号的 passcode（不含 -SSID）。';

  @override
  String get boxEvtTitle => '盒子事件';

  @override
  String get dataSourcePkwdwpl => '航点（Kenwood / Yaesu）';

  @override
  String get dataSourcePkwdwplDesc =>
      '读取电台输出的航点语句（Kenwood \$PKWDWPL / Yaesu \$GPWPL），只收不发。';

  @override
  String get dataSourcePkwdwplHint =>
      '航点 是只读链路：能收台站、不参与发射（发射请用 APRS-IS / TNC / 音频）';

  @override
  String connConnectingPkwdwpl(String arg) {
    return '正在连接 航点（$arg）…';
  }

  @override
  String connPkwdwplConnected(String arg) {
    return '航点 已连接 · $arg';
  }

  @override
  String get pkwdwplDeviceTitle => '航点 设备';

  @override
  String get pkwdwplDeviceDesc => '绑定电台端口 · 查看航点接收状态';

  @override
  String get k10DeviceTitle => '泉盛 UV-K10 Pro';

  @override
  String get k10DeviceDesc => 'UV-K10 Pro：蓝牙接收与 USB / 蓝牙设置';

  @override
  String get k10WaitingDesc => '已启用 · 等待连接电台';

  @override
  String get k10Unsupported =>
      'K10 Pro 支持 Android 蓝牙及 Android、Linux、Windows USB 配置';

  @override
  String get k10BindTitle => '电台连接';

  @override
  String get k10BindSubtitle => '先在电台菜单里打开 APRS 与蓝牙，再扫描并选择设备';

  @override
  String get k10Hint => '连接后，电台收到的 APRS 台站会自动出现在地图上。';

  @override
  String get k10StatTitle => '接收统计';

  @override
  String get k10Frames => '已收报文';

  @override
  String get k10LastRx => '最近接收';

  @override
  String get k10RxBytes => '接收字节';

  @override
  String get k10LastFrame => '最近一条报文';

  @override
  String get k10NoFrame => '尚未收到 APRS 报文';

  @override
  String get k10LogEmpty => '暂无 K10 日志';

  @override
  String get k10AprsSettings => '电台 APRS 设置';

  @override
  String get k10AprsModeHint => '连接电台后，点击「读取电台」加载当前 APRS 设置。';

  @override
  String get k10AprsConnect => '先在设备页连接电台。';

  @override
  String get k10AprsRead => '读取电台';

  @override
  String get k10AprsWrite => '保存到电台';

  @override
  String get k10AprsWorking => '电台正在处理上一项操作。';

  @override
  String get k10AprsCommError => '电台未返回有效应答。请检查连接后重新读取。';

  @override
  String get k10AprsUnsupportedFirmware => '当前电台固件或参数版本尚未适配。';

  @override
  String get k10AprsReadOnlyFirmware => '当前固件支持读取 APRS 设置。';

  @override
  String get k10AprsProtected => '电台启用了编程密码，请使用支持认证的写频软件。';

  @override
  String get k10AprsEmpty => '电台返回的 APRS 配置为空。请确认连接的是目标电台，再读取一次。';

  @override
  String get k10AprsConflict => '电台或设置已变化。请重新读取后再编辑。';

  @override
  String get k10AprsUncertain => '部分修改可能已经写入。请先重新读取电台确认。';

  @override
  String k10AprsInvalid(String field) {
    return '请检查「$field」的输入。';
  }

  @override
  String get k10AprsSaved => '已保存并读回校验。按机身 EXIT 返回主屏以应用设置。';

  @override
  String get k10AprsWriteAndReboot => '保存并重启';

  @override
  String get k10AprsRebootHint =>
      '读回校验通过后，APP 会请求电台重启以应用设置，当前连接会断开。选择手机位置时，重连后请重新同步定位。';

  @override
  String get k10AprsRebootSent => '已校验保存并发送重启命令。请等待电台回到主屏。';

  @override
  String get k10AprsRebootUnconfirmed => '设置已保存。重启命令的发送未确认，请手动重启电台以应用设置。';

  @override
  String get k10UsbHint => '使用机身 USB 数据线并进入 USB 写频。USB 可读写设置，实时 APRS 收包使用蓝牙。';

  @override
  String get k10HistoryTitle => '电台 APRS 历史';

  @override
  String get k10HistoryInbox => '收件箱';

  @override
  String get k10HistoryOutbox => '发件箱';

  @override
  String get k10HistoryReports => '信标与报告';

  @override
  String get k10HistoryAuto => '连接后自动补录';

  @override
  String get k10HistoryAutoPaused => '蓝牙读取失败，自动补录已暂停。手动读取成功后会恢复自动补录。';

  @override
  String get k10HistoryMinutes => '最近 15 分钟';

  @override
  String k10HistoryHours(int hours) {
    return '最近 $hours 小时';
  }

  @override
  String get k10HistoryEmpty => '还没有本机历史记录。';

  @override
  String get k10HistoryNoTime => '机身时间未知';

  @override
  String get k10HistoryLocal => '手动读取当前分类。记录保存在本机。';

  @override
  String get k10HistoryFirmware => '机身历史读取支持中文 8.01.49 起的 8.01 系列及英文 8.02 系列。';

  @override
  String get k10HistoryFailed => '读取或保存历史失败。确认电台处于对应写频模式后再试。';

  @override
  String get k10ChannelAprs => '存储信道的 APRS 设置';

  @override
  String get k10ChannelNumber => '机身信道编号（1–999）';

  @override
  String get k10ChannelRx => '本信道接收 APRS';

  @override
  String get k10ChannelPtt => 'PTT 信标（BOT 按下 / EOT 松开）';

  @override
  String get k10ChannelTxPreset => 'APRS 发射信道';

  @override
  String k10ChannelCorresponding(String channel) {
    return '对应信道 $channel';
  }

  @override
  String get k10ChannelCurrent => '当前信道';

  @override
  String get k10AprsFinishDraft => '当前只能编辑一组设置。请保存当前修改，或将修改项恢复原值。';

  @override
  String get k10ChannelEmpty => '这个存储信道为空。请输入一个已保存的机身信道编号。';

  @override
  String get k10UsbLineCodingFailed =>
      '无法配置 K10 Pro 的 USB 串口。请确认电台已进入 USB 写频模式，然后重新连接。';

  @override
  String get k10AprsBeacon => '信标设置';

  @override
  String get k10AprsFormat => '信标格式';

  @override
  String get k10AprsSource => '信标位置来源';

  @override
  String get k10AprsNormalFormat => '普通 APRS';

  @override
  String get k10AprsRadioGps => '电台 GPS';

  @override
  String get k10AprsFixed => '固定信标位置';

  @override
  String get k10AprsPositionFieldsHint =>
      '下面经纬度和海拔来自电台保存的固定信标配置，不是机身 GPS 实时读数。选择电台 GPS 或手机位置不会自动更新这些字段；空值表示该固定字段未设置或无效。';

  @override
  String get k10AprsAppPosition => 'APP 当前有效定位';

  @override
  String get k10AprsFillFixedPosition => '用 APP 当前位置填写固定信标';

  @override
  String get k10AprsFillFixedHint =>
      '只填写草稿，不改变位置来源，不发射也不保存。固定信标请选「固定信标位置」后保存；手机位置请选对应来源、保存后再同步。';

  @override
  String get k10AprsPhone => '手机位置';

  @override
  String get k10AprsPhoneHint => '先保存手机位置来源，再同步 APRSLocus 当前位置。电台重启后需重新同步。';

  @override
  String get k10AprsSyncPosition => '同步当前位置';

  @override
  String get k10AprsPositionSynced => '当前位置已同步到电台。';

  @override
  String get k10AprsNoFix => 'APRSLocus 暂无有效定位。';

  @override
  String get k10AprsGap => '最短信标间隔';

  @override
  String get k10AprsInterval => '定时信标周期';

  @override
  String get k10AprsIntervalHint => '0–7200 秒，0 为关闭定时信标';

  @override
  String get k10AprsSymbol => '电台图标编号';

  @override
  String get k10AprsSidetone => '发包侧音';

  @override
  String get k10AprsDestinationSsid => '目的 SSID';

  @override
  String get k10AprsComment => '信标备注';

  @override
  String get k10AprsMessageId => '短信序号';

  @override
  String get k10AprsAutoReply => '自动回复';

  @override
  String get k10AprsReplyDelay => '自动回复延时';

  @override
  String get k10AprsReplyText => '自动回复内容';

  @override
  String get k10AprsFilter => '电台接收过滤';

  @override
  String get k10AprsPresets => 'APRS 预设频率与发射参数';

  @override
  String get k10AprsPreset => '预设频率';

  @override
  String get k10AprsBandwidth => '预设带宽';

  @override
  String get k10AprsPower => '预设功率';

  @override
  String get k10AprsLow => '低功率';

  @override
  String get k10AprsHigh => '高功率';

  @override
  String get k10AprsPreamble => '发包前导';

  @override
  String get k10AprsTone => '发送亚音类型';

  @override
  String get k10AprsToneValue => '发送亚音值';

  @override
  String get k10AprsOff => '关闭';

  @override
  String get k10AprsItem => '项目';

  @override
  String get k10TxTitle => '蓝牙 APRS 发射';

  @override
  String get k10TxAuto => '自动发射信标';

  @override
  String get k10TxHint =>
      '信标使用手机当前位置。自动发射沿用应用的上报间隔，至少间隔 30 秒，断开蓝牙后关闭。发射使用电台当前设置，请先确认频率。';

  @override
  String get k10TxNativeTimer => '要由手机自动发射，请先将电台的定时信标周期设为 0 并保存，避免重复发射。';

  @override
  String get k10TxInvalid => '请检查呼号、位置或报文长度。短信限 67 个可打印 ASCII 字符，不含左花括号。';

  @override
  String get k10TxAccepted => '电台已接受发射请求，尚未确认空中接收。';

  @override
  String get k10TxRejected => '电台拒绝发射。请检查发射信道、电量和机身设置。';

  @override
  String get k10TxUncertain => '本次发射未收到电台应答。短信的送达状态以对方回执为准。';

  @override
  String get k10TxCancelled => '发射已取消。';

  @override
  String get pkwdwplBindTitle => '设备绑定与状态';

  @override
  String get pkwdwplBindSubtitle => '选择输出航点语句（\$PKWDWPL / \$GPWPL）的串口 / 蓝牙端口';

  @override
  String get pkwdwplRxOnly => '只收不发';

  @override
  String get pkwdwplReadOnly => '只读接收中 · 本机不会发射任何报文';

  @override
  String get deviceConflictTitle => '两条链路绑定了同一台设备';

  @override
  String get deviceConflictDesc => 'TNC 与航点链路绑同一台设备会互相抢数据（能发不能收），请换一台设备。';

  @override
  String get deviceInUseByTnc => '已被 TNC 使用，不能重复绑定';

  @override
  String get deviceInUseByPkwdwpl => '已被 航点 使用，不能重复绑定';

  @override
  String rxOnlyBanner(String arg) {
    return '$arg 已连接 · 仅接收（当前发射来源未连接）';
  }

  @override
  String get pkwdwplTip =>
      '电台菜单里把 PC / GPS 口输出设为 \"\$PKWDWPL\"（Kenwood）或 \"\$GPWPL\"（Yaesu），一般 4800 8N1。';

  @override
  String get pkwdwplStrictChecksum => '严格校验和（不符即丢弃）';

  @override
  String get pkwdwplStrictChecksumTip =>
      '默认关闭：校验不符只标注、不丢句；本地线缆上的不符多半是固件与手册有出入。';

  @override
  String get pkwdwplErrReadOnly => '只读链路，不能发射';

  @override
  String get pkwdwplStatTitle => '航点接收';

  @override
  String pkwdwplStats(String rx) {
    return '已收航点 $rx 条';
  }

  @override
  String get pkwdwplStatRejected => '丢弃/无效语句';

  @override
  String get pkwdwplStatMismatch => '校验和不符';

  @override
  String get pkwdwplStatIgnored => '其它 NMEA 语句（已忽略）';

  @override
  String get pkwdwplLogEmpty => '暂无 航点 日志';

  @override
  String get tncBindTitle => '蓝牙 TNC';

  @override
  String get tncBindSubtitle => '绑定并连接电台侧的 TNC';

  @override
  String get tncFraming => '链路帧格式';

  @override
  String get tncFramingKiss => '标准 KISS';

  @override
  String get tncFramingAx25 => 'AX.25 HDLC 原始帧';

  @override
  String get tncFramingUvK10 => '泉盛 K10 Pro（BLE 读取）';

  @override
  String get tncFramingUvK10Tip =>
      '泉盛 K10 Pro 的 BLE 是自定义帧，不是 KISS，只读取。绑定名含 K10 会自动切换。';

  @override
  String get tncFramingTip =>
      '八重洲 DATA / PACKET 输出 0x7E 原始帧时选 AX.25；KISS 参数不下发。';

  @override
  String get tncFramingRawHint => '原始帧模式：发射时序由电台控制，KISS 参数与 RETURN 已禁用。';

  @override
  String get tncFramingChanged => '帧格式已切换，重连后生效';

  @override
  String get tncInitRawTip => '原始帧模式通常不需要初始化串；只有电台要求先进入 DATA/PACKET 模式时才填。';

  @override
  String get tncBoundDevice => '已绑定设备';

  @override
  String get tncNotBound => '未绑定设备';

  @override
  String get tncScanPaired => '扫描设备（蓝牙已配对 + USB 串口）';

  @override
  String get tncNoPaired => '未找到设备 · 请先在系统蓝牙设置里配对 TNC，或插上 USB 串口线（OTG）';

  @override
  String get tncUnbind => '解除绑定';

  @override
  String get tncConnectAction => '连接 TNC';

  @override
  String get tncRestart => '重启链路';

  @override
  String get tncSupportedNo => '当前平台暂不支持 TNC 链路';

  @override
  String get tncNeedPermission => '需要蓝牙权限（扫描蓝牙设备用）；只用 USB 串口可忽略，插线时系统会单独弹出授权';

  @override
  String get tncOpenFailedHint => '打开设备失败 · Windows 的 COM 口是独占设备，请确认没有被其他软件占用';

  @override
  String tncStats(String rx, String tx) {
    return '收 $rx 帧 · 发 $tx 帧';
  }

  @override
  String get tncLog => '链路日志';

  @override
  String get tncLogEmpty => '暂无日志';

  @override
  String get kissParamsTitle => 'KISS 参数';

  @override
  String get kissParamsSubtitle => '直接下发到 TNC 的链路层参数';

  @override
  String get kissTxDelay => '发射延时 (ms)';

  @override
  String get kissTxDelayTip => 'KISS TXDELAY，单位 10ms。发射前留给自己 PTT 建立的时间';

  @override
  String get kissTxTail => '发射尾音 (ms)';

  @override
  String get kissTxTailTip => 'KISS TXTAIL，单位 10ms。某些电台需要尾部保持才能收全';

  @override
  String get kissPersistence => '持续度 P';

  @override
  String get kissPersistenceTip => 'KISS PERSISTENCE，0-255。越小越礼让，共用信道时能减少碰撞';

  @override
  String get kissSlotTime => '时隙 (ms)';

  @override
  String get kissSlotTimeTip => 'KISS SLOTTIME，单位 10ms。与持续度共同决定信道竞争节奏';

  @override
  String get kissFullDuplex => '全双工';

  @override
  String get kissFullDuplexTip => 'KISS FULLDUPLEX，普通电台必须关闭（同时收发会互相干扰）';

  @override
  String get kissChannel => '信道 / KISS 端口';

  @override
  String get kissChannelTip => '多信道 TNC 才有多端口，单信道电台保持 0';

  @override
  String get kissMaxFrame => '帧长上限 (字节)';

  @override
  String get kissMaxFrameTip => '超过此长度的报文不会发出（1200bd 下 AX.25 单帧约 330 字节）';

  @override
  String get kissHardwareCmd => '厂商命令码';

  @override
  String get kissHardwareVal => '参数值';

  @override
  String get kissHardwareTip => 'KISS SETHARDWARE (0x06)，厂商自定义；-1 表示不下发';

  @override
  String get kissApplyParams => '下发参数';

  @override
  String get kissParamsSent => 'KISS 参数已下发';

  @override
  String get kissBackToCommand => '回到 TNC 命令模式';

  @override
  String get kissBackToCommandTip =>
      '发送 RETURN (0x0F)。多数 KISS TNC 会就此停止转发，需重启链路才恢复';

  @override
  String get rfToCall => 'ToCall（目的呼号）';

  @override
  String get rfToCallTip =>
      '外部硬件/射频报文头里的目的呼号。默认 APALOC；按 TNC/电台要求填，例如 APRS、APDW15。';

  @override
  String get kissRfPath => '射频中继路径';

  @override
  String get kissRfPathTip => '射频上使用的中继，如 WIDE1-1,WIDE2-1；留空则不指定';

  @override
  String get kissRfBeacon => '允许射频信标';

  @override
  String get kissRfBeaconTip => '打开后才会在射频上定时发射位置。发射需以自己的呼号并在执照范围内操作';

  @override
  String get kissAutoAck => '自动回复 ACK';

  @override
  String get kissAutoAckTip => '关闭后不回应收到的消息回执，可减少射频占用';

  @override
  String get kissAutoReconnect => '断开后自动重连';

  @override
  String get kissNeedConnected => '请先连接 TNC';

  @override
  String get tncSwitchOn => '已开启';

  @override
  String get tncSwitchOff => '已关闭';

  @override
  String get connTncSourceHint => 'TNC 模式下不使用服务器与过滤器，相关设置已停用';

  @override
  String get connectTncBar => '点「连接」建立 TNC 链路';

  @override
  String connectingToTnc(String name) {
    return '正在连接 TNC · $name';
  }

  @override
  String get tncMsgTitle => '射频（TNC）模式';

  @override
  String get tncMsgDesc => '射频信道是共享资源，消息能力相应受限';

  @override
  String get tncGroupDisabled => '射频模式不支持群聊广播';

  @override
  String tncMsgLimitHint(String n) {
    return '单条限 $n 字符（APRS 消息规范）';
  }

  @override
  String get tncMsgTooLong => '超出射频模式单条消息长度上限';

  @override
  String get licenseSection => '许可证声明';

  @override
  String get licenseName => 'GNU GPL v3';

  @override
  String get licenseStatement =>
      '本软件依据 GNU GPL v3 开源许可证发布。你可以在遵守许可证条款的前提下运行、研究、修改和再分发本软件；修改和再分发时须遵守 GPL v3 的相应义务。本软件不附带任何担保。';

  @override
  String get licenseText => '查看许可证';

  @override
  String get oobeAgreeTitle => '用户协议与许可';

  @override
  String get oobeAgreeBody => '欢迎使用 APRSlocus！在使用前，请阅读并同意以下条款。';

  @override
  String get oobeAgreeCheck => '我已阅读并同意《用户协议》与 GPL-3.0 开源许可证';

  @override
  String get oobeAgreeNeed => '请先阅读并勾选同意《用户协议》';

  @override
  String get oobeDeclineExit => '不同意并退出';

  @override
  String get userAgreement => '用户协议';

  @override
  String get beaconWarnTitle => '信标间隔过短';

  @override
  String get beaconWarnBody =>
      'APRS-IS 建议移动站信标间隔不低于 60 秒。过快的上报可能被视为滥用并导致服务器断开连接。是否仍要使用该间隔？';

  @override
  String get beaconWarnKeep => '仍然使用';

  @override
  String get beaconWarnFix => '改回 60 秒';

  @override
  String get features => '功能特性';

  @override
  String get openSource => '开源致谢';

  @override
  String get feedback => '用户反馈';

  @override
  String get feedbackEntryDesc => '到仓库提 Issue';

  @override
  String get openLinkFailed => '打开链接失败';

  @override
  String get officialWebsite => '官方网站';

  @override
  String get projectRepo => '项目仓库';

  @override
  String get testMembers => '测试成员';

  @override
  String get aiSupport => 'AI 算力支持';

  @override
  String get copyAppInfo => '复制应用信息';

  @override
  String get appInfoCopied => '已复制应用信息';

  @override
  String get shareApp => '分享 APRSlocus';

  @override
  String get shareToSystem => '分享到系统';

  @override
  String get shareToSystemDesc => '微信 / QQ / 短信等';

  @override
  String get copyShareText => '复制分享文案';

  @override
  String get openDownload => '打开下载页';

  @override
  String get shareTextCopied => '分享文案已复制，可粘贴发送给好友';

  @override
  String get shareText =>
      'APRSlocus · 业余无线电 APRS 定位追踪与地图 📡 实时台站追踪、消息收发、信标上报，Android / Windows 全平台可用。 官网：https://aprslocus.theez.top/ 下载：https://github.com/dariondong/APRSLocus/releases';

  @override
  String get enterCallsign => '请输入你的呼号';

  @override
  String get enterValidCall => '请输入有效呼号';

  @override
  String get stationSettings2 => '电台设置';

  @override
  String get beaconSettings => '定位上报';

  @override
  String get displaySettings2 => '显示设置';

  @override
  String get chatSettings2 => '聊天设置';

  @override
  String get dataSettings2 => '数据设置';

  @override
  String get advancedSettings2 => '高级设置';

  @override
  String get connectionSettings2 => '服务器';

  @override
  String get myCallsign => '我的呼号';

  @override
  String get beaconEnabled => '自动上报';

  @override
  String get smartBeacon => '智能信标(按速度分档)';

  @override
  String get packetConsole => '数据包控制台';

  @override
  String get rawMode => '原始模式';

  @override
  String get parsedMode => '解析模式';

  @override
  String get position => '位置';

  @override
  String get statusType => '状态';

  @override
  String get objectType => '对象';

  @override
  String packetStats(Object ppm, Object rx, Object tx) {
    return '收 $rx · 发 $tx · $ppm/分';
  }

  @override
  String get searchPacket => '搜索呼号、目的地或原始内容…';

  @override
  String get noMatchingPackets => '没有匹配的数据包';

  @override
  String get inject => '注入';

  @override
  String get manualInject => '手动注入 APRS 数据包';

  @override
  String get injected => '已注入数据包';

  @override
  String get clearedPackets => '已清除数据包';

  @override
  String get clearPackets => '清除数据包';

  @override
  String noPositionInfo(Object call) {
    return '$call 暂无位置信息（数据包未含位置）';
  }

  @override
  String get copiedPacket => '已复制数据包';

  @override
  String get mapPickMode => '地图选点模式';

  @override
  String get mapPickDesc => '点击地图选择我的位置';

  @override
  String foundStations(Object count, Object q) {
    return '找到 $count 台匹配「$q」';
  }

  @override
  String get tapMapHint => '点击地图查看台站 · 双指缩放';

  @override
  String myLocationPanel(Object call) {
    return '我的位置 · $call';
  }

  @override
  String get speedLabel => '速度';

  @override
  String get courseLabel => '航向';

  @override
  String get telemetryTitle => '速度 / 高度变化';

  @override
  String get range10m => '10 分钟';

  @override
  String get range30m => '30 分钟';

  @override
  String get range1h => '1 小时';

  @override
  String get range3h => '3 小时';

  @override
  String get rangeAll => '全部';

  @override
  String get beaconIntervalLabel => '上报间隔';

  @override
  String get beaconsSentLabel => '已上报';

  @override
  String get nextBeaconLabel => '下次上报';

  @override
  String positionBeacon(Object grid) {
    return '位置信标 · 网格 $grid';
  }

  @override
  String get manualBeacon => '手动上报';

  @override
  String get mapPickNow => '地图选点';

  @override
  String pickedCoord(Object grid, Object lat, Object lng) {
    return '已在地图选点 · $lat, $lng · 网格 $grid';
  }

  @override
  String onlineCount(Object count) {
    return '$count 在线';
  }

  @override
  String movingCount(Object count) {
    return '$count 移动';
  }

  @override
  String stationCount(Object count) {
    return '$count 台站';
  }

  @override
  String get locateMe => '定位';

  @override
  String get layerFilter => '图层筛选';

  @override
  String get showAll => '全部显示';

  @override
  String get otherType => '其他';

  @override
  String zoomLevel(Object z) {
    return '缩放 $z';
  }

  @override
  String get datumGcj => 'GCJ-02';

  @override
  String get datumWgs => 'WGS-84';

  @override
  String distKm(Object d) {
    return '距离 ${d}km';
  }

  @override
  String get noStationInView => '该区域暂无台站 · 点击显示全部';

  @override
  String get noStationHelp => '该区域暂无台站 · 点击查看帮助';

  @override
  String get mapHelpTitle => '地图帮助';

  @override
  String get mapHelpIntro => '当前视野内没有台站。可能原因：未连接 APRS-IS、接收范围较小或附近暂无活跃台站。';

  @override
  String get mapHelpMove => '拖动 / 缩放：单指拖动地图，双指或滚轮缩放';

  @override
  String get mapHelpStation => '查看台站：点击标记选中并居中，双击打开详情';

  @override
  String get mapHelpLayer => '图层与底图：右上角按钮筛选台站类型、切换地图样式';

  @override
  String get mapHelpLocate => '定位：点击右下角「定位到我」回到当前位置';

  @override
  String get mapHelpSearch => '搜索：顶部搜索框输入呼号可快速定位台站';

  @override
  String get allChangelog => '全部更新日志';

  @override
  String get tapToView => '双击信标查看更多';

  @override
  String get beaconNow => '手动上报';

  @override
  String get meLabel => '我';

  @override
  String get mapZoomIn => '放大';

  @override
  String get mapZoomOut => '缩小';

  @override
  String get mapHome => '回到中心';

  @override
  String get mapLocate => '定位';

  @override
  String get mapLayers => '图层';

  @override
  String get featureLiveMap => '在线地图';

  @override
  String get featureLiveMapDesc => 'GCJ-02 坐标，流畅的缩放与拖拽体验';

  @override
  String get featureGps => 'GPS 定位';

  @override
  String get featureGpsDesc => '原生 Android 定位，无需 Google 服务';

  @override
  String get featureBeacon => '信标发送';

  @override
  String get featureBeaconDesc => '自定义内容、频率、符号，支持 APRS 标准格式';

  @override
  String get featureMsg => '消息收发';

  @override
  String get featureMsgDesc => '瀑布流 + 会话模式，支持中文和自动应答';

  @override
  String get featureAutoConnect => '自动连接';

  @override
  String get featureAutoConnectDesc => '公共服务器自动连接，后台保持在线';

  @override
  String get featureLayerFilter => '图层筛选';

  @override
  String get featureLayerFilterDesc => '按类型筛选：移动、固定、中继、气象、FMO';

  @override
  String get featureFmo => 'FMO 台站';

  @override
  String get featureFmoDesc => '自动识别 FMO 数据，显示结构化信息';

  @override
  String get osFlutter => 'Flutter';

  @override
  String get osFlutterDesc => 'Google 跨平台 UI 框架';

  @override
  String get osAmap => '高德地图';

  @override
  String get osAmapDesc => '地图瓦片服务';

  @override
  String get osAprs => 'APRS-IS';

  @override
  String get osAprsDesc => '全球 APRS 数据网络';

  @override
  String get osHam => '业余无线电';

  @override
  String get osHamDesc => '所有 APRS 爱好者的贡献';

  @override
  String get authorName => 'Darion';

  @override
  String get authorCall => '呼号';

  @override
  String get website => '网站';

  @override
  String get sponsorAuthor => '作者 BG7LZQ';

  @override
  String get sponsorAuthorItems => '利用课余时间开发维护本项目';

  @override
  String get sponsorGroup => 'STUDENT HAMS 群组';

  @override
  String get sponsorGroupItems => '感谢群组的资金赞助支持';

  @override
  String get sponsorBgp => 'BG7PGW';

  @override
  String get sponsorBgpItems => '感谢赞助的蜜雪冰城一杯 🧋';

  @override
  String get sponsorEvery => '每一位支持者';

  @override
  String get sponsorEveryItems => '你们的每一份支持都是动力';

  @override
  String get donateWechat => '微信赞赏';

  @override
  String get donateWechatDesc => '长按保存赞赏码 · 点击放大';

  @override
  String get donateAlipay => '支付宝赞赏';

  @override
  String get donateAlipayDesc => '联系作者获取赞赏码';

  @override
  String get nonprofitNote => '本项目为非盈利学习交流项目 赞助仅用于服务器与开发成本';

  @override
  String get myStation => '我的电台';

  @override
  String get callSsid => '呼号 · SSID';

  @override
  String get ssid => 'SSID';

  @override
  String get ssidDesc => 'SSID 是呼号后缀用于标识设备，如 BG7ABC-9 中的 -9';

  @override
  String get callComment => '台站备注';

  @override
  String get callCommentHint => '信标发送时的备注内容';

  @override
  String get callSymbol => '台站符号';

  @override
  String get callSymbolDesc => '符号随位置信标一起发送';

  @override
  String get autoReply => '自动应答';

  @override
  String get sendBeacon => '发送信标';

  @override
  String get mapTypeDesc =>
      '「地图 2.0（矢量）」使用客户端实时矢量渲染，数据量小、缩放清晰；栅格图源为在线瓦片，画质取决于网络。';

  @override
  String get offlineLoading => '加载中…';

  @override
  String get offlineMap => '离线地图';

  @override
  String get offlineMapDesc => '把地图瓦片预先下载到本机，没有网络时也能看地图';

  @override
  String get offlineMapFooter => '瓦片只保存在本机，不会上传；不同图源的瓦片分开缓存';

  @override
  String get offlineRegions => '离线区域';

  @override
  String get offlineRegionsDesc => '已下载的区域可在地图上离线查看';

  @override
  String get offlineNew => '新建区域';

  @override
  String get offlineNoRegions => '还没有离线区域';

  @override
  String get offlineNoRegionsHint => '点右上角「新建区域」，把常去的地方下载下来';

  @override
  String get offlineCacheUsage => '瓦片缓存';

  @override
  String get offlineCacheUsageDesc => '浏览地图时自动缓存，也可手动下载区域';

  @override
  String get offlineClearCache => '清除全部瓦片缓存';

  @override
  String get offlineClearCacheConfirm => '清除全部已下载的地图瓦片？';

  @override
  String get offlineClearCacheConfirmBody =>
      '已下载的瓦片会被删除，区域记录会保留（需要重新下载才能离线查看）。';

  @override
  String get offlineAreaHint => '当前画面范围就是下载范围';

  @override
  String get offlineSource => '图源';

  @override
  String get offlineName => '名称';

  @override
  String get offlineNameHint => '例如：家附近';

  @override
  String get offlineStartDownload => '开始下载';

  @override
  String get offlineStatusPending => '等待下载';

  @override
  String get offlineStatusRunning => '下载中';

  @override
  String get offlineStatusPaused => '已暂停';

  @override
  String get offlineStatusDone => '已完成';

  @override
  String get offlineStatusCanceled => '已取消';

  @override
  String get offlineStatusFailed => '下载失败';

  @override
  String get offlinePause => '暂停';

  @override
  String get offlineResume => '继续';

  @override
  String get offlineCancelDownload => '取消';

  @override
  String get offlineDeleteKeepTiles => '仅删除记录（保留已下载瓦片）';

  @override
  String get offlineDeleteWithTiles => '删除记录并删除瓦片';

  @override
  String get offlineDownloadBusy => '已有下载任务在进行，请先等待或取消';

  @override
  String get offlineCacheSwitch => '缓存地图瓦片';

  @override
  String get offlineCacheSwitchDesc => '浏览地图时把瓦片存到本机，之后可离线查看';

  @override
  String get offlineOnlySwitch => '仅使用离线瓦片';

  @override
  String get offlineOnlySwitchDesc => '不再从网络加载瓦片，只用已下载/已缓存的图（省流量）';

  @override
  String get offlineCacheDisabled => '瓦片缓存不可用（当前平台不支持）';

  @override
  String get offlineSwitchFirst => '请先打开「缓存地图瓦片」';

  @override
  String get offlineOnlyWarn => '已开启「仅使用离线瓦片」，地图可能显示不全';

  @override
  String offlineTilesDownloaded(String n) {
    return '已下载 $n 张瓦片';
  }

  @override
  String offlineZoomLevels(String min, String max) {
    return '$min–$max 级';
  }

  @override
  String offlineEstimate(String tiles, String size) {
    return '约 $tiles 张瓦片 · 约 $size';
  }

  @override
  String offlineTooManyTiles(String tiles) {
    return '范围太大（约 $tiles 张瓦片），请缩小范围或降低最大层级';
  }

  @override
  String offlineDeleteRegionConfirm(String name) {
    return '删除离线区域「$name」？';
  }

  @override
  String offlineDeleteTileCount(String n) {
    return '将删除约 $n 张瓦片';
  }

  @override
  String offlineDeletingTiles(String done, String total) {
    return '正在删除 $done/$total';
  }

  @override
  String offlineFailedCount(String n) {
    return '$n 张失败';
  }

  @override
  String offlineTileProgress(String done, String total) {
    return '$done/$total 张';
  }

  @override
  String get msgHistory => '消息记录';

  @override
  String get statistics => '统计';

  @override
  String get clearData => '清除数据';

  @override
  String get favorites => '收藏/手动';

  @override
  String get favoriteStations => '收藏台站';

  @override
  String get manualStations => '手动台站';

  @override
  String get wgs84 => 'WGS-84';

  @override
  String get gcj02 => 'GCJ-02';

  @override
  String get onlyWgs84 => '仅标准 WGS-84';

  @override
  String get contactList => '联系人';

  @override
  String get contactDesc => '消息/联系人相关的过滤规则';

  @override
  String get dataClearDesc => '清除消息、数据包、台站等本地数据';

  @override
  String get advancedDesc => '实验室与开发者工具';

  @override
  String get labDesc => '实验室功能仍在测试中，可能影响使用体验。默认锁定竖屏，开启后支持横屏。';

  @override
  String get systemLog => '系统日志';

  @override
  String get devDesc => '开发者调试工具';

  @override
  String get simData => '启用模拟数据（演示台站/数据包）';

  @override
  String get rxTx => '收包 / 发包';

  @override
  String get stationCount2 => '台站数量';

  @override
  String get appInfo => '应用信息';

  @override
  String get clearMessages => '清空全部聊天记录';

  @override
  String get clearPackets2 => '清除数据包';

  @override
  String get clearStations => '清除台站列表';

  @override
  String get stationListDesc => '收到的台站与它们的轨迹，保存在本机';

  @override
  String clearStationsConfirm(String n) {
    return '确定清除全部台站（$n 个）？不可恢复，消息 / 日志 / 数据包不受影响。';
  }

  @override
  String get stationsCleared => '已清除台站列表';

  @override
  String get clearCache => '清除缓存';

  @override
  String get resetAll => '重置全部设置';

  @override
  String get resetAllDesc => '恢复出厂设置';

  @override
  String get dataPersistence => '台站持久化';

  @override
  String get autoSaveStations => '自动保存台站数据';

  @override
  String get gridFormat => '网格格式';

  @override
  String get coordsFormat => '坐标格式';

  @override
  String get appVersion => '版本';

  @override
  String get appVersionDesc => '当前应用版本';

  @override
  String get stationDetail => '台站详情';

  @override
  String get backToTop => '回到顶部';

  @override
  String get installApk => '安装 APRSlocus';

  @override
  String get install => '安装';

  @override
  String get cancelInstall => '取消';

  @override
  String get openFolder => '打开目录';

  @override
  String get browse => '浏览';

  @override
  String get downloadUpdate => '下载更新';

  @override
  String get downloadNow => '立即下载';

  @override
  String get downloading => '下载中';

  @override
  String downloadProgress(Object p) {
    return '下载中 $p%';
  }

  @override
  String get downloadComplete => '下载完成';

  @override
  String get downloadFailed => '下载失败';

  @override
  String get installNow => '立即安装';

  @override
  String get installComplete => '安装完成';

  @override
  String get openInstallDir => '打开安装目录';

  @override
  String get deletePackage => '删除安装包';

  @override
  String deletePackageConfirm(Object file) {
    return '确定删除安装包 $file？';
  }

  @override
  String get deleteAllPackages => '删除全部安装包';

  @override
  String deleteAllPackagesWithCount(Object count) {
    return '删除全部安装包（$count 个）';
  }

  @override
  String deleteAllPackagesConfirm(Object count, Object size) {
    return '将删除本地已下载的 $count 个安装包（共 $size），确定？';
  }

  @override
  String get historyVersions => '历史版本';

  @override
  String get current => '当前';

  @override
  String get newVersion => '新版本';

  @override
  String get latestVersion => '当前已是最新版本';

  @override
  String get currentVersion => 'APRSlocus 当前版本';

  @override
  String get checking => '正在检查新版本…';

  @override
  String get checkingGitCode => '检查 GitCode 仓库';

  @override
  String get updateFailed => '检查更新失败';

  @override
  String get noUpdateFound => '当前已是最新版本';

  @override
  String get newVersionFound => '发现新版本';

  @override
  String get downloadAgain => '重新下载安装包';

  @override
  String get openDownloads => '打开下载目录';

  @override
  String get releaseNotes => '更新日志';

  @override
  String currentVsRepo(Object local, Object remote) {
    return '本地 v$local · 仓库最新 v$remote';
  }

  @override
  String installSize(Object os, Object size) {
    return '$os 安装包大小：$size';
  }

  @override
  String get alreadyDownloaded => '安装包已下载';

  @override
  String get downloadReady => '下载一份安装包';

  @override
  String get appInstallDir => '安装目录';

  @override
  String get runInstaller => '运行安装程序';

  @override
  String get downloadUpdateTip => '下载更新并自动打开';

  @override
  String get openDownloadFolder => '打开下载目录';

  @override
  String groupBubble(String name) {
    return '群·$name';
  }

  @override
  String get groupInviteTitle => '群组邀请';

  @override
  String groupInviteFrom(String from) {
    return '$from 邀请你加入群组';
  }

  @override
  String groupNameValue(String name) {
    return '群名：$name';
  }

  @override
  String groupCallsignValue(String call) {
    return '群呼号：$call';
  }

  @override
  String groupInviteAccepted(String name) {
    return '已接受邀请，加入 $name';
  }

  @override
  String get accept => '接受';

  @override
  String groupInviteRejected(String name) {
    return '已拒绝 $name 的邀请';
  }

  @override
  String get reject => '拒绝';

  @override
  String get appTagline => 'APRS 定位追踪';

  @override
  String gridValue(String grid) {
    return '网格 $grid';
  }

  @override
  String packetsPerMinute(int count) {
    return '$count/分';
  }

  @override
  String get demo => '演示';

  @override
  String nextBeaconIn(String time) {
    return '下次上报 $time';
  }

  @override
  String beaconCount(int count) {
    return '信标 $count 次';
  }

  @override
  String beaconSentAprsIs(String grid) {
    return '位置已上报 · 网格 $grid · 已发往 APRS-IS';
  }

  @override
  String beaconSentDemo(String grid) {
    return '位置已上报 · 网格 $grid · 演示';
  }

  @override
  String get getLocation => '获取定位';

  @override
  String get disconnect => '断开连接';

  @override
  String get connectAprsIs => '连接 APRS-IS';

  @override
  String get packetsReceived => '收包';

  @override
  String get passcodeUnverified => '登录未验证';

  @override
  String get passcodeWarning => 'Passcode 或账号口令可能不对，无法正常收发消息';

  @override
  String get goSettings => '去设置';

  @override
  String get connectingServer => '正在连接服务器…';

  @override
  String get notConnectedAprsServer => '未连接 APRS-IS 服务器';

  @override
  String connectingToServer(String server, int port) {
    return '正在连接 $server:$port…';
  }

  @override
  String get connectNearbyDesc => '连接后可接收附近台站定位与消息';

  @override
  String get connectAction => '连接';

  @override
  String get backgroundRunTip => '为保证后台持续定位，请在系统设置里允许后台运行、关闭省电优化。';

  @override
  String get connectedAprsIs => '已连接 APRS-IS';

  @override
  String get reselectPoint => '重新选点';

  @override
  String get disableClustering => '关闭聚合';

  @override
  String get enableClustering => '开启聚合';

  @override
  String get heatmap => '台站热力图';

  @override
  String get heatmapHint => '缩小地图后显示台站密度热力图';

  @override
  String get groupTracking => '群组跟踪';

  @override
  String get groupTrackingHint => '把关心的呼号编成组，在大地图上持续跟踪（车队 / 好友结伴），支持横屏。';

  @override
  String get newTrackGroup => '新建跟踪组';

  @override
  String get trackGroupNameHint => '组名，如：周末骑行';

  @override
  String get editTrackGroup => '编辑跟踪组';

  @override
  String get deleteTrackGroup => '删除跟踪组';

  @override
  String deleteTrackGroupConfirm(Object name) {
    return '确定删除跟踪组「$name」吗？';
  }

  @override
  String get pickTrackMembers => '选择成员（勾选要跟踪的呼号）';

  @override
  String get saveAndTrack => '保存并跟踪';

  @override
  String get trackGroupsEmptyHint => '还没有跟踪组，点「新建跟踪组」创建一组要跟踪的呼号。';

  @override
  String trackMemberSub(Object seen, Object type) {
    return '$type · $seen';
  }

  @override
  String get trackGroupEmpty => '组内成员暂无位置数据（未收到或未上报），点击下方可编辑成员。';

  @override
  String get trackActive => '在线';

  @override
  String get trackWaitingPos => '等待位置…';

  @override
  String get offlineShort => '离线';

  @override
  String get stoppedShort => '静止';

  @override
  String trackHeader(Object fixed, Object online, Object total) {
    return '$total 人 · $online 在线 · $fixed 已定位';
  }

  @override
  String get groupChatShort => '群组';

  @override
  String groupChatTitle(Object name) {
    return '群组 · $name';
  }

  @override
  String chatWithTitle(Object call) {
    return '与 $call 聊天';
  }

  @override
  String get chatToGroupHint => '发消息给全群…';

  @override
  String chatToHint(Object call) {
    return '发给 $call…';
  }

  @override
  String get noMessagesHint => '暂无消息，发一条吧';

  @override
  String trackModeFollow(Object call) {
    return '跟随 $call';
  }

  @override
  String get trackModeMe => '跟随我';

  @override
  String get trackModeFitAll => '全览保持中';

  @override
  String get fitAll => '全览';

  @override
  String get noStationsYet => '暂无台站数据，连接 APRS-IS 后即可选择。';

  @override
  String get noPackets => '暂无数据包';

  @override
  String secondsAgo(int count) {
    return '$count秒前';
  }

  @override
  String minutesAgo(int count) {
    return '$count分前';
  }

  @override
  String hoursAgo(int count) {
    return '$count小时前';
  }

  @override
  String daysAgo(int count) {
    return '$count天前';
  }

  @override
  String copiedCoordsValue(String coords) {
    return '已复制坐标：$coords';
  }

  @override
  String copiedGridValue(String grid) {
    return '已复制网格：$grid';
  }

  @override
  String distanceBearing(String distance, String bearing) {
    return '距我 ${distance}km · 方位 $bearing°';
  }

  @override
  String weatherDataValue(String data) {
    return '气象数据 · $data';
  }

  @override
  String get symbolLabel => '符号';

  @override
  String get digipeaterTapHint => '点击中继台跳转到对应台站';

  @override
  String get copiedFmoInfo => '已复制 FMO 信息';

  @override
  String get copiedAprslocusInfo => '已复制 APRSlocus 信息';

  @override
  String trackPoints(int count) {
    return '轨迹 ($count 点)';
  }

  @override
  String sendMessageTo(String call) {
    return '发消息给 $call…';
  }

  @override
  String get navigationUnavailable => '未安装地图应用，且无法打开其他地图应用';

  @override
  String stationNoData(String call) {
    return '台站 $call 尚未收到数据';
  }

  @override
  String get software => '软件';

  @override
  String get close => '关闭';

  @override
  String get nameLabel => '名称';

  @override
  String get viewSponsorDetails => '查看作者与赞助详情 →';

  @override
  String get thanks => '感谢';

  @override
  String get usageNotice => '本软件仅供业余无线电爱好者学习交流使用 请遵守当地无线电管理法规';

  @override
  String get licenseNotice => 'GNU GPL v3 开源协议 · Copyright © BG7LZQ';

  @override
  String appInfoText(String version) {
    return 'APRSlocus v$version 作者: BG7LZQ (Darion) 网站: Theez.top';
  }

  @override
  String get eggBg7lzq => '哎呦你干嘛~';

  @override
  String get eggCuriosityWorld => '请保持你的好奇心探索世界。';

  @override
  String get eggBg7pgw => '闹呢？';

  @override
  String get eggBg7lmw => '默不作声...';

  @override
  String get eggBg7osl => '你的胆子肥嘟嘟的';

  @override
  String get manualCallsignHint => '手动输入呼号添加';

  @override
  String get noPacketReceived => '未收到数据包';

  @override
  String get feedMode => '瀑布流';

  @override
  String get conversationMode => '会话';

  @override
  String get messageFeed => '消息瀑布流';

  @override
  String messageTotal(int count) {
    return '共 $count 条';
  }

  @override
  String get noMessages => '暂无消息';

  @override
  String get copiedClipboard => '已复制到剪贴板';

  @override
  String get groupShortLabel => '群';

  @override
  String get conversations => '会话';

  @override
  String get noConversations => '暂无会话';

  @override
  String get groupNotFound => '群组不存在';

  @override
  String get invite => '邀请';

  @override
  String get manage => '管理';

  @override
  String get noGroupMessages => '群组暂无消息';

  @override
  String get selectConversation => '选择会话开始聊天';

  @override
  String get newConversation => '新建会话';

  @override
  String get newConversationDesc => '输入呼号开始新的会话';

  @override
  String get callsignExample => '呼号，如 BG7ABC';

  @override
  String get start => '开始';

  @override
  String get broadcastMessage => '群发消息';

  @override
  String get noStations => '暂无台站';

  @override
  String get broadcastHint => '提示：每条消息会单独发送给每个接收人';

  @override
  String broadcastSent(int count) {
    return '已群发给 $count 人';
  }

  @override
  String get searchCallsign => '搜索呼号…';

  @override
  String get broadcastContentHint => '输入要群发的内容…';

  @override
  String get groupNameHint => '输入群组名称';

  @override
  String get create => '创建';

  @override
  String groupCallsignLine(String call) {
    return '群呼号: $call';
  }

  @override
  String get noMembers => '暂无成员';

  @override
  String get inviteMembersHint => '点击下方「邀请成员」添加';

  @override
  String get remove => '移除';

  @override
  String get inviteMembers => '邀请成员';

  @override
  String get deleteGroup => '删除群组';

  @override
  String deleteGroupConfirm(String name) {
    return '确定删除「$name」？此操作不可撤销。';
  }

  @override
  String get deleteConversation => '删除会话';

  @override
  String deleteConversationConfirm(Object call) {
    return '确定删除与 $call 的聊天记录吗？该会话将从列表中移除，此操作不可恢复。';
  }

  @override
  String clearGroupChatConfirm(Object name) {
    return '确定清空「$name」的聊天记录吗？此操作不可恢复。';
  }

  @override
  String memberOnlineCount(int members, int online) {
    return '$members 名成员 · $online 在线';
  }

  @override
  String get leaveGroup => '退出群组';

  @override
  String leaveGroupConfirm(String name) {
    return '确定退出「$name」？你将不再收到该群的消息。';
  }

  @override
  String leftGroup(String name) {
    return '已退出 $name';
  }

  @override
  String get leave => '退出';

  @override
  String inviteMembersTo(String name) {
    return '邀请成员到 $name';
  }

  @override
  String get manualCallsign => '手动输入呼号';

  @override
  String inviteSent(String call) {
    return '已发送邀请给 $call';
  }

  @override
  String get noMoreOnlineStations => '暂无更多在线台站';

  @override
  String get invited => '已邀请';

  @override
  String get tapToInvite => '点击邀请';

  @override
  String get done => '完成';

  @override
  String get addContact => '添加联系人';

  @override
  String get addContactDesc => '输入呼号手动添加到联系人列表';

  @override
  String contactAdded(String call) {
    return '已添加联系人 $call';
  }

  @override
  String get add => '添加';

  @override
  String get stationary => '静止';

  @override
  String get unknown => '未知';

  @override
  String get none => '无';

  @override
  String get manual => '手动';

  @override
  String get management => '管理';

  @override
  String get debugLabel => '调试';

  @override
  String get information => '信息';

  @override
  String get warning => '警告';

  @override
  String get errorLabel => '错误';

  @override
  String countTimes(int count) {
    return '$count 次';
  }

  @override
  String countItems(int count) {
    return '$count 个';
  }

  @override
  String countEntries(int count) {
    return '$count 条';
  }

  @override
  String aprsSymbolName(String symbol) {
    String _temp0 = intl.Intl.selectLogic(symbol, {
      'car': '汽车',
      'police': '警局',
      'person': '人',
      'digitalRepeater': '数字中继',
      'telephone': '电话',
      'dxCluster': 'DX 集群',
      'hfGateway': 'HF 网关',
      'smallAircraft': '小型飞机',
      'mobileSatellite': '移动卫星',
      'disabled': '残障',
      'snowmobile': '雪地摩托',
      'redCross': '红十字',
      'scouts': '童子军',
      'house': '房屋',
      'redX': '红叉',
      'redDot': '红点',
      'fire': '火警',
      'campground': '露营',
      'motorcycle': '摩托',
      'train': '火车',
      'fileServer': '文件服务器',
      'hurricane': '飓风',
      'dfTriangle': 'DF 三角',
      'postOffice': '邮局',
      'largeAircraft': '大型飞机',
      'weatherStation': '气象站',
      'satelliteDish': '卫星天线',
      'ambulance': '救护车',
      'bicycle': '自行车',
      'commandPost': '指挥中心',
      'fireStation': '消防站',
      'horse': '骑马',
      'fireTruck': '消防车',
      'glider': '滑翔机',
      'hospital': '医院',
      'fmoStation': 'FMO 台站',
      'jeep': '吉普',
      'truck': '卡车',
      'laptop': '笔记本',
      'micERepeater': 'Mic-E 中继',
      'node': '节点',
      'emergencyOps': '应急中心',
      'dog': '狗',
      'gridSquare': '网格',
      'repeaterTower': '中继塔',
      'boat': '船',
      'truckStop': '卡车停靠站',
      'semiTrailer': '半挂车',
      'van': '面包车',
      'waterStation': '供水站',
      'yagi': '八木天线屋',
      'shelter': '避难所',
      'rv': '房车',
      'weatherSymbol': '气象台',
      'balloon': '气球',
      'bus': '公交',
      'shuttle': '航天飞机',
      'policeCar': '警车',
      'sailboat': '帆船',
      'school': '学校',
      'lodging': '旅馆',
      'hotel': '酒店',
      'other': '未知',
    });
    return '$_temp0';
  }

  @override
  String symbolCategoryName(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'vehicles': '车辆 / 交通',
      'facilities': '建筑 / 设施',
      'weatherNature': '气象 / 自然',
      'emergencyRescue': '应急救援',
      'airWater': '飞行 / 水域',
      'communications': '通信 / 其他',
      'other': '其他',
    });
    return '$_temp0';
  }

  @override
  String countryName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'CN': '中国',
      'KR': '韩国',
      'JP': '日本',
      'US': '美国',
      'CA': '加拿大',
      'GB': '英国',
      'DE': '德国',
      'FR': '法国',
      'IT': '意大利',
      'ES': '西班牙',
      'RU': '俄罗斯',
      'AU': '澳大利亚',
      'NZ': '新西兰',
      'BR': '巴西',
      'AR': '阿根廷',
      'MX': '墨西哥',
      'ZA': '南非',
      'IN': '印度',
      'TH': '泰国',
      'SG': '新加坡',
      'MY': '马来西亚',
      'ID': '印度尼西亚',
      'PH': '菲律宾',
      'TW': '台湾',
      'HK': '香港',
      'MO': '澳门',
      'other': '未知',
    });
    return '$_temp0';
  }

  @override
  String get locationNotFixed => '未定位';

  @override
  String get simulatedLocation => '模拟位置';

  @override
  String get savedLocation => '已保存位置';

  @override
  String get locationFailed => '定位失败';

  @override
  String get locationStopped => '定位已停止';

  @override
  String get locationFixed => '已定位';

  @override
  String get locationPermission => '请授予定位权限…';

  @override
  String get gpsLocating => 'GPS 定位中…';

  @override
  String get webLocationUnsupported => 'Web 平台暂不支持自动定位，请手动输入坐标';

  @override
  String locationStreamError(String error) {
    return '定位流异常：$error';
  }

  @override
  String locationInitError(String error) {
    return '定位初始化失败：$error';
  }

  @override
  String get beaconDisabled => '已关闭';

  @override
  String get waitingForLocation => '等待定位';

  @override
  String get imminent => '即将';

  @override
  String get connTapToConnect => '未连接 · 点击播放按钮连接 APRS-IS';

  @override
  String get connManuallyDisconnected => '未连接 · 已手动断开';

  @override
  String connAutoReconnect(int seconds) {
    return '连接已断开 · $seconds秒后自动重连…';
  }

  @override
  String connConnectingTarget(String target) {
    return '正在连接 $target…';
  }

  @override
  String connOnline(String call) {
    return '已连接 · $call 在线';
  }

  @override
  String connRetry(int seconds) {
    return '连接失败 · ${seconds}s 后重试…';
  }

  @override
  String connPositionSent(String call) {
    return '已连接 · 位置已上报 ($call)';
  }

  @override
  String get connDemoBeacon => '未连接 · 位置已上报（模拟）';

  @override
  String get connPasscodeInvalid => '已连接 · 未验证（Passcode 可能错误）';

  @override
  String get mapTypeAmap => '高德地图';

  @override
  String get mapTypeAmapSatellite => '高德卫星';

  @override
  String get mapTypeVector => '矢量地图';

  @override
  String get amapGroup => '国内地图';

  @override
  String get domesticMaps => '国内地图';

  @override
  String get internationalMaps => '国际地图';

  @override
  String get metricUnits => '公制 (km/h, m)';

  @override
  String get coordDisplay => '坐标显示';

  @override
  String mapDefaultCoord(int level) {
    return '北京 · $level级';
  }

  @override
  String secondsValue(int count) {
    return '$count 秒';
  }

  @override
  String get stationSettingsDetail => '呼号、SSID、符号与备注';

  @override
  String get stationIdentity => '电台身份';

  @override
  String get aprsCallsignHint => 'APRS 呼号，如 BV2AAA';

  @override
  String get displayInfo => '显示信息';

  @override
  String get ssidSuffix => 'SSID 后缀';

  @override
  String get chooseSsidSuffix => '选择 SSID 后缀';

  @override
  String get mySymbol => '我的符号';

  @override
  String get moreSymbols => '更多符号';

  @override
  String get allAprsSymbols => '全部 APRS 符号';

  @override
  String get beaconSettingsDetail => 'GPS 来源、信标与手动定位';

  @override
  String get locationSource => '定位来源';

  @override
  String get useDeviceLocation => '使用设备定位';

  @override
  String get manualCoordinates => '手动输入坐标';

  @override
  String get locationMode => '定位模式';

  @override
  String get settingsLocModeSubtitle => '选择定位方式';

  @override
  String get locModeGps => '纯 GPS';

  @override
  String get locModeGpsDesc => '仅卫星定位，更省电';

  @override
  String get locModeGpsNetwork => 'GPS + 网络';

  @override
  String get locModeGpsNetworkDesc => '网络仅作兜底（GPS 停更时），粗定位不写轨迹';

  @override
  String get locModeNetwork => '纯网络';

  @override
  String get locModeNetworkDesc => '仅基站 / Wi-Fi，误差百米级；最省电，适合没有 GPS 的设备';

  @override
  String get locModeNetworkHint => '纯网络模式下只有基站 / Wi-Fi 定位：误差常在几百米，且不会写进轨迹与历史。';

  @override
  String get beaconingSection => '自动上报';

  @override
  String get beaconIntervalTip => '位置信标的发送间隔，至少 5 秒';

  @override
  String get beaconNetInterval => '纯网络上报间隔（秒）';

  @override
  String get beaconNetIntervalTip => '纯网络模式用固定间隔；网络定位没有可靠速度，不做智能信标。';

  @override
  String get beaconContent => '信标上报内容';

  @override
  String get beaconContentDesc => '随位置信标一起发送';

  @override
  String get beaconTripMileage => '本次里程';

  @override
  String get beaconTotalMileage => '累计里程';

  @override
  String get iosFeatureUnsupported =>
      'iOS 不支持经典蓝牙 / USB 串口链路（仅 MFi 认证配件可用），此功能无法开启。';

  @override
  String get phoneBattery => '手机电量';

  @override
  String get locationStatus => '定位状态';

  @override
  String get relocate => '重新定位';

  @override
  String get startGps => '开启 GPS 定位';

  @override
  String get trackingBeaconing => '定位运行中，正在持续上报位置';

  @override
  String get manualLocation => '手动定位';

  @override
  String get latitudeHint => '纬度 39.9042';

  @override
  String get longitudeHint => '经度 116.4074';

  @override
  String get invalidLatLng => '请输入有效经纬度';

  @override
  String myLocationSetGrid(String grid) {
    return '已设置我的位置，网格 $grid';
  }

  @override
  String get applyCoordinates => '应用坐标';

  @override
  String get pickOnMap => '在地图选点';

  @override
  String get manualLocationHelp => '无法自动定位时，可手动输入经纬度或用地图选点，用于信标上报与台站距离计算。';

  @override
  String get passcodeTip => 'APRS-IS 登录验证码，可在线生成；填 -1 表示未验证';

  @override
  String get websocketOptional => 'WebSocket URL（可选）';

  @override
  String get configChanged => '配置已修改';

  @override
  String get reconnectToApply => '重新连接后生效';

  @override
  String get reconnected => '已重新连接';

  @override
  String get connectFailedCheckConfig => '连接失败，请检查配置';

  @override
  String get rangeFilterDesc => '只接收设定范围内的台站数据包';

  @override
  String get filterCenterFollows => '过滤中心跟随我的位置';

  @override
  String get radiusTip => '接收半径（km），点“保存并应用”生效';

  @override
  String get maxStationsTip => '内存中保留的最大台站数量（默认不限制，可设更大值）';

  @override
  String filterSavedRadius(String saved, int radius) {
    return '$saved · 半径 ${radius}km';
  }

  @override
  String get receiveFilterDesc2 => '除范围过滤外，按国家/地区分组或精确呼号接收台站';

  @override
  String get receiveCountryDesc => '按呼号前缀批量接收某国家/地区全部台站';

  @override
  String get noCountriesSelected => '未选择国家/地区';

  @override
  String get receiveOthersDesc => '接收不匹配所选国家的特殊呼号台站';

  @override
  String get addCountry => '添加国家/地区';

  @override
  String get chatSettingsDetail => '消息、联系人与聊天数据';

  @override
  String get messageCountLabel => '消息条数';

  @override
  String get manageContacts => '管理联系人';

  @override
  String deleteAllChatsConfirm(int count) {
    return '确定要删除全部 $count 条聊天记录吗？此操作不可恢复。';
  }

  @override
  String get chatCleared => '聊天记录已清空';

  @override
  String get noContacts => '暂无联系人';

  @override
  String get addOrFavoriteContact => '点击右上角“添加”或在地图上收藏台站';

  @override
  String movingWithSpeed(String speed) {
    return '移动中 · $speed';
  }

  @override
  String get callsignMin3 => '呼号至少 3 个字符';

  @override
  String get deleteContact => '删除联系人';

  @override
  String deleteContactConfirm(String call) {
    return '确定删除联系人 $call？';
  }

  @override
  String contactDeleted(String call) {
    return '已删除 $call';
  }

  @override
  String get dataMaintenance => '数据维护';

  @override
  String get clearAllData => '清除所有数据';

  @override
  String get clearAllDataIntro => '此操作将删除以下所有本地数据：';

  @override
  String get chatHistory => '聊天记录';

  @override
  String get logs => '日志';

  @override
  String get irreversibleKeepSettings => '此操作不可恢复，连接设置和呼号不会被删除。';

  @override
  String get confirmClearAllData => '确认清除所有数据';

  @override
  String get clearAllDataConfirm => '确定要清除全部本地数据吗？此操作不可恢复。';

  @override
  String get allDataCleared => '所有数据已清除';

  @override
  String get confirmClear => '确认清除';

  @override
  String get allowLandscape => '允许手机横屏显示';

  @override
  String get packetParseTest => '数据包解析测试';

  @override
  String get packetParseHint =>
      '粘贴原始 APRS 包，如： BV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>Test station';

  @override
  String get parseAndApply => '解析并应用';

  @override
  String get oobePasscodeMissing => 'Passcode 未填写';

  @override
  String get oobePasscodeMissingDesc =>
      'Passcode 是 APRS-IS 登录验证码，用于识别你的呼号。默认 -1 可连接，但无法正常收发消息；建议到 https://aprs.cool/AprsPG 查询后填写。';

  @override
  String get continueAnyway => '仍然继续';

  @override
  String get fillPasscode => '去填写';

  @override
  String get oobeMapFeatureDesc => '在线地图瓦片，查看附近 APRS 台站与轨迹';

  @override
  String get oobeGpsFeatureDesc => '自动获取位置并发送信标到 APRS-IS';

  @override
  String get oobeMsgFeatureDesc => '与台站收发消息，支持自动应答';

  @override
  String get oobeIsFeatureDesc => '连接公共服务器，接收全球台站数据';

  @override
  String get oobeBackgroundTip =>
      '提示：为保证后台持续定位上报，请到系统设置中允许 APRSlocus 后台运行、关闭省电优化，并允许自启动。';

  @override
  String get oobeNextSteps => '接下来几步完成基础配置，随时可在设置中修改。';

  @override
  String get ssidDescShort => 'SSID 是呼号后面的数字标识，如 BG7ABC-9 中的 -9';

  @override
  String get ssidOptional => 'SSID 后缀（可选）';

  @override
  String get noSsid => '无后缀（基本呼号）';

  @override
  String fullCallsign(String call) {
    return '完整呼号：$call';
  }

  @override
  String get passcodeImportant => 'Passcode 非常重要';

  @override
  String get passcodeImportantDesc =>
      '正确的 Passcode 是接收群组消息和发送确认消息的前提。填 -1 虽然可以连接，但无法正常收发消息。';

  @override
  String get lookupPasscode => '点击查询你的 Passcode →';

  @override
  String get passcodeLookupHint => '输入你的呼号即可获取，例如 BV2AAA';

  @override
  String sendToGroupHint(String group) {
    return '发到 $group…';
  }

  @override
  String sendToCallHint(String call) {
    return '发给 $call…';
  }

  @override
  String get selectMessageReply => '点选消息以回复…';

  @override
  String get broadcastShort => '群发';

  @override
  String memberCount(int count) {
    return '$count 个成员';
  }

  @override
  String memberCountTap(int count) {
    return '$count 名成员 · 点击查看';
  }

  @override
  String get stepRecipients => '选人';

  @override
  String get stepContent => '内容';

  @override
  String get selectAllOnline => '全选在线';

  @override
  String get clearSelection => '取消全选';

  @override
  String get onlineOnly => '仅在线';

  @override
  String get noRecipients => '未选择接收人';

  @override
  String selectedRecipients(int count) {
    return '已选 $count 人';
  }

  @override
  String sendRecipientsList(int count, String calls) {
    return '将发送给 $count 人：$calls';
  }

  @override
  String get stepName => '名称';

  @override
  String get stepMembers => '成员';

  @override
  String get groupChatExplain => '群组使用群呼号广播消息，所有成员都能收到。创建后系统会自动生成群呼号并邀请你选择的成员。';

  @override
  String get noMembersSelected => '未选择成员';

  @override
  String get memberBlocked => '已屏蔽';

  @override
  String get memberJoined => '已加入';

  @override
  String get memberPending => '待确认';

  @override
  String get memberDeclined => '已拒绝';

  @override
  String get memberLeft => '已退出';

  @override
  String get memberTimeout => '超时';

  @override
  String get unblock => '解除屏蔽';

  @override
  String get block => '屏蔽';

  @override
  String get groupOwner => '群主';

  @override
  String systemMemberJoined(String call) {
    return '$call 加入了群组';
  }

  @override
  String systemMemberLeft(String call) {
    return '$call 离开了群组';
  }

  @override
  String systemInviteDeclined(String call) {
    return '$call 拒绝了邀请';
  }

  @override
  String get copyAllLogs => '复制全部日志';

  @override
  String copiedLogs(int count) {
    return '已复制 $count 条日志';
  }

  @override
  String get clearLogs => '清空日志';

  @override
  String get noLogs => '暂无日志';

  @override
  String get supportProject => '你们的支持让项目走得更远';

  @override
  String get continuousIteration => '持续迭代';

  @override
  String get continuousIterationDesc => '不断改进 APRSlocus 功能与体验';

  @override
  String get sponsorSupport => '赞助支持';

  @override
  String get sponsorMethods => '赞助方式';

  @override
  String qrCodeTitle(String title) {
    return '$title 赞赏码';
  }

  @override
  String get qrLoadFailed => '赞赏码图片加载失败';

  @override
  String get qrSaveWechat => '长按图片可保存 · 微信扫一扫赞赏';

  @override
  String get tapAnywhereClose => '点击任意处关闭';

  @override
  String vectorMapLoadFailed(String error) {
    return '矢量地图加载失败 $error';
  }

  @override
  String get loadingVectorMap => '加载矢量地图…';

  @override
  String get updateChannel => '更新渠道';

  @override
  String get updateChannelQinglingHint => '自建镜像通道（清零）';

  @override
  String serverReturned(int code) {
    return '服务器返回 $code';
  }

  @override
  String get invalidResponseData => '返回数据格式错误';

  @override
  String get noVersionsFound => '没有找到任何版本';

  @override
  String get noWindowsInstaller => '该版本没有 Windows 安装包';

  @override
  String get noApkInstaller => '该版本没有 APK 安装包';

  @override
  String get connectingEllipsis => '正在连接…';

  @override
  String downloadHttpError(int code) {
    return '下载失败：HTTP $code';
  }

  @override
  String downloadedBytes(String received, String total) {
    return '已下载 $received / $total';
  }

  @override
  String androidInstallHelp(String path) {
    return '安装包已下载到：$path 点击「安装」后按系统提示确认；若提示未知来源，请在系统设置里允许本应用安装。';
  }

  @override
  String windowsInstallHelp(String path) {
    return '安装包已保存到： $path 点击“立即运行”直接启动安装程序；也可以打开所在目录查看文件。';
  }

  @override
  String get openContainingFolder => '打开所在目录';

  @override
  String get runNow => '立即运行';

  @override
  String get cannotRunInstaller => '无法启动安装程序，请到所在目录手动打开';

  @override
  String get cannotLaunchInstaller => '无法启动安装器，请手动打开安装包';

  @override
  String get openPackageManually => '请在文件管理器中打开安装包';

  @override
  String cannotOpenPackage(String error) {
    return '无法打开安装包：$error';
  }

  @override
  String get installPermissionTitle => '需要允许安装应用';

  @override
  String get installPermissionDesc =>
      '检测到系统未允许 APRSlocus 安装应用。 请点击“去设置”，在“安装未知应用”中允许本应用安装应用，然后返回重新安装。';

  @override
  String get recheck => '重新检查';

  @override
  String newVersionTitle(String version) {
    return '发现新版本 v$version';
  }

  @override
  String repoLatestTitle(String version) {
    return '仓库最新版本 v$version';
  }

  @override
  String get checkingLatest => '正在检查最新版本…';

  @override
  String get connectingGitCode => '连接 GitCode 服务器';

  @override
  String get noReleaseNotes => '暂无更新说明';

  @override
  String noInstallerHistoryHint(String platform) {
    return '该版本暂无 $platform 安装包，请到历史版本中选择可下载的版本';
  }

  @override
  String get latestVersionLabel => '最新版本';

  @override
  String packageSize(String platform, String size) {
    return '$platform 安装包大小：$size';
  }

  @override
  String get updateContents => '更新内容';

  @override
  String get redownload => '重新下载';

  @override
  String get downloadInstaller => '下载安装包';

  @override
  String get downloadAndInstall => '下载并安装';

  @override
  String get localPackageExists => '本地已有一份安装包';

  @override
  String get packageDeleted => '安装包已删除';

  @override
  String versionCount(int count) {
    return '$count 个';
  }

  @override
  String get noInstaller => '无安装包';

  @override
  String get download => '下载';

  @override
  String get viewChangelog => '查看更新日志';

  @override
  String versionChangelog(String version) {
    return 'v$version 更新日志';
  }

  @override
  String get gotIt => '知道了';

  @override
  String get leaveAction => '退出';

  @override
  String localRepoVersion(Object latest, Object local) {
    return '本地 v$local · 仓库最新 v$latest';
  }

  @override
  String get unverified => '未验证';

  @override
  String get passcodeUnverifiedHint => '-1 未验证';

  @override
  String get passcodeMessageWarning => 'APRS-IS 登录验证码，填 -1 无法正常收发消息';

  @override
  String get settingsStationIdentitySubtitle => '呼号、SSID 与备注';

  @override
  String get settingsDisplayInfoSubtitle => '我的符号与当前定位';

  @override
  String get settingsLocSourceSubtitle => '选择坐标来源';

  @override
  String get settingsBeaconSubtitle => '上报开关、间隔与内容';

  @override
  String get settingsManualLocSubtitle => '无定位时可手动输入或选点';

  @override
  String get settingsManualLocHint => '无法自动定位时，可手动输入经纬度或用地图选点，用于信标上报与台站距离计算。';

  @override
  String get settingsConnStatusSubtitle => '连接状态与信息';

  @override
  String get settingsServerSubtitle => 'APRS-IS 服务器与验证码';

  @override
  String get settingsFilterSubtitle => '过滤中心与接收半径';

  @override
  String get settingsReceivePrefSubtitle => '按国家/地区或呼号接收';

  @override
  String get settingsGeneralSubtitle => '主题、语言与坐标显示';

  @override
  String get settingsMapSubtitle => '地图类型与显示';

  @override
  String get settingsChatStatsSubtitle => '消息与联系人统计';

  @override
  String get settingsChatManageSubtitle => '联系人与聊天数据';

  @override
  String get settingsClearDataSubtitle => '删除本地记录';

  @override
  String get settingsLabSubtitle => '实验性功能';

  @override
  String get settingsDevSubtitle => '调试与测试';

  @override
  String get settingsFilterHint => '只接收设定范围内的台站数据包';

  @override
  String get settingsReceivePrefHint => '除范围过滤外，按国家/地区分组或精确呼号接收台站';

  @override
  String get settingsContribCodeOptimization => '代码优化';

  @override
  String get eggBg2hcb => '人生真是喵喵又咪咪啊';

  @override
  String get deviceInfoTitle => '设备识别';

  @override
  String get deviceToCall => '目的呼号';

  @override
  String get deviceModel => '设备型号';

  @override
  String get deviceClass => '设备类别';

  @override
  String get deviceFilter => '设备筛选';

  @override
  String get lookupQrz => 'QRZ 呼号';

  @override
  String get lookupAprsFi => 'aprs.fi 位置';

  @override
  String get aprsTv => 'APRS.tv';

  @override
  String get aprsTvInfo => '详情页';

  @override
  String get aprsTvMap => '在地图上查看';

  @override
  String get linkOpenFailed => '无法打开链接';

  @override
  String get beaconAutoAskTitle => '连接成功，自动上报位置？';

  @override
  String get beaconAutoAskDesc => '连接后是否自动定时上报位置（信标）？移动台建议开启；只想接收可关闭，之后也能手动上报。';

  @override
  String get beaconAutoYes => '自动上报';

  @override
  String get beaconAutoNo => '暂不，仅接收';

  @override
  String get beaconOffChip => '自动上报已关闭';

  @override
  String get quickTrackCreate => '新建跟踪组';

  @override
  String get quickTrackHint => '从已接收台站勾选成员，也可手输呼号补充；直接在地图上跟踪这些人，不需要先建聊天群。';

  @override
  String get quickTrackName => '组名（可选）';

  @override
  String get quickTrackPickLabel => '选择要跟踪的台站';

  @override
  String get quickTrackNoStations => '暂无已接收台站，可直接手输呼号（多个用逗号分隔）';

  @override
  String get quickTrackManualHint => '手输呼号，如 BG7PGW,BG7LMW';

  @override
  String get quickTrackStart => '开始跟踪';

  @override
  String get quickTrackNeedMembers => '请至少选择或输入一个呼号';

  @override
  String get weatherPanelTitle => '天气 · 火腿建议';

  @override
  String get weatherPanelSub => '和风天气 · 当前位置';

  @override
  String get weatherRefresh => '刷新';

  @override
  String get weatherPowered => '数据由和风天气提供 · APRSlocus';

  @override
  String get hfTitle => '短波传播';

  @override
  String get hfSixMeter => '6m 波段';

  @override
  String get hfEs => 'Es 偶发 E 层';

  @override
  String get hfAurora => '极光';

  @override
  String get hfF2 => 'F2 层';

  @override
  String get hfBand => '波段';

  @override
  String get hfDay => '日间';

  @override
  String get hfNight => '夜间';

  @override
  String get hfNow => '现在';

  @override
  String get hfSfi => '太阳通量';

  @override
  String get hfKp => '地磁 Kp';

  @override
  String get hfAIndex => 'A 指数';

  @override
  String get hfSunspots => '太阳黑子';

  @override
  String get hfXray => 'X 射线';

  @override
  String get hfSolarWind => '太阳风速';

  @override
  String get hfGeomag => '地磁';

  @override
  String get hfNoise => '底噪';

  @override
  String get hfMuf => '最高可用频率';

  @override
  String get hfNoData => '暂无短波传播数据：联网后自动获取';

  @override
  String get hfUnavailable => '短波传播服务暂时不可用';

  @override
  String get hfQGood => '好';

  @override
  String get hfQFair => '一般';

  @override
  String get hfQPoor => '差';

  @override
  String get hfQClosed => '未开通';

  @override
  String get hfPowered => '传播数据由 hamqsl.com（N0NBH）提供 · 全球平均，非本地实测';

  @override
  String get hfTipStorm =>
      '地磁暴（Kp≥5）：极区短波路径衰减明显，跨极地 DX 基本中断；改走低纬度路径或转本地 VHF/UHF';

  @override
  String get hfTipGeomagActive => '地磁较活跃：短波高纬度路径不如平时稳定，DX 通联建议留出更多呼叫时间';

  @override
  String get hfTipLowSfi =>
      '太阳活动偏低（SFI<100）：白天高波段（15m/12m/10m）机会少，优先 40m/30m/20m';

  @override
  String get hfTipHighSfi => '太阳活动活跃（SFI≥150）：白天高波段（15m/12m/10m）有机会远距离 DX';

  @override
  String get hfTipHighNoise => '底噪偏高：弱信号接收困难，建议收窄带宽、降低前置增益，必要时用窄带模式';

  @override
  String hfTipBandGood(String b) {
    return '$b 传播条件好：本时段优先用这一段呼叫';
  }

  @override
  String hfTipBandPoor(String b) {
    return '$b 条件偏差：换到其它波段，或等日落/日出灰线再试';
  }

  @override
  String get weatherCurLoc => '当前位置';

  @override
  String get weatherNoLoc => '暂无定位：请在“我的电台”开启位置服务后查看天气';

  @override
  String get weatherUnavail => '天气服务暂时不可用';

  @override
  String get weatherDataFail => '天气数据获取失败';

  @override
  String get weatherConnFail => '天气服务连接失败';

  @override
  String get weatherCloud => '云量';

  @override
  String get weatherDew => '露点';

  @override
  String get weatherHumidity => '湿度';

  @override
  String get weatherWindDir => '风向';

  @override
  String get weatherWindScale => '风力';

  @override
  String get weatherWindSpeed => '风速';

  @override
  String get weatherPressure => '气压';

  @override
  String get weatherVis => '能见度';

  @override
  String get weatherPrecip => '降水';

  @override
  String weatherFeels(String v) {
    return '体感 $v°';
  }

  @override
  String weatherObserved(String t) {
    return '观测 $t';
  }

  @override
  String get hamTitle => '业余无线电建议';

  @override
  String get hamNoData => '获取天气后，将给出适合架台/通联/防雷的安全建议';

  @override
  String get hamStorm1 => '雷雨天气：请勿在室外架设/操作天线！断开天线馈线，谨防雷击感应损坏设备';

  @override
  String get hamStorm2 => '如已架设，尽快收纳拉倒；转为室内收听中继与短波，注意设备防潮';

  @override
  String get hamRain => '有降水：户外架台请备防雨罩/防水箱，接口用胶带或热缩管密封，馈线避免积水';

  @override
  String get hamCold => '低温/降雪：锂电池容量明显下降，多备电池并贴身保暖；天线结冰注意驻波变化';

  @override
  String hamWind(String w) {
    return '风力 $w 级：架设天线务必拉好风绳加固，八木/长线收工时放倒，避免倾倒';
  }

  @override
  String hamHot(String t) {
    return '高温 $t°C：注意防暑补水，设备避免长时间满功率发射导致过热';
  }

  @override
  String hamHumid(String h) {
    return '湿度 $h%：潮湿会降低绝缘与天线效率，VHF/UHF 信号衰减偏大，注意接口防锈';
  }

  @override
  String hamFog(String v) {
    return '能见度低（${v}km）：出行架台注意安全；雾天易形成大气波导，可尝试远地 V/U 通联';
  }

  @override
  String get hamGood => '天气良好，适合架台！UV 段可尝试本地中继与直频；短波留意晚间电离层变化';

  @override
  String hamWindExtra(String w) {
    return '虽有 $w 级风，仍建议为天线加固风绳，野外架台注意安全';
  }

  @override
  String get hamStorm3 =>
      '雷电临近：把天线馈线从设备上拔下并移至室外接地端泄放，关闭电源并拔掉插头，避免浪涌经市电、网线窜入；不要使用室外天线与有线电话';

  @override
  String get hamStorm4 => '雷暴前后静电噪声（QRN）骤增、短波底噪抬升；雷电活动结束后约 30 分钟再恢复架台与发射';

  @override
  String get hamExtreme => '暴雨/极端降水：注意山洪、积水与落石，勿在河岸、低洼处架台；馈线入墙处做滴水弯，防止雨水顺线灌入室内';

  @override
  String hamGale(String w) {
    return '风力 $w 级：禁止上塔、爬杆作业！八木与长线天线务必放倒或降下，检查风绳、地锚与桅杆拉线';
  }

  @override
  String get hamIce => '天线与馈线结冰会升高驻波（SWR）并增加冰载：切勿满功率硬发，先检查拉线受力，待化冰后再正常通联';

  @override
  String get hamFrost => '气温低于 0℃：锂电池容量骤降，备用电池请贴身保温；注意手部与面部冻伤，带上暖手宝';

  @override
  String get hamHeat2 => '高温易使功放与电源过热降额：适当降低功率、缩短连续发射时间，并保证通风散热';

  @override
  String get hamDust => '沙尘天气：细沙渗入接头与绝缘子会造成泄漏和噪声，请加防尘罩；干燥摩擦易积累静电，注意接地泄放';

  @override
  String get hamAir => '空气质量差：户外架台请佩戴口罩并减少剧烈活动；污染物附着天线绝缘子会引入泄漏噪声，收工后清洁';

  @override
  String hamDew(String d) {
    return '露点差仅 $d℃，空气接近饱和：设备与馈线易结露，收工后先缓温除湿再通电，避免短路';
  }

  @override
  String hamUV(String u) {
    return '紫外线指数 $u，强度偏高：野外架台注意防晒；长期暴晒会加速同轴电缆外皮与扎带老化';
  }

  @override
  String hamLowPressure(String p) {
    return '气压偏低（$p hPa）：天气趋于不稳，长时间野外架台请留好退路并留意临近预警';
  }

  @override
  String hamHighPressure(String p) {
    return '气压较高（$p hPa）且稳定：易形成逆温层，VHF/UHF 可能出现大气波导，可尝试超视距远地直频或中继通联';
  }

  @override
  String get hamGrayLine => '正值日出/日落灰线时段：20/40m 短波传播最佳，是跨洲远程（DX）通联的黄金窗口';

  @override
  String get hamNight => '夜间 D 层消失：80/40m 吸收减小、噪声较低，适合本土与夜间远程通信';

  @override
  String get hamRainFade => '较强降水对 1.2GHz 以上频段有雨衰影响：微波与 EME 通联建议改用较低频段或等雨势减弱';

  @override
  String get hamShower => '阵雨来去突然：架台请备好防雨罩并留意云团移动，收工前先断开发射再拆馈线';

  @override
  String get hamLevelDanger => '安全警示';

  @override
  String get hamLevelWarn => '注意';

  @override
  String get hamLevelGood => '通联机会';

  @override
  String get hamLevelTip => '操作提示';

  @override
  String hamMore(String n) {
    return '展开全部 $n 条建议';
  }

  @override
  String get hamLess => '收起';

  @override
  String get weatherForecast3 => '三天预报';

  @override
  String get weatherDaily15 => '查看近 15 日天气';

  @override
  String get weatherDaily15Title => '近 15 日天气趋势';

  @override
  String get weatherToday => '今天';

  @override
  String get weatherTomorrow => '明天';

  @override
  String get weatherDayAfter => '后天';

  @override
  String weatherWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': '周一',
      '2': '周二',
      '3': '周三',
      '4': '周四',
      '5': '周五',
      '6': '周六',
      '7': '周日',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get weatherSunrise => '日出';

  @override
  String get weatherSunset => '日落';

  @override
  String get weatherUV => '紫外线';

  @override
  String get weatherDetails => '详细数据';

  @override
  String get weatherAQIPrimary => '首要污染物';

  @override
  String get airExcellent => '优';

  @override
  String get airGood => '良';

  @override
  String get airModerate => '轻度污染';

  @override
  String get airUnhealthy => '中度污染';

  @override
  String get airVeryUnhealthy => '重度污染';

  @override
  String get airHazardous => '严重污染';

  @override
  String get weatherAir => '空气质量';

  @override
  String get issStation => 'ISS 空间站';

  @override
  String get applyStationFilter => '台站筛选应用到地图';

  @override
  String get stationFilterOn => '已按台站面板筛选显示';

  @override
  String get stationList => '台站列表';

  @override
  String get statsPanel => '统计面板';

  @override
  String get statsOverview => '系统总览';

  @override
  String get statsTotalRx => '总接收数';

  @override
  String get statsTotalTx => '总发送数';

  @override
  String get statsRate => '接收速率';

  @override
  String statsPerMin(String n) {
    return '$n/分';
  }

  @override
  String get statsStationsTotal => '台站总数';

  @override
  String get statsCap => '容量上限';

  @override
  String get statsConn => '连接状态';

  @override
  String get statsConnected => '已连接';

  @override
  String get statsDisconnected => '未连接';

  @override
  String get statsMyGrid => '我的大网格';

  @override
  String get statsAprslocusUsers => 'APRSlocus 用户';

  @override
  String get statsFarthest => '最远台站';

  @override
  String get statsStatusDist => '台站状态分布';

  @override
  String get statsTypeDist => 'APRS 类型分布';

  @override
  String get statsGridDist => '大网格台站分布';

  @override
  String get statsGridHint => '按 Maidenhead 大网格（4 位）统计台站数量并排序';

  @override
  String statsGridCount(String n) {
    return '$n 个网格';
  }

  @override
  String get statsGridEmpty => '暂无台站位置数据';

  @override
  String get statsDeviceDist => '设备类别分布';

  @override
  String get statsOther => '其他指标';

  @override
  String get statsAvgSpeed => '平均速度';

  @override
  String get statsLastHeard => '最近上报';

  @override
  String get statsPackets => '数据包(近期)';

  @override
  String get statsNoData => '暂无数据';

  @override
  String get noStationsFiltered => '当前筛选条件下没有台站';

  @override
  String get noStationsFilteredHint => '筛选或接收范围过窄。可清除筛选后重试，接收范围见「设置 → 接收范围」。';

  @override
  String get clearStationFilter => '清除筛选';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get activeConditions => '生效条件';

  @override
  String get statsMovingCount => '移动台站';

  @override
  String get statsOnlineRate => '在线率';

  @override
  String get statsGridCountLabel => '大网格数';

  @override
  String get maxPackets => '数据包保留条数';

  @override
  String get maxPacketsTip => '数据包页面保留的历史条数（默认 2000，提高会占用更多内存）';

  @override
  String get maxTrackPts => '轨迹点数上限';

  @override
  String get maxTrackPtsTip => '每个台站保留的轨迹点数（默认 300，决定运动轨迹能回溯多长；仅位移超过 20m 才记点）';

  @override
  String get onlineWindow => '在线判定时长（分钟）';

  @override
  String get onlineWindowTip => '台站最后上报超过该时长即视为离线（默认 5 分钟）';

  @override
  String get chatRecords => '聊天记录';

  @override
  String get chatRecordsCleared => '聊天记录已清空';

  @override
  String get deviceCat => '设备';

  @override
  String get deviceCatDesc => '数据来源 · 链路与网关';

  @override
  String get deviceSettings2 => '设备设置';

  @override
  String get deviceSettingsSubtitle => '连接你的电台设备';

  @override
  String get underConstruction => '前方施工，尚未开放';

  @override
  String get underConstructionHint => '该功能正在开发中，敬请期待';

  @override
  String get storageLimit => '数据上限';

  @override
  String get storageLimitSubtitle => '本地保留的数据量';

  @override
  String get connectionCard2 => 'APRS-IS 连接';

  @override
  String get immersiveMap => '沉浸地图';

  @override
  String get immersiveMapTip => '导航风格：以我为中心、航向朝上、四角 HUD';

  @override
  String get headingUp => '航向朝上';

  @override
  String get northUp => '正北朝上';

  @override
  String get followMe => '跟随我';

  @override
  String get beaconCountdown => '发送倒计时';

  @override
  String get beaconOff => '未开启';

  @override
  String get unlocated => '未定位';

  @override
  String get platform => '平台';

  @override
  String get nearbyStations => '附近台站';

  @override
  String get honorWall => '荣誉墙';

  @override
  String get accountHonors => '账号荣誉';

  @override
  String get achievementsSection => '成就';

  @override
  String get notLit => '未点亮';

  @override
  String honorCriteriaLine(String c) {
    return '获得条件：$c';
  }

  @override
  String get badgeFallback => '徽章';

  @override
  String honoredBadges(String n, String m) {
    return '已点亮 $n/$m 徽章';
  }

  @override
  String achievementsProgress(String n, String m) {
    return '$n/$m 成就';
  }

  @override
  String get beaconNotConnected => '未连接';

  @override
  String get beaconSendRejected => '位置信标发送失败';

  @override
  String beaconRecordedLocally(String grid) {
    return '位置信标已在本机记录 · 网格 $grid';
  }

  @override
  String beaconQueuedForRadio(String grid) {
    return '位置信标已排队等待电台发射 · 网格 $grid';
  }

  @override
  String get beaconWaitingFix => '等待定位';

  @override
  String get beaconNeedConfirm => '待确认上报';

  @override
  String get reportStartNow => '开始上报';

  @override
  String get beaconSoon => '即将';

  @override
  String beaconNextIn(String s) {
    return '距下次上报 $s';
  }

  @override
  String get beaconImminent => '即将上报…';

  @override
  String get notifConnected => '已连接';

  @override
  String get notifConnecting => '连接中';

  @override
  String get notifDisconnected => '未连接';

  @override
  String notifIcomLanConnected(String name) {
    return '$name 已连接';
  }

  @override
  String notifIcomLanDisconnected(String name) {
    return '$name 未连接';
  }

  @override
  String notifOnline(String n) {
    return '$n 在线';
  }

  @override
  String notifRx(String n) {
    return '收 $n';
  }

  @override
  String notifBeacon(String v) {
    return '信标 $v';
  }

  @override
  String get selectAll => '全选';

  @override
  String get deselectAll => '取消全选';

  @override
  String selectedCount(int n) {
    return '已选 $n 项';
  }

  @override
  String deleteSelected(int n) {
    return '删除 ($n)';
  }

  @override
  String deleteSelectedConfirm(int n) {
    return '确定删除选中的 $n 个会话？此操作不可恢复。';
  }

  @override
  String get chatManageHint => '点击会话进行选择，长按也可选中';

  @override
  String conversationsDeleted(int n) {
    return '已删除 $n 个会话';
  }

  @override
  String get stationActions => '台站操作';

  @override
  String get deleteStation => '删除台站';

  @override
  String deleteStationConfirm(String name) {
    return '确定删除台站 $name 吗？删除后将从台站列表移除；若再次收到其报文会重新出现。';
  }

  @override
  String get unfavorite => '取消收藏';

  @override
  String get copyCallsign => '复制呼号';

  @override
  String get callsignCopied => '呼号已复制';

  @override
  String get stationDeleted => '已删除台站';

  @override
  String get exportAdif => '导出 ADIF';

  @override
  String get exportAdifDesc => '把会话导出为 ADIF，可导入 Log4OM、N3FJP 等日志软件。';

  @override
  String get export => '导出';

  @override
  String get adifHint => '每条记录只含呼号与首条消息时间（UTC），不含模式与频段';

  @override
  String get adifNoSelection => '请先选择要导出的会话';

  @override
  String adifExported(int n) {
    return '已导出 $n 条记录';
  }

  @override
  String get adifExportDone => '导出完成';

  @override
  String get adifExportFailed => '导出失败，请检查存储权限或剩余空间';

  @override
  String adifSavedTo(String path) {
    return '已保存到：$path';
  }

  @override
  String get adifCopyPath => '复制路径';

  @override
  String get adifPathCopied => '路径已复制';

  @override
  String get chatShortLabel => '单聊';

  @override
  String get adifLogFile => '会话导出为日志文件';

  @override
  String get adifOptions => '导出选项';

  @override
  String get adifMode => '模式（MODE）';

  @override
  String get adifNotWritten => '不写';

  @override
  String get adifModePkt => 'PKT（数据包，推荐）';

  @override
  String get adifModeFm => 'FM（语音）';

  @override
  String get adifModeData => 'DATA（数据）';

  @override
  String get adifSubModeAprs => '附加 SUBMODE=APRS';

  @override
  String get adifBand => '频段（BAND）';

  @override
  String get adifStripSsid => '只写基础呼号（去掉 -SSID）';

  @override
  String get adifPreview => '预览（将写出的记录）';

  @override
  String get adifModeRequiredHint => '多数日志软件（含 QRZ）要求 MODE，缺少会被拒收';

  @override
  String get adifFreq => '频率（FREQ）';

  @override
  String get adifFreqHint => '单位 MHz，留空则不写';

  @override
  String get adifFreqInvalid => '请输入 MHz 数字，如 144.640';

  @override
  String get sysTitle => '系统状态';

  @override
  String get sysLinkOff => '未启用';

  @override
  String sysRx(String n) {
    return '收 $n';
  }

  @override
  String sysTx(String n) {
    return '发 $n';
  }

  @override
  String sysBeacon(String t) {
    return '信标 $t';
  }

  @override
  String sysStations(String n) {
    return '台站 $n';
  }

  @override
  String get sysFixOk => '已定位';

  @override
  String get sysLinkAudio => '音频';

  @override
  String get sysEmpty => '打开 APRSlocus 并连接后，这里会显示台站运行状态';

  @override
  String get backupTitle => '备份与恢复';

  @override
  String get backupSubtitle => '导出或导入配置与数据';

  @override
  String get backupEntryDesc => '打包配置与数据为 JSON 文件';

  @override
  String get backupDesc => '备份是 JSON 文本，换机 / 重装可恢复；导入按分组覆盖，不能撤销。';

  @override
  String get backupExport => '导出备份';

  @override
  String get backupExportDesc => '选择要包含的内容，然后保存为文件或复制到剪贴板';

  @override
  String get backupExportToFile => '保存为文件';

  @override
  String get backupCopyJson => '复制到剪贴板';

  @override
  String get backupExportDone => '备份已导出';

  @override
  String get backupExportFailed => '导出失败，请检查存储权限或剩余空间';

  @override
  String get backupCopyDone => '备份内容已复制到剪贴板';

  @override
  String backupSavedTo(String path) {
    return '已保存到：$path';
  }

  @override
  String get backupCatSettings => '设置配置';

  @override
  String get backupCatSettingsDesc => '电台、信标、地图、筛选、数据来源、服务器、历史轨迹';

  @override
  String get backupCatStations => '台站与联系人';

  @override
  String get backupCatStationsDesc => '收藏、手动添加的联系人及其备注';

  @override
  String get backupCatMessages => '消息记录';

  @override
  String get backupCatMessagesDesc => '单聊消息与已读位置';

  @override
  String get backupCatChats => '群聊';

  @override
  String get backupCatChatsDesc => '群组、成员与已读状态';

  @override
  String get backupCatTranslate => '翻译设置';

  @override
  String get backupCatTranslateDesc => '翻译接口、密钥与语言偏好';

  @override
  String get backupCatHonors => '成就与荣誉';

  @override
  String get backupCatHonorsDesc => '解锁记录、计数与默认徽章';

  @override
  String backupItems(int n) {
    return '$n 项';
  }

  @override
  String get backupSelectAll => '全选';

  @override
  String get backupNoSelection => '请至少选择一个分组';

  @override
  String get backupImport => '导入备份';

  @override
  String get backupImportDesc => '选择之前导出的 JSON 备份文件';

  @override
  String get backupPickFile => '选择备份文件';

  @override
  String get backupPaste => '从剪贴板粘贴';

  @override
  String get backupPasteEmpty => '剪贴板里没有文本';

  @override
  String get backupPreview => '备份内容';

  @override
  String backupFromVersion(String v) {
    return '来源版本 $v';
  }

  @override
  String backupExportedAt(String t) {
    return '导出时间 $t';
  }

  @override
  String get backupImportSelected => '导入所选';

  @override
  String get backupImportConfirmTitle => '确认导入？';

  @override
  String get backupImportConfirm => '所选分组会被备份里的内容覆盖，且无法撤销。建议先导出一次当前数据。';

  @override
  String backupImported(int n) {
    return '已导入 $n 项';
  }

  @override
  String backupSkipped(int n) {
    return '跳过 $n 项（本版本不认识的内容）';
  }

  @override
  String get backupImportNothing => '备份里不包含所选分组的数据';

  @override
  String get backupRestartTitle => '导入完成';

  @override
  String get backupRestartHint => '数据已写入，重启应用后完全生效（成就、翻译、服务器连接等）。';

  @override
  String get backupRestartNow => '退出应用';

  @override
  String get backupLater => '稍后';

  @override
  String get backupSecurityTip => '备份文件包含呼号、服务器口令与 API 密钥，请妥善保管。';

  @override
  String get backupWebHint => 'Web 版请用「复制到剪贴板 / 从剪贴板粘贴」导入导出。';

  @override
  String get backupErrNotJson => '文件不是有效的 JSON';

  @override
  String get backupErrNotBackup => '这不是 APRSlocus 的备份文件';

  @override
  String get backupErrSchemaNewer => '备份来自更新版本的 APRSlocus，请先升级应用';

  @override
  String get backupErrEmpty => '备份里没有可导入的内容';

  @override
  String get backupErrTooLarge => '备份文件超过 32 MB，无法读取';

  @override
  String get backupErrRead => '读取备份文件失败';

  @override
  String get backupErrUnsupported => '当前平台暂不支持选择文件，请改用剪贴板粘贴';

  @override
  String get themeTitle => '主题';

  @override
  String get themeEntryDesc => '自定义颜色、图标与文字';

  @override
  String get themeSubtitle => '把界面配色、图标与常用文案改成你自己的';

  @override
  String get themePresets => '预设与我的主题';

  @override
  String get themePresetTag => '预设';

  @override
  String get themeActive => '使用中';

  @override
  String get themePresetDefault => '默认';

  @override
  String get themePresetOcean => '海洋';

  @override
  String get themePresetForest => '森林';

  @override
  String get themePresetMidnight => '暗夜';

  @override
  String get themePresetSunset => '日落';

  @override
  String get themePresetContrast => '高对比';

  @override
  String get themeBuiltinHint => '预设主题不可修改，复制为我的主题后即可自由编辑';

  @override
  String get themeColors => '颜色';

  @override
  String get themeColorsDesc => '逐项覆写配色；未修改的项跟随默认';

  @override
  String get themeRadius => '卡片圆角';

  @override
  String get themeRadiusDesc => '作用于卡片与输入框（小徽标等不受影响）';

  @override
  String get themeIcons => '图标';

  @override
  String get themeIconsDesc => '为底部页签与设置入口换图标';

  @override
  String get themeTexts => '文字';

  @override
  String get themeTextsDesc => '覆写常用文案（按钮与错误提示不开放，避免界面变得不可操作）';

  @override
  String get themeNew => '新建主题';

  @override
  String get themeDuplicate => '复制为我的主题';

  @override
  String get themeRename => '重命名';

  @override
  String get themeDelete => '删除主题';

  @override
  String themeDeleteConfirm(String name) {
    return '删除主题「$name」？此操作无法撤销。';
  }

  @override
  String get themeReset => '恢复默认';

  @override
  String get themeResetAll => '重置本主题';

  @override
  String get themeSaved => '主题已保存';

  @override
  String get themeNameHint => '主题名称';

  @override
  String get themePickColor => '选择颜色';

  @override
  String get themePickIcon => '选择图标';

  @override
  String get themePickIconSearch => '搜索图标名（英文）';

  @override
  String get themeEditText => '修改文字';

  @override
  String get themeTextHint => '留空即恢复默认';

  @override
  String get themeIconImport => '从图片导入';

  @override
  String get themeIconImportHint => 'PNG/JPG/WebP/GIF/BMP/SVG，≤2MB';

  @override
  String themeIconImportDone(String name) {
    return '已导入图标：$name';
  }

  @override
  String get themeIconWebHint => 'Web 版不支持导入图片，请使用内置图标库';

  @override
  String get themeIconErrFormat => '不支持的图片格式（支持 PNG/JPG/WebP/GIF/BMP/SVG）';

  @override
  String get themeIconErrTooLarge => '图片超过 2MB，请先压缩';

  @override
  String get themeIconErrFailed => '导入图标失败';

  @override
  String get themeIconErrUnsupported => '当前平台不支持导入图片';

  @override
  String get themeIo => '导入与导出';

  @override
  String get themeIoDesc => '主题是 JSON 文本，可以分享给别人，也可以手工编辑';

  @override
  String get themeExport => '导出此主题';

  @override
  String get themeExportAll => '导出全部主题';

  @override
  String get themeImport => '导入主题';

  @override
  String get themeImportPaste => '从剪贴板导入';

  @override
  String themeImportDone(int n) {
    return '已导入 $n 个主题';
  }

  @override
  String get themeErrNotJson => '文件不是有效的 JSON';

  @override
  String get themeErrNotTheme => '这不是 APRSlocus 主题文件';

  @override
  String get themeErrSchemaNewer => '主题来自更新版本的 APRSlocus，请先升级应用';

  @override
  String get themeErrEmpty => '文件里没有可用的主题';

  @override
  String get themeFixedPrimary => '当前主题已固定主色，请到「主题」页修改';

  @override
  String get themeTokenPrimary => '主色';

  @override
  String get themeTokenSurface => '卡片表面';

  @override
  String get themeTokenBackground => '页面背景';

  @override
  String get themeTokenBackgroundSoft => '次层背景';

  @override
  String get themeTokenTextPrimary => '主文字';

  @override
  String get themeTokenTextSecondary => '次要文字';

  @override
  String get themeTokenTextMuted => '弱化文字';

  @override
  String get themeTokenDivider => '分隔线';

  @override
  String get themeTokenSuccess => '成功/在线';

  @override
  String get themeTokenWarning => '警告';

  @override
  String get themeTokenDanger => '危险/离线';

  @override
  String get themeTokenInfo => '信息/强调';

  @override
  String get themeBg => '背景图';

  @override
  String get themeBgDesc => '用一张图片做整个界面的底；卡片会自动变得半透明';

  @override
  String get themeBgPick => '选择图片';

  @override
  String get themeBgReplace => '更换图片';

  @override
  String get themeBgRemove => '移除背景图';

  @override
  String get themeBgOpacity => '不透明度';

  @override
  String get themeBgOpacityDesc => '同时决定遮罩浓度：调高更看见图，也更容易看不清文字';

  @override
  String get themeBgBlur => '模糊';

  @override
  String get themeBgBlurDesc => '模糊能把照片的细节压掉，让上面的文字更清楚';

  @override
  String get themeBgFit => '填充方式';

  @override
  String get themeBgFitCover => '铺满';

  @override
  String get themeBgFitContain => '完整显示';

  @override
  String get themeBgFitStretch => '拉伸';

  @override
  String get themeBgFitTile => '平铺';

  @override
  String get themeBgNone => '未设置';

  @override
  String get themeBgErrTooLarge => '背景图超过 8MB，请先压缩（图标上限是 2MB）';

  @override
  String get themeBgLocalOnly =>
      '背景图只存在本机：主题文件里只记录引用，不含图片本身，分享给别人后对方会看到无背景的主题。';

  @override
  String get themeBgDisabledHint => '当前主题未使用背景图，界面底为纯色';

  @override
  String get themeExportWithImages => '导出时包含图片';

  @override
  String themeExportWithImagesHint(String size) {
    return '导出文件会包含图片本体（约 $size），对方导入后能直接看到同样的背景与图标；文件因此不再适合手工编辑。';
  }

  @override
  String get themeExportNoImages => '当前主题没有引用图片，导出文件只含配色与文字';

  @override
  String get themeExportClipboardTooBig => '图片较大，无法通过剪贴板传递，请用「导出全部主题」保存为文件';

  @override
  String themeImportImagesSkipped(int n) {
    return '有 $n 张图片未导入（过大或格式不支持）';
  }

  @override
  String get backupThemeImagesHint => '备份会包含主题引用的图片本体；不包含时，换机恢复后主题会回退成内置图标';

  @override
  String get backupThemeImagesOff => '不含图片：备份更小，但换机恢复后主题会缺少背景与自定义图标';

  @override
  String get themeSurface => '卡片表面';

  @override
  String get themeSurfaceDesc => '有背景图时，卡片要多透才既看得见图又读得清字';

  @override
  String get themeSurfaceAlpha => '不透明度（越低越透）';

  @override
  String get themeSurfaceAlphaDesc => '0.85 左右既保留遮盖力又透出一点背景；低于 0.6 文字容易糊';

  @override
  String get themeSurfaceNoBg => '当前没有背景图，这一项暂时看不出效果';

  @override
  String get themeLayout => '界面松紧与字体';

  @override
  String get themeLayoutDesc => '只作用于卡片与输入框的留白，不改各处细节间距';

  @override
  String get themeDensity => '松紧';

  @override
  String get themeDensityCompact => '紧凑';

  @override
  String get themeDensityNormal => '标准';

  @override
  String get themeDensityComfortable => '宽松';

  @override
  String get themeDensityHint => '改的是卡片内边距；若某项看起来没变，说明那处留白是单独写死的';

  @override
  String get themeFont => '字体';

  @override
  String get themeFontDefault => '跟随系统';

  @override
  String get themeFontSystem => '系统界面字体';

  @override
  String get themeFontMono => '等宽';

  @override
  String get themeFontHint => '只使用系统已装的字体；某台设备没装时会自动回退，不会变方框';

  @override
  String get themeTabs => '强调色';

  @override
  String get themeTabsDesc => '入口卡片的渐变色，以及每个页签自己的强调色';

  @override
  String get themeUniformAccent => '统一入口卡片配色';

  @override
  String get themeAccentFrom => '渐变起始色';

  @override
  String get themeAccentTo => '渐变结束色';

  @override
  String get themeOverridden => '已自定义';

  @override
  String get themeFollowsPrimary => '跟随主色';

  @override
  String get themeBgAlign => '对齐';

  @override
  String get themeAlignCenter => '居中';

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
  String get themeBgScale => '缩放';

  @override
  String get themeBgScaleDesc => '1.0 = 原始尺寸；放大可用于「只取画面一角」';

  @override
  String get themeAuthor => '作者';

  @override
  String get themeDescription => '说明';

  @override
  String get themeSkinInfo => '皮肤信息';

  @override
  String get themeSkinInfoDesc => '分享给别人时，这两项会跟着皮肤一起走';

  @override
  String get themeAuthorHint => '你的呼号或昵称';

  @override
  String get themeDescHint => '一句话说明这套皮肤';

  @override
  String get themePreviewSwatches => '预览色板';

  @override
  String get themePresetGraphite => '石墨';

  @override
  String get themePresetSakura => '樱花';

  @override
  String get themePresetTerminal => '终端';

  @override
  String get themePresetAmber => '琥珀';

  @override
  String get sysRecentLabel => '最近收到';

  @override
  String get audioWavImportAction => '选择 WAV 文件';

  @override
  String get audioWavExportToDownloads => '导出到下载目录';

  @override
  String audioWavSavedTo(String path) {
    return '已保存到 $path';
  }

  @override
  String get audioWavCopyPath => '复制路径';

  @override
  String get audioWavPathCopied => '路径已复制';

  @override
  String get audioWavCanceled => '已取消（未选择文件）';

  @override
  String get audioWavVerifyFailed => '导出前的自检失败：生成的音频解不出本报文（请反馈）';

  @override
  String get audioWavMobileHint =>
      'Android 导出到「下载 / APRSlocusAudio」，无需填路径；可拷到电脑给 Direwolf 或电台。';

  @override
  String get audioWavPickHint => '桌面端请在下方填写 WAV 路径';

  @override
  String get audioTxLevel => '发射电平';

  @override
  String get audioTxLevelTip => '发射前系统会把媒体音量拉到最大、并暂停麦克风采集；峰值太低或削顶都会让对端解不出';

  @override
  String audioTxPeak(int p, String sec, int flags) {
    return '峰值 $p% · ${sec}s · 前导 $flags flag';
  }

  @override
  String get audioTxLevelClip => '波形削顶：请把「输出幅度」调到 0.8 以下（削顶会产生谐波）';

  @override
  String get audioTxLevelLow => '电平偏低：对方可能解不出，请调高「输出幅度」与设备音量';

  @override
  String get audioWiringHint =>
      '接电台请用音频线，手机扬声器在 2200Hz 衰减很大。可用「导出」的 WAV 先验证音频通路。';

  @override
  String packetLimitRf(int bytes, int max) {
    return '整包 $bytes 字节 · 射频单帧上限 $max 字节';
  }

  @override
  String packetLimitIs(int bytes) {
    return '整包 $bytes 字节 · APRS-IS 单行上限 512 字节';
  }

  @override
  String get packetTcpipWarning => '含 TCPIP*：射频上会被自动剔除（那是 APRS-IS 的路径）';

  @override
  String packetSent(String line) {
    return '已交给链路发送：$line';
  }

  @override
  String packetSendFailed(String err) {
    return '未发送：$err';
  }

  @override
  String get tncSerialBaud => '串口线速 (bd)';

  @override
  String get tncSerialBaudTip =>
      '串口线与电台数据口必须同速，否则收不到。常见 9600 / 19200 / 38400 / 115200。';

  @override
  String get tncSerialBaudHint => '改完线速后需要重新连接才会生效（点「下发参数」会自动重连一次）';

  @override
  String get tncSerialBaudBluetooth => '当前绑的是蓝牙设备：蓝牙 SPP 没有波特率概念，此项不生效';

  @override
  String get uiMaterial => '界面材质';

  @override
  String get uiMaterialDesc => '让卡片、顶栏与弹窗半透明，并在它们背后做真实模糊';

  @override
  String get uiMaterialOff => '关闭（实色）';

  @override
  String get uiMaterialOffDesc => '表面实色，与旧版完全一致';

  @override
  String get uiMaterialGlass => '磨砂玻璃';

  @override
  String get uiMaterialGlassDesc => '更透、模糊更强：像 Windows 11 的亚克力（Acrylic）';

  @override
  String get uiMaterialMica => '云母';

  @override
  String get uiMaterialMicaDesc => '更实、模糊较轻，带一层主色色调：像 Windows 11 的云母（Mica）';

  @override
  String get uiMaterialHint =>
      '材质只作用于应用自己的表面（卡片、顶栏、导航栏、弹窗、地图浮层），不是系统窗口的透明。模糊要占显卡：旧机型上可能不如关闭时顺滑。';

  @override
  String get uiMaterialBgHint => '当前主题用了背景图：材质不再另画底色，只把顶栏与浮层做成磨砂。';

  @override
  String get uiMaterialPreview => '预览';

  @override
  String get uiLayout => '界面布局';

  @override
  String get uiLayoutDesc => '2.0 把地图当成整个界面的底：其余页面收进底部可上滑的卡片';

  @override
  String get uiLayoutClassic => '经典布局（1.0）';

  @override
  String get uiLayoutClassicDesc => '宽屏左侧栏 + 窄屏底部导航，与旧版完全一致';

  @override
  String get uiLayoutSheet => '地图为基底（2.0）';

  @override
  String get uiLayoutSheetDesc =>
      '地图常驻整屏；台站 / 消息 / 数据包 / 设置装进底部可拖拽卡片，上滑或点把手即可展开';

  @override
  String get uiLayoutHint => '切换后立即生效，两种布局的设置各自保留；卡片收起时地图上的按钮会自动上移';

  @override
  String get linkNotConnected => '未连接';

  @override
  String get linkTapForSettings => '点一下查看服务器设置';

  @override
  String get uiMaterialGlassFull => '满血磨砂玻璃';

  @override
  String get uiMaterialGlassFullDesc =>
      '最透、最糊，而且小组件也一起糊（工具钮 / 图例 / 小提示都有磨砂）， 观感最重，也最吃显卡';

  @override
  String get posAccuracy => '位置精度';

  @override
  String get locationStill => '静止';

  @override
  String get dataSourceAudioShort => '音频';

  @override
  String get historyTracks => '历史轨迹';

  @override
  String get historyTracksDesc => '按天记录自己的速度与里程，保存在本机';

  @override
  String get historyEmpty => '还没有历史轨迹。开始定位并移动后会自动记录。';

  @override
  String get historyTotalDistance => '总里程';

  @override
  String get historyMaxSpeed => '最高速度';

  @override
  String get historyMovingTime => '移动时长';

  @override
  String get historyPoints => '轨迹点';

  @override
  String get historyClearDay => '删除这一天的记录';

  @override
  String get historyCleared => '已删除该天记录';

  @override
  String get historyClearAll => '清空全部历史轨迹';

  @override
  String get historyClearAllConfirm => '确定要清空全部历史轨迹吗？此操作无法撤销。';

  @override
  String get historyClearedAll => '已清空全部历史轨迹';

  @override
  String get sensorAssist => '传感器辅助定位';

  @override
  String get sensorAssistDesc =>
      '用加速度计判断是否真的在移动、用指南针补正低速航向，让轨迹打点更准（仅 Android 生效）。';

  @override
  String get historyTapDay => '点按某一天可查看地图与回放';

  @override
  String get historyPlay => '播放';

  @override
  String get historyPause => '暂停';

  @override
  String get historyReplay => '重播';

  @override
  String get historyFollow => '跟随';

  @override
  String get locationCoarse => '网络定位（粗）';

  @override
  String get locModeNetHint =>
      '网络/基站定位误差常在几百米。为免地图上的「我」来回跳，只有 GPS 停更 5 分钟后才用它兜底。';

  @override
  String get tierMinDist => '移动距离 (米)';

  @override
  String get tierMinDistHint => '自上次上报以来移动超过这个距离，就补报一次；0 = 关闭（只按间隔）';

  @override
  String orMoveM(String dist) {
    return '或移动 $dist m';
  }

  @override
  String get tierMinTurn => '航向变化 (度)';

  @override
  String get tierMinTurnHint =>
      '转过这个角度就补报一次（可填 10~180）；0 = 关闭。只在行驶中生效（停着不动时航向是噪声）';

  @override
  String orTurnDeg(String deg) {
    return '或转 $deg°';
  }

  @override
  String get inputTapHint => '点击输入';

  @override
  String get callCommentEmpty => '未填写 · 点这里输入';

  @override
  String get noticeTitle => '公告';

  @override
  String get noticeEmpty => '暂无公告';

  @override
  String get noticeLoading => '正在获取…';

  @override
  String get noticeReadMore => '查看全文';

  @override
  String noticeCached(String ago) {
    return '缓存 · $ago';
  }

  @override
  String noticeOfflineCache(String time) {
    return '离线缓存 · $time（联网后会自动更新）';
  }

  @override
  String get timeJustNow => '刚刚';

  @override
  String get refresh => '刷新';

  @override
  String get noticeEntryDesc => '查看官网发布的最新公告';

  @override
  String get ossLicenseSection => '开源与许可';

  @override
  String get creditsSection => '致谢名单';

  @override
  String get guideTitle => '功能引导';

  @override
  String get guideGotIt => '知道了';

  @override
  String get guideShowAgain => '重看本页引导';

  @override
  String get guideHomeTitle => '主页 · 地图与台站';

  @override
  String get guideHomeBody => '点一个台站看它的轨迹与详情；底部按钮把你的位置发出去（需先连接）。';

  @override
  String get guideImmersiveTitle => '沉浸地图';

  @override
  String get guideImmersiveBody => '全屏看台站：双指缩放、单指拖动，左下角可切换「跟随自己」，左上角返回。';

  @override
  String get guideMessagesTitle => '消息';

  @override
  String get guideMessagesBody => '输入呼号即可开聊；右上角能建群组、发广播。收不到回复时，先确认顶部已连接。';

  @override
  String get guideDeviceTitle => '设备与数据源';

  @override
  String get guideDeviceBody =>
      '选数据从哪来（APRS-IS / TNC / 声卡）以及用哪条链路发射。蓝牙 TNC 要先去「设备」子页配对。';

  @override
  String get guideSettingsTitle => '设置';

  @override
  String get guideSettingsBody =>
      '八类入口：电台、信标、连接、显示、设备、数据、高级、更新。改完的设置立刻生效，不需要重启。';

  @override
  String get guideOfflineMapTitle => '离线地图';

  @override
  String get guideOfflineMapBody => '框选一块区域下载瓦片，没网也能看地图。下载可随时暂停，之后接着下。';

  @override
  String get guideLogTitle => '系统日志';

  @override
  String get guideLogBody => '收发包与链路事件都记在这里。排查问题时先看这儿，右上角可以复制全部日志。';

  @override
  String get guideBackupTitle => '备份与恢复';

  @override
  String get guideBackupBody => '导出设置文件，换机后一键恢复。瓦片与翻译缓存不在备份内，需要重新下载。';

  @override
  String get guideExportAdifTitle => '导出 ADIF';

  @override
  String get guideExportAdifBody => '把收到的台站位置导成 ADIF 文件，供日志软件导入。可选时间范围与模式。';

  @override
  String get guidePacketsTitle => '数据包';

  @override
  String get guidePacketsBody => '原始收发报文列表，用来核对解析结果。点一行可以看到完整内容。';

  @override
  String get guideResetRow => '重新查看功能引导';

  @override
  String get guideResetTitle => '重新查看功能引导？';

  @override
  String get guideResetConfirm => '清空「已看过」记录，各页顶部的小提示卡会再出现一次。';

  @override
  String get guideResetButton => '重新显示';

  @override
  String get guideResetDone => '功能引导已重置';

  @override
  String get guideStationsTitle => '台站列表';

  @override
  String get guideStationsBody => '收到的台站都在这里，可搜索、排序、按距离筛选；列表与地图共用同一份筛选条件。';

  @override
  String get guideTrackHistoryTitle => '轨迹回放';

  @override
  String get guideTrackHistoryBody => '按日期回放某个台站当天走过的路线，拖动时间轴可以看每一段。';

  @override
  String get guideThemeTitle => '主题与界面';

  @override
  String get guideThemeBody => '换配色、背景图、界面材质与缩放；改完立刻生效，可以在同一页对比。';

  @override
  String get guideTranslateTitle => '翻译';

  @override
  String get guideTranslateBody => '设置聊天自动翻译的目标语言与接口。没配接口时不会翻译，这里会说明怎么配。';

  @override
  String get guideAudioTitle => '声卡 TNC';

  @override
  String get guideAudioBody => '用耳机口 / 声卡收发 AFSK 报文：选音频设备、调音量与增益，先「测试音」再连接。';

  @override
  String get guideTncDeviceTitle => '蓝牙 TNC';

  @override
  String get guideTncDeviceBody => '搜索并配对蓝牙 TNC；配对后回到「链路」页把它选作数据来源。';

  @override
  String get guidePkwdwplTitle => '航点 连接器';

  @override
  String get guidePkwdwplBody =>
      '通过串口读取电台输出的航点语句（\$PKWDWPL / \$GPWPL）：选端口与波特率，连上后地图上会出现对方台站。';

  @override
  String get guideMoreInSettings => '之后可在「设置 → 重新查看功能引导」里再看';

  @override
  String get beaconCoarseFix => '网络定位中 · 暂不自动上报';

  @override
  String get beaconCoarseHint => '当前是网络定位（误差常达几百米），自动上报已暂停，GPS 恢复后继续。';

  @override
  String get locationGarmin => '佳明 LiveTrack';

  @override
  String get hrCardTitle => '心率';

  @override
  String get hrCardSubtitle => '蓝牙心率带（标准心率服务），可随信标一起上报';

  @override
  String get hrIncludeInBeacon => '信标附带心率';

  @override
  String get hrIncludeHint => '开启后在位置备注里加 HR=nn；没有读数时不发 HR=0，避免被当成「心率 0」。';

  @override
  String hrConnected(Object name) {
    return '已连接 $name';
  }

  @override
  String get hrWaitReading => '等待读数（把心率带贴紧皮肤）';

  @override
  String get hrSearch => '搜索心率设备';

  @override
  String get hrScanning => '正在搜索…';

  @override
  String get hrStopScan => '停止搜索';

  @override
  String get hrNoDevice => '没有找到心率设备。确认心率带正在广播（多数胸带贴上电极片就开始广播），并让它离手机近一些。';

  @override
  String get hrConnect => '连接';

  @override
  String get hrDisconnect => '断开';

  @override
  String get hrForget => '忘记该设备';

  @override
  String get hrNotSupported => '本机不支持蓝牙心率（该功能在 Android / iOS 版提供）';

  @override
  String get hrConflictWithTnc => '这个设备正被 TNC / 航点 的蓝牙链路使用，不能同时当心率带';

  @override
  String get hrStrapHint =>
      '支持标准心率服务（0x180D）的胸带 / 臂带都行，如 Polar H10、Garmin HRM。心率走 BLE，与 TNC 不冲突。';

  @override
  String get garminCardTitle => '佳明 LiveTrack';

  @override
  String get garminCardSubtitle => '把佳明手表的活动实时位置接进来，随信标上报';

  @override
  String get garminUrlLabel => '分享链接';

  @override
  String get garminPaste => '从剪贴板粘贴';

  @override
  String get garminStart => '开始追踪';

  @override
  String get garminStop => '停止追踪';

  @override
  String get garminRunning => '追踪中';

  @override
  String garminStats(Object n, Object t) {
    return '已转发 $n 个点 · 最后更新 $t';
  }

  @override
  String get garminBadUrl =>
      '链接格式不对。请粘贴完整的 LiveTrack 分享链接（含 /session/…/token/…）';

  @override
  String get garminNoPoints => '还没有取到点。活动可能刚开始，或链接已过期。';

  @override
  String garminError(Object error) {
    return '抓取失败：$error';
  }

  @override
  String get garminHowTo =>
      '在佳明 Connect App 打开活动 → 分享 → 选「APRSlocus」，链接会自动填入并开始追踪；也可手动粘贴。';

  @override
  String get garminSharedToast => '已收到佳明分享链接';

  @override
  String get garminOpen => '去设置';

  @override
  String get garminWebUnsupported =>
      'Web 版不支持（浏览器的跨域限制），请在 Android / Windows 版使用';

  @override
  String get hrForTncNote => '心率带与 TNC 用的是两套蓝牙（BLE / 经典），可以同时连接';

  @override
  String get garminUrlHint => 'livetrack.garmin.com/session/…/token/…';

  @override
  String get beaconGarminSource => '佳明 LiveTrack 上报中';

  @override
  String beaconGarminNext(String s, String hr) {
    return '佳明上报 · $s · ❤$hr';
  }

  @override
  String get posSourceLabel => '位置来源';

  @override
  String get hrSourceLabel => '心率来源';

  @override
  String get ownSourcePhoneGps => '手机 GPS';

  @override
  String positionBeaconDetail(String grid, String detail) {
    return '位置信标 · 网格 $grid · $detail';
  }

  @override
  String beaconAttachedHr(String hr) {
    return '心率 $hr';
  }

  @override
  String get beaconAttachedNone => '未附带心率';

  @override
  String get posSourceIdle => '未追踪（未启动定位）';

  @override
  String get ownSourceGarminLive => '追踪中（手机 GPS 已让位）';

  @override
  String get ownSourceGarminStale => '链接有效，但佳明没有新点（暂时用不到）';

  @override
  String get ownSourceHrIdle => '未连接（点一下连接心率带）';

  @override
  String hrLineHr(String hr) {
    return '心率 $hr';
  }

  @override
  String get garminShareNoLink => '分享的内容里没有找到佳明 LiveTrack 链接';

  @override
  String get hrFromGarmin => '心率来自佳明 LiveTrack（手表）';

  @override
  String get sourceMovedHint => '电台链路（TNC、WLAN 电台、声卡）在「设置 → 设备」里启用';

  @override
  String get posSourcePrecedence =>
      '同时可用时的优先级：模拟/手动位置 › 外接 GPS 模块 › 佳明（手表有实时数据时）› 手机 GPS';

  @override
  String posSourceUsing(String src) {
    return '当前使用：$src';
  }

  @override
  String get posSrcSim => '模拟/手动位置';

  @override
  String get posSrcGarmin => '佳明 LiveTrack';

  @override
  String get posSrcPhone => '手机 GPS';

  @override
  String get posSrcNone => '未定位';

  @override
  String get garminNotStarted => '未开启追踪';

  @override
  String get garminAutoFilled => '已自动填入分享链接';

  @override
  String get garminLinkOk => '链接有效';

  @override
  String get beaconForceCoarse => '强制接受网络定位自动上报';

  @override
  String get beaconForceCoarseHint =>
      '默认不开：网络定位误差常达几百米，自动发出去等于误报坐标。没有 GPS 的设备才建议打开。';

  @override
  String beaconCoarseForced(String s) {
    return '网络定位（粗）· $s';
  }

  @override
  String get beaconCoarseForcedNote => '正在用网络定位（粗）上报';

  @override
  String get advancedMenu => '高级设置';

  @override
  String get aprsStatus => '独立状态报文';

  @override
  String get aprsStatusHint =>
      '这里发一条独立的状态报文（> 开头、不含坐标、不影响位置），与上面备注是两条报文。留空用内置在线帧。';

  @override
  String get beaconAltLabel => '高度（米，留空跟随定位）';

  @override
  String get beaconAltNone => '随定位自动发送 · 当前没有海拔';

  @override
  String get beaconAltTip =>
      '填了用手填海拔，留空跟随定位。发送时按英尺编成 /A=aaaaaa，与 PHG 的天线高度不是一个量。';

  @override
  String get beaconAltWillSend => '当前将发出：';

  @override
  String get beaconAntHeightLabel => '天线高度（英尺）';

  @override
  String get beaconGainLabel => '增益（dB）';

  @override
  String beaconPhgPreview(String phg) {
    return '报文中将包含：$phg';
  }

  @override
  String get beaconPhgTip =>
      '功率 / 天线高度 / 增益同属一个 PHG 字段，填一项就一起发出。功率按实际值取最大档，不要虚报。';

  @override
  String get beaconPhgOverrideHint =>
      '设置 PHG 后，位置报文中的速度、航向（方位角）会被 PHG 替代，无法显示。';

  @override
  String get phgTitle => 'PHG 天线信息';

  @override
  String get phgPower => '功率';

  @override
  String get phgHeight => '天线高度';

  @override
  String get phgGain => '增益';

  @override
  String get phgDirection => '方向';

  @override
  String get phgOmni => '全向';

  @override
  String get beaconPowerLabel => '功率（瓦）';

  @override
  String get txButton => '发射';

  @override
  String get txPartPosition => '位置报文';

  @override
  String get txPartStatus => '状态报文';

  @override
  String txSent(String parts) {
    return '已发射：$parts';
  }

  @override
  String txNoFixKeptStatus(String parts) {
    return '已发射：$parts（还没有定位，带 PHG 的位置报文没能发出）';
  }

  @override
  String connStatusSent(String call) {
    return '已连接 · 状态报文已发送 ($call)';
  }

  @override
  String connTncStatusSent(String arg) {
    return 'TNC 已连接 · 状态报文已发送 ($arg)';
  }

  @override
  String connAudioStatusSent(String call) {
    return '音频已发射 · 状态报文已发送 ($call)';
  }

  @override
  String get codeContribution => '贡献代码';

  @override
  String get historyCharts => '折线图';

  @override
  String get historyChartsShow => '显示折线图';

  @override
  String get historyChartsHide => '隐藏折线图';

  @override
  String get historyChartHr => '心率';

  @override
  String get historyChartSpeed => '速度';

  @override
  String get historyChartDist => '里程';

  @override
  String get audioOutDevice => '播放设备';

  @override
  String get audioInDevice => '采集设备';

  @override
  String get audioDeviceDefault => '系统默认';

  @override
  String get audioDeviceHint => '设备已保存；重新连接音频链路后生效';

  @override
  String get tncTxSerial => '发射串口';

  @override
  String get tncTxSerialDefault => '与接收同一个';

  @override
  String get tncTxSerialHint => '已保存。默认与接收共用一个口；分开口可避免 Windows 上读写争用同一 COM 口。';

  @override
  String get beaconBarStyle => '上报状态栏';

  @override
  String get beaconBarClassic => '经典';

  @override
  String get beaconBarDetailedOption => '详细';

  @override
  String get beaconBarStyleTip =>
      '经典＝一行（状态 + 立即上报）；详细＝多一行判据：当前档位、还差多少秒、距离打点还差多少米、转弯还差多少度，并每秒刷新一次。';

  @override
  String get beaconBarTierNetwork => '网络定位固定间隔';

  @override
  String get beaconBarTierSmart => '智能档';

  @override
  String beaconBarTierSmartFrom(String speed) {
    return '智能档 · ≥$speed km/h';
  }

  @override
  String get beaconBarTierFixed => '固定间隔';

  @override
  String beaconBarTimeLeft(String time) {
    return '时间 $time';
  }

  @override
  String beaconBarDistLeft(String dist) {
    return '距离 $dist';
  }

  @override
  String beaconBarTurnLeft(String cur, String need) {
    return '转弯 $cur° / $need°';
  }

  @override
  String beaconBarTurnLowSpeed(String speed) {
    return '转弯待机 · 需 ≥$speed km/h';
  }

  @override
  String beaconBarTurnWait(String time) {
    return '转弯待机 · $time 后可判';
  }

  @override
  String get netSymbol => '网络定位时的台站图标';

  @override
  String get netSymbolHint =>
      '纯网络定位的点可能偏几百米到几公里，换一个图标能让别人一眼看出「这是网络标的位」。默认跟随「我的符号」。';

  @override
  String get netSymbolFollow => '跟随我的符号';

  @override
  String get extGpsStandby => '外置 GPS 优先时手机 GPS 待机';

  @override
  String get extGpsStandbyTip => '外置 GPS 在推数据时停掉手机定位省电；外置失效会自动切回手机 GPS。';

  @override
  String get sponsorEntry => '赞助与鸣谢';

  @override
  String get sponsorEntryDesc => '名单与赞助方式（服务器与地图流量都靠它）';

  @override
  String get connectingGitHub => '正在连接 GitHub';

  @override
  String get expandNotes => '展开全部';

  @override
  String get collapseNotes => '收起';

  @override
  String get hrAlarmCard => '心率异常告警';

  @override
  String get hrAlarmCardSub => '读数越界时弹警告，可一键拨号或向附近台站求助';

  @override
  String get hrAlarmEnabled => '启用异常告警';

  @override
  String get hrAlarmEnabledTip =>
      '只提醒，不代替你行动：拨号与发求助都必须你亲手按（误报的代价不对称）。判定用的是实时读数，读数过期时不会报警。';

  @override
  String get hrAlarmHighLabel => '上限（bpm）';

  @override
  String get hrAlarmHighTip =>
      '读数达到或超过它即告警。取值 80~240。这是「明显不正常」而非运动区间，普通运动心率不该设在 150 以下。';

  @override
  String get hrAlarmLowLabel => '下限（bpm）';

  @override
  String get hrAlarmLowTip => '读数达到或低于它即告警（取值 20~100）。静息心率偏低的人应向医生确认后再改这个值。';

  @override
  String get hrAlarmTelLabel => '紧急号码';

  @override
  String get hrAlarmTelTip => '告警时「拨打」用这个号码，默认 120。不同地区/场景可以改成 112 或队友的号码。';

  @override
  String get hrAlarmTitle => '心率异常';

  @override
  String hrAlarmBody(String bpm, String low, String high) {
    return '检测到心率 $bpm bpm，超出设定范围 $low~$high。不适请拨打急救电话，或向附近 100 公里内的台站求助。';
  }

  @override
  String get hrAlarmDismiss => '我没事';

  @override
  String get hrAlarmCall => '拨打急救电话';

  @override
  String get hrAlarmSendNearby => '向附近台站求助';

  @override
  String get hrAlarmNoDialer => '这台设备不能打电话';

  @override
  String get hrAlarmNoNearby => '附近 100 公里内没有已知台站';

  @override
  String get hrAlarmSendConfirmTitle => '确认发送求助';

  @override
  String hrAlarmSendConfirmBody(String n, String calls) {
    return '将向最近的 $n 个台站各发一条消息： $calls 这些消息会出现在对方的手机上，请确认后再发。';
  }

  @override
  String hrAlarmSent(String n) {
    return '已向 $n 个台站发出求助';
  }

  @override
  String hrAlarmNotif(String bpm) {
    return '心率异常 $bpm bpm';
  }

  @override
  String get locExtGpsActive => '外置 GPS 供位 · 手机 GPS 已待机';

  @override
  String get locExtGpsLost => '外置 GPS 已失效 · 改用手机 GPS';

  @override
  String get locPhoneGpsActive => '手机 GPS 已接管';

  @override
  String get linkNoServer => '还没填服务器地址 · 点一下去设置里填';

  @override
  String get linkNoPasscode => '还没填验证码 · 点一下去设置里填';

  @override
  String get lifeGuard => '生命守护';

  @override
  String get lifeGuardSubtitle => '心率异常告警与求助入口';

  @override
  String get lifeGuardEntryDesc => '心率异常时告警、拨打急救、向附近台站求助';

  @override
  String get lifeGuardBeta => '测试功能';

  @override
  String get lifeGuardIntroTitle => '这是什么';

  @override
  String get lifeGuardIntroBody =>
      '连接心率设备后，读数越过上下限会告警并弹系统通知。告警里可拨打急救电话，或向附近台站求助，两者都需要你亲手按。';

  @override
  String get lifeGuardCondTitle => '开启条件';

  @override
  String get lifeGuardCondSubtitle => '满足这些条件它才会说话';

  @override
  String get lifeGuardCondBody =>
      '条件：开关已开、心率设备在推数据、读数越过上下限、距上次告警超过 3 分钟。读数过期不报警。';

  @override
  String get lifeGuardNearbyNote =>
      '「向附近台站求助」只在告警里手动触发：给 100 公里内最近 5 个台站各发一条求助短信，发送前再确认一次。';

  @override
  String get lifeGuardMovedHint => '已移到「设置 → 生命守护」';

  @override
  String get hrAlarmCurrent => '当前生效';

  @override
  String get hrAlarmRangeNote => '上限 80~240、下限 20~100。这是「明显不正常」的线，不是运动区间。';

  @override
  String get beaconIncludeSteps => '步数';

  @override
  String get stepsTodayLabel => '今日步数';

  @override
  String stepsCount(String n) {
    return '$n 步';
  }

  @override
  String get stepsUnsupported => '这台设备没有计步传感器';

  @override
  String get stepsNeedPermission => '需要授权才能读取';

  @override
  String get stepsGrant => '授予「身体活动」权限';

  @override
  String get stepsGranted => '已授权，开始计步';

  @override
  String get stepsDenied => '未授权，步数读不到';

  @override
  String get stepsHint =>
      '步数来自手机计步传感器，可随信标发出（STEPS=），对方也是 APRSlocus 就能在排行榜看到你。';

  @override
  String get sportRank => '运动排行榜';

  @override
  String get sportRankDesc => '今日步数排行（基于信标里的 STEPS=）';

  @override
  String get sportRankToday => '今日';

  @override
  String get sportRankEmpty => '今天还没收到带步数的 APRSlocus 信标。';

  @override
  String get sportRankNote =>
      '排名只统计本机收到的报文，且对方信标里要开着「步数」，所以这是「我听得到的邻居」排行，不是全网。';

  @override
  String get sportRankNoSteps => '未附带步数';

  @override
  String get sportRankMe => '我';

  @override
  String get sportRankEntryDesc => '今日步数排行（只统计本机收到的报文）';

  @override
  String get sportRankGateTitle => '要先自己打开才看得到';

  @override
  String get sportRankGateSubtitle => '这是一份互相可见的榜单';

  @override
  String get sportRankGateBody =>
      '榜单上的数字来自别人主动发出的 STEPS=。这里改成互相可见：你开了上传，才看得到别人的。';

  @override
  String get sportRankGateWhatSent =>
      '打开后信标备注里多一个 STEPS=<今天步数>，对方也是 APRSlocus 才看得懂。';

  @override
  String get sportRankGateEnable => '打开上传，查看榜单';

  @override
  String get downloadAlreadyRunning => '已经有一个下载在进行';

  @override
  String get downloadCancel => '取消下载';

  @override
  String get downloadCanceled => '已取消下载';

  @override
  String get downloadBackgroundHint =>
      '可以离开这一页或把应用切到后台，下载会继续（进度也在通知栏里）。但应用进程被系统结束时会中断。';

  @override
  String notifUpdateDownload(String tag, String pct) {
    return '正在下载更新 $tag · $pct%';
  }

  @override
  String get notifUpdateReady => '更新包已下载 · 打开更新页安装';

  @override
  String get notifUpdateFailed => '更新包下载失败';

  @override
  String get sportRankGateNoSensor => '这台设备没有计步传感器：打开也发不出步数，只是让你能看别人的榜单。';

  @override
  String get stepsWaiting => '等待步数数据 · 走几步就会出现';

  @override
  String get crashCard => '碰撞与摔倒检测';

  @override
  String get crashCardSub => '用手机加速度判断，检测到就提醒（测试）';

  @override
  String get crashEnabled => '启用碰撞/摔倒提醒';

  @override
  String get crashHowItWorks =>
      '摔倒：先失重（总加速度接近 0）、落地冲击、之后 12 秒几乎不动。碰撞：没有失重，冲击要约两倍灵敏度，再加 12 秒不动。只看单个尖峰会把手放桌上、过减速带都算进去，所以加了这些条件。';

  @override
  String get crashNoSensor => '这台设备没有加速度计，检测不了';

  @override
  String get crashPending => '检测到冲击，正在观察';

  @override
  String get crashFalsePositive => '会误报：过减速带后正好停了 12 秒就满足判据。按「我没事」即可。';

  @override
  String get crashAlarmTitle => '检测到疑似碰撞或摔倒';

  @override
  String get crashAlarmBody =>
      '检测到强烈冲击后一直没有明显移动（约 12 秒）。如果你没事，按「我没事」；如果无法行动，请拨打急救电话，或向附近 100 公里内的台站求助。这是启发式判断，不是工程级检测。';

  @override
  String get crashNotif => '生命守护：检测到疑似碰撞';

  @override
  String get icomLanTitle => 'WLAN 电台直连';

  @override
  String get icomLanEnable => '启用 WLAN 电台直连';

  @override
  String get icomLanHost => '电台 IP';

  @override
  String get icomLanPort => '控制端口';

  @override
  String get icomLanUsername => '用户名（Network User）';

  @override
  String get icomLanPassword => '密码（Network User）';

  @override
  String get icomLanHint =>
      '在电台 WLAN 设置里开启遥控并设用户名 / 密码，手机与电台上同一网段；音频固定 12000 Hz。';

  @override
  String get codeContributionIcomLan => 'WLAN 电台直连';

  @override
  String get honorCelebrateTitle => '恭喜获得新荣誉';

  @override
  String get honorCelebrateOk => '太棒了';

  @override
  String confirmSendToGroup(String group) {
    return '确认发送到 $group？';
  }

  @override
  String confirmInviteMember(String call) {
    return '确认邀请 $call 加入群聊？';
  }

  @override
  String confirmCreateGroup(int n) {
    return '确认创建群聊并向 $n 位成员发出邀请？';
  }

  @override
  String get choosePackage => '选择安装包';

  @override
  String get pkgRecommended => '推荐';

  @override
  String get choosePackageHint =>
      '64 位包给绝大多数手机（应用内更新也用它）；_armeabi-v7a 是 32 位老机型；_x86_64 只用于模拟器 / Chromebook。';

  @override
  String get lifeGuardStrongHint =>
      '告警走高优先级系统通知（响铃 / 震动 / 锁屏横幅），请允许本应用通知并关闭免打扰。';

  @override
  String get crashSensitivity => '检测灵敏度';

  @override
  String get crashSensGentle => '灵敏';

  @override
  String get crashSensStandard => '标准';

  @override
  String get crashSensFirm => '抗颠簸';

  @override
  String get crashSensHint => '决定多大的冲击才算数：摔倒按阈值，碰撞要求约两倍。骑车颠簸用「抗颠簸」，默认「标准」。';

  @override
  String get crashFallAlarmTitle => '检测到疑似摔倒';

  @override
  String get crashFallAlarmBody =>
      '手机先自由落体、随后落地冲击，再之后约 12 秒没有明显移动。若你没事按「我没事」；无法行动就拨打急救电话，或向附近 100 公里内的台站求助。这是启发式判断。';

  @override
  String get crashKindHint => '摔倒通常先失重、再落地冲击；碰撞没有失重，冲击要约两倍阈值才认。两者处理方式相同。';

  @override
  String get stationRetention => '台站保留天数';

  @override
  String get stationRetentionTip =>
      '超过这个天数没再听到的台站，会在启动时自动清理。0 = 关闭自动清理（仍可手动清理）。';

  @override
  String get pruneOldData => '清理过时台站';

  @override
  String get pruneOldDataDesc => '按天数清理长期没再听到的台站，只留下还有用的';

  @override
  String get pruneHint => '只清理普通台站；收藏与手动添加的台站会保留。清理不可恢复。';

  @override
  String get pruneNone => '没有需要清理的台站';

  @override
  String pruneConfirm(String n, String m) {
    return '将清理 $n 天没有再听到的 $m 个台站（收藏 / 手动添加的会保留），此操作不可恢复。';
  }

  @override
  String pruneDone(String n) {
    return '已清理 $n 个过时台站';
  }

  @override
  String get retentionOff => '未启用自动清理（保留天数为 0）；可手动清理，或先设置保留天数';

  @override
  String prunePreview(String n) {
    return '将清理 $n 个';
  }

  @override
  String nDays(String n) {
    return '$n 天';
  }

  @override
  String get retentionDaysOff => '关闭（不自动清理）';

  @override
  String get pruneWithin => '清理多少天前的台站';

  @override
  String get pruneWithinTip =>
      '手动清理使用的天数，与上面的自动清理保留天数相互独立，选几天就只清掉「这么多天没再听到」的普通台站。';

  @override
  String get prunePickDays => '请先选择天数';

  @override
  String get factoryReset => '清除所有数据并重新初始化';

  @override
  String get factoryResetDesc => '连呼号与所有设置一起清除，重新运行首次引导';

  @override
  String get factoryResetIntro => '把本应用恢复到「刚安装」的状态：';

  @override
  String get factoryResetCallsign => '呼号与 SSID';

  @override
  String get factoryResetSettings => '服务器、信标、界面等全部设置';

  @override
  String get factoryResetWarn => '此操作不可恢复，且会重新运行首次引导。建议先导出一次备份。';

  @override
  String get factoryResetButton => '清除所有数据并重新初始化';

  @override
  String get factoryResetConfirm =>
      '将清除呼号、服务器、信标与界面等全部设置，以及台站、消息、日志、轨迹等全部数据，然后重新运行首次引导。此操作不可恢复。';

  @override
  String get reportActions => '上报';

  @override
  String get reportNow => '立即上报';

  @override
  String get reportAutoStart => '开启自动上报';

  @override
  String get reportAutoStop => '停止自动上报';

  @override
  String get reportTagAuto => '自动';

  @override
  String get reportTagOnce => '单次';

  @override
  String get reportStatusAuto => '自动上报中';

  @override
  String get reportStatusOnce => '单次上报';

  @override
  String get reportToggleHint =>
      '点一下切换：自动上报＝按间隔 / 距离 / 转弯自动发射；单次上报＝只有点「立即上报」才发射（两者都可以随时手动发一次）。';

  @override
  String get reportRfEnabledToast => '已开启射频信标并开始自动上报';

  @override
  String get reportEnabledToast => '已开启自动上报';

  @override
  String get reportDisabledToast => '已停止自动上报，改为仅单次上报';

  @override
  String get autoReportEntryHint =>
      '开关随时可在主界面改：地图左下/底部的「自动 / 单次」按钮点一下即切换，旁边「立即上报」立即发一次。';

  @override
  String backupTracks(int n) {
    return '包含 $n 天的历史轨迹';
  }

  @override
  String get sendPositionBeacon => '发射位置信标';

  @override
  String get strategyMap => '策略地图';

  @override
  String get strategyMapHint => '与同群队友共享标点、路线与集合点（经 APRS 消息）';

  @override
  String get strategyPickGroup => '选择群组';

  @override
  String get strategyNeedGroup => '请先加入或选择一个群组';

  @override
  String get strategyNoGroup => '先加入一个群组才能使用策略地图';

  @override
  String get strategyAddPoint => '标点';

  @override
  String get strategyAddLine => '划线';

  @override
  String get strategyAddCircle => '画圈';

  @override
  String get strategyAddRally => '集合点';

  @override
  String get strategyNavigate => '导航';

  @override
  String get strategyEditInfo => '编辑信息';

  @override
  String get strategyDeleteItem => '删除';

  @override
  String get strategyClearAll => '清空图层';

  @override
  String get strategyClearConfirm => '清空本群共享的全部标点、路线与集合点？此操作会同步给所有队友。';

  @override
  String get strategyLabel => '名称';

  @override
  String get strategyLabelHint => '为这个点起个名（可选）';

  @override
  String get strategyRadius => '半径（米）';

  @override
  String get strategyRadiusHint => '半径（米），例如 800';

  @override
  String get strategySend => '共享';

  @override
  String get strategyShared => '已共享到群';

  @override
  String get strategyEmpty => '图层还是空的，用下方工具放一个标点或集合点。';

  @override
  String get strategySnapshot => '同步';

  @override
  String get strategyLineHint => '依次点击地图放点（至少 2 个），点「完成」结束';

  @override
  String get strategyNeedTwoPoints => '划线至少需要两个点';

  @override
  String strategyItemOf(String call) {
    return '由 $call 共享';
  }

  @override
  String get strategyPan => '平移';

  @override
  String get strategySendFailed => '已显示，但未发送成功（请检查连接）';

  @override
  String get strategyTeammates => '队友位置';

  @override
  String strategyTeammateOf(String call) {
    return '$call 的位置';
  }

  @override
  String get strategyColor => '颜色';

  @override
  String get strategyColorDefault => '默认';

  @override
  String get strategySeeInMap => '点击查看策略地图';

  @override
  String strategySharedItem(String call, String kind) {
    return '$call 共享了一个$kind';
  }

  @override
  String get strategyRetry => '重发未确认';

  @override
  String get strategyRetryAll => '重发全部';

  @override
  String strategyAckPending(int n) {
    return '$n 帧未被确认（射频丢包时点重发）';
  }

  @override
  String get strategyAckOk => '队友已确认收到';

  @override
  String get strategyRetryNone => '没有未确认的帧';

  @override
  String get groupRfNotice =>
      '射频模式：群聊与策略帧都按广播发送，队友守听同一频段即可收到。策略帧需队友回执确认，丢包时在策略地图页点重发。';

  @override
  String get chatNeedConnect => '未连接服务器，无法发送；请先连接数据来源。';

  @override
  String strategyUpdatedItem(String call, String kind) {
    return '$call 更新了$kind';
  }

  @override
  String strategyDeletedItem(String call, String kind) {
    return '$call 删除了$kind';
  }

  @override
  String strategyClearedMsg(String call) {
    return '$call 清空了共享图层';
  }

  @override
  String get sendLocation => '发送位置点';

  @override
  String get needFixToSendLocation => '还没有定位，暂时无法发送位置点';

  @override
  String get msgLocation => '位置点';

  @override
  String get locationTapToView => '点击在地图查看';

  @override
  String get locationPickTitle => '选点发送位置点';

  @override
  String get locationPickHint => '在地图上点击要发送的坐标';

  @override
  String get locationMyPos => '我的位置';

  @override
  String locationSendTo(String call) {
    return '发送给 $call';
  }

  @override
  String get chatMore => '更多';

  @override
  String get stationTapToView => '点击查看台站';

  @override
  String get locationPickStations => '选择台站';

  @override
  String get locationSearchHint => '搜索呼号 / 别名';

  @override
  String get locationNoStation => '没有匹配的台站';

  @override
  String get locationPrevPage => '上一页';

  @override
  String get locationNextPage => '下一页';

  @override
  String get shareStation => '分享台站';

  @override
  String get shareStationPick => '发送到哪个会话？';

  @override
  String shareStationSent(String call) {
    return '已分享 $call';
  }

  @override
  String locationPageInfo(String n, String m) {
    return '第 $n / $m 页';
  }

  @override
  String get packetSource => '来源';

  @override
  String get packetSrcLocal => '本机';

  @override
  String get packetSrcAprsIs => 'APRS-IS';

  @override
  String get packetSrcTnc => 'TNC';

  @override
  String get packetSrcAudio => '声卡';

  @override
  String get packetSrcK10 => 'K10';

  @override
  String get packetSrcK10History => 'K10 历史补录';

  @override
  String get packetSrcPkwdwpl => 'Kenwood';

  @override
  String get audioTxAmplitude => '输出幅度（0.05~1.0）';

  @override
  String get audioTxAmplitudeTip =>
      '发射波形幅度。削顶会毁掉频谱，过低对端收不到。默认 0.6，接电台先试 0.5~0.7。';

  @override
  String get audioTxSourceRow => '发射来源';

  @override
  String get audioTxSourceYes => '是本链路';

  @override
  String audioTxNotSourceWarn(String src) {
    return '音频链路已连上，但发射来源不是它：消息与信标会从「$src」发出。';
  }

  @override
  String get audioTxPttHint =>
      '音频链路不按 PTT，只播放 AFSK。要发射需电台自身键控：VOX 或支持 PTT 的数据线。';

  @override
  String get updateChannelAliyunHint => '⚠️ 由开发团队付费，请少量使用 🙏';

  @override
  String get connectingAliyun => '正在通过阿里云 OSS 检查更新 ☁️';

  @override
  String get icomAudioSampleRate => '音频采样率';

  @override
  String get icomAudioFmtValue => '12000 Hz (LPCM 16-bit 单声道)';

  @override
  String get icomLanHotspotRoutingHint =>
      '连上电台热点后，电台数据会绑定到 Wi-Fi 局域网，移动数据仍用于 APRS-IS 上网。';

  @override
  String get posSrcSpp => '外接 GPS 模块';

  @override
  String get locationExtGps => '外接 GPS（蓝牙）';

  @override
  String get dataSourceNmeaGps => '外接 GPS（蓝牙）';

  @override
  String get dataSourceNmeaGpsDesc =>
      '读取 GPS 模组输出的 NMEA 0183 定位语句，作为本机位置来源（只收不发）';

  @override
  String get dataSourceNmeaGpsHint =>
      '这条链路供的是本机位置（不是别人的报文）：接上后位置优先用它，模组断流 30 秒后自动交回手机 GPS';

  @override
  String get extGpsDeviceTitle => '外接 GPS';

  @override
  String get extGpsDeviceDesc =>
      '蓝牙 SPP / K10 Pro BLE (Android) / 串口上的 NMEA 0183 位置来源';

  @override
  String get extGpsBindTitle => '设备与连接';

  @override
  String get extGpsBindSubtitle => '扫描已配对设备并绑定（蓝牙权限与其它链路共用）';

  @override
  String get extGpsTip =>
      '接上后位置优先用模组（常架在车顶或窗外，比手机与手表准）；拿不到新定位 30 秒后自动交回手机 GPS。';

  @override
  String get extGpsReadOnly => '只收不发：模组只输出位置，不参与发射';

  @override
  String get extGpsStatTitle => '定位接收';

  @override
  String extGpsStats(String rx) {
    return '已收定位 $rx 条';
  }

  @override
  String get extGpsStatNoFix => '语句有效但还没定上';

  @override
  String get extGpsStatMismatch => '校验和不符';

  @override
  String get extGpsStatRejected => '丢弃/无效语句';

  @override
  String get extGpsStatIgnored => '其它 NMEA 语句（已忽略）';

  @override
  String get extGpsSatellites => '卫星';

  @override
  String get extGpsAccuracy => '精度';

  @override
  String get extGpsWaitingFix => '已连接，正在搜星（还没有一次可用定位）';

  @override
  String get extGpsSilent => '已连接，但没有收到任何语句（查供电 / 是否被别的应用占着）';

  @override
  String get extGpsLogEmpty => '暂无外接 GPS 日志';

  @override
  String get ownSourceExtGpsLive => '外接模块供位（手机 GPS 已让位）';

  @override
  String get deviceInUseByOther => '已被其它链路占用，不能重复绑定';

  @override
  String get extGpsStrictChecksum => '严格校验和（不符即丢弃）';

  @override
  String get extGpsStrictChecksumTip =>
      '默认开启：校验和不符的 GPS 语句整条丢弃，避免坏字节带偏定位。杂牌模组可关掉。';

  @override
  String get beaconSppSource => '外接 GPS 上报中';

  @override
  String beaconSppNext(String s) {
    return '外接 GPS 上报 · $s';
  }

  @override
  String get linkScanAction => '扫描设备';

  @override
  String get linkConnectAction => '连接设备';

  @override
  String get linkBoundDevice => '已绑定设备';

  @override
  String get linkNotBound => '未绑定设备';

  @override
  String get linkNoPaired => '未找到设备 · 请先在系统蓝牙设置里配对，或插上 USB 串口线（OTG）';

  @override
  String get beaconIncludeSats => '卫星数';

  @override
  String get beaconSatsNow => '当前卫星数';

  @override
  String get beaconSatsHint =>
      '卫星数来自供位来源（手机 GPS 或外接 GPS 的 GGA）。SAT=nn 是非标准备注，第三方地图只当文字显示；没有值时不发 0。';

  @override
  String get extGpsFixTitle => '当前定位';

  @override
  String get extGpsFixSubtitle => '模组最近一条定位；坐标与龄期是这页最该看的两个数。';

  @override
  String get extGpsFixAge => '最近定位';

  @override
  String get extGpsFixType => '定位类型';

  @override
  String get extGpsFixType2d => '二维定位（2D）';

  @override
  String get extGpsFixType3d => '三维定位（3D）';

  @override
  String get extGpsFixTypeNoFix => '未定位（GSA 说还没定上）';

  @override
  String get extGpsFixTypeNone => '模组没报（不发 GSA）';

  @override
  String get extGpsFixUtc => '模组时间（UTC）';

  @override
  String get extGpsFixSource => '触发语句';

  @override
  String get extGpsFixRaw => '最近语句';

  @override
  String get extGpsFixHint =>
      '精度按 HDOP 估算（≈ HDOP × 5 m），不是实测；定位类型来自 GSA，只发 RMC / GGA 的模组没有这项。';

  @override
  String get beaconSatsUnknown => '当前来源没有卫星数：网络定位本来就没有，部分机型也不返回。';

  @override
  String get lockMapCenter => '锁定地图中心';

  @override
  String get unlockMapCenter => '取消锁定地图中心';

  @override
  String get partners => '伙伴';

  @override
  String get partnerAprsnetCnDesc => '信标不止，回响不息';

  @override
  String get serverMissing => '未配置';

  @override
  String get serverMissingWarning => '服务器地址没填 · 连不上 APRS-IS，先填一个服务器地址再连接';

  @override
  String get historyExportGpx => '导出 GPX';

  @override
  String get gpxRangeTitle => '选择要导出的时间范围';

  @override
  String get gpxRangeToday => '今天';

  @override
  String get gpxRangeWeek => '最近 7 天';

  @override
  String get gpxRangeMonth => '最近 30 天';

  @override
  String get gpxRangeYear => '最近 1 年';

  @override
  String get gpxRangeCustom => '自定义时间';

  @override
  String get gpxRangeEmpty => '这个范围里没有轨迹点。';

  @override
  String gpxExported(String days, String points) {
    return '已导出 $days 天 · $points 个轨迹点';
  }

  @override
  String get gpxExportFailed => '导出失败，请检查存储权限或剩余空间';

  @override
  String gpxSavedTo(String path) {
    return '已保存到：$path';
  }

  @override
  String get permCheckTitle => '权限被关掉了';

  @override
  String get permCheckLocation => '定位权限没开，地图标不出位置，也不能上报。';

  @override
  String get permCheckNotify => '通知权限没开，提醒和生命守护告警都看不到。';

  @override
  String get searchHistoryTitle => '最近搜过的';

  @override
  String get serverHistoryTitle => '最近连过的服务器';

  @override
  String get serverAccountTitle => '账号';

  @override
  String get serverAccountHint => '服务器给的账号';

  @override
  String get serverPasswordTitle => '口令';

  @override
  String get serverPasswordHint => '服务器给的口令';

  @override
  String get serverAccountNote => '只有 APRSNETCN 这类服务器要账号和口令，标准 APRS-IS 留空就行。';

  @override
  String get acnSyncTitle => '同步 24 小时台站';

  @override
  String get acnSyncLast => '上次同步';

  @override
  String acnSyncDone(String total, String added) {
    return '服务器上有 $total 台，新并入 $added 台';
  }

  @override
  String get acnSyncNoAccount => '填了账号和口令才能同步。';

  @override
  String get stationSource => '来源';

  @override
  String get acnCardTitle => 'APRSNETCN SERVER';

  @override
  String get acnCardSubtitle => '基于 APRSNETCN SERVER 协议的服务器，收发都能走它。';

  @override
  String get acnLinkSwitch => 'APRSNETCN';

  @override
  String get acnLinkStatus => '链路状态';

  @override
  String get acnLinkNote => '报文从你在链路卡片上勾选的那条发。这条链路收来的台站会标成来自服务器，也不做网关转递。';

  @override
  String get acnAccountNote => '服务器发给白名单呼号的账号口令。留空就只按 passcode 收报文。';

  @override
  String get packetSrcAcn => 'APRSNETCN';

  @override
  String get acnLoginTitle => '登录';

  @override
  String get acnLoginOk => '已验证';

  @override
  String get acnLoginRejected => '账号或口令不对';

  @override
  String get acnSyncNow => '立即同步';

  @override
  String get acnSyncing => '同步中…';

  @override
  String get acnSyncHint => '按下按钮才拉，连上链路不会自己拉。';

  @override
  String get sourceGroupInternet => '互联网链接';

  @override
  String get sourceGroupRadio => '电台链路';

  @override
  String get acnPageLead =>
      '基于 APRSNETCN SERVER 协议的 APRS-IS 服务器。地址在「设置 → 服务器」里填，收发都走它；两条链路可同时在线。';

  @override
  String get acnServerProto => '服务器协议';

  @override
  String acnServerRetention(String hours) {
    return '位置保留 $hours 小时';
  }

  @override
  String get acnDefaultFilter => '默认订阅';

  @override
  String get acnAllPackets => '全部报文';

  @override
  String get acnOpenMap => '台站地图';

  @override
  String get channelsSubtitle => '两台服务器可以同时在线，报文两边各收一份。';

  @override
  String get acnOpenSettings => '地址与账号';

  @override
  String get acnFilterTitle => '筛选';

  @override
  String get acnFilterSubtitle => '半径内的台站，加上你列的呼号。';

  @override
  String get acnFilterRadius => '半径（公里）';

  @override
  String get acnFilterCalls => '再加上这些呼号';

  @override
  String get acnFilterCallsHint => '呼号，按回车加上';

  @override
  String get txChannel => '发送渠道';

  @override
  String get txChannelHint => '报文只从这一条发。';

  @override
  String get translateProviderBili => 'B站 Index-Translate';

  @override
  String get translateProviderBiliDesc => '免密钥，免费。B 站公开的翻译模型，公共接口不保证一直可用。';

  @override
  String get translateBiliUrl => '接口地址';

  @override
  String get translateBiliModel => '模型';

  @override
  String get translateBiliTip => '公共接口可能限流。自己部署时把地址和模型换成自己的。';

  @override
  String get txSourcePick => '用这条链路发送';

  @override
  String get acnPasscodeHint => '留空就用 APRS-IS 那条链路的 passcode';

  @override
  String get aprsIsServerTitle => 'APRS-IS 服务器';

  @override
  String get aprsIsServerLead => '地址、端口与 passcode 都填在这里。';

  @override
  String get aprsIsCardSubtitle => '登录参数与连接状态';

  @override
  String get aprsIsEntryDesc => '地址、端口与 passcode';

  @override
  String get txKindPosition => '位置与状态报文';

  @override
  String get notifLiveTitle => '实时通知';

  @override
  String get notifLiveHint =>
      '开启后，Android 16 会把常驻通知提成状态栏那一小条，iPhone 上显示在灵动岛和锁屏；显示什么在下面选。';

  @override
  String get notifTitle => '通知';

  @override
  String get notifStyleTitle => '通知显示样式';

  @override
  String get notifStylePlain => '普通常驻通知';

  @override
  String get notifStylePlainDesc => '通知栏里一条常驻通知，展开看全部文字。';

  @override
  String get notifStyleLive => '实时更新';

  @override
  String get notifDiag => '通知诊断';

  @override
  String get notifDiagDesc => '看这台手机支持不支持实时更新、焦点通知，缺哪一环。';

  @override
  String get notifStyleFocus => '小米焦点通知';

  @override
  String get notifStyleFocusDesc =>
      '小米、Redmi、POCO 上试小米的焦点通知（超级岛）；没有厂商许可时，照样退回实时更新或普通通知。';

  @override
  String get notifLiveTextTitle => '实时更新的文字';

  @override
  String get notifLiveTextDefault => '默认';

  @override
  String get notifLiveTextCounts => '收发数';

  @override
  String get notifLiveTextGrid => '网格';

  @override
  String get notifLiveTextCourse => '朝向';

  @override
  String get notifLiveTextBeacon => '发射倒计时';

  @override
  String get notifLiveOff => '这一档暂时停用：在部分系统上它会把常驻通知弄没。现在按普通常驻通知发。';

  @override
  String get notifLiveTextMsgs => '未读消息';

  @override
  String get notifLiveTextNear => '附近台站';

  @override
  String get notifLiveTextSpeed => '速度';

  @override
  String get notifLiveTextAlt => '高度';

  @override
  String get notifLiveTextHr => '心率';

  @override
  String get notifLiveTextBatt => '电量';

  @override
  String get notifLiveTextTrip => '本次里程';

  @override
  String notifLiveNearShort(String n) {
    return '$n 台';
  }

  @override
  String get consentTitle => '上传与发射的单独同意';

  @override
  String get consentLead => '开启上传或发射之前，先单独确认下面三件事。';

  @override
  String get consentNatureTitle => '信息性质';

  @override
  String get consentNatureBody => '你即将上传的内容包含行踪轨迹，属于《个人信息保护法》下的敏感个人信息。';

  @override
  String get consentNeedTitle => '必要性';

  @override
  String get consentNeedBody => 'APRS 功能依赖把位置发到公开网络，不存在不上传就能实现同等功能的替代方式。';

  @override
  String get consentImpactTitle => '对个人权益的影响';

  @override
  String get consentImpactBody =>
      '数据进入 APRS-IS 后由第三方服务器存储，部分公开服务器对位置的留存可达 180 天或更久。';

  @override
  String get consentAgree => '我同意';

  @override
  String get consentScopeInternet => 'APRS-IS 信标上传';

  @override
  String get consentScopeRf => '射频信标发射';

  @override
  String get consentScopeIgate => 'iGate 转发';

  @override
  String get consentAccept => '同意并开启';

  @override
  String get consentCancel => '暂不开启';

  @override
  String get consentPickOne => '至少勾选一项要开启的功能。';

  @override
  String get consentPickAgree => '请先勾选「我同意」。';

  @override
  String get consentSection => '单独同意';

  @override
  String get consentSectionHint => '关掉一项，对应功能立刻停止发送新数据；已经发出去的收不回。';

  @override
  String get consentLogTitle => '同意日志';

  @override
  String get consentLogEmpty => '还没有记录。';

  @override
  String get consentLogClear => '清除同意日志';

  @override
  String get consentLogClearHint => '只清日志，已经作出的同意不受影响。';

  @override
  String get consentLogCleared => '同意日志已清除';

  @override
  String get consentActGrant => '同意';

  @override
  String get consentActRevoke => '撤回';

  @override
  String get autoStartTitle => '打开软件时';

  @override
  String get autoStartNone => '不做操作';

  @override
  String get autoStartConnect => '自动连接';

  @override
  String get autoStartReport => '自动上报';

  @override
  String get autoStartNoneHint => '打开软件后什么都不做。';

  @override
  String get autoStartConnectHint => '打开软件后自动连上服务器，上报仍然要你自己点。';

  @override
  String get autoStartReportHint => '打开软件后自动连上服务器，并直接开始上报位置。';

  @override
  String get autoStartAskTitle => '要开启吗';

  @override
  String get autoStartAskConnect => '以后每次打开软件都会自动连接服务器。';

  @override
  String get autoStartAskReport => '以后每次打开软件都会自动连接服务器，并开始上报位置。';

  @override
  String get autoStartAskOk => '开启';

  @override
  String get autoStartAskCancel => '取消';

  @override
  String get mvTitle => '需要更新';

  @override
  String mvBody(String min) {
    return '本版本已停止支持。更新到 $min 或更高版本之后才能继续使用。';
  }

  @override
  String get mvCurrent => '当前版本';

  @override
  String get mvRequired => '最低版本';

  @override
  String get mvReason => '说明';

  @override
  String get mvUpdate => '去更新';

  @override
  String get mvExit => '退出应用';

  @override
  String get mvChecking => '正在检查…';

  @override
  String get featureCat => '功能';

  @override
  String get featureCatDesc => '自选模块与精简模式';

  @override
  String get featureLite => '精简模式';

  @override
  String get featureLiteDesc => '只留 APRS 收发，界面换成极简布局。';

  @override
  String get featureModules => '模块';

  @override
  String get featureLiteBlocks => '精简模式下模块都关着，关掉精简模式再选。';

  @override
  String get featureWeather => '天气';

  @override
  String get featureTranslate => '翻译';

  @override
  String get manualTitle => '使用手册';

  @override
  String get ssidCustom => '自定义后缀';

  @override
  String get ssidCustomHint => '1–2 位数字或字母';

  @override
  String get ssidInvalid => '后缀只能是 1–2 位数字或字母';

  @override
  String get ssidUse => '用这个';

  @override
  String get icomTxTailLabel => '发射后置延迟 (Post TX Delay, ms)';

  @override
  String get cracCertTitle => '操作证书查询';

  @override
  String get cracCertName => '姓名';

  @override
  String get cracCertNumber => '证书编号';

  @override
  String get cracCertId => '身份证件 ID';

  @override
  String get cracCertPrivacy => '姓名和证书编号只用于这次查询验证。服务器不收集，软件也不收集，结果只留在本机。';

  @override
  String get cracCertQuery => '查询';

  @override
  String get cracCertQuerying => '查询中…';

  @override
  String get cracCertResult => '查询结果';

  @override
  String get cracCertNeedName => '先填姓名';

  @override
  String get cracCertNeedKey => '证书编号要填';

  @override
  String get cracCertNotFound => '没有查到记录';

  @override
  String get cracCertFailed => '查询失败：';

  @override
  String cracCertSaved(String call) {
    return '已记到呼号 $call';
  }

  @override
  String cracCertOtherCall(String call) {
    return '这条登记的是 $call，没记到当前呼号';
  }

  @override
  String get cracCertType => '证书类别';

  @override
  String get cracCertCall => '呼号';

  @override
  String get cracCertPassDate => '通过日期';

  @override
  String get cracCertIssueDate => '核发日期';

  @override
  String get cracCertRegion => '地点';

  @override
  String get cracCertValid => '有效期至';

  @override
  String cracCertBadge(String type) {
    return '$type 类操作证';
  }

  @override
  String get cracCertInfo => '认证信息';

  @override
  String get cracCertChecked => '查询时间';

  @override
  String get cracCertClear => '清除认证信息';

  @override
  String get cracCertClearAsk => '清除后这一页不再显示认证信息，可以重新查。';

  @override
  String get cracCertClearDone => '已清除认证信息';

  @override
  String get devLockTitle => '开发人员口令';

  @override
  String get devLockTip => '已锁定，长按输口令';

  @override
  String get devLockWrong => '口令不对';

  @override
  String get cracCertVerified => '已认证';

  @override
  String get gpsSampleTitle => 'GPS 采样间隔';

  @override
  String gpsSampleSec(String s) {
    return '$s 秒';
  }

  @override
  String get historyRecord => '记录历史轨迹';

  @override
  String get historyEmptyOff => '记录没开。打开上面的开关才会记。';

  @override
  String get cracCertClosed => '暂不开放';

  @override
  String get cracCertWhyRequired => 'APRS-IS 协议 软件开发者有责任与义务验证软件使用者为业余无线电爱好者';

  @override
  String get cracCertEntry => '操作证验证';

  @override
  String get cracCertVoluntary => '验证自愿，不验证也能照常用。';

  @override
  String get cracCertLocal => '查询由程序直接完成，没有人工审核。结果只回本机，只保留是否通过和证书类别。';

  @override
  String get oobeCallInvalid => '呼号格式不对。常见的写法是 BG7LZQ 或 JA1AA。';

  @override
  String get oobeSsidInvalid => '后缀只能是一位或两位数字、字母。';

  @override
  String get oobeFinishLocal => '完成';

  @override
  String get oobeDoneTitle => '配置完成';

  @override
  String get oobeDoneLocalNote => '地址留空，现在是纯本地模式。要联网去设置里的服务器。';

  @override
  String oobeDoneConnectNote(String link) {
    return '点完成后会连接 $link。';
  }

  @override
  String get oobeDoneSymbolLabel => '符号';

  @override
  String get oobeDoneUnset => '未填';

  @override
  String get oobeDoneMap => '看台站';

  @override
  String get oobeDoneMapDesc => '地图和台站两个页签里是附近的台站。';

  @override
  String get oobeDoneBeacon => '发位置';

  @override
  String get oobeDoneBeaconDesc => '连上之后，地图页底部有开始上报的按钮。';

  @override
  String get oobeDoneManualDesc => '设置里有使用手册。设备怎么接、发不出去怎么查都写在里面。';

  @override
  String get oobeRestore => '从备份恢复';

  @override
  String get trayCloseToTray => '关闭窗口时最小化到托盘';

  @override
  String get trayMenuShow => '显示主窗口';

  @override
  String get trayMenuHide => '隐藏到托盘';

  @override
  String get trayMenuQuit => '退出 APRSLocus';

  @override
  String get beaconFuzz => '定位模糊';

  @override
  String get beaconFuzzOff => '关';

  @override
  String get beaconFuzz200m => '约 200 米';

  @override
  String get beaconFuzz2km => '约 2 公里';

  @override
  String get beaconFuzz20km => '约 20 公里';

  @override
  String get subsTitle => '订阅';

  @override
  String get subsLead => '盯住一个台站、一个中继，或者报文里的一个词。命中记在下面。';

  @override
  String get subsAdd => '加一条订阅';

  @override
  String get subsKindStation => '台站';

  @override
  String get subsKindDigi => '中继';

  @override
  String get subsKindKeyword => '关键词';

  @override
  String get subsFieldStation => '呼号，可省略 SSID';

  @override
  String get subsFieldDigi => '中继或网关呼号';

  @override
  String get subsFieldKeyword => '报文里出现的词';

  @override
  String get subsEmpty => '还没有订阅';

  @override
  String get subsEmptyNote => '加一条之后，命中的报文会出现在这里。';

  @override
  String get subsHitsTitle => '命中记录';

  @override
  String get subsNoHits => '还没有命中。';

  @override
  String subsHitsCount(String n) {
    return '$n 条';
  }

  @override
  String get subsClear => '清空';

  @override
  String subsAdded(String v) {
    return '已订阅 $v';
  }

  @override
  String subsExists(String v) {
    return '$v 已经订阅过了';
  }

  @override
  String get subsRemoved => '已取消订阅';

  @override
  String get subsMenuOn => '订阅这个台站';

  @override
  String get subsMenuOff => '取消订阅';

  @override
  String get subsCopied => '已复制报文';

  @override
  String get msgSendId => '发送 ID';

  @override
  String msgOtherSsid(String to) {
    return '该消息由其他 SSID 接收，可以选用 $to 或本机 ID 发送。';
  }

  @override
  String get beaconIncludeLoad => '电脑 CPU 与内存占用';

  @override
  String get myOtherSsidLabel => '我的其他 SSID';

  @override
  String get ssidCmdActivate => '激活';

  @override
  String get ssidCmdBeacon => '发信标';

  @override
  String get ssidCmdStop => '停止上报';

  @override
  String ssidCmdSent(String call, String cmd) {
    return '已发给 $call：$cmd';
  }

  @override
  String get ssidCmdNoLink => '链路没连上，指令发不出去';

  @override
  String get msgRecvTitle => '消息接收';

  @override
  String get msgRecvSsid => '其他 SSID 的消息也收';

  @override
  String get subsRoleTitle => '看它做什么';

  @override
  String get subsRoleSource => '自己发出的';

  @override
  String get subsRolePath => '经它中继的';

  @override
  String get subsPacketTitle => '报文';

  @override
  String get subsPacketAll => '全部';

  @override
  String get subsPacketBeacon => '信标';

  @override
  String get subsPacketMessage => '消息';

  @override
  String get subsHitSource => '发出';

  @override
  String get subsHitPath => '中继';

  @override
  String get myOtherSsidNone => '还没收到同一呼号的其他 SSID';

  @override
  String get subsEdit => '修改订阅';

  @override
  String get subsNotify => '系统通知';

  @override
  String subsNotifyTitle(String value) {
    return '订阅命中 · $value';
  }

  @override
  String subsNotifyMore(String n) {
    return '另有 $n 条';
  }

  @override
  String get coordFormat => '经纬度格式';

  @override
  String get coordFormatDec => '十进制度';

  @override
  String get coordFormatDm => '度分';

  @override
  String get coordFormatDms => '度分秒';

  @override
  String get mapCenterCoord => '中心经纬度';

  @override
  String get oobeServerSkip => '跳过，稍后在设置里填';

  @override
  String get advChannels => '高级连接通道设置';

  @override
  String get codeContributionEncoding => '中文编码兼容';

  @override
  String get oobeFeatureTitle => '要哪些功能';

  @override
  String get oobeFeatureDesc => '关掉的模块不会出现在设置里。以后想改，设置 → 功能。';

  @override
  String get historyOverlay => '历史叠层';

  @override
  String get historyOverlayShare => '分享图片';

  @override
  String get historyOverlayExport => '导出图片';

  @override
  String get historyOverlayExportFailed => '导出图片失败';

  @override
  String get historyOverlayEmpty => '还没有可叠加的轨迹。';

  @override
  String get historyOverlayAll => '全部显示';

  @override
  String historyOverlaySummary(String days, String total, String km) {
    return '$days/$total 天 · $km';
  }

  @override
  String get powerSave => '省电模式';

  @override
  String get powerSaveTip => 'GPS 每 30 秒取一次位置，地图上的台站动画停下。';

  @override
  String lowBatteryWarn(String level) {
    return '电量只剩 $level%，开省电模式？';
  }

  @override
  String get syncTitle => '云同步';

  @override
  String get syncLead => '消息与历史轨迹存到服务器上，换设备再拉回来。';

  @override
  String get syncAccount => '账号';

  @override
  String get syncPassword => '口令';

  @override
  String get syncLogin => '登录';

  @override
  String get syncLogout => '退出登录';

  @override
  String syncLoggedIn(String call) {
    return '已登录 $call';
  }

  @override
  String get syncNeedLogin => '先登录';

  @override
  String get syncMode => '同步方式';

  @override
  String get syncModeOff => '关闭';

  @override
  String get syncModeManual => '手动';

  @override
  String get syncModeAuto => '自动';

  @override
  String get syncModeAutoHint => '自动那档启动时拉一次，之后按上面的间隔跑。';

  @override
  String get syncMessages => '消息';

  @override
  String get syncTracks => '历史轨迹';

  @override
  String get syncNow => '立即同步';

  @override
  String get syncRunDone => '同步完成';

  @override
  String get syncClear => '清空云端数据';

  @override
  String get syncClearHint => '服务器上这个呼号的消息、轨迹与备份全部删掉，本机不动。';

  @override
  String get syncClearAsk => '确认清空云端数据？';

  @override
  String get syncClearDone => '云端数据已清空';

  @override
  String get syncPlainHint => '连接是明文 HTTP，口令与内容不加密。';

  @override
  String get syncLastAt => '上次同步';

  @override
  String get syncNever => '还没同步过';

  @override
  String get syncFailed => '同步失败';

  @override
  String syncTrackSummary(String days, String points) {
    return '$days 天 · $points 个点';
  }

  @override
  String syncMsgSummary(String n) {
    return '$n 条';
  }

  @override
  String get syncBackupElsewhere => '云端备份在「备份与恢复」页里上传与取回。';

  @override
  String get syncNoWeb => '网页版不能用';

  @override
  String get syncBusy => '正在同步';

  @override
  String get backupCloud => '云端备份';

  @override
  String get backupCloudUpload => '存到云端';

  @override
  String get backupCloudRestore => '从云端取回';

  @override
  String get backupCloudHint => '云端备份不带历史轨迹，轨迹在「云同步」里单独存。';

  @override
  String get backupCloudDone => '已存到云端';

  @override
  String get backupCloudEmpty => '云端还没有备份';

  @override
  String get backupCloudFailed => '云端操作失败';

  @override
  String get syncServer => '服务器';

  @override
  String get syncServerNow => '当前地址';

  @override
  String get syncServerHint => '换地址要重新登录，旧地址上的数据不搬。';

  @override
  String get syncCloudData => '云端数据';

  @override
  String get syncAccountHint => '账号就是服务器接入名单里那条，与「APRSNETCN」链路页填的是同一个。';

  @override
  String get syncContent => '同步内容';

  @override
  String get syncContentHint => '两个都关掉就只登录，不传也不收。';

  @override
  String get syncAutoEvery => '自动同步间隔';

  @override
  String syncEveryMin(String n) {
    return '$n 分钟';
  }

  @override
  String get syncDevicesTitle => '登录的设备';

  @override
  String get syncDeviceThis => '本机';

  @override
  String get syncDeviceRemove => '移除';

  @override
  String get syncDeviceRemoved => '这台设备已移除，它下次同步要重新登录。';

  @override
  String get syncBackups => '云端备份';

  @override
  String syncBackupsCount(String n) {
    return '共 $n 份';
  }

  @override
  String get syncDeviceHint => '列表里是登录过这台服务器的设备。移除一台，它下次同步要重新登录。';

  @override
  String get syncNoServer => '先在上面填 APRSNETCN 服务器地址。';

  @override
  String get acnHttpPort => 'HTTP 端口';

  @override
  String updatePkgWelcomeTitle(String v) {
    return '欢迎更新到 $v';
  }

  @override
  String get updatePkgWelcomeBody =>
      '新版本已经装好了。这次下载的安装包还在「下载」文件夹里，留着可以装到别的设备，删掉能腾出空间。';

  @override
  String get updatePkgInDownloads => '在「下载」文件夹';

  @override
  String get updatePkgRemember => '以后也这样处理，不再询问';

  @override
  String get updatePkgDelete => '删除安装包';

  @override
  String get updatePkgKeep => '保留安装包';

  @override
  String get updatePkgKept => '安装包留在「下载」文件夹';

  @override
  String get updatePkgSigOk => '签名已校验';

  @override
  String get updatePkgSigBad => '安装包签名与本机不一致，已经删掉。请从官方渠道重新下载。';

  @override
  String get updatePkgSigUnknown => '读不出安装包的签名，已经删掉。请重新下载。';

  @override
  String get updatePkgNoFile => '「下载」里找不到这个安装包，请重新下载。';

  @override
  String get updatePkgAction => '安装包处理';

  @override
  String get updatePkgAfterUpdate => '装上新版后';

  @override
  String get updatePkgActionAsk => '每次询问';

  @override
  String get updatePkgActionDelete => '自动删除';

  @override
  String get updatePkgActionKeep => '一直保留';

  @override
  String get updatePkgSigChecking => '正在校验签名';

  @override
  String get updatePkgSigMismatch => '签名与本机不一致';

  @override
  String get updateSigMismatchTitle => '签名不一致，不能直接覆盖安装';

  @override
  String get updateSigMismatchHelp =>
      '安装包与手机上 APRSlocus 的签名不同，系统会拒绝安装。2.2.0 起换过签名：旧版本请先在「备份」导出数据，卸载旧版后再装新包。';

  @override
  String get updateSigGoBackup => '先去备份';

  @override
  String get updatePkgSigUnchecked => '读不出签名';

  @override
  String connectingChannel(String name) {
    return '正在连 $name';
  }

  @override
  String get updatePkgWhatsNew => '这一版改了什么';

  @override
  String get updatePkgWelcomeHello => '新版本已经装好了。';

  @override
  String get updatePkgDeleteTitle => '安装包还要不要留';

  @override
  String get powerSaveOn => '省电模式已开启';

  @override
  String get powerSaveTurnOff => '关掉省电模式';

  @override
  String get powerSaveNotice => '在界面上提示';

  @override
  String get msgResend => '消息重发';

  @override
  String get msgResendTip => '对方没回执时按下面的间隔重发。';

  @override
  String get msgResendGap => '重发间隔';

  @override
  String get msgResendTimes => '重发次数';

  @override
  String msgResendSeconds(String n) {
    return '每 $n 秒';
  }

  @override
  String msgResendCount(String n) {
    return '$n 次';
  }

  @override
  String msgResendPlan(String gap, String max) {
    return '每 $gap 秒重发 · 最多 $max 次';
  }

  @override
  String msgResendWaiting(String s, String done, String max) {
    return '$s 秒后重发 · 已重发 $done/$max 次';
  }

  @override
  String msgResendFailed(String max) {
    return '已重发 $max 次，未收到回执';
  }

  @override
  String msgResendOk(String times) {
    return '重发 $times 次后收到回执';
  }

  @override
  String get lowBatteryAsk => '电量低时提示开启';

  @override
  String get msgResendTapRetry => '点一下再发';

  @override
  String get msgResendNoLink => '现在没有可用的链路，发不出去。';

  @override
  String get msgResendStopped => '已取消重发';

  @override
  String get rigLinkTitle => 'Hamlib（电脑专用）';

  @override
  String get rigLinkLead =>
      '通过 rigctld 控制频率、模式与 PTT。本机 rigctld 支持 Windows / Linux / macOS；手机可连局域网里的电脑或树莓派。';

  @override
  String get rigConnection => '连接';

  @override
  String get rigAddr => '地址';

  @override
  String get rigAddrHint => '跑 rigctld 的那台机器';

  @override
  String get rigStatus => '状态';

  @override
  String get rigFreqMhz => '频率 (MHz)';

  @override
  String get rigMode => '模式';

  @override
  String get rigControl => '控制';

  @override
  String get rigApply => '设置到电台';

  @override
  String get rigPttTest => '发射 3 秒';

  @override
  String get rigConnectNow => '连接';

  @override
  String get rigTxLink => '发报';

  @override
  String get rigKeyTxTitle => '发报时按下 PTT';

  @override
  String get rigTxMode => '发射模式';

  @override
  String get rigTxModeKeep => '不改变';

  @override
  String get rigTxFreq => '发报频率';

  @override
  String get rigDaemonCard => '本机 rigctld（电脑专用）';

  @override
  String get rigDesktopOnlyHint =>
      '手机不能跑本机 rigctld。请填同一局域网内电脑 / 树莓派的地址；高级用户可在 Termux 自跑后填 127.0.0.1。';

  @override
  String get rigDaemonSwitch => '由 APRSLocus 启动';

  @override
  String get rigDaemonReuse => '复用已运行的 rigctld';

  @override
  String get rigDaemonReuseHint =>
      '端口上已有 rigctld 时直接连它，不再起第二个去抢同一个串口；其他程序也应连这个 TCP 端口。';

  @override
  String get rigDaemonReused => '运行中（复用已有）';

  @override
  String get rigDaemonEnableHint => '打开后才需要型号、串口与波特率；手机/平板不可用。';

  @override
  String get rigDaemonModel => '型号编号';

  @override
  String get rigDaemonDevice => '串口';

  @override
  String get rigDaemonBaud => '波特率';

  @override
  String get rigDaemonPickModel => '从列表选择型号';

  @override
  String get rigDaemonNoModels => '没读到型号列表：确认本机 rigctld 可用，或直接手填编号。';

  @override
  String get rigScanPorts => '扫描串口';

  @override
  String get rigNoPorts => '没找到串口，可以手动输入。';

  @override
  String get rigDaemonPtt => 'PTT 方式';

  @override
  String get rigAdvanced => '高级设置（波特率 / PTT / 端口）';

  @override
  String get rigDaemonLog => 'rigctld 日志';

  @override
  String get rigDaemonLogEmpty => '暂无输出';

  @override
  String get rigDaemonState => '运行状态';

  @override
  String get rigDaemonRunning => '运行中';

  @override
  String get rigDaemonStopped => '未运行';

  @override
  String get rigDaemonStarting => '正在启动…';

  @override
  String get rigDaemonExe => '程序';

  @override
  String get rigDaemonRestart => '重启 rigctld';

  @override
  String get rigDaemonNoBinary => '没找到 rigctld。装一份 Hamlib，或者改用上面的地址。';

  @override
  String get rigDaemonNoModel => '先填型号编号。';

  @override
  String get rigDaemonInUse => 'TCP 端口被占用，但连接测试失败。确认占用该端口的是 rigctld，或换一个端口。';

  @override
  String get rigDaemonExited => 'rigctld 起来了又退出，型号或串口不对。';

  @override
  String get rigDaemonPortBusy =>
      '串口被其他程序占用（Windows 的 COM 口独占）。请关闭 WSJTX / flrig / HRD 等程序，或让它们连本机 rigctld。';

  @override
  String get rigDaemonTimeout => 'rigctld 在跑，但端口一直连不上。';

  @override
  String get rigDaemonFailed => 'rigctld 起不来。';

  @override
  String get rigDaemonUnsupported => '这个平台不能自己起 rigctld。';

  @override
  String get rigDaemonPort => '端口';

  @override
  String get ossHamlib => 'Hamlib · 电台控制';

  @override
  String get ossAllLicenses => '开源组件与许可';

  @override
  String get ossView => '查看';

  @override
  String get ossBundledNote =>
      'Windows 安装包内附 Hamlib 的 rigctld，按 GPL-2.0-or-later 分发。';

  @override
  String get onAirTitle => 'On-Air Friends';

  @override
  String get onAirOff => '未开启';

  @override
  String get onAirNoFreq => '未设置频率';

  @override
  String get onAirNeedServer => '需连接 APRS 服务器';

  @override
  String onAirFriendCount(String n) {
    return '$n 个友台';
  }

  @override
  String get onAirLead => '守听频率写进信标备注，开着 On-Air Friends 的人就能看到。';

  @override
  String get onAirEnable => '开启 On-Air Friends';

  @override
  String get onAirFreq => '守听频率';

  @override
  String get onAirMode => '模式';

  @override
  String get onAirExtra => '附加参数';

  @override
  String get onAirExtraHint => '天线、功率，可以留空';

  @override
  String get onAirLegacyCompat => '兼容旧版备注';

  @override
  String get onAirLegacyCompatHint => '同时写旧版 OAF: 段，方便 2.1.5 及更早的客户端读取；备注会变长。';

  @override
  String get onAirSave => '保存';

  @override
  String get onAirSaved => '已保存';

  @override
  String get onAirFreqBad => '频率填 145.500 这样';

  @override
  String get onAirFriends => '在线友台';

  @override
  String get onAirEmpty => '30 分钟内没有收到开着的友台。';

  @override
  String get onAirFilterFreq => '按频率筛选';

  @override
  String get onAirFilterAll => '全部';

  @override
  String get onAirQso => '约通联';

  @override
  String get onAirQsoHint => '写一句约通联的话';

  @override
  String get onAirQsoSend => '发送';

  @override
  String get onAirQsoSent => '已发送';

  @override
  String get onAirQsoNoLink => '消息链路没连上，先在「服务器」里连一条。';

  @override
  String get onAirTtlNote => '30 分钟内还在信标里才算在线。';

  @override
  String get satQso => '卫星 QSO';

  @override
  String get satLead => '同步星历后选一颗星，下一次过境会跟着信标发出去。';

  @override
  String get satSync => '同步星历';

  @override
  String get satSyncOk => '星历已更新';

  @override
  String get satSyncFail => '星历没取到，稍后再试';

  @override
  String get satSatellite => '卫星';

  @override
  String get satNextPass => '下次过境';

  @override
  String satPass(String pass, String el) {
    return '$pass · 最高 $el°';
  }

  @override
  String get satNoPass => '24 小时内没有过境';

  @override
  String get satNeedSync => '先同步星历';

  @override
  String get satEstimate => '过境时间按星历估算，实际可能差几分钟。';

  @override
  String satFriend(String name, String pass) {
    return '$name $pass';
  }

  @override
  String onAirSameFreq(String n) {
    return '$n 人同频';
  }

  @override
  String get mapOnlyOnAir => '只看 On-Air 友台';

  @override
  String get satAddTle => '添加卫星';

  @override
  String get satTlePaste => '粘贴三行：名称、两行数据';

  @override
  String get satTleBad => 'TLE 格式不对';

  @override
  String get satDelete => '删除';

  @override
  String get satCustom => '自定义';

  @override
  String get featureModeTitle => '模式与功能';

  @override
  String get featureModeDesc => '标准、轻便、精简、APRS 卫星模式与模块开关';

  @override
  String get featureModes => '模式';

  @override
  String get satMode => 'APRS 卫星模式';

  @override
  String get satModeDesc => '过境、多普勒与卫星频率；射频路径改用卫星路径（默认 ARISS）。';

  @override
  String get satModeOpen => '打开卫星面板';

  @override
  String get satElevation => '仰角';

  @override
  String get satRange => '距离';

  @override
  String get satRangeRate => '距离变化率';

  @override
  String get satUplink => '上行频率';

  @override
  String get satDownlink => '下行频率';

  @override
  String get satDoppler => '多普勒修正';

  @override
  String get satPath => '卫星路径';

  @override
  String get satPathHint => '卫星模式下，TNC / 音频的射频路径改用此值（ISS APRS 用 ARISS）。';

  @override
  String get satCopyDown => '复制下行频率';

  @override
  String get satUseAsOnAir => '设为我的守听频率';

  @override
  String get satAos => '升起';

  @override
  String get satLos => '落下';

  @override
  String get satNoPosition => '先等定位，才能算仰角/方位。';

  @override
  String get satDopplerHint => '上行按到达卫星时落在标称频率补偿；下行按实际接收频率补偿。';

  @override
  String get satCopied => '已复制';

  @override
  String get satPoint => '指向卫星';

  @override
  String get satPointHint => '按箭头转动手机；仰角是手机要抬起的高度。';

  @override
  String get satPointNoCompass => '本机没有指南针，无法显示相对方向。';

  @override
  String get satPointBelow => '卫星在地平线下，等下一次过境。';

  @override
  String get satPointTurnRight => '向右转';

  @override
  String get satPointTurnLeft => '向左转';

  @override
  String get satPointAligned => '方向已对准';

  @override
  String get satPointElev => '抬头';

  @override
  String get satPointTarget => '目标方位';

  @override
  String get satMini => '小窗';

  @override
  String get satMiniOn => '小窗已开启：切到其他应用也能一键发信标';

  @override
  String get satMiniOff => '小窗已关闭';

  @override
  String get satMiniPermission => '开启小窗需要「显示在其他应用上层」权限';

  @override
  String get satMiniUnsupported => '小窗仅支持 Android';

  @override
  String get satMiniTip => '开启后小窗浮在其他应用上，显示过境倒计时、方位/仰角和多普勒频率，并可直接发信标。';

  @override
  String get satSent => '已发送';

  @override
  String get satCatalog => '卫星目录';

  @override
  String get satPasses => '过境列表';

  @override
  String get satFavorites => '收藏';

  @override
  String get satFavHint => '过境列表只扫描收藏的卫星；点 ☆ 收藏，列表会跟着变。';

  @override
  String get satNoFavorites => '还没有收藏卫星：先收藏几颗，过境列表才有内容。';

  @override
  String get satFavAprs => '收藏 APRS 卫星';

  @override
  String get sat24h => '24 小时';

  @override
  String get sat48h => '48 小时';

  @override
  String get sat72h => '72 小时';

  @override
  String get satAutoDoppler => '自动多普勒';

  @override
  String get satAutoDopplerHint => '过境中每 2 秒把多普勒修正后的下行频率写进已连接的电台（需 rigctld）。';

  @override
  String get satTransponders => '转发器';

  @override
  String get satNoTransponders => '这颗星没有内置转发器；可以手动填写上/下行频率。';

  @override
  String get satApply => '应用';

  @override
  String get satRigOff => '电台未连接：先在「电台控制」里连上 rigctld';

  @override
  String get satHeading => '航向';

  @override
  String get satPhonePitch => '手机仰角';

  @override
  String get satTone => '亚音';

  @override
  String get satTune => '调到电台';

  @override
  String get satLinkNeeded => '卫星需要 TNC / 音频射频链路；当前是网络链路。';

  @override
  String get satAosNow => '卫星已升起！';

  @override
  String get satInPass => '过境中';

  @override
  String get satWaitAos => '等待过境';

  @override
  String get satPassOver => '过境已结束';

  @override
  String get onAirModeCustom => '自定义';

  @override
  String get onAirModeCustomHint => '模式，例如 FM';

  @override
  String get onAirModeBad => '模式只填字母数字和 + / .';

  @override
  String get qsyRequest => '改频请求';

  @override
  String get qsySetMine => '设为我的守听频率';

  @override
  String get qsySetDone => '已设为守听频率';

  @override
  String get qsyAuto => '对方请求自动改频（可以拒绝）';

  @override
  String get qsyNow => '对方请求立即改频';

  @override
  String get qsyManual => '对方请求手动改频';

  @override
  String get oobeAdImport => '从 APRSdroid 导入';

  @override
  String get oobeAdImportHint =>
      '已装过 APRSdroid？选择它导出的 .aprs 文件，呼号、后缀、passcode 与服务器一次带过来。';

  @override
  String get oobeAdImportOk => '已从 APRSdroid 导入配置';

  @override
  String get oobeAdImportBad => '这不是 APRSdroid 导出的配置文件（请选择 .aprs 文件）';

  @override
  String get oobeAdImportRead => '读取文件失败，请重新选择';

  @override
  String get oobePasscodeAuto => '按呼号自动计算 passcode';

  @override
  String get oobePasscodeAutoHint =>
      'APRS-IS passcode 由呼号按公开规则算出，不需要申请。只想接收可留空（-1）。';

  @override
  String get oobePasscodeAutoDone => '已按呼号自动填写 passcode';

  @override
  String get oobeChinaTitle => '中国大陆操作员（可选）';

  @override
  String get oobeChinaDesc =>
      '已考取操作证可在这里验证；成功后会记录到「电台」页并自动填好 passcode。没有证书可跳过（留空 = 只接收）。';

  @override
  String get oobeChinaVerify => '验证操作证';

  @override
  String get oobeChinaConsent => '同意将姓名与证书编号用于本次查询';

  @override
  String get oobeChinaDone => '验证成功，已自动生成并填好 passcode';

  @override
  String get oobeChinaOtherCall => '证书登记的呼号与输入不同，已按证书呼号填入';

  @override
  String get oobeChinaNeedCall => '请先在上方填写呼号';

  @override
  String get settingsSearch => '搜索设置';

  @override
  String get settingsSearchEmpty => '没有找到匹配的设置';

  @override
  String get settingsResults => '搜索结果';

  @override
  String get settingsSectionDaily => '电台与连接';

  @override
  String get settingsSectionDisplay => '显示与数据';

  @override
  String get settingsSectionFeatures => '功能与扩展';

  @override
  String get settingsSectionSystem => '系统与更新';

  @override
  String get settingsSectionSupport => '备份与支持';

  @override
  String get themeDesc => '配色 · 图标 · 字体';

  @override
  String get oobeChinaPrompt =>
      '检测到 B 呼号：验证操作证后，软件会自动生成并填好 APRS-IS passcode，不用自己找。';

  @override
  String get oobeChinaVerifyFree => '验证操作证（自动生成 passcode）';

  @override
  String get oobeChinaSkipHint => '不验证也能继续；passcode 留空 = 只接收。';

  @override
  String get oobeChinaNoService =>
      '当前构建未配置操作证查询服务，暂时无法在线验证；passcode 可留空（只接收），或稍后在「电台」页重试。';

  @override
  String get settingsLayoutTitle => '布局';

  @override
  String get settingsLayoutList => '列表';

  @override
  String get settingsLayoutClassic => '经典卡片';

  @override
  String get cracPasscodeGenerated => '已按呼号生成 APRS-IS passcode';

  @override
  String get settingsContents => '目录';

  @override
  String get msgTxPath => '消息发送路径';

  @override
  String get msgTxPathTip => '私聊、群发、位置查询和回执都从这条链路发出。位置/状态报文仍按上面的发射设置发送。';

  @override
  String get beaconRateSection => '上报频率';

  @override
  String get beaconContentSection => '上报内容';

  @override
  String get beaconStatusSection => '运行状态';

  @override
  String get chatNew => '新建';

  @override
  String get chatSearchHint => '搜索会话或呼号';

  @override
  String get chatNoResult => '没有匹配的会话';

  @override
  String get telemetryWaiting => '等待遥测数据';

  @override
  String get telemetryRawOnly => '未收到参数定义，显示原始值';

  @override
  String get telemetryAnalog => '模拟量';

  @override
  String get telemetryBits => '数字量';

  @override
  String get telemetryProject => '项目';

  @override
  String get aprsTelemetry => '遥测';

  @override
  String get startTitle => '开始使用';

  @override
  String get quickTipsTitle => '常用操作';

  @override
  String get tipMapGestures => '地图：点台站看详情；长按台站快速发消息；双指缩放。';

  @override
  String get tipChatGestures => '会话：左滑删除；长按进入管理；右上角＋新建会话 / 广播 / 群聊。';

  @override
  String get tipMessageActions => '消息：长按气泡复制、翻译或重发；发送失败时点一下气泡可再试。';

  @override
  String get tipCopyRaw => '数据包 / 日志：长按任意一条可复制原始报文。';

  @override
  String get tipSettingsSearch => '设置：顶部搜索可直接找项；子页右上角目录可跳到指定区块。';

  @override
  String get tipBeacon => '发位置：先连接链路并取得定位，再点地图 / 消息页的发送按钮。';

  @override
  String get chatEmptyHint => '点右上角＋开始新会话，或从左侧选择已有会话。';

  @override
  String get chatNoConvHint => '点右上角＋新建会话、广播或群聊。';

  @override
  String get codeContributionK10 => 'UV-K10 Pro 蓝牙 APRS';

  @override
  String get codeContributionsSource => '名单来自 GitHub 仓库 · 联网时自动更新';

  @override
  String get quickTexts => '常用文本';

  @override
  String get quickTextsHint => '点一下直接发送，长按填入输入框';

  @override
  String get quickTextsEmpty => '还没有常用文本，点右侧「管理」添加';

  @override
  String get quickTextsManage => '管理常用文本';

  @override
  String get quickTextsAddHint => '输入一条常用文本（最多 67 字符）';

  @override
  String get miniShowItems => '小窗显示内容';

  @override
  String get miniShowItemsHint => '勾选要显示在小窗里的读数；卫星模式下仍会显示过境倒计时与方位/仰角。';

  @override
  String get miniStyle => '小窗样式';

  @override
  String get miniStyleStandard => '标准';

  @override
  String get miniStyleCompact => '紧凑';

  @override
  String get miniStyleLarge => '大号';

  @override
  String get miniBeaconCountdown => '发射倒计时';

  @override
  String get packetLive => '实时刷新中';

  @override
  String get packetPaused => '已暂停实时刷新';

  @override
  String get packetResume => '恢复实时';

  @override
  String get packetCopyFiltered => '复制当前筛选结果';

  @override
  String get mapSourcesTitle => '地图数据来源';

  @override
  String get mapSourcesDesc => '底图与瓦片来自以下服务，矢量地图由客户端实时渲染；感谢它们让 APRS 台站有地图可看。';

  @override
  String get osMapSources => '地图图源';

  @override
  String get osMapSourcesDesc =>
      '高德 · 腾讯 · 百度 · 天地图 · OpenStreetMap · CARTO · Esri · OpenTopoMap';

  @override
  String get tncFramingText => '电台文本输出（直读）';

  @override
  String get tncFramingTextHint =>
      '不是 TNC：直接读电台 PC / GPS 口的两行文本，不组 AX.25。只收不发，报文照常上图、走网关。';

  @override
  String get onAirTtlMinutes => '时间范围（分钟）';

  @override
  String get onAirMaxKm => '距离范围（km，0 = 不限）';

  @override
  String get onAirRangeHint => '只显示范围内的友台；距离按本机定位计算，没有坐标的友台不参与距离过滤。';

  @override
  String get gpsAdaptive => '静止时自动降频';

  @override
  String get gpsAdaptiveHint =>
      '低速或静止时自动把 GPS 采样降到 5–15 秒，移动后恢复上面选的间隔；省电，也降低发热。';

  @override
  String get k10TxSchedule => '计时方式';

  @override
  String get k10TxScheduleFollow => '跟随应用计时';

  @override
  String get k10TxScheduleIndependent => '独立计时';

  @override
  String get k10TxInterval => '独立间隔（秒）';

  @override
  String get k10TxFollowHint => '跟随模式：应用自动上报发信标时，K10 同步在射频上发一帧；应用本身已走射频时不会重复发。';

  @override
  String get k10TxIndependentHint =>
      '独立模式：K10 按自己的间隔发射，不受应用自动上报开关影响；实际间隔还会取电台配置里的最短信标间隔。';

  @override
  String get k10TxFollowNeedsApp => '先在主页开启「自动上报」，跟随计时才有来源。';

  @override
  String get k10TxFollowUseIndependent =>
      '应用的发射来源本身是射频，跟随模式会重复发射；请改用独立计时，或换发射来源。';

  @override
  String get k10TxDuplicateRf => '应用「射频信标」已开启，再开 K10 独立计时会重复占用信道；请先关闭射频信标。';

  @override
  String get k10TxMessage => '短信';

  @override
  String get autoPerf => '自动性能模式';

  @override
  String get autoPerfHint => '检测到持续掉帧时自动关闭磨砂玻璃与脉冲动画，帧率恢复后自动还原；关掉则始终用当前画质。';

  @override
  String get k10GuideTitle => 'K10 Pro 使用向导';

  @override
  String get k10GuideConnect => '连接电台';

  @override
  String get k10GuideConnectHint => '打开机身蓝牙，退出占用电台的原厂 App，再到设备页扫描并连接 K10 Pro。';

  @override
  String get k10GuidePrepare => '准备通过电台发短信';

  @override
  String get k10GuideReadHint =>
      '先开启电台蓝牙，再在 App 中连接电台并点击「读取电台」。使用数据线时，在电台上选择 USB 写频。';

  @override
  String get k10GuideCallCompare => '呼号（App / 电台）';

  @override
  String get k10GuideReceiveHint =>
      '在常用 APRS 信道开启 APRS 接收，打开链路拓扑看收包数。蓝牙用于实时收发，USB 用于设置和读取历史。';

  @override
  String get k10GuideSeparateCalls =>
      '射频发射使用电台的呼号和 SSID，APRS-IS 使用 App 登录呼号。请让对方回复电台的完整呼号。';

  @override
  String get k10GuideBeaconTitle => '发送位置与信标';

  @override
  String get k10GuideBeaconRadio =>
      '机身 GPS 需要先定位。固定信标填写经纬度和海拔，手机位置可通过蓝牙同步。由电台自动发信标时，在机身设置周期。';

  @override
  String get k10GuideBeaconApp =>
      '让 App 控制发射时，把电台定时信标设为 0，再切到 App 计时。先手动发一次并确认接收，再开启自动发射。';

  @override
  String get k10GuideHistoryHint =>
      '选收件箱、发件箱或信标与报告，再点「读取电台」。可通过蓝牙或 USB 读取，已保存的记录可离线查看。';

  @override
  String get k10GuideRelayHint =>
      '同频射频转发选离线数字中继。需要 App 自动回执时，先关闭机身自动回复，再启用离线短信 ACK。';

  @override
  String get k10GuideGateHint =>
      '把收到的射频报文上传到已验证的 APRS-IS 连接时用单向网关。需要向本地电台转发网络短信时选双向网关，并按设备页提示授权。';

  @override
  String get k10GuideEnableHint => '启用后，本次连接的普通短信通过 K10 Pro 发射。位置发送线路由位置设置决定。';

  @override
  String get k10GuideTest => '试发一条短信';

  @override
  String get k10GuideTestHint =>
      '让两台电台使用同一 APRS 频率，对方开启 APRS 接收。在消息页填写对方的完整呼号和后缀，先发一条简短英文，例如 hello。';

  @override
  String get k10GuidePreamble => '请在电台 APRS 设置中检查发包前导，首次测试可用 300 ms。';

  @override
  String get k10GuideNativeReply => '请先关闭电台内置自动回复，再启用 App 自动回执。';

  @override
  String get k10GuideHeader => '请检查电台 APRS 设置里的呼号、目的地址和中继路径。';

  @override
  String get k10GuideUnavailable => '当前条件下无法启用电台发射，请查看设备页状态。';

  @override
  String get k10AdvancedTitle => '高级发射、中继与网关';

  @override
  String get k10SmsEnable => '启用本次电台短信';

  @override
  String get k10SmsRoute => '经 K10 Pro 射频发送';

  @override
  String get k10SmsReady => '电台短信已就绪';

  @override
  String get k10SmsSetupHint => '打开使用向导，检查电台连接和短信发送设置。';

  @override
  String get k10SmsBytesHint => '射频短信字节数有限，请缩短正文或中继路径。';

  @override
  String get k10SmsInvalid => '请检查完整收件呼号和消息格式。';

  @override
  String get k10SmsQueued => '正在排队，等待电台发射';

  @override
  String get k10SmsAck => '收到对方回执';

  @override
  String get k10SmsRouteChanged => '发送线路有变化，请确认后再次发送。';

  @override
  String get k10TopoTitle => 'K10 Pro 链路拓扑';

  @override
  String get k10TopoBle => '蓝牙已连接';

  @override
  String get k10TopoUsb => 'USB 已连接 · 写频和历史';

  @override
  String get k10TopoRf => '附近射频台站';

  @override
  String get k10TopoReceiving => '实时接收可用';

  @override
  String get k10TopoActivity => '收发活动';

  @override
  String get k10TopoRx => '已收到的原生包';

  @override
  String get k10TopoTx => '电台已接受的发射';

  @override
  String get k10TopoQueue => '待发队列';

  @override
  String get k10TopoSubmitting => '正在向电台提交';

  @override
  String get k10TopoLastSms => '最近一条电台短信';

  @override
  String get k10InteropTitle => 'K10 互联';

  @override
  String get k10InteropMode => '谁来发信标';

  @override
  String get k10ModeRadio => '电台自己发（推荐）';

  @override
  String get k10ModeApp => 'App 计时（实验）';

  @override
  String get k10AutoFeed => '自动同步位置到电台';

  @override
  String get k10AutoFeedHint =>
      '电台连上后，每 30 秒把手机定位写进电台（电台屏幕/菜单能看到当前点）；信标仍由电台自己的周期发。';

  @override
  String get k10AppModeHint => 'App 负责计时和组帧，K10 负责发射。请将电台定时信标设为 0。';

  @override
  String get rfRelayTitle => '射频中继与反馈';

  @override
  String get rfRelayHint =>
      'TNC、声卡/WLAN 和 K10 共用中继规则；一次只选一条射频链路。下行复用上方双向网关开关，断开后需重新开启中继。';

  @override
  String get rfK10Arm => '允许本次连接参与公共中继与网关';

  @override
  String get rfK10Hint => 'K10 转发需要 App 模式和已读取的电台配置。将电台定时信标设为 0，再按提示授权。';

  @override
  String get k10RfExtensionsHint =>
      '射频扩展仅在本次连接生效。网关下行需开启全局双向网关，射频使用电台呼号。数字中继使用原始 AX.25 帧。';

  @override
  String get k10RfDigi => '数字中继（RF → RF）';

  @override
  String get k10RfWideLimit => '最大 WIDE 类别 n';

  @override
  String get k10RfWideHint =>
      '默认只处理 WIDE1-1；可选择 WIDE2 至 WIDE7。仅在符合当地 APRS 中继规划时提高上限，避免占用信道。';

  @override
  String get k10RfGate => '网关下行（APRS-IS → RF）';

  @override
  String get k10RfAllowlist => '位置信标呼号白名单（逗号分隔，提交生效）';

  @override
  String get k10RfAutoAck => '射频自动 ACK';

  @override
  String get k10RfBeaconFeedback => '射频信标接收反馈';

  @override
  String get k10RfWaitIngress => '等待射频网关反馈（120 秒）';

  @override
  String get k10RfIngress => '检测到射频网关接收';

  @override
  String get k10RfNoIngress => '未观察到射频网关反馈（不代表发射失败）';

  @override
  String get k10RfWaitAck => '等待消息 ACK（5 分钟）';

  @override
  String get k10RfAck => '收到消息 ACK';

  @override
  String get k10RfRej => '收到消息 REJ';

  @override
  String get k10RfNoAck => '未观察到 ACK（不代表发送失败）';

  @override
  String get k10RfTxAccepted => '链路已接受发射请求（非送达确认）';

  @override
  String get k10RfTxUnconfirmed => '发射未确认，请检查电台与连接';

  @override
  String get rfDigiConfirmTitle => '开启射频中继？';

  @override
  String get rfDigiConfirmBody =>
      '会把收到的其他台站报文原样转发到射频，占用本地信道；请确认符合当地法规与你的执照范围。只在本次连接有效。';

  @override
  String get rfForwardCallsHint => '例如 N0CALL, BG7LZQ-9（留空 = 不转发下行信标）';

  @override
  String get rfBlockMode => '先切到「App 计时」模式';

  @override
  String get rfBlockLink => '先连接电台';

  @override
  String get rfBlockConsent => '缺少「射频发射」授权';

  @override
  String get rfBlockNoSnapshot => '先到「电台 APRS 设置」读取配置';

  @override
  String get rfBlockFirmware => '需要中文 8.01.49 起的 8.01 系列或英文 8.02 系列';

  @override
  String get rfBlockStale => '配置已过期，重新读取';

  @override
  String get rfBlockInterval => '电台定时信标需设为 0';

  @override
  String get rfBlockCall => '请配置有效的电台呼号和 SSID';

  @override
  String get rfBlockUncertain => '电台发射应答超时，重新读取电台 APRS 设置以检查链路。';

  @override
  String get clockMode => '时钟模式';

  @override
  String get clockModeDesc => '横屏信息板：呼号、UTC 时间与传播';

  @override
  String get clockLayout => '布局';

  @override
  String get clockLayoutClassic => '经典双栏';

  @override
  String get clockLayoutMinimal => '极简大字';

  @override
  String get clockLayoutRetro => '复古面板';

  @override
  String get clockStyle => '风格';

  @override
  String get clockStyleDark => '深空黑';

  @override
  String get clockStyleAmber => '琥珀荧光';

  @override
  String get clockShowSeconds => '显示秒';

  @override
  String get clockShowLocal => '显示本地时间';

  @override
  String get clockShowDate => '显示日期';

  @override
  String get clockShowGrid => '显示网格';

  @override
  String get clockShowBands => '显示波段条件';

  @override
  String get clockShowStats => '显示收包统计';

  @override
  String get clockApply => '应用';

  @override
  String get clockLayoutHamclock => 'HamClock 仪表盘';

  @override
  String get clockBoardMode => '仪表盘模式';

  @override
  String get clockBoardStandard => '标准';

  @override
  String get clockBoardContest => '竞赛';

  @override
  String get clockBoardPropagation => '传播';

  @override
  String get viewOnAprsTv => '在 APRS.tv 上查看';

  @override
  String get viewOnOtherMaps => '在其他地图上查看';

  @override
  String get mapGoogle => 'Google 地图';

  @override
  String get mapOsm => 'OpenStreetMap';

  @override
  String get mapAmap => '高德地图';

  @override
  String get mapBaidu => '百度地图';

  @override
  String get featureLight => '轻便模式';

  @override
  String get featureLightDesc => '地图常驻、页签更简；比标准模式少掉可拖拽面板、浮层与悬浮导航。';

  @override
  String get featureLightBlocks => '轻便模式下模块都关着，换回标准或经典模式再选。';

  @override
  String get mapTools => '地图工具';

  @override
  String get trackGroup => '跟踪组';

  @override
  String get onAirShowFriends => '显示 On-Air Friends';

  @override
  String get onAirShowFriendsHint => '关闭后只隐藏地图上的 On-Air Friends 行，守听与发送设置不受影响。';

  @override
  String get aprsStatusInterval => '状态包上传间隔';

  @override
  String get aprsStatusIntervalHint => '0 = 连接后不再重复上传；连接时的注册状态包（版本号与平台）仍会发送。';

  @override
  String get stationSourceFilter => '数据来源';

  @override
  String get stationTimeRange => '时间范围';

  @override
  String get boxProtocolTitle => 'BOX 协议文档';

  @override
  String get boxProtocolHint => '串口 / 蓝牙行协议：命令、配置键、事件与示例';

  @override
  String get boxProtocolOpen => '打开协议文档';

  @override
  String get propagationLayer => '传播预测';

  @override
  String get propagationGrayline => '灰线';

  @override
  String get k10SetupChoose => '想用电台做什么？';

  @override
  String get k10SetupAllFeatures => '全功能 · 短信、中继与信标';

  @override
  String get k10SetupFirstSteps =>
      '先开机身蓝牙并连接 K10 Pro，再让两台电台使用同一 APRS 频率。点「一键配置」，确认预览并等蓝牙回连。到消息页用对方完整呼号试发一条短信，再用链路拓扑查看收包、待发和回执。';

  @override
  String get k10SetupHowItWorks => '每项功能怎么用';

  @override
  String get k10TopoReady => '可用';

  @override
  String get k10SetupAllFeaturesHint =>
      '手机收发电台短信、自动回复回执、数字中继和手动发送位置信标可同时使用。同频中继按现有路径规则转发。定时发信标和双向网关可另外开启。';

  @override
  String get k10SetupReceive => '看附近台站';

  @override
  String get k10SetupMessages => '用手机发电台短信';

  @override
  String get k10SetupRadioBeacon => '让电台自动发位置';

  @override
  String get k10SetupAppBeacon => '让 App 发位置';

  @override
  String get k10SetupDigi => '离线数字中继';

  @override
  String get k10SetupAck => '自动给电台短信回执';

  @override
  String get k10SetupReceiveGate => '单向网关 · 电台到互联网';

  @override
  String get k10SetupTwoWay => '双向网关 · 含本地短信下行';

  @override
  String get k10SetupUsb => 'USB 写频和历史记录';

  @override
  String get k10SetupConfigure => '一键配置';

  @override
  String get k10SetupReview => '确认配置变更';

  @override
  String k10SetupTakeover(String source) {
    return '中继和网关的共用射频来源将从 $source 切换到 K10 Pro。';
  }

  @override
  String get k10SetupRestartHint => '保存后会请求电台重启。请保持电台开机，等蓝牙重新连上并读回校验。';

  @override
  String get k10SetupNoWrite => '这次只应用 App 配置，电台无需写入或重启。';

  @override
  String get k10SetupConnectionHint =>
      '打开电台蓝牙，关闭正在占用连接的原厂 App。点搜索并选中你的电台，名称以电台当前设置为准。';

  @override
  String get k10SetupBluetoothPermission => '请允许 APRSLocus 搜索和连接蓝牙设备。';

  @override
  String get k10SetupNetworkHint =>
      '需要已验证的 APRS-IS 登录。请先在连接设置中填写服务器和登录信息，连接后等待验证。';

  @override
  String get k10SetupWaiting => '电台正在重启，等待蓝牙回连…';

  @override
  String get k10SetupVerifying => '重新读取电台，确认配置…';

  @override
  String get k10SetupReconnectFailed => '设置已写入，等待回连超时。电台回到主屏后请重新连接并读取确认。';

  @override
  String get k10SetupVerifyFailed => '已请求电台重启，但未能确认设置。请确认蓝牙已连接，再点击「读取电台」。';

  @override
  String get k10SetupConsent => '请先完成该模式需要的授权，再重新配置。';

  @override
  String get k10SetupIdentity => '电台呼号和 SSID';

  @override
  String get k10SetupIdentityHint =>
      '留空沿用电台已保存的值。填写时，呼号和 SSID 分开，SSID 为 0 至 15。';

  @override
  String get k10SetupUseStoredFix => '使用电台已保存的固定位置';

  @override
  String get k10SetupApplied => '配置已应用。可在链路拓扑查看连接和收发计数。';

  @override
  String get k10SetupLive => '当前配置的路线';

  @override
  String get k10SetupPreview => '路线预览';

  @override
  String get k10SetupManual => '只在手动点击时发送';

  @override
  String get k10SetupSendBeacon => '发一次位置信标';

  @override
  String get k10SetupAppBeaconHint =>
      '用 App 当前定位经蓝牙让电台发射。可手动发一次，也可以开启 App 定时。配置会关闭电台自己的定时信标。';

  @override
  String get k10SetupDigiHint =>
      '在同一 APRS 频率转发符合中继规则的报文。发送台使用 WIDE1-1 等可中继路径，App 和电台保持蓝牙连接。';

  @override
  String get k10SetupAckHint => '有编号的短信发到电台的完整呼号时，App 让电台回 ACK。配置会关闭电台自带的自动回复。';

  @override
  String get k10SetupReceiveGateHint =>
      '通过已验证的 APRS-IS 连接上传电台收到的合规报文。网关不会从互联网向电台下发。';

  @override
  String get k10SetupTwoWayHint => '上传合规射频报文，只把符合现有网关规则的互联网短信发给近期在本地听到的台站。';

  @override
  String get k10SetupReplacesRoles =>
      '应用后会结束之前由 K10 Pro 承担的 App 短信、信标、中继或网关任务，并恢复它临时接管的 App 路线。';

  @override
  String get k10SetupGateShared => '其他已连接的射频设备也可沿用项目的上行网关规则。';
  @override
  String get gpsDebug => "GPS 调试";

  @override
  String get gpsDebugDesc => "记录原始定位与筛选过程，排查定位漂移、无定位等问题";

  @override
  String get gpsDebugRecord => "记录详细数据";

  @override
  String get gpsDebugHint => "开启后记录每条原始定位、状态变化，以及粗定位、跳变、静止判定结果；最多保留 2000 条，仅本次运行有效，可复制导出。";

  @override
  String get gpsDebugOpen => "打开 GPS 调试记录";

  @override
  String get gpsDebugTitle => "GPS 调试记录";

  @override
  String get gpsDebugLive => "当前定位状态";

  @override
  String get gpsDebugService => "定位服务";

  @override
  String get gpsDebugRunning => "运行中";

  @override
  String get gpsDebugStopped => "未运行";

  @override
  String gpsDebugCounts(String raw, String accepted, String ignored, String track) => "原始 $raw · 采用 $accepted · 忽略 $ignored · 轨迹 $track";

  @override
  String get gpsDebugEmpty => "暂无记录。打开上方开关并等待定位，或切换前后台、检查定位服务后重试。";

  @override
  String get gpsDebugOff => "记录已关闭；打开上方开关后开始记录。";

  @override
  String get gpsDebugCheck => "检查定位服务";

  @override
  String get gpsDebugPrivacy => "仅记录在本机内存，不会上传，也不写入数据库；关闭开关后停止记录，清空记录或退出应用后清除。记录包含经纬度、精度、速度、卫星数等，复制或分享前请确认接收方。";

  @override
  String get beaconIncludePressure => "气压";

  @override
  String get beaconPressureHint => "安卓气压计读数（hPa）。开启后信标备注追加 BARO=1013.2hPa；没有气压计或还没读到就不发。";

  @override
  String get themePresetNewYear => "新年";

  @override
  String get propSectionTitle => "附加图层";

  @override
  String get propVhfLayer => "VHF/UHF 传播";

  @override
  String get propHfLayer => "HF 灰线";

  @override
  String get propModeRx => "接收";

  @override
  String get propModeTx => "发射";

  @override
  String get propLegendRxTitle => "所需远端功率";

  @override
  String get propLegendTxTitle => "接收信号裕量";

  @override
  String get propLegendHfTitle => "HF 传播";

  @override
  String get propConfigTitle => "传播参数";

  @override
  String get propTxPower => "发射功率";

  @override
  String get propRxTiers => "接收功率档位 (W)";

  @override
  String get propTabBasic => "常用";

  @override
  String get propTabAdvanced => "高级";

  @override
  String get propFrequency => "频率 (MHz)";

  @override
  String get propTxHeight => "本台天线高 (m)";

  @override
  String get propRxHeight => "对端天线高 (m)";

  @override
  String get propTxGain => "本台增益 (dBi)";

  @override
  String get propRxGain => "对端增益 (dBi)";

  @override
  String get propCableLoss => "馈线损耗 (dB)";

  @override
  String get propRxSensitivity => "接收灵敏度 (dBm)";

  @override
  String get propNoiseEnv => "环境底噪";

  @override
  String get propNoiseQuietRural => "极静乡村";

  @override
  String get propNoiseRural => "乡村";

  @override
  String get propNoiseSuburban => "郊区";

  @override
  String get propNoiseUrban => "城市";

  @override
  String get propRadius => "预测半径";

  @override
  String get propOpacity => "透明度";

  @override
  String get propPalette => "色带";

  @override
  String get propPaletteStandard => "标准";

  @override
  String get propPaletteColorblind => "色盲友好";

  @override
  String get propResetDefaults => "恢复默认";

  @override
  String get propTropoSub => "次折射";

  @override
  String get propTropoStd => "标准大气";

  @override
  String get propTropoSuper => "超折射";

  @override
  String get propTropoDuct => "大气波导";

  @override
  String get propWeatherStdHint => "无气象，按标准大气";

  @override
  String get propErrDemOffline => "离线无高程瓦片";

  @override
  String get propErrDemLoad => "高程加载失败";

  @override
  String get propRetry => "重试";

  @override
  String get propInspectLoss => "损耗";

  @override
  String get propInspectRx => "电平";

  @override
  String get propInspectReqTx => "需对端";

  @override
  String get propApply => "应用";
  @override
  String get propAntennaLength => '天线长度 (cm)';
  @override
  String get propStationElevation => '所处海拔 (m)';
  @override
  String get propAuto => '自动';
  @override
  String get propElevSourceGps => 'GPS';
  @override
  String get propElevSourceDem => '高程';

  @override
  String get propInvalidRange => "数值超出范围";

  @override
  String get propInvalidTiers => "档位须严格递增";

}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get appName => 'APRSlocus';

  @override
  String get ok => '確定';

  @override
  String get cancel => '取消';

  @override
  String get save => '儲存';

  @override
  String get delete => '刪除';

  @override
  String get confirm => '確認';

  @override
  String get back => '返回';

  @override
  String get next => '下一步';

  @override
  String get finish => '完成並連線';

  @override
  String get previous => '上一步';

  @override
  String get search => '搜尋';

  @override
  String get settings => '設定';

  @override
  String get greetMorning => '早上好，';

  @override
  String get greetNoon => '中午好，';

  @override
  String get greetAfternoon => '下午好，';

  @override
  String get greetEvening => '晚上好，';

  @override
  String get greetNight => '夜深了，';

  @override
  String get about => '關於';

  @override
  String get logout => '登出';

  @override
  String get retry => '重試';

  @override
  String get all => '全部';

  @override
  String get online => '線上';

  @override
  String get offline => '離線';

  @override
  String get moving => '移動';

  @override
  String get emergency => '緊急';

  @override
  String get fixed => '固定';

  @override
  String get infrastructure => '中繼';

  @override
  String get weather => '氣象';

  @override
  String get fmo => 'FMO';

  @override
  String get mobile => '車載';

  @override
  String get favorite => '收藏';

  @override
  String get grid => '網格';

  @override
  String get callsign => '呼號';

  @override
  String get speed => '速度';

  @override
  String get altitude => '高度';

  @override
  String get course => '航向';

  @override
  String get distance => '距離';

  @override
  String get bearing => '方位角';

  @override
  String get lastSeen => '最近活躍';

  @override
  String get latitude => '緯度';

  @override
  String get longitude => '經度';

  @override
  String get station => '臺站';

  @override
  String get stations => '臺站';

  @override
  String get messages => '訊息';

  @override
  String get packets => '資料包';

  @override
  String get map => '地圖';

  @override
  String get home => '首頁';

  @override
  String get connection => '連線';

  @override
  String get connected => '已連線';

  @override
  String get disconnected => '未連線';

  @override
  String get connecting => '連線中';

  @override
  String get reconnect => '重新連線';

  @override
  String get server => '伺服器';

  @override
  String get port => '埠';

  @override
  String get passcode => 'Passcode';

  @override
  String get beacon => '位置信標';

  @override
  String get beaconInterval => '上報間隔(秒)';

  @override
  String get nextBeacon => '下次上報';

  @override
  String get beaconsSent => '信標傳送次數';

  @override
  String get symCatVehicles => '車輛 / 交通';

  @override
  String get symCatBuildings => '建築 / 設施';

  @override
  String get symCatNature => '氣象 / 自然';

  @override
  String get symCatAirWater => '飛行 / 水域';

  @override
  String get symCatComms => '通訊 / 其他';

  @override
  String get homeBadgeLabel => '首頁展示徽章';

  @override
  String get homeBadgePickTitle => '選擇首頁展示徽章';

  @override
  String get homeBadgePickDesc => '在以下已獲得的徽章中選一個，作為首頁常駐展示';

  @override
  String get simLocationHint => '使用模擬位置，無需 GPS';

  @override
  String get speedTierRules => '速度分檔規則';

  @override
  String get restoreDefaults => '恢復預設';

  @override
  String get speedTierDesc => '速度越快上報越頻繁；每檔可自訂間隔與圖示（留空=我的符號）。';

  @override
  String get speedTierShortIntervalWarn => '間隔低於 60 秒會顯著增加伺服器負載，建議 ≥60 秒。';

  @override
  String get addSpeedTier => '新增速度檔';

  @override
  String get maxSpeedTiers => '最多 5 個速度檔';

  @override
  String get iconDefaultMySymbol => '圖示 · 預設(我的符號)';

  @override
  String iconNamed(String name) {
    return '圖示 · $name';
  }

  @override
  String everyNSeconds(String sec) {
    return '每 $sec 秒';
  }

  @override
  String get tierIdleTitle => '編輯 · 靜止/低速檔';

  @override
  String get tierSpeedTitle => '編輯 · 速度檔';

  @override
  String get minSpeedKmh => '最低速度 (km/h)';

  @override
  String get intervalSeconds => '上報間隔 (秒)';

  @override
  String get idleTierDesc => '低於第一移動檔的速度都按此檔上報';

  @override
  String get intervalLabel => '間隔';

  @override
  String get unitSeconds => '秒';

  @override
  String get pickBeaconIconDesc => '選擇信標圖示 ·「預設」= 沿用我的符號';

  @override
  String get defaultLabel => '預設';

  @override
  String get deleteThisTier => '刪除此檔';

  @override
  String get idleTierNotDeletable => '靜止檔不可刪除';

  @override
  String get errMinSpeedInt => '最低速度需為 ≥1 的整數';

  @override
  String get errIntervalInt => '上報間隔需為 ≥5 秒的整數';

  @override
  String get errTierDuplicate => '該速度檔已存在，速度值需互不相同';

  @override
  String get wsUrlOptional => 'WebSocket URL(可選)';

  @override
  String get countryUnrestricted => '未選擇國家/地區 · 不做限制（接收全部台站）';

  @override
  String get weatherWidget => '天氣元件';

  @override
  String get groupChatLabel => '群組聊天';

  @override
  String nItems(String n) {
    return '$n 個';
  }

  @override
  String nMessages(String n) {
    return '$n 條';
  }

  @override
  String confirmDeleteMessages(String n) {
    return '確定要刪除全部 $n 條聊天記錄嗎？此操作不可恢復。';
  }

  @override
  String get weatherSimFollowLive => '跟隨即時';

  @override
  String get wxClear => '晴';

  @override
  String get wxCloudy => '多雲';

  @override
  String get wxOvercast => '陰';

  @override
  String get wxLightRain => '小雨';

  @override
  String get wxModerateRain => '中雨';

  @override
  String get wxHeavyRain => '大雨';

  @override
  String get wxStormRain => '暴雨';

  @override
  String get wxThunder => '雷陣雨';

  @override
  String get wxSnow => '雪';

  @override
  String get wxFog => '霧';

  @override
  String get weatherSimTitle => '天氣模擬（預覽背景/特效/建議）';

  @override
  String get weatherSimDesc => '選擇後點頂欄天氣膠囊預覽；「跟隨即時」恢復真實天氣';

  @override
  String get restartWizardConfirm =>
      '將重新進入首次啟動精靈，可重新設定呼號、接收地區等。\\n目前設定不會遺失，完成精靈後繼續使用。';

  @override
  String get restartWizardButton => '重新執行';

  @override
  String get pasteAprsPacketHint =>
      '貼上原始 APRS 封包，如：\\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>測試台';

  @override
  String beaconsSentCount(String n) {
    return '$n 次';
  }

  @override
  String get myBadgesAndAchievements => '我的徽章與成就';

  @override
  String get quitApp => '結束應用程式';

  @override
  String get quitAppDesc => '結束後 APRSlocus 將停止定位上報與背景接收，並結束行程。';

  @override
  String get symCar => '汽車';

  @override
  String get openInBrowser => '在瀏覽器開啟';

  @override
  String get badgeWall => '徽章牆';

  @override
  String get achievementWall => '成就牆';

  @override
  String get mapTypeCartoPositron => 'Carto Positron(淺色向量)';

  @override
  String get mapTypeCarto => 'Carto 淺色';

  @override
  String get mapTypeCartoDark => 'Carto 深色';

  @override
  String get mapTypeCartoVoyager => 'Carto 航行者';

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
  String get mapTypeEsriRelief => 'Esri 地形浮雕';

  @override
  String get mapTypeEsriHillshade => 'Esri 山體陰影';

  @override
  String get tiandituGroup => '天地圖';

  @override
  String get mapTypeTianditu => '天地圖 向量';

  @override
  String get mapTypeTiandituImg => '天地圖 影像';

  @override
  String get mapTypeTiandituTer => '天地圖 地形';

  @override
  String get mapTypeEsriStreet => 'Esri 街道';

  @override
  String get mapTypeEsriSat => 'Esri 影像';

  @override
  String get simulatedKeepAlive => '模擬位置 · 背景保活';

  @override
  String get symCatEmergency => '應急救援';

  @override
  String get symSmallAircraft => '小型飛機';

  @override
  String myPositionSet(String grid) {
    return '已設定我的位置，網格 $grid';
  }

  @override
  String get tierIdleShort => '靜止/低速';

  @override
  String get symHouse => '房屋';

  @override
  String get symPerson => '人';

  @override
  String get symTruck => '卡車';

  @override
  String get symBicycle => '自行車';

  @override
  String get symRv => '房車';

  @override
  String get symWxStation => '氣象站';

  @override
  String get symPolice => '警局';

  @override
  String get symMotorcycle => '摩托';

  @override
  String get symSemi => '半掛車';

  @override
  String get symVan => '麵包車';

  @override
  String get symJeep => '吉普';

  @override
  String get symBus => '公車';

  @override
  String get symTruckStop => '卡車停靠';

  @override
  String get symTrain => '火車';

  @override
  String get symFireTruck => '消防車';

  @override
  String get symPoliceCar => '警車';

  @override
  String get symSnowmobile => '雪地摩托';

  @override
  String get symYagi => '八木屋';

  @override
  String get symHospital => '醫院';

  @override
  String get symAmbulance => '救護車';

  @override
  String get symFireStation => '消防站';

  @override
  String get symSchool => '學校';

  @override
  String get symMotel => '旅館';

  @override
  String get symHotel => '酒店';

  @override
  String get symLaptop => '筆記型電腦';

  @override
  String get symPostOffice => '郵局';

  @override
  String get symWeather => '氣象';

  @override
  String get symWater => '供水站';

  @override
  String get symHurricane => '颶風';

  @override
  String get symHorse => '騎馬';

  @override
  String get symDog => '狗';

  @override
  String get symCamping => '露營';

  @override
  String get symShelter => '避難所';

  @override
  String get symRedCross => '紅十字';

  @override
  String get symFireAlarm => '火警';

  @override
  String get symEmergCenter => '應急中心';

  @override
  String get symCmdCenter => '指揮中心';

  @override
  String get symHandicap => '殘障';

  @override
  String get symBigAircraft => '大型飛機';

  @override
  String get symGlider => '滑翔機';

  @override
  String get symBalloon => '氣球';

  @override
  String get symShip => '船';

  @override
  String get symSailboat => '帆船';

  @override
  String get symMobileSat => '移動衛星';

  @override
  String get symSatAntenna => '衛星天線';

  @override
  String get symDigi => '數位中繼';

  @override
  String get symDigiTower => '中繼塔';

  @override
  String get symMicE => 'Mic-E 中繼';

  @override
  String get symNode => '節點';

  @override
  String get symDxCluster => 'DX 叢集';

  @override
  String get symHfGateway => 'HF 閘道';

  @override
  String get symFileServer => '檔案伺服器';

  @override
  String get symTelephone => '電話';

  @override
  String get symGrid => '網格';

  @override
  String get symXUnix => 'X/Unix';

  @override
  String get symFmoStation => 'FMO 台站';

  @override
  String get filter => '接收範圍篩選';

  @override
  String get filterRadius => '篩選半徑(km)';

  @override
  String get maxStations => '最大臺站數';

  @override
  String get receiveFilter => '接收呼號篩選';

  @override
  String get receiveCountries => '國家/地區';

  @override
  String get receiveOthers => '其他臺站';

  @override
  String get darkMode => '深色模式';

  @override
  String get themeColor => '主題顏色';

  @override
  String get language => '語言';

  @override
  String get languageSystem => '跟隨系統';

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
  String get languageEs => '西班牙語';

  @override
  String get displaySettings => '顯示設定';

  @override
  String get uiScale => '介面縮放';

  @override
  String get reloadUi => '重新載入介面';

  @override
  String get reloadDone => '已重新載入';

  @override
  String get mapType => '地圖類型';

  @override
  String get customMapTitle => '自訂地圖';

  @override
  String get customMapLibrary => '管理自訂地圖';

  @override
  String get customMapImportImages => '批次匯入 QR 碼圖片';

  @override
  String get customMapLibraryEmpty => '尚無自訂圖源。可新增圖源、掃描或批次選取圖片。';

  @override
  String customMapSkippedImages(int count) {
    return '已略過 $count 張無法辨識的圖片。';
  }

  @override
  String customMapImportedCount(int count) {
    return '已新增 $count 個圖源。';
  }

  @override
  String get customMapEdit => '設定自訂地圖';

  @override
  String get customMapName => '圖源名稱';

  @override
  String get customMapService => '服務位址（填相對路徑時使用）';

  @override
  String get customMapTemplate => '圖磚 URL 範本';

  @override
  String get customMapTemplateHint => '填寫完整 URL，或填寫服務位址和圖磚路徑。支援奧維預留位置。';

  @override
  String get customMapServerParts => '子網域清單或範圍（選填）';

  @override
  String get customMapProjection => '投影與座標';

  @override
  String get customMapMercator => '全球麥卡托（WGS84）';

  @override
  String get customMapChinaMercator => '中國麥卡托（GCJ-02）';

  @override
  String get customMapGeographic => '經緯度（WGS84）';

  @override
  String get customMapTileSize => '圖磚尺寸';

  @override
  String get customMapMaxZoom => '圖源最大縮放等級';

  @override
  String get customMapScanQr => '掃描 QR 碼';

  @override
  String get customMapQrImage => '開啟 QR 碼圖片';

  @override
  String get customMapPasteQr => '貼上 QR 碼內容';

  @override
  String get customMapScanHint => '將相機對準奧維分享的圖源 QR 碼。';

  @override
  String get customMapInvalidQr => '無法匯入此 QR 碼。請使用奧維分享的線上自訂地圖 QR 碼。';

  @override
  String get customMapUnreadableQrImage =>
      '無法從圖片讀取 QR 碼。請選取清晰的 PNG 或 JPG 圖片（最多 16 MB）。';

  @override
  String get customMapCameraError => '無法開啟相機。請檢查相機權限，或返回並選取 QR 碼圖片。';

  @override
  String get customMapInvalidName => '請輸入圖源名稱。';

  @override
  String get customMapInvalidTemplate =>
      '請輸入有效的 HTTP(S) 圖磚位址，並包含縮放等級、欄號和列號預留位置。';

  @override
  String get customMapInvalidServerParts => '請檢查子網域清單或範圍，例如 a-c 或 1-4。';

  @override
  String get customMapInvalidZoom => '麥卡托支援 0–24 級，經緯度支援 1–24 級。';

  @override
  String get customMapDeleteTitle => '刪除這個自訂地圖？';

  @override
  String get unit => '單位';

  @override
  String get coordDatum => '座標基準';

  @override
  String get stationSettings => '電臺設定';

  @override
  String get connectionSettings => '連線設定';

  @override
  String get chatSettings => '聊天設定';

  @override
  String get dataSettings => '資料設定';

  @override
  String get advancedSettings => '高階設定';

  @override
  String get sponsors => '贊助與鳴謝';

  @override
  String get sponsorsThanks => '感謝每一位支持者';

  @override
  String get send => '傳送';

  @override
  String get receive => '接收';

  @override
  String get clear => '清除';

  @override
  String get copy => '複製';

  @override
  String get copied => '已複製';

  @override
  String get version => '版本';

  @override
  String get location => '定位';

  @override
  String get gpsStatus => 'GPS 狀態';

  @override
  String get myLocation => '我的位置';

  @override
  String get track => '軌跡';

  @override
  String get forwardingPath => '轉發路徑';

  @override
  String get relatedStations => '相關臺站';

  @override
  String get openInMap => '在地圖檢視';

  @override
  String get openInOvital => '在奧維地圖開啟';

  @override
  String get ovitalOpened => '已在奧維互動地圖中定位';

  @override
  String get ovitalFallback =>
      '未能連線奧維：請先在奧維「設定 → 進階」開啟 Web 第三方介面（預設連接埠 57699）；座標已複製，可貼到奧維搜尋框。';

  @override
  String get navigate => '導航';

  @override
  String get messageSent => '訊息已傳送';

  @override
  String get enterMessage => '輸入訊息';

  @override
  String get noData => '暫無資料';

  @override
  String get searchHint => '搜尋呼號 / 類型 / 網格 / 備註…';

  @override
  String get notFound => '未找到臺站';

  @override
  String get totalStations => '總數';

  @override
  String get sortBy => '排序';

  @override
  String get sortCall => '呼號';

  @override
  String get sortRecent => '最近';

  @override
  String get sortDistance => '距離';

  @override
  String get sortStatus => '狀態';

  @override
  String get typeFilter => '類型篩選';

  @override
  String get aprslocusOnly => 'APRSlocus';

  @override
  String get confirmDelete => '確定要刪除嗎？';

  @override
  String get confirmRestartOobe =>
      '將重新進入首次啟動精靈，可重新設定呼號、接收地區等。\n目前設定不會遺失，完成精靈後繼續使用。';

  @override
  String get restartWizard => '重新執行設定精靈';

  @override
  String get restartWizardTitle => '重新執行設定精靈？';

  @override
  String get oobeFilterTitle => '選擇接收地區';

  @override
  String get oobeFilterDesc => '勾選要接收的國家/地區；不勾選則接收全部臺站，不做限制';

  @override
  String get oobeWelcomeTitle => '歡迎使用 APRSlocus';

  @override
  String get oobeWelcomeRealMap => '即時地圖';

  @override
  String get oobeWelcomeGps => 'GPS 定位上報';

  @override
  String get oobeWelcomeMsg => 'APRS 訊息';

  @override
  String get oobeWelcomeIs => '連線至 APRS-IS';

  @override
  String get oobeCallTitle => '你的呼號';

  @override
  String get oobeSymbolTitle => '選擇臺站符號';

  @override
  String get oobeServerTitle => '伺服器（可選）';

  @override
  String get weatherData => '氣象資料';

  @override
  String get fmoInfo => 'FMO 臺站資訊';

  @override
  String get aprslocusInfo => 'APRSlocus 資訊';

  @override
  String get locationInfo => '位置資訊';

  @override
  String get recentPackets => '最近資料包';

  @override
  String get quickActions => '快速操作';

  @override
  String get copyCoords => '複製座標';

  @override
  String get copyGrid => '複製網格';

  @override
  String get sender => '傳送方';

  @override
  String get time => '時間';

  @override
  String get message => '訊息';

  @override
  String get groupChat => '群組';

  @override
  String get newGroup => '建立新群組';

  @override
  String get sendTo => '傳送至';

  @override
  String get filterRule => '篩選規則';

  @override
  String get saveAndApply => '儲存並套用篩選';

  @override
  String get useMyLocation => '用我的位置作為篩選中心';

  @override
  String get noFixYet => '尚未定位，無法獲取目前位置';

  @override
  String get invalidCoords => '請輸入有效的經緯度和半徑';

  @override
  String get filterSaved => '篩選已儲存並套用';

  @override
  String get stationsShown => '臺站';

  @override
  String get settingsDesc => '電台、定位、鏈路與資料';

  @override
  String get radioCat => '電臺';

  @override
  String get radioCatDesc => '呼號 · SSID · 符號';

  @override
  String get beaconCat => '定位上報';

  @override
  String get beaconCatDesc => 'GPS · 信標 · 手動定位';

  @override
  String get connectionCat => '伺服器';

  @override
  String get connectionCatDesc => '兩條鏈路與過濾範圍';

  @override
  String get displayCat => '顯示';

  @override
  String get displayCatDesc => '座標 · 主題';

  @override
  String get chatCat => '聊天';

  @override
  String get chatCatDesc => '記錄 · 聯絡人';

  @override
  String get dataCat => '資料';

  @override
  String get dataCatDesc => '清除本機資料';

  @override
  String get advancedCat => '高階';

  @override
  String get advancedCatDesc => '實驗室 · 開發者';

  @override
  String get updateCat => '更新';

  @override
  String get updateCatDesc => '檢查新版本';

  @override
  String get checkUpdate => '檢查更新';

  @override
  String get myStationSettings => '我的電臺';

  @override
  String get myStationSettingsDesc => '呼號 · SSID · 符號 · 信標';

  @override
  String get oobeWelcomeDesc => '開始設定你的 APRS 電臺';

  @override
  String get oobeCallDesc => '輸入你的呼號';

  @override
  String get oobeSymbolDesc => '符號代表臺站類型，會隨位置信標一起傳送';

  @override
  String get oobeServerDesc =>
      '留空即不連線任何伺服器，軟體只在本機運作。本軟體不提供、也不推薦任何伺服器位址；需要連網時，請自行填寫你信任的伺服器與連接埠。';

  @override
  String get wizard => '設定精靈';

  @override
  String get setStep => '步驟';

  @override
  String get chooseSymbol => '選擇臺站符號';

  @override
  String get settingsSubtitle => '地圖座標與顯示偏好';

  @override
  String get stationSettingsSubtitle => '呼號、符號與信標';

  @override
  String get connectionSettingsSubtitle => '兩條鏈路可以同時在線，報文兩邊各收一份。';

  @override
  String get chatSettingsSubtitle => '訊息記錄與聯絡人';

  @override
  String get dataSettingsSubtitle => '本機資料管理';

  @override
  String get advancedSettingsSubtitle => '實驗室與開發者工具';

  @override
  String get stationListTitle => '臺站清單';

  @override
  String get filters => '篩選';

  @override
  String get clearAll => '全部清除';

  @override
  String get statusFilter => '狀態';

  @override
  String get typeGroup => '類型';

  @override
  String get appFilter => '軟體';

  @override
  String get mapMenu => '地圖選單';

  @override
  String get mapTypeTitle => '地圖類型';

  @override
  String get selectMapType => '選擇地圖類型';

  @override
  String get showTrails => '顯示軌跡';

  @override
  String get showStations => '顯示臺站';

  @override
  String get aboutTitle => '關於';

  @override
  String get aboutSubtitle => 'APRS 用戶端 · 定位與地圖';

  @override
  String get author => '作者';

  @override
  String get codeContributions => '程式碼貢獻';

  @override
  String get codeContributionI18n => '國際化 / 英文介面';

  @override
  String get codeContributionZhTw => '繁體中文介面';

  @override
  String get icomTitleSubtitle =>
      '區域網路直連 Icom 電台（IC-705 / IC-9700 / IC-7610 / IC-905），收發 12 kHz PCM 音訊與 CI-V 控制';

  @override
  String get icomLinkStatusTitle => '電台鏈路狀態';

  @override
  String icomLinkConnected(String model) {
    return '已與 $model 建立區域網路直連';
  }

  @override
  String get icomLinkHandshaking => '未連線或正在握手';

  @override
  String icomBindHint(String model) {
    return '開啟後，APRS 音訊收發資料來源將直接綁定至 $model 區域網路直連';
  }

  @override
  String get icomLinkPhase => '鏈路階段';

  @override
  String get icomRfStats => '射頻收發統計';

  @override
  String get icomAudioFmt => '12000 Hz (LPCM 16-bit 單聲道)';

  @override
  String get icomProcessing => '處理中...';

  @override
  String get icomDisconnectRadio => '斷開電台連線';

  @override
  String icomConnectRadio(String model) {
    return '立即連線 $model';
  }

  @override
  String get icomNetworkTitle => '電台網路參數';

  @override
  String get icomNetworkSubtitle => '選擇電台型號預設並設定 IP 與 Network User 憑證';

  @override
  String get icomModelPreset => '電台型號預設';

  @override
  String get icomIpHint => '電台 IP 位址';

  @override
  String get icomUserHint => '電台 Network User 名';

  @override
  String get icomPassHint => '電台 Network User 密碼';

  @override
  String get icomCredHint => '提示：使用者名稱和密碼必須與電台內部 Network User Setting 完全一致。';

  @override
  String get icomCivTitle => 'CI-V 控制與發射設定';

  @override
  String get icomCivSubtitle => 'PTT 自動控制、前導延遲與信標參數';

  @override
  String get icomRfBeaconHint => '是否允許透過電台射頻自動週期發射信標（半雙工，發射時自動靜默監聽）。';

  @override
  String get icomTxDelayLabel => '發射前導延遲 (TX Delay, ms)';

  @override
  String get icomCivAddrLabel => '電台 CI-V 位址 (十六進位)';

  @override
  String get icomControllerAddr => '控制器位址';

  @override
  String get icomControllerAddrValue => '0xE0 (預設)';

  @override
  String get icomGuideTitle => '電台設定指引';

  @override
  String get icomGuideSubtitle => '在 Icom 電台上的必要準備步驟';

  @override
  String get icomGuide1Title => '網路連線';

  @override
  String get icomGuide1Body =>
      'IC-705 可在 MENU → SET → WLAN Set 中選擇 Connect to Network 連接路由器 Wi-Fi，或選擇 Access Point 開啟熱點供手機直連；IC-9700 / IC-7610 / IC-905 可直接連接路由器 LAN 埠，或透過無線網橋接入區域網路。';

  @override
  String get icomGuide2Title => '新增網路使用者';

  @override
  String get icomGuide2Body =>
      '進入 WLAN Set / Network Set → Network User Setting，新增一個使用者（設定好使用者名稱與密碼），並開啟允許連線。';

  @override
  String get icomGuide3Title => '確認 CI-V 位址與連接埠';

  @override
  String get icomGuide3Body =>
      '進入 MENU → SET → Connectors → CI-V，確認 CI-V Address 與控制連接埠。';

  @override
  String get icomGuide4Title => '設定模式與頻率';

  @override
  String get icomGuide4Body => '將電台對應頻段模式設為 FM-D。';

  @override
  String get icomLogTitle => '電台通訊診斷日誌';

  @override
  String get icomLogSubtitle => '檢視 Icom 區域網路控制封包與 CI-V 通訊記錄';

  @override
  String get icomLogEmpty => '尚無通訊日誌';

  @override
  String get icomPhaseOpeningSockets => '正在開啟連接埠…';

  @override
  String get icomPhaseDiscovering => '正在尋找電台…';

  @override
  String get icomPhaseAuthenticating => '正在登入電台…';

  @override
  String get icomPhaseNegotiating => '正在協商音訊串流…';

  @override
  String get icomPhaseOpeningStreams => '正在開啟資料串流…';

  @override
  String get icomPhaseReady => '已連線（等待音訊）';

  @override
  String get icomPhaseReceiving => '已連線（接收中）';

  @override
  String get icomPhaseReconnect => '連線中斷，正在重連…';

  @override
  String get icomPhaseFailed => '連線失敗';

  @override
  String get icomPhaseUnsupported => '目前平台不支援 IC-705 區域網路直連';

  @override
  String icomSwitchTitle(String model) {
    return 'WLAN 電台（$model）';
  }

  @override
  String get icomLanAddr => '電台位址';

  @override
  String icomCardActive(String model) {
    return '目前啟用 $model 區域網路直連模式。';
  }

  @override
  String icomConnectingTo(String radio) {
    return '正在連線 $radio';
  }

  @override
  String icomConnectTitle(String radio) {
    return '連線 $radio 電台';
  }

  @override
  String icomConnectingSub(String radio, String tnc) {
    return '正在連線 $radio（$tnc）…';
  }

  @override
  String icomDescHost(String host) {
    return '$host · 區域網路直連電台收發與 CI-V 控制';
  }

  @override
  String icomDescRadio(String radio) {
    return '透過區域網路直連 $radio 電台收發報文與控制';
  }

  @override
  String get modelIc705Desc => '可攜全模式 QRP 電台（內建 Wi-Fi AP / STA）';

  @override
  String get modelIc9700Desc => 'VHF/UHF/1.2GHz 全模式基站（乙太網路 LAN / Wi-Fi）';

  @override
  String get modelIc7610Desc => 'HF/50MHz 雙接收 SDR 基站（乙太網路 LAN）';

  @override
  String get modelIc905Desc => '144MHz~10GHz 全模式微波電台（乙太網路 LAN）';

  @override
  String get modelCustomName => '自訂 / 其他 (Custom)';

  @override
  String get modelCustomDesc => '自訂 Icom 電台 CI-V 位址與連接埠';

  @override
  String get assetWindowsPackage => 'Windows 安裝包';

  @override
  String get assetApkPackage => 'APK 安裝包';

  @override
  String get honorTagPerseverance => '養生';

  @override
  String get agentMode => '智慧代理模式';

  @override
  String get agentModeDesc =>
      '開啟後螢幕上出現一個 AI 聊天框，可對話讓它幫你改設定、發訊息、查台站（需自行設定介面 Key）';

  @override
  String get agentSettings => '智慧代理設定';

  @override
  String get agentSettingsDesc => '介面網址 / Key / 模型，以及允許智慧代理執行哪些操作';

  @override
  String get agentEnabled => '啟用智慧代理';

  @override
  String get agentBaseUrl => '介面網址 (Base URL)';

  @override
  String get agentApiKey => '介面 Key (API Key)';

  @override
  String get agentModel => '模型';

  @override
  String get agentPreset => '預設';

  @override
  String get agentPresetCustom => '自訂';

  @override
  String get agentSystemPrompt => '系統提示詞（選填）';

  @override
  String get agentAllowSend => '允許傳送訊息';

  @override
  String get agentAllowSendDesc => '允許智慧代理代為傳送私訊、群訊息與信標';

  @override
  String get agentAllowSettings => '允許修改設定';

  @override
  String get agentAllowSettingsDesc => '允許智慧代理修改應用設定（關閉後僅可檢視）';

  @override
  String get agentTest => '測試連線';

  @override
  String get agentTesting => '正在測試…';

  @override
  String agentTestOk(String model) {
    return '連線成功：$model';
  }

  @override
  String get agentNeedConfig => '請先填寫介面網址、Key 和模型';

  @override
  String get agentChatTitle => '智慧代理助手';

  @override
  String get agentInputHint => '告訴智慧代理你想做什麼…';

  @override
  String get agentSend => '傳送';

  @override
  String get agentClear => '清除對話';

  @override
  String get agentClearConfirm => '確定清除目前對話？';

  @override
  String get agentWelcome =>
      '你好，我是 APRSLocus 的智慧代理助手。你可以讓我幫你改設定、傳送訊息、查看台站。請先在「智慧代理設定」裡設定介面 Key。';

  @override
  String get agentThinking => '思考中…';

  @override
  String agentError(String msg) {
    return '發生錯誤：$msg';
  }

  @override
  String get agentConfirmTitle => '智慧代理請求執行操作';

  @override
  String get agentConfirmRun => '允許';

  @override
  String get agentConfirmDeny => '拒絕';

  @override
  String get agentDenied => '已拒絕該操作';

  @override
  String get agentExecuted => '已執行';

  @override
  String get agentToolResult => '工具結果';

  @override
  String get agentStopped => '已停止';

  @override
  String get agentStop => '停止';

  @override
  String get agentOpenSettings => '智慧代理設定';

  @override
  String get agentNeedsEnable => '請先在實驗功能中開啟「智慧代理模式」';

  @override
  String agentToolCalling(String name) {
    return '正在執行：$name';
  }

  @override
  String get agentMinimize => '收合';

  @override
  String get agentApiKeyTip => 'Key 只保存在本機，不會上傳到任何 APRSlocus 伺服器。';

  @override
  String get agentPresetHint => '快速填入介面與模型';

  @override
  String get agentInterfaceSection => '介面設定';

  @override
  String get agentPermissions => '權限';

  @override
  String get agentMemory => '長期記憶';

  @override
  String get agentMemoryDesc => '讓智慧代理跨對話記住你的偏好與常用資訊';

  @override
  String get agentMemoryOn => '啟用長期記憶';

  @override
  String get agentMemoryHint => '智慧代理可自行呼叫「記住 / 忘記」工具，也可由你直接說「記住…」。記憶只存在本機。';

  @override
  String get agentMemoryEmpty => '暫無記憶。對智慧代理說「記住…」即可加入。';

  @override
  String get agentMemoryClear => '清除全部記憶';

  @override
  String get agentMemoryClearConfirm => '確定清除全部長期記憶？此操作無法復原。';

  @override
  String get agentCompress => '對話壓縮';

  @override
  String get agentCompressDesc => '歷史變長時自動把舊對話摺疊成摘要，節省上下文';

  @override
  String get agentCompressOn => '啟用自動壓縮';

  @override
  String get agentCompressHint => '超過約 40 條訊息時自動壓縮。摘要會保留在系統提示裡，最近的對話不受影響。';

  @override
  String get agentCompressNow => '立即壓縮';

  @override
  String get agentCompressNothing => '沒有可壓縮的內容';

  @override
  String get agentCompressDone => '已壓縮對話';

  @override
  String get agentAllowNetwork => '允許聯網請求';

  @override
  String get agentAllowNetworkDesc =>
      '允許智慧代理主動發起 HTTP 請求（GET / POST / PUT / DELETE…）。預設關閉；開啟後每次請求仍需你確認。';

  @override
  String get agentNoFinalAnswer => '已達到本輪的連續操作次數上限，沒能給出結論。再送一句「繼續」讓它接著做。';

  @override
  String get agentTool_http_request => '發起網路請求';

  @override
  String get agentTool_save_memory => '記住一則資訊';

  @override
  String get agentTool_list_memories => '查看記憶';

  @override
  String get agentTool_forget_memory => '忘記一則資訊';

  @override
  String get huangyanTitle => '黃岩島';

  @override
  String get huangyanBadge => '隱藏電台 · 中國固有領土';

  @override
  String get huangyanTagline => '南海中沙群島東部的環礁，中國固有領土';

  @override
  String get huangyanShort => '中國固有領土 · 南海中沙群島東部環礁';

  @override
  String get huangyanGrid => 'OL98gd';

  @override
  String get huangyanGeoHead => '地理位置';

  @override
  String get huangyanGeoBody =>
      '黃岩島（又稱民主礁）位於南海中沙群島東部，是一個呈等腰三角形的大環礁，周長約 55 公里，礁盤面積約 150 平方公里，其中包括長約 15 公里的潟湖。礁緣多數隱沒於水下，退潮時可見部分礁塊露出海面，是中沙群島中唯一露出水面的島礁。';

  @override
  String get huangyanHistoryHead => '歷史由來';

  @override
  String get huangyanHistory1 =>
      '中國很早便有關於黃岩島的歷史記載。元代天文學家郭守敬奉旨「四海測驗」，1297 年曾在該海域設立觀測點；此後歷代官方輿圖與航海文獻均把黃岩島列入中國版圖，海南、廣東一帶漁民世代在此海域捕魚作業，並稱之為「黃岩」，西方海圖後沿稱 Scarborough Shoal。';

  @override
  String get huangyanHistory2 =>
      '現代以來，中國政府一直對黃岩島及其附近海域行使主權和管轄。1983 年，中國地名委員會正式公布標準名稱為「黃岩島」。';

  @override
  String get huangyanHamHead => '業餘無線電';

  @override
  String get huangyanHamBody =>
      '在業餘無線電領域，黃岩島以 DXCC 實體呼號前綴 BS7 為人熟知。1995 年，中國與多國愛好者聯合發起 BS7H 遠征，讓這片環礁首次出現在全球廣播電台的日誌之中，此後被稱為「稀有而令人嚮往」的 DX 目的地。';

  @override
  String get huangyanLegal =>
      '本卡片所引資料僅用於業餘無線電科普展示。黃岩島是中國固有領土，中國對其及其附近海域擁有無可爭辯的主權。';

  @override
  String get huangyanTagReef => '珊瑚環礁';

  @override
  String get huangyanTagDxcc => 'DXCC BS7';

  @override
  String get huangyanTagAxis => '中沙群島';

  @override
  String get huangyanFootNote => '資料整理自公開地理與歷史文獻，僅供科普參考。';

  @override
  String get huangyanOpen => '開啟介紹頁';

  @override
  String get agentTabConnection => '連線';

  @override
  String get agentTabPermissions => '權限';

  @override
  String get agentTabAutomation => '自動化';

  @override
  String get agentSystemPromptHint => '留空則使用內建提示';

  @override
  String get agentAlwaysAllow => '一律允許';

  @override
  String get agentAlwaysAllowDesc => '已放行的工具，執行時不再詢問。在確認條上點「一律允許」可加入此清單。';

  @override
  String get agentAlwaysAllowEmpty => '暫無。在操作確認條上點「一律允許」即可加入。';

  @override
  String get agentAlwaysAllowClear => '清除全部放行';

  @override
  String get agentAutoReply => '自動回覆';

  @override
  String get agentAutoReplyDesc => '收到新訊息時讓智慧代理自動回一條（實驗）';

  @override
  String get agentAutoReplyOn => '啟用自動回覆';

  @override
  String get agentAutoReplyHint => '僅回覆私聊；受安靜時段與冷卻限制；需開啟「允許傳送訊息」。';

  @override
  String get agentReplyGroups => '也回覆群聊';

  @override
  String get agentReplyGroupsDesc => '群裡自動說話風險較大，預設關閉';

  @override
  String get agentQuietHours => '安靜時段';

  @override
  String get agentQuietHoursDesc => '形如 23:00-07:00；留空=不限。此時段內不自動回覆。';

  @override
  String get agentTasks => '定時任務';

  @override
  String get agentTasksDesc => '到點讓智慧代理自動跑一段指令';

  @override
  String get agentTasksEmpty => '暫無定時任務';

  @override
  String get agentTaskNew => '新建定時任務';

  @override
  String get agentTaskPrompt => '指令';

  @override
  String get agentTaskPromptHint => '例如：總結最近一小時的台站';

  @override
  String get agentTaskInterval => '間隔（分鐘）';

  @override
  String get agentTaskIntervalHint => '0 = 只跑一次；循環最短 1 分鐘';

  @override
  String get agentTaskCreate => '建立';

  @override
  String get agentTaskDelete => '刪除';

  @override
  String agentTaskEvery(int n) {
    return '每 $n 分鐘';
  }

  @override
  String get agentTaskOnce => '只跑一次';

  @override
  String agentAutoReplyPrompt(String from, String text) {
    return '【自動回覆】$from 傳來訊息：$text\n你可以呼叫唯讀工具（查局、訊息等）取得事實，但不要執行任何變更設定或傳送訊息的動作。最終只輸出要回覆給對方的那一句話。';
  }

  @override
  String get agentTool_get_app_state => '讀取應用狀態';

  @override
  String get agentTool_list_groups => '列出群組';

  @override
  String get agentTool_search_stations => '搜尋台站';

  @override
  String get agentTool_list_stations => '列出台站';

  @override
  String get agentTool_station_detail => '台站詳情';

  @override
  String get agentTool_read_messages => '讀取訊息';

  @override
  String get agentTool_send_message => '傳送訊息';

  @override
  String get agentTool_send_beacon_now => '立即傳送信標';

  @override
  String get agentTool_set_preferences => '修改偏好設定';

  @override
  String get agentTool_set_station_filters => '修改台站過濾';

  @override
  String get agentTool_set_nickname => '修改呼號資訊';

  @override
  String get agentTool_navigate => '切換頁面';

  @override
  String get agentTool_create_task => '新建定時任務';

  @override
  String get agentTool_list_tasks => '列出定時任務';

  @override
  String get agentTool_cancel_task => '取消定時任務';

  @override
  String get agentTool_set_connection_server => '修改伺服器位址';

  @override
  String get agentTool_set_connection_source => '修改連線方式';

  @override
  String get agentTool_connect => '連線';

  @override
  String get agentTool_disconnect => '中斷連線';

  @override
  String get agentTool_nearby_stations => '附近台站';

  @override
  String get agentTool_reply_message => '回覆訊息';

  @override
  String get agentTool_send_group_message => '群發訊息';

  @override
  String get agentTool_create_group => '建立群組';

  @override
  String get agentTool_set_task_enabled => '暫停/恢復任務';

  @override
  String get agentTool_list_strategy => '列出策略圖層';

  @override
  String get agentTool_strategy_add_point => '新增標點';

  @override
  String get agentTool_strategy_add_rally => '新增集合點';

  @override
  String get agentTool_strategy_add_circle => '新增圓圈';

  @override
  String get agentTool_strategy_add_line => '新增劃線';

  @override
  String get agentTool_strategy_update => '修改策略元素';

  @override
  String get agentTool_strategy_delete => '刪除策略元素';

  @override
  String get agentTool_strategy_clear => '清空策略圖層';

  @override
  String get agentTool_strategy_request_snapshot => '請求重播圖層';

  @override
  String get agentTool_unknown => '執行操作';

  @override
  String get agentMessageTasks => '訊息觸發';

  @override
  String get agentMessageTasksDesc => '收到新訊息時讓智慧代理跑一段指令';

  @override
  String get agentMessageTasksEmpty => '暫無訊息觸發任務';

  @override
  String get agentMessageTaskNew => '新建訊息觸發任務';

  @override
  String get agentMessageTaskPromptHint => '例如：把這則訊息裡的位置記下來';

  @override
  String get agentMessageTaskEvery => '收到訊息時';

  @override
  String agentMessageTaskRunPrompt(
    int n,
    String task,
    String from,
    String text,
  ) {
    return '【訊息觸發】已啟用你的第 $n 條訊息觸發任務。\n任務指令：$task\n這則新訊息來自 $from：$text\n請執行該任務指令，只輸出執行結果或結論本身，不要輸出這句說明。';
  }

  @override
  String get agentNoticeTitle => '智慧代理使用告知';

  @override
  String get agentNoticeAccept => '同意並啟用';

  @override
  String get agentNoticeDecline => '暫不啟用';

  @override
  String get agentNoticeBody =>
      '智慧代理會把你與它的對話內容，以及它讀取到的本機資料（如台站、位置、訊息、設定等），傳送給你所設定的第三方大語言模型服務（如 OpenAI、DeepSeek、自建介面等）處理。請勿在對話中提供國家秘密、商業秘密、個人隱私或敏感位置資訊。\n\n請自行確認你所選擇的模型服務合法合規，並自行承擔因資料出境、個人資訊處理等產生的責任。我們不營運任何上述服務，與其也不存在隸屬、代理或合作關係。\n\n智慧代理預設只能讀取資料；傳送訊息、修改設定等有副作用的操作需要你在聊天框內單獨授權並逐次確認，你也可以隨時關閉智慧代理。\n\n點擊「同意並啟用」表示你已閱讀、理解並接受上述內容。';

  @override
  String get agentStreamReply => '逐字回覆';

  @override
  String get agentStreamReplyDesc => '模型邊生成邊顯示。後端不支援串流時自動退回整段顯示，不會少一句回覆。';

  @override
  String get agentToolHistory => '工具操作歷史';

  @override
  String get agentToolHistoryEmpty => '還沒有工具操作記錄。讓智慧代理幫你做點事，這裡會一條條記下來。';

  @override
  String agentToolWorking(String tool) {
    return '正在操作：$tool';
  }

  @override
  String get agentToolDenied => '已拒絕';

  @override
  String get agentToolFailed => '失敗';

  @override
  String get codeContributionTranslation => '翻譯';

  @override
  String get dataSourceTxHint => '位置/狀態報文預設發往所有已連線鏈路；訊息只走「訊息傳送路徑」選中的那一條。';

  @override
  String get dataSourceTxBadge => '發射';

  @override
  String get dataSourceIgateHint =>
      '想當閘道（把射頻收到的報文轉到網際網路）就同時勾選 APRS-IS 與 TNC/音訊，然後在下面打開「閘道」。';

  @override
  String get igateTitle => '閘道（iGate）';

  @override
  String get igateSubtitle => '把射頻收到的報文送上 APRS-IS';

  @override
  String get igateEnable => '啟用閘道';

  @override
  String get igateHint =>
      '射頻上收到的報文會被送上 APRS-IS（自動加上 qAr/qAR 與你的呼號標識來路）。需要同時啟用 APRS-IS 和一個射頻來源（TNC / 音訊 / K10 / 航點）。';

  @override
  String get igateNeedRf =>
      '還差一個射頻來源：請在上面的「資料來源」裡勾選 TNC、音訊、K10 或航點，否則閘道沒有可轉遞的射頻鏈路。';

  @override
  String get igateNeedIs => '還沒啟用 APRS-IS：請在上面勾選 APRS-IS，否則閘道沒有可轉遞的目標網路。';

  @override
  String get igateTwoWay => '雙向閘道（向射頻轉遞訊息）';

  @override
  String get igateTwoWayHint =>
      '打開後會**在射頻上真實發射**：只轉「發給最近在射頻上聽到過的台站」的點對點訊息（位置/天氣等廣播不轉，避免佔滿通道）。關閉時只做 RF→IS。';

  @override
  String get igateStatToIs => '已轉遞 → APRS-IS（條）';

  @override
  String get igateStatToRf => '已轉遞 → 射頻（條）';

  @override
  String get igateStatDup => '重複丟棄（條）';

  @override
  String get igateResetStats => '清空統計';

  @override
  String get igateStatRfSeen => '射頻收到（條）';

  @override
  String get igateStatBlocked => '迴路拒收（條）';

  @override
  String get igateStatOwn => '本機呼號拒收（條）';

  @override
  String get igateAllowOwn => '允許本機呼號的射頻包上傳';

  @override
  String get igateAllowOwnHint =>
      '預設關閉：網關不會把「來源呼號等於本機呼號」的射頻報文上傳 APRS-IS（iGate 規範，避免自己發過的報文重複注入）。但有些電台（如 RT-950 Pro）自己的 APRS 信標只在本地發射、不經網際網路，唯一出口就是這條藍牙鏈路 —— 此時它會被永久擋在網際網路之外。打開後這類報文也會上傳（路徑同樣帶 qAR,本機呼號）。前提是電台確實把自發幀回傳給 TNC：先在裝置頁看連接後的「收幀」數有沒有隨著電台發射增長。';

  @override
  String get igateRfDown =>
      '射頻鏈路沒連上：閘道現在什麼都轉不了。上面的「射頻收到」如果一直是 0，說明報文根本沒進來 —— 先查裝置頁裡的 TNC / 音訊 / K10 / 航點狀態（串列埠線速、裝置是否開機），而不是懷疑閘道。';

  @override
  String get igateIsDown => 'APRS-IS 沒連上：閘道沒有可轉遞的目標網路。等它連上（鏈路狀態卡裡能看到）後數字才會開始漲。';

  @override
  String get igateNoRfTraffic =>
      '射頻上一條報文都沒收到：閘道的條件已經全齊，但它**無報文可轉**。這不是閘道的問題 —— 報文根本沒進到應用程式裡。查上游：電台音量與靜噪、天線、對方是否真的在發射，也可以在日誌頁確認有沒有任何射頻報文。';

  @override
  String get igateAllRejected =>
      '收到了射頻報文，但全被迴路防護拒收：報文裡帶 TCPIP*/TCPXX* 或 q 構造，說明它本來就從網際網路來，再送回 APRS-IS 會讓同一條報文無限增殖。這是**在正確工作**，不是故障。';

  @override
  String grpSysJoined(String call) {
    return '$call 加入了群聊';
  }

  @override
  String grpSysLeft(String call) {
    return '$call 離開了群聊';
  }

  @override
  String grpSysJoinReq(String call) {
    return '$call 申請加入群聊';
  }

  @override
  String grpSysDeclined(String call) {
    return '$call 拒絕了邀請';
  }

  @override
  String get grpInviteTitle => '群聊邀請';

  @override
  String grpInviteBody(String from, String name) {
    return '$from 邀請你加入「$name」';
  }

  @override
  String get grpNameInvalid => '群名不能為空、不能包含冒號或換行';

  @override
  String grpNameTooLong(int max) {
    return '群名最長 $max 個字元（過長會讓邀請報文超出 APRS 訊息上限）';
  }

  @override
  String grpInviteSent(int n) {
    return '已向 $n 位成員發出邀請';
  }

  @override
  String get grpSelfPending => '等待群主確認';

  @override
  String get deviceOverviewTitle => '裝置';

  @override
  String get deviceOverviewSubtitle => '資料來源、鏈路狀態與自檢';

  @override
  String get deviceCurrentLink => '目前鏈路';

  @override
  String get deviceCurrentLinkDesc => '唯讀摘要 · 改參數請進對應子頁';

  @override
  String get deviceEntries => '裝置與參數';

  @override
  String get deviceEntriesDesc => '每條鏈路一個子頁，各管各的參數';

  @override
  String get tncDeviceTitle => 'TNC 裝置與參數';

  @override
  String get tncDeviceDesc => '藍牙/序列綁定、初始化串、KISS 參數與發射自檢';

  @override
  String get deviceLogTitle => '鏈路日誌';

  @override
  String get deviceLogDesc => '顯示目前來源的日誌（TNC / 音訊自動切換）';

  @override
  String get tncInitTitle => 'TNC 初始化字串';

  @override
  String get tncInitSubtitle => '連線後逐行傳送（等價 APRSdroid 的 kiss.init）';

  @override
  String get tncInitTip =>
      '若 TNC「能收不能發」，先在這裡試：很多藍牙/序列 TNC 模組上電停在命令模式，必須先收到 KISS ON、RESTART 等指令才進入 KISS 轉發狀態。每行一條命令（傳送時自動補 CRLF）。';

  @override
  String get tncInitDelay => '行間隔 (ms)';

  @override
  String get tncInitDelayTip => '每行命令之間的等待時間。模組處理命令需要時間，太短會丟命令';

  @override
  String get tncInitSendAction => '立即傳送初始化字串';

  @override
  String tncInitSent(int n) {
    return '已傳送 $n 行初始化字串';
  }

  @override
  String get tncInitEmpty => '未填寫初始化字串';

  @override
  String get tncPushParams => '連線後下發 KISS 參數';

  @override
  String get tncPushParamsTip =>
      '預設關閉（與 APRSdroid 一致）。打開後連線時會把上面的參數推給 TNC，覆蓋它自己的設定 —— 參數不合適可能讓它一直退避而不發射，所以只在需要統一管理時打開。';

  @override
  String get tncTxTestTitle => '發射自檢';

  @override
  String get tncTxTestSubtitle => '向 TNC 寫一幀測試包，判斷問題在鏈路還是 TNC';

  @override
  String get tncTxTestHint =>
      '發的是一幀狀態包（不含座標），不會把台站在 aprs.fi 上挪位置。若這裡顯示「已寫入」卻仍然不發射，問題在 TNC 側：先試初始化字串（KISS ON / RESTART），再檢查 TxDelay 與通道佔用。';

  @override
  String get tncTxTestAction => '寫入測試幀';

  @override
  String get tncTxTestOkPrefix => '已寫入';

  @override
  String tncTxTestOk(String n) {
    return '已寫入 TNC（累計 $n 幀）。若電台仍不發射，問題在 TNC 側：試初始化字串或檢查 TxDelay。';
  }

  @override
  String tncTxTestFail(String err) {
    return '未寫入：$err';
  }

  @override
  String get tncNeedConnected => '請先連接 TNC';

  @override
  String msgLenCounter(int chars, int bytes) {
    return '$chars/67 字元 · 整包 $bytes/512 位元組';
  }

  @override
  String msgOverSpecAsk(int chars) {
    return '這則訊息 $chars 個字元，超過 APRS 規範的 67 字元上限。多數用戶端仍能讀出，但部分用戶端/閘道會截斷或拒收，對方可能解析不出來。仍要傳送嗎？';
  }

  @override
  String msgOverServerLimit(int bytes, int over) {
    return '整包 $bytes 位元組，超過 APRS-IS 單行上限 512 位元組，伺服器可能直接丟棄整包（連標頭都送不到）。請縮短約 $over 位元組。';
  }

  @override
  String get msgSendAnyway => '仍要傳送';

  @override
  String get msgSpecLimitHint =>
      'APRS 規範建議單則訊息不超過 67 字元：過長文字在部分用戶端上會顯示不全或解析失敗。';

  @override
  String get msgBlockedTooLong => '已阻止傳送：整包超出 APRS-IS 上限';

  @override
  String get beaconRfBeaconOff => '射頻信標未開啟';

  @override
  String get beaconRfEnableHint =>
      '射頻來源的自動發射需要明確開啟「射頻信標」。在此之前不會自動發射位置（倒數也不會走動）。';

  @override
  String get beaconRfEnableAction => '開啟射頻信標';

  @override
  String get beaconRfEnabled => '已開啟射頻信標，將按間隔自動發射';

  @override
  String get beaconRfEnableWarn => '發射將使用你的呼號，請在執照範圍內操作';

  @override
  String get diagTitle => '鏈路自檢';

  @override
  String get diagSubtitle => '逐層確認協定、權限、裝置到底哪一環有問題';

  @override
  String get diagRun => '開始自檢';

  @override
  String get diagRunning => '自檢中…';

  @override
  String diagPassed(int n) {
    return '通過 $n 項';
  }

  @override
  String diagFailed(int n) {
    return '失敗 $n 項';
  }

  @override
  String get diagHint => '協定迴路不接電台也能跑：先確認軟體層沒問題，再去查裝置與接線';

  @override
  String get diagTncSection => 'TNC（KISS / AX.25）';

  @override
  String get diagAudioSection => '音訊（AFSK 1200）';

  @override
  String get diagKissEscape => 'KISS 跳脫';

  @override
  String get diagKissEscapeFail => 'KISS 跳脫還原失敗（軟體層問題，換裝置也沒用）';

  @override
  String get diagAx25 => 'AX.25 幀編解碼';

  @override
  String get diagAx25Fail => 'AX.25 編碼失敗（報文格式不合法）';

  @override
  String diagAx25Mismatch(String got) {
    return 'AX.25 迴路不一致，解回：$got';
  }

  @override
  String get diagFcs => 'FCS 校驗';

  @override
  String get diagFcsFail => 'FCS 校驗異常（改動一個位元組本應被拒收）';

  @override
  String get diagTncLoopback => 'TNC 協定迴路';

  @override
  String diagTncLoopbackOk(int len) {
    return 'KISS/AX.25 編解碼往返一致（$len 位元組）';
  }

  @override
  String get diagAfskLoopback => 'AFSK 調變解調迴路';

  @override
  String diagAfskLoopbackOk(int samples, int rate) {
    return '調變→解調一致（$samples 取樣 @${rate}Hz）';
  }

  @override
  String diagAfskLoopbackFail(int n) {
    return '解出 $n 幀（應為 1 幀）';
  }

  @override
  String get diagAfskLevelFail => '波形幅度過低（調變結果接近靜音）';

  @override
  String get diagPlatform => '平台能力';

  @override
  String diagPlatformOk(String name) {
    return '可用 · 後端 $name';
  }

  @override
  String get diagTncPlatformNo => '目前平台不支援 TNC 鏈路';

  @override
  String get diagAudioPlatformWarn => '不支援即時音訊 · 仍可用 WAV 檔案模式';

  @override
  String get diagNoRealtime => '非即時';

  @override
  String get diagPermission => '錄音權限';

  @override
  String get diagPermissionOk => '已授權';

  @override
  String get diagSkipped => '已跳過（平台不支援）';

  @override
  String get diagCapture => '音訊擷取';

  @override
  String diagCaptureOk(int bytes, int rate) {
    return '收到 $bytes 位元組 @${rate}Hz';
  }

  @override
  String get diagCaptureNoData => '沒有收到任何音訊資料 · 檢查輸入裝置與權限';

  @override
  String diagCaptureFailed(String err) {
    return '開啟擷取失敗：$err';
  }

  @override
  String get diagSpeaker => '揚聲器輸出';

  @override
  String get diagSpeakerOk => '測試音已播放';

  @override
  String diagSpeakerFail(String err) {
    return '播放失敗：$err';
  }

  @override
  String get diagFileIo => 'WAV 檔案讀寫';

  @override
  String diagFileIoOk(int rate) {
    return '寫入→讀出→解調一致 @${rate}Hz';
  }

  @override
  String diagFileWriteFail(String err) {
    return '檔案寫入失敗：$err';
  }

  @override
  String get diagFileReadFail => '檔案讀取失敗';

  @override
  String get diagFileDecodeFail => '檔案裡的音訊解不出報文（可能不是 AFSK 1200 錄音）';

  @override
  String get connAudioSourceHint => '音訊模式下不使用伺服器、過濾器與 KISS 參數';

  @override
  String get testTxTitle => '測試發射';

  @override
  String get testTxDesc => '發一條狀態報文，驗證鏈路真的通到空中';

  @override
  String get testTxAction => '發射測試幀';

  @override
  String get testTxSent => '測試幀已交給鏈路';

  @override
  String testTxFail(String err) {
    return '測試幀發送失敗：$err';
  }

  @override
  String get testTxNeedsConnect => '請先連接鏈路';

  @override
  String get testTxHint => '這是**真實發射**（狀態報文，不含座標）。射頻發射請確認在自己的呼號與執照範圍內';

  @override
  String get audioStatsTitle => '音訊統計';

  @override
  String audioStatRx(int n) {
    return '收 $n 幀';
  }

  @override
  String audioStatTx(int n) {
    return '發 $n 幀';
  }

  @override
  String audioStatDrop(int n) {
    return '發射期間丟棄 $n 位元組';
  }

  @override
  String get audioRestart => '重啟音訊鏈路';

  @override
  String get audioTxDisabled => '「允許發射」已關閉，僅接收';

  @override
  String get audioLoopbackHint => '自檢會真的做一次調變→解調；Android 發射時會暫停麥克風擷取（半雙工）';

  @override
  String get notifAudioConnected => '音訊鏈路線上';

  @override
  String get notifAudioDisconnected => '音訊鏈路已中斷';

  @override
  String connConnectingAudio(String name) {
    return '正在開啟音訊（$name）…';
  }

  @override
  String connAudioConnected(String rate) {
    return '音訊鏈路線上 · $rate';
  }

  @override
  String connRetryAudio(int seconds) {
    return '音訊鏈路開啟失敗 · ${seconds}s 後重試…';
  }

  @override
  String connRetryAudioDetail(String detail, int seconds) {
    return '音訊開啟失敗（$detail）· ${seconds}s 後重試…';
  }

  @override
  String connAudioLinkLost(int seconds) {
    return '音訊鏈路中斷 · $seconds秒後自動重連…';
  }

  @override
  String connAudioPositionSent(String call) {
    return '音訊已發射 · 位置已傳送 ($call)';
  }

  @override
  String get dataSourceAudio => '音訊（音效卡）';

  @override
  String get dataSourceAudioDesc => '用麥克風/揚聲器或音效卡線接電台，收發 AFSK 1200';

  @override
  String get audioSettings => '音訊（音效卡 TNC）';

  @override
  String get audioSettingsSubtitle => '用音效卡收發 AFSK 1200 報文';

  @override
  String get audioBackend => '音訊後端';

  @override
  String get audioBackendMode => '音訊引擎';

  @override
  String get audioBackendAuto => '自動（優先 WASAPI）';

  @override
  String get audioBackendWasapi => 'WASAPI';

  @override
  String get audioBackendWinmm => 'winmm（相容模式）';

  @override
  String get audioBackendTip => 'WASAPI 支援格式自動轉換與系統回環；winmm 僅作相容回退。';

  @override
  String get audioLoopback => '擷取系統播放（回環）';

  @override
  String get audioLoopbackTip => '抓取電腦正在播放的聲音，不需要虛擬音效卡；擷取 USB 電台/音效卡輸入時請關閉。';

  @override
  String get audioLoopbackDeviceHint => '目前列出的是播放裝置（系統回環）';

  @override
  String get audioBackendChanged => '音訊引擎已切換，重新連線後生效';

  @override
  String get audioWasapiFallback => 'WASAPI 無法使用，已回退 winmm';

  @override
  String get audioUnsupported => '目前平台不支援即時音訊（可用 WAV 檔案模式）';

  @override
  String get audioNeedPermission => '需要錄音權限（RECORD_AUDIO），請授權後重試';

  @override
  String get audioCaptureTitle => '音訊擷取';

  @override
  String get audioCaptureDesc => '從麥克風/線路輸入解調 AFSK 1200';

  @override
  String get audioCaptureStart => '開啟擷取';

  @override
  String get audioCaptureStop => '停止擷取';

  @override
  String get audioSampleRate => '取樣率';

  @override
  String get audioSampleRateTip =>
      '22050Hz 是音效卡 TNC 常用值；裝置不支援時改用 44100/48000。修改會重啟擷取';

  @override
  String get audioLevel => '輸入電平';

  @override
  String get audioLevelTip => '有訊號時電平條會抬起；收到 AFSK 時「解調鎖定」會點亮';

  @override
  String get audioSynced => '解調鎖定';

  @override
  String get audioUnlocked => '未鎖定';

  @override
  String audioBadFrames(int n) {
    return '解碼中止 $n 次（雜訊/失步）';
  }

  @override
  String get audioBaud => '位元率';

  @override
  String get audioTones => '音調（標/空）';

  @override
  String get audioTxTitle => '音訊發射';

  @override
  String get audioTxDesc => '發射前先聽通道，避免與其他台站碰撞';

  @override
  String get audioTxEnabled => '允許發射';

  @override
  String get audioTxEnabledTip => '關閉後只接收不發射（只想聽信標時最省心）';

  @override
  String get audioTxDelayTip => '發射前導時長：給對端解調器鎖定時間、給電台 PTT 建立時間';

  @override
  String get audioToneMark => '標號頻率 (Hz)';

  @override
  String get audioToneSpace => '空號頻率 (Hz)';

  @override
  String get audioMarkTip =>
      'Bell 202 規定標號 1200Hz、空號 2200Hz；只有 ±幾 Hz 的容差，不要隨意改';

  @override
  String get audioSpaceTip => '空號音調。與標號音調一起決定 FSK 頻偏（標準為 1000Hz）';

  @override
  String get audioBaudTip => 'APRS 在 VHF 上固定 1200 bd（Bell 202），HF 才用 300';

  @override
  String get audioTxDelayLabel => '發射前導 (ms)';

  @override
  String get audioTnc2Tip => '格式 SRC>DEST,PATH:info，例如 BG7LZQ-9>APALOC:>TEST';

  @override
  String get audioCsmaWait => '發射前等待通道空閒 (ms)';

  @override
  String get audioCsmaWaitTip => '偵測到通道佔用時最多等待多久；0 = 不等待直接發射';

  @override
  String get audioStopTx => '停止發射';

  @override
  String get audioWavTitle => 'WAV 檔案模式';

  @override
  String get audioWavDesc => '離線解碼一段錄音，或把報文匯出成音訊檔案';

  @override
  String get audioWavPath => '檔案路徑';

  @override
  String get audioWavDecodeAction => '解碼此 WAV';

  @override
  String get audioWavExportAction => '匯出此報文';

  @override
  String get audioWavTnC2 => '待匯出報文 (TNC2)';

  @override
  String get audioWavNone => '未解出報文（可能不是 AFSK 1200 錄音）';

  @override
  String audioWavFound(int n) {
    return '解出 $n 條報文';
  }

  @override
  String audioWavWritten(String path) {
    return '已寫入 $path';
  }

  @override
  String audioWavFailed(String err) {
    return '檔案讀寫失敗：$err';
  }

  @override
  String connTncConnected(String arg) {
    return 'TNC 已連線 · $arg';
  }

  @override
  String connTncPositionSent(String arg) {
    return 'TNC 已連線 · 位置已傳送 ($arg)';
  }

  @override
  String connRetryTnc(int n) {
    return 'TNC 連線失敗 · ${n}s 後重試…';
  }

  @override
  String connRetryTncDetail(String e, int n) {
    return 'TNC 連線失敗（$e）· ${n}s 後重試…';
  }

  @override
  String connTncLinkLost(int n) {
    return 'TNC 鏈路中斷 · $n秒後自動重連…';
  }

  @override
  String get tncErrNoDevice => '未綁定 TNC 裝置';

  @override
  String get tncErrUnsupported => '目前平台不支援';

  @override
  String get tncErrNotConnected => '鏈路未連線';

  @override
  String get tncErrOpenRead => '無法開啟裝置（讀）';

  @override
  String get tncErrOpenWrite => '無法開啟裝置（寫）—— Windows 的 COM 埠是獨佔裝置，檢查是否被其他軟體佔用';

  @override
  String get tncErrBadFormat => '報文格式不合法';

  @override
  String get tncErrFrameTooLong => '幀長超出上限';

  @override
  String get tncErrTimeout => '連線逾時';

  @override
  String get translateMyLang => '我的語言';

  @override
  String get translateMyLangHint => '對方傳來的訊息翻成它';

  @override
  String get translatePeerLang => '對方的語言';

  @override
  String get translatePeerUnknownHint => '收到對方訊息後由翻譯介面自動識別';

  @override
  String get translateLearned => '已自動識別';

  @override
  String get translatePeerUnknown => '還不知道對方使用什麼語言 · 先在翻譯設定裡指定，或收幾條對方訊息後會自動識別';

  @override
  String get translateSideIncoming => '對方傳來';

  @override
  String get translateSideOutgoing => '我發出';

  @override
  String get translateToMeTag => '譯給我看';

  @override
  String get translateToPeerTag => '對方將讀到';

  @override
  String get translateContrast => '對照顯示原文與譯文';

  @override
  String get translateContrastTip => '關閉後只顯示譯文（原文仍可透過長按查看）';

  @override
  String get translateProviderFree => '免費介面（無需密鑰）';

  @override
  String get translateProviderFreeDesc => '開箱即用 · 使用公開端點，可能被限流或不穩定';

  @override
  String translateFreeFailed(String e) {
    return '免費介面暫時無法使用（$e）· 可在設定裡改用 Google / 百度 / 自訂介面';
  }

  @override
  String get translateProviderAuto => '自動（推薦）';

  @override
  String get translateProviderAutoDesc => '依次嘗試多個免密鑰介面，取第一個真正翻譯成功的結果';

  @override
  String get translateProviderGooglePublic => 'Google 公開端點（免密鑰）';

  @override
  String get translateProviderGooglePublicDesc => '品質較好，但可能被限流（實測會回傳 429）';

  @override
  String get translateProviderMyMemory => 'MyMemory（免密鑰）';

  @override
  String get translateProviderMyMemoryDesc => '官方免費介面，但本質是翻譯記憶庫：無匹配語料時會回傳原文';

  @override
  String get translateProviderLibre => 'LibreTranslate（可自建）';

  @override
  String get translateProviderLibreDesc => '開源、可自建最可靠；公共實例現已要求密鑰且常不支援中文';

  @override
  String get translateLibreUrl => '實例網址';

  @override
  String get translateLibreKey => '實例 API Key（公共實例需要，自建可留空）';

  @override
  String get translateUsedProvider => '本次實際使用';

  @override
  String get translateUntranslated => '介面沒有真正翻譯（回傳了原文）· 已自動嘗試下一個介面';

  @override
  String translateAutoAllFailed(String e) {
    return '所有免密鑰介面都無法使用（$e）· 建議在設定裡改用 Google / 百度密鑰或自建實例';
  }

  @override
  String get translateLangUnsupported => '該介面不支援翻譯成這一語言 · 可改用「自動」或其它介面';

  @override
  String get translateLangScopeNote =>
      '各介面支援的語種範圍不同（例如百度標準版支援印尼語 id，但並非所有方向都支援）· 遇到不支援時會提示改用自動或其它介面';

  @override
  String get langNameZh => '簡體中文';

  @override
  String get langNameZhTw => '繁體中文';

  @override
  String get langNameEn => '英語';

  @override
  String get langNameJa => '日語';

  @override
  String get langNameKo => '韓語';

  @override
  String get langNameEs => '西班牙語';

  @override
  String get langNameFr => '法語';

  @override
  String get langNameDe => '德語';

  @override
  String get langNameRu => '俄語';

  @override
  String get langNamePt => '葡萄牙語';

  @override
  String get langNameIt => '義大利語';

  @override
  String get langNameId => '印尼語';

  @override
  String get langNameTh => '泰語';

  @override
  String get langNameVi => '越南語';

  @override
  String get langNameAr => '阿拉伯語';

  @override
  String get translateOutgoing => '傳送前翻譯成對方的語言';

  @override
  String get translateOutgoingTip => '開啟後按傳送會先把內容譯成對方的語言再發出；請確認對方能讀懂該語言';

  @override
  String get translateInput => '翻譯輸入內容';

  @override
  String translateOutPreview(String text) {
    return '將傳送：$text';
  }

  @override
  String translateOutPreviewHint(String lang) {
    return '已譯為 $lang · 點傳送即按此發出';
  }

  @override
  String get translateOutCancel => '取消翻譯';

  @override
  String get translateOutNeedPeer => '還不知道對方使用什麼語言 · 先在對話翻譯設定裡指定';

  @override
  String translateSentAs(String text) {
    return '已按對方語言發出：$text';
  }

  @override
  String translateTooLongAfter(int n) {
    return '譯文超出長度上限（$n 字元），未傳送';
  }

  @override
  String get dateToday => '今天';

  @override
  String get dateYesterday => '昨天';

  @override
  String dateDividerFull(int y, int m, int d, String w) {
    return '$y年$m月$d日 $w';
  }

  @override
  String dateWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': '週一',
      '2': '週二',
      '3': '週三',
      '4': '週四',
      '5': '週五',
      '6': '週六',
      '7': '週日',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get translate => '翻譯';

  @override
  String get translateText => '翻譯文字';

  @override
  String get translateSettings => '翻譯設定';

  @override
  String get translateSettingsSubtitle => '翻譯介面、語言與自動翻譯';

  @override
  String get translateProvider => '翻譯介面';

  @override
  String get translateProviderGoogle => 'Google 翻譯';

  @override
  String get translateProviderBaidu => '百度翻譯';

  @override
  String get translateProviderCustom => '自訂';

  @override
  String get translateGoogleKey => 'Google API Key';

  @override
  String get translateGoogleKeyTip =>
      'Google Cloud Translation v2 的 API Key，需自行到 Google Cloud 主控台申請';

  @override
  String get translateBaiduAppId => '百度 App ID';

  @override
  String get translateBaiduKey => '百度密鑰';

  @override
  String get translateBaiduTip => '在百度翻譯開放平台申請「通用文本翻譯」，密鑰只保存在本機';

  @override
  String get translateCustomUrl => '介面網址';

  @override
  String get translateCustomMethod => '請求方式';

  @override
  String get translateCustomHeaders => '請求標頭 (JSON)';

  @override
  String get translateCustomBody => '請求主體範本';

  @override
  String translateCustomBodyTip(String text, String from, String to) {
    return '可用佔位符：$text 原文、$from 來源語言、$to 目標語言。選擇 GET 時忽略此項';
  }

  @override
  String get translateCustomResultPath => '結果欄位路徑';

  @override
  String get translateCustomResultPathTip =>
      '用點號表示層級，陣列用序號，如 data.translations.0.translatedText';

  @override
  String get translateTest => '測試翻譯';

  @override
  String translateTestOk(String text) {
    return '介面可用：$text';
  }

  @override
  String get translateNeedConfig => '請先填寫翻譯介面設定';

  @override
  String translateFailed(String e) {
    return '翻譯失敗：$e';
  }

  @override
  String get translateTargetLang => '翻譯為';

  @override
  String get translateSourceLang => '原文語言';

  @override
  String get translateAuto => '自動翻譯收到的訊息';

  @override
  String get translateAutoTip => '僅對本對話生效；只翻譯對方傳來的訊息';

  @override
  String get translateShowOriginal => '顯示原文';

  @override
  String get translateShowTranslation => '顯示譯文';

  @override
  String get translateRetry => '重新翻譯';

  @override
  String get translateTranslating => '正在翻譯…';

  @override
  String get translateCopyOriginal => '複製原文';

  @override
  String get translateCopyResult => '複製譯文';

  @override
  String get translateLangAuto => '自動偵測';

  @override
  String get translateSameLang => '譯文與原文相同 · 可能無需翻譯，或該介面未能翻譯';

  @override
  String get translateNotNeeded => '該內容無需翻譯（數字 / 符號 / 呼號）';

  @override
  String translateBubbleCount(int n) {
    return '已翻譯 $n 條';
  }

  @override
  String get translatePrivacyNote => '翻譯會把訊息文字傳送到你選擇的第三方介面，請自行評估隱私';

  @override
  String get notifTncConnected => 'TNC 已連線';

  @override
  String get notifTncDisconnected => 'TNC 未連線';

  @override
  String get dataSourceTitle => '資料來源';

  @override
  String get dataSourceSubtitle => '報文從哪裡來';

  @override
  String get dataSourceAprsIs => 'APRS-IS';

  @override
  String get dataSourceAprsIsDesc => '透過網際網路接入全球 APRS 網路';

  @override
  String get dataSourceTnc => 'TNC';

  @override
  String get dataSourceTncDesc => '透過藍牙或串列的 TNC 與電台直接收發';

  @override
  String get dataSourceSwitchHint => '切換資料來源會中斷目前連線';

  @override
  String get honorResetRow => '清除已閱讀榮譽';

  @override
  String get honorResetTitle => '清除已閱讀榮譽？';

  @override
  String get honorResetConfirm => '清空「已閱讀」記錄，下次進入會把目前擁有的榮譽重新展示一遍。';

  @override
  String get honorResetButton => '清除';

  @override
  String get honorResetDone => '已閱讀榮譽已清除';

  @override
  String get heatLevel => '熱力圖檔位';

  @override
  String get heatLevelLow => '弱';

  @override
  String get heatLevelMid => '中';

  @override
  String get heatLevelHigh => '強';

  @override
  String get mapLabelsAlways => '永遠顯示地圖標籤';

  @override
  String get mapRecent => '只顯示最近';

  @override
  String get mapLabelsAlwaysDesc => '無論台站多少、縮放多小，都在地圖上顯示每個台站的呼號標籤。';

  @override
  String get startFromFavorites => '從收藏臺站開始';

  @override
  String get boxConnectAction => '連接盒子';

  @override
  String get boxLinkUnsupported => '目前平台暫不支援盒子鏈路（需要藍牙或 USB 序列埠）';

  @override
  String get boxNoDevicePaired => '找不到裝置 · 先到系統藍牙設定裡配對盒子，或插上 USB 序列埠線（OTG）';

  @override
  String get dataNoticeTitle => '資料與網路使用告知';

  @override
  String get dataNoticeBody =>
      '連接第三方 APRS 伺服器是您自己的選擇。本軟體不提供、不營運、也不推薦任何伺服器位址。\n\n連接後，您的呼號、位置、訊息等內容會經該伺服器與 APRS-IS 網路傳輸，可能被他人接收、存儲或公開存檔；APRS 是明文的，請勿發送國家秘密、商業秘密、個人隱私或敏感位置資訊。\n\n請自行確認所連接的伺服器以及您的使用行為合法合規，並自行承擔因資料出境、個人資料處理、無線電管理等產生的責任。我們不營運任何伺服器，與任何第三方伺服器之間也不存在隸屬、代理或合作關係。\n\n點擊「同意並連線」表示您已閱讀、理解並接受上述內容（詳見《使用者條款》第 2.4、2.5、4.8 條）。';

  @override
  String get dataNoticeAccept => '同意並連線';

  @override
  String get dataNoticeDecline => '暫不連線';

  @override
  String get blTitle => '本裝置已被限制使用';

  @override
  String get agentAuthTitle => '智慧體需要授權';

  @override
  String get agentAuthBody =>
      '智慧體不對一般使用者開放。請下載並填寫承諾書，寄到下方信箱；審核通過後，你的呼號會被加入授權名單，軟體會從官網自動取得。';

  @override
  String get agentAuthCallLabel => '本機呼號';

  @override
  String get agentAuthStep1Title => '下載承諾書';

  @override
  String get agentAuthStep1Desc => '點下方「下載承諾書」，用瀏覽器開啟官方承諾書全文。';

  @override
  String get agentAuthStep2Title => '填寫並寄送';

  @override
  String get agentAuthStep2Desc => '如實填寫承諾書後，把郵件寄到：';

  @override
  String get agentAuthStep3Title => '等待審核並重新檢查';

  @override
  String get agentAuthStep3Desc => '審核通過後點「重新檢查」即可啟用；名單與封禁名單同一套架構，從官網取得。';

  @override
  String get agentAuthDownload => '下載承諾書';

  @override
  String get agentAuthEmail => '用郵件寄送';

  @override
  String get agentAuthMailTo => '申請信箱：';

  @override
  String get agentAuthMailSubject => '智慧體授權申請';

  @override
  String get agentAuthMailBody =>
      '你好，我申請使用 APRSLocus 智慧體功能，並已依承諾書內容如實填寫、承諾遵守相關約定。我的呼號如下：';

  @override
  String get agentAuthRecheck => '重新檢查授權';

  @override
  String get agentAuthChecking => '檢查中…';

  @override
  String get agentAuthBack => '暫不啟用';

  @override
  String get agentAuthGranted => '已獲授權，智慧體已啟用';

  @override
  String get agentAuthStillPending => '暫未查到授權，可能仍在審核中';

  @override
  String get agentAuthHint => '智慧體功能需要授權後才能使用，本機呼號不在授權名單中。';

  @override
  String get blBody =>
      '依《使用者條款》第 8.2 條，我們有權限制、暫停或終止違反條款者的使用。本裝置（呼號或安裝識別碼）已被列入限制名單，因此無法繼續使用本軟體。';

  @override
  String get blReason => '原因';

  @override
  String get blMatched => '命中項';

  @override
  String get blId => '本機安裝識別碼';

  @override
  String get blContact =>
      '如果你認為這是誤判，請透過 GitHub 倉庫提交 Issue，並附上上面的安裝識別碼 —— 那是我們核對時的唯㇐依據。';

  @override
  String get blRetry => '重新檢查';

  @override
  String get blChecking => '檢查中…';

  @override
  String get donateNotice =>
      '贊賞完全出於自願：不換取任何功能、優先支援或服務承諾，且不予退還；未成年人請在監護人同意後再進行。';

  @override
  String get boxDeviceTitle => 'APRSlocusBOX';

  @override
  String get boxDeviceDesc => '小盒子：連上後用手機改設定、餵位置、發信標';

  @override
  String get boxBindTitle => '盒子連線';

  @override
  String get boxModeTip =>
      '盒子的「鏈路模式」要先設成 bt 或 both，藍牙才能用；wifi 模式下請用 USB 串列埠連。link 與 bt 改完要重啟盒子才生效。';

  @override
  String get boxBtLinkWarn =>
      '盒子現在是 link = wifi：藍牙管理用不了 —— 改成 bt/both 並重啟盒子，或者插 USB 串列埠';

  @override
  String get boxBaud => '串列埠線速（USB / 桌面）';

  @override
  String get boxStatTitle => '盒子狀態';

  @override
  String get boxStatLinkMode => '鏈路模式';

  @override
  String get boxStatBeacon => '自動信標';

  @override
  String get boxStatHost => 'APRS-IS 伺服器';

  @override
  String get boxStatGps => 'GPS 波特率';

  @override
  String get boxStatEvents => '事件計數';

  @override
  String get boxLastEvent => '最近事件';

  @override
  String get boxNoEventYet => '還沒有事件';

  @override
  String get boxModeTitle => '頁面模式';

  @override
  String get boxModeHint =>
      '自動識別會依盒子設定選擇；AI Passport 卡片模式顯示卡片專項設定，通用模式保留 APRS-IS / 信標 / 電台設定。';

  @override
  String get boxModeLabel => '模式';

  @override
  String get boxModeAuto => '自動識別';

  @override
  String get boxModeCard => 'AI Passport 卡片模式';

  @override
  String get boxModeGeneric => '通用模式';

  @override
  String get boxModeCurrent => '目前模式';

  @override
  String get boxAiDesc => 'AI Passport 卡片：手機推送資料，螢幕顯示雷達、位置與台站';

  @override
  String get boxAiSettingsTitle => 'AI Passport 專項設定';

  @override
  String get boxAiSettingsHint => '設定儲存在卡片上；點一項修改，儲存後立即生效。';

  @override
  String get boxAiName => '裝置名稱';

  @override
  String get boxAiSsid => 'SSID';

  @override
  String get boxAiBright => '螢幕亮度（20–100）';

  @override
  String get boxAiDim => '自動變暗（秒，0=關）';

  @override
  String get boxAiDimPct => '變暗亮度（0–40）';

  @override
  String get boxAiSleep => '自動熄屏（秒，0=關）';

  @override
  String get boxAiBeep => '按鍵提示音';

  @override
  String get boxAiBeepVol => '提示音音量（0–100）';

  @override
  String get boxAiPageNear => '顯示附近頁';

  @override
  String get boxAiPageEvt => '顯示事件頁';

  @override
  String get boxAiBle => '藍牙';

  @override
  String get boxAiRadar => '雷達量程（km，0=自動）';

  @override
  String get boxAiRadarTip => '0 = 依最遠台站自動選檔；1–500 = 固定公里數，超出的台站貼在羅盤邊緣。';

  @override
  String get boxAiRadarInvalid => '請輸入 0–500 的整數（0 = 自動）';

  @override
  String get boxCfgTitle => '盒子設定';

  @override
  String get boxCfgSubtitle => '鍵名與盒子文件逐字一致，點一項即可修改';

  @override
  String get boxCfgRead => '讀取設定';

  @override
  String get boxCfgEmpty => '還沒讀到設定 —— 先連線，再點「讀取設定」';

  @override
  String get boxCfgRebootHint => 'link 與 bt 是開機設定：改完必須重啟盒子才生效';

  @override
  String get boxCfgSent => '已傳送到盒子';

  @override
  String get boxCfgEditTitle => '修改設定項';

  @override
  String get boxCfgEditHint => '會傳送 CFG 鍵=值；留空表示清空該值';

  @override
  String get boxCfgMasked => '密碼不回顯：留空表示不改，只有填了新值才會寫入';

  @override
  String get boxCfgNoChange => '未修改（密碼不回顯）';

  @override
  String get boxFeedTitle => '把位置餵給盒子';

  @override
  String get boxFeedSubtitle => '盒子沒有 GPS 時用它；餵進去的位置 60 秒內有效';

  @override
  String get boxFeedAuto => '自動餵位置（30 秒一次）';

  @override
  String get boxFeedSend => '傳送目前位置';

  @override
  String get boxFeedStop => '停止餵位置';

  @override
  String get boxFeedNoFix => '手機還沒有定位 —— 先在首頁取得定位';

  @override
  String get boxActTitle => '盒子動作';

  @override
  String get boxActBeacon => '立即信標';

  @override
  String get boxActStatus => '狀態報文';

  @override
  String get boxActNet => '重連 APRS-IS';

  @override
  String get boxActClear => '清空台站';

  @override
  String get boxActTest => '格式自檢';

  @override
  String get boxActReboot => '重啟盒子';

  @override
  String get boxPushTitle => '手機狀態給盒子';

  @override
  String get boxPushStatus => '推送即時狀態（心率 / 速度 / 倒計時 / 里程 / 附近台站）';

  @override
  String get boxPushHint => '盒子 PHONE 頁顯示這些；只寫盒子螢幕，不上射頻。與「餵位置」是兩件事。';

  @override
  String get boxPassHint =>
      '盒子的 APRS-IS passcode 是 -1（**只收不發**）：要發射就在下面把 `pass` 改成你的 passcode —— 注意要**基礎呼號**（不含 -SSID）的那個';

  @override
  String get boxEvtTitle => '盒子事件';

  @override
  String get dataSourcePkwdwpl => '航點（Kenwood / Yaesu）';

  @override
  String get dataSourcePkwdwplDesc =>
      '用藍牙/串列埠讀取電台輸出的航點語句：Kenwood \$PKWDWPL 或 Yaesu \$GPWPL（只收不發）';

  @override
  String get dataSourcePkwdwplHint =>
      '航點 是**唯讀**鏈路：能收台站、不參與發射（發射請用 APRS-IS / TNC / 音訊）';

  @override
  String connConnectingPkwdwpl(String arg) {
    return '正在連線 航點（$arg）…';
  }

  @override
  String connPkwdwplConnected(String arg) {
    return '航點 已連線 · $arg';
  }

  @override
  String get pkwdwplDeviceTitle => '航點 裝置';

  @override
  String get pkwdwplDeviceDesc => '綁定電台連接埠 · 檢視航點接收狀態';

  @override
  String get k10DeviceTitle => '泉盛 UV-K10 Pro';

  @override
  String get k10DeviceDesc => 'UV-K10 Pro：藍牙接收與 USB / 藍牙設定';

  @override
  String get k10WaitingDesc => '已啟用 · 等待連接電台';

  @override
  String get k10Unsupported =>
      'K10 Pro 支援 Android 藍牙及 Android、Linux、Windows USB 設定';

  @override
  String get k10BindTitle => '電台連接';

  @override
  String get k10BindSubtitle => '先在電台選單裡開啟 APRS 與藍牙，再掃描並選擇裝置';

  @override
  String get k10Hint =>
      '連接後，電台收到的 APRS 電台會自動出現在地圖上；長期沒有資料時，確認目前頻道有 APRS 流量，並在下方日誌查看原始幀。';

  @override
  String get k10StatTitle => '接收統計';

  @override
  String get k10Frames => '已收報文';

  @override
  String get k10LastRx => '最近接收';

  @override
  String get k10RxBytes => '接收位元組';

  @override
  String get k10LastFrame => '最近一則報文';

  @override
  String get k10NoFrame => '尚未收到 APRS 報文';

  @override
  String get k10LogEmpty => '暫無 K10 日誌';

  @override
  String get k10AprsSettings => '電台 APRS 設定';

  @override
  String get k10AprsModeHint => '連線後，點選「讀取電台」載入目前的 APRS 設定。';

  @override
  String get k10AprsConnect => '先在裝置頁連線電台。';

  @override
  String get k10AprsRead => '讀取電台';

  @override
  String get k10AprsWrite => '儲存至電台';

  @override
  String get k10AprsWorking => '電台正在處理上一項操作。';

  @override
  String get k10AprsCommError => '電台未回傳有效回應。請檢查連線後重新讀取。';

  @override
  String get k10AprsUnsupportedFirmware => '目前的電台韌體或參數版本尚未支援。';

  @override
  String get k10AprsReadOnlyFirmware => '目前韌體支援讀取 APRS 設定。';

  @override
  String get k10AprsProtected => '電台已啟用寫頻密碼，請使用支援驗證的寫頻軟體。';

  @override
  String get k10AprsEmpty => '電台回傳的 APRS 設定為空。請確認已連線至目標電台，再讀取一次。';

  @override
  String get k10AprsConflict => '電台或設定已變更。請重新讀取後再編輯。';

  @override
  String get k10AprsUncertain => '部分變更可能已寫入。請先重新讀取電台確認。';

  @override
  String k10AprsInvalid(String field) {
    return '請檢查「$field」的輸入。';
  }

  @override
  String get k10AprsSaved => '已儲存並讀回驗證。按機身 EXIT 返回主畫面以套用設定。';

  @override
  String get k10AprsWriteAndReboot => '儲存並重新啟動';

  @override
  String get k10AprsRebootHint =>
      '讀回驗證通過後，APP 會要求電台重新啟動以套用設定，目前連線會中斷。若選擇手機位置，請在重新連線後同步定位。';

  @override
  String get k10AprsRebootSent => '已驗證儲存結果並傳送重新啟動指令。請等待電台返回主畫面。';

  @override
  String get k10AprsRebootUnconfirmed => '設定已儲存。重新啟動指令的傳送未獲確認，請手動重新啟動電台以套用設定。';

  @override
  String get k10UsbHint => '使用機身 USB 資料線並進入 USB 寫頻。USB 可讀寫設定，即時 APRS 收包使用藍牙。';

  @override
  String get k10HistoryTitle => '電台 APRS 歷史';

  @override
  String get k10HistoryInbox => '收件匣';

  @override
  String get k10HistoryOutbox => '寄件匣';

  @override
  String get k10HistoryReports => '信標與報告';

  @override
  String get k10HistoryAuto => '連線後自動補錄';

  @override
  String get k10HistoryAutoPaused => '藍牙讀取失敗，自動補錄已暫停。手動讀取成功後會恢復自動補錄。';

  @override
  String get k10HistoryMinutes => '最近 15 分鐘';

  @override
  String k10HistoryHours(int hours) {
    return '最近 $hours 小時';
  }

  @override
  String get k10HistoryEmpty => '目前沒有本機歷史記錄。';

  @override
  String get k10HistoryNoTime => '機身時間未知';

  @override
  String get k10HistoryLocal => '手動讀取目前分類。記錄儲存在本機。';

  @override
  String get k10HistoryFirmware => '機身歷史讀取支援中文 8.01.49 起的 8.01 系列及英文 8.02 系列。';

  @override
  String get k10HistoryFailed => '讀取或儲存歷史失敗。確認電台處於對應寫頻模式後再試。';

  @override
  String get k10ChannelAprs => '儲存信道的 APRS 設定';

  @override
  String get k10ChannelNumber => '機身信道編號（1–999）';

  @override
  String get k10ChannelRx => '本信道接收 APRS';

  @override
  String get k10ChannelPtt => 'PTT 信標（BOT 按下 / EOT 放開）';

  @override
  String get k10ChannelTxPreset => 'APRS 發射信道';

  @override
  String k10ChannelCorresponding(String channel) {
    return '對應信道 $channel';
  }

  @override
  String get k10ChannelCurrent => '目前信道';

  @override
  String get k10AprsFinishDraft => '目前只能編輯一組設定。請儲存目前的修改，或將修改項目恢復原值。';

  @override
  String get k10ChannelEmpty => '這個儲存信道是空的。請輸入已儲存的機身信道編號。';

  @override
  String get k10UsbLineCodingFailed =>
      '無法設定 K10 Pro 的 USB 序列埠。請確認電台已進入 USB 寫頻模式，再重新連線。';

  @override
  String get k10AprsBeacon => '信標設定';

  @override
  String get k10AprsFormat => '信標格式';

  @override
  String get k10AprsSource => '信標位置來源';

  @override
  String get k10AprsNormalFormat => '一般 APRS';

  @override
  String get k10AprsRadioGps => '電台 GPS';

  @override
  String get k10AprsFixed => '固定信標位置';

  @override
  String get k10AprsPositionFieldsHint =>
      '以下經緯度與海拔來自電台儲存的固定信標設定，不是機身 GPS 即時讀數。選擇電台 GPS 或手機位置不會自動更新這些欄位；空白表示固定欄位未設定或無效。';

  @override
  String get k10AprsAppPosition => 'APP 目前有效定位';

  @override
  String get k10AprsFillFixedPosition => '以 APP 目前位置填入固定信標';

  @override
  String get k10AprsFillFixedHint =>
      '只填入草稿，不變更位置來源，不發射也不儲存。固定信標請選「固定信標位置」後儲存；手機位置請選對應來源、儲存後再同步。';

  @override
  String get k10AprsPhone => '手機位置';

  @override
  String get k10AprsPhoneHint => '先儲存手機位置來源，再同步 APRSLocus 目前位置。電台重啟後需重新同步。';

  @override
  String get k10AprsSyncPosition => '同步目前位置';

  @override
  String get k10AprsPositionSynced => '目前位置已同步至電台。';

  @override
  String get k10AprsNoFix => 'APRSLocus 尚無有效定位。';

  @override
  String get k10AprsGap => '最短信標間隔';

  @override
  String get k10AprsInterval => '定時信標週期';

  @override
  String get k10AprsIntervalHint => '0–7200 秒，0 為關閉定時信標';

  @override
  String get k10AprsSymbol => '電台圖示編號';

  @override
  String get k10AprsSidetone => '發包側音';

  @override
  String get k10AprsDestinationSsid => '目的 SSID';

  @override
  String get k10AprsComment => '信標備註';

  @override
  String get k10AprsMessageId => '簡訊序號';

  @override
  String get k10AprsAutoReply => '自動回覆';

  @override
  String get k10AprsReplyDelay => '自動回覆延遲';

  @override
  String get k10AprsReplyText => '自動回覆內容';

  @override
  String get k10AprsFilter => '電台接收篩選';

  @override
  String get k10AprsPresets => 'APRS 預設頻率與發射參數';

  @override
  String get k10AprsPreset => '預設頻率';

  @override
  String get k10AprsBandwidth => '預設頻寬';

  @override
  String get k10AprsPower => '預設功率';

  @override
  String get k10AprsLow => '低功率';

  @override
  String get k10AprsHigh => '高功率';

  @override
  String get k10AprsPreamble => '發包前導';

  @override
  String get k10AprsTone => '發送亞音類型';

  @override
  String get k10AprsToneValue => '發送亞音值';

  @override
  String get k10AprsOff => '關閉';

  @override
  String get k10AprsItem => '項目';

  @override
  String get k10TxTitle => '藍牙 APRS 發射';

  @override
  String get k10TxAuto => '自動發射信標';

  @override
  String get k10TxHint =>
      '信標使用手機目前位置。自動發射沿用應用程式的回報間隔，至少間隔 30 秒，藍牙中斷後關閉。發射使用電台目前設定，請先確認頻率。';

  @override
  String get k10TxNativeTimer => '若要由手機自動發射，請先將電台的定時信標週期設為 0 並儲存，避免重複發射。';

  @override
  String get k10TxInvalid => '請檢查呼號、位置或封包長度。簡訊限 67 個可列印 ASCII 字元，不含左大括號。';

  @override
  String get k10TxAccepted => '電台已接受發射請求，尚未確認空中接收。';

  @override
  String get k10TxRejected => '電台拒絕發射。請檢查發射頻道、電量和機身設定。';

  @override
  String get k10TxUncertain => '本次發射未收到電台應答。簡訊的送達狀態以對方回執為準。';

  @override
  String get k10TxCancelled => '發射已取消。';

  @override
  String get pkwdwplBindTitle => '裝置綁定與狀態';

  @override
  String get pkwdwplBindSubtitle => '選擇輸出航點語句（\$PKWDWPL / \$GPWPL）的串列埠 / 藍牙埠';

  @override
  String get pkwdwplRxOnly => '只收不發';

  @override
  String get pkwdwplReadOnly => '唯讀接收中 · 本機不會發射任何報文';

  @override
  String get deviceConflictTitle => '兩條鏈路綁定了同一臺裝置';

  @override
  String get deviceConflictDesc =>
      'TNC 與 航點 指向同一臺裝置時，接收到的資料會被兩條鏈路瓜分 —— 表現是「能發不能收」（發送正常、收不到報文）。請給其中一條換一臺裝置。TNC 優先：航點 會拒絕連線。';

  @override
  String get deviceInUseByTnc => '已被 TNC 使用，不能重複綁定';

  @override
  String get deviceInUseByPkwdwpl => '已被 航點 使用，不能重複綁定';

  @override
  String rxOnlyBanner(String arg) {
    return '$arg 已連線 · 僅接收（目前發射來源未連線）';
  }

  @override
  String get pkwdwplTip =>
      '在電台選單裡把 PC / GPS 埠的輸出格式設為 \"\$PKWDWPL\"（Kenwood）或 \"\$GPWPL\"（Yaesu，一般 4800 8N1）；這條鏈路唯讀，不會發射任何報文';

  @override
  String get pkwdwplStrictChecksum => '嚴格校驗和（不符即丟棄）';

  @override
  String get pkwdwplStrictChecksumTip =>
      '預設關閉：驗證不符時只標註並記日誌，不丟句子 —— 本機線纜上的不符多半是韌體格式與手冊有出入，整條丟棄會讓介面「什麼都不顯示」，反而更難排查';

  @override
  String get pkwdwplErrReadOnly => '唯讀鏈路，不能發射';

  @override
  String get pkwdwplStatTitle => '航點接收';

  @override
  String pkwdwplStats(String rx) {
    return '已收航點 $rx 條';
  }

  @override
  String get pkwdwplStatRejected => '丟棄/無效語句';

  @override
  String get pkwdwplStatMismatch => '校驗和不符';

  @override
  String get pkwdwplStatIgnored => '其它 NMEA 語句（已忽略）';

  @override
  String get pkwdwplLogEmpty => '暫無 航點 日誌';

  @override
  String get tncBindTitle => '藍牙 TNC';

  @override
  String get tncBindSubtitle => '綁定並連接電台端的 TNC';

  @override
  String get tncFraming => '鏈路幀格式';

  @override
  String get tncFramingKiss => '標準 KISS';

  @override
  String get tncFramingAx25 => 'AX.25 HDLC 原始幀';

  @override
  String get tncFramingUvK10 => '泉盛 K10 Pro（BLE 讀取）';

  @override
  String get tncFramingUvK10Tip =>
      '泉盛 UV-K10 Pro 的 BLE 資料是 AB CD … DC BA 自訂幀，不是 KISS；目前只讀取 APRS 資料，不做發送。綁定裝置名稱含 K10 時會自動切換。';

  @override
  String get tncFramingTip =>
      '八重洲 DATA/PACKET 等輸出 0x7E 原始幀時選 AX.25；KISS 參數不會下發。';

  @override
  String get tncFramingRawHint => '原始幀模式：發射時序由電台自身控制，KISS 參數與 RETURN 已停用。';

  @override
  String get tncFramingChanged => '幀格式已切換，重新連線後生效';

  @override
  String get tncInitRawTip => '原始幀模式通常不需要初始化字串；只有電台要求先進入 DATA/PACKET 模式時才填。';

  @override
  String get tncBoundDevice => '已綁定裝置';

  @override
  String get tncNotBound => '未綁定裝置';

  @override
  String get tncScanPaired => '掃描裝置（藍牙已配對 + USB 串列）';

  @override
  String get tncNoPaired => '找不到裝置 · 請先在系統藍牙設定裡配對 TNC，或插上 USB 串列線（OTG）';

  @override
  String get tncUnbind => '解除綁定';

  @override
  String get tncConnectAction => '連接 TNC';

  @override
  String get tncRestart => '重啟鏈路';

  @override
  String get tncSupportedNo => '目前平台暫不支援 TNC 鏈路';

  @override
  String get tncNeedPermission => '需要藍牙權限（掃描藍牙裝置用）；只用 USB 串列可忽略，插線時系統會單獨彈出授權';

  @override
  String get tncOpenFailedHint => '開啟裝置失敗 · Windows 的 COM 埠是獨佔裝置，請確認沒有被其他軟體佔用';

  @override
  String tncStats(String rx, String tx) {
    return '收 $rx 幀 · 發 $tx 幀';
  }

  @override
  String get tncLog => '鏈路日誌';

  @override
  String get tncLogEmpty => '暫無日誌';

  @override
  String get kissParamsTitle => 'KISS 參數';

  @override
  String get kissParamsSubtitle => '直接下發到 TNC 的鏈路層參數';

  @override
  String get kissTxDelay => '發射延時 (ms)';

  @override
  String get kissTxDelayTip => 'KISS TXDELAY，單位 10ms。發射前留給自己 PTT 建立的時間';

  @override
  String get kissTxTail => '發射尾音 (ms)';

  @override
  String get kissTxTailTip => 'KISS TXTAIL，單位 10ms。某些電台需要尾部保持才能收全';

  @override
  String get kissPersistence => '持續度 P';

  @override
  String get kissPersistenceTip => 'KISS PERSISTENCE，0-255。越小越禮讓，共用信道時能減少碰撞';

  @override
  String get kissSlotTime => '時隙 (ms)';

  @override
  String get kissSlotTimeTip => 'KISS SLOTTIME，單位 10ms。與持續度共同決定信道競爭節奏';

  @override
  String get kissFullDuplex => '全雙工';

  @override
  String get kissFullDuplexTip => 'KISS FULLDUPLEX，一般電台必須關閉（同時收發會互相干擾）';

  @override
  String get kissChannel => '信道 / KISS 埠';

  @override
  String get kissChannelTip => '多信道 TNC 才有多埠，單信道電台保持 0';

  @override
  String get kissMaxFrame => '幀長上限 (位元組)';

  @override
  String get kissMaxFrameTip => '超過此長度的報文不會發出（1200bd 下 AX.25 單幀約 330 位元組）';

  @override
  String get kissHardwareCmd => '廠商命令碼';

  @override
  String get kissHardwareVal => '參數值';

  @override
  String get kissHardwareTip => 'KISS SETHARDWARE (0x06)，廠商自訂；-1 表示不下發';

  @override
  String get kissApplyParams => '下發參數';

  @override
  String get kissParamsSent => 'KISS 參數已下發';

  @override
  String get kissBackToCommand => '回到 TNC 命令模式';

  @override
  String get kissBackToCommandTip =>
      '發送 RETURN (0x0F)。多數 KISS TNC 會就此停止轉發，需重啟鏈路才恢復';

  @override
  String get rfToCall => 'ToCall（目的呼號）';

  @override
  String get rfToCallTip =>
      '外部硬體/射頻報文頭裡的目的呼號。預設 APALOC；依 TNC/電台要求填，例如 APRS、APDW15。APRS-IS 仍使用 APALOC,TCPIP*。';

  @override
  String get kissRfPath => '射頻中繼路徑';

  @override
  String get kissRfPathTip => '射頻上使用的中繼，如 WIDE1-1,WIDE2-1；留空則不指定';

  @override
  String get kissRfBeacon => '允許射頻信標';

  @override
  String get kissRfBeaconTip => '打開後才會在射頻上定時發射位置。發射需以自己的呼號並在執照範圍內操作';

  @override
  String get kissAutoAck => '自動回覆 ACK';

  @override
  String get kissAutoAckTip => '關閉後不回覆收到的訊息回執，可減少射頻佔用';

  @override
  String get kissAutoReconnect => '斷開後自動重連';

  @override
  String get kissNeedConnected => '請先連接 TNC';

  @override
  String get tncSwitchOn => '已開啟';

  @override
  String get tncSwitchOff => '已關閉';

  @override
  String get connTncSourceHint => 'TNC 模式下不使用伺服器與過濾器，相關設定已停用';

  @override
  String get connectTncBar => '點「連接」建立 TNC 鏈路';

  @override
  String connectingToTnc(String name) {
    return '正在連接 TNC · $name';
  }

  @override
  String get tncMsgTitle => '射頻（TNC）模式';

  @override
  String get tncMsgDesc => '射頻信道是共享資源，訊息能力相應受限';

  @override
  String get tncGroupDisabled => '射頻模式不支援群聊廣播';

  @override
  String tncMsgLimitHint(String n) {
    return '單條限 $n 字元（APRS 訊息規範）';
  }

  @override
  String get tncMsgTooLong => '超出射頻模式單條訊息長度上限';

  @override
  String get licenseSection => '許可證宣告';

  @override
  String get licenseName => 'GNU GPL v3';

  @override
  String get licenseStatement =>
      '本軟體依據 GNU GPL v3 開源許可證釋出。你可以在遵守許可證條款的前提下執行、研究、修改和再分發本軟體；修改和再分發時須遵守 GPL v3 的相應義務。本軟體不附帶任何擔保。';

  @override
  String get licenseText => '檢視許可證';

  @override
  String get oobeAgreeTitle => '使用者協議與許可';

  @override
  String get oobeAgreeBody =>
      '歡迎使用 APRSlocus！在使用前，請閱讀並同意以下條款。請注意：APRS 資料是公開資訊，一旦傳送即代表其可能被全球 APRS 網路接收、儲存與轉發。';

  @override
  String get oobeAgreeCheck => '我已閱讀並同意《使用者協議》與 GPL-3.0 開源許可證';

  @override
  String get oobeAgreeNeed => '請先閱讀並勾選同意《使用者協議》';

  @override
  String get oobeDeclineExit => '不同意並離開';

  @override
  String get userAgreement => '使用者協議';

  @override
  String get beaconWarnTitle => '信標間隔過短';

  @override
  String get beaconWarnBody =>
      'APRS-IS 建議移動站信標間隔不低於 60 秒。過快的上報可能被視為濫用並導致伺服器斷開連線。是否仍要使用該間隔？';

  @override
  String get beaconWarnKeep => '仍然使用';

  @override
  String get beaconWarnFix => '改回 60 秒';

  @override
  String get features => '功能特性';

  @override
  String get openSource => '開源致謝';

  @override
  String get feedback => '使用者反饋';

  @override
  String get feedbackEntryDesc => '到倉庫提 Issue';

  @override
  String get openLinkFailed => '開啟連結失敗';

  @override
  String get officialWebsite => '官方網站';

  @override
  String get projectRepo => '專案倉庫';

  @override
  String get testMembers => '測試成員';

  @override
  String get aiSupport => 'AI 算力支援';

  @override
  String get copyAppInfo => '複製應用程式資訊';

  @override
  String get appInfoCopied => '已複製應用程式資訊';

  @override
  String get shareApp => '分享 APRSlocus';

  @override
  String get shareToSystem => '分享到系統';

  @override
  String get shareToSystemDesc => 'WeChat / QQ / 簡訊等';

  @override
  String get copyShareText => '複製分享文案';

  @override
  String get openDownload => '開啟下載頁';

  @override
  String get shareTextCopied => '分享文案已複製，可貼上傳送給好友';

  @override
  String get shareText =>
      'APRSlocus —— 業餘無線電 APRS 定位追蹤與地圖 📡\n即時臺站追蹤、訊息收發、信標上報，Android / Windows 全平台可用。\n官網：https://aprslocus.theez.top/\n下載：https://github.com/dariondong/APRSLocus/releases';

  @override
  String get enterCallsign => '請輸入你的呼號';

  @override
  String get enterValidCall => '請輸入有效呼號';

  @override
  String get stationSettings2 => '電臺設定';

  @override
  String get beaconSettings => '定位上報';

  @override
  String get displaySettings2 => '顯示設定';

  @override
  String get chatSettings2 => '聊天設定';

  @override
  String get dataSettings2 => '資料設定';

  @override
  String get advancedSettings2 => '高階設定';

  @override
  String get connectionSettings2 => '伺服器';

  @override
  String get myCallsign => '我的呼號';

  @override
  String get beaconEnabled => '自動上報';

  @override
  String get smartBeacon => '智慧信標(依速度分檔)';

  @override
  String get packetConsole => '資料包控制檯';

  @override
  String get rawMode => '原始模式';

  @override
  String get parsedMode => '解析模式';

  @override
  String get position => '位置';

  @override
  String get statusType => '狀態';

  @override
  String get objectType => '物件';

  @override
  String packetStats(Object ppm, Object rx, Object tx) {
    return '收 $rx · 發 $tx · $ppm/分';
  }

  @override
  String get searchPacket => '搜尋呼號、目的地或原始內容…';

  @override
  String get noMatchingPackets => '沒有符合的資料包';

  @override
  String get inject => '注入';

  @override
  String get manualInject => '手動注入 APRS 資料包';

  @override
  String get injected => '已注入資料包';

  @override
  String get clearedPackets => '已清除資料包';

  @override
  String get clearPackets => '清除資料包';

  @override
  String noPositionInfo(Object call) {
    return '$call 暫無位置資訊（資料包未含位置）';
  }

  @override
  String get copiedPacket => '已複製資料包';

  @override
  String get mapPickMode => '地圖選點模式';

  @override
  String get mapPickDesc => '點選地圖選擇我的位置';

  @override
  String foundStations(Object count, Object q) {
    return '找到 $count 臺符合「$q」';
  }

  @override
  String get tapMapHint => '點選地圖檢視臺站 · 雙指縮放';

  @override
  String myLocationPanel(Object call) {
    return '我的位置 · $call';
  }

  @override
  String get speedLabel => '速度';

  @override
  String get courseLabel => '航向';

  @override
  String get telemetryTitle => '速度 / 高度變化';

  @override
  String get range10m => '10 分鐘';

  @override
  String get range30m => '30 分鐘';

  @override
  String get range1h => '1 小時';

  @override
  String get range3h => '3 小時';

  @override
  String get rangeAll => '全部';

  @override
  String get beaconIntervalLabel => '上報間隔';

  @override
  String get beaconsSentLabel => '已上報';

  @override
  String get nextBeaconLabel => '下次上報';

  @override
  String positionBeacon(Object grid) {
    return '位置信標 · 網格 $grid';
  }

  @override
  String get manualBeacon => '手動上報';

  @override
  String get mapPickNow => '地圖選點';

  @override
  String pickedCoord(Object grid, Object lat, Object lng) {
    return '已在地圖選點 · $lat, $lng · 網格 $grid';
  }

  @override
  String onlineCount(Object count) {
    return '$count 線上';
  }

  @override
  String movingCount(Object count) {
    return '$count 移動';
  }

  @override
  String stationCount(Object count) {
    return '$count 臺站';
  }

  @override
  String get locateMe => '定位';

  @override
  String get layerFilter => '圖層篩選';

  @override
  String get showAll => '全部顯示';

  @override
  String get otherType => '其他';

  @override
  String zoomLevel(Object z) {
    return '縮放 $z';
  }

  @override
  String get datumGcj => 'GCJ-02';

  @override
  String get datumWgs => 'WGS-84';

  @override
  String distKm(Object d) {
    return '距離 ${d}km';
  }

  @override
  String get noStationInView => '該區域暫無臺站 · 點選顯示全部';

  @override
  String get noStationHelp => '該區域暫無臺站 · 點選檢視幫助';

  @override
  String get mapHelpTitle => '地圖幫助';

  @override
  String get mapHelpIntro => '目前視野內沒有臺站。可能原因：未連線 APRS-IS、接收範圍較小或附近暫無活躍臺站。';

  @override
  String get mapHelpMove => '拖動 / 縮放：單指拖動地圖，雙指或滾輪縮放';

  @override
  String get mapHelpStation => '檢視臺站：點選標記選中並居中，雙擊開啟詳情';

  @override
  String get mapHelpLayer => '圖層與底圖：右上角按鈕篩選臺站類型、切換地圖樣式';

  @override
  String get mapHelpLocate => '定位：點選右下角「定位到我」回到目前位置';

  @override
  String get mapHelpSearch => '搜尋：頂部搜尋框輸入呼號可快速定位臺站';

  @override
  String get allChangelog => '全部更新日誌';

  @override
  String get tapToView => '雙擊信標查看更多';

  @override
  String get beaconNow => '手動上報';

  @override
  String get meLabel => '我';

  @override
  String get mapZoomIn => '放大';

  @override
  String get mapZoomOut => '縮小';

  @override
  String get mapHome => '回到中心';

  @override
  String get mapLocate => '定位';

  @override
  String get mapLayers => '圖層';

  @override
  String get featureLiveMap => '線上地圖';

  @override
  String get featureLiveMapDesc => 'GCJ-02 座標，流暢的縮放與拖拽體驗';

  @override
  String get featureGps => 'GPS 定位';

  @override
  String get featureGpsDesc => '原生 Android 定位，無需 Google 服務';

  @override
  String get featureBeacon => '信標傳送';

  @override
  String get featureBeaconDesc => '自定義內容、頻率、符號，支援 APRS 標準格式';

  @override
  String get featureMsg => '訊息收發';

  @override
  String get featureMsgDesc => '瀑布流 + 會話模式，支援中文和自動應答';

  @override
  String get featureAutoConnect => '自動連線';

  @override
  String get featureAutoConnectDesc => '公共伺服器自動連線，背景執行時保持線上';

  @override
  String get featureLayerFilter => '圖層篩選';

  @override
  String get featureLayerFilterDesc => '按類型篩選：移動、固定、中繼、氣象、FMO';

  @override
  String get featureFmo => 'FMO 臺站';

  @override
  String get featureFmoDesc => '自動識別 FMO 資料，顯示結構化資訊';

  @override
  String get osFlutter => 'Flutter';

  @override
  String get osFlutterDesc => 'Google 跨平台 UI 框架';

  @override
  String get osAmap => '高德地圖';

  @override
  String get osAmapDesc => '地圖瓦片服務';

  @override
  String get osAprs => 'APRS-IS';

  @override
  String get osAprsDesc => '全球 APRS 資料網路';

  @override
  String get osHam => '業餘無線電';

  @override
  String get osHamDesc => '所有 APRS 愛好者的貢獻';

  @override
  String get authorName => 'Darion';

  @override
  String get authorCall => '呼號';

  @override
  String get website => '網站';

  @override
  String get sponsorAuthor => '作者 BG7LZQ';

  @override
  String get sponsorAuthorItems => '利用課餘時間開發維護本專案';

  @override
  String get sponsorGroup => 'STUDENT HAMS 群組';

  @override
  String get sponsorGroupItems => '感謝群組的資金贊助支援';

  @override
  String get sponsorBgp => 'BG7PGW';

  @override
  String get sponsorBgpItems => '感謝贊助的蜜雪冰城一杯 🧋';

  @override
  String get sponsorEvery => '每一位支持者';

  @override
  String get sponsorEveryItems => '你們的每一份支援都是動力';

  @override
  String get donateWechat => 'WeChat 讚賞';

  @override
  String get donateWechatDesc => '長按儲存讚賞碼 · 點選放大';

  @override
  String get donateAlipay => 'Alipay 讚賞';

  @override
  String get donateAlipayDesc => '聯絡作者獲取讚賞碼';

  @override
  String get nonprofitNote => '本專案為非盈利學習交流專案\n贊助僅用於伺服器與開發成本';

  @override
  String get myStation => '我的電臺';

  @override
  String get callSsid => '呼號 · SSID';

  @override
  String get ssid => 'SSID';

  @override
  String get ssidDesc => 'SSID 是呼號字尾用於標識裝置，如 BG7ABC-9 中的 -9';

  @override
  String get callComment => '臺站備註';

  @override
  String get callCommentHint => '信標傳送時的備註內容';

  @override
  String get callSymbol => '臺站符號';

  @override
  String get callSymbolDesc => '符號隨位置信標一起傳送';

  @override
  String get autoReply => '自動應答';

  @override
  String get sendBeacon => '傳送信標';

  @override
  String get mapTypeDesc =>
      '「地圖 2.0（向量）」使用客戶端即時向量渲染，資料量小、縮放清晰；柵格圖源為線上圖磚，畫質取決於網路。';

  @override
  String get offlineLoading => '載入中…';

  @override
  String get offlineMap => '離線地圖';

  @override
  String get offlineMapDesc => '先把地圖圖磚下載到本機，沒有網路時也能看地圖';

  @override
  String get offlineMapFooter => '圖磚只保存在本機，不會上傳；不同圖源的圖磚分開快取';

  @override
  String get offlineRegions => '離線區域';

  @override
  String get offlineRegionsDesc => '已下載的區域可在地圖上離線檢視';

  @override
  String get offlineNew => '新建區域';

  @override
  String get offlineNoRegions => '還沒有離線區域';

  @override
  String get offlineNoRegionsHint => '點右上角「新建區域」，把常去的地方下載下來';

  @override
  String get offlineCacheUsage => '圖磚快取';

  @override
  String get offlineCacheUsageDesc => '瀏覽地圖時自動快取，也可手動下載區域';

  @override
  String get offlineClearCache => '清除全部圖磚快取';

  @override
  String get offlineClearCacheConfirm => '清除全部已下載的地圖圖磚？';

  @override
  String get offlineClearCacheConfirmBody =>
      '已下載的圖磚會被刪除，區域記錄會保留（需要重新下載才能離線檢視）。';

  @override
  String get offlineAreaHint => '目前畫面範圍就是下載範圍';

  @override
  String get offlineSource => '圖源';

  @override
  String get offlineName => '名稱';

  @override
  String get offlineNameHint => '例如：家附近';

  @override
  String get offlineStartDownload => '開始下載';

  @override
  String get offlineStatusPending => '等待下載';

  @override
  String get offlineStatusRunning => '下載中';

  @override
  String get offlineStatusPaused => '已暫停';

  @override
  String get offlineStatusDone => '已完成';

  @override
  String get offlineStatusCanceled => '已取消';

  @override
  String get offlineStatusFailed => '下載失敗';

  @override
  String get offlinePause => '暫停';

  @override
  String get offlineResume => '繼續';

  @override
  String get offlineCancelDownload => '取消';

  @override
  String get offlineDeleteKeepTiles => '僅刪除記錄（保留已下載圖磚）';

  @override
  String get offlineDeleteWithTiles => '刪除記錄並刪除圖磚';

  @override
  String get offlineDownloadBusy => '已有下載任務在進行，請先等待或取消';

  @override
  String get offlineCacheSwitch => '快取地圖圖磚';

  @override
  String get offlineCacheSwitchDesc => '瀏覽地圖時把圖磚存到本機，之後可離線檢視';

  @override
  String get offlineOnlySwitch => '僅使用離線圖磚';

  @override
  String get offlineOnlySwitchDesc => '不再從網路載入圖磚，只用已下載/已快取的圖（省流量）';

  @override
  String get offlineCacheDisabled => '圖磚快取無法使用（目前平台不支援）';

  @override
  String get offlineSwitchFirst => '請先開啟「快取地圖圖磚」';

  @override
  String get offlineOnlyWarn => '已開啟「僅使用離線圖磚」，地圖可能顯示不全';

  @override
  String offlineTilesDownloaded(String n) {
    return '已下載 $n 張圖磚';
  }

  @override
  String offlineZoomLevels(String min, String max) {
    return '$min–$max 級';
  }

  @override
  String offlineEstimate(String tiles, String size) {
    return '約 $tiles 張圖磚 · 約 $size';
  }

  @override
  String offlineTooManyTiles(String tiles) {
    return '範圍太大（約 $tiles 張圖磚），請縮小範圍或降低最大層級';
  }

  @override
  String offlineDeleteRegionConfirm(String name) {
    return '刪除離線區域「$name」？';
  }

  @override
  String offlineDeleteTileCount(String n) {
    return '將刪除約 $n 張圖磚';
  }

  @override
  String offlineDeletingTiles(String done, String total) {
    return '正在刪除 $done/$total';
  }

  @override
  String offlineFailedCount(String n) {
    return '$n 張失敗';
  }

  @override
  String offlineTileProgress(String done, String total) {
    return '$done/$total 張';
  }

  @override
  String get msgHistory => '訊息記錄';

  @override
  String get statistics => '統計';

  @override
  String get clearData => '清除資料';

  @override
  String get favorites => '收藏/手動';

  @override
  String get favoriteStations => '收藏臺站';

  @override
  String get manualStations => '手動臺站';

  @override
  String get wgs84 => 'WGS-84';

  @override
  String get gcj02 => 'GCJ-02';

  @override
  String get onlyWgs84 => '僅標準 WGS-84';

  @override
  String get contactList => '聯絡人';

  @override
  String get contactDesc => '訊息/聯絡人相關的篩選規則';

  @override
  String get dataClearDesc => '清除訊息、資料包、臺站等本機資料';

  @override
  String get advancedDesc => '實驗室與開發者工具';

  @override
  String get labDesc => '實驗室功能仍在測試中，可能影響使用體驗。預設鎖定直向顯示，開啟後支援橫向顯示。';

  @override
  String get systemLog => '系統日誌';

  @override
  String get devDesc => '開發者除錯工具';

  @override
  String get simData => '啟用模擬資料（示範臺站/資料包）';

  @override
  String get rxTx => '收包 / 發包';

  @override
  String get stationCount2 => '臺站數量';

  @override
  String get appInfo => '應用程式資訊';

  @override
  String get clearMessages => '清空全部聊天記錄';

  @override
  String get clearPackets2 => '清除資料包';

  @override
  String get clearStations => '清除臺站清單';

  @override
  String get stationListDesc => '收到的臺站與它們的軌跡，保存在本機';

  @override
  String clearStationsConfirm(String n) {
    return '確定要清除全部臺站嗎？共 $n 個，清除後無法復原（訊息 / 日誌 / 資料包不受影響）。';
  }

  @override
  String get stationsCleared => '已清除臺站清單';

  @override
  String get clearCache => '清除快取';

  @override
  String get resetAll => '重置全部設定';

  @override
  String get resetAllDesc => '還原出廠設定';

  @override
  String get dataPersistence => '臺站持久化';

  @override
  String get autoSaveStations => '自動儲存臺站資料';

  @override
  String get gridFormat => '網格格式';

  @override
  String get coordsFormat => '座標格式';

  @override
  String get appVersion => '版本';

  @override
  String get appVersionDesc => '目前應用程式版本';

  @override
  String get stationDetail => '臺站詳情';

  @override
  String get backToTop => '回到頂部';

  @override
  String get installApk => '安裝 APRSlocus';

  @override
  String get install => '安裝';

  @override
  String get cancelInstall => '取消';

  @override
  String get openFolder => '開啟目錄';

  @override
  String get browse => '瀏覽';

  @override
  String get downloadUpdate => '下載更新';

  @override
  String get downloadNow => '立即下載';

  @override
  String get downloading => '下載中';

  @override
  String downloadProgress(Object p) {
    return '下載中 $p%';
  }

  @override
  String get downloadComplete => '下載完成';

  @override
  String get downloadFailed => '下載失敗';

  @override
  String get installNow => '立即安裝';

  @override
  String get installComplete => '安裝完成';

  @override
  String get openInstallDir => '開啟安裝目錄';

  @override
  String get deletePackage => '刪除安裝檔';

  @override
  String deletePackageConfirm(Object file) {
    return '確定刪除安裝檔 $file？';
  }

  @override
  String get deleteAllPackages => '刪除全部安裝檔';

  @override
  String deleteAllPackagesWithCount(Object count) {
    return '刪除全部安裝檔（$count 個）';
  }

  @override
  String deleteAllPackagesConfirm(Object count, Object size) {
    return '將刪除本機已下載的 $count 個安裝檔（共 $size），確定？';
  }

  @override
  String get historyVersions => '歷史版本';

  @override
  String get current => '目前';

  @override
  String get newVersion => '新版本';

  @override
  String get latestVersion => '目前已是最新版本';

  @override
  String get currentVersion => 'APRSlocus 目前版本';

  @override
  String get checking => '正在檢查新版本…';

  @override
  String get checkingGitCode => '檢查 GitCode 倉庫';

  @override
  String get updateFailed => '檢查更新失敗';

  @override
  String get noUpdateFound => '目前已是最新版本';

  @override
  String get newVersionFound => '發現新版本';

  @override
  String get downloadAgain => '重新下載安裝檔';

  @override
  String get openDownloads => '開啟下載目錄';

  @override
  String get releaseNotes => '更新日誌';

  @override
  String currentVsRepo(Object local, Object remote) {
    return '本機 v$local · 倉庫最新 v$remote';
  }

  @override
  String installSize(Object os, Object size) {
    return '$os 安裝檔大小：$size';
  }

  @override
  String get alreadyDownloaded => '安裝檔已下載';

  @override
  String get downloadReady => '下載一份安裝檔';

  @override
  String get appInstallDir => '安裝目錄';

  @override
  String get runInstaller => '執行安裝程式';

  @override
  String get downloadUpdateTip => '下載更新並自動開啟';

  @override
  String get openDownloadFolder => '開啟下載目錄';

  @override
  String groupBubble(String name) {
    return '群組 · $name';
  }

  @override
  String get groupInviteTitle => '群組邀請';

  @override
  String groupInviteFrom(String from) {
    return '$from 邀請你加入群組';
  }

  @override
  String groupNameValue(String name) {
    return '群組名稱：$name';
  }

  @override
  String groupCallsignValue(String call) {
    return '群組呼號：$call';
  }

  @override
  String groupInviteAccepted(String name) {
    return '已接受邀請，加入 $name';
  }

  @override
  String get accept => '接受';

  @override
  String groupInviteRejected(String name) {
    return '已拒絕 $name 的邀請';
  }

  @override
  String get reject => '拒絕';

  @override
  String get appTagline => 'APRS 定位追蹤';

  @override
  String gridValue(String grid) {
    return '網格 $grid';
  }

  @override
  String packetsPerMinute(int count) {
    return '$count/分';
  }

  @override
  String get demo => '演示';

  @override
  String nextBeaconIn(String time) {
    return '下次上報 $time';
  }

  @override
  String beaconCount(int count) {
    return '信標 $count 次';
  }

  @override
  String beaconSentAprsIs(String grid) {
    return '位置已上報 · 網格 $grid · 已發往 APRS-IS';
  }

  @override
  String beaconSentDemo(String grid) {
    return '位置已上報 · 網格 $grid · 演示';
  }

  @override
  String get getLocation => '獲取定位';

  @override
  String get disconnect => '斷開連線';

  @override
  String get connectAprsIs => '連線 APRS-IS';

  @override
  String get packetsReceived => '收包';

  @override
  String get passcodeUnverified => '登入未驗證';

  @override
  String get passcodeWarning => 'Passcode 或帳號口令可能不對，無法正常收發訊息';

  @override
  String get goSettings => '去設定';

  @override
  String get connectingServer => '正在連線伺服器…';

  @override
  String get notConnectedAprsServer => '未連線 APRS-IS 伺服器';

  @override
  String connectingToServer(String server, int port) {
    return '正在連線 $server:$port…';
  }

  @override
  String get connectNearbyDesc => '連線後可接收附近臺站定位與訊息';

  @override
  String get connectAction => '連線';

  @override
  String get backgroundRunTip =>
      '背景執行提示：為保證背景執行時持續定位上報，請到系統設定中允許 APRSlocus 背景執行、關閉省電最佳化，並允許自啟動。';

  @override
  String get connectedAprsIs => '已連線 APRS-IS';

  @override
  String get reselectPoint => '重新選點';

  @override
  String get disableClustering => '關閉聚合';

  @override
  String get enableClustering => '開啟聚合';

  @override
  String get heatmap => '臺站熱力圖';

  @override
  String get heatmapHint => '縮小地圖後顯示臺站密度熱力圖';

  @override
  String get groupTracking => '群組追蹤';

  @override
  String get groupTrackingHint => '把關心的呼號編成群組，在大地圖上持續追蹤（車隊 / 好友結伴），支援橫向顯示。';

  @override
  String get newTrackGroup => '建立新追蹤組';

  @override
  String get trackGroupNameHint => '群組名稱，例如：週末騎乘';

  @override
  String get editTrackGroup => '編輯追蹤組';

  @override
  String get deleteTrackGroup => '刪除追蹤組';

  @override
  String deleteTrackGroupConfirm(Object name) {
    return '確定刪除追蹤組「$name」嗎？';
  }

  @override
  String get pickTrackMembers => '選擇成員（勾選要追蹤的呼號）';

  @override
  String get saveAndTrack => '儲存並追蹤';

  @override
  String get trackGroupsEmptyHint => '還沒有追蹤組，點「建立新追蹤組」建立一組要追蹤的呼號。';

  @override
  String trackMemberSub(Object seen, Object type) {
    return '$type · $seen';
  }

  @override
  String get trackGroupEmpty => '群組內成員暫無位置資料（未收到或未上報），點選下方可編輯成員。';

  @override
  String get trackActive => '線上';

  @override
  String get trackWaitingPos => '等待位置…';

  @override
  String get offlineShort => '離線';

  @override
  String get stoppedShort => '靜止';

  @override
  String trackHeader(Object fixed, Object online, Object total) {
    return '$total 人 · $online 線上 · $fixed 已定位';
  }

  @override
  String get groupChatShort => '群組';

  @override
  String groupChatTitle(Object name) {
    return '群組 · $name';
  }

  @override
  String chatWithTitle(Object call) {
    return '與 $call 聊天';
  }

  @override
  String get chatToGroupHint => '傳送訊息給整個群組…';

  @override
  String chatToHint(Object call) {
    return '傳送給 $call…';
  }

  @override
  String get noMessagesHint => '暫無訊息，發一條吧';

  @override
  String trackModeFollow(Object call) {
    return '跟隨 $call';
  }

  @override
  String get trackModeMe => '跟隨我';

  @override
  String get trackModeFitAll => '全覽保持中';

  @override
  String get fitAll => '全覽';

  @override
  String get noStationsYet => '暫無臺站資料，連線 APRS-IS 後即可選擇。';

  @override
  String get noPackets => '暫無資料包';

  @override
  String secondsAgo(int count) {
    return '$count秒前';
  }

  @override
  String minutesAgo(int count) {
    return '$count分前';
  }

  @override
  String hoursAgo(int count) {
    return '$count小時前';
  }

  @override
  String daysAgo(int count) {
    return '$count天前';
  }

  @override
  String copiedCoordsValue(String coords) {
    return '已複製座標：$coords';
  }

  @override
  String copiedGridValue(String grid) {
    return '已複製網格：$grid';
  }

  @override
  String distanceBearing(String distance, String bearing) {
    return '距我 ${distance}km · 方位 $bearing°';
  }

  @override
  String weatherDataValue(String data) {
    return '氣象資料 · $data';
  }

  @override
  String get symbolLabel => '符號';

  @override
  String get digipeaterTapHint => '點選中繼臺跳轉到對應臺站';

  @override
  String get copiedFmoInfo => '已複製 FMO 資訊';

  @override
  String get copiedAprslocusInfo => '已複製 APRSlocus 資訊';

  @override
  String trackPoints(int count) {
    return '軌跡 ($count 點)';
  }

  @override
  String sendMessageTo(String call) {
    return '發訊息給 $call…';
  }

  @override
  String get navigationUnavailable => '未安裝地圖應用程式，且無法開啟其他地圖應用程式';

  @override
  String stationNoData(String call) {
    return '臺站 $call 尚未收到資料';
  }

  @override
  String get software => '軟體';

  @override
  String get close => '關閉';

  @override
  String get nameLabel => '名稱';

  @override
  String get viewSponsorDetails => '檢視作者與贊助詳情 →';

  @override
  String get thanks => '感謝';

  @override
  String get usageNotice => '本軟體僅供業餘無線電愛好者學習交流使用\n請遵守當地無線電管理法規';

  @override
  String get licenseNotice => 'GNU GPL v3 開源協議 · Copyright © BG7LZQ';

  @override
  String appInfoText(String version) {
    return 'APRSlocus v$version\n作者: BG7LZQ (Darion)\n網站: Theez.top';
  }

  @override
  String get eggBg7lzq => '哎呦你幹嘛~';

  @override
  String get eggCuriosityWorld => '請保持你的好奇心探索世界。';

  @override
  String get eggBg7pgw => '鬧呢？';

  @override
  String get eggBg7lmw => '默不作聲...';

  @override
  String get eggBg7osl => '你的膽子肥嘟嘟的';

  @override
  String get manualCallsignHint => '手動輸入呼號新增';

  @override
  String get noPacketReceived => '未收到資料包';

  @override
  String get feedMode => '瀑布流';

  @override
  String get conversationMode => '會話';

  @override
  String get messageFeed => '訊息瀑布流';

  @override
  String messageTotal(int count) {
    return '共 $count 條';
  }

  @override
  String get noMessages => '暫無訊息';

  @override
  String get copiedClipboard => '已複製到剪貼簿';

  @override
  String get groupShortLabel => '群組';

  @override
  String get conversations => '會話';

  @override
  String get noConversations => '暫無會話';

  @override
  String get groupNotFound => '找不到群組';

  @override
  String get invite => '邀請';

  @override
  String get manage => '管理';

  @override
  String get noGroupMessages => '群組暫無訊息';

  @override
  String get selectConversation => '選擇會話開始聊天';

  @override
  String get newConversation => '新建會話';

  @override
  String get newConversationDesc => '輸入呼號開始新的會話';

  @override
  String get callsignExample => '呼號，如 BG7ABC';

  @override
  String get start => '開始';

  @override
  String get broadcastMessage => '群組廣播訊息';

  @override
  String get noStations => '暫無臺站';

  @override
  String get broadcastHint => '提示：每條訊息會單獨傳送給每個接收人';

  @override
  String broadcastSent(int count) {
    return '已廣播給 $count 人';
  }

  @override
  String get searchCallsign => '搜尋呼號…';

  @override
  String get broadcastContentHint => '輸入要廣播的內容…';

  @override
  String get groupNameHint => '輸入群組名稱';

  @override
  String get create => '建立';

  @override
  String groupCallsignLine(String call) {
    return '群組呼號：$call';
  }

  @override
  String get noMembers => '暫無成員';

  @override
  String get inviteMembersHint => '點選下方「邀請成員」新增';

  @override
  String get remove => '移除';

  @override
  String get inviteMembers => '邀請成員';

  @override
  String get deleteGroup => '刪除群組';

  @override
  String deleteGroupConfirm(String name) {
    return '確定刪除「$name」？此操作無法復原。';
  }

  @override
  String get deleteConversation => '刪除會話';

  @override
  String deleteConversationConfirm(Object call) {
    return '確定刪除與 $call 的聊天記錄嗎？該會話將從列表中移除，此操作不可恢復。';
  }

  @override
  String clearGroupChatConfirm(Object name) {
    return '確定清空「$name」的聊天記錄嗎？此操作不可恢復。';
  }

  @override
  String memberOnlineCount(int members, int online) {
    return '$members 名成員 · $online 線上';
  }

  @override
  String get leaveGroup => '離開群組';

  @override
  String leaveGroupConfirm(String name) {
    return '確定離開「$name」？你將不再收到該群組的訊息。';
  }

  @override
  String leftGroup(String name) {
    return '已離開 $name';
  }

  @override
  String get leave => '離開';

  @override
  String inviteMembersTo(String name) {
    return '邀請成員到 $name';
  }

  @override
  String get manualCallsign => '手動輸入呼號';

  @override
  String inviteSent(String call) {
    return '已傳送邀請給 $call';
  }

  @override
  String get noMoreOnlineStations => '暫無更多線上臺站';

  @override
  String get invited => '已邀請';

  @override
  String get tapToInvite => '點選邀請';

  @override
  String get done => '完成';

  @override
  String get addContact => '新增聯絡人';

  @override
  String get addContactDesc => '輸入呼號手動新增到聯絡人清單';

  @override
  String contactAdded(String call) {
    return '已新增聯絡人 $call';
  }

  @override
  String get add => '新增';

  @override
  String get stationary => '靜止';

  @override
  String get unknown => '未知';

  @override
  String get none => '無';

  @override
  String get manual => '手動';

  @override
  String get management => '管理';

  @override
  String get debugLabel => '除錯';

  @override
  String get information => '資訊';

  @override
  String get warning => '警告';

  @override
  String get errorLabel => '錯誤';

  @override
  String countTimes(int count) {
    return '$count 次';
  }

  @override
  String countItems(int count) {
    return '$count 個';
  }

  @override
  String countEntries(int count) {
    return '$count 條';
  }

  @override
  String aprsSymbolName(String symbol) {
    String _temp0 = intl.Intl.selectLogic(symbol, {
      'car': '汽車',
      'police': '警局',
      'person': '人',
      'digitalRepeater': '數字中繼',
      'telephone': '電話',
      'dxCluster': 'DX 叢集',
      'hfGateway': 'HF 閘道器',
      'smallAircraft': '小型飛機',
      'mobileSatellite': '移動衛星',
      'disabled': '殘障',
      'snowmobile': '雪地摩托',
      'redCross': '紅十字',
      'scouts': '童子軍',
      'house': '房屋',
      'redX': '紅叉',
      'redDot': '紅點',
      'fire': '火警',
      'campground': '露營',
      'motorcycle': '摩托',
      'train': '火車',
      'fileServer': '檔案伺服器',
      'hurricane': '颶風',
      'dfTriangle': 'DF 三角',
      'postOffice': '郵局',
      'largeAircraft': '大型飛機',
      'weatherStation': '氣象站',
      'satelliteDish': '衛星天線',
      'ambulance': '救護車',
      'bicycle': '腳踏車',
      'commandPost': '指揮中心',
      'fireStation': '消防站',
      'horse': '騎馬',
      'fireTruck': '消防車',
      'glider': '滑翔機',
      'hospital': '醫院',
      'fmoStation': 'FMO 臺站',
      'jeep': '吉普',
      'truck': '卡車',
      'laptop': '筆記本',
      'micERepeater': 'Mic-E 中繼',
      'node': '節點',
      'emergencyOps': '應急中心',
      'dog': '狗',
      'gridSquare': '網格',
      'repeaterTower': '中繼塔',
      'boat': '船',
      'truckStop': '卡車停靠站',
      'semiTrailer': '半掛車',
      'van': '麵包車',
      'waterStation': '供水站',
      'yagi': '八木天線屋',
      'shelter': '避難所',
      'rv': '房車',
      'weatherSymbol': '氣象臺',
      'balloon': '氣球',
      'bus': '公交',
      'shuttle': '太空梭',
      'policeCar': '警車',
      'sailboat': '帆船',
      'school': '學校',
      'lodging': '旅館',
      'hotel': '酒店',
      'other': '未知',
    });
    return '$_temp0';
  }

  @override
  String symbolCategoryName(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'vehicles': '車輛 / 交通',
      'facilities': '建築 / 設施',
      'weatherNature': '氣象 / 自然',
      'emergencyRescue': '應急救援',
      'airWater': '飛行 / 水域',
      'communications': '通訊 / 其他',
      'other': '其他',
    });
    return '$_temp0';
  }

  @override
  String countryName(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'CN': '中國',
      'KR': '韓國',
      'JP': '日本',
      'US': '美國',
      'CA': '加拿大',
      'GB': '英國',
      'DE': '德國',
      'FR': '法國',
      'IT': '義大利',
      'ES': '西班牙',
      'RU': '俄羅斯',
      'AU': '澳大利亞',
      'NZ': '紐西蘭',
      'BR': '巴西',
      'AR': '阿根廷',
      'MX': '墨西哥',
      'ZA': '南非',
      'IN': '印度',
      'TH': '泰國',
      'SG': '新加坡',
      'MY': '馬來西亞',
      'ID': '印度尼西亞',
      'PH': '菲律賓',
      'TW': '臺灣',
      'HK': '香港',
      'MO': '澳門',
      'other': '未知',
    });
    return '$_temp0';
  }

  @override
  String get locationNotFixed => '未定位';

  @override
  String get simulatedLocation => '模擬位置';

  @override
  String get savedLocation => '已儲存位置';

  @override
  String get locationFailed => '定位失敗';

  @override
  String get locationStopped => '定位已停止';

  @override
  String get locationFixed => '已定位';

  @override
  String get locationPermission => '請授予定位許可權…';

  @override
  String get gpsLocating => 'GPS 定位中…';

  @override
  String get webLocationUnsupported => 'Web 平台暫不支援自動定位，請手動輸入座標';

  @override
  String locationStreamError(String error) {
    return '定位流異常：$error';
  }

  @override
  String locationInitError(String error) {
    return '定位初始化失敗：$error';
  }

  @override
  String get beaconDisabled => '已關閉';

  @override
  String get waitingForLocation => '等待定位';

  @override
  String get imminent => '即將';

  @override
  String get connTapToConnect => '未連線 · 點選播放按鈕連線 APRS-IS';

  @override
  String get connManuallyDisconnected => '未連線 · 已手動斷開';

  @override
  String connAutoReconnect(int seconds) {
    return '連線已斷開 · $seconds秒後自動重連…';
  }

  @override
  String connConnectingTarget(String target) {
    return '正在連線 $target…';
  }

  @override
  String connOnline(String call) {
    return '已連線 · $call 線上';
  }

  @override
  String connRetry(int seconds) {
    return '連線失敗 · ${seconds}s 後重試…';
  }

  @override
  String connPositionSent(String call) {
    return '已連線 · 位置已上報 ($call)';
  }

  @override
  String get connDemoBeacon => '未連線 · 位置已上報（模擬）';

  @override
  String get connPasscodeInvalid => '已連線 · 未驗證（Passcode 可能錯誤）';

  @override
  String get mapTypeAmap => '高德地圖';

  @override
  String get mapTypeAmapSatellite => '高德衛星';

  @override
  String get mapTypeVector => '向量地圖';

  @override
  String get amapGroup => '國內地圖';

  @override
  String get domesticMaps => '國內地圖';

  @override
  String get internationalMaps => '國際地圖';

  @override
  String get metricUnits => '公制 (km/h, m)';

  @override
  String get coordDisplay => '座標顯示';

  @override
  String mapDefaultCoord(int level) {
    return '北京 · $level級';
  }

  @override
  String secondsValue(int count) {
    return '$count 秒';
  }

  @override
  String get stationSettingsDetail => '呼號、SSID、符號與備註';

  @override
  String get stationIdentity => '電臺身份';

  @override
  String get aprsCallsignHint => 'APRS 呼號，如 BV2AAA';

  @override
  String get displayInfo => '顯示資訊';

  @override
  String get ssidSuffix => 'SSID 字尾';

  @override
  String get chooseSsidSuffix => '選擇 SSID 字尾';

  @override
  String get mySymbol => '我的符號';

  @override
  String get moreSymbols => '更多符號';

  @override
  String get allAprsSymbols => '全部 APRS 符號';

  @override
  String get beaconSettingsDetail => 'GPS 來源、信標與手動定位';

  @override
  String get locationSource => '定位來源';

  @override
  String get useDeviceLocation => '使用裝置定位';

  @override
  String get manualCoordinates => '手動輸入座標';

  @override
  String get locationMode => '定位模式';

  @override
  String get settingsLocModeSubtitle => '選擇定位方式';

  @override
  String get locModeGps => '純 GPS';

  @override
  String get locModeGpsDesc => '僅衛星定位，更省電';

  @override
  String get locModeGpsNetwork => 'GPS + 網路';

  @override
  String get locModeGpsNetworkDesc => '網路僅作兜底（GPS 停更時），粗定位不寫軌跡';

  @override
  String get locModeNetwork => '純網路';

  @override
  String get locModeNetworkDesc => '僅基地台 / Wi-Fi，誤差百公尺級；最省電，適合沒有 GPS 的裝置';

  @override
  String get locModeNetworkHint =>
      '純網路模式下只有基地台 / Wi-Fi 定位：誤差常在幾百公尺，且**不會**寫進軌跡與歷史；除非開啟「強制接受網路定位自動上報」，否則不會自動發信標。';

  @override
  String get beaconingSection => '自動上報';

  @override
  String get beaconIntervalTip => '位置信標的傳送間隔，至少 5 秒';

  @override
  String get beaconNetInterval => '純網路上報間隔（秒）';

  @override
  String get beaconNetIntervalTip =>
      '純網路模式使用固定間隔；網路定位沒有可靠速度，不使用智慧信標（依速度 / 距離 / 轉彎）';

  @override
  String get beaconContent => '信標上報內容';

  @override
  String get beaconContentDesc => '隨位置信標一起傳送';

  @override
  String get beaconTripMileage => '本次里程';

  @override
  String get beaconTotalMileage => '累計里程';

  @override
  String get iosFeatureUnsupported =>
      'iOS 不支援經典藍牙 / USB 序列埠鏈路（僅 MFi 認證配件可用），此功能無法開啟；可改用 APRS-IS 連網接入。';

  @override
  String get phoneBattery => '手機電量';

  @override
  String get locationStatus => '定位狀態';

  @override
  String get relocate => '重新定位';

  @override
  String get startGps => '開啟 GPS 定位';

  @override
  String get trackingBeaconing => '定位執行中，正在持續上報位置';

  @override
  String get manualLocation => '手動定位';

  @override
  String get latitudeHint => '緯度 39.9042';

  @override
  String get longitudeHint => '經度 116.4074';

  @override
  String get invalidLatLng => '請輸入有效經緯度';

  @override
  String myLocationSetGrid(String grid) {
    return '已設定我的位置，網格 $grid';
  }

  @override
  String get applyCoordinates => '套用座標';

  @override
  String get pickOnMap => '在地圖選點';

  @override
  String get manualLocationHelp => '無法自動定位時，可手動輸入經緯度或用地圖選點，用於信標上報與臺站距離計算。';

  @override
  String get passcodeTip => 'APRS-IS 登入驗證碼，可線上產生；填 -1 表示未驗證';

  @override
  String get websocketOptional => 'WebSocket URL（可選）';

  @override
  String get configChanged => '設定已修改';

  @override
  String get reconnectToApply => '重新連線後生效';

  @override
  String get reconnected => '已重新連線';

  @override
  String get connectFailedCheckConfig => '連線失敗，請檢查設定';

  @override
  String get rangeFilterDesc => '只接收設定範圍內的臺站資料包';

  @override
  String get filterCenterFollows => '篩選中心跟隨我的位置';

  @override
  String get radiusTip => '接收半徑（km），點「儲存並套用」生效';

  @override
  String get maxStationsTip => '記憶體中保留的最大臺站數量（預設不限制，可設更大值）';

  @override
  String filterSavedRadius(String saved, int radius) {
    return '$saved · 半徑 ${radius}km';
  }

  @override
  String get receiveFilterDesc2 => '除範圍篩選外，按國家/地區分組或精確呼號接收臺站';

  @override
  String get receiveCountryDesc => '按呼號字首批次接收某國家/地區全部臺站';

  @override
  String get noCountriesSelected => '未選擇國家/地區';

  @override
  String get receiveOthersDesc => '接收不符合所選國家的特殊呼號臺站';

  @override
  String get addCountry => '新增國家/地區';

  @override
  String get chatSettingsDetail => '訊息、聯絡人與聊天資料';

  @override
  String get messageCountLabel => '訊息條數';

  @override
  String get manageContacts => '管理聯絡人';

  @override
  String deleteAllChatsConfirm(int count) {
    return '確定要刪除全部 $count 條聊天記錄嗎？此操作無法復原。';
  }

  @override
  String get chatCleared => '聊天記錄已清空';

  @override
  String get noContacts => '暫無聯絡人';

  @override
  String get addOrFavoriteContact => '點選右上角「新增」或在地圖上收藏臺站';

  @override
  String movingWithSpeed(String speed) {
    return '移動中 · $speed';
  }

  @override
  String get callsignMin3 => '呼號至少 3 個字元';

  @override
  String get deleteContact => '刪除聯絡人';

  @override
  String deleteContactConfirm(String call) {
    return '確定刪除聯絡人 $call？';
  }

  @override
  String contactDeleted(String call) {
    return '已刪除 $call';
  }

  @override
  String get dataMaintenance => '資料維護';

  @override
  String get clearAllData => '清除所有資料';

  @override
  String get clearAllDataIntro => '此操作將刪除以下所有本機資料：';

  @override
  String get chatHistory => '聊天記錄';

  @override
  String get logs => '日誌';

  @override
  String get irreversibleKeepSettings => '此操作無法復原，連線設定和呼號不會被刪除。';

  @override
  String get confirmClearAllData => '確認清除所有資料';

  @override
  String get clearAllDataConfirm => '確定要清除全部本機資料嗎？此操作無法復原。';

  @override
  String get allDataCleared => '所有資料已清除';

  @override
  String get confirmClear => '確認清除';

  @override
  String get allowLandscape => '允許手機橫屏顯示';

  @override
  String get packetParseTest => '資料包解析測試';

  @override
  String get packetParseHint =>
      '貼上原始 APRS 包，如：\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>Test station';

  @override
  String get parseAndApply => '解析並套用';

  @override
  String get oobePasscodeMissing => 'Passcode 未填寫';

  @override
  String get oobePasscodeMissingDesc =>
      'Passcode 是 APRS-IS 登入驗證碼，用於識別你的呼號。\n\n使用預設值 -1（未驗證）雖然可以連線，但將無法正常收發訊息與群組。\n\n建議在 https://aprs.cool/AprsPG 輸入呼號查詢正確 Passcode 後填寫。';

  @override
  String get continueAnyway => '仍然繼續';

  @override
  String get fillPasscode => '去填寫';

  @override
  String get oobeMapFeatureDesc => '線上地圖圖磚，檢視附近 APRS 臺站與軌跡';

  @override
  String get oobeGpsFeatureDesc => '自動取得位置並傳送信標到 APRS-IS';

  @override
  String get oobeMsgFeatureDesc => '與臺站收發訊息，支援自動應答';

  @override
  String get oobeIsFeatureDesc => '連線公共伺服器，接收全球 APRS 臺站資料';

  @override
  String get oobeBackgroundTip =>
      '提示：為保證背景執行時持續定位上報，請到系統設定中允許 APRSlocus 背景執行、關閉省電最佳化，並允許自啟動。';

  @override
  String get oobeNextSteps => '接下來幾步完成基礎設定，隨時可在設定中修改。';

  @override
  String get ssidDescShort => 'SSID 是呼號後面的數字標識，如 BG7ABC-9 中的 -9';

  @override
  String get ssidOptional => 'SSID 字尾（可選）';

  @override
  String get noSsid => '無字尾（基本呼號）';

  @override
  String fullCallsign(String call) {
    return '完整呼號：$call';
  }

  @override
  String get passcodeImportant => 'Passcode 非常重要';

  @override
  String get passcodeImportantDesc =>
      '正確的 Passcode 是接收群組訊息和傳送確認訊息的前提。填 -1 雖然可以連線，但無法正常收發訊息。';

  @override
  String get lookupPasscode => '點選查詢你的 Passcode →';

  @override
  String get passcodeLookupHint => '輸入你的呼號即可取得，例如 BV2AAA';

  @override
  String sendToGroupHint(String group) {
    return '傳送至 $group…';
  }

  @override
  String sendToCallHint(String call) {
    return '傳送給 $call…';
  }

  @override
  String get selectMessageReply => '點選訊息以回覆…';

  @override
  String get broadcastShort => '廣播';

  @override
  String memberCount(int count) {
    return '$count 個成員';
  }

  @override
  String memberCountTap(int count) {
    return '$count 名成員 · 點選檢視';
  }

  @override
  String get stepRecipients => '選人';

  @override
  String get stepContent => '內容';

  @override
  String get selectAllOnline => '全選線上';

  @override
  String get clearSelection => '取消全選';

  @override
  String get onlineOnly => '僅線上';

  @override
  String get noRecipients => '未選擇接收人';

  @override
  String selectedRecipients(int count) {
    return '已選 $count 人';
  }

  @override
  String sendRecipientsList(int count, String calls) {
    return '將傳送給 $count 人：$calls';
  }

  @override
  String get stepName => '名稱';

  @override
  String get stepMembers => '成員';

  @override
  String get groupChatExplain =>
      '群組使用群組呼號廣播訊息，所有成員都能收到。建立後系統會自動產生群組呼號，並向你選擇的成員傳送邀請。';

  @override
  String get noMembersSelected => '未選擇成員';

  @override
  String get memberBlocked => '已遮蔽';

  @override
  String get memberJoined => '已加入';

  @override
  String get memberPending => '待確認';

  @override
  String get memberDeclined => '已拒絕';

  @override
  String get memberLeft => '已離開';

  @override
  String get memberTimeout => '超時';

  @override
  String get unblock => '解除遮蔽';

  @override
  String get block => '遮蔽';

  @override
  String get groupOwner => '群組管理員';

  @override
  String systemMemberJoined(String call) {
    return '$call 加入了群組';
  }

  @override
  String systemMemberLeft(String call) {
    return '$call 離開了群組';
  }

  @override
  String systemInviteDeclined(String call) {
    return '$call 拒絕了邀請';
  }

  @override
  String get copyAllLogs => '複製全部日誌';

  @override
  String copiedLogs(int count) {
    return '已複製 $count 條日誌';
  }

  @override
  String get clearLogs => '清空日誌';

  @override
  String get noLogs => '暫無日誌';

  @override
  String get supportProject => '你們的支援讓專案走得更遠';

  @override
  String get continuousIteration => '持續迭代';

  @override
  String get continuousIterationDesc => '不斷改進 APRSlocus 功能與體驗';

  @override
  String get sponsorSupport => '贊助支援';

  @override
  String get sponsorMethods => '贊助方式';

  @override
  String qrCodeTitle(String title) {
    return '$title 讚賞碼';
  }

  @override
  String get qrLoadFailed => '讚賞碼圖片載入失敗';

  @override
  String get qrSaveWechat => '長按圖片可儲存 · 使用 WeChat 掃一掃讚賞';

  @override
  String get tapAnywhereClose => '點選任意處關閉';

  @override
  String vectorMapLoadFailed(String error) {
    return '向量地圖載入失敗\n$error';
  }

  @override
  String get loadingVectorMap => '載入向量地圖…';

  @override
  String get updateChannel => '更新管道';

  @override
  String get updateChannelQinglingHint => '自建鏡像通道（清零）';

  @override
  String serverReturned(int code) {
    return '伺服器回傳 $code';
  }

  @override
  String get invalidResponseData => '回傳資料格式錯誤';

  @override
  String get noVersionsFound => '找不到任何版本';

  @override
  String get noWindowsInstaller => '該版本沒有 Windows 安裝檔';

  @override
  String get noApkInstaller => '該版本沒有 APK 安裝檔';

  @override
  String get connectingEllipsis => '正在連線…';

  @override
  String downloadHttpError(int code) {
    return '下載失敗：HTTP $code';
  }

  @override
  String downloadedBytes(String received, String total) {
    return '已下載 $received / $total';
  }

  @override
  String androidInstallHelp(String path) {
    return '安裝檔已下載到：\n$path\n\n點選「安裝」後，系統會彈出安裝確認框。\n\n若提示「不允許安裝未知來源應用程式」，請到系統設定中允許本應用程式安裝未知來源應用程式。';
  }

  @override
  String windowsInstallHelp(String path) {
    return '安裝包已儲存到：\n$path\n\n點選「立即執行」直接啟動安裝程式；也可以開啟所在目錄檢視檔案。';
  }

  @override
  String get openContainingFolder => '開啟所在目錄';

  @override
  String get runNow => '立即執行';

  @override
  String get cannotRunInstaller => '無法啟動安裝程式，請到所在目錄手動開啟';

  @override
  String get cannotLaunchInstaller => '無法啟動安裝程式，請手動開啟安裝檔';

  @override
  String get openPackageManually => '請在檔案管理程式中開啟安裝檔';

  @override
  String cannotOpenPackage(String error) {
    return '無法開啟安裝檔：$error';
  }

  @override
  String get installPermissionTitle => '需要允許安裝應用程式';

  @override
  String get installPermissionDesc =>
      '偵測到系統未允許 APRSlocus 安裝應用程式。\n\n請點選「去設定」，在「安裝未知應用程式」中允許本應用程式安裝未知來源應用程式，然後返回重新安裝。';

  @override
  String get recheck => '重新檢查';

  @override
  String newVersionTitle(String version) {
    return '發現新版本 v$version';
  }

  @override
  String repoLatestTitle(String version) {
    return '倉庫最新版本 v$version';
  }

  @override
  String get checkingLatest => '正在檢查最新版本…';

  @override
  String get connectingGitCode => '連線 GitCode 伺服器';

  @override
  String get noReleaseNotes => '暫無更新說明';

  @override
  String noInstallerHistoryHint(String platform) {
    return '該版本暫無 $platform 安裝檔，請到歷史版本中選擇可下載的版本';
  }

  @override
  String get latestVersionLabel => '最新版本';

  @override
  String packageSize(String platform, String size) {
    return '$platform 安裝檔大小：$size';
  }

  @override
  String get updateContents => '更新內容';

  @override
  String get redownload => '重新下載';

  @override
  String get downloadInstaller => '下載安裝檔';

  @override
  String get downloadAndInstall => '下載並安裝';

  @override
  String get localPackageExists => '本機已有一份安裝檔';

  @override
  String get packageDeleted => '安裝檔已刪除';

  @override
  String versionCount(int count) {
    return '$count 個';
  }

  @override
  String get noInstaller => '無安裝檔';

  @override
  String get download => '下載';

  @override
  String get viewChangelog => '檢視更新日誌';

  @override
  String versionChangelog(String version) {
    return 'v$version 更新日誌';
  }

  @override
  String get gotIt => '知道了';

  @override
  String get leaveAction => '離開';

  @override
  String localRepoVersion(Object latest, Object local) {
    return '本機 v$local · 倉庫最新 v$latest';
  }

  @override
  String get unverified => '未驗證';

  @override
  String get passcodeUnverifiedHint => '-1 未驗證';

  @override
  String get passcodeMessageWarning => 'APRS-IS 登入驗證碼，填 -1 無法正常收發訊息';

  @override
  String get settingsStationIdentitySubtitle => '呼號、SSID 與備註';

  @override
  String get settingsDisplayInfoSubtitle => '我的符號與目前定位';

  @override
  String get settingsLocSourceSubtitle => '選擇座標來源';

  @override
  String get settingsBeaconSubtitle => '上報開關、間隔與內容';

  @override
  String get settingsManualLocSubtitle => '無定位時可手動輸入或選點';

  @override
  String get settingsManualLocHint => '無法自動定位時，可手動輸入經緯度或用地圖選點，用於信標上報與臺站距離計算。';

  @override
  String get settingsConnStatusSubtitle => '連線狀態與資訊';

  @override
  String get settingsServerSubtitle => 'APRS-IS 伺服器與驗證碼';

  @override
  String get settingsFilterSubtitle => '過濾中心與接收半徑';

  @override
  String get settingsReceivePrefSubtitle => '按國家/地區或呼號接收';

  @override
  String get settingsGeneralSubtitle => '主題、語言與座標顯示';

  @override
  String get settingsMapSubtitle => '地圖類型與顯示';

  @override
  String get settingsChatStatsSubtitle => '訊息與聯絡人統計';

  @override
  String get settingsChatManageSubtitle => '聯絡人與聊天資料';

  @override
  String get settingsClearDataSubtitle => '刪除本機記錄';

  @override
  String get settingsLabSubtitle => '實驗性功能';

  @override
  String get settingsDevSubtitle => '除錯與測試';

  @override
  String get settingsFilterHint => '只接收設定範圍內的臺站資料包';

  @override
  String get settingsReceivePrefHint => '除範圍篩選外，按國家/地區分組或精確呼號接收臺站';

  @override
  String get settingsContribCodeOptimization => '程式碼最佳化';

  @override
  String get eggBg2hcb => '人生真是喵喵又咪咪啊';

  @override
  String get deviceInfoTitle => '裝置識別';

  @override
  String get deviceToCall => '目的呼號';

  @override
  String get deviceModel => '裝置型號';

  @override
  String get deviceClass => '裝置類別';

  @override
  String get deviceFilter => '裝置篩選';

  @override
  String get lookupQrz => 'QRZ 呼號';

  @override
  String get lookupAprsFi => 'aprs.fi 位置';

  @override
  String get aprsTv => 'APRS.tv';

  @override
  String get aprsTvInfo => '詳細頁';

  @override
  String get aprsTvMap => '在地圖上查看';

  @override
  String get linkOpenFailed => '無法開啟連結';

  @override
  String get beaconAutoAskTitle => '連線成功，自動上報位置？';

  @override
  String get beaconAutoAskDesc =>
      '是否讓 APRSlocus 在連線後自動定時上報你的位置（信標）？行動臺建議開啟；若只想接收訊息與檢視周邊臺站，可關閉（隨時可手動上報一次）。';

  @override
  String get beaconAutoYes => '自動上報';

  @override
  String get beaconAutoNo => '暫不，僅接收';

  @override
  String get beaconOffChip => '自動上報已關閉';

  @override
  String get quickTrackCreate => '新建跟蹤組';

  @override
  String get quickTrackHint => '從已接收臺站勾選成員，也可手輸呼號補充；直接在地圖上跟蹤這些人，不需要先建聊天群。';

  @override
  String get quickTrackName => '組名（可選）';

  @override
  String get quickTrackPickLabel => '選擇要跟蹤的臺站';

  @override
  String get quickTrackNoStations => '暫無已接收臺站，可直接手輸呼號（多個用逗號分隔）';

  @override
  String get quickTrackManualHint => '手輸呼號，如 BG7PGW,BG7LMW';

  @override
  String get quickTrackStart => '開始跟蹤';

  @override
  String get quickTrackNeedMembers => '請至少選擇或輸入一個呼號';

  @override
  String get weatherPanelTitle => '天氣 · 火腿建議';

  @override
  String get weatherPanelSub => '和風天氣 · 當前位置';

  @override
  String get weatherRefresh => '重新整理';

  @override
  String get weatherPowered => '資料由和風天氣提供 · APRSlocus';

  @override
  String get hfTitle => '短波傳播';

  @override
  String get hfSixMeter => '6m 波段';

  @override
  String get hfEs => 'Es 偶發 E 層';

  @override
  String get hfAurora => '極光';

  @override
  String get hfF2 => 'F2 層';

  @override
  String get hfBand => '波段';

  @override
  String get hfDay => '日間';

  @override
  String get hfNight => '夜間';

  @override
  String get hfNow => '現在';

  @override
  String get hfSfi => '太陽通量';

  @override
  String get hfKp => '地磁 Kp';

  @override
  String get hfAIndex => 'A 指數';

  @override
  String get hfSunspots => '太陽黑子';

  @override
  String get hfXray => 'X 射線';

  @override
  String get hfSolarWind => '太陽風速';

  @override
  String get hfGeomag => '地磁';

  @override
  String get hfNoise => '底噪';

  @override
  String get hfMuf => '最高可用頻率';

  @override
  String get hfNoData => '暫無短波傳播資料：連網後自動取得';

  @override
  String get hfUnavailable => '短波傳播服務暫時無法使用';

  @override
  String get hfQGood => '好';

  @override
  String get hfQFair => '一般';

  @override
  String get hfQPoor => '差';

  @override
  String get hfQClosed => '未開通';

  @override
  String get hfPowered => '傳播資料由 hamqsl.com（N0NBH）提供 · 全球平均，非本地實測';

  @override
  String get hfTipStorm =>
      '地磁暴（Kp≥5）：極區短波路徑衰減明顯，跨極地 DX 幾乎中斷；改走低緯度路徑或轉本地 VHF/UHF';

  @override
  String get hfTipGeomagActive => '地磁較活躍：短波高緯度路徑不如平時穩定，DX 通聯建議留出更多呼叫時間';

  @override
  String get hfTipLowSfi =>
      '太陽活動偏低（SFI<100）：白天高頻段（15m/12m/10m）機會少，優先 40m/30m/20m';

  @override
  String get hfTipHighSfi => '太陽活動活躍（SFI≥150）：白天高頻段（15m/12m/10m）有機會遠距離 DX';

  @override
  String get hfTipHighNoise => '底噪偏高：弱信號接收困難，建議收窄頻寬、降低前置增益，必要時用窄帶模式';

  @override
  String hfTipBandGood(String b) {
    return '$b 傳播條件好：本時段優先使用這一段呼叫';
  }

  @override
  String hfTipBandPoor(String b) {
    return '$b 條件偏差：換到其他波段，或等日落/日出灰線再試';
  }

  @override
  String get weatherCurLoc => '當前位置';

  @override
  String get weatherNoLoc => '暫無定位：請在「我的電台」開啟位置服務後查看天氣';

  @override
  String get weatherUnavail => '天氣服務暫時不可用';

  @override
  String get weatherDataFail => '天氣資料獲取失敗';

  @override
  String get weatherConnFail => '天氣服務連線失敗';

  @override
  String get weatherCloud => '雲量';

  @override
  String get weatherDew => '露點';

  @override
  String get weatherHumidity => '濕度';

  @override
  String get weatherWindDir => '風向';

  @override
  String get weatherWindScale => '風力';

  @override
  String get weatherWindSpeed => '風速';

  @override
  String get weatherPressure => '氣壓';

  @override
  String get weatherVis => '能見度';

  @override
  String get weatherPrecip => '降水';

  @override
  String weatherFeels(String v) {
    return '體感 $v°';
  }

  @override
  String weatherObserved(String t) {
    return '觀測 $t';
  }

  @override
  String get hamTitle => '業餘無線電建議';

  @override
  String get hamNoData => '獲取天氣後，將給出適合架台/通聯/防雷的安全建議';

  @override
  String get hamStorm1 => '雷雨天氣：請勿在室外架設/操作天線！斷開天線饋線，謹防雷擊感應損壞設備';

  @override
  String get hamStorm2 => '如已架設，盡快收納拉倒；轉為室內收聽中繼與短波，注意設備防潮';

  @override
  String get hamRain => '有降水：戶外架台請備防雨罩/防水箱，接頭用膠帶或熱縮管密封，饋線避免積水';

  @override
  String get hamCold => '低溫/降雪：鋰電池容量明顯下降，多備電池並貼身保暖；天線結冰注意駐波變化';

  @override
  String hamWind(String w) {
    return '風力 $w 級：架設天線務必拉好風繩加固，八木/長線收工時放倒，避免傾倒';
  }

  @override
  String hamHot(String t) {
    return '高溫 $t°C：注意防暑補水，設備避免長時間滿功率發射導致過熱';
  }

  @override
  String hamHumid(String h) {
    return '濕度 $h%：潮濕會降低絕緣與天線效率，VHF/UHF 訊號衰減偏大，注意接頭防鏽';
  }

  @override
  String hamFog(String v) {
    return '能見度低（${v}km）：出行架台注意安全；霧天易形成大氣波導，可嘗試遠地 V/U 通聯';
  }

  @override
  String get hamGood => '天氣良好，適合架台！UV 段可嘗試本地中繼與直頻；短波留意晚間電離層變化';

  @override
  String hamWindExtra(String w) {
    return '雖有 $w 級風，仍建議為天線加固風繩，野外架台注意安全';
  }

  @override
  String get hamStorm3 =>
      '雷電臨近：把天線饋線從設備上拔下並移至室外接地端洩放，關閉電源並拔掉插頭，避免突波經市電、網路線竄入；不要使用室外天線與有線電話';

  @override
  String get hamStorm4 => '雷暴前後靜電雜訊（QRN）驟增、短波底噪抬升；雷電活動結束後約 30 分鐘再恢復架台與發射';

  @override
  String get hamExtreme => '暴雨/極端降水：注意山洪、積水與落石，勿在河岸、低窪處架台；饋線入牆處做滴水彎，防止雨水順線灌入室內';

  @override
  String hamGale(String w) {
    return '風力 $w 級：禁止上塔、爬桿作業！八木與長線天線務必放倒或降下，檢查風繩、地錨與桅杆拉線';
  }

  @override
  String get hamIce => '天線與饋線結冰會升高駐波（SWR）並增加冰載：切勿滿功率硬發，先檢查拉線受力，待化冰後再正常通聯';

  @override
  String get hamFrost => '氣溫低於 0℃：鋰電池容量驟降，備用電池請貼身保溫；注意手部與面部凍傷，帶上暖手寶';

  @override
  String get hamHeat2 => '高溫易使功放與電源過熱降額：適度降低功率、縮短連續發射時間，並確保通風散熱';

  @override
  String get hamDust => '沙塵天氣：細沙滲入接頭與絕緣子會造成洩漏和雜訊，請加防塵罩；乾燥摩擦易累積靜電，注意接地洩放';

  @override
  String get hamAir => '空氣品質差：戶外架台請戴口罩並減少劇烈活動；污染物附著天線絕緣子會引入洩漏雜訊，收工後清潔';

  @override
  String hamDew(String d) {
    return '露點差僅 $d℃，空氣接近飽和：設備與饋線易結露，收工後先緩溫除濕再通電，避免短路';
  }

  @override
  String hamUV(String u) {
    return '紫外線指數 $u，強度偏高：野外架台注意防曬；長期曝曬會加速同軸電纜外皮與束帶老化';
  }

  @override
  String hamLowPressure(String p) {
    return '氣壓偏低（$p hPa）：天氣趨於不穩，長時間野外架台請留好退路並留意臨近警報';
  }

  @override
  String hamHighPressure(String p) {
    return '氣壓較高（$p hPa）且穩定：易形成逆溫層，VHF/UHF 可能出現大氣波導，可嘗試超視距遠地直頻或中繼通聯';
  }

  @override
  String get hamGrayLine => '正值日出/日落灰線時段：20/40m 短波傳播最佳，是跨洲遠程（DX）通聯的黃金窗口';

  @override
  String get hamNight => '夜間 D 層消失：80/40m 吸收減小、雜訊較低，適合本土與夜間遠程通信';

  @override
  String get hamRainFade => '較強降水對 1.2GHz 以上頻段有雨衰影響：微波與 EME 通聯建議改用較低頻段或等雨勢減弱';

  @override
  String get hamShower => '陣雨來去突然：架台請備好防雨罩並留意雲團移動，收工前先斷開發射再拆饋線';

  @override
  String get hamLevelDanger => '安全警示';

  @override
  String get hamLevelWarn => '注意';

  @override
  String get hamLevelGood => '通聯機會';

  @override
  String get hamLevelTip => '操作提示';

  @override
  String hamMore(String n) {
    return '展開全部 $n 條建議';
  }

  @override
  String get hamLess => '收合';

  @override
  String get weatherForecast3 => '三日預報';

  @override
  String get weatherDaily15 => '查看近 15 日天氣';

  @override
  String get weatherDaily15Title => '近 15 日天氣趨勢';

  @override
  String get weatherToday => '今天';

  @override
  String get weatherTomorrow => '明天';

  @override
  String get weatherDayAfter => '後天';

  @override
  String weatherWeekday(String d) {
    String _temp0 = intl.Intl.selectLogic(d, {
      '1': '週一',
      '2': '週二',
      '3': '週三',
      '4': '週四',
      '5': '週五',
      '6': '週六',
      '7': '週日',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get weatherSunrise => '日出';

  @override
  String get weatherSunset => '日落';

  @override
  String get weatherUV => '紫外線';

  @override
  String get weatherDetails => '詳細資料';

  @override
  String get weatherAQIPrimary => '首要污染物';

  @override
  String get airExcellent => '優';

  @override
  String get airGood => '良';

  @override
  String get airModerate => '輕度污染';

  @override
  String get airUnhealthy => '中度污染';

  @override
  String get airVeryUnhealthy => '重度污染';

  @override
  String get airHazardous => '嚴重污染';

  @override
  String get weatherAir => '空氣品質';

  @override
  String get issStation => 'ISS 太空站';

  @override
  String get applyStationFilter => '台站篩選套用到地圖';

  @override
  String get stationFilterOn => '已依台站面板篩選顯示';

  @override
  String get stationList => '台站列表';

  @override
  String get statsPanel => '統計面板';

  @override
  String get statsOverview => '系統總覽';

  @override
  String get statsTotalRx => '總接收數';

  @override
  String get statsTotalTx => '總發送數';

  @override
  String get statsRate => '接收速率';

  @override
  String statsPerMin(String n) {
    return '$n/分';
  }

  @override
  String get statsStationsTotal => '台站總數';

  @override
  String get statsCap => '容量上限';

  @override
  String get statsConn => '連線狀態';

  @override
  String get statsConnected => '已連線';

  @override
  String get statsDisconnected => '未連線';

  @override
  String get statsMyGrid => '我的大網格';

  @override
  String get statsAprslocusUsers => 'APRSlocus 使用者';

  @override
  String get statsFarthest => '最遠台站';

  @override
  String get statsStatusDist => '台站狀態分佈';

  @override
  String get statsTypeDist => 'APRS 類型分佈';

  @override
  String get statsGridDist => '大網格台站分佈';

  @override
  String get statsGridHint => '依 Maidenhead 大網格（4 位）統計台站數量並排序';

  @override
  String statsGridCount(String n) {
    return '$n 個網格';
  }

  @override
  String get statsGridEmpty => '暫無台站位置資料';

  @override
  String get statsDeviceDist => '裝置類別分佈';

  @override
  String get statsOther => '其他指標';

  @override
  String get statsAvgSpeed => '平均速度';

  @override
  String get statsLastHeard => '最近上報';

  @override
  String get statsPackets => '資料包(近期)';

  @override
  String get statsNoData => '暫無資料';

  @override
  String get noStationsFiltered => '目前篩選條件下沒有台站';

  @override
  String get noStationsFilteredHint => '篩選或接收範圍過窄。可清除篩選後重試，接收範圍見「設定 → 接收範圍」。';

  @override
  String get clearStationFilter => '清除篩選';

  @override
  String get clearSearch => '清除搜尋';

  @override
  String get activeConditions => '生效條件';

  @override
  String get statsMovingCount => '移動台站';

  @override
  String get statsOnlineRate => '在線率';

  @override
  String get statsGridCountLabel => '大網格數';

  @override
  String get maxPackets => '資料包保留條數';

  @override
  String get maxPacketsTip => '資料包頁面保留的歷史條數（預設 2000，提高會佔用更多記憶體）';

  @override
  String get maxTrackPts => '軌跡點數上限';

  @override
  String get maxTrackPtsTip => '每個台站保留的軌跡點數（預設 300，決定運動軌跡能回溯多長；僅位移超過 20m 才記點）';

  @override
  String get onlineWindow => '在線判定時長（分鐘）';

  @override
  String get onlineWindowTip => '台站最後上報超過該時長即視為離線（預設 5 分鐘）';

  @override
  String get chatRecords => '聊天記錄';

  @override
  String get chatRecordsCleared => '聊天記錄已清空';

  @override
  String get deviceCat => '裝置';

  @override
  String get deviceCatDesc => '資料來源 · 鏈路與閘道';

  @override
  String get deviceSettings2 => '裝置設定';

  @override
  String get deviceSettingsSubtitle => '連接你的電台裝置';

  @override
  String get underConstruction => '前方施工，尚未開放';

  @override
  String get underConstructionHint => '該功能正在開發中，敬請期待';

  @override
  String get storageLimit => '資料上限';

  @override
  String get storageLimitSubtitle => '本機保留的資料量';

  @override
  String get connectionCard2 => 'APRS-IS 連線';

  @override
  String get immersiveMap => '沉浸地圖';

  @override
  String get immersiveMapTip => '導航風格：以我為中心、航向朝上、四角 HUD';

  @override
  String get headingUp => '航向朝上';

  @override
  String get northUp => '正北朝上';

  @override
  String get followMe => '跟隨我';

  @override
  String get beaconCountdown => '發送倒數';

  @override
  String get beaconOff => '未開啟';

  @override
  String get unlocated => '未定位';

  @override
  String get platform => '平台';

  @override
  String get nearbyStations => '附近台站';

  @override
  String get honorWall => '榮譽牆';

  @override
  String get accountHonors => '帳號榮譽';

  @override
  String get achievementsSection => '成就';

  @override
  String get notLit => '未點亮';

  @override
  String honorCriteriaLine(String c) {
    return '獲得條件：$c';
  }

  @override
  String get badgeFallback => '徽章';

  @override
  String honoredBadges(String n, String m) {
    return '已點亮 $n/$m 徽章';
  }

  @override
  String achievementsProgress(String n, String m) {
    return '$n/$m 成就';
  }

  @override
  String get beaconNotConnected => '未連線';

  @override
  String get beaconSendRejected => '位置信標傳送失敗';

  @override
  String beaconRecordedLocally(String grid) {
    return '位置信標已記錄於本機 · 網格 $grid';
  }

  @override
  String beaconQueuedForRadio(String grid) {
    return '位置信標已排隊等待電台發射 · 網格 $grid';
  }

  @override
  String get beaconWaitingFix => '等待定位';

  @override
  String get beaconNeedConfirm => '待確認上報';

  @override
  String get reportStartNow => '開始上報';

  @override
  String get beaconSoon => '即將';

  @override
  String beaconNextIn(String s) {
    return '距下次上報 $s';
  }

  @override
  String get beaconImminent => '即將上報…';

  @override
  String get notifConnected => '已連線';

  @override
  String get notifConnecting => '連線中';

  @override
  String get notifDisconnected => '未連線';

  @override
  String notifIcomLanConnected(String name) {
    return '$name 已連線';
  }

  @override
  String notifIcomLanDisconnected(String name) {
    return '$name 未連線';
  }

  @override
  String notifOnline(String n) {
    return '$n 在線';
  }

  @override
  String notifRx(String n) {
    return '收 $n';
  }

  @override
  String notifBeacon(String v) {
    return '信標 $v';
  }

  @override
  String get selectAll => '全選';

  @override
  String get deselectAll => '取消全選';

  @override
  String selectedCount(int n) {
    return '已選 $n 項';
  }

  @override
  String deleteSelected(int n) {
    return '刪除 ($n)';
  }

  @override
  String deleteSelectedConfirm(int n) {
    return '確定刪除選中的 $n 個會話？此操作不可恢復。';
  }

  @override
  String get chatManageHint => '點擊會話進行選擇，長按也可選中';

  @override
  String conversationsDeleted(int n) {
    return '已刪除 $n 個會話';
  }

  @override
  String get stationActions => '台站操作';

  @override
  String get deleteStation => '刪除台站';

  @override
  String deleteStationConfirm(String name) {
    return '確定刪除台站 $name 嗎？刪除後將從台站列表移除；若再次收到其報文會重新出現。';
  }

  @override
  String get unfavorite => '取消收藏';

  @override
  String get copyCallsign => '複製呼號';

  @override
  String get callsignCopied => '呼號已複製';

  @override
  String get stationDeleted => '已刪除台站';

  @override
  String get exportAdif => '匯出 ADIF';

  @override
  String get exportAdifDesc => '把會話匯出為 ADIF 日誌檔案，可匯入 Log4OM、N3FJP 等日誌軟體';

  @override
  String get export => '匯出';

  @override
  String get adifHint => '每筆記錄只含呼號與首則訊息時間（UTC），不含模式與頻段';

  @override
  String get adifNoSelection => '請先選擇要匯出的會話';

  @override
  String adifExported(int n) {
    return '已匯出 $n 筆記錄';
  }

  @override
  String get adifExportDone => '匯出完成';

  @override
  String get adifExportFailed => '匯出失敗，請檢查儲存權限或剩餘空間';

  @override
  String adifSavedTo(String path) {
    return '已儲存至：$path';
  }

  @override
  String get adifCopyPath => '複製路徑';

  @override
  String get adifPathCopied => '路徑已複製';

  @override
  String get chatShortLabel => '單聊';

  @override
  String get adifLogFile => '會話匯出為日誌檔案';

  @override
  String get adifOptions => '匯出選項';

  @override
  String get adifMode => '模式（MODE）';

  @override
  String get adifNotWritten => '不寫';

  @override
  String get adifModePkt => 'PKT（資料包，推薦）';

  @override
  String get adifModeFm => 'FM（語音）';

  @override
  String get adifModeData => 'DATA（資料）';

  @override
  String get adifSubModeAprs => '附加 SUBMODE=APRS';

  @override
  String get adifBand => '頻段（BAND）';

  @override
  String get adifStripSsid => '只寫基礎呼號（去掉 -SSID）';

  @override
  String get adifPreview => '預覽（將寫出的記錄）';

  @override
  String get adifModeRequiredHint => '多數日誌軟體（含 QRZ）要求 MODE，缺少會被拒收';

  @override
  String get adifFreq => '頻率（FREQ）';

  @override
  String get adifFreqHint => '單位 MHz，留空則不寫';

  @override
  String get adifFreqInvalid => '請輸入 MHz 數字，如 144.640';

  @override
  String get sysTitle => '系統狀態';

  @override
  String get sysLinkOff => '未啟用';

  @override
  String sysRx(String n) {
    return '收 $n';
  }

  @override
  String sysTx(String n) {
    return '發 $n';
  }

  @override
  String sysBeacon(String t) {
    return '信標 $t';
  }

  @override
  String sysStations(String n) {
    return '臺站 $n';
  }

  @override
  String get sysFixOk => '已定位';

  @override
  String get sysLinkAudio => '音訊';

  @override
  String get sysEmpty => '開啟 APRSlocus 並連線後，這裡會顯示臺站執行狀態';

  @override
  String get backupTitle => '備份與還原';

  @override
  String get backupSubtitle => '匯出或匯入設定與資料';

  @override
  String get backupEntryDesc => '打包設定與資料為 JSON 檔';

  @override
  String get backupDesc => '備份檔是 JSON 文字，換機或重裝後可還原；匯入會依分組覆蓋，無法復原。';

  @override
  String get backupExport => '匯出備份';

  @override
  String get backupExportDesc => '選擇要包含的內容，再存成檔案或複製到剪貼簿';

  @override
  String get backupExportToFile => '存成檔案';

  @override
  String get backupCopyJson => '複製到剪貼簿';

  @override
  String get backupExportDone => '備份已匯出';

  @override
  String get backupExportFailed => '匯出失敗，請檢查儲存權限或剩餘空間';

  @override
  String get backupCopyDone => '備份內容已複製到剪貼簿';

  @override
  String backupSavedTo(String path) {
    return '已儲存到：$path';
  }

  @override
  String get backupCatSettings => '設定';

  @override
  String get backupCatSettingsDesc => '電台、信標、地圖、篩選、資料來源、伺服器、歷史軌跡';

  @override
  String get backupCatStations => '臺站與聯絡人';

  @override
  String get backupCatStationsDesc => '我的最愛、手動新增的聯絡人與備註';

  @override
  String get backupCatMessages => '訊息記錄';

  @override
  String get backupCatMessagesDesc => '單聊訊息與已讀位置';

  @override
  String get backupCatChats => '群組聊天';

  @override
  String get backupCatChatsDesc => '群組、成員與已讀狀態';

  @override
  String get backupCatTranslate => '翻譯設定';

  @override
  String get backupCatTranslateDesc => '翻譯介面、金鑰與語言偏好';

  @override
  String get backupCatHonors => '成就與榮譽';

  @override
  String get backupCatHonorsDesc => '解鎖記錄、計數與預設徽章';

  @override
  String backupItems(int n) {
    return '$n 項';
  }

  @override
  String get backupSelectAll => '全選';

  @override
  String get backupNoSelection => '請至少選擇一個分組';

  @override
  String get backupImport => '匯入備份';

  @override
  String get backupImportDesc => '選擇先前匯出的 JSON 備份檔';

  @override
  String get backupPickFile => '選擇備份檔';

  @override
  String get backupPaste => '從剪貼簿貼上';

  @override
  String get backupPasteEmpty => '剪貼簿裡沒有文字';

  @override
  String get backupPreview => '備份內容';

  @override
  String backupFromVersion(String v) {
    return '來源版本 $v';
  }

  @override
  String backupExportedAt(String t) {
    return '匯出時間 $t';
  }

  @override
  String get backupImportSelected => '匯入所選';

  @override
  String get backupImportConfirmTitle => '確認匯入？';

  @override
  String get backupImportConfirm => '所選分組會被備份內容覆蓋，且無法復原。建議先匯出一次目前的資料。';

  @override
  String backupImported(int n) {
    return '已匯入 $n 項';
  }

  @override
  String backupSkipped(int n) {
    return '略過 $n 項（本版本不認識的內容）';
  }

  @override
  String get backupImportNothing => '備份裡不包含所選分組的資料';

  @override
  String get backupRestartTitle => '匯入完成';

  @override
  String get backupRestartHint => '資料已寫入，重新啟動後才會完全生效（成就、翻譯、伺服器連線等）。';

  @override
  String get backupRestartNow => '結束應用程式';

  @override
  String get backupLater => '稍後';

  @override
  String get backupSecurityTip => '備份檔包含呼號、伺服器密碼與 API 金鑰，請妥善保管。';

  @override
  String get backupWebHint => 'Web 版請用「複製到剪貼簿 / 從剪貼簿貼上」匯入匯出。';

  @override
  String get backupErrNotJson => '檔案不是有效的 JSON';

  @override
  String get backupErrNotBackup => '這不是 APRSlocus 的備份檔';

  @override
  String get backupErrSchemaNewer => '備份來自較新版本的 APRSlocus，請先更新應用程式';

  @override
  String get backupErrEmpty => '備份裡沒有可匯入的內容';

  @override
  String get backupErrTooLarge => '備份檔超過 32 MB，無法讀取';

  @override
  String get backupErrRead => '讀取備份檔失敗';

  @override
  String get backupErrUnsupported => '目前平台不支援選擇檔案，請改用剪貼簿貼上';

  @override
  String get themeTitle => '主題';

  @override
  String get themeEntryDesc => '自訂顏色、圖示與文字';

  @override
  String get themeSubtitle => '把介面配色、圖示與常用文案改成你自己的';

  @override
  String get themePresets => '預設與我的主題';

  @override
  String get themePresetTag => '預設';

  @override
  String get themeActive => '使用中';

  @override
  String get themePresetDefault => '預設';

  @override
  String get themePresetOcean => '海洋';

  @override
  String get themePresetForest => '森林';

  @override
  String get themePresetMidnight => '暗夜';

  @override
  String get themePresetSunset => '日落';

  @override
  String get themePresetContrast => '高對比';

  @override
  String get themeBuiltinHint => '預設主題不可修改，複製為我的主題後即可自由編輯';

  @override
  String get themeColors => '顏色';

  @override
  String get themeColorsDesc => '逐項覆寫配色；未修改的項跟隨預設';

  @override
  String get themeRadius => '卡片圓角';

  @override
  String get themeRadiusDesc => '作用於卡片與輸入框（小徽標等不受影響）';

  @override
  String get themeIcons => '圖示';

  @override
  String get themeIconsDesc => '為底部頁籤與設定入口換圖示';

  @override
  String get themeTexts => '文字';

  @override
  String get themeTextsDesc => '覆寫常用文案（按鈕與錯誤提示不開放，避免介面變得不可操作）';

  @override
  String get themeNew => '新增主題';

  @override
  String get themeDuplicate => '複製為我的主題';

  @override
  String get themeRename => '重新命名';

  @override
  String get themeDelete => '刪除主題';

  @override
  String themeDeleteConfirm(String name) {
    return '刪除主題「$name」？此操作無法復原。';
  }

  @override
  String get themeReset => '恢復預設';

  @override
  String get themeResetAll => '重設本主題';

  @override
  String get themeSaved => '主題已儲存';

  @override
  String get themeNameHint => '主題名稱';

  @override
  String get themePickColor => '選擇顏色';

  @override
  String get themePickIcon => '選擇圖示';

  @override
  String get themePickIconSearch => '搜尋圖示名稱（英文）';

  @override
  String get themeEditText => '修改文字';

  @override
  String get themeTextHint => '留空即恢復預設';

  @override
  String get themeIconImport => '從圖片匯入';

  @override
  String get themeIconImportHint => 'PNG/JPG/WebP/GIF/BMP/SVG，≤2MB';

  @override
  String themeIconImportDone(String name) {
    return '已匯入圖示：$name';
  }

  @override
  String get themeIconWebHint => 'Web 版不支援匯入圖片，請使用內建圖示庫';

  @override
  String get themeIconErrFormat => '不支援的圖片格式（支援 PNG/JPG/WebP/GIF/BMP/SVG）';

  @override
  String get themeIconErrTooLarge => '圖片超過 2MB，請先壓縮';

  @override
  String get themeIconErrFailed => '匯入圖示失敗';

  @override
  String get themeIconErrUnsupported => '目前平台不支援匯入圖片';

  @override
  String get themeIo => '匯入與匯出';

  @override
  String get themeIoDesc => '主題是 JSON 文字，可以分享給別人，也可以手動編輯';

  @override
  String get themeExport => '匯出此主題';

  @override
  String get themeExportAll => '匯出全部主題';

  @override
  String get themeImport => '匯入主題';

  @override
  String get themeImportPaste => '從剪貼簿匯入';

  @override
  String themeImportDone(int n) {
    return '已匯入 $n 個主題';
  }

  @override
  String get themeErrNotJson => '檔案不是有效的 JSON';

  @override
  String get themeErrNotTheme => '這不是 APRSlocus 主題檔';

  @override
  String get themeErrSchemaNewer => '主題來自較新版本的 APRSlocus，請先更新應用程式';

  @override
  String get themeErrEmpty => '檔案裡沒有可用的主題';

  @override
  String get themeFixedPrimary => '目前主題已固定主色，請到「主題」頁修改';

  @override
  String get themeTokenPrimary => '主色';

  @override
  String get themeTokenSurface => '卡片表面';

  @override
  String get themeTokenBackground => '頁面背景';

  @override
  String get themeTokenBackgroundSoft => '次層背景';

  @override
  String get themeTokenTextPrimary => '主文字';

  @override
  String get themeTokenTextSecondary => '次要文字';

  @override
  String get themeTokenTextMuted => '弱化文字';

  @override
  String get themeTokenDivider => '分隔線';

  @override
  String get themeTokenSuccess => '成功/上線';

  @override
  String get themeTokenWarning => '警告';

  @override
  String get themeTokenDanger => '危險/離線';

  @override
  String get themeTokenInfo => '資訊/強調';

  @override
  String get themeBg => '背景圖';

  @override
  String get themeBgDesc => '用一張圖片做整個介面的底；卡片會自動變得半透明';

  @override
  String get themeBgPick => '選擇圖片';

  @override
  String get themeBgReplace => '更換圖片';

  @override
  String get themeBgRemove => '移除背景圖';

  @override
  String get themeBgOpacity => '不透明度';

  @override
  String get themeBgOpacityDesc => '同時決定遮罩濃度：調高更看見圖，也更容易看不清文字';

  @override
  String get themeBgBlur => '模糊';

  @override
  String get themeBgBlurDesc => '模糊能把照片的細節壓掉，讓上面的文字更清楚';

  @override
  String get themeBgFit => '填滿方式';

  @override
  String get themeBgFitCover => '鋪滿';

  @override
  String get themeBgFitContain => '完整顯示';

  @override
  String get themeBgFitStretch => '拉伸';

  @override
  String get themeBgFitTile => '並排';

  @override
  String get themeBgNone => '未設定';

  @override
  String get themeBgErrTooLarge => '背景圖超過 8MB，請先壓縮（圖示上限是 2MB）';

  @override
  String get themeBgLocalOnly => '背景圖只存在本機：主題檔裡只記錄引用，不含圖片本身，分享給別人後對方會看到無背景的主題。';

  @override
  String get themeBgDisabledHint => '目前主題未使用背景圖，介面底為純色';

  @override
  String get themeExportWithImages => '匯出時包含圖片';

  @override
  String themeExportWithImagesHint(String size) {
    return '匯出檔會包含圖片本體（約 $size），對方匯入後能直接看到同樣的背景與圖示；檔案因此不再適合手動編輯。';
  }

  @override
  String get themeExportNoImages => '目前主題沒有引用圖片，匯出檔只含配色與文字';

  @override
  String get themeExportClipboardTooBig => '圖片較大，無法透過剪貼簿傳遞，請用「匯出全部主題」存成檔案';

  @override
  String themeImportImagesSkipped(int n) {
    return '有 $n 張圖片未匯入（過大或格式不支援）';
  }

  @override
  String get backupThemeImagesHint => '備份會包含主題引用的圖片本體；不包含時，換機還原後主題會回退成內建圖示';

  @override
  String get backupThemeImagesOff => '不含圖片：備份更小，但換機還原後主題會缺少背景與自訂圖示';

  @override
  String get themeSurface => '卡片表面';

  @override
  String get themeSurfaceDesc => '有背景圖時，卡片要多透才既看得見圖又讀得清字';

  @override
  String get themeSurfaceAlpha => '不透明度（越低越透）';

  @override
  String get themeSurfaceAlphaDesc => '0.85 左右既保留遮蓋力又透出一點背景；低於 0.6 文字容易糊';

  @override
  String get themeSurfaceNoBg => '目前沒有背景圖，這一項暫時看不出效果';

  @override
  String get themeLayout => '介面鬆緊與字體';

  @override
  String get themeLayoutDesc => '只作用於卡片與輸入框的留白，不改各處細節間距';

  @override
  String get themeDensity => '鬆緊';

  @override
  String get themeDensityCompact => '緊湊';

  @override
  String get themeDensityNormal => '標準';

  @override
  String get themeDensityComfortable => '寬鬆';

  @override
  String get themeDensityHint => '改的是卡片內邊距；若某項看起來沒變，說明那處留白是單獨寫死的';

  @override
  String get themeFont => '字體';

  @override
  String get themeFontDefault => '跟隨系統';

  @override
  String get themeFontSystem => '系統介面字體';

  @override
  String get themeFontMono => '等寬';

  @override
  String get themeFontHint => '只使用系統已裝的字體；某台裝置沒裝時會自動回退，不會變方框';

  @override
  String get themeTabs => '強調色';

  @override
  String get themeTabsDesc => '入口卡片的漸變色，以及每個頁籤自己的強調色';

  @override
  String get themeUniformAccent => '統一入口卡片配色';

  @override
  String get themeAccentFrom => '漸變起始色';

  @override
  String get themeAccentTo => '漸變結束色';

  @override
  String get themeOverridden => '已自訂';

  @override
  String get themeFollowsPrimary => '跟隨主色';

  @override
  String get themeBgAlign => '對齊';

  @override
  String get themeAlignCenter => '置中';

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
  String get themeBgScale => '縮放';

  @override
  String get themeBgScaleDesc => '1.0 = 原始尺寸；放大可用於「只取畫面一角」';

  @override
  String get themeAuthor => '作者';

  @override
  String get themeDescription => '說明';

  @override
  String get themeSkinInfo => '皮膚資訊';

  @override
  String get themeSkinInfoDesc => '分享給別人時，這兩項會跟著皮膚一起走';

  @override
  String get themeAuthorHint => '你的呼號或暱稱';

  @override
  String get themeDescHint => '一句話說明這套皮膚';

  @override
  String get themePreviewSwatches => '預覽色板';

  @override
  String get themePresetGraphite => '石墨';

  @override
  String get themePresetSakura => '櫻花';

  @override
  String get themePresetTerminal => '終端';

  @override
  String get themePresetAmber => '琥珀';

  @override
  String get sysRecentLabel => '最近收到';

  @override
  String get audioWavImportAction => '選擇 WAV 檔案';

  @override
  String get audioWavExportToDownloads => '匯出到下載目錄';

  @override
  String audioWavSavedTo(String path) {
    return '已儲存到 $path';
  }

  @override
  String get audioWavCopyPath => '複製路徑';

  @override
  String get audioWavPathCopied => '路徑已複製';

  @override
  String get audioWavCanceled => '已取消（未選擇檔案）';

  @override
  String get audioWavVerifyFailed => '匯出前的自檢失敗：生成的音訊解不出本報文（請回報）';

  @override
  String get audioWavMobileHint =>
      'Android 不能寫任意目錄：匯出會存到「下載/APRSlocusAudio」，無需填路徑；複製到電腦後即可餵給 Direwolf 或電台';

  @override
  String get audioWavPickHint => '桌面端請在下方填寫 WAV 路徑';

  @override
  String get audioTxLevel => '發射電平';

  @override
  String get audioTxLevelTip => '發射前系統會把媒體音量拉到最大、並暫停麥克風擷取；峰值太低或削頂都會讓對端解不出';

  @override
  String audioTxPeak(int p, String sec, int flags) {
    return '峰值 $p% · ${sec}s · 前導 $flags flag';
  }

  @override
  String get audioTxLevelClip => '波形削頂：請把「輸出幅度」調到 0.8 以下（削頂會產生諧波）';

  @override
  String get audioTxLevelLow => '電平偏低：對方可能解不出，請調高「輸出幅度」與裝置音量';

  @override
  String get audioWiringHint =>
      '接電台請用音訊線（耳機孔 → 電台資料孔/麥克風）；手機喇叭在 2200Hz 衰減很大，對著麥克風很難解出。對端是電腦上的 Direwolf 時，先用「匯出」出的 WAV 驗證一遍，能解出就說明問題在音訊通路而不是協定';

  @override
  String packetLimitRf(int bytes, int max) {
    return '整包 $bytes 位元組 · 射頻單幀上限 $max 位元組';
  }

  @override
  String packetLimitIs(int bytes) {
    return '整包 $bytes 位元組 · APRS-IS 單行上限 512 位元組';
  }

  @override
  String get packetTcpipWarning => '含 TCPIP*：射頻上會被自動剔除（那是 APRS-IS 的路徑）';

  @override
  String packetSent(String line) {
    return '已交給鏈路發送：$line';
  }

  @override
  String packetSendFailed(String err) {
    return '未發送：$err';
  }

  @override
  String get tncSerialBaud => '串列埠線速 (bd)';

  @override
  String get tncSerialBaudTip =>
      'USB 串列線與電台資料埠必須同速，否則一個位元組都收不到。常見值：9600 / 19200 / 38400 / 57600 / 115200。藍牙 SPP 沒有線速概念，綁藍牙裝置時此項不生效。';

  @override
  String get tncSerialBaudHint => '改完線速後需要重新連線才會生效（點「下發參數」會自動重連一次）';

  @override
  String get tncSerialBaudBluetooth => '目前綁的是藍牙裝置：藍牙 SPP 沒有線速概念，此項不生效';

  @override
  String get uiMaterial => '介面材質';

  @override
  String get uiMaterialDesc => '讓卡片、頂欄與彈窗半透明，並在她們背後做真實模糊';

  @override
  String get uiMaterialOff => '關閉（實色）';

  @override
  String get uiMaterialOffDesc => '表面實色，與舊版完全一致';

  @override
  String get uiMaterialGlass => '磨砂玻璃';

  @override
  String get uiMaterialGlassDesc => '更透、模糊更強：像 Windows 11 的壓克力（Acrylic）';

  @override
  String get uiMaterialMica => '雲母';

  @override
  String get uiMaterialMicaDesc => '更實、模糊較輕，帶一層主色色調：像 Windows 11 的雲母（Mica）';

  @override
  String get uiMaterialHint =>
      '材質只作用於應用程式自己的表面（卡片、頂欄、導覽列、彈窗、地圖浮層），不是系統視窗的透明。模糊要佔顯卡：舊機型上可能不如關閉時順暢。';

  @override
  String get uiMaterialBgHint => '目前主題用了背景圖：材質不再另畫底色，只把頂欄與浮層做成磨砂。';

  @override
  String get uiMaterialPreview => '預覽';

  @override
  String get uiLayout => '介面佈局';

  @override
  String get uiLayoutDesc => '2.0 把地圖當成整個介面的底：其餘頁面收進底部可上滑的卡片';

  @override
  String get uiLayoutClassic => '經典佈局（1.0）';

  @override
  String get uiLayoutClassicDesc => '寬螢幕左側欄 + 窄螢幕底部導覽，與舊版完全一致';

  @override
  String get uiLayoutSheet => '地圖為基底（2.0）';

  @override
  String get uiLayoutSheetDesc =>
      '地圖常駐整螢幕；台站 / 訊息 / 資料包 / 設定收進底部可拖曳卡片，上滑或點把手即可展開';

  @override
  String get uiLayoutHint => '切換後立即生效，兩種佈局的設定各自保留；卡片收起時地圖上的按鈕會自動上移';

  @override
  String get linkNotConnected => '未連線';

  @override
  String get linkTapForSettings => '點一下查看伺服器設定';

  @override
  String get uiMaterialGlassFull => '滿血磨砂玻璃';

  @override
  String get uiMaterialGlassFullDesc =>
      '最透、最糊，而且**小元件也一起糊**（工具鈕 / 圖例 / 小提示都有磨砂）—— 觀感最重，也最吃顯卡';

  @override
  String get posAccuracy => '位置精度';

  @override
  String get locationStill => '靜止';

  @override
  String get dataSourceAudioShort => '音訊';

  @override
  String get historyTracks => '歷史軌跡';

  @override
  String get historyTracksDesc => '按天記錄自己的速度與里程，儲存在本機';

  @override
  String get historyEmpty => '還沒有歷史軌跡。開始定位並移動後會自動記錄。';

  @override
  String get historyTotalDistance => '總里程';

  @override
  String get historyMaxSpeed => '最高速度';

  @override
  String get historyMovingTime => '移動時長';

  @override
  String get historyPoints => '軌跡點';

  @override
  String get historyClearDay => '刪除這一天的記錄';

  @override
  String get historyCleared => '已刪除該天記錄';

  @override
  String get historyClearAll => '清空全部歷史軌跡';

  @override
  String get historyClearAllConfirm => '確定要清空全部歷史軌跡嗎？此操作無法復原。';

  @override
  String get historyClearedAll => '已清空全部歷史軌跡';

  @override
  String get sensorAssist => '感測器輔助定位';

  @override
  String get sensorAssistDesc =>
      '用加速度計判斷是否真的在移動、用指南針補正低速航向，讓軌跡打點更準（僅 Android 生效）。';

  @override
  String get historyTapDay => '點按某一天可查看地圖與回放';

  @override
  String get historyPlay => '播放';

  @override
  String get historyPause => '暫停';

  @override
  String get historyReplay => '重播';

  @override
  String get historyFollow => '跟隨';

  @override
  String get locationCoarse => '網路定位（粗）';

  @override
  String get locModeNetHint =>
      '網路/基地台定位誤差常在幾百公尺。為免地圖上的「我」來回跳，只有 GPS 停更 5 分鐘後才用它兜底；粗定位點不寫進軌跡與歷史，也不會觸發自動上報。';

  @override
  String get tierMinDist => '移動距離 (公尺)';

  @override
  String get tierMinDistHint => '自上次上報以來移動超過這個距離，就補報一次；0 = 關閉（只按間隔）';

  @override
  String orMoveM(String dist) {
    return '或移動 $dist m';
  }

  @override
  String get tierMinTurn => '航向變化 (度)';

  @override
  String get tierMinTurnHint =>
      '轉過這個角度就補報一次（可填 10~180）；0 = 關閉。只在行駛中生效（停著不動時航向是雜訊）';

  @override
  String orTurnDeg(String deg) {
    return '或轉 $deg°';
  }

  @override
  String get inputTapHint => '點擊輸入';

  @override
  String get callCommentEmpty => '未填寫 · 點這裡輸入';

  @override
  String get noticeTitle => '公告';

  @override
  String get noticeEmpty => '暫無公告';

  @override
  String get noticeLoading => '正在取得…';

  @override
  String get noticeReadMore => '查看全文';

  @override
  String noticeCached(String ago) {
    return '快取 · $ago';
  }

  @override
  String noticeOfflineCache(String time) {
    return '離線快取 · $time（連網後會自動更新）';
  }

  @override
  String get timeJustNow => '剛剛';

  @override
  String get refresh => '重新整理';

  @override
  String get noticeEntryDesc => '查看官網發布的最新公告';

  @override
  String get ossLicenseSection => '開源與授權';

  @override
  String get creditsSection => '致謝名單';

  @override
  String get guideTitle => '功能導覽';

  @override
  String get guideGotIt => '知道了';

  @override
  String get guideShowAgain => '重看本頁引導';

  @override
  String get guideHomeTitle => '主頁 · 地圖與臺站';

  @override
  String get guideHomeBody => '點一個臺站看它的軌跡與詳情；底部按鈕把你的位置送出去（需先連線）。';

  @override
  String get guideImmersiveTitle => '沉浸地圖';

  @override
  String get guideImmersiveBody => '全螢幕看臺站：雙指縮放、單指拖曳，左下角可切換「跟隨自己」，左上角返回。';

  @override
  String get guideMessagesTitle => '訊息';

  @override
  String get guideMessagesBody => '輸入呼號即可開聊；右上角能建群組、發廣播。收不到回覆時，先確認頂部已連線。';

  @override
  String get guideDeviceTitle => '裝置與資料來源';

  @override
  String get guideDeviceBody =>
      '選資料從哪來（APRS-IS / TNC / 音效卡）以及用哪條鏈路發射。藍牙 TNC 要先去「裝置」子頁配對。';

  @override
  String get guideSettingsTitle => '設定';

  @override
  String get guideSettingsBody =>
      '八類入口：電台、信標、連線、顯示、裝置、資料、進階、更新。改完的設定立刻生效，不需要重啟。';

  @override
  String get guideOfflineMapTitle => '離線地圖';

  @override
  String get guideOfflineMapBody => '框選一塊區域下載圖磚，沒網路也能看地圖。下載可隨時暫停，之後接著下。';

  @override
  String get guideLogTitle => '系統日誌';

  @override
  String get guideLogBody => '收發包與鏈路事件都記在這裡。排查問題時先看這裡，右上角可以複製全部日誌。';

  @override
  String get guideBackupTitle => '備份與還原';

  @override
  String get guideBackupBody => '匯出設定檔，換機後一鍵還原。圖磚與翻譯快取不在備份內，需重新下載。';

  @override
  String get guideExportAdifTitle => '匯出 ADIF';

  @override
  String get guideExportAdifBody => '把收到的臺站位置匯出成 ADIF 檔，供日誌軟體匯入。可選時間範圍與模式。';

  @override
  String get guidePacketsTitle => '資料封包';

  @override
  String get guidePacketsBody => '原始收發報文列表，用來核對解析結果。點一行可以看到完整內容。';

  @override
  String get guideResetRow => '重新查看功能導覽';

  @override
  String get guideResetTitle => '重新查看功能導覽？';

  @override
  String get guideResetConfirm => '清空「已看過」記錄，各頁頂部的小提示卡會再出現一次。';

  @override
  String get guideResetButton => '重新顯示';

  @override
  String get guideResetDone => '功能導覽已重設';

  @override
  String get guideStationsTitle => '臺站列表';

  @override
  String get guideStationsBody => '收到的臺站都在這裡，可搜尋、排序、依距離篩選；列表與地圖共用同一份篩選條件。';

  @override
  String get guideTrackHistoryTitle => '軌跡回放';

  @override
  String get guideTrackHistoryBody => '依日期回放某個臺站當天走過的路線，拖動時間軸可以看每一段。';

  @override
  String get guideThemeTitle => '主題與介面';

  @override
  String get guideThemeBody => '換配色、背景圖、介面材質與縮放；改完立刻生效，可以在同一頁對比。';

  @override
  String get guideTranslateTitle => '翻譯';

  @override
  String get guideTranslateBody => '設定聊天自動翻譯的目標語言與介面。沒設介面時不會翻譯，這裡會說明怎麼設。';

  @override
  String get guideAudioTitle => '音效卡 TNC';

  @override
  String get guideAudioBody => '用耳機孔 / 音效卡收發 AFSK 報文：選音訊裝置、調音量與增益，先「測試音」再連線。';

  @override
  String get guideTncDeviceTitle => '藍牙 TNC';

  @override
  String get guideTncDeviceBody => '搜尋並配對藍牙 TNC；配對後回到「鏈路」頁把它選作資料來源。';

  @override
  String get guidePkwdwplTitle => '航點 連接器';

  @override
  String get guidePkwdwplBody =>
      '透過串列埠讀取電台輸出的航點語句（\$PKWDWPL / \$GPWPL）：選連接埠與鮑率，連上後地圖上會出現對方台站。';

  @override
  String get guideMoreInSettings => '之後可在「設定 → 重新查看功能導覽」裡再看';

  @override
  String get beaconCoarseFix => '網路定位中 · 暫不自動上報';

  @override
  String get beaconCoarseHint =>
      '目前定位來自網路（粗，誤差常達幾百公尺）—— 自動上報已暫停，GPS 恢復後自動繼續；期間仍可手動上報。';

  @override
  String get locationGarmin => '佳明 LiveTrack';

  @override
  String get hrCardTitle => '心率';

  @override
  String get hrCardSubtitle => '藍牙心率帶（標準心率服務），可隨信標一起上報';

  @override
  String get hrIncludeInBeacon => '信標附帶心率';

  @override
  String get hrIncludeHint =>
      '開啟後在位置包的備註裡加 HR=nn（APRS 的通行寫法，第三方地圖會當備註顯示）。沒有讀數時不會發 HR=0 —— 那會被收端當成「心率 0」而不是「沒測」。';

  @override
  String hrConnected(Object name) {
    return '已連線 $name';
  }

  @override
  String get hrWaitReading => '等待讀數（把心率帶貼緊皮膚）';

  @override
  String get hrSearch => '搜尋心率裝置';

  @override
  String get hrScanning => '正在搜尋…';

  @override
  String get hrStopScan => '停止搜尋';

  @override
  String get hrNoDevice => '沒有找到心率裝置。確認心率帶正在廣播（多數胸帶貼上電極片就開始廣播），並讓它離手機近一些。';

  @override
  String get hrConnect => '連線';

  @override
  String get hrDisconnect => '斷開';

  @override
  String get hrForget => '忘記該裝置';

  @override
  String get hrNotSupported => '本機不支援藍牙心率（該功能在 Android / iOS 版提供）';

  @override
  String get hrConflictWithTnc => '這個裝置正被 TNC / 航點 的藍牙鏈路使用，不能同時當心率帶';

  @override
  String get hrStrapHint =>
      '支援標準心率服務（0x180D）的胸帶／臂帶都行，例如 Polar H10、Garmin HRM、邁金、Coospo。TNC 走經典藍牙、心率走 BLE，兩條鏈路互不干擾。';

  @override
  String get garminCardTitle => '佳明 LiveTrack';

  @override
  String get garminCardSubtitle => '把佳明手錶的活動即時位置接進來，隨信標上報';

  @override
  String get garminUrlLabel => '分享連結';

  @override
  String get garminPaste => '從剪貼簿貼上';

  @override
  String get garminStart => '開始追蹤';

  @override
  String get garminStop => '停止追蹤';

  @override
  String get garminRunning => '追蹤中';

  @override
  String garminStats(Object n, Object t) {
    return '已轉發 $n 個點 · 最後更新 $t';
  }

  @override
  String get garminBadUrl =>
      '連結格式不對。請貼上完整的 LiveTrack 分享連結（含 /session/…/token/…）';

  @override
  String get garminNoPoints => '還沒有取到點。活動可能剛開始，或連結已過期。';

  @override
  String garminError(Object error) {
    return '抓取失敗：$error';
  }

  @override
  String get garminHowTo =>
      '怎麼拿到連結：在佳明 Connect App 裡打開該活動 → 分享 → 選「APRSlocus」（本應用已註冊系統分享入口），連結會自動填到這裡並開始追蹤；也可以手動複製連結後貼到上面。';

  @override
  String get garminSharedToast => '已收到佳明分享連結';

  @override
  String get garminOpen => '去設定';

  @override
  String get garminWebUnsupported =>
      'Web 版不支援（瀏覽器的跨域限制），請在 Android / Windows 版使用';

  @override
  String get hrForTncNote => '心率帶與 TNC 用的是兩套藍牙（BLE / 經典），可以同時連線';

  @override
  String get garminUrlHint => 'livetrack.garmin.com/session/…/token/…';

  @override
  String get beaconGarminSource => '佳明 LiveTrack 上報中';

  @override
  String beaconGarminNext(String s, String hr) {
    return '佳明上報 · $s · ❤$hr';
  }

  @override
  String get posSourceLabel => '位置來源';

  @override
  String get hrSourceLabel => '心率來源';

  @override
  String get ownSourcePhoneGps => '手機 GPS';

  @override
  String positionBeaconDetail(String grid, String detail) {
    return '位置信標 · 網格 $grid · $detail';
  }

  @override
  String beaconAttachedHr(String hr) {
    return '心率 $hr';
  }

  @override
  String get beaconAttachedNone => '未附帶心率';

  @override
  String get posSourceIdle => '未追蹤（未啟動定位）';

  @override
  String get ownSourceGarminLive => '追蹤中（手機 GPS 已讓位）';

  @override
  String get ownSourceGarminStale => '連結有效，但佳明沒有新點（暫時用不到）';

  @override
  String get ownSourceHrIdle => '未連線（點一下連線心率帶）';

  @override
  String hrLineHr(String hr) {
    return '心率 $hr';
  }

  @override
  String get garminShareNoLink => '分享的內容裡沒有找到佳明 LiveTrack 連結';

  @override
  String get hrFromGarmin => '心率來自佳明 LiveTrack（手錶）';

  @override
  String get sourceMovedHint => '電台鏈路（TNC、WLAN 電台、音效卡）在「設定 → 裝置」裡啟用';

  @override
  String get posSourcePrecedence =>
      '同時可用時的優先順序：模擬/手動位置 › 外接 GPS 模組 › 佳明（手錶有即時資料時）› 手機 GPS';

  @override
  String posSourceUsing(String src) {
    return '目前使用：$src';
  }

  @override
  String get posSrcSim => '模擬/手動位置';

  @override
  String get posSrcGarmin => '佳明 LiveTrack';

  @override
  String get posSrcPhone => '手機 GPS';

  @override
  String get posSrcNone => '未定位';

  @override
  String get garminNotStarted => '未開啟追蹤';

  @override
  String get garminAutoFilled => '已自動填入分享連結';

  @override
  String get garminLinkOk => '連結有效';

  @override
  String get beaconForceCoarse => '強制接受網路定位自動上報';

  @override
  String get beaconForceCoarseHint =>
      '預設不開啟：網路定位（基地台 / Wi-Fi）常偏幾百公尺，自動發出去等於向全網宣告一個錯座標。只有裝置沒有 GPS（平板 / 只有網路定位）時才建議打開 —— 打開後粗定位也會自動發射；地圖與軌跡仍照原樣過濾粗點，不會因此變亂。手動「立即上報」不受這個開關影響。';

  @override
  String beaconCoarseForced(String s) {
    return '網路定位（粗）· $s';
  }

  @override
  String get beaconCoarseForcedNote => '正在用網路定位（粗）上報';

  @override
  String get advancedMenu => '進階設定';

  @override
  String get aprsStatus => '獨立狀態報文';

  @override
  String get aprsStatusHint =>
      '這一點發的是**獨立一幀**狀態報文（`>` 開頭、不含座標、不會移動你在 aprs.fi 上的位置），與上面那行備註是兩種不同的 APRS 報文。留空則傳送內建的 APRSlocus 在線幀。';

  @override
  String get beaconAltLabel => '高度（公尺，留空跟隨定位）';

  @override
  String get beaconAltNone => '隨定位自動傳送 · 目前沒有海拔';

  @override
  String get beaconAltTip =>
      '填了就用手填的這個海拔（更可靠：無氣壓計機型、室內、只有網路定位時 GPS 海拔常不可用），留空則跟隨定位的海拔。傳送時按英尺編成 `/A=aaaaaa` 六位；這是臺站**海拔**，與下面 PHG 裡的「天線高度」（高於當地平均地面）是兩個不同的量。';

  @override
  String get beaconAltWillSend => '目前將發出：';

  @override
  String get beaconAntHeightLabel => '天線高度（英尺）';

  @override
  String get beaconGainLabel => '增益（dB）';

  @override
  String beaconPhgPreview(String phg) {
    return '報文中將包含：$phg';
  }

  @override
  String get beaconPhgTip =>
      '功率 / 天線高度 / 增益同屬一個 PHG 資料擴充，填了任一項就一起編碼送出（規範裡它是固定的 7 位元組欄位）。功率取不超過實際值的最大檔：25 W 報 25、30 W 也只報 25 —— 寫大了等於虛報覆蓋範圍。天線高度是「高於當地平均地面」，與上面自動傳送的 /A= 海拔是兩個不同的量。';

  @override
  String get beaconPhgOverrideHint =>
      '設定 PHG 後，位置報文中的速度、航向（方位角）會被 PHG 取代，無法顯示。';

  @override
  String get phgTitle => 'PHG 天線資訊';

  @override
  String get phgPower => '功率';

  @override
  String get phgHeight => '天線高度';

  @override
  String get phgGain => '增益';

  @override
  String get phgDirection => '方向';

  @override
  String get phgOmni => '全向';

  @override
  String get beaconPowerLabel => '功率（瓦）';

  @override
  String get txButton => '發射';

  @override
  String get txPartPosition => '位置報文';

  @override
  String get txPartStatus => '狀態報文';

  @override
  String txSent(String parts) {
    return '已發射：$parts';
  }

  @override
  String txNoFixKeptStatus(String parts) {
    return '已發射：$parts（還沒有定位，帶 PHG 的位置報文沒能發出）';
  }

  @override
  String connStatusSent(String call) {
    return '已連線 · 狀態報文已發送 ($call)';
  }

  @override
  String connTncStatusSent(String arg) {
    return 'TNC 已連線 · 狀態報文已發送 ($arg)';
  }

  @override
  String connAudioStatusSent(String call) {
    return '音訊已發射 · 狀態報文已發送 ($call)';
  }

  @override
  String get codeContribution => '貢獻程式碼';

  @override
  String get historyCharts => '折線圖';

  @override
  String get historyChartsShow => '顯示折線圖';

  @override
  String get historyChartsHide => '隱藏折線圖';

  @override
  String get historyChartHr => '心率';

  @override
  String get historyChartSpeed => '速度';

  @override
  String get historyChartDist => '里程';

  @override
  String get audioOutDevice => '播放裝置';

  @override
  String get audioInDevice => '擷取裝置';

  @override
  String get audioDeviceDefault => '系統預設';

  @override
  String get audioDeviceHint => '裝置已儲存；重新連接音訊連結後生效';

  @override
  String get tncTxSerial => '發射串口';

  @override
  String get tncTxSerialDefault => '與接收同一個';

  @override
  String get tncTxSerialHint => '已儲存。預設與接收共用一個埠；分開埠可避免 Windows 上讀寫爭用同一 COM 埠。';

  @override
  String get beaconBarStyle => '上報狀態列';

  @override
  String get beaconBarClassic => '經典';

  @override
  String get beaconBarDetailedOption => '詳細';

  @override
  String get beaconBarStyleTip =>
      '經典＝一行（狀態 + 立即上報）；詳細＝多一行判據：目前檔位、還差多少秒、距離打點還差多少公尺、轉彎還差多少度，並每秒更新一次。';

  @override
  String get beaconBarTierNetwork => '網路定位固定間隔';

  @override
  String get beaconBarTierSmart => '智能檔';

  @override
  String beaconBarTierSmartFrom(String speed) {
    return '智能檔 · ≥$speed km/h';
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
    return '轉彎 $cur° / $need°';
  }

  @override
  String beaconBarTurnLowSpeed(String speed) {
    return '轉彎待機 · 需 ≥$speed km/h';
  }

  @override
  String beaconBarTurnWait(String time) {
    return '轉彎待機 · $time 後可判';
  }

  @override
  String get netSymbol => '網路定位時的臺站圖示';

  @override
  String get netSymbolHint =>
      '純網路定位的點可能偏幾百公尺到幾公里，換一個圖示能讓別人一眼看出「這是網路標的位」。預設跟隨「我的符號」。';

  @override
  String get netSymbolFollow => '跟隨我的符號';

  @override
  String get extGpsStandby => '外接 GPS 優先時手機 GPS 待機';

  @override
  String get extGpsStandbyTip =>
      '外接 GPS（Garmin LiveTrack）推送資料時，停掉手機的定位以省電；外接失效時會自動切回手機 GPS，並在狀態列與日誌中說明。關掉它也不會讓位置變錯——位置優先順序本來就是「外接優先」。';

  @override
  String get sponsorEntry => '贊助與鳴謝';

  @override
  String get sponsorEntryDesc => '名單與贊助方式（伺服器與地圖流量都靠它）';

  @override
  String get connectingGitHub => '正在連線 GitHub';

  @override
  String get expandNotes => '展開全部';

  @override
  String get collapseNotes => '收合';

  @override
  String get hrAlarmCard => '心率異常告警';

  @override
  String get hrAlarmCardSub => '讀數越界時彈警告，可一鍵撥號或向附近臺站求助';

  @override
  String get hrAlarmEnabled => '啟用異常告警';

  @override
  String get hrAlarmEnabledTip =>
      '只提醒，不代替你行動：撥號與發求助都必須你親手按（誤報的代價不對稱）。判定用的是即時讀數，讀數過期時不會報警。';

  @override
  String get hrAlarmHighLabel => '上限（bpm）';

  @override
  String get hrAlarmHighTip =>
      '讀數達到或超過即告警。取值 80~240。這是「明顯不正常」而非運動區間，一般運動心率不該設在 150 以下。';

  @override
  String get hrAlarmLowLabel => '下限（bpm）';

  @override
  String get hrAlarmLowTip => '讀數達到或低於即告警（取值 20~100）。靜息心率偏低的人應向醫師確認後再改這個值。';

  @override
  String get hrAlarmTelLabel => '緊急號碼';

  @override
  String get hrAlarmTelTip => '告警時「撥打」用這個號碼，預設 120。不同地區/情境可改成 112 或隊友的號碼。';

  @override
  String get hrAlarmTitle => '心率異常';

  @override
  String hrAlarmBody(String bpm, String low, String high) {
    return '偵測到心率 $bpm bpm，超出你設定的 $low~$high 範圍。\n\n如果身體不適，請立即撥打急救電話；也可以向附近 100 公里內的臺站發出求助訊息，附近有火腿收到就能看到。';
  }

  @override
  String get hrAlarmDismiss => '我沒事';

  @override
  String get hrAlarmCall => '撥打急救電話';

  @override
  String get hrAlarmSendNearby => '向附近臺站求助';

  @override
  String get hrAlarmNoDialer => '這台裝置不能打電話';

  @override
  String get hrAlarmNoNearby => '附近 100 公里內沒有已知臺站';

  @override
  String get hrAlarmSendConfirmTitle => '確認傳送求助';

  @override
  String hrAlarmSendConfirmBody(String n, String calls) {
    return '將向最近的 $n 個臺站各發一則訊息：\n$calls\n\n這些訊息會出現在對方的手機上，請確認後再發。';
  }

  @override
  String hrAlarmSent(String n) {
    return '已向 $n 個臺站發出求助';
  }

  @override
  String hrAlarmNotif(String bpm) {
    return '心率異常 $bpm bpm';
  }

  @override
  String get locExtGpsActive => '外接 GPS 供位 · 手機 GPS 已待機';

  @override
  String get locExtGpsLost => '外接 GPS 已失效 · 改用導航手機 GPS';

  @override
  String get locPhoneGpsActive => '手機 GPS 已接管';

  @override
  String get linkNoServer => '還沒填伺服器位址 · 點一下去設定裡填';

  @override
  String get linkNoPasscode => '還沒填驗證碼 · 點一下去設定裡填';

  @override
  String get lifeGuard => '生命守護';

  @override
  String get lifeGuardSubtitle => '心率異常告警與求助入口';

  @override
  String get lifeGuardEntryDesc => '心率異常時告警、撥打急救、向附近臺站求助';

  @override
  String get lifeGuardBeta => '測試功能';

  @override
  String get lifeGuardIntroTitle => '這是什麼';

  @override
  String get lifeGuardIntroBody =>
      '連接外接心率裝置（藍牙心率帶或 Garmin LiveTrack）時，讀數越過你設的上/下限會彈出告警，並出現在系統通知列。告警裡給兩條路：撥打緊急電話，或向附近的臺站發出求助訊息。\n\n它只提醒、不代替你行動 —— 撥號與發求助都必須你親手按。誤報的代價是不對稱的：靜默不動只是錯過一次提醒，而自動發出去的求救會讓一群人真的出動。';

  @override
  String get lifeGuardCondTitle => '開啟條件';

  @override
  String get lifeGuardCondSubtitle => '滿足這些條件它才會說話';

  @override
  String get lifeGuardCondBody =>
      '① 上面的開關打開；② 外接心率裝置已連接、且在正常推送資料；③ 讀數**達到或越過**你設的上/下限；④ 距上次告警超過 3 分鐘。\n\n讀數過期時不報警（裝置斷開、Garmin 停止推送時讀數會被清空），恢復正常後告警自動收起 —— 不用管它。';

  @override
  String get lifeGuardNearbyNote =>
      '「向附近臺站求助」只在告警彈窗裡手動觸發：取 100 公里內**最近的 5 個**臺站各發一則簡訊 （`SOS HR=… 座標`），傳送前會再確認一次。它不會自動廣播，也不會代替你判斷該不該求助。';

  @override
  String get lifeGuardMovedHint => '已移到「設定 → 生命守護」';

  @override
  String get hrAlarmCurrent => '目前生效';

  @override
  String get hrAlarmRangeNote =>
      '可填範圍：上限 80~240、下限 20~100。這兩條線是「明顯不正常」，不是運動區間 —— 一般運動心率不該把上限設在 150 以下。';

  @override
  String get beaconIncludeSteps => '步數';

  @override
  String get stepsTodayLabel => '今日步數';

  @override
  String stepsCount(String n) {
    return '$n 步';
  }

  @override
  String get stepsUnsupported => '這台裝置沒有計步感測器';

  @override
  String get stepsNeedPermission => '需要授權才能讀取';

  @override
  String get stepsGrant => '授予「身體活動」權限';

  @override
  String get stepsGranted => '已授權，開始計步';

  @override
  String get stepsDenied => '未授權，步數讀不到';

  @override
  String get stepsHint =>
      '步數來自手機的計步感測器（硬體計數，比用加速度計估算準）。可以隨信標一起發出（`STEPS=`），對方也是 APRSlocus 時就能在運動排行榜裡看到你。';

  @override
  String get sportRank => '運動排行榜';

  @override
  String get sportRankDesc => '今日步數排行（基於信標裡的 STEPS=）';

  @override
  String get sportRankToday => '今日';

  @override
  String get sportRankEmpty => '今天還沒收到帶步數的 APRSlocus 信標。';

  @override
  String get sportRankNote =>
      '**口徑要說清**：這裡的排名只統計**本機收到的報文**（APRS-IS 的過濾範圍、射頻接收範圍決定你能看到誰），而且**對方要在信標裡開啟「步數」**才會出現 —— 所以這是一份「我聽得到的鄰居」的排行，不是全網排行。你自己那一行來自手機計步感測器。';

  @override
  String get sportRankNoSteps => '未附帶步數';

  @override
  String get sportRankMe => '我';

  @override
  String get sportRankEntryDesc => '今日步數排行（只統計本機收到的報文）';

  @override
  String get sportRankGateTitle => '要先自己打開才看得到';

  @override
  String get sportRankGateSubtitle => '這是一份互相可見的榜單';

  @override
  String get sportRankGateBody =>
      '榜單上每一個數字都是**別人主動發出來的**（信標備註裡的 `STEPS=`）。只收不發的人拿得到別人的步數，卻不貢獻自己那一份 —— 所以這裡改成互相可見：**你開了上傳，才看得到別人上傳的**。';

  @override
  String get sportRankGateWhatSent =>
      '打開後會發出什麼：信標備註裡多一個 `STEPS=<今天步數>`（與 `TRV:`/`ODO:` 同類的非標準欄位，只在真有步數時發）。對方也是 APRSlocus 時才看得懂。';

  @override
  String get sportRankGateEnable => '打開上傳，查看榜單';

  @override
  String get downloadAlreadyRunning => '已經有一個下載在進行';

  @override
  String get downloadCancel => '取消下載';

  @override
  String get downloadCanceled => '已取消下載';

  @override
  String get downloadBackgroundHint =>
      '可以離開這一頁或把應用切到背景，下載會繼續（進度也在通知列裡）。但應用程式行程被系統結束時會中斷。';

  @override
  String notifUpdateDownload(String tag, String pct) {
    return '正在下載更新 $tag · $pct%';
  }

  @override
  String get notifUpdateReady => '更新包已下載 · 開啟更新頁安裝';

  @override
  String get notifUpdateFailed => '更新包下載失敗';

  @override
  String get sportRankGateNoSensor =>
      '這台裝置沒有計步感測器：開關打開也**不會真的發出步數**（本來就沒有步數可發）。打開它只是讓你能看別人的榜單 —— 這沒問題，看得到別人是因為你同意了「互相可見」這套規則。';

  @override
  String get stepsWaiting => '等待步數資料 · 走幾步就會出現';

  @override
  String get crashCard => '碰撞與摔倒偵測';

  @override
  String get crashCardSub => '用手機加速度判斷，偵測到就提醒（測試）';

  @override
  String get crashEnabled => '啟用碰撞/摔倒提醒';

  @override
  String get crashHowItWorks =>
      '判據分兩種：**摔倒**要①先有一段自由落體（失重，總加速度接近 0）②落地衝擊③之後連續 12 秒幾乎沒有運動；**碰撞**沒有失重可依據，就要求那次衝擊**明顯更狠**（約為靈敏度的兩倍），再加「之後連續 12 秒幾乎不動」。\n\n為什麼要這些條件：只看一個尖峰的話，**把手機放在桌上稍微使勁、過減速帶、甩一甩**全都算 —— 一天響好幾次就沒人再看了。區分「摔倒（有失重）」與「碰撞（無失重、要更狠）」正是為了擋掉「放手機」這類日常動作。代價是**輕微碰撞不會提醒** —— 這個功能的定位是「人已經動不了了」，不是「發生過撞擊」。';

  @override
  String get crashNoSensor => '這台裝置沒有加速度計，無法偵測';

  @override
  String get crashPending => '偵測到衝擊，正在觀察';

  @override
  String get crashFalsePositive =>
      '**它會誤報**：過減速帶之後剛好停了 12 秒（等紅燈）就滿足兩段判據。提醒裡第一個按鈕就是「我沒事」，按掉即可，不影響其它功能。';

  @override
  String get crashAlarmTitle => '偵測到疑似碰撞或摔倒';

  @override
  String get crashAlarmBody =>
      '手機偵測到一次強烈的衝擊，之後一直沒有明顯移動（約 12 秒）。\n\n如果你沒事，按「我沒事」即可；如果身體不適或無法行動，請立即撥打急救電話，或向附近 100 公里內的臺站發出求助訊息。\n\n**這是啟發式判斷，不是工程級碰撞偵測**。';

  @override
  String get crashNotif => '生命守護：偵測到疑似碰撞';

  @override
  String get icomLanTitle => 'WLAN 電台直連';

  @override
  String get icomLanEnable => '啟用 WLAN 電台直連';

  @override
  String get icomLanHost => '電台 IP';

  @override
  String get icomLanPort => '控制埠';

  @override
  String get icomLanUsername => '使用者名稱（Network User）';

  @override
  String get icomLanPassword => '密碼（Network User）';

  @override
  String get icomLanHint =>
      '在電台 WLAN 設定裡開啟遙控並設定 Network User 名稱/密碼，手機與電台保持同一網段。WLAN 電台區域網路音訊固定 12000 Hz。';

  @override
  String get codeContributionIcomLan => 'WLAN 電台直連';

  @override
  String get honorCelebrateTitle => '恭喜獲得新榮譽';

  @override
  String get honorCelebrateOk => '太棒了';

  @override
  String confirmSendToGroup(String group) {
    return '確認傳送到 $group？';
  }

  @override
  String confirmInviteMember(String call) {
    return '確認邀請 $call 加入群聊？';
  }

  @override
  String confirmCreateGroup(int n) {
    return '確認建立群聊並向 $n 位成員發出邀請？';
  }

  @override
  String get choosePackage => '選擇安裝包';

  @override
  String get pkgRecommended => '建議';

  @override
  String get choosePackageHint =>
      '64 位元套件用於絕大多數手機（應用程式內更新下載的是這個）；帶 _armeabi-v7a 的是 32 位元舊機型；_x86_64 只用於模擬器 / Chromebook。點一列會開啟該套件的下載網址。';

  @override
  String get lifeGuardStrongHint =>
      '告警會透過**高優先級系統通知**提醒（響鈴 / 震動 / 鎖屏橫幅），不只是應用程式內彈窗 —— 手機放在口袋或沒看螢幕時，彈窗是看不見的。請確認系統允許本應用程式通知，並關閉該通知管道的勿擾。';

  @override
  String get crashSensitivity => '偵測靈敏度';

  @override
  String get crashSensGentle => '靈敏';

  @override
  String get crashSensStandard => '標準';

  @override
  String get crashSensFirm => '抗顛簸';

  @override
  String get crashSensHint =>
      '靈敏度決定「多大的衝擊才算數」：摔倒按此閾值，碰撞則要求約兩倍。手機放褲袋騎車，正常顛簸就用「抗顛簸」；固定在車把上同理。預設「標準」。靈敏度只影響**偵測**（哪個撞擊算數），不影響後續的告警動作。';

  @override
  String get crashFallAlarmTitle => '偵測到疑似摔倒';

  @override
  String get crashFallAlarmBody =>
      '手機先自由落體、隨後一次落地衝擊，再之後一直沒有明顯移動（約 12 秒）—— 這是摔倒的典型加速度特徵。\n\n如果你沒事，按「我沒事」即可；如果身體不適或無法行動，請立即撥打急救電話，或向附近 100 公里內的臺站發出求助訊息。\n\n**這是啟發式判斷，不是工程級偵測**。';

  @override
  String get crashKindHint =>
      '會區分**碰撞**與**摔倒**：摔倒幾乎總是先有一段自由落體（失重，總加速度接近 0），再是落地衝擊；車禍撞擊沒有那一段。所以判據是 —— 有失重就按「摔倒」（用靈敏度閾值）；沒有失重就按「碰撞」，並要求衝擊約兩倍於閾值才認（這樣「把手機放在桌上」這類動作不會誤報）。這只是把判斷說得更準，兩類的處理方式完全一樣（都是我沒事 / 打電話 / 求助）。';

  @override
  String get stationRetention => '台站保留天數';

  @override
  String get stationRetentionTip =>
      '超過這個天數沒再聽到的台站，會在啟動時自動清理。0 = 關閉自動清理（仍可手動清理）。收藏 / 手動新增 / 你自己的台站永不清理。';

  @override
  String get pruneOldData => '清理過時台站';

  @override
  String get pruneOldDataDesc => '依天數清理長期沒再聽到的台站，只留下還有用的';

  @override
  String get pruneHint => '只清理一般台站；收藏與手動新增的台站會保留。清理不可恢復。';

  @override
  String get pruneNone => '沒有需要清理的台站';

  @override
  String pruneConfirm(String n, String m) {
    return '將清理 $n 天沒再聽到的 $m 個台站（收藏 / 手動新增的會保留），此操作不可恢復。';
  }

  @override
  String pruneDone(String n) {
    return '已清理 $n 個過時台站';
  }

  @override
  String get retentionOff => '未啟用自動清理（保留天數為 0）；可手動清理，或先設定保留天數';

  @override
  String prunePreview(String n) {
    return '將清理 $n 個';
  }

  @override
  String nDays(String n) {
    return '$n 天';
  }

  @override
  String get retentionDaysOff => '關閉（不自動清理）';

  @override
  String get pruneWithin => '清理多少天前的台站';

  @override
  String get pruneWithinTip =>
      '手動清理使用的天數，與上面的自動清理保留天數**相互獨立** —— 選幾天就只清掉「這麼多天沒再聽到」的一般台站。';

  @override
  String get prunePickDays => '請先選擇天數';

  @override
  String get factoryReset => '清除所有資料並重新初始化';

  @override
  String get factoryResetDesc => '連呼號與所有設定一起清除，重新執行首次引導';

  @override
  String get factoryResetIntro => '把本應用程式恢復到「剛安裝」的狀態：';

  @override
  String get factoryResetCallsign => '呼號與 SSID';

  @override
  String get factoryResetSettings => '伺服器、信標、介面等全部設定';

  @override
  String get factoryResetWarn => '此操作不可恢復，且會重新執行首次引導。建議先匯出一次備份。';

  @override
  String get factoryResetButton => '清除所有資料並重新初始化';

  @override
  String get factoryResetConfirm =>
      '將清除呼號、伺服器、信標與介面等**全部設定**，以及台站、訊息、日誌、軌跡等**全部資料**，然後重新執行首次引導。此操作**不可恢復**。確定繼續嗎？';

  @override
  String get reportActions => '上報';

  @override
  String get reportNow => '立即上報';

  @override
  String get reportAutoStart => '開啟自動上報';

  @override
  String get reportAutoStop => '停止自動上報';

  @override
  String get reportTagAuto => '自動';

  @override
  String get reportTagOnce => '單次';

  @override
  String get reportStatusAuto => '自動上報中';

  @override
  String get reportStatusOnce => '單次上報';

  @override
  String get reportToggleHint =>
      '點一下切換：自動上報＝按間隔 / 距離 / 轉彎自動發射；單次上報＝只有點「立即上報」才發射（兩者都可以隨時手動發一次）。';

  @override
  String get reportRfEnabledToast => '已開啟射頻信標並開始自動上報';

  @override
  String get reportEnabledToast => '已開啟自動上報';

  @override
  String get reportDisabledToast => '已停止自動上報，改為僅單次上報';

  @override
  String get autoReportEntryHint =>
      '開關隨時可在主介面改：地圖左下/底部的「自動 / 單次」按鈕點一下即切換，旁邊「立即上報」立即發一次。';

  @override
  String backupTracks(int n) {
    return '包含 $n 天的歷史軌跡';
  }

  @override
  String get sendPositionBeacon => '發射位置信標';

  @override
  String get strategyMap => '策略地圖';

  @override
  String get strategyMapHint => '與同群隊友分享標點、路線與集合點（經 APRS 訊息）';

  @override
  String get strategyPickGroup => '選擇群組';

  @override
  String get strategyNeedGroup => '請先加入或選擇一個群組';

  @override
  String get strategyNoGroup => '先加入一個群組才能使用策略地圖';

  @override
  String get strategyAddPoint => '標點';

  @override
  String get strategyAddLine => '劃線';

  @override
  String get strategyAddCircle => '畫圈';

  @override
  String get strategyAddRally => '集合點';

  @override
  String get strategyNavigate => '導航';

  @override
  String get strategyEditInfo => '編輯資訊';

  @override
  String get strategyDeleteItem => '刪除';

  @override
  String get strategyClearAll => '清空圖層';

  @override
  String get strategyClearConfirm => '清空本群分享的全部標點、路線與集合點？此操作會同步給所有隊友。';

  @override
  String get strategyLabel => '名稱';

  @override
  String get strategyLabelHint => '為這個點起個名（可選）';

  @override
  String get strategyRadius => '半徑（公尺）';

  @override
  String get strategyRadiusHint => '半徑（公尺），例如 800';

  @override
  String get strategySend => '分享';

  @override
  String get strategyShared => '已分享至群組';

  @override
  String get strategyEmpty => '圖層還是空的 —— 用下方工具放一個標點或集合點';

  @override
  String get strategySnapshot => '同步';

  @override
  String get strategyLineHint => '依次點擊地圖放點（至少 2 個），點「完成」結束';

  @override
  String get strategyNeedTwoPoints => '劃線至少需要兩個點';

  @override
  String strategyItemOf(String call) {
    return '由 $call 分享';
  }

  @override
  String get strategyPan => '平移';

  @override
  String get strategySendFailed => '已顯示，但未傳送成功（請檢查連線）';

  @override
  String get strategyTeammates => '隊友位置';

  @override
  String strategyTeammateOf(String call) {
    return '$call 的位置';
  }

  @override
  String get strategyColor => '顏色';

  @override
  String get strategyColorDefault => '預設';

  @override
  String get strategySeeInMap => '點擊查看策略地圖';

  @override
  String strategySharedItem(String call, String kind) {
    return '$call 共享了一個$kind';
  }

  @override
  String get strategyRetry => '重發未確認';

  @override
  String get strategyRetryAll => '重發全部';

  @override
  String strategyAckPending(int n) {
    return '$n 幀未被確認（射頻丟包時點重發）';
  }

  @override
  String get strategyAckOk => '隊友已確認收到';

  @override
  String get strategyRetryNone => '沒有未確認的幀';

  @override
  String get groupRfNotice =>
      '射頻模式：群聊與策略幀都按廣播發送，隊友守聽同一頻段即可收到。策略幀需隊友回執確認，丟包時在策略地圖頁點重發。';

  @override
  String get chatNeedConnect => '未連接伺服器，無法傳送；請先連接資料來源。';

  @override
  String strategyUpdatedItem(String call, String kind) {
    return '$call 更新了$kind';
  }

  @override
  String strategyDeletedItem(String call, String kind) {
    return '$call 刪除了$kind';
  }

  @override
  String strategyClearedMsg(String call) {
    return '$call 清空了共享圖層';
  }

  @override
  String get sendLocation => '傳送位置點';

  @override
  String get needFixToSendLocation => '還沒有定位，暫時無法傳送位置點';

  @override
  String get msgLocation => '位置點';

  @override
  String get locationTapToView => '點擊在地圖查看';

  @override
  String get locationPickTitle => '選點傳送位置點';

  @override
  String get locationPickHint => '在地圖上點擊要傳送的座標';

  @override
  String get locationMyPos => '我的位置';

  @override
  String locationSendTo(String call) {
    return '傳送給 $call';
  }

  @override
  String get chatMore => '更多';

  @override
  String get stationTapToView => '點擊查看台站';

  @override
  String get locationPickStations => '選擇台站';

  @override
  String get locationSearchHint => '搜尋呼號 / 別名';

  @override
  String get locationNoStation => '沒有符合的台站';

  @override
  String get locationPrevPage => '上一頁';

  @override
  String get locationNextPage => '下一頁';

  @override
  String get shareStation => '分享台站';

  @override
  String get shareStationPick => '傳送到哪個會話？';

  @override
  String shareStationSent(String call) {
    return '已分享 $call';
  }

  @override
  String locationPageInfo(String n, String m) {
    return '第 $n / $m 頁';
  }

  @override
  String get packetSource => '來源';

  @override
  String get packetSrcLocal => '本機';

  @override
  String get packetSrcAprsIs => 'APRS-IS';

  @override
  String get packetSrcTnc => 'TNC';

  @override
  String get packetSrcAudio => '音效卡';

  @override
  String get packetSrcK10 => 'K10';

  @override
  String get packetSrcK10History => 'K10 歷史補錄';

  @override
  String get packetSrcPkwdwpl => 'Kenwood';

  @override
  String get audioTxAmplitude => '輸出幅度（0.05~1.0）';

  @override
  String get audioTxAmplitudeTip =>
      '發射波形的相對幅度。削頂（≥99%）會產生諧波、直接毀掉 FSK 頻譜；過低則對端信噪比不夠。預設 0.6 留約 4dB 餘量；接電台時先試 0.5~0.7，再看「發射體檢」的峰值。';

  @override
  String get audioTxSourceRow => '發射來源';

  @override
  String get audioTxSourceYes => '是本鏈路';

  @override
  String audioTxNotSourceWarn(String src) {
    return '音訊鏈路已連上，但目前發射來源不是它 —— 訊息與信標會從「$src」發出。需要從音訊發射時，去「設定 → 裝置」把音訊選為發射來源。';
  }

  @override
  String get audioTxPttHint =>
      '音訊鏈路不會去按電台的 PTT —— 它只是播放一段 AFSK 音訊。要讓電台真的發射，必須由電台自己鍵控：把電台設為 VOX 聲控發射，或用支援聲控/資料埠PTT 的接線。若電台一直不發射，先查這一條。';

  @override
  String get updateChannelAliyunHint => '⚠️ 由開發團隊付費，請少量使用 🙏';

  @override
  String get connectingAliyun => '正在透過阿里雲 OSS 檢查更新 ☁️';

  @override
  String get icomAudioSampleRate => '音訊取樣率';

  @override
  String get icomAudioFmtValue => '12000 Hz (LPCM 16-bit 單聲道)';

  @override
  String get icomLanHotspotRoutingHint =>
      '連上電台熱點後，電台資料會綁定到 Wi-Fi 區域網路，行動數據仍用於 APRS-IS 上網；若系統把這條熱點當成預設上網通道，請在該 Wi-Fi 的進階設定裡關閉「自動切換網路」。';

  @override
  String get posSrcSpp => '外接 GPS 模組';

  @override
  String get locationExtGps => '外接 GPS（藍牙）';

  @override
  String get dataSourceNmeaGps => '外接 GPS（藍牙）';

  @override
  String get dataSourceNmeaGpsDesc =>
      '讀取 GPS 模組輸出的 NMEA 0183 定位語句，作為本機位置來源（只收不發）';

  @override
  String get dataSourceNmeaGpsHint =>
      '這條鏈路供的是本機位置（不是別人的報文）：接上後位置優先用它，模組斷流 30 秒後自動交回手機 GPS';

  @override
  String get extGpsDeviceTitle => '外接 GPS';

  @override
  String get extGpsDeviceDesc =>
      '藍牙 SPP / K10 Pro BLE (Android) / 串列埠上的 NMEA 0183 位置來源';

  @override
  String get extGpsBindTitle => '裝置與連線';

  @override
  String get extGpsBindSubtitle => '掃描已配對裝置並綁定（藍牙權限與其它鏈路共用）';

  @override
  String get extGpsTip =>
      '接上後位置優先用模組（常架在車頂或窗外，比手機與手錶準）；拿不到新定位 30 秒後自動交回手機 GPS。';

  @override
  String get extGpsReadOnly => '只收不發：模組只輸出位置，不參與發射';

  @override
  String get extGpsStatTitle => '定位接收';

  @override
  String extGpsStats(String rx) {
    return '已收定位 $rx 條';
  }

  @override
  String get extGpsStatNoFix => '語句有效但還沒定上';

  @override
  String get extGpsStatMismatch => '校驗和不符';

  @override
  String get extGpsStatRejected => '丟棄/無效語句';

  @override
  String get extGpsStatIgnored => '其它 NMEA 語句（已忽略）';

  @override
  String get extGpsSatellites => '衛星';

  @override
  String get extGpsAccuracy => '精度';

  @override
  String get extGpsWaitingFix => '已連線，正在搜星（還沒有一次可用定位）';

  @override
  String get extGpsSilent => '已連線，但沒有收到任何語句（檢查供電 / 是否被別的應用佔用）';

  @override
  String get extGpsLogEmpty => '暫無外接 GPS 日誌';

  @override
  String get ownSourceExtGpsLive => '外接模組供位（手機 GPS 已讓位）';

  @override
  String get deviceInUseByOther => '已被其它鏈路佔用，不能重複綁定';

  @override
  String get extGpsStrictChecksum => '嚴格校驗和（不符即丟棄）';

  @override
  String get extGpsStrictChecksumTip =>
      '預設開啟：GPS 模組按標準送語句，校驗和不符基本上只有線路雜訊一種解釋 ——整條丟棄，別讓一個壞位元把定位帶偏。少數雜牌模組確實會送錯校驗和，那時把這裡關掉（丟棄條數與日誌會一直顯示）。';

  @override
  String get beaconSppSource => '外接 GPS 上報中';

  @override
  String beaconSppNext(String s) {
    return '外接 GPS 上報 · $s';
  }

  @override
  String get linkScanAction => '掃描裝置';

  @override
  String get linkConnectAction => '連接裝置';

  @override
  String get linkBoundDevice => '已綁定裝置';

  @override
  String get linkNotBound => '未綁定裝置';

  @override
  String get linkNoPaired => '未找到裝置 · 請先在系統藍牙設定裡配對，或插上 USB 序列埠線（OTG）';

  @override
  String get beaconIncludeSats => '衛星數';

  @override
  String get beaconSatsNow => '目前衛星數';

  @override
  String get beaconSatsHint =>
      '衛星數來自正在供位的那個來源 —— 手機 GPS（Android）或外接 GPS 模組（GGA 語句）。SAT=nn 是非標準備註欄位（與 STEPS= 同類），第三方地圖只會當備註文字顯示；來源不提供這個值時不會發送，而不是發一個 0。';

  @override
  String get extGpsFixTitle => '目前定位';

  @override
  String get extGpsFixSubtitle => '模組最近報上來的這一條定位 —— 座標與齡期是這一頁最該盯的兩個數';

  @override
  String get extGpsFixAge => '最近定位';

  @override
  String get extGpsFixType => '定位類型';

  @override
  String get extGpsFixType2d => '二維定位（2D）';

  @override
  String get extGpsFixType3d => '三維定位（3D）';

  @override
  String get extGpsFixTypeNoFix => '未定位（GSA 說還沒定上）';

  @override
  String get extGpsFixTypeNone => '模組沒報（不發 GSA）';

  @override
  String get extGpsFixUtc => '模組時間（UTC）';

  @override
  String get extGpsFixSource => '觸發語句';

  @override
  String get extGpsFixRaw => '最近語句';

  @override
  String get extGpsFixHint =>
      '精度是依 HDOP 估算的（≈ HDOP × 5 m），不是實測值；定位類型來自 GSA 語句，只發 RMC/GGA 的模組沒有這一項；「模組時間」來自衛星，可能還沒同步上。';

  @override
  String get beaconSatsUnknown =>
      '目前來源未提供衛星數：網路定位（基地台 / Wi-Fi）本身沒有衛星，部分 Android 機型 / 系統也不返回該資料。';

  @override
  String get lockMapCenter => '鎖定地圖中心';

  @override
  String get unlockMapCenter => '取消鎖定地圖中心';

  @override
  String get partners => '夥伴';

  @override
  String get partnerAprsnetCnDesc => '信標不止，回響不息';

  @override
  String get serverMissing => '未設定';

  @override
  String get serverMissingWarning => '伺服器位址沒填 · 連不上 APRS-IS，先填一個伺服器位址再連線';

  @override
  String get historyExportGpx => '匯出 GPX';

  @override
  String get gpxRangeTitle => '選擇要匯出的時間範圍';

  @override
  String get gpxRangeToday => '今天';

  @override
  String get gpxRangeWeek => '最近 7 天';

  @override
  String get gpxRangeMonth => '最近 30 天';

  @override
  String get gpxRangeYear => '最近 1 年';

  @override
  String get gpxRangeCustom => '自訂時間';

  @override
  String get gpxRangeEmpty => '這個範圍裡沒有軌跡點。';

  @override
  String gpxExported(String days, String points) {
    return '已匯出 $days 天 · $points 個軌跡點';
  }

  @override
  String get gpxExportFailed => '匯出失敗，請檢查儲存權限或剩餘空間';

  @override
  String gpxSavedTo(String path) {
    return '已儲存到：$path';
  }

  @override
  String get permCheckTitle => '權限被關掉了';

  @override
  String get permCheckLocation => '定位權限沒開，地圖標不出位置，也不能上報。';

  @override
  String get permCheckNotify => '通知權限沒開，提醒和生命守護告警都看不到。';

  @override
  String get searchHistoryTitle => '最近搜過的';

  @override
  String get serverHistoryTitle => '最近連過的伺服器';

  @override
  String get serverAccountTitle => '帳號';

  @override
  String get serverAccountHint => '伺服器給的帳號';

  @override
  String get serverPasswordTitle => '口令';

  @override
  String get serverPasswordHint => '伺服器給的口令';

  @override
  String get serverAccountNote => '只有 APRSNETCN 這類伺服器要帳號和口令，標準 APRS-IS 留空就行。';

  @override
  String get acnSyncTitle => '同步 24 小時臺站';

  @override
  String get acnSyncLast => '上次同步';

  @override
  String acnSyncDone(String total, String added) {
    return '伺服器上有 $total 臺，新併入 $added 臺';
  }

  @override
  String get acnSyncNoAccount => '填了帳號和口令才能同步。';

  @override
  String get stationSource => '來源';

  @override
  String get acnCardTitle => 'APRSNETCN SERVER';

  @override
  String get acnCardSubtitle => '基於 APRSNETCN SERVER 協定的伺服器，收發都能走它。';

  @override
  String get acnLinkSwitch => 'APRSNETCN';

  @override
  String get acnLinkStatus => '連線狀態';

  @override
  String get acnLinkNote => '報文從你在鏈路卡片上勾選的那條發。這條鏈路收來的台站會標成來自伺服器，也不做閘道轉遞。';

  @override
  String get acnAccountNote => '伺服器發給白名單呼號的帳號密碼。留空就只按 passcode 收報文。';

  @override
  String get packetSrcAcn => 'APRSNETCN';

  @override
  String get acnLoginTitle => '登入';

  @override
  String get acnLoginOk => '已驗證';

  @override
  String get acnLoginRejected => '帳號或密碼不對';

  @override
  String get acnSyncNow => '立即同步';

  @override
  String get acnSyncing => '同步中…';

  @override
  String get acnSyncHint => '按下按鈕才拉，連上鏈路不會自己拉。';

  @override
  String get sourceGroupInternet => '網際網路連結';

  @override
  String get sourceGroupRadio => '電台鏈路';

  @override
  String get acnPageLead =>
      '一台基於 APRSNETCN SERVER 協定的 APRS-IS 伺服器。位址填在「設定 → 伺服器」裡，收發都走它。兩條鏈路可以同時在線，各收各的。';

  @override
  String get acnServerProto => '伺服器協定';

  @override
  String acnServerRetention(String hours) {
    return '位置保留 $hours 小時';
  }

  @override
  String get acnDefaultFilter => '預設訂閱';

  @override
  String get acnAllPackets => '全部報文';

  @override
  String get acnOpenMap => '臺站地圖';

  @override
  String get channelsSubtitle => '兩臺伺服器可以同時在線，報文兩邊各收一份。';

  @override
  String get acnOpenSettings => '位址與帳號';

  @override
  String get acnFilterTitle => '篩選';

  @override
  String get acnFilterSubtitle => '半徑內的臺站，加上你列的呼號。';

  @override
  String get acnFilterRadius => '半徑（公里）';

  @override
  String get acnFilterCalls => '再加上這些呼號';

  @override
  String get acnFilterCallsHint => '呼號，按 Enter 加上';

  @override
  String get txChannel => '發送渠道';

  @override
  String get txChannelHint => '報文只從這一條發。';

  @override
  String get translateProviderBili => 'B 站 Index-Translate';

  @override
  String get translateProviderBiliDesc => '免金鑰，免費。B 站公開的翻譯模型，公共介面不保證一直可用。';

  @override
  String get translateBiliUrl => '介面位址';

  @override
  String get translateBiliModel => '模型';

  @override
  String get translateBiliTip => '公共介面可能限流。自己部署時把位址和模型換成自己的。';

  @override
  String get txSourcePick => '用這條鏈路發送';

  @override
  String get acnPasscodeHint => '留空就用 APRS-IS 那條鏈路的 passcode';

  @override
  String get aprsIsServerTitle => 'APRS-IS 伺服器';

  @override
  String get aprsIsServerLead => '位址、埠與 passcode 都填在這裡。';

  @override
  String get aprsIsCardSubtitle => '登入參數與連線狀態';

  @override
  String get aprsIsEntryDesc => '位址、埠與 passcode';

  @override
  String get txKindPosition => '位置與狀態報文';

  @override
  String get notifLiveTitle => '即時通知';

  @override
  String get notifLiveHint =>
      '開啟後，Android 16 會把常駐通知提成狀態列那一小條，iPhone 上顯示在靈動島和鎖屏；顯示什麼在下面選。系統不支援時還是普通常駐通知。';

  @override
  String get notifTitle => '通知';

  @override
  String get notifStyleTitle => '通知顯示樣式';

  @override
  String get notifStylePlain => '普通常駐通知';

  @override
  String get notifStylePlainDesc => '通知列裡一條常駐通知，展開看全部文字。';

  @override
  String get notifStyleLive => '即時更新';

  @override
  String get notifDiag => '通知診斷';

  @override
  String get notifDiagDesc => '看這台手機支援不支援即時更新、焦點通知，缺哪一環。';

  @override
  String get notifStyleFocus => '小米焦點通知';

  @override
  String get notifStyleFocusDesc =>
      '小米、Redmi、POCO 上試小米的焦點通知（超級島）；沒有廠商許可時，照樣退回即時更新或普通通知。';

  @override
  String get notifLiveTextTitle => '即時更新的文字';

  @override
  String get notifLiveTextDefault => '預設';

  @override
  String get notifLiveTextCounts => '收發數';

  @override
  String get notifLiveTextGrid => '網格';

  @override
  String get notifLiveTextCourse => '朝向';

  @override
  String get notifLiveTextBeacon => '發射倒數';

  @override
  String get notifLiveOff => '這一檔暫時停用：在部分系統上它會把常駐通知弄沒。現在按普通常駐通知發。';

  @override
  String get notifLiveTextMsgs => '未讀訊息';

  @override
  String get notifLiveTextNear => '附近臺站';

  @override
  String get notifLiveTextSpeed => '速度';

  @override
  String get notifLiveTextAlt => '高度';

  @override
  String get notifLiveTextHr => '心率';

  @override
  String get notifLiveTextBatt => '電量';

  @override
  String get notifLiveTextTrip => '本次里程';

  @override
  String notifLiveNearShort(String n) {
    return '$n 臺';
  }

  @override
  String get consentTitle => '上傳與發射的單獨同意';

  @override
  String get consentLead => '開啟上傳或發射之前，先單獨確認下面三件事。';

  @override
  String get consentNatureTitle => '信息性質';

  @override
  String get consentNatureBody => '你即將上傳的內容包含行蹤軌跡，屬於《個人信息保護法》下的敏感個人信息。';

  @override
  String get consentNeedTitle => '必要性';

  @override
  String get consentNeedBody => 'APRS 功能依賴把位置發到公開網路，不存在不上傳就能實現同等功能的替代方式。';

  @override
  String get consentImpactTitle => '對個人權益的影響';

  @override
  String get consentImpactBody =>
      '數據進入 APRS-IS 後由第三方伺服器存儲，部分公開伺服器對位置的留存可達 180 天或更久。數據一旦進入公開網路，無法撤回，也無法刪除。';

  @override
  String get consentAgree => '我同意';

  @override
  String get consentScopeInternet => 'APRS-IS 信標上傳';

  @override
  String get consentScopeRf => '射頻信標發射';

  @override
  String get consentScopeIgate => 'iGate 轉發';

  @override
  String get consentAccept => '同意並開啟';

  @override
  String get consentCancel => '暫不開啟';

  @override
  String get consentPickOne => '至少勾選一項要開啟的功能。';

  @override
  String get consentPickAgree => '請先勾選「我同意」。';

  @override
  String get consentSection => '單獨同意';

  @override
  String get consentSectionHint => '關掉一項，對應的功能立刻停止發送新的數據。已經發出去的數據收不回來。';

  @override
  String get consentLogTitle => '同意日誌';

  @override
  String get consentLogEmpty => '還沒有記錄。';

  @override
  String get consentLogClear => '清除同意日誌';

  @override
  String get consentLogClearHint => '只清日誌，已經作出的同意不受影響。';

  @override
  String get consentLogCleared => '同意日誌已清除';

  @override
  String get consentActGrant => '同意';

  @override
  String get consentActRevoke => '撤回';

  @override
  String get autoStartTitle => '打開軟體時';

  @override
  String get autoStartNone => '不做操作';

  @override
  String get autoStartConnect => '自動連線';

  @override
  String get autoStartReport => '自動上報';

  @override
  String get autoStartNoneHint => '打開軟體後什麼都不做。';

  @override
  String get autoStartConnectHint => '打開軟體後自動連上伺服器，上報仍然要你自己點。';

  @override
  String get autoStartReportHint => '打開軟體後自動連上伺服器，並直接開始上報位置。';

  @override
  String get autoStartAskTitle => '要開啟嗎';

  @override
  String get autoStartAskConnect => '以後每次打開軟體都會自動連線伺服器。';

  @override
  String get autoStartAskReport => '以後每次打開軟體都會自動連線伺服器，並開始上報位置。';

  @override
  String get autoStartAskOk => '開啟';

  @override
  String get autoStartAskCancel => '取消';

  @override
  String get mvTitle => '需要更新';

  @override
  String mvBody(String min) {
    return '本版本已停止支援。更新到 $min 或更高版本之後才能繼續使用。';
  }

  @override
  String get mvCurrent => '目前版本';

  @override
  String get mvRequired => '最低版本';

  @override
  String get mvReason => '說明';

  @override
  String get mvUpdate => '去更新';

  @override
  String get mvExit => '結束應用程式';

  @override
  String get mvChecking => '正在檢查…';

  @override
  String get featureCat => '功能';

  @override
  String get featureCatDesc => '自選模組與精簡模式';

  @override
  String get featureLite => '精簡模式';

  @override
  String get featureLiteDesc => '只留 APRS 收發，介面換成極簡版面。';

  @override
  String get featureModules => '模組';

  @override
  String get featureLiteBlocks => '精簡模式下模組都關著，關掉精簡模式再選。';

  @override
  String get featureWeather => '天氣';

  @override
  String get featureTranslate => '翻譯';

  @override
  String get manualTitle => '使用手冊';

  @override
  String get ssidCustom => '自訂後綴';

  @override
  String get ssidCustomHint => '1–2 位數字或字母';

  @override
  String get ssidInvalid => '後綴只能是 1–2 位數字或字母';

  @override
  String get ssidUse => '用這個';

  @override
  String get icomTxTailLabel => '發射後置延遲 (Post TX Delay, ms)';

  @override
  String get cracCertTitle => '操作證書查詢';

  @override
  String get cracCertName => '姓名';

  @override
  String get cracCertNumber => '證書編號';

  @override
  String get cracCertId => '身分證件 ID';

  @override
  String get cracCertPrivacy => '姓名和證書編號只用於這次查詢驗證。伺服器不收集，軟體也不收集，結果只留在本機。';

  @override
  String get cracCertQuery => '查詢';

  @override
  String get cracCertQuerying => '查詢中…';

  @override
  String get cracCertResult => '查詢結果';

  @override
  String get cracCertNeedName => '先填姓名';

  @override
  String get cracCertNeedKey => '證書編號要填';

  @override
  String get cracCertNotFound => '沒有查到記錄';

  @override
  String get cracCertFailed => '查詢失敗：';

  @override
  String cracCertSaved(String call) {
    return '已記到呼號 $call';
  }

  @override
  String cracCertOtherCall(String call) {
    return '這條登記的是 $call，沒記到目前呼號';
  }

  @override
  String get cracCertType => '證書類別';

  @override
  String get cracCertCall => '呼號';

  @override
  String get cracCertPassDate => '通過日期';

  @override
  String get cracCertIssueDate => '核發日期';

  @override
  String get cracCertRegion => '地點';

  @override
  String get cracCertValid => '有效期至';

  @override
  String cracCertBadge(String type) {
    return '$type 類操作證';
  }

  @override
  String get cracCertInfo => '認證資訊';

  @override
  String get cracCertChecked => '查詢時間';

  @override
  String get cracCertClear => '清除認證資訊';

  @override
  String get cracCertClearAsk => '清除後這一頁不再顯示認證資訊，可以重新查。';

  @override
  String get cracCertClearDone => '已清除認證資訊';

  @override
  String get devLockTitle => '開發人員密碼';

  @override
  String get devLockTip => '已鎖定，長按輸入密碼';

  @override
  String get devLockWrong => '密碼不對';

  @override
  String get cracCertVerified => '已認證';

  @override
  String get gpsSampleTitle => 'GPS 取樣間隔';

  @override
  String gpsSampleSec(String s) {
    return '$s 秒';
  }

  @override
  String get historyRecord => '記錄歷史軌跡';

  @override
  String get historyEmptyOff => '記錄沒開。打開上面的開關才會記。';

  @override
  String get cracCertClosed => '暫不開放';

  @override
  String get cracCertWhyRequired => 'APRS-IS 協議 軟體開發者有責任與義務驗證軟體使用者為業餘無線電愛好者';

  @override
  String get cracCertEntry => '操作證驗證';

  @override
  String get cracCertVoluntary => '驗證自願，不驗證也能照常用。';

  @override
  String get cracCertLocal => '查詢由程式直接完成，沒有任何人工作業。結果只回本機，只保留是否通過和證書類別。';

  @override
  String get oobeCallInvalid => '呼號格式不對。常見的寫法是 BG7LZQ 或 JA1AA。';

  @override
  String get oobeSsidInvalid => '後綴只能是一位或兩位數字、字母。';

  @override
  String get oobeFinishLocal => '完成';

  @override
  String get oobeDoneTitle => '設定完成';

  @override
  String get oobeDoneLocalNote => '位址留空，現在是純本機模式。要連網去設定裡的伺服器。';

  @override
  String oobeDoneConnectNote(String link) {
    return '點完成後會連線 $link。';
  }

  @override
  String get oobeDoneSymbolLabel => '符號';

  @override
  String get oobeDoneUnset => '未填';

  @override
  String get oobeDoneMap => '看臺站';

  @override
  String get oobeDoneMapDesc => '地圖和臺站兩個頁籤裡是附近的臺站。';

  @override
  String get oobeDoneBeacon => '發位置';

  @override
  String get oobeDoneBeaconDesc => '連上之後，地圖頁底部有開始上報的按鈕。';

  @override
  String get oobeDoneManualDesc => '設定裡有使用手冊。裝置怎麼接、發不出去怎麼查都寫在裡面。';

  @override
  String get oobeRestore => '從備份還原';

  @override
  String get trayCloseToTray => '關閉視窗時最小化到系統匣';

  @override
  String get trayMenuShow => '顯示主視窗';

  @override
  String get trayMenuHide => '隱藏到系統匣';

  @override
  String get trayMenuQuit => '結束 APRSLocus';

  @override
  String get beaconFuzz => '定位模糊';

  @override
  String get beaconFuzzOff => '關';

  @override
  String get beaconFuzz200m => '約 200 公尺';

  @override
  String get beaconFuzz2km => '約 2 公里';

  @override
  String get beaconFuzz20km => '約 20 公里';

  @override
  String get subsTitle => '訂閱';

  @override
  String get subsLead => '盯住一個臺站、一個中繼，或者報文裡的一個詞。命中記在下面。';

  @override
  String get subsAdd => '加一條訂閱';

  @override
  String get subsKindStation => '臺站';

  @override
  String get subsKindDigi => '中繼';

  @override
  String get subsKindKeyword => '關鍵詞';

  @override
  String get subsFieldStation => '呼號，可省略 SSID';

  @override
  String get subsFieldDigi => '中繼或閘道呼號';

  @override
  String get subsFieldKeyword => '報文裡出現的詞';

  @override
  String get subsEmpty => '還沒有訂閱';

  @override
  String get subsEmptyNote => '加一條之後，命中的報文會出現在這裡。';

  @override
  String get subsHitsTitle => '命中記錄';

  @override
  String get subsNoHits => '還沒有命中。';

  @override
  String subsHitsCount(String n) {
    return '$n 條';
  }

  @override
  String get subsClear => '清空';

  @override
  String subsAdded(String v) {
    return '已訂閱 $v';
  }

  @override
  String subsExists(String v) {
    return '$v 已經訂閱過了';
  }

  @override
  String get subsRemoved => '已取消訂閱';

  @override
  String get subsMenuOn => '訂閱這個臺站';

  @override
  String get subsMenuOff => '取消訂閱';

  @override
  String get subsCopied => '已複製報文';

  @override
  String get msgSendId => '傳送 ID';

  @override
  String msgOtherSsid(String to) {
    return '該訊息由其他 SSID 接收，可以選用 $to 或本機 ID 傳送。';
  }

  @override
  String get beaconIncludeLoad => '電腦 CPU 與記憶體佔用';

  @override
  String get myOtherSsidLabel => '我的其他 SSID';

  @override
  String get ssidCmdActivate => '啟用';

  @override
  String get ssidCmdBeacon => '發信標';

  @override
  String get ssidCmdStop => '停止上報';

  @override
  String ssidCmdSent(String call, String cmd) {
    return '已發給 $call：$cmd';
  }

  @override
  String get ssidCmdNoLink => '鏈路沒連上，指令發不出去';

  @override
  String get msgRecvTitle => '訊息接收';

  @override
  String get msgRecvSsid => '其他 SSID 的訊息也收';

  @override
  String get subsRoleTitle => '看它做什麼';

  @override
  String get subsRoleSource => '自己發出的';

  @override
  String get subsRolePath => '經它中繼的';

  @override
  String get subsPacketTitle => '報文';

  @override
  String get subsPacketAll => '全部';

  @override
  String get subsPacketBeacon => '信標';

  @override
  String get subsPacketMessage => '訊息';

  @override
  String get subsHitSource => '發出';

  @override
  String get subsHitPath => '中繼';

  @override
  String get myOtherSsidNone => '還沒收到同一呼號的其他 SSID';

  @override
  String get subsEdit => '修改訂閱';

  @override
  String get subsNotify => '系統通知';

  @override
  String subsNotifyTitle(String value) {
    return '訂閱命中 · $value';
  }

  @override
  String subsNotifyMore(String n) {
    return '另有 $n 條';
  }

  @override
  String get coordFormat => '經緯度格式';

  @override
  String get coordFormatDec => '十進制度';

  @override
  String get coordFormatDm => '度分';

  @override
  String get coordFormatDms => '度分秒';

  @override
  String get mapCenterCoord => '中心經緯度';

  @override
  String get oobeServerSkip => '跳過，稍後在設定裡填';

  @override
  String get advChannels => '高階連線通道設定';

  @override
  String get codeContributionEncoding => '中文編碼相容';

  @override
  String get oobeFeatureTitle => '要哪些功能';

  @override
  String get oobeFeatureDesc => '關掉的模組不會出現在設定裡。以後想改，設定 → 功能。';

  @override
  String get historyOverlay => '歷史疊層';

  @override
  String get historyOverlayShare => '分享圖片';

  @override
  String get historyOverlayExport => '匯出圖片';

  @override
  String get historyOverlayExportFailed => '匯出圖片失敗';

  @override
  String get historyOverlayEmpty => '還沒有可疊加的軌跡。';

  @override
  String get historyOverlayAll => '全部顯示';

  @override
  String historyOverlaySummary(String days, String total, String km) {
    return '$days/$total 天 · $km';
  }

  @override
  String get powerSave => '省電模式';

  @override
  String get powerSaveTip => 'GPS 每 30 秒取一次位置，地圖上的臺站動畫停下。';

  @override
  String lowBatteryWarn(String level) {
    return '電量只剩 $level%，開省電模式？';
  }

  @override
  String get syncTitle => '雲端同步';

  @override
  String get syncLead => '訊息與歷史軌跡存到伺服器上，換裝置再拉回來。';

  @override
  String get syncAccount => '帳號';

  @override
  String get syncPassword => '口令';

  @override
  String get syncLogin => '登入';

  @override
  String get syncLogout => '登出';

  @override
  String syncLoggedIn(String call) {
    return '已登入 $call';
  }

  @override
  String get syncNeedLogin => '請先登入';

  @override
  String get syncMode => '同步方式';

  @override
  String get syncModeOff => '關閉';

  @override
  String get syncModeManual => '手動';

  @override
  String get syncModeAuto => '自動';

  @override
  String get syncModeAutoHint => '自動那檔啟動時拉一次，之後按上面的間隔跑。';

  @override
  String get syncMessages => '訊息';

  @override
  String get syncTracks => '歷史軌跡';

  @override
  String get syncNow => '立即同步';

  @override
  String get syncRunDone => '同步完成';

  @override
  String get syncClear => '清空雲端資料';

  @override
  String get syncClearHint => '伺服器上這個呼號的訊息、軌跡與備份全部刪掉，本機不動。';

  @override
  String get syncClearAsk => '確認清空雲端資料？';

  @override
  String get syncClearDone => '雲端資料已清空';

  @override
  String get syncPlainHint => '連線是明文 HTTP，口令與內容不加密。';

  @override
  String get syncLastAt => '上次同步';

  @override
  String get syncNever => '還沒同步過';

  @override
  String get syncFailed => '同步失敗';

  @override
  String syncTrackSummary(String days, String points) {
    return '$days 天 · $points 個點';
  }

  @override
  String syncMsgSummary(String n) {
    return '$n 條';
  }

  @override
  String get syncBackupElsewhere => '雲端備份在「備份與還原」頁裡上傳與取回。';

  @override
  String get syncNoWeb => '網頁版不能用';

  @override
  String get syncBusy => '正在同步';

  @override
  String get backupCloud => '雲端備份';

  @override
  String get backupCloudUpload => '存到雲端';

  @override
  String get backupCloudRestore => '從雲端取回';

  @override
  String get backupCloudHint => '雲端備份不帶歷史軌跡，軌跡在「雲端同步」裡單獨存。';

  @override
  String get backupCloudDone => '已存到雲端';

  @override
  String get backupCloudEmpty => '雲端還沒有備份';

  @override
  String get backupCloudFailed => '雲端操作失敗';

  @override
  String get syncServer => '伺服器';

  @override
  String get syncServerNow => '目前位址';

  @override
  String get syncServerHint => '換位址要重新登入，舊位址上的資料不搬。';

  @override
  String get syncCloudData => '雲端資料';

  @override
  String get syncAccountHint => '帳號就是伺服器接入名單裡那條，與「APRSNETCN」鏈路頁填的是同一個。';

  @override
  String get syncContent => '同步內容';

  @override
  String get syncContentHint => '兩個都關掉就只登入，不傳也不收。';

  @override
  String get syncAutoEvery => '自動同步間隔';

  @override
  String syncEveryMin(String n) {
    return '$n 分鐘';
  }

  @override
  String get syncDevicesTitle => '登入的裝置';

  @override
  String get syncDeviceThis => '本機';

  @override
  String get syncDeviceRemove => '移除';

  @override
  String get syncDeviceRemoved => '這台裝置已移除，它下次同步要重新登入。';

  @override
  String get syncBackups => '雲端備份';

  @override
  String syncBackupsCount(String n) {
    return '共 $n 份';
  }

  @override
  String get syncDeviceHint => '列表裡是登入過這台伺服器的裝置。移除一台，它下次同步要重新登入。';

  @override
  String get syncNoServer => '先在上面填 APRSNETCN 伺服器位址。';

  @override
  String get acnHttpPort => 'HTTP 埠';

  @override
  String updatePkgWelcomeTitle(String v) {
    return '歡迎更新到 $v';
  }

  @override
  String get updatePkgWelcomeBody =>
      '新版本已經裝好了。這次下載的安裝包還在「下載」資料夾裡，留著可以裝到別的裝置，刪掉能騰出空間。';

  @override
  String get updatePkgInDownloads => '在「下載」資料夾';

  @override
  String get updatePkgRemember => '以後也這樣處理，不再詢問';

  @override
  String get updatePkgDelete => '刪除安裝包';

  @override
  String get updatePkgKeep => '保留安裝包';

  @override
  String get updatePkgKept => '安裝包留在「下載」資料夾';

  @override
  String get updatePkgSigOk => '簽名已校驗';

  @override
  String get updatePkgSigBad => '安裝包簽名與本機不一致，已經刪掉。請從官方管道重新下載。';

  @override
  String get updatePkgSigUnknown => '讀不出安裝包的簽名，已經刪掉。請重新下載。';

  @override
  String get updatePkgNoFile => '「下載」裡找不到這個安裝包，請重新下載。';

  @override
  String get updatePkgAction => '安裝包處理';

  @override
  String get updatePkgAfterUpdate => '裝上新版後';

  @override
  String get updatePkgActionAsk => '每次詢問';

  @override
  String get updatePkgActionDelete => '自動刪除';

  @override
  String get updatePkgActionKeep => '一直保留';

  @override
  String get updatePkgSigChecking => '正在校驗簽名';

  @override
  String get updatePkgSigMismatch => '簽名與本機不一致';

  @override
  String get updateSigMismatchTitle => '簽名不一致，不能直接覆蓋安裝';

  @override
  String get updateSigMismatchHelp =>
      '這個安裝包與手機上的 APRSLocus 簽名不同，系統會拒絕安裝。2.2.0 起更換過簽名：如果你還在 2.1.x 或更早版本，請先在「備份」裡匯出資料，再解除安裝舊版，然後安裝新包。';

  @override
  String get updateSigGoBackup => '先去備份';

  @override
  String get updatePkgSigUnchecked => '讀不出簽名';

  @override
  String connectingChannel(String name) {
    return '正在連 $name';
  }

  @override
  String get updatePkgWhatsNew => '這一版改了什麼';

  @override
  String get updatePkgWelcomeHello => '新版本已經裝好了。';

  @override
  String get updatePkgDeleteTitle => '安裝包還要不要留';

  @override
  String get powerSaveOn => '省電模式已開啟';

  @override
  String get powerSaveTurnOff => '關掉省電模式';

  @override
  String get powerSaveNotice => '在介面上提示';

  @override
  String get msgResend => '訊息重發';

  @override
  String get msgResendTip => '對方沒回執時按下面的間隔重發。';

  @override
  String get msgResendGap => '重發間隔';

  @override
  String get msgResendTimes => '重發次數';

  @override
  String msgResendSeconds(String n) {
    return '每 $n 秒';
  }

  @override
  String msgResendCount(String n) {
    return '$n 次';
  }

  @override
  String msgResendPlan(String gap, String max) {
    return '每 $gap 秒重發 · 最多 $max 次';
  }

  @override
  String msgResendWaiting(String s, String done, String max) {
    return '$s 秒後重發 · 已重發 $done/$max 次';
  }

  @override
  String msgResendFailed(String max) {
    return '已重發 $max 次，未收到回執';
  }

  @override
  String msgResendOk(String times) {
    return '重發 $times 次後收到回執';
  }

  @override
  String get lowBatteryAsk => '電量低時提示開啟';

  @override
  String get msgResendTapRetry => '點一下再發';

  @override
  String get msgResendNoLink => '現在沒有可用的鏈路，發不出去。';

  @override
  String get msgResendStopped => '已取消重發';

  @override
  String get rigLinkTitle => 'Hamlib（電腦專用）';

  @override
  String get rigLinkLead =>
      '透過 rigctld 控制頻率、模式與 PTT。本機 rigctld 只能跑在 Windows / Linux / macOS；手機可連同一區域網路裡電腦或樹莓派的 rigctld。';

  @override
  String get rigConnection => '連線';

  @override
  String get rigAddr => '位址';

  @override
  String get rigAddrHint => '跑 rigctld 的那台機器';

  @override
  String get rigStatus => '狀態';

  @override
  String get rigFreqMhz => '頻率 (MHz)';

  @override
  String get rigMode => '模式';

  @override
  String get rigControl => '控制';

  @override
  String get rigApply => '設定到電台';

  @override
  String get rigPttTest => '發射 3 秒';

  @override
  String get rigConnectNow => '連線';

  @override
  String get rigTxLink => '發報';

  @override
  String get rigKeyTxTitle => '發報時按下 PTT';

  @override
  String get rigTxMode => '發射模式';

  @override
  String get rigTxModeKeep => '不改變';

  @override
  String get rigTxFreq => '發報頻率';

  @override
  String get rigDaemonCard => '本機 rigctld（電腦專用）';

  @override
  String get rigDesktopOnlyHint =>
      '手機 / 平板不能啟動本機 rigctld。請在下面的「連線」裡填執行 rigctld 的電腦或樹莓派位址（同一區域網路）；進階使用者也可在 Termux 裡自行執行 rigctld 後填 127.0.0.1。';

  @override
  String get rigDaemonSwitch => '由 APRSLocus 啟動';

  @override
  String get rigDaemonReuse => '沿用已執行的 rigctld';

  @override
  String get rigDaemonReuseHint =>
      '連接埠上已有 rigctld 時直接連它，不再啟動第二個去搶同一個序列埠；其他程式也應連這個 TCP 連接埠。';

  @override
  String get rigDaemonReused => '執行中（沿用既有）';

  @override
  String get rigDaemonEnableHint => '開啟後才需要型號、序列埠與鮑率；手機/平板不可用。';

  @override
  String get rigDaemonModel => '型號編號';

  @override
  String get rigDaemonDevice => '序列埠';

  @override
  String get rigDaemonBaud => '鮑率';

  @override
  String get rigDaemonPickModel => '從列表選擇型號';

  @override
  String get rigDaemonNoModels => '沒讀到型號列表：確認本機 rigctld 可用，或直接手填編號。';

  @override
  String get rigScanPorts => '掃描序列埠';

  @override
  String get rigNoPorts => '沒找到序列埠，可以手動輸入。';

  @override
  String get rigDaemonPtt => 'PTT 方式';

  @override
  String get rigAdvanced => '進階設定（鮑率 / PTT / 埠）';

  @override
  String get rigDaemonLog => 'rigctld 日誌';

  @override
  String get rigDaemonLogEmpty => '暫無輸出';

  @override
  String get rigDaemonState => '執行狀態';

  @override
  String get rigDaemonRunning => '執行中';

  @override
  String get rigDaemonStopped => '未執行';

  @override
  String get rigDaemonStarting => '正在啟動…';

  @override
  String get rigDaemonExe => '程式';

  @override
  String get rigDaemonRestart => '重新啟動 rigctld';

  @override
  String get rigDaemonNoBinary => '找不到 rigctld。裝一份 Hamlib，或改用上面的位址。';

  @override
  String get rigDaemonNoModel => '先填型號編號。';

  @override
  String get rigDaemonInUse => 'TCP 連接埠被佔用，但連線測試失敗。確認佔用該連接埠的是 rigctld，或換一個連接埠。';

  @override
  String get rigDaemonExited => 'rigctld 起來了又退出，型號或序列埠不對。';

  @override
  String get rigDaemonPortBusy =>
      '序列埠被其他程式佔用（Windows 的 COM 埠是獨占的）。請關閉 WSJT-X / flrig / HRD 等佔用該埠的程式，或讓它們統一連線本機 rigctld 的 TCP 連接埠。';

  @override
  String get rigDaemonTimeout => 'rigctld 在跑，但埠一直連不上。';

  @override
  String get rigDaemonFailed => 'rigctld 起不來。';

  @override
  String get rigDaemonUnsupported => '這個平台不能自己起 rigctld。';

  @override
  String get rigDaemonPort => '埠';

  @override
  String get ossHamlib => 'Hamlib · 電台控制';

  @override
  String get ossAllLicenses => '開源元件與授權';

  @override
  String get ossView => '檢視';

  @override
  String get ossBundledNote =>
      'Windows 安裝包內附 Hamlib 的 rigctld，按 GPL-2.0-or-later 分發。';

  @override
  String get onAirTitle => 'On-Air Friends';

  @override
  String get onAirOff => '未開啟';

  @override
  String get onAirNoFreq => '未設定頻率';

  @override
  String get onAirNeedServer => '需連線 APRS 伺服器';

  @override
  String onAirFriendCount(String n) {
    return '$n 個友台';
  }

  @override
  String get onAirLead => '守聽頻率寫進信標備註，開著 On-Air Friends 的人就能看到。';

  @override
  String get onAirEnable => '開啟 On-Air Friends';

  @override
  String get onAirFreq => '守聽頻率';

  @override
  String get onAirMode => '模式';

  @override
  String get onAirExtra => '附加參數';

  @override
  String get onAirExtraHint => '天線、功率，可以留空';

  @override
  String get onAirLegacyCompat => '相容舊版備註';

  @override
  String get onAirLegacyCompatHint => '同時寫舊版 OAF: 段，方便 2.1.5 及更早的用戶端讀取；備註會變長。';

  @override
  String get onAirSave => '儲存';

  @override
  String get onAirSaved => '已儲存';

  @override
  String get onAirFreqBad => '頻率填 145.500 這樣';

  @override
  String get onAirFriends => '線上友台';

  @override
  String get onAirEmpty => '30 分鐘內沒有收到開著的友台。';

  @override
  String get onAirFilterFreq => '依頻率篩選';

  @override
  String get onAirFilterAll => '全部';

  @override
  String get onAirQso => '約通聯';

  @override
  String get onAirQsoHint => '寫一句約通聯的話';

  @override
  String get onAirQsoSend => '傳送';

  @override
  String get onAirQsoSent => '已傳送';

  @override
  String get onAirQsoNoLink => '訊息鏈路沒連上，先在「伺服器」裡連一條。';

  @override
  String get onAirTtlNote => '30 分鐘內還在信標裡才算線上。';

  @override
  String get satQso => '衛星 QSO';

  @override
  String get satLead => '同步星曆後選一顆星，下一次過境會跟著信標發出去。';

  @override
  String get satSync => '同步星曆';

  @override
  String get satSyncOk => '星曆已更新';

  @override
  String get satSyncFail => '星曆沒取到，稍後再試';

  @override
  String get satSatellite => '衛星';

  @override
  String get satNextPass => '下次過境';

  @override
  String satPass(String pass, String el) {
    return '$pass · 最高 $el°';
  }

  @override
  String get satNoPass => '24 小時內沒有過境';

  @override
  String get satNeedSync => '先同步星曆';

  @override
  String get satEstimate => '過境時間按星曆估算，實際可能差幾分鐘。';

  @override
  String satFriend(String name, String pass) {
    return '$name $pass';
  }

  @override
  String onAirSameFreq(String n) {
    return '$n 人同頻';
  }

  @override
  String get mapOnlyOnAir => '只看 On-Air 友台';

  @override
  String get satAddTle => '新增衛星';

  @override
  String get satTlePaste => '貼上三行：名稱、兩行資料';

  @override
  String get satTleBad => 'TLE 格式不對';

  @override
  String get satDelete => '刪除';

  @override
  String get satCustom => '自訂';

  @override
  String get featureModeTitle => '模式與功能';

  @override
  String get featureModeDesc => '標準、輕便、精簡、APRS 衛星模式與模組開關';

  @override
  String get featureModes => '模式';

  @override
  String get satMode => 'APRS 衛星模式';

  @override
  String get satModeDesc => '過境、多普勒與衛星頻率；射頻路徑改用衛星路徑（預設 ARISS）。';

  @override
  String get satModeOpen => '開啟衛星面板';

  @override
  String get satElevation => '仰角';

  @override
  String get satRange => '距離';

  @override
  String get satRangeRate => '距離變化率';

  @override
  String get satUplink => '上行頻率';

  @override
  String get satDownlink => '下行頻率';

  @override
  String get satDoppler => '多普勒修正';

  @override
  String get satPath => '衛星路徑';

  @override
  String get satPathHint => '衛星模式下，TNC / 音訊的射頻路徑改用此值（ISS APRS 用 ARISS）。';

  @override
  String get satCopyDown => '複製下行頻率';

  @override
  String get satUseAsOnAir => '設為我的守聽頻率';

  @override
  String get satAos => '升起';

  @override
  String get satLos => '落下';

  @override
  String get satNoPosition => '先等定位，才能算仰角/方位。';

  @override
  String get satDopplerHint => '上行按到達衛星時落在標稱頻率補償；下行按實際接收頻率補償。';

  @override
  String get satCopied => '已複製';

  @override
  String get satPoint => '指向衛星';

  @override
  String get satPointHint => '按箭頭轉動手機；仰角是手機要抬起的高度。';

  @override
  String get satPointNoCompass => '本機沒有指南針，無法顯示相對方向。';

  @override
  String get satPointBelow => '衛星在地平線下，等下一次過境。';

  @override
  String get satPointTurnRight => '向右轉';

  @override
  String get satPointTurnLeft => '向左轉';

  @override
  String get satPointAligned => '方向已對準';

  @override
  String get satPointElev => '抬頭';

  @override
  String get satPointTarget => '目標方位';

  @override
  String get satMini => '小窗';

  @override
  String get satMiniOn => '小窗已開啟：切到其他應用也能一鍵發信標';

  @override
  String get satMiniOff => '小窗已關閉';

  @override
  String get satMiniPermission => '開啟小窗需要「顯示在其他應用上層」權限';

  @override
  String get satMiniUnsupported => '小窗僅支援 Android';

  @override
  String get satMiniTip => '開啟後小窗浮在其他應用上，顯示過境倒數、方位/仰角和多普勒頻率，並可直接發信標。';

  @override
  String get satSent => '已傳送';

  @override
  String get satCatalog => '衛星目錄';

  @override
  String get satPasses => '過境列表';

  @override
  String get satFavorites => '收藏';

  @override
  String get satFavHint => '過境列表只掃描收藏的衛星；點 ☆ 收藏，列表會跟著變。';

  @override
  String get satNoFavorites => '還沒有收藏衛星：先收藏幾顆，過境列表才有內容。';

  @override
  String get satFavAprs => '收藏 APRS 衛星';

  @override
  String get sat24h => '24 小時';

  @override
  String get sat48h => '48 小時';

  @override
  String get sat72h => '72 小時';

  @override
  String get satAutoDoppler => '自動多普勒';

  @override
  String get satAutoDopplerHint => '過境中每 2 秒把多普勒修正後的下行頻率寫進已連接的電台（需 rigctld）。';

  @override
  String get satTransponders => '轉發器';

  @override
  String get satNoTransponders => '這顆星沒有內建轉發器；可以手動填寫上/下行頻率。';

  @override
  String get satApply => '套用';

  @override
  String get satRigOff => '電台未連接：先在「電台控制」裡連上 rigctld';

  @override
  String get satHeading => '航向';

  @override
  String get satPhonePitch => '手機仰角';

  @override
  String get satTone => '亞音';

  @override
  String get satTune => '調到電台';

  @override
  String get satLinkNeeded => '衛星需要 TNC / 音訊射頻鏈路；目前是網路鏈路。';

  @override
  String get satAosNow => '衛星已升起！';

  @override
  String get satInPass => '過境中';

  @override
  String get satWaitAos => '等待過境';

  @override
  String get satPassOver => '過境已結束';

  @override
  String get onAirModeCustom => '自訂';

  @override
  String get onAirModeCustomHint => '模式，例如 FM';

  @override
  String get onAirModeBad => '模式只填字母數字和 + / .';

  @override
  String get qsyRequest => '改頻請求';

  @override
  String get qsySetMine => '設為我的守聽頻率';

  @override
  String get qsySetDone => '已設為守聽頻率';

  @override
  String get qsyAuto => '對方請求自動改頻（可以拒絕）';

  @override
  String get qsyNow => '對方請求立即改頻';

  @override
  String get qsyManual => '對方請求手動改頻';

  @override
  String get oobeAdImport => '從 APRSdroid 匯入';

  @override
  String get oobeAdImportHint =>
      '已裝過 APRSdroid？選擇它匯出的 .aprs 檔案，呼號、後綴、passcode 與伺服器一次帶過來。';

  @override
  String get oobeAdImportOk => '已從 APRSdroid 匯入設定';

  @override
  String get oobeAdImportBad => '這不是 APRSdroid 匯出的設定檔（請選擇 .aprs 檔案）';

  @override
  String get oobeAdImportRead => '讀取檔案失敗，請重新選擇';

  @override
  String get oobePasscodeAuto => '依呼號自動計算 passcode';

  @override
  String get oobePasscodeAutoHint =>
      'APRS-IS passcode 由呼號依公開規則算出，不需要申請。只想接收可留空（-1）。';

  @override
  String get oobePasscodeAutoDone => '已依呼號自動填入 passcode';

  @override
  String get oobeChinaTitle => '中國大陸操作員（選填）';

  @override
  String get oobeChinaDesc =>
      '已考取操作證可在這裡驗證：驗證成功會記錄到「電台」頁，並自動產生、填好 APRS-IS passcode；沒有證書或不想驗證可跳過（passcode 留空 = 只接收）。';

  @override
  String get oobeChinaVerify => '驗證操作證';

  @override
  String get oobeChinaConsent => '同意將姓名與證書編號用於本次查詢';

  @override
  String get oobeChinaDone => '驗證成功，已自動產生並填好 passcode';

  @override
  String get oobeChinaOtherCall => '證書登記的呼號與輸入不同，已依證書呼號填入';

  @override
  String get oobeChinaNeedCall => '請先在上方填寫呼號';

  @override
  String get settingsSearch => '搜尋設定';

  @override
  String get settingsSearchEmpty => '找不到符合的設定';

  @override
  String get settingsResults => '搜尋結果';

  @override
  String get settingsSectionDaily => '電台與連線';

  @override
  String get settingsSectionDisplay => '顯示與資料';

  @override
  String get settingsSectionFeatures => '功能與擴充';

  @override
  String get settingsSectionSystem => '系統與更新';

  @override
  String get settingsSectionSupport => '備份與支援';

  @override
  String get themeDesc => '配色 · 圖示 · 字型';

  @override
  String get oobeChinaPrompt =>
      '偵測到 B 呼號：驗證操作證後，軟體會自動產生並填好 APRS-IS passcode，不用自己找。';

  @override
  String get oobeChinaVerifyFree => '驗證操作證（自動產生 passcode）';

  @override
  String get oobeChinaSkipHint => '不驗證也能繼續；passcode 留空 = 只接收。';

  @override
  String get oobeChinaNoService =>
      '目前建置未設定操作證查詢服務，暫時無法線上驗證；passcode 可留空（只接收），或稍後在「電台」頁重試。';

  @override
  String get settingsLayoutTitle => '版面';

  @override
  String get settingsLayoutList => '列表';

  @override
  String get settingsLayoutClassic => '經典卡片';

  @override
  String get cracPasscodeGenerated => '已依呼號產生 APRS-IS passcode';

  @override
  String get settingsContents => '目錄';

  @override
  String get msgTxPath => '訊息傳送路徑';

  @override
  String get msgTxPathTip => '私訊、群發、位置查詢和回執都從這條鏈路發出。位置/狀態報文仍依上面的發射設定傳送。';

  @override
  String get beaconRateSection => '上報頻率';

  @override
  String get beaconContentSection => '上報內容';

  @override
  String get beaconStatusSection => '運作狀態';

  @override
  String get chatNew => '新增';

  @override
  String get chatSearchHint => '搜尋會話或呼號';

  @override
  String get chatNoResult => '沒有符合的會話';

  @override
  String get telemetryWaiting => '等待遙測資料';

  @override
  String get telemetryRawOnly => '未收到參數定義，顯示原始值';

  @override
  String get telemetryAnalog => '類比量';

  @override
  String get telemetryBits => '數位量';

  @override
  String get telemetryProject => '專案';

  @override
  String get aprsTelemetry => '遙測';

  @override
  String get startTitle => '開始使用';

  @override
  String get quickTipsTitle => '常用操作';

  @override
  String get tipMapGestures => '地圖：點臺站看詳情；長按臺站快速傳訊息；雙指縮放。';

  @override
  String get tipChatGestures => '會話：左滑刪除；長按進入管理；右上角＋新建會話 / 廣播 / 群組。';

  @override
  String get tipMessageActions => '訊息：長按泡泡複製、翻譯或重送；傳送失敗時點一下泡泡可再試。';

  @override
  String get tipCopyRaw => '封包 / 日誌：長按任一筆可複製原始報文。';

  @override
  String get tipSettingsSearch => '設定：頂部搜尋可直接找項目；子頁右上角目錄可跳到指定區塊。';

  @override
  String get tipBeacon => '發位置：先連線並取得定位，再點地圖 / 訊息頁的傳送按鈕。';

  @override
  String get chatEmptyHint => '點右上角＋開始新會話，或從左側選擇已有會話。';

  @override
  String get chatNoConvHint => '點右上角＋新建會話、廣播或群組。';

  @override
  String get codeContributionK10 => 'UV-K10 Pro 藍牙 APRS';

  @override
  String get codeContributionsSource => '名單來自 GitHub 倉庫 · 聯網時自動更新';

  @override
  String get quickTexts => '常用文字';

  @override
  String get quickTextsHint => '點一下直接傳送，長按填入輸入框';

  @override
  String get quickTextsEmpty => '還沒有常用文字，點右側「管理」新增';

  @override
  String get quickTextsManage => '管理常用文字';

  @override
  String get quickTextsAddHint => '輸入一條常用文字（最多 67 字元）';

  @override
  String get miniShowItems => '小窗顯示內容';

  @override
  String get miniShowItemsHint => '勾選要顯示在小窗裡的讀數；衛星模式下仍會顯示過境倒數與方位/仰角。';

  @override
  String get miniStyle => '小窗樣式';

  @override
  String get miniStyleStandard => '標準';

  @override
  String get miniStyleCompact => '緊湊';

  @override
  String get miniStyleLarge => '大號';

  @override
  String get miniBeaconCountdown => '發射倒數';

  @override
  String get packetLive => '即時重新整理';

  @override
  String get packetPaused => '已暫停即時重新整理';

  @override
  String get packetResume => '恢復即時';

  @override
  String get packetCopyFiltered => '複製目前篩選結果';

  @override
  String get mapSourcesTitle => '地圖資料來源';

  @override
  String get mapSourcesDesc => '底圖與圖磚來自以下服務，向量地圖由客戶端即時渲染；感謝它們讓 APRS 電台有地圖可看。';

  @override
  String get osMapSources => '地圖圖源';

  @override
  String get osMapSourcesDesc =>
      '高德 · 騰訊 · 百度 · 天地圖 · OpenStreetMap · CARTO · Esri · OpenTopoMap';

  @override
  String get tncFramingText => '電台文字輸出（直讀）';

  @override
  String get tncFramingTextHint =>
      '不是 TNC：電台 PC / GPS 埠直接輸出「頭行 + 資訊體」兩行文字，App 直接讀取並解析，不組 AX.25、不下發 KISS。只收不發，收到的真實報文照常上圖並走閘道上傳。';

  @override
  String get onAirTtlMinutes => '時間範圍（分鐘）';

  @override
  String get onAirMaxKm => '距離範圍（km，0 = 不限）';

  @override
  String get onAirRangeHint => '只顯示範圍內的友台；距離按本機定位計算，沒有座標的友台不參與距離過濾。';

  @override
  String get gpsAdaptive => '靜止時自動降頻';

  @override
  String get gpsAdaptiveHint =>
      '低速或靜止時自動把 GPS 取樣降到 5–15 秒，移動後恢復上面選的間隔；省電，也降低發熱。';

  @override
  String get k10TxSchedule => '計時方式';

  @override
  String get k10TxScheduleFollow => '跟隨應用計時';

  @override
  String get k10TxScheduleIndependent => '獨立計時';

  @override
  String get k10TxInterval => '獨立間隔（秒）';

  @override
  String get k10TxFollowHint => '跟隨模式：應用自動上報發信標時，K10 同步在射頻上發一幀；應用本身已走射頻時不會重複發。';

  @override
  String get k10TxIndependentHint =>
      '獨立模式：K10 按自己的間隔發射，不受應用自動上報開關影響；實際間隔還會取電台設定裡的最短信標間隔。';

  @override
  String get k10TxFollowNeedsApp => '先在主頁開啟「自動上報」，跟隨計時才有來源。';

  @override
  String get k10TxFollowUseIndependent =>
      '應用的發射來源本身是射頻，跟隨模式會重複發射；請改用獨立計時，或換發射來源。';

  @override
  String get k10TxDuplicateRf => '應用「射頻信標」已開啟，再開 K10 獨立計時會重複佔用頻道；請先關閉射頻信標。';

  @override
  String get k10TxMessage => '簡訊';

  @override
  String get autoPerf => '自動效能模式';

  @override
  String get autoPerfHint => '偵測到持續掉幀時自動關閉磨砂玻璃與脈衝動畫，幀率恢復後自動還原；關掉則始終用目前畫質。';

  @override
  String get k10GuideTitle => 'K10 Pro 使用指南';

  @override
  String get k10GuideConnect => '連接電台';

  @override
  String get k10GuideConnectHint => '開啟電台藍牙，關閉佔用電台的原廠 App，再到裝置頁掃描並連接 K10 Pro。';

  @override
  String get k10GuidePrepare => '準備透過電台發送簡訊';

  @override
  String get k10GuideReadHint =>
      '先開啟電台藍牙，再在 App 中連線並點選「讀取電台」。使用資料線時，在電台上選擇 USB 寫頻。';

  @override
  String get k10GuideCallCompare => '呼號（App / 電台）';

  @override
  String get k10GuideReceiveHint =>
      '在常用 APRS 信道開啟 APRS 接收，打開鏈路拓撲查看收包數。藍牙用於即時收發，USB 用於設定與讀取歷史。';

  @override
  String get k10GuideSeparateCalls =>
      '射頻發射使用電台的呼號與 SSID，APRS-IS 使用 App 登入呼號。請讓對方回覆電台的完整呼號。';

  @override
  String get k10GuideBeaconTitle => '傳送位置與信標';

  @override
  String get k10GuideBeaconRadio =>
      '電台 GPS 需要先定位。固定信標填寫經緯度與海拔，手機位置可透過藍牙同步。由電台自動發送信標時，在電台設定週期。';

  @override
  String get k10GuideBeaconApp =>
      '讓 App 控制發射時，將電台定時信標設為 0，再切到 App 計時。先手動發送並確認接收，再啟用自動發射。';

  @override
  String get k10GuideHistoryHint =>
      '選擇收件匣、寄件匣或信標與報告，再點「讀取電台」。可透過藍牙或 USB 讀取，已儲存的記錄可離線查看。';

  @override
  String get k10GuideRelayHint =>
      '同頻射頻轉發選離線數位中繼。需要 App 自動回執時，先關閉電台自動回覆，再啟用離線簡訊 ACK。';

  @override
  String get k10GuideGateHint =>
      '把收到的射頻報文上傳至已驗證的 APRS-IS 連線時用單向閘道。需要向本地電台轉發網路簡訊時選雙向閘道，並依裝置頁提示授權。';

  @override
  String get k10GuideEnableHint => '啟用後，本次連線的普通簡訊透過 K10 Pro 發射。位置發送路線由位置設定決定。';

  @override
  String get k10GuideTest => '試發一則簡訊';

  @override
  String get k10GuideTestHint =>
      '讓兩台電台使用同一 APRS 頻率，對方開啟 APRS 接收。在訊息頁填寫對方完整的呼號和後綴，先發一則簡短英文，例如 hello。';

  @override
  String get k10GuidePreamble => '請在電台 APRS 設定中檢查前導時間，首次測試可用 300 ms。';

  @override
  String get k10GuideNativeReply => '請先關閉電台內建自動回覆，再啟用 App 自動確認。';

  @override
  String get k10GuideHeader => '請檢查電台 APRS 設定裡的呼號、目的位址和中繼路徑。';

  @override
  String get k10GuideUnavailable => '目前無法啟用電台發射，請查看裝置頁狀態。';

  @override
  String get k10AdvancedTitle => '進階發射、中繼與閘道';

  @override
  String get k10SmsEnable => '啟用本次電台簡訊';

  @override
  String get k10SmsRoute => '經 K10 Pro 射頻發送';

  @override
  String get k10SmsReady => '電台簡訊已就緒';

  @override
  String get k10SmsSetupHint => '開啟使用指南，檢查電台連線與簡訊發送設定。';

  @override
  String get k10SmsBytesHint => '射頻簡訊的位元組數有限，請縮短正文或中繼路徑。';

  @override
  String get k10SmsInvalid => '請檢查完整收件呼號與訊息格式。';

  @override
  String get k10SmsQueued => '排隊中，等待電台發射';

  @override
  String get k10SmsAck => '收到對方確認';

  @override
  String get k10SmsRouteChanged => '發送路線已變更，請確認後再次發送。';

  @override
  String get k10TopoTitle => 'K10 Pro 連線拓撲';

  @override
  String get k10TopoBle => '藍牙已連接';

  @override
  String get k10TopoUsb => 'USB 已連接 · 寫頻與歷史';

  @override
  String get k10TopoRf => '附近射頻台站';

  @override
  String get k10TopoReceiving => '即時接收可用';

  @override
  String get k10TopoActivity => '收發活動';

  @override
  String get k10TopoRx => '收到的原生封包';

  @override
  String get k10TopoTx => '電台已接受的發射';

  @override
  String get k10TopoQueue => '待發佇列';

  @override
  String get k10TopoSubmitting => '正在提交給電台';

  @override
  String get k10TopoLastSms => '最近一則電台簡訊';

  @override
  String get k10InteropTitle => 'K10 互聯';

  @override
  String get k10InteropMode => '誰來發信標';

  @override
  String get k10ModeRadio => '電台自己發（推薦）';

  @override
  String get k10ModeApp => 'App 計時（實驗）';

  @override
  String get k10AutoFeed => '自動同步位置到電台';

  @override
  String get k10AutoFeedHint =>
      '電台連上後，每 30 秒把手機定位寫進電台（電台螢幕/選單能看到目前位置）；信標仍由電台自己的週期發。';

  @override
  String get k10AppModeHint => 'App 負責計時與組封包，K10 負責發射。請將電台定時信標設為 0。';

  @override
  String get rfRelayTitle => '射頻中繼與回饋';

  @override
  String get rfRelayHint =>
      'TNC、音效卡/WLAN 和 K10 共用中繼規則；一次只選一條射頻鏈路。下行沿用上方雙向閘道開關，中斷後須重新開啟中繼。';

  @override
  String get rfK10Arm => '允許本次連線參與共用中繼與閘道';

  @override
  String get rfK10Hint => 'K10 轉發需要 App 模式與已讀取的電台設定。將電台定時信標設為 0，再依提示授權。';

  @override
  String get k10RfExtensionsHint =>
      '射頻擴充僅在本次連線生效。閘道下行需開啟全域雙向閘道，射頻使用電台呼號。數位中繼使用原始 AX.25 碼框。';

  @override
  String get k10RfDigi => '數位中繼（RF → RF）';

  @override
  String get k10RfWideLimit => '最大 WIDE 類別 n';

  @override
  String get k10RfWideHint =>
      '預設只處理 WIDE1-1；可選擇 WIDE2 至 WIDE7。僅在符合當地 APRS 中繼規劃時提高上限，避免佔用頻道。';

  @override
  String get k10RfGate => '閘道下行（APRS-IS → RF）';

  @override
  String get k10RfAllowlist => '位置信標呼號允許清單（逗號分隔，送出生效）';

  @override
  String get k10RfAutoAck => '射頻自動 ACK';

  @override
  String get k10RfBeaconFeedback => '射頻信標接收回饋';

  @override
  String get k10RfWaitIngress => '等待射頻閘道回饋（120 秒）';

  @override
  String get k10RfIngress => '偵測到射頻閘道接收';

  @override
  String get k10RfNoIngress => '未觀察到射頻閘道回饋（不代表發射失敗）';

  @override
  String get k10RfWaitAck => '等待訊息 ACK（5 分鐘）';

  @override
  String get k10RfAck => '收到訊息 ACK';

  @override
  String get k10RfRej => '收到訊息 REJ';

  @override
  String get k10RfNoAck => '未觀察到 ACK（不代表傳送失敗）';

  @override
  String get k10RfTxAccepted => '鏈路已接受發射請求（非送達確認）';

  @override
  String get k10RfTxUnconfirmed => '發射未確認，請檢查電台與連線';

  @override
  String get rfDigiConfirmTitle => '開啟射頻中繼？';

  @override
  String get rfDigiConfirmBody =>
      '會把收到的其他電台報文原樣轉發到射頻，佔用本地頻道；請確認符合當地法規與你的執照範圍。只在本次連線有效。';

  @override
  String get rfForwardCallsHint => '例如 N0CALL, BG7LZQ-9（留空 = 不轉發下行信標）';

  @override
  String get rfBlockMode => '先切到「App 計時」模式';

  @override
  String get rfBlockLink => '先連接電台';

  @override
  String get rfBlockConsent => '缺少「射頻發射」授權';

  @override
  String get rfBlockNoSnapshot => '先到「電台 APRS 設定」讀取設定';

  @override
  String get rfBlockFirmware => '需要中文 8.01.49 起的 8.01 系列或英文 8.02 系列';

  @override
  String get rfBlockStale => '設定已過期，重新讀取';

  @override
  String get rfBlockInterval => '電台定時信標需設為 0';

  @override
  String get rfBlockCall => '請設定有效的電台呼號與 SSID';

  @override
  String get rfBlockUncertain => '電台發射應答逾時，重新讀取電台 APRS 設定以檢查鏈路。';

  @override
  String get clockMode => '時鐘模式';

  @override
  String get clockModeDesc => '橫屏資訊板：呼號、UTC 時間與傳播';

  @override
  String get clockLayout => '佈局';

  @override
  String get clockLayoutClassic => '經典雙欄';

  @override
  String get clockLayoutMinimal => '極簡大字';

  @override
  String get clockLayoutRetro => '復古面板';

  @override
  String get clockStyle => '風格';

  @override
  String get clockStyleDark => '深空黑';

  @override
  String get clockStyleAmber => '琥珀螢光';

  @override
  String get clockShowSeconds => '顯示秒';

  @override
  String get clockShowLocal => '顯示本地時間';

  @override
  String get clockShowDate => '顯示日期';

  @override
  String get clockShowGrid => '顯示網格';

  @override
  String get clockShowBands => '顯示波段條件';

  @override
  String get clockShowStats => '顯示收封包統計';

  @override
  String get clockApply => '套用';

  @override
  String get clockLayoutHamclock => 'HamClock 儀表板';

  @override
  String get clockBoardMode => '儀表板模式';

  @override
  String get clockBoardStandard => '標準';

  @override
  String get clockBoardContest => '競賽';

  @override
  String get clockBoardPropagation => '傳播';

  @override
  String get viewOnAprsTv => '在 APRS.tv 上查看';

  @override
  String get viewOnOtherMaps => '在其他地圖上查看';

  @override
  String get mapGoogle => 'Google 地圖';

  @override
  String get mapOsm => 'OpenStreetMap';

  @override
  String get mapAmap => '高德地圖';

  @override
  String get mapBaidu => '百度地圖';

  @override
  String get featureLight => '輕便模式';

  @override
  String get featureLightDesc => '地圖常駐、頁籤更簡；比標準模式少掉可拖曳面板、浮層與懸浮導航。';

  @override
  String get featureLightBlocks => '輕便模式下模組都關著，換回標準或經典模式再選。';

  @override
  String get mapTools => '地圖工具';

  @override
  String get trackGroup => '追蹤組';

  @override
  String get onAirShowFriends => '顯示 On-Air Friends';

  @override
  String get onAirShowFriendsHint => '關閉後只隱藏地圖上的 On-Air Friends 行，守聽與傳送設定不受影響。';

  @override
  String get aprsStatusInterval => '狀態包上傳間隔';

  @override
  String get aprsStatusIntervalHint => '0 = 連線後不再重複上傳；連線時的註冊狀態包（版本號與平台）仍會發送。';

  @override
  String get stationSourceFilter => '資料來源';

  @override
  String get stationTimeRange => '時間範圍';

  @override
  String get boxProtocolTitle => 'BOX 協定文件';

  @override
  String get boxProtocolHint => '序列埠 / 藍牙行協定：指令、設定鍵、事件與範例';

  @override
  String get boxProtocolOpen => '開啟協定文件';

  @override
  String get propagationLayer => '傳播預測';

  @override
  String get propagationGrayline => '灰線';

  @override
  String get k10SetupChoose => '想用電台做什麼？';

  @override
  String get k10SetupAllFeatures => '全功能 · 簡訊、中繼與信標';

  @override
  String get k10SetupFirstSteps =>
      '先開啟機身藍牙並連線 K10 Pro，再讓兩台電台使用相同 APRS 頻率。點選「一鍵設定」，確認預覽並等待藍牙重新連線。到訊息頁用對方完整呼號試傳簡訊，再從鏈路拓撲查看收包、待傳和回執。';

  @override
  String get k10SetupHowItWorks => '各項功能的用法';

  @override
  String get k10TopoReady => '可用';

  @override
  String get k10SetupAllFeaturesHint =>
      '手機可同時收發電台簡訊、自動回覆回執、數位中繼及手動傳送位置信標。同頻中繼依現有路徑規則轉送。定時信標和雙向閘道可另外開啟。';

  @override
  String get k10SetupReceive => '看附近電臺';

  @override
  String get k10SetupMessages => '用手機發電台簡訊';

  @override
  String get k10SetupRadioBeacon => '讓電台自動發送位置';

  @override
  String get k10SetupAppBeacon => '讓 App 發送位置';

  @override
  String get k10SetupDigi => '離線數位中繼';

  @override
  String get k10SetupAck => '自動回覆電台簡訊回執';

  @override
  String get k10SetupReceiveGate => '單向閘道 · 電台到網際網路';

  @override
  String get k10SetupTwoWay => '雙向閘道 · 含本地簡訊下行';

  @override
  String get k10SetupUsb => 'USB 寫頻與歷史記錄';

  @override
  String get k10SetupConfigure => '一鍵配置';

  @override
  String get k10SetupReview => '確認配置變更';

  @override
  String k10SetupTakeover(String source) {
    return '中繼與閘道的共用射頻來源將從 $source 切換到 K10 Pro。';
  }

  @override
  String get k10SetupRestartHint => '儲存後會要求電台重新啟動。請保持開機，等待藍牙重新連線並讀回驗證。';

  @override
  String get k10SetupNoWrite => '這次只套用 App 配置，電台無需寫入或重新啟動。';

  @override
  String get k10SetupConnectionHint =>
      '開啟電台藍牙，關閉正在使用連線的原廠 App。點搜尋並選取你的電台，名稱以電台目前設定為準。';

  @override
  String get k10SetupBluetoothPermission => '請允許 APRSLocus 搜尋並連接藍牙裝置。';

  @override
  String get k10SetupNetworkHint =>
      '需要已驗證的 APRS-IS 登入。請先在連線設定填寫伺服器與登入資料，並等待驗證。';

  @override
  String get k10SetupWaiting => '電台正在重新啟動，等待藍牙回連…';

  @override
  String get k10SetupVerifying => '重新讀取電台，確認配置…';

  @override
  String get k10SetupReconnectFailed => '設定已寫入，等待回連逾時。電台回到主畫面後請重新連線並讀取確認。';

  @override
  String get k10SetupVerifyFailed => '已要求電台重新啟動，但未能確認設定。請確認藍牙已連線，再點選「讀取電台」。';

  @override
  String get k10SetupConsent => '請先完成此模式所需的授權，再重新配置。';

  @override
  String get k10SetupIdentity => '電台呼號和 SSID';

  @override
  String get k10SetupIdentityHint =>
      '留空沿用電台已儲存的值。填寫時，請分開輸入呼號與 SSID，SSID 為 0 至 15。';

  @override
  String get k10SetupUseStoredFix => '使用電台已儲存的固定位置';

  @override
  String get k10SetupApplied => '配置已套用。可在連線拓撲查看連線及收發計數。';

  @override
  String get k10SetupLive => '目前配置的路線';

  @override
  String get k10SetupPreview => '路線預覽';

  @override
  String get k10SetupManual => '只在手動點擊時發送';

  @override
  String get k10SetupSendBeacon => '發送一次位置信標';

  @override
  String get k10SetupAppBeaconHint =>
      '用 App 目前定位透過藍牙讓電台發射。可手動發送一次，也可開啟 App 定時。配置會關閉電台自己的定時信標。';

  @override
  String get k10SetupDigiHint =>
      '在同一 APRS 頻率轉發符合中繼規則的封包。傳送台使用 WIDE1-1 等中繼路徑，App 與電台保持藍牙連線。';

  @override
  String get k10SetupAckHint => '有編號的簡訊寄到電台的完整呼號時，App 讓電台回 ACK。配置會關閉電台內建的自動回覆。';

  @override
  String get k10SetupReceiveGateHint =>
      '透過已驗證的 APRS-IS 連線上傳電台收到的合規封包。閘道不會從網際網路向電台下發。';

  @override
  String get k10SetupTwoWayHint => '上傳合規射頻封包，只把符合現有閘道規則的網際網路簡訊發給近期在本地聽到的電臺。';

  @override
  String get k10SetupReplacesRoles =>
      '套用後會結束先前由 K10 Pro 負責的 App 簡訊、信標、中繼或閘道任務，並恢復它暫時接管的 App 路線。';

  @override
  String get k10SetupGateShared => '其他已連線的射頻裝置也可沿用上行閘道規則。';
  @override
  String get gpsDebug => "GPS 偵錯";

  @override
  String get gpsDebugDesc => "記錄原始定位與篩選過程，排查定位漂移、無定位等問題";

  @override
  String get gpsDebugRecord => "記錄詳細資料";

  @override
  String get gpsDebugHint => "開啟後記錄每筆原始定位、狀態變化，以及粗定位、跳變、靜止判定結果；最多保留 2000 筆，僅本次執行有效，可複製匯出。";

  @override
  String get gpsDebugOpen => "開啟 GPS 偵錯記錄";

  @override
  String get gpsDebugTitle => "GPS 偵錯記錄";

  @override
  String get gpsDebugLive => "目前定位狀態";

  @override
  String get gpsDebugService => "定位服務";

  @override
  String get gpsDebugRunning => "執行中";

  @override
  String get gpsDebugStopped => "未執行";

  @override
  String gpsDebugCounts(String raw, String accepted, String ignored, String track) => "原始 $raw · 採用 $accepted · 忽略 $ignored · 軌跡 $track";

  @override
  String get gpsDebugEmpty => "暫無記錄。開啟上方開關並等待定位，或切換前後台、檢查定位服務後重試。";

  @override
  String get gpsDebugOff => "記錄已關閉；開啟上方開關後開始記錄。";

  @override
  String get gpsDebugCheck => "檢查定位服務";

  @override
  String get gpsDebugPrivacy => "僅記錄在本機記憶體，不會上傳，也不寫入資料庫；關閉開關後停止記錄，清除記錄或退出應用程式後清除。記錄包含經緯度、精度、速度、衛星數等，複製或分享前請確認接收方。";

  @override
  String get beaconIncludePressure => "氣壓";

  @override
  String get beaconPressureHint => "Android 氣壓計讀數（hPa）。開啟後信標備註追加 BARO=1013.2hPa；沒有氣壓計或還沒讀到就不發。";

  @override
  String get themePresetNewYear => "新年";

  @override
  String get propSectionTitle => "附加圖層";

  @override
  String get propVhfLayer => "VHF/UHF 傳播";

  @override
  String get propHfLayer => "HF 灰線";

  @override
  String get propModeRx => "接收";

  @override
  String get propModeTx => "發射";

  @override
  String get propLegendRxTitle => "所需遠端功率";

  @override
  String get propLegendTxTitle => "接收訊號裕量";

  @override
  String get propLegendHfTitle => "HF 傳播";

  @override
  String get propConfigTitle => "傳播參數";

  @override
  String get propTxPower => "發射功率";

  @override
  String get propRxTiers => "接收功率檔位 (W)";

  @override
  String get propTabBasic => "常用";

  @override
  String get propTabAdvanced => "進階";

  @override
  String get propFrequency => "頻率 (MHz)";

  @override
  String get propTxHeight => "本台天線高 (m)";

  @override
  String get propRxHeight => "對端天線高 (m)";

  @override
  String get propTxGain => "本台增益 (dBi)";

  @override
  String get propRxGain => "對端增益 (dBi)";

  @override
  String get propCableLoss => "饋線損耗 (dB)";

  @override
  String get propRxSensitivity => "接收靈敏度 (dBm)";

  @override
  String get propNoiseEnv => "環境底噪";

  @override
  String get propNoiseQuietRural => "極靜鄉村";

  @override
  String get propNoiseRural => "鄉村";

  @override
  String get propNoiseSuburban => "郊區";

  @override
  String get propNoiseUrban => "城市";

  @override
  String get propRadius => "預測半徑";

  @override
  String get propOpacity => "透明度";

  @override
  String get propPalette => "色帶";

  @override
  String get propPaletteStandard => "標準";

  @override
  String get propPaletteColorblind => "色盲友善";

  @override
  String get propResetDefaults => "恢復預設";

  @override
  String get propTropoSub => "次折射";

  @override
  String get propTropoStd => "標準大氣";

  @override
  String get propTropoSuper => "超折射";

  @override
  String get propTropoDuct => "大氣波導";

  @override
  String get propWeatherStdHint => "無氣象，按標準大氣";

  @override
  String get propErrDemOffline => "離線無高程瓦片";

  @override
  String get propErrDemLoad => "高程載入失敗";

  @override
  String get propRetry => "重試";

  @override
  String get propInspectLoss => "損耗";

  @override
  String get propInspectRx => "電平";

  @override
  String get propInspectReqTx => "需對端";

  @override
  String get propApply => "套用";
  @override
  String get propAntennaLength => '天線長度 (cm)';
  @override
  String get propStationElevation => '所在海拔 (m)';
  @override
  String get propAuto => '自動';
  @override
  String get propElevSourceGps => 'GPS';
  @override
  String get propElevSourceDem => '高程';

  @override
  String get propInvalidRange => "數值超出範圍";

  @override
  String get propInvalidTiers => "檔位須嚴格遞增";

}
