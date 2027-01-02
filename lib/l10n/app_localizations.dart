import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('id'),
    Locale('ja'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// 应用名称
  ///
  /// In zh, this message translates to:
  /// **'APRSlocus'**
  String get appName;

  /// No description provided for @ok.
  ///
  /// In zh, this message translates to:
  /// **'确定'**
  String get ok;

  /// No description provided for @cancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get delete;

  /// No description provided for @confirm.
  ///
  /// In zh, this message translates to:
  /// **'确认'**
  String get confirm;

  /// No description provided for @back.
  ///
  /// In zh, this message translates to:
  /// **'返回'**
  String get back;

  /// No description provided for @next.
  ///
  /// In zh, this message translates to:
  /// **'下一步'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In zh, this message translates to:
  /// **'完成并连接'**
  String get finish;

  /// No description provided for @previous.
  ///
  /// In zh, this message translates to:
  /// **'上一步'**
  String get previous;

  /// No description provided for @search.
  ///
  /// In zh, this message translates to:
  /// **'搜索'**
  String get search;

  /// No description provided for @settings.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get settings;

  /// No description provided for @greetMorning.
  ///
  /// In zh, this message translates to:
  /// **'早上好，'**
  String get greetMorning;

  /// No description provided for @greetNoon.
  ///
  /// In zh, this message translates to:
  /// **'中午好，'**
  String get greetNoon;

  /// No description provided for @greetAfternoon.
  ///
  /// In zh, this message translates to:
  /// **'下午好，'**
  String get greetAfternoon;

  /// No description provided for @greetEvening.
  ///
  /// In zh, this message translates to:
  /// **'晚上好，'**
  String get greetEvening;

  /// No description provided for @greetNight.
  ///
  /// In zh, this message translates to:
  /// **'夜深了，'**
  String get greetNight;

  /// No description provided for @about.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get about;

  /// No description provided for @logout.
  ///
  /// In zh, this message translates to:
  /// **'退出'**
  String get logout;

  /// No description provided for @retry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get retry;

  /// No description provided for @all.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get all;

  /// No description provided for @online.
  ///
  /// In zh, this message translates to:
  /// **'在线'**
  String get online;

  /// No description provided for @offline.
  ///
  /// In zh, this message translates to:
  /// **'离线'**
  String get offline;

  /// No description provided for @moving.
  ///
  /// In zh, this message translates to:
  /// **'移动'**
  String get moving;

  /// No description provided for @emergency.
  ///
  /// In zh, this message translates to:
  /// **'紧急'**
  String get emergency;

  /// No description provided for @fixed.
  ///
  /// In zh, this message translates to:
  /// **'固定'**
  String get fixed;

  /// No description provided for @infrastructure.
  ///
  /// In zh, this message translates to:
  /// **'中继'**
  String get infrastructure;

  /// No description provided for @weather.
  ///
  /// In zh, this message translates to:
  /// **'气象'**
  String get weather;

  /// No description provided for @fmo.
  ///
  /// In zh, this message translates to:
  /// **'FMO'**
  String get fmo;

  /// No description provided for @mobile.
  ///
  /// In zh, this message translates to:
  /// **'车载'**
  String get mobile;

  /// No description provided for @favorite.
  ///
  /// In zh, this message translates to:
  /// **'收藏'**
  String get favorite;

  /// No description provided for @grid.
  ///
  /// In zh, this message translates to:
  /// **'网格'**
  String get grid;

  /// No description provided for @callsign.
  ///
  /// In zh, this message translates to:
  /// **'呼号'**
  String get callsign;

  /// No description provided for @speed.
  ///
  /// In zh, this message translates to:
  /// **'速度'**
  String get speed;

  /// No description provided for @altitude.
  ///
  /// In zh, this message translates to:
  /// **'高度'**
  String get altitude;

  /// No description provided for @course.
  ///
  /// In zh, this message translates to:
  /// **'航向'**
  String get course;

  /// No description provided for @distance.
  ///
  /// In zh, this message translates to:
  /// **'距离'**
  String get distance;

  /// No description provided for @bearing.
  ///
  /// In zh, this message translates to:
  /// **'方位角'**
  String get bearing;

  /// No description provided for @lastSeen.
  ///
  /// In zh, this message translates to:
  /// **'最近活跃'**
  String get lastSeen;

  /// No description provided for @latitude.
  ///
  /// In zh, this message translates to:
  /// **'纬度'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In zh, this message translates to:
  /// **'经度'**
  String get longitude;

  /// No description provided for @station.
  ///
  /// In zh, this message translates to:
  /// **'台站'**
  String get station;

  /// No description provided for @stations.
  ///
  /// In zh, this message translates to:
  /// **'台站'**
  String get stations;

  /// No description provided for @messages.
  ///
  /// In zh, this message translates to:
  /// **'消息'**
  String get messages;

  /// No description provided for @packets.
  ///
  /// In zh, this message translates to:
  /// **'数据包'**
  String get packets;

  /// No description provided for @map.
  ///
  /// In zh, this message translates to:
  /// **'地图'**
  String get map;

  /// No description provided for @home.
  ///
  /// In zh, this message translates to:
  /// **'首页'**
  String get home;

  /// No description provided for @connection.
  ///
  /// In zh, this message translates to:
  /// **'连接'**
  String get connection;

  /// No description provided for @connected.
  ///
  /// In zh, this message translates to:
  /// **'已连接'**
  String get connected;

  /// No description provided for @disconnected.
  ///
  /// In zh, this message translates to:
  /// **'未连接'**
  String get disconnected;

  /// No description provided for @connecting.
  ///
  /// In zh, this message translates to:
  /// **'连接中'**
  String get connecting;

  /// No description provided for @reconnect.
  ///
  /// In zh, this message translates to:
  /// **'重新连接'**
  String get reconnect;

  /// No description provided for @server.
  ///
  /// In zh, this message translates to:
  /// **'服务器'**
  String get server;

  /// No description provided for @port.
  ///
  /// In zh, this message translates to:
  /// **'端口'**
  String get port;

  /// No description provided for @passcode.
  ///
  /// In zh, this message translates to:
  /// **'Passcode'**
  String get passcode;

  /// No description provided for @beacon.
  ///
  /// In zh, this message translates to:
  /// **'位置信标'**
  String get beacon;

  /// No description provided for @beaconInterval.
  ///
  /// In zh, this message translates to:
  /// **'上报间隔(秒)'**
  String get beaconInterval;

  /// No description provided for @nextBeacon.
  ///
  /// In zh, this message translates to:
  /// **'下次上报'**
  String get nextBeacon;

  /// No description provided for @beaconsSent.
  ///
  /// In zh, this message translates to:
  /// **'信标发送次数'**
  String get beaconsSent;

  /// No description provided for @symCatVehicles.
  ///
  /// In zh, this message translates to:
  /// **'车辆 / 交通'**
  String get symCatVehicles;

  /// No description provided for @symCatBuildings.
  ///
  /// In zh, this message translates to:
  /// **'建筑 / 设施'**
  String get symCatBuildings;

  /// No description provided for @symCatNature.
  ///
  /// In zh, this message translates to:
  /// **'气象 / 自然'**
  String get symCatNature;

  /// No description provided for @symCatAirWater.
  ///
  /// In zh, this message translates to:
  /// **'飞行 / 水域'**
  String get symCatAirWater;

  /// No description provided for @symCatComms.
  ///
  /// In zh, this message translates to:
  /// **'通信 / 其他'**
  String get symCatComms;

  /// No description provided for @homeBadgeLabel.
  ///
  /// In zh, this message translates to:
  /// **'主页展示徽章'**
  String get homeBadgeLabel;

  /// No description provided for @homeBadgePickTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择主页展示徽章'**
  String get homeBadgePickTitle;

  /// No description provided for @homeBadgePickDesc.
  ///
  /// In zh, this message translates to:
  /// **'在以下已获得的徽章中选一个，作为主页常驻展示'**
  String get homeBadgePickDesc;

  /// No description provided for @simLocationHint.
  ///
  /// In zh, this message translates to:
  /// **'使用模拟位置，无需 GPS'**
  String get simLocationHint;

  /// No description provided for @speedTierRules.
  ///
  /// In zh, this message translates to:
  /// **'速度分档规则'**
  String get speedTierRules;

  /// No description provided for @restoreDefaults.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认'**
  String get restoreDefaults;

  /// No description provided for @speedTierDesc.
  ///
  /// In zh, this message translates to:
  /// **'速度越快上报越频繁；每档可自定义间隔与图标（留空=我的符号）。'**
  String get speedTierDesc;

  /// No description provided for @speedTierShortIntervalWarn.
  ///
  /// In zh, this message translates to:
  /// **'间隔低于 60 秒会显著增加服务器负载，建议 ≥60 秒。'**
  String get speedTierShortIntervalWarn;

  /// No description provided for @addSpeedTier.
  ///
  /// In zh, this message translates to:
  /// **'添加速度档'**
  String get addSpeedTier;

  /// No description provided for @maxSpeedTiers.
  ///
  /// In zh, this message translates to:
  /// **'最多 5 个速度档'**
  String get maxSpeedTiers;

  /// No description provided for @iconDefaultMySymbol.
  ///
  /// In zh, this message translates to:
  /// **'图标 · 默认(我的符号)'**
  String get iconDefaultMySymbol;

  /// No description provided for @iconNamed.
  ///
  /// In zh, this message translates to:
  /// **'图标 · {name}'**
  String iconNamed(String name);

  /// No description provided for @everyNSeconds.
  ///
  /// In zh, this message translates to:
  /// **'每 {sec} 秒'**
  String everyNSeconds(String sec);

  /// No description provided for @tierIdleTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑 · 静止/低速档'**
  String get tierIdleTitle;

  /// No description provided for @tierSpeedTitle.
  ///
  /// In zh, this message translates to:
  /// **'编辑 · 速度档'**
  String get tierSpeedTitle;

  /// No description provided for @minSpeedKmh.
  ///
  /// In zh, this message translates to:
  /// **'最低速度 (km/h)'**
  String get minSpeedKmh;

  /// No description provided for @intervalSeconds.
  ///
  /// In zh, this message translates to:
  /// **'上报间隔 (秒)'**
  String get intervalSeconds;

  /// No description provided for @idleTierDesc.
  ///
  /// In zh, this message translates to:
  /// **'低于第一移动档的速度都按此档上报'**
  String get idleTierDesc;

  /// No description provided for @intervalLabel.
  ///
  /// In zh, this message translates to:
  /// **'间隔'**
  String get intervalLabel;

  /// No description provided for @unitSeconds.
  ///
  /// In zh, this message translates to:
  /// **'秒'**
  String get unitSeconds;

  /// No description provided for @pickBeaconIconDesc.
  ///
  /// In zh, this message translates to:
  /// **'选择信标图标 ·「默认」= 沿用我的符号'**
  String get pickBeaconIconDesc;

  /// No description provided for @defaultLabel.
  ///
  /// In zh, this message translates to:
  /// **'默认'**
  String get defaultLabel;

  /// No description provided for @deleteThisTier.
  ///
  /// In zh, this message translates to:
  /// **'删除此档'**
  String get deleteThisTier;

  /// No description provided for @idleTierNotDeletable.
  ///
  /// In zh, this message translates to:
  /// **'静止档不可删除'**
  String get idleTierNotDeletable;

  /// No description provided for @errMinSpeedInt.
  ///
  /// In zh, this message translates to:
  /// **'最低速度需为 ≥1 的整数'**
  String get errMinSpeedInt;

  /// No description provided for @errIntervalInt.
  ///
  /// In zh, this message translates to:
  /// **'上报间隔需为 ≥5 秒的整数'**
  String get errIntervalInt;

  /// No description provided for @errTierDuplicate.
  ///
  /// In zh, this message translates to:
  /// **'该速度档已存在，速度值需互不相同'**
  String get errTierDuplicate;

  /// No description provided for @wsUrlOptional.
  ///
  /// In zh, this message translates to:
  /// **'WebSocket URL(可选)'**
  String get wsUrlOptional;

  /// No description provided for @countryUnrestricted.
  ///
  /// In zh, this message translates to:
  /// **'未选择国家/地区 · 不做限制（接收全部台站）'**
  String get countryUnrestricted;

  /// No description provided for @weatherWidget.
  ///
  /// In zh, this message translates to:
  /// **'天气组件'**
  String get weatherWidget;

  /// No description provided for @groupChatLabel.
  ///
  /// In zh, this message translates to:
  /// **'群聊'**
  String get groupChatLabel;

  /// No description provided for @nItems.
  ///
  /// In zh, this message translates to:
  /// **'{n} 个'**
  String nItems(String n);

  /// No description provided for @nMessages.
  ///
  /// In zh, this message translates to:
  /// **'{n} 条'**
  String nMessages(String n);

  /// No description provided for @confirmDeleteMessages.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除全部 {n} 条聊天记录吗？此操作不可恢复。'**
  String confirmDeleteMessages(String n);

  /// No description provided for @weatherSimFollowLive.
  ///
  /// In zh, this message translates to:
  /// **'跟随实时'**
  String get weatherSimFollowLive;

  /// No description provided for @wxClear.
  ///
  /// In zh, this message translates to:
  /// **'晴'**
  String get wxClear;

  /// No description provided for @wxCloudy.
  ///
  /// In zh, this message translates to:
  /// **'多云'**
  String get wxCloudy;

  /// No description provided for @wxOvercast.
  ///
  /// In zh, this message translates to:
  /// **'阴'**
  String get wxOvercast;

  /// No description provided for @wxLightRain.
  ///
  /// In zh, this message translates to:
  /// **'小雨'**
  String get wxLightRain;

  /// No description provided for @wxModerateRain.
  ///
  /// In zh, this message translates to:
  /// **'中雨'**
  String get wxModerateRain;

  /// No description provided for @wxHeavyRain.
  ///
  /// In zh, this message translates to:
  /// **'大雨'**
  String get wxHeavyRain;

  /// No description provided for @wxStormRain.
  ///
  /// In zh, this message translates to:
  /// **'暴雨'**
  String get wxStormRain;

  /// No description provided for @wxThunder.
  ///
  /// In zh, this message translates to:
  /// **'雷阵雨'**
  String get wxThunder;

  /// No description provided for @wxSnow.
  ///
  /// In zh, this message translates to:
  /// **'雪'**
  String get wxSnow;

  /// No description provided for @wxFog.
  ///
  /// In zh, this message translates to:
  /// **'雾'**
  String get wxFog;

  /// No description provided for @weatherSimTitle.
  ///
  /// In zh, this message translates to:
  /// **'天气模拟（预览背景/特效/建议）'**
  String get weatherSimTitle;

  /// No description provided for @weatherSimDesc.
  ///
  /// In zh, this message translates to:
  /// **'选择后点顶栏天气胶囊预览；「跟随实时」恢复真实天气'**
  String get weatherSimDesc;

  /// No description provided for @restartWizardConfirm.
  ///
  /// In zh, this message translates to:
  /// **'将重新进入首次启动向导，可重新设置呼号、接收地区等。\\n当前设置不会丢失，完成向导后继续使用。'**
  String get restartWizardConfirm;

  /// No description provided for @restartWizardButton.
  ///
  /// In zh, this message translates to:
  /// **'重新运行'**
  String get restartWizardButton;

  /// No description provided for @pasteAprsPacketHint.
  ///
  /// In zh, this message translates to:
  /// **'粘贴原始 APRS 包，如：\\nBV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>测试台'**
  String get pasteAprsPacketHint;

  /// No description provided for @beaconsSentCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 次'**
  String beaconsSentCount(String n);

  /// No description provided for @myBadgesAndAchievements.
  ///
  /// In zh, this message translates to:
  /// **'我的徽章与成就'**
  String get myBadgesAndAchievements;

  /// No description provided for @quitApp.
  ///
  /// In zh, this message translates to:
  /// **'退出应用'**
  String get quitApp;

  /// No description provided for @quitAppDesc.
  ///
  /// In zh, this message translates to:
  /// **'退出后 APRSlocus 将停止定位上报与后台接收，并结束进程。'**
  String get quitAppDesc;

  /// No description provided for @symCar.
  ///
  /// In zh, this message translates to:
  /// **'汽车'**
  String get symCar;

  /// No description provided for @openInBrowser.
  ///
  /// In zh, this message translates to:
  /// **'在浏览器打开'**
  String get openInBrowser;

  /// No description provided for @badgeWall.
  ///
  /// In zh, this message translates to:
  /// **'徽章墙'**
  String get badgeWall;

  /// No description provided for @achievementWall.
  ///
  /// In zh, this message translates to:
  /// **'成就墙'**
  String get achievementWall;

  /// No description provided for @mapTypeCartoPositron.
  ///
  /// In zh, this message translates to:
  /// **'Carto Positron(浅色矢量)'**
  String get mapTypeCartoPositron;

  /// No description provided for @mapTypeCarto.
  ///
  /// In zh, this message translates to:
  /// **'Carto 浅色'**
  String get mapTypeCarto;

  /// No description provided for @mapTypeCartoDark.
  ///
  /// In zh, this message translates to:
  /// **'Carto 深色'**
  String get mapTypeCartoDark;

  /// No description provided for @mapTypeCartoVoyager.
  ///
  /// In zh, this message translates to:
  /// **'Carto 航行者'**
  String get mapTypeCartoVoyager;

  /// No description provided for @mapTypeOsm.
  ///
  /// In zh, this message translates to:
  /// **'OSM 标准'**
  String get mapTypeOsm;

  /// No description provided for @mapTypeOsmHot.
  ///
  /// In zh, this message translates to:
  /// **'OSM 人道'**
  String get mapTypeOsmHot;

  /// No description provided for @mapTypeOpenTopo.
  ///
  /// In zh, this message translates to:
  /// **'OpenTopo 地形'**
  String get mapTypeOpenTopo;

  /// No description provided for @terrainGroup.
  ///
  /// In zh, this message translates to:
  /// **'地形'**
  String get terrainGroup;

  /// No description provided for @mapTypeEsriTopo.
  ///
  /// In zh, this message translates to:
  /// **'Esri 地形(等高线)'**
  String get mapTypeEsriTopo;

  /// No description provided for @mapTypeEsriRelief.
  ///
  /// In zh, this message translates to:
  /// **'Esri 地形浮雕'**
  String get mapTypeEsriRelief;

  /// No description provided for @mapTypeEsriHillshade.
  ///
  /// In zh, this message translates to:
  /// **'Esri 山体阴影'**
  String get mapTypeEsriHillshade;

  /// No description provided for @tiandituGroup.
  ///
  /// In zh, this message translates to:
  /// **'天地图'**
  String get tiandituGroup;

  /// No description provided for @mapTypeTianditu.
  ///
  /// In zh, this message translates to:
  /// **'天地图 矢量'**
  String get mapTypeTianditu;

  /// No description provided for @mapTypeTiandituImg.
  ///
  /// In zh, this message translates to:
  /// **'天地图 影像'**
  String get mapTypeTiandituImg;

  /// No description provided for @mapTypeTiandituTer.
  ///
  /// In zh, this message translates to:
  /// **'天地图 地形'**
  String get mapTypeTiandituTer;

  /// No description provided for @mapTypeEsriStreet.
  ///
  /// In zh, this message translates to:
  /// **'Esri 街道'**
  String get mapTypeEsriStreet;

  /// No description provided for @mapTypeEsriSat.
  ///
  /// In zh, this message translates to:
  /// **'Esri 影像'**
  String get mapTypeEsriSat;

  /// No description provided for @simulatedKeepAlive.
  ///
  /// In zh, this message translates to:
  /// **'模拟位置 · 后台保活'**
  String get simulatedKeepAlive;

  /// No description provided for @symCatEmergency.
  ///
  /// In zh, this message translates to:
  /// **'应急救援'**
  String get symCatEmergency;

  /// No description provided for @symSmallAircraft.
  ///
  /// In zh, this message translates to:
  /// **'小型飞机'**
  String get symSmallAircraft;

  /// No description provided for @myPositionSet.
  ///
  /// In zh, this message translates to:
  /// **'已设置我的位置，网格 {grid}'**
  String myPositionSet(String grid);

  /// No description provided for @tierIdleShort.
  ///
  /// In zh, this message translates to:
  /// **'静止/低速'**
  String get tierIdleShort;

  /// No description provided for @symHouse.
  ///
  /// In zh, this message translates to:
  /// **'房屋'**
  String get symHouse;

  /// No description provided for @symPerson.
  ///
  /// In zh, this message translates to:
  /// **'人'**
  String get symPerson;

  /// No description provided for @symTruck.
  ///
  /// In zh, this message translates to:
  /// **'卡车'**
  String get symTruck;

  /// No description provided for @symBicycle.
  ///
  /// In zh, this message translates to:
  /// **'自行车'**
  String get symBicycle;

  /// No description provided for @symRv.
  ///
  /// In zh, this message translates to:
  /// **'房车'**
  String get symRv;

  /// No description provided for @symWxStation.
  ///
  /// In zh, this message translates to:
  /// **'气象站'**
  String get symWxStation;

  /// No description provided for @symPolice.
  ///
  /// In zh, this message translates to:
  /// **'警局'**
  String get symPolice;

  /// No description provided for @symMotorcycle.
  ///
  /// In zh, this message translates to:
  /// **'摩托'**
  String get symMotorcycle;

  /// No description provided for @symSemi.
  ///
  /// In zh, this message translates to:
  /// **'半挂车'**
  String get symSemi;

  /// No description provided for @symVan.
  ///
  /// In zh, this message translates to:
  /// **'面包车'**
  String get symVan;

  /// No description provided for @symJeep.
  ///
  /// In zh, this message translates to:
  /// **'吉普'**
  String get symJeep;

  /// No description provided for @symBus.
  ///
  /// In zh, this message translates to:
  /// **'公交'**
  String get symBus;

  /// No description provided for @symTruckStop.
  ///
  /// In zh, this message translates to:
  /// **'卡车停靠'**
  String get symTruckStop;

  /// No description provided for @symTrain.
  ///
  /// In zh, this message translates to:
  /// **'火车'**
  String get symTrain;

  /// No description provided for @symFireTruck.
  ///
  /// In zh, this message translates to:
  /// **'消防车'**
  String get symFireTruck;

  /// No description provided for @symPoliceCar.
  ///
  /// In zh, this message translates to:
  /// **'警车'**
  String get symPoliceCar;

  /// No description provided for @symSnowmobile.
  ///
  /// In zh, this message translates to:
  /// **'雪地摩托'**
  String get symSnowmobile;

  /// No description provided for @symYagi.
  ///
  /// In zh, this message translates to:
  /// **'八木屋'**
  String get symYagi;

  /// No description provided for @symHospital.
  ///
  /// In zh, this message translates to:
  /// **'医院'**
  String get symHospital;

  /// No description provided for @symAmbulance.
  ///
  /// In zh, this message translates to:
  /// **'救护车'**
  String get symAmbulance;

  /// No description provided for @symFireStation.
  ///
  /// In zh, this message translates to:
  /// **'消防站'**
  String get symFireStation;

  /// No description provided for @symSchool.
  ///
  /// In zh, this message translates to:
  /// **'学校'**
  String get symSchool;

  /// No description provided for @symMotel.
  ///
  /// In zh, this message translates to:
  /// **'旅馆'**
  String get symMotel;

  /// No description provided for @symHotel.
  ///
  /// In zh, this message translates to:
  /// **'酒店'**
  String get symHotel;

  /// No description provided for @symLaptop.
  ///
  /// In zh, this message translates to:
  /// **'笔记本'**
  String get symLaptop;

  /// No description provided for @symPostOffice.
  ///
  /// In zh, this message translates to:
  /// **'邮局'**
  String get symPostOffice;

  /// No description provided for @symWeather.
  ///
  /// In zh, this message translates to:
  /// **'气象'**
  String get symWeather;

  /// No description provided for @symWater.
  ///
  /// In zh, this message translates to:
  /// **'供水站'**
  String get symWater;

  /// No description provided for @symHurricane.
  ///
  /// In zh, this message translates to:
  /// **'飓风'**
  String get symHurricane;

  /// No description provided for @symHorse.
  ///
  /// In zh, this message translates to:
  /// **'骑马'**
  String get symHorse;

  /// No description provided for @symDog.
  ///
  /// In zh, this message translates to:
  /// **'狗'**
  String get symDog;

  /// No description provided for @symCamping.
  ///
  /// In zh, this message translates to:
  /// **'露营'**
  String get symCamping;

  /// No description provided for @symShelter.
  ///
  /// In zh, this message translates to:
  /// **'避难所'**
  String get symShelter;

  /// No description provided for @symRedCross.
  ///
  /// In zh, this message translates to:
  /// **'红十字'**
  String get symRedCross;

  /// No description provided for @symFireAlarm.
  ///
  /// In zh, this message translates to:
  /// **'火警'**
  String get symFireAlarm;

  /// No description provided for @symEmergCenter.
  ///
  /// In zh, this message translates to:
  /// **'应急中心'**
  String get symEmergCenter;

  /// No description provided for @symCmdCenter.
  ///
  /// In zh, this message translates to:
  /// **'指挥中心'**
  String get symCmdCenter;

  /// No description provided for @symHandicap.
  ///
  /// In zh, this message translates to:
  /// **'残障'**
  String get symHandicap;

  /// No description provided for @symBigAircraft.
  ///
  /// In zh, this message translates to:
  /// **'大型飞机'**
  String get symBigAircraft;

  /// No description provided for @symGlider.
  ///
  /// In zh, this message translates to:
  /// **'滑翔机'**
  String get symGlider;

  /// No description provided for @symBalloon.
  ///
  /// In zh, this message translates to:
  /// **'气球'**
  String get symBalloon;

  /// No description provided for @symShip.
  ///
  /// In zh, this message translates to:
  /// **'船'**
  String get symShip;

  /// No description provided for @symSailboat.
  ///
  /// In zh, this message translates to:
  /// **'帆船'**
  String get symSailboat;

  /// No description provided for @symMobileSat.
  ///
  /// In zh, this message translates to:
  /// **'移动卫星'**
  String get symMobileSat;

  /// No description provided for @symSatAntenna.
  ///
  /// In zh, this message translates to:
  /// **'卫星天线'**
  String get symSatAntenna;

  /// No description provided for @symDigi.
  ///
  /// In zh, this message translates to:
  /// **'数字中继'**
  String get symDigi;

  /// No description provided for @symDigiTower.
  ///
  /// In zh, this message translates to:
  /// **'中继塔'**
  String get symDigiTower;

  /// No description provided for @symMicE.
  ///
  /// In zh, this message translates to:
  /// **'Mic-E 中继'**
  String get symMicE;

  /// No description provided for @symNode.
  ///
  /// In zh, this message translates to:
  /// **'节点'**
  String get symNode;

  /// No description provided for @symDxCluster.
  ///
  /// In zh, this message translates to:
  /// **'DX 集群'**
  String get symDxCluster;

  /// No description provided for @symHfGateway.
  ///
  /// In zh, this message translates to:
  /// **'HF 网关'**
  String get symHfGateway;

  /// No description provided for @symFileServer.
  ///
  /// In zh, this message translates to:
  /// **'文件服务器'**
  String get symFileServer;

  /// No description provided for @symTelephone.
  ///
  /// In zh, this message translates to:
  /// **'电话'**
  String get symTelephone;

  /// No description provided for @symGrid.
  ///
  /// In zh, this message translates to:
  /// **'网格'**
  String get symGrid;

  /// No description provided for @symXUnix.
  ///
  /// In zh, this message translates to:
  /// **'X/Unix'**
  String get symXUnix;

  /// No description provided for @symFmoStation.
  ///
  /// In zh, this message translates to:
  /// **'FMO 台站'**
  String get symFmoStation;

  /// No description provided for @filter.
  ///
  /// In zh, this message translates to:
  /// **'接收范围过滤'**
  String get filter;

  /// No description provided for @filterRadius.
  ///
  /// In zh, this message translates to:
  /// **'过滤半径(km)'**
  String get filterRadius;

  /// No description provided for @maxStations.
  ///
  /// In zh, this message translates to:
  /// **'最大台站数'**
  String get maxStations;

  /// No description provided for @receiveFilter.
  ///
  /// In zh, this message translates to:
  /// **'接收呼号筛选'**
  String get receiveFilter;

  /// No description provided for @receiveCountries.
  ///
  /// In zh, this message translates to:
  /// **'国家/地区'**
  String get receiveCountries;

  /// No description provided for @receiveOthers.
  ///
  /// In zh, this message translates to:
  /// **'其他台站'**
  String get receiveOthers;

  /// No description provided for @darkMode.
  ///
  /// In zh, this message translates to:
  /// **'深色模式'**
  String get darkMode;

  /// No description provided for @themeColor.
  ///
  /// In zh, this message translates to:
  /// **'主题颜色'**
  String get themeColor;

  /// No description provided for @language.
  ///
  /// In zh, this message translates to:
  /// **'语言'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get languageSystem;

  /// No description provided for @languageZh.
  ///
  /// In zh, this message translates to:
  /// **'中文'**
  String get languageZh;

  /// No description provided for @languageEn.
  ///
  /// In zh, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @languageZhTw.
  ///
  /// In zh, this message translates to:
  /// **'繁體中文'**
  String get languageZhTw;

  /// No description provided for @languageJa.
  ///
  /// In zh, this message translates to:
  /// **'日本語'**
  String get languageJa;

  /// No description provided for @languageId.
  ///
  /// In zh, this message translates to:
  /// **'Bahasa Indonesia'**
  String get languageId;

  /// No description provided for @languageEs.
  ///
  /// In zh, this message translates to:
  /// **'西班牙语'**
  String get languageEs;

  /// No description provided for @displaySettings.
  ///
  /// In zh, this message translates to:
  /// **'显示设置'**
  String get displaySettings;

  /// No description provided for @uiScale.
  ///
  /// In zh, this message translates to:
  /// **'界面缩放'**
  String get uiScale;

  /// No description provided for @reloadUi.
  ///
  /// In zh, this message translates to:
  /// **'重新加载界面'**
  String get reloadUi;

  /// No description provided for @reloadDone.
  ///
  /// In zh, this message translates to:
  /// **'已重新加载'**
  String get reloadDone;

  /// No description provided for @mapType.
  ///
  /// In zh, this message translates to:
  /// **'地图类型'**
  String get mapType;

  /// No description provided for @customMapTitle.
  ///
  /// In zh, this message translates to:
  /// **'自定义地图'**
  String get customMapTitle;

  /// No description provided for @customMapLibrary.
  ///
  /// In zh, this message translates to:
  /// **'管理自定义地图'**
  String get customMapLibrary;

  /// No description provided for @customMapImportImages.
  ///
  /// In zh, this message translates to:
  /// **'批量导入二维码图片'**
  String get customMapImportImages;

  /// No description provided for @customMapLibraryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有自定义图源。可添加图源、扫码或批量选择图片。'**
  String get customMapLibraryEmpty;

  /// No description provided for @customMapSkippedImages.
  ///
  /// In zh, this message translates to:
  /// **'跳过了 {count} 张无法识别的图片。'**
  String customMapSkippedImages(int count);

  /// No description provided for @customMapImportedCount.
  ///
  /// In zh, this message translates to:
  /// **'新增了 {count} 个图源。'**
  String customMapImportedCount(int count);

  /// No description provided for @customMapEdit.
  ///
  /// In zh, this message translates to:
  /// **'配置自定义地图'**
  String get customMapEdit;

  /// No description provided for @customMapName.
  ///
  /// In zh, this message translates to:
  /// **'图源名称'**
  String get customMapName;

  /// No description provided for @customMapService.
  ///
  /// In zh, this message translates to:
  /// **'服务地址（填相对路径时用）'**
  String get customMapService;

  /// No description provided for @customMapTemplate.
  ///
  /// In zh, this message translates to:
  /// **'瓦片 URL 模板'**
  String get customMapTemplate;

  /// No description provided for @customMapTemplateHint.
  ///
  /// In zh, this message translates to:
  /// **'填写完整 URL，或填写服务地址和瓦片路径。支持奥维占位符。'**
  String get customMapTemplateHint;

  /// No description provided for @customMapServerParts.
  ///
  /// In zh, this message translates to:
  /// **'子域列表或范围（可选）'**
  String get customMapServerParts;

  /// No description provided for @customMapProjection.
  ///
  /// In zh, this message translates to:
  /// **'投影与坐标'**
  String get customMapProjection;

  /// No description provided for @customMapMercator.
  ///
  /// In zh, this message translates to:
  /// **'全球墨卡托（WGS84）'**
  String get customMapMercator;

  /// No description provided for @customMapChinaMercator.
  ///
  /// In zh, this message translates to:
  /// **'中国墨卡托（GCJ-02）'**
  String get customMapChinaMercator;

  /// No description provided for @customMapGeographic.
  ///
  /// In zh, this message translates to:
  /// **'经纬度（WGS84）'**
  String get customMapGeographic;

  /// No description provided for @customMapTileSize.
  ///
  /// In zh, this message translates to:
  /// **'瓦片尺寸'**
  String get customMapTileSize;

  /// No description provided for @customMapMaxZoom.
  ///
  /// In zh, this message translates to:
  /// **'图源最大缩放级别'**
  String get customMapMaxZoom;

  /// No description provided for @customMapScanQr.
  ///
  /// In zh, this message translates to:
  /// **'扫描二维码'**
  String get customMapScanQr;

  /// No description provided for @customMapQrImage.
  ///
  /// In zh, this message translates to:
  /// **'打开二维码图片'**
  String get customMapQrImage;

  /// No description provided for @customMapPasteQr.
  ///
  /// In zh, this message translates to:
  /// **'粘贴二维码内容'**
  String get customMapPasteQr;

  /// No description provided for @customMapScanHint.
  ///
  /// In zh, this message translates to:
  /// **'将相机对准奥维分享的图源二维码。'**
  String get customMapScanHint;

  /// No description provided for @customMapInvalidQr.
  ///
  /// In zh, this message translates to:
  /// **'无法导入此二维码。请使用奥维分享的在线自定义地图二维码。'**
  String get customMapInvalidQr;

  /// No description provided for @customMapUnreadableQrImage.
  ///
  /// In zh, this message translates to:
  /// **'未能从图片读取二维码。请选择清晰的 PNG 或 JPG 图片（最多 16 MB）。'**
  String get customMapUnreadableQrImage;

  /// No description provided for @customMapCameraError.
  ///
  /// In zh, this message translates to:
  /// **'无法打开相机。请检查相机权限，或返回并选择二维码图片。'**
  String get customMapCameraError;

  /// No description provided for @customMapInvalidName.
  ///
  /// In zh, this message translates to:
  /// **'请输入图源名称。'**
  String get customMapInvalidName;

  /// No description provided for @customMapInvalidTemplate.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效的 HTTP(S) 瓦片地址，并包含缩放级别、列号和行号占位符。'**
  String get customMapInvalidTemplate;

  /// No description provided for @customMapInvalidServerParts.
  ///
  /// In zh, this message translates to:
  /// **'请检查子域列表或范围，例如 a-c 或 1-4。'**
  String get customMapInvalidServerParts;

  /// No description provided for @customMapInvalidZoom.
  ///
  /// In zh, this message translates to:
  /// **'墨卡托支持 0–24 级，经纬度支持 1–24 级。'**
  String get customMapInvalidZoom;

  /// No description provided for @customMapDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'删除这个自定义地图？'**
  String get customMapDeleteTitle;

  /// No description provided for @unit.
  ///
  /// In zh, this message translates to:
  /// **'单位'**
  String get unit;

  /// No description provided for @coordDatum.
  ///
  /// In zh, this message translates to:
  /// **'坐标基准'**
  String get coordDatum;

  /// No description provided for @stationSettings.
  ///
  /// In zh, this message translates to:
  /// **'电台设置'**
  String get stationSettings;

  /// No description provided for @connectionSettings.
  ///
  /// In zh, this message translates to:
  /// **'连接设置'**
  String get connectionSettings;

  /// No description provided for @chatSettings.
  ///
  /// In zh, this message translates to:
  /// **'聊天设置'**
  String get chatSettings;

  /// No description provided for @dataSettings.
  ///
  /// In zh, this message translates to:
  /// **'数据设置'**
  String get dataSettings;

  /// No description provided for @advancedSettings.
  ///
  /// In zh, this message translates to:
  /// **'高级设置'**
  String get advancedSettings;

  /// No description provided for @sponsors.
  ///
  /// In zh, this message translates to:
  /// **'赞助与鸣谢'**
  String get sponsors;

  /// No description provided for @sponsorsThanks.
  ///
  /// In zh, this message translates to:
  /// **'感谢每一位支持者'**
  String get sponsorsThanks;

  /// No description provided for @send.
  ///
  /// In zh, this message translates to:
  /// **'发送'**
  String get send;

  /// No description provided for @receive.
  ///
  /// In zh, this message translates to:
  /// **'接收'**
  String get receive;

  /// No description provided for @clear.
  ///
  /// In zh, this message translates to:
  /// **'清除'**
  String get clear;

  /// No description provided for @copy.
  ///
  /// In zh, this message translates to:
  /// **'复制'**
  String get copy;

  /// No description provided for @copied.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get copied;

  /// No description provided for @version.
  ///
  /// In zh, this message translates to:
  /// **'版本'**
  String get version;

  /// No description provided for @location.
  ///
  /// In zh, this message translates to:
  /// **'定位'**
  String get location;

  /// No description provided for @gpsStatus.
  ///
  /// In zh, this message translates to:
  /// **'GPS 状态'**
  String get gpsStatus;

  /// No description provided for @myLocation.
  ///
  /// In zh, this message translates to:
  /// **'我的位置'**
  String get myLocation;

  /// No description provided for @track.
  ///
  /// In zh, this message translates to:
  /// **'轨迹'**
  String get track;

  /// No description provided for @forwardingPath.
  ///
  /// In zh, this message translates to:
  /// **'转发路径'**
  String get forwardingPath;

  /// No description provided for @relatedStations.
  ///
  /// In zh, this message translates to:
  /// **'相关台站'**
  String get relatedStations;

  /// No description provided for @openInMap.
  ///
  /// In zh, this message translates to:
  /// **'在地图查看'**
  String get openInMap;

  /// No description provided for @openInOvital.
  ///
  /// In zh, this message translates to:
  /// **'在奥维地图打开'**
  String get openInOvital;

  /// No description provided for @ovitalOpened.
  ///
  /// In zh, this message translates to:
  /// **'已在奥维互动地图中定位'**
  String get ovitalOpened;

  /// No description provided for @ovitalFallback.
  ///
  /// In zh, this message translates to:
  /// **'未能连接奥维：请先在奥维「设置 → 高级」开启 Web 第三方接口（默认端口 57699）；坐标已复制，可粘贴到奥维搜索框。'**
  String get ovitalFallback;

  /// No description provided for @navigate.
  ///
  /// In zh, this message translates to:
  /// **'导航'**
  String get navigate;

  /// No description provided for @messageSent.
  ///
  /// In zh, this message translates to:
  /// **'消息已发送'**
  String get messageSent;

  /// No description provided for @enterMessage.
  ///
  /// In zh, this message translates to:
  /// **'输入消息'**
  String get enterMessage;

  /// No description provided for @noData.
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get noData;

  /// No description provided for @searchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索呼号 / 类型 / 网格 / 备注…'**
  String get searchHint;

  /// No description provided for @notFound.
  ///
  /// In zh, this message translates to:
  /// **'未找到台站'**
  String get notFound;

  /// No description provided for @totalStations.
  ///
  /// In zh, this message translates to:
  /// **'总数'**
  String get totalStations;

  /// No description provided for @sortBy.
  ///
  /// In zh, this message translates to:
  /// **'排序'**
  String get sortBy;

  /// No description provided for @sortCall.
  ///
  /// In zh, this message translates to:
  /// **'呼号'**
  String get sortCall;

  /// No description provided for @sortRecent.
  ///
  /// In zh, this message translates to:
  /// **'最近'**
  String get sortRecent;

  /// No description provided for @sortDistance.
  ///
  /// In zh, this message translates to:
  /// **'距离'**
  String get sortDistance;

  /// No description provided for @sortStatus.
  ///
  /// In zh, this message translates to:
  /// **'状态'**
  String get sortStatus;

  /// No description provided for @typeFilter.
  ///
  /// In zh, this message translates to:
  /// **'类型筛选'**
  String get typeFilter;

  /// No description provided for @aprslocusOnly.
  ///
  /// In zh, this message translates to:
  /// **'APRSlocus'**
  String get aprslocusOnly;

  /// No description provided for @confirmDelete.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除吗？'**
  String get confirmDelete;

  /// No description provided for @confirmRestartOobe.
  ///
  /// In zh, this message translates to:
  /// **'将重新进入首次启动向导，可重新设置呼号、接收地区等。 当前设置不会丢失，完成向导后继续使用。'**
  String get confirmRestartOobe;

  /// No description provided for @restartWizard.
  ///
  /// In zh, this message translates to:
  /// **'重新运行设置向导'**
  String get restartWizard;

  /// No description provided for @restartWizardTitle.
  ///
  /// In zh, this message translates to:
  /// **'重新运行设置向导？'**
  String get restartWizardTitle;

  /// No description provided for @oobeFilterTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择接收地区'**
  String get oobeFilterTitle;

  /// No description provided for @oobeFilterDesc.
  ///
  /// In zh, this message translates to:
  /// **'勾选要接收的国家/地区；不勾选则接收全部台站，不做限制'**
  String get oobeFilterDesc;

  /// No description provided for @oobeWelcomeTitle.
  ///
  /// In zh, this message translates to:
  /// **'欢迎使用 APRSlocus'**
  String get oobeWelcomeTitle;

  /// No description provided for @oobeWelcomeRealMap.
  ///
  /// In zh, this message translates to:
  /// **'实时地图'**
  String get oobeWelcomeRealMap;

  /// No description provided for @oobeWelcomeGps.
  ///
  /// In zh, this message translates to:
  /// **'GPS 定位上报'**
  String get oobeWelcomeGps;

  /// No description provided for @oobeWelcomeMsg.
  ///
  /// In zh, this message translates to:
  /// **'APRS 消息'**
  String get oobeWelcomeMsg;

  /// No description provided for @oobeWelcomeIs.
  ///
  /// In zh, this message translates to:
  /// **'接入 APRS-IS'**
  String get oobeWelcomeIs;

  /// No description provided for @oobeCallTitle.
  ///
  /// In zh, this message translates to:
  /// **'你的呼号'**
  String get oobeCallTitle;

  /// No description provided for @oobeSymbolTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择台站符号'**
  String get oobeSymbolTitle;

  /// No description provided for @oobeServerTitle.
  ///
  /// In zh, this message translates to:
  /// **'服务器（可选）'**
  String get oobeServerTitle;

  /// No description provided for @weatherData.
  ///
  /// In zh, this message translates to:
  /// **'气象数据'**
  String get weatherData;

  /// No description provided for @fmoInfo.
  ///
  /// In zh, this message translates to:
  /// **'FMO 台站信息'**
  String get fmoInfo;

  /// No description provided for @aprslocusInfo.
  ///
  /// In zh, this message translates to:
  /// **'APRSlocus 信息'**
  String get aprslocusInfo;

  /// No description provided for @locationInfo.
  ///
  /// In zh, this message translates to:
  /// **'位置信息'**
  String get locationInfo;

  /// No description provided for @recentPackets.
  ///
  /// In zh, this message translates to:
  /// **'最近数据包'**
  String get recentPackets;

  /// No description provided for @quickActions.
  ///
  /// In zh, this message translates to:
  /// **'快捷操作'**
  String get quickActions;

  /// No description provided for @copyCoords.
  ///
  /// In zh, this message translates to:
  /// **'复制坐标'**
  String get copyCoords;

  /// No description provided for @copyGrid.
  ///
  /// In zh, this message translates to:
  /// **'复制网格'**
  String get copyGrid;

  /// No description provided for @sender.
  ///
  /// In zh, this message translates to:
  /// **'发送方'**
  String get sender;

  /// No description provided for @time.
  ///
  /// In zh, this message translates to:
  /// **'时间'**
  String get time;

  /// No description provided for @message.
  ///
  /// In zh, this message translates to:
  /// **'消息'**
  String get message;

  /// No description provided for @groupChat.
  ///
  /// In zh, this message translates to:
  /// **'群组'**
  String get groupChat;

  /// No description provided for @newGroup.
  ///
  /// In zh, this message translates to:
  /// **'新建群组'**
  String get newGroup;

  /// No description provided for @sendTo.
  ///
  /// In zh, this message translates to:
  /// **'发送至'**
  String get sendTo;

  /// No description provided for @filterRule.
  ///
  /// In zh, this message translates to:
  /// **'过滤规则'**
  String get filterRule;

  /// No description provided for @saveAndApply.
  ///
  /// In zh, this message translates to:
  /// **'保存并应用过滤'**
  String get saveAndApply;

  /// No description provided for @useMyLocation.
  ///
  /// In zh, this message translates to:
  /// **'用我的位置作为过滤中心'**
  String get useMyLocation;

  /// No description provided for @noFixYet.
  ///
  /// In zh, this message translates to:
  /// **'尚未定位，无法获取当前位置'**
  String get noFixYet;

  /// No description provided for @invalidCoords.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效的经纬度和半径'**
  String get invalidCoords;

  /// No description provided for @filterSaved.
  ///
  /// In zh, this message translates to:
  /// **'过滤已保存并应用'**
  String get filterSaved;

  /// No description provided for @stationsShown.
  ///
  /// In zh, this message translates to:
  /// **'台站'**
  String get stationsShown;

  /// No description provided for @settingsDesc.
  ///
  /// In zh, this message translates to:
  /// **'电台、定位、链路与数据'**
  String get settingsDesc;

  /// No description provided for @radioCat.
  ///
  /// In zh, this message translates to:
  /// **'电台'**
  String get radioCat;

  /// No description provided for @radioCatDesc.
  ///
  /// In zh, this message translates to:
  /// **'呼号 · SSID · 符号'**
  String get radioCatDesc;

  /// No description provided for @beaconCat.
  ///
  /// In zh, this message translates to:
  /// **'定位上报'**
  String get beaconCat;

  /// No description provided for @beaconCatDesc.
  ///
  /// In zh, this message translates to:
  /// **'GPS · 信标 · 手动定位'**
  String get beaconCatDesc;

  /// No description provided for @connectionCat.
  ///
  /// In zh, this message translates to:
  /// **'服务器'**
  String get connectionCat;

  /// No description provided for @connectionCatDesc.
  ///
  /// In zh, this message translates to:
  /// **'两条链路与过滤范围'**
  String get connectionCatDesc;

  /// No description provided for @displayCat.
  ///
  /// In zh, this message translates to:
  /// **'显示'**
  String get displayCat;

  /// No description provided for @displayCatDesc.
  ///
  /// In zh, this message translates to:
  /// **'坐标 · 主题'**
  String get displayCatDesc;

  /// No description provided for @chatCat.
  ///
  /// In zh, this message translates to:
  /// **'聊天'**
  String get chatCat;

  /// No description provided for @chatCatDesc.
  ///
  /// In zh, this message translates to:
  /// **'记录 · 联系人'**
  String get chatCatDesc;

  /// No description provided for @dataCat.
  ///
  /// In zh, this message translates to:
  /// **'数据'**
  String get dataCat;

  /// No description provided for @dataCatDesc.
  ///
  /// In zh, this message translates to:
  /// **'清除本地数据'**
  String get dataCatDesc;

  /// No description provided for @advancedCat.
  ///
  /// In zh, this message translates to:
  /// **'高级'**
  String get advancedCat;

  /// No description provided for @advancedCatDesc.
  ///
  /// In zh, this message translates to:
  /// **'实验室 · 开发者'**
  String get advancedCatDesc;

  /// No description provided for @updateCat.
  ///
  /// In zh, this message translates to:
  /// **'更新'**
  String get updateCat;

  /// No description provided for @updateCatDesc.
  ///
  /// In zh, this message translates to:
  /// **'检查新版本'**
  String get updateCatDesc;

  /// No description provided for @checkUpdate.
  ///
  /// In zh, this message translates to:
  /// **'检查更新'**
  String get checkUpdate;

  /// No description provided for @myStationSettings.
  ///
  /// In zh, this message translates to:
  /// **'我的电台'**
  String get myStationSettings;

  /// No description provided for @myStationSettingsDesc.
  ///
  /// In zh, this message translates to:
  /// **'呼号 · SSID · 符号 · 信标'**
  String get myStationSettingsDesc;

  /// No description provided for @oobeWelcomeDesc.
  ///
  /// In zh, this message translates to:
  /// **'开始配置你的 APRS 电台'**
  String get oobeWelcomeDesc;

  /// No description provided for @oobeCallDesc.
  ///
  /// In zh, this message translates to:
  /// **'输入你的呼号'**
  String get oobeCallDesc;

  /// No description provided for @oobeSymbolDesc.
  ///
  /// In zh, this message translates to:
  /// **'符号代表台站类型，会随位置信标一起发送'**
  String get oobeSymbolDesc;

  /// No description provided for @oobeServerDesc.
  ///
  /// In zh, this message translates to:
  /// **'留空即不连服务器，软件只在本地工作。联网时请填写你信任的服务器与端口。'**
  String get oobeServerDesc;

  /// No description provided for @wizard.
  ///
  /// In zh, this message translates to:
  /// **'设置向导'**
  String get wizard;

  /// No description provided for @setStep.
  ///
  /// In zh, this message translates to:
  /// **'步骤'**
  String get setStep;

  /// No description provided for @chooseSymbol.
  ///
  /// In zh, this message translates to:
  /// **'选择台站符号'**
  String get chooseSymbol;

  /// No description provided for @settingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'地图坐标与显示偏好'**
  String get settingsSubtitle;

  /// No description provided for @stationSettingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'呼号、符号与信标'**
  String get stationSettingsSubtitle;

  /// No description provided for @connectionSettingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'两条链路可以同时在线，报文两边各收一份。'**
  String get connectionSettingsSubtitle;

  /// No description provided for @chatSettingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'消息记录与联系人'**
  String get chatSettingsSubtitle;

  /// No description provided for @dataSettingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'本地数据管理'**
  String get dataSettingsSubtitle;

  /// No description provided for @advancedSettingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'实验室与开发者工具'**
  String get advancedSettingsSubtitle;

  /// No description provided for @stationListTitle.
  ///
  /// In zh, this message translates to:
  /// **'台站列表'**
  String get stationListTitle;

  /// No description provided for @filters.
  ///
  /// In zh, this message translates to:
  /// **'筛选'**
  String get filters;

  /// No description provided for @clearAll.
  ///
  /// In zh, this message translates to:
  /// **'全部清除'**
  String get clearAll;

  /// No description provided for @statusFilter.
  ///
  /// In zh, this message translates to:
  /// **'状态'**
  String get statusFilter;

  /// No description provided for @typeGroup.
  ///
  /// In zh, this message translates to:
  /// **'类型'**
  String get typeGroup;

  /// No description provided for @appFilter.
  ///
  /// In zh, this message translates to:
  /// **'软件'**
  String get appFilter;

  /// No description provided for @mapMenu.
  ///
  /// In zh, this message translates to:
  /// **'地图菜单'**
  String get mapMenu;

  /// No description provided for @mapTypeTitle.
  ///
  /// In zh, this message translates to:
  /// **'地图类型'**
  String get mapTypeTitle;

  /// No description provided for @selectMapType.
  ///
  /// In zh, this message translates to:
  /// **'选择地图类型'**
  String get selectMapType;

  /// No description provided for @showTrails.
  ///
  /// In zh, this message translates to:
  /// **'显示轨迹'**
  String get showTrails;

  /// No description provided for @showStations.
  ///
  /// In zh, this message translates to:
  /// **'显示台站'**
  String get showStations;

  /// No description provided for @aboutTitle.
  ///
  /// In zh, this message translates to:
  /// **'关于'**
  String get aboutTitle;

  /// No description provided for @aboutSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'APRS 客户端 · 定位与地图'**
  String get aboutSubtitle;

  /// No description provided for @author.
  ///
  /// In zh, this message translates to:
  /// **'作者'**
  String get author;

  /// No description provided for @codeContributions.
  ///
  /// In zh, this message translates to:
  /// **'代码贡献'**
  String get codeContributions;

  /// No description provided for @codeContributionI18n.
  ///
  /// In zh, this message translates to:
  /// **'国际化 / 英文界面'**
  String get codeContributionI18n;

  /// No description provided for @codeContributionZhTw.
  ///
  /// In zh, this message translates to:
  /// **'繁体中文界面'**
  String get codeContributionZhTw;

  /// No description provided for @icomTitleSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'局域网直连 Icom 电台（IC-705 / IC-9700 / IC-7610 / IC-905），12 kHz PCM 音频与 CI-V 控制。'**
  String get icomTitleSubtitle;

  /// No description provided for @icomLinkStatusTitle.
  ///
  /// In zh, this message translates to:
  /// **'电台链路状态'**
  String get icomLinkStatusTitle;

  /// No description provided for @icomLinkConnected.
  ///
  /// In zh, this message translates to:
  /// **'已与 {model} 建立局域网直连'**
  String icomLinkConnected(String model);

  /// No description provided for @icomLinkHandshaking.
  ///
  /// In zh, this message translates to:
  /// **'未连接或正在握手'**
  String get icomLinkHandshaking;

  /// No description provided for @icomBindHint.
  ///
  /// In zh, this message translates to:
  /// **'开启后，APRS 音频收发数据源将直接绑定至 {model} 局域网直连'**
  String icomBindHint(String model);

  /// No description provided for @icomLinkPhase.
  ///
  /// In zh, this message translates to:
  /// **'链路阶段'**
  String get icomLinkPhase;

  /// No description provided for @icomRfStats.
  ///
  /// In zh, this message translates to:
  /// **'射频收发统计'**
  String get icomRfStats;

  /// No description provided for @icomAudioFmt.
  ///
  /// In zh, this message translates to:
  /// **'12000 Hz (LPCM 16-bit 单声道)'**
  String get icomAudioFmt;

  /// No description provided for @icomProcessing.
  ///
  /// In zh, this message translates to:
  /// **'处理中...'**
  String get icomProcessing;

  /// No description provided for @icomDisconnectRadio.
  ///
  /// In zh, this message translates to:
  /// **'断开电台连接'**
  String get icomDisconnectRadio;

  /// No description provided for @icomConnectRadio.
  ///
  /// In zh, this message translates to:
  /// **'立即连接 {model}'**
  String icomConnectRadio(String model);

  /// No description provided for @icomNetworkTitle.
  ///
  /// In zh, this message translates to:
  /// **'电台网络参数'**
  String get icomNetworkTitle;

  /// No description provided for @icomNetworkSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'选择电台型号预置并配置 IP 与 Network User 凭据'**
  String get icomNetworkSubtitle;

  /// No description provided for @icomModelPreset.
  ///
  /// In zh, this message translates to:
  /// **'电台型号预置'**
  String get icomModelPreset;

  /// No description provided for @icomIpHint.
  ///
  /// In zh, this message translates to:
  /// **'电台 IP 地址'**
  String get icomIpHint;

  /// No description provided for @icomUserHint.
  ///
  /// In zh, this message translates to:
  /// **'电台 Network User 名'**
  String get icomUserHint;

  /// No description provided for @icomPassHint.
  ///
  /// In zh, this message translates to:
  /// **'电台 Network User 密码'**
  String get icomPassHint;

  /// No description provided for @icomCredHint.
  ///
  /// In zh, this message translates to:
  /// **'提示：用户名和密码必须与电台内部 Network User Setting 完全一致。'**
  String get icomCredHint;

  /// No description provided for @icomCivTitle.
  ///
  /// In zh, this message translates to:
  /// **'CI-V 控制与发射设置'**
  String get icomCivTitle;

  /// No description provided for @icomCivSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'PTT 自动控制、前导延时与信标参数'**
  String get icomCivSubtitle;

  /// No description provided for @icomRfBeaconHint.
  ///
  /// In zh, this message translates to:
  /// **'是否允许通过电台射频自动周期发射信标（半双工，发射时自动静默监听）。'**
  String get icomRfBeaconHint;

  /// No description provided for @icomTxDelayLabel.
  ///
  /// In zh, this message translates to:
  /// **'发射前导延迟 (TX Delay, ms)'**
  String get icomTxDelayLabel;

  /// No description provided for @icomCivAddrLabel.
  ///
  /// In zh, this message translates to:
  /// **'电台 CI-V 地址 (十六进制)'**
  String get icomCivAddrLabel;

  /// No description provided for @icomControllerAddr.
  ///
  /// In zh, this message translates to:
  /// **'控制器地址'**
  String get icomControllerAddr;

  /// No description provided for @icomControllerAddrValue.
  ///
  /// In zh, this message translates to:
  /// **'0xE0 (默认)'**
  String get icomControllerAddrValue;

  /// No description provided for @icomGuideTitle.
  ///
  /// In zh, this message translates to:
  /// **'电台设置指引'**
  String get icomGuideTitle;

  /// No description provided for @icomGuideSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'在 Icom 电台上的必要准备步骤'**
  String get icomGuideSubtitle;

  /// No description provided for @icomGuide1Title.
  ///
  /// In zh, this message translates to:
  /// **'网络连接'**
  String get icomGuide1Title;

  /// No description provided for @icomGuide1Body.
  ///
  /// In zh, this message translates to:
  /// **'IC-705 在 MENU → SET → WLAN Set 里连路由器 Wi-Fi，或开热点给手机直连；IC-9700 / 7610 / 905 可直接接 LAN 口。'**
  String get icomGuide1Body;

  /// No description provided for @icomGuide2Title.
  ///
  /// In zh, this message translates to:
  /// **'添加网络用户'**
  String get icomGuide2Title;

  /// No description provided for @icomGuide2Body.
  ///
  /// In zh, this message translates to:
  /// **'进入 WLAN Set / Network Set → Network User Setting，添加一个用户（设置好用户名与密码），并开启允许连接。'**
  String get icomGuide2Body;

  /// No description provided for @icomGuide3Title.
  ///
  /// In zh, this message translates to:
  /// **'确认 CI-V 地址与端口'**
  String get icomGuide3Title;

  /// No description provided for @icomGuide3Body.
  ///
  /// In zh, this message translates to:
  /// **'进入 MENU → SET → Connectors → CI-V，确认 CI-V Address 与控制端口。'**
  String get icomGuide3Body;

  /// No description provided for @icomGuide4Title.
  ///
  /// In zh, this message translates to:
  /// **'设置模式与频率'**
  String get icomGuide4Title;

  /// No description provided for @icomGuide4Body.
  ///
  /// In zh, this message translates to:
  /// **'将电台对应频段模式设为 FM-D。'**
  String get icomGuide4Body;

  /// No description provided for @icomLogTitle.
  ///
  /// In zh, this message translates to:
  /// **'电台通信诊断日志'**
  String get icomLogTitle;

  /// No description provided for @icomLogSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'查看 Icom 局域网控制包与 CI-V 通信记录'**
  String get icomLogSubtitle;

  /// No description provided for @icomLogEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无通信日志'**
  String get icomLogEmpty;

  /// No description provided for @icomPhaseOpeningSockets.
  ///
  /// In zh, this message translates to:
  /// **'正在打开端口…'**
  String get icomPhaseOpeningSockets;

  /// No description provided for @icomPhaseDiscovering.
  ///
  /// In zh, this message translates to:
  /// **'正在发现电台…'**
  String get icomPhaseDiscovering;

  /// No description provided for @icomPhaseAuthenticating.
  ///
  /// In zh, this message translates to:
  /// **'正在登录电台…'**
  String get icomPhaseAuthenticating;

  /// No description provided for @icomPhaseNegotiating.
  ///
  /// In zh, this message translates to:
  /// **'正在协商音频流…'**
  String get icomPhaseNegotiating;

  /// No description provided for @icomPhaseOpeningStreams.
  ///
  /// In zh, this message translates to:
  /// **'正在打开数据流…'**
  String get icomPhaseOpeningStreams;

  /// No description provided for @icomPhaseReady.
  ///
  /// In zh, this message translates to:
  /// **'已连接（等待音频）'**
  String get icomPhaseReady;

  /// No description provided for @icomPhaseReceiving.
  ///
  /// In zh, this message translates to:
  /// **'已连接（接收中）'**
  String get icomPhaseReceiving;

  /// No description provided for @icomPhaseReconnect.
  ///
  /// In zh, this message translates to:
  /// **'连接中断，正在重连…'**
  String get icomPhaseReconnect;

  /// No description provided for @icomPhaseFailed.
  ///
  /// In zh, this message translates to:
  /// **'连接失败'**
  String get icomPhaseFailed;

  /// No description provided for @icomPhaseUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'当前平台不支持 IC-705 局域网直连'**
  String get icomPhaseUnsupported;

  /// No description provided for @icomSwitchTitle.
  ///
  /// In zh, this message translates to:
  /// **'WLAN 电台（{model}）'**
  String icomSwitchTitle(String model);

  /// No description provided for @icomLanAddr.
  ///
  /// In zh, this message translates to:
  /// **'电台地址'**
  String get icomLanAddr;

  /// No description provided for @icomCardActive.
  ///
  /// In zh, this message translates to:
  /// **'当前已启用 {model} 局域网直连模式。'**
  String icomCardActive(String model);

  /// No description provided for @icomConnectingTo.
  ///
  /// In zh, this message translates to:
  /// **'正在连接 {radio}'**
  String icomConnectingTo(String radio);

  /// No description provided for @icomConnectTitle.
  ///
  /// In zh, this message translates to:
  /// **'连接 {radio} 电台'**
  String icomConnectTitle(String radio);

  /// No description provided for @icomConnectingSub.
  ///
  /// In zh, this message translates to:
  /// **'正在连接 {radio}（{tnc}）…'**
  String icomConnectingSub(String radio, String tnc);

  /// No description provided for @icomDescHost.
  ///
  /// In zh, this message translates to:
  /// **'{host} · 局域网直连电台收发与 CI-V 控制'**
  String icomDescHost(String host);

  /// No description provided for @icomDescRadio.
  ///
  /// In zh, this message translates to:
  /// **'通过局域网直连 {radio} 电台收发报文与控制'**
  String icomDescRadio(String radio);

  /// No description provided for @modelIc705Desc.
  ///
  /// In zh, this message translates to:
  /// **'便携全模式 QRP 电台（内置 Wi-Fi AP / STA）'**
  String get modelIc705Desc;

  /// No description provided for @modelIc9700Desc.
  ///
  /// In zh, this message translates to:
  /// **'VHF/UHF/1.2GHz 全模式基站（以太网 LAN / Wi-Fi）'**
  String get modelIc9700Desc;

  /// No description provided for @modelIc7610Desc.
  ///
  /// In zh, this message translates to:
  /// **'HF/50MHz 双接收 SDR 基站（以太网 LAN）'**
  String get modelIc7610Desc;

  /// No description provided for @modelIc905Desc.
  ///
  /// In zh, this message translates to:
  /// **'144MHz~10GHz 全模式微波电台（以太网 LAN）'**
  String get modelIc905Desc;

  /// No description provided for @modelCustomName.
  ///
  /// In zh, this message translates to:
  /// **'自定义 / 其他 (Custom)'**
  String get modelCustomName;

  /// No description provided for @modelCustomDesc.
  ///
  /// In zh, this message translates to:
  /// **'自定义 Icom 电台 CI-V 地址与端口'**
  String get modelCustomDesc;

  /// No description provided for @assetWindowsPackage.
  ///
  /// In zh, this message translates to:
  /// **'Windows 安装包'**
  String get assetWindowsPackage;

  /// No description provided for @assetApkPackage.
  ///
  /// In zh, this message translates to:
  /// **'APK 安装包'**
  String get assetApkPackage;

  /// No description provided for @honorTagPerseverance.
  ///
  /// In zh, this message translates to:
  /// **'养生'**
  String get honorTagPerseverance;

  /// No description provided for @agentMode.
  ///
  /// In zh, this message translates to:
  /// **'智能体模式'**
  String get agentMode;

  /// No description provided for @agentModeDesc.
  ///
  /// In zh, this message translates to:
  /// **'开启后屏幕上出现一个 AI 聊天框，可以对话让它帮你改设置、发消息、查台站（需自行配置接口 Key）'**
  String get agentModeDesc;

  /// No description provided for @agentSettings.
  ///
  /// In zh, this message translates to:
  /// **'智能体设置'**
  String get agentSettings;

  /// No description provided for @agentSettingsDesc.
  ///
  /// In zh, this message translates to:
  /// **'接口地址 / Key / 模型，以及允许智能体执行哪些操作'**
  String get agentSettingsDesc;

  /// No description provided for @agentEnabled.
  ///
  /// In zh, this message translates to:
  /// **'启用智能体'**
  String get agentEnabled;

  /// No description provided for @agentBaseUrl.
  ///
  /// In zh, this message translates to:
  /// **'接口地址 (Base URL)'**
  String get agentBaseUrl;

  /// No description provided for @agentApiKey.
  ///
  /// In zh, this message translates to:
  /// **'接口 Key (API Key)'**
  String get agentApiKey;

  /// No description provided for @agentModel.
  ///
  /// In zh, this message translates to:
  /// **'模型'**
  String get agentModel;

  /// No description provided for @agentPreset.
  ///
  /// In zh, this message translates to:
  /// **'预设'**
  String get agentPreset;

  /// No description provided for @agentPresetCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get agentPresetCustom;

  /// No description provided for @agentSystemPrompt.
  ///
  /// In zh, this message translates to:
  /// **'系统提示词（可选）'**
  String get agentSystemPrompt;

  /// No description provided for @agentAllowSend.
  ///
  /// In zh, this message translates to:
  /// **'允许发送消息'**
  String get agentAllowSend;

  /// No description provided for @agentAllowSendDesc.
  ///
  /// In zh, this message translates to:
  /// **'允许智能体代为发送私信、群消息与信标'**
  String get agentAllowSendDesc;

  /// No description provided for @agentAllowSettings.
  ///
  /// In zh, this message translates to:
  /// **'允许修改设置'**
  String get agentAllowSettings;

  /// No description provided for @agentAllowSettingsDesc.
  ///
  /// In zh, this message translates to:
  /// **'允许智能体修改应用设置（关闭后仅可查看）'**
  String get agentAllowSettingsDesc;

  /// No description provided for @agentTest.
  ///
  /// In zh, this message translates to:
  /// **'测试连接'**
  String get agentTest;

  /// No description provided for @agentTesting.
  ///
  /// In zh, this message translates to:
  /// **'正在测试…'**
  String get agentTesting;

  /// No description provided for @agentTestOk.
  ///
  /// In zh, this message translates to:
  /// **'连接成功：{model}'**
  String agentTestOk(String model);

  /// No description provided for @agentNeedConfig.
  ///
  /// In zh, this message translates to:
  /// **'请先填写接口地址、Key 和模型'**
  String get agentNeedConfig;

  /// No description provided for @agentChatTitle.
  ///
  /// In zh, this message translates to:
  /// **'智能体助手'**
  String get agentChatTitle;

  /// No description provided for @agentInputHint.
  ///
  /// In zh, this message translates to:
  /// **'告诉智能体你想做什么…'**
  String get agentInputHint;

  /// No description provided for @agentSend.
  ///
  /// In zh, this message translates to:
  /// **'发送'**
  String get agentSend;

  /// No description provided for @agentClear.
  ///
  /// In zh, this message translates to:
  /// **'清空对话'**
  String get agentClear;

  /// No description provided for @agentClearConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定清空当前对话？'**
  String get agentClearConfirm;

  /// No description provided for @agentWelcome.
  ///
  /// In zh, this message translates to:
  /// **'你好，我是 APRSLocus 的智能体助手。你可以让我帮你改设置、发送消息、查看台站。请先在「智能体设置」里配置接口 Key。'**
  String get agentWelcome;

  /// No description provided for @agentThinking.
  ///
  /// In zh, this message translates to:
  /// **'思考中…'**
  String get agentThinking;

  /// No description provided for @agentError.
  ///
  /// In zh, this message translates to:
  /// **'出错了：{msg}'**
  String agentError(String msg);

  /// No description provided for @agentConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'智能体请求执行操作'**
  String get agentConfirmTitle;

  /// No description provided for @agentConfirmRun.
  ///
  /// In zh, this message translates to:
  /// **'允许'**
  String get agentConfirmRun;

  /// No description provided for @agentConfirmDeny.
  ///
  /// In zh, this message translates to:
  /// **'拒绝'**
  String get agentConfirmDeny;

  /// No description provided for @agentDenied.
  ///
  /// In zh, this message translates to:
  /// **'已拒绝该操作'**
  String get agentDenied;

  /// No description provided for @agentExecuted.
  ///
  /// In zh, this message translates to:
  /// **'已执行'**
  String get agentExecuted;

  /// No description provided for @agentToolResult.
  ///
  /// In zh, this message translates to:
  /// **'工具结果'**
  String get agentToolResult;

  /// No description provided for @agentStopped.
  ///
  /// In zh, this message translates to:
  /// **'已停止'**
  String get agentStopped;

  /// No description provided for @agentStop.
  ///
  /// In zh, this message translates to:
  /// **'停止'**
  String get agentStop;

  /// No description provided for @agentOpenSettings.
  ///
  /// In zh, this message translates to:
  /// **'智能体设置'**
  String get agentOpenSettings;

  /// No description provided for @agentNeedsEnable.
  ///
  /// In zh, this message translates to:
  /// **'请先在实验功能中开启「智能体模式」'**
  String get agentNeedsEnable;

  /// No description provided for @agentToolCalling.
  ///
  /// In zh, this message translates to:
  /// **'正在执行：{name}'**
  String agentToolCalling(String name);

  /// No description provided for @agentMinimize.
  ///
  /// In zh, this message translates to:
  /// **'收起'**
  String get agentMinimize;

  /// No description provided for @agentApiKeyTip.
  ///
  /// In zh, this message translates to:
  /// **'Key 只保存在本机，不会上传到任何 APRSlocus 服务器。'**
  String get agentApiKeyTip;

  /// No description provided for @agentPresetHint.
  ///
  /// In zh, this message translates to:
  /// **'快速填充接口与模型'**
  String get agentPresetHint;

  /// No description provided for @agentInterfaceSection.
  ///
  /// In zh, this message translates to:
  /// **'接口配置'**
  String get agentInterfaceSection;

  /// No description provided for @agentPermissions.
  ///
  /// In zh, this message translates to:
  /// **'权限'**
  String get agentPermissions;

  /// No description provided for @agentMemory.
  ///
  /// In zh, this message translates to:
  /// **'长期记忆'**
  String get agentMemory;

  /// No description provided for @agentMemoryDesc.
  ///
  /// In zh, this message translates to:
  /// **'让智能体跨对话记住你的偏好与常用信息'**
  String get agentMemoryDesc;

  /// No description provided for @agentMemoryOn.
  ///
  /// In zh, this message translates to:
  /// **'启用长期记忆'**
  String get agentMemoryOn;

  /// No description provided for @agentMemoryHint.
  ///
  /// In zh, this message translates to:
  /// **'智能体可自行调用「记住 / 忘记」工具，也可由你直接说「记住…」。记忆只存在本机。'**
  String get agentMemoryHint;

  /// No description provided for @agentMemoryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无记忆。对智能体说「记住…」即可添加。'**
  String get agentMemoryEmpty;

  /// No description provided for @agentMemoryClear.
  ///
  /// In zh, this message translates to:
  /// **'清空全部记忆'**
  String get agentMemoryClear;

  /// No description provided for @agentMemoryClearConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定清空全部长期记忆？此操作不可撤销。'**
  String get agentMemoryClearConfirm;

  /// No description provided for @agentCompress.
  ///
  /// In zh, this message translates to:
  /// **'对话压缩'**
  String get agentCompress;

  /// No description provided for @agentCompressDesc.
  ///
  /// In zh, this message translates to:
  /// **'历史变长时自动把旧对话折叠成摘要，省上下文'**
  String get agentCompressDesc;

  /// No description provided for @agentCompressOn.
  ///
  /// In zh, this message translates to:
  /// **'启用自动压缩'**
  String get agentCompressOn;

  /// No description provided for @agentCompressHint.
  ///
  /// In zh, this message translates to:
  /// **'超过约 40 条消息时自动压缩。摘要会保留在系统提示里，最近的对话不受影响。'**
  String get agentCompressHint;

  /// No description provided for @agentCompressNow.
  ///
  /// In zh, this message translates to:
  /// **'立即压缩'**
  String get agentCompressNow;

  /// No description provided for @agentCompressNothing.
  ///
  /// In zh, this message translates to:
  /// **'没有可压缩的内容'**
  String get agentCompressNothing;

  /// No description provided for @agentCompressDone.
  ///
  /// In zh, this message translates to:
  /// **'已压缩对话'**
  String get agentCompressDone;

  /// No description provided for @agentAllowNetwork.
  ///
  /// In zh, this message translates to:
  /// **'允许联网请求'**
  String get agentAllowNetwork;

  /// No description provided for @agentAllowNetworkDesc.
  ///
  /// In zh, this message translates to:
  /// **'允许智能体主动发起 HTTP 请求（GET / POST / PUT / DELETE…）。默认关闭；开启后每次请求仍需你确认。'**
  String get agentAllowNetworkDesc;

  /// No description provided for @agentNoFinalAnswer.
  ///
  /// In zh, this message translates to:
  /// **'已达到本轮的连续操作次数上限，没能给出结论。再发一句「继续」让它接着做。'**
  String get agentNoFinalAnswer;

  /// No description provided for @agentTool_http_request.
  ///
  /// In zh, this message translates to:
  /// **'发起网络请求'**
  String get agentTool_http_request;

  /// No description provided for @agentTool_save_memory.
  ///
  /// In zh, this message translates to:
  /// **'记住一条信息'**
  String get agentTool_save_memory;

  /// No description provided for @agentTool_list_memories.
  ///
  /// In zh, this message translates to:
  /// **'查看记忆'**
  String get agentTool_list_memories;

  /// No description provided for @agentTool_forget_memory.
  ///
  /// In zh, this message translates to:
  /// **'忘记一条信息'**
  String get agentTool_forget_memory;

  /// No description provided for @huangyanTitle.
  ///
  /// In zh, this message translates to:
  /// **'黄岩岛'**
  String get huangyanTitle;

  /// No description provided for @huangyanBadge.
  ///
  /// In zh, this message translates to:
  /// **'隐藏台站 · 中国固有领土'**
  String get huangyanBadge;

  /// No description provided for @huangyanTagline.
  ///
  /// In zh, this message translates to:
  /// **'南海中沙群岛东部的环礁，中国固有领土'**
  String get huangyanTagline;

  /// No description provided for @huangyanShort.
  ///
  /// In zh, this message translates to:
  /// **'中国固有领土 · 南海中沙群岛东部环礁'**
  String get huangyanShort;

  /// No description provided for @huangyanGrid.
  ///
  /// In zh, this message translates to:
  /// **'OL98gd'**
  String get huangyanGrid;

  /// No description provided for @huangyanGeoHead.
  ///
  /// In zh, this message translates to:
  /// **'地理位置'**
  String get huangyanGeoHead;

  /// No description provided for @huangyanGeoBody.
  ///
  /// In zh, this message translates to:
  /// **'黄岩岛（又称民主礁）位于南海中沙群岛东部，是一个呈等腰三角形的大环礁，周长约 55 公里，礁盘面积约 150 平方公里，其中包括长约 15 公里的潟湖。礁缘多数隐没于水下，退潮时可见部分礁块露出海面，是中沙群岛中唯一露出水面的岛礁。'**
  String get huangyanGeoBody;

  /// No description provided for @huangyanHistoryHead.
  ///
  /// In zh, this message translates to:
  /// **'历史由来'**
  String get huangyanHistoryHead;

  /// No description provided for @huangyanHistory1.
  ///
  /// In zh, this message translates to:
  /// **'中国很早便有关于黄岩岛的历史记载。元代天文学家郭守敬奉旨「四海测验」，1297 年曾在该海域设立观测点；此后历代官方舆图与航海文献均把黄岩岛列入中国版图，海南、广东一带渔民世代在此海域捕鱼作业，并称之为「黄岩」，西方海图后沿称 Scarborough Shoal。'**
  String get huangyanHistory1;

  /// No description provided for @huangyanHistory2.
  ///
  /// In zh, this message translates to:
  /// **'现代以来，中国政府一直对黄岩岛及其附近海域行使主权和管辖。1983 年，中国地名委员会正式公布标准名称为「黄岩岛」。'**
  String get huangyanHistory2;

  /// No description provided for @huangyanHamHead.
  ///
  /// In zh, this message translates to:
  /// **'业余无线电'**
  String get huangyanHamHead;

  /// No description provided for @huangyanHamBody.
  ///
  /// In zh, this message translates to:
  /// **'在业余无线电领域，黄岩岛以 DXCC 实体呼号前缀 BS7 为人熟知。1995 年，中国与多国爱好者联合发起 BS7H 远征，让这片环礁首次出现在全球广播电台的日志之中，此后被称为「稀有而令人向往」的 DX 目的地。'**
  String get huangyanHamBody;

  /// No description provided for @huangyanLegal.
  ///
  /// In zh, this message translates to:
  /// **'本卡片所引资料仅用于业余无线电科普展示。黄岩岛是中国固有领土，中国对其及其附近海域拥有无可争辩的主权。'**
  String get huangyanLegal;

  /// No description provided for @huangyanTagReef.
  ///
  /// In zh, this message translates to:
  /// **'珊瑚环礁'**
  String get huangyanTagReef;

  /// No description provided for @huangyanTagDxcc.
  ///
  /// In zh, this message translates to:
  /// **'DXCC BS7'**
  String get huangyanTagDxcc;

  /// No description provided for @huangyanTagAxis.
  ///
  /// In zh, this message translates to:
  /// **'中沙群岛'**
  String get huangyanTagAxis;

  /// No description provided for @huangyanFootNote.
  ///
  /// In zh, this message translates to:
  /// **'资料整理自公开地理与历史文献，仅供科普参考。'**
  String get huangyanFootNote;

  /// No description provided for @huangyanOpen.
  ///
  /// In zh, this message translates to:
  /// **'打开介绍页'**
  String get huangyanOpen;

  /// No description provided for @agentTabConnection.
  ///
  /// In zh, this message translates to:
  /// **'连接'**
  String get agentTabConnection;

  /// No description provided for @agentTabPermissions.
  ///
  /// In zh, this message translates to:
  /// **'权限'**
  String get agentTabPermissions;

  /// No description provided for @agentTabAutomation.
  ///
  /// In zh, this message translates to:
  /// **'自动化'**
  String get agentTabAutomation;

  /// No description provided for @agentSystemPromptHint.
  ///
  /// In zh, this message translates to:
  /// **'留空则使用内置提示'**
  String get agentSystemPromptHint;

  /// No description provided for @agentAlwaysAllow.
  ///
  /// In zh, this message translates to:
  /// **'始终允许'**
  String get agentAlwaysAllow;

  /// No description provided for @agentAlwaysAllowDesc.
  ///
  /// In zh, this message translates to:
  /// **'已放行的工具，执行时不再询问。在确认条上点「始终允许」可加入此列表。'**
  String get agentAlwaysAllowDesc;

  /// No description provided for @agentAlwaysAllowEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无。在操作确认条上点「始终允许」即可添加。'**
  String get agentAlwaysAllowEmpty;

  /// No description provided for @agentAlwaysAllowClear.
  ///
  /// In zh, this message translates to:
  /// **'清除全部放行'**
  String get agentAlwaysAllowClear;

  /// No description provided for @agentAutoReply.
  ///
  /// In zh, this message translates to:
  /// **'自动回复'**
  String get agentAutoReply;

  /// No description provided for @agentAutoReplyDesc.
  ///
  /// In zh, this message translates to:
  /// **'收到新消息时让智能体自动回一条（实验）'**
  String get agentAutoReplyDesc;

  /// No description provided for @agentAutoReplyOn.
  ///
  /// In zh, this message translates to:
  /// **'启用自动回复'**
  String get agentAutoReplyOn;

  /// No description provided for @agentAutoReplyHint.
  ///
  /// In zh, this message translates to:
  /// **'仅回复私聊；受安静时段与冷却限制；需开启「允许发送消息」。'**
  String get agentAutoReplyHint;

  /// No description provided for @agentReplyGroups.
  ///
  /// In zh, this message translates to:
  /// **'也回复群聊'**
  String get agentReplyGroups;

  /// No description provided for @agentReplyGroupsDesc.
  ///
  /// In zh, this message translates to:
  /// **'群里自动说话风险更大，默认关闭'**
  String get agentReplyGroupsDesc;

  /// No description provided for @agentQuietHours.
  ///
  /// In zh, this message translates to:
  /// **'安静时段'**
  String get agentQuietHours;

  /// No description provided for @agentQuietHoursDesc.
  ///
  /// In zh, this message translates to:
  /// **'形如 23:00-07:00；留空=不限。此时间段内不自动回复。'**
  String get agentQuietHoursDesc;

  /// No description provided for @agentTasks.
  ///
  /// In zh, this message translates to:
  /// **'定时任务'**
  String get agentTasks;

  /// No description provided for @agentTasksDesc.
  ///
  /// In zh, this message translates to:
  /// **'到点让智能体自动跑一段指令'**
  String get agentTasksDesc;

  /// No description provided for @agentTasksEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无定时任务'**
  String get agentTasksEmpty;

  /// No description provided for @agentTaskNew.
  ///
  /// In zh, this message translates to:
  /// **'新建定时任务'**
  String get agentTaskNew;

  /// No description provided for @agentTaskPrompt.
  ///
  /// In zh, this message translates to:
  /// **'指令'**
  String get agentTaskPrompt;

  /// No description provided for @agentTaskPromptHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：总结最近一小时的台站'**
  String get agentTaskPromptHint;

  /// No description provided for @agentTaskInterval.
  ///
  /// In zh, this message translates to:
  /// **'间隔（分钟）'**
  String get agentTaskInterval;

  /// No description provided for @agentTaskIntervalHint.
  ///
  /// In zh, this message translates to:
  /// **'0 = 只跑一次；循环最短 1 分钟'**
  String get agentTaskIntervalHint;

  /// No description provided for @agentTaskCreate.
  ///
  /// In zh, this message translates to:
  /// **'创建'**
  String get agentTaskCreate;

  /// No description provided for @agentTaskDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get agentTaskDelete;

  /// No description provided for @agentTaskEvery.
  ///
  /// In zh, this message translates to:
  /// **'每 {n} 分钟'**
  String agentTaskEvery(int n);

  /// No description provided for @agentTaskOnce.
  ///
  /// In zh, this message translates to:
  /// **'只跑一次'**
  String get agentTaskOnce;

  /// No description provided for @agentAutoReplyPrompt.
  ///
  /// In zh, this message translates to:
  /// **'【自动回复】{from} 发来消息：{text} 你可以调用只读工具（查台站、消息等）获取事实，但不要执行任何改动设置或发送消息的操作。最终只输出要回复给对方的那一句话。'**
  String agentAutoReplyPrompt(String from, String text);

  /// No description provided for @agentTool_get_app_state.
  ///
  /// In zh, this message translates to:
  /// **'读取应用状态'**
  String get agentTool_get_app_state;

  /// No description provided for @agentTool_list_groups.
  ///
  /// In zh, this message translates to:
  /// **'列出群组'**
  String get agentTool_list_groups;

  /// No description provided for @agentTool_search_stations.
  ///
  /// In zh, this message translates to:
  /// **'搜索台站'**
  String get agentTool_search_stations;

  /// No description provided for @agentTool_list_stations.
  ///
  /// In zh, this message translates to:
  /// **'列出台站'**
  String get agentTool_list_stations;

  /// No description provided for @agentTool_station_detail.
  ///
  /// In zh, this message translates to:
  /// **'台站详情'**
  String get agentTool_station_detail;

  /// No description provided for @agentTool_read_messages.
  ///
  /// In zh, this message translates to:
  /// **'读取消息'**
  String get agentTool_read_messages;

  /// No description provided for @agentTool_send_message.
  ///
  /// In zh, this message translates to:
  /// **'发送消息'**
  String get agentTool_send_message;

  /// No description provided for @agentTool_send_beacon_now.
  ///
  /// In zh, this message translates to:
  /// **'立即发送信标'**
  String get agentTool_send_beacon_now;

  /// No description provided for @agentTool_set_preferences.
  ///
  /// In zh, this message translates to:
  /// **'修改偏好设置'**
  String get agentTool_set_preferences;

  /// No description provided for @agentTool_set_station_filters.
  ///
  /// In zh, this message translates to:
  /// **'修改台站过滤'**
  String get agentTool_set_station_filters;

  /// No description provided for @agentTool_set_nickname.
  ///
  /// In zh, this message translates to:
  /// **'修改呼号信息'**
  String get agentTool_set_nickname;

  /// No description provided for @agentTool_navigate.
  ///
  /// In zh, this message translates to:
  /// **'切换页面'**
  String get agentTool_navigate;

  /// No description provided for @agentTool_create_task.
  ///
  /// In zh, this message translates to:
  /// **'新建定时任务'**
  String get agentTool_create_task;

  /// No description provided for @agentTool_list_tasks.
  ///
  /// In zh, this message translates to:
  /// **'列出定时任务'**
  String get agentTool_list_tasks;

  /// No description provided for @agentTool_cancel_task.
  ///
  /// In zh, this message translates to:
  /// **'取消定时任务'**
  String get agentTool_cancel_task;

  /// No description provided for @agentTool_set_connection_server.
  ///
  /// In zh, this message translates to:
  /// **'修改服务器地址'**
  String get agentTool_set_connection_server;

  /// No description provided for @agentTool_set_connection_source.
  ///
  /// In zh, this message translates to:
  /// **'修改连接方式'**
  String get agentTool_set_connection_source;

  /// No description provided for @agentTool_connect.
  ///
  /// In zh, this message translates to:
  /// **'连接'**
  String get agentTool_connect;

  /// No description provided for @agentTool_disconnect.
  ///
  /// In zh, this message translates to:
  /// **'断开连接'**
  String get agentTool_disconnect;

  /// No description provided for @agentTool_nearby_stations.
  ///
  /// In zh, this message translates to:
  /// **'附近台站'**
  String get agentTool_nearby_stations;

  /// No description provided for @agentTool_reply_message.
  ///
  /// In zh, this message translates to:
  /// **'回复消息'**
  String get agentTool_reply_message;

  /// No description provided for @agentTool_send_group_message.
  ///
  /// In zh, this message translates to:
  /// **'群发消息'**
  String get agentTool_send_group_message;

  /// No description provided for @agentTool_create_group.
  ///
  /// In zh, this message translates to:
  /// **'创建群组'**
  String get agentTool_create_group;

  /// No description provided for @agentTool_set_task_enabled.
  ///
  /// In zh, this message translates to:
  /// **'暂停/恢复任务'**
  String get agentTool_set_task_enabled;

  /// No description provided for @agentTool_list_strategy.
  ///
  /// In zh, this message translates to:
  /// **'列出策略图层'**
  String get agentTool_list_strategy;

  /// No description provided for @agentTool_strategy_add_point.
  ///
  /// In zh, this message translates to:
  /// **'添加标点'**
  String get agentTool_strategy_add_point;

  /// No description provided for @agentTool_strategy_add_rally.
  ///
  /// In zh, this message translates to:
  /// **'添加集合点'**
  String get agentTool_strategy_add_rally;

  /// No description provided for @agentTool_strategy_add_circle.
  ///
  /// In zh, this message translates to:
  /// **'添加圆圈'**
  String get agentTool_strategy_add_circle;

  /// No description provided for @agentTool_strategy_add_line.
  ///
  /// In zh, this message translates to:
  /// **'添加划线'**
  String get agentTool_strategy_add_line;

  /// No description provided for @agentTool_strategy_update.
  ///
  /// In zh, this message translates to:
  /// **'修改策略元素'**
  String get agentTool_strategy_update;

  /// No description provided for @agentTool_strategy_delete.
  ///
  /// In zh, this message translates to:
  /// **'删除策略元素'**
  String get agentTool_strategy_delete;

  /// No description provided for @agentTool_strategy_clear.
  ///
  /// In zh, this message translates to:
  /// **'清空策略图层'**
  String get agentTool_strategy_clear;

  /// No description provided for @agentTool_strategy_request_snapshot.
  ///
  /// In zh, this message translates to:
  /// **'请求重播图层'**
  String get agentTool_strategy_request_snapshot;

  /// No description provided for @agentTool_unknown.
  ///
  /// In zh, this message translates to:
  /// **'执行操作'**
  String get agentTool_unknown;

  /// No description provided for @agentMessageTasks.
  ///
  /// In zh, this message translates to:
  /// **'消息触发'**
  String get agentMessageTasks;

  /// No description provided for @agentMessageTasksDesc.
  ///
  /// In zh, this message translates to:
  /// **'收到新消息时让智能体跑一段指令'**
  String get agentMessageTasksDesc;

  /// No description provided for @agentMessageTasksEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无消息触发任务'**
  String get agentMessageTasksEmpty;

  /// No description provided for @agentMessageTaskNew.
  ///
  /// In zh, this message translates to:
  /// **'新建消息触发任务'**
  String get agentMessageTaskNew;

  /// No description provided for @agentMessageTaskPromptHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：把这条消息里的位置记下来'**
  String get agentMessageTaskPromptHint;

  /// No description provided for @agentMessageTaskEvery.
  ///
  /// In zh, this message translates to:
  /// **'收到消息时'**
  String get agentMessageTaskEvery;

  /// No description provided for @agentMessageTaskRunPrompt.
  ///
  /// In zh, this message translates to:
  /// **'【消息触发】已启用你的第 {n} 条消息触发任务。 任务指令：{task} 本条新消息来自 {from}：{text} 请执行该任务指令，只输出执行结果或结论本身，不要输出这句说明。'**
  String agentMessageTaskRunPrompt(
    int n,
    String task,
    String from,
    String text,
  );

  /// No description provided for @agentNoticeTitle.
  ///
  /// In zh, this message translates to:
  /// **'智能体使用告知'**
  String get agentNoticeTitle;

  /// No description provided for @agentNoticeAccept.
  ///
  /// In zh, this message translates to:
  /// **'同意并启用'**
  String get agentNoticeAccept;

  /// No description provided for @agentNoticeDecline.
  ///
  /// In zh, this message translates to:
  /// **'暂不启用'**
  String get agentNoticeDecline;

  /// No description provided for @agentNoticeBody.
  ///
  /// In zh, this message translates to:
  /// **'智能体会把对话内容与读取到的本机数据（台站、位置、消息、设置等）发送给你配置的大模型服务。'**
  String get agentNoticeBody;

  /// No description provided for @agentStreamReply.
  ///
  /// In zh, this message translates to:
  /// **'逐字回复'**
  String get agentStreamReply;

  /// No description provided for @agentStreamReplyDesc.
  ///
  /// In zh, this message translates to:
  /// **'模型边生成边显示。后端不支持流式时自动退回整段显示，不会少一句回复。'**
  String get agentStreamReplyDesc;

  /// No description provided for @agentToolHistory.
  ///
  /// In zh, this message translates to:
  /// **'工具操作历史'**
  String get agentToolHistory;

  /// No description provided for @agentToolHistoryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有工具操作记录。让智能体帮你做点事，这里会一条条记下来。'**
  String get agentToolHistoryEmpty;

  /// No description provided for @agentToolWorking.
  ///
  /// In zh, this message translates to:
  /// **'正在操作：{tool}'**
  String agentToolWorking(String tool);

  /// No description provided for @agentToolDenied.
  ///
  /// In zh, this message translates to:
  /// **'已拒绝'**
  String get agentToolDenied;

  /// No description provided for @agentToolFailed.
  ///
  /// In zh, this message translates to:
  /// **'失败'**
  String get agentToolFailed;

  /// No description provided for @codeContributionTranslation.
  ///
  /// In zh, this message translates to:
  /// **'翻译'**
  String get codeContributionTranslation;

  /// No description provided for @dataSourceTxHint.
  ///
  /// In zh, this message translates to:
  /// **'位置/状态报文默认发往所有已连接链路；消息只走「消息发送路径」选中的那一条。'**
  String get dataSourceTxHint;

  /// No description provided for @dataSourceTxBadge.
  ///
  /// In zh, this message translates to:
  /// **'发射'**
  String get dataSourceTxBadge;

  /// No description provided for @dataSourceIgateHint.
  ///
  /// In zh, this message translates to:
  /// **'想当网关（把射频收到的报文转到互联网）就同时勾选 APRS-IS 与 TNC/音频，然后在下面打开「网关」。'**
  String get dataSourceIgateHint;

  /// No description provided for @igateTitle.
  ///
  /// In zh, this message translates to:
  /// **'网关（iGate）'**
  String get igateTitle;

  /// No description provided for @igateSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'把射频收到的报文送上 APRS-IS'**
  String get igateSubtitle;

  /// No description provided for @igateEnable.
  ///
  /// In zh, this message translates to:
  /// **'启用网关'**
  String get igateEnable;

  /// No description provided for @igateHint.
  ///
  /// In zh, this message translates to:
  /// **'射频收到的报文会转发到 APRS-IS（带 qAr / qAR 与你的呼号）。需同时启用 APRS-IS 和射频来源。'**
  String get igateHint;

  /// No description provided for @igateNeedRf.
  ///
  /// In zh, this message translates to:
  /// **'还差射频来源：勾选 TNC、音频、K10 或航点。'**
  String get igateNeedRf;

  /// No description provided for @igateNeedIs.
  ///
  /// In zh, this message translates to:
  /// **'还没启用 APRS-IS：请在上面勾选 APRS-IS，否则网关没有可转递的目标网络。'**
  String get igateNeedIs;

  /// No description provided for @igateTwoWay.
  ///
  /// In zh, this message translates to:
  /// **'双向网关（向射频转递消息）'**
  String get igateTwoWay;

  /// No description provided for @igateTwoWayHint.
  ///
  /// In zh, this message translates to:
  /// **'开启后会真的在射频发射：只转给最近听到的台站的点对点消息，广播不转。'**
  String get igateTwoWayHint;

  /// No description provided for @igateStatToIs.
  ///
  /// In zh, this message translates to:
  /// **'已转递 → APRS-IS（条）'**
  String get igateStatToIs;

  /// No description provided for @igateStatToRf.
  ///
  /// In zh, this message translates to:
  /// **'已转递 → 射频（条）'**
  String get igateStatToRf;

  /// No description provided for @igateStatDup.
  ///
  /// In zh, this message translates to:
  /// **'重复丢弃（条）'**
  String get igateStatDup;

  /// No description provided for @igateResetStats.
  ///
  /// In zh, this message translates to:
  /// **'清空统计'**
  String get igateResetStats;

  /// No description provided for @igateStatRfSeen.
  ///
  /// In zh, this message translates to:
  /// **'射频收到（条）'**
  String get igateStatRfSeen;

  /// No description provided for @igateStatBlocked.
  ///
  /// In zh, this message translates to:
  /// **'环路拒收（条）'**
  String get igateStatBlocked;

  /// No description provided for @igateStatOwn.
  ///
  /// In zh, this message translates to:
  /// **'本机呼号拒收（条）'**
  String get igateStatOwn;

  /// No description provided for @igateAllowOwn.
  ///
  /// In zh, this message translates to:
  /// **'允许本机呼号的射频包上传'**
  String get igateAllowOwn;

  /// No description provided for @igateAllowOwnHint.
  ///
  /// In zh, this message translates to:
  /// **'默认关闭：本机呼号的射频包不上传 APRS-IS。个别电台只能经这条链路上网，需要时再打开。'**
  String get igateAllowOwnHint;

  /// No description provided for @igateRfDown.
  ///
  /// In zh, this message translates to:
  /// **'射频链路没连上，网关无法转递。先查设备页里 TNC / 音频 / K10 / 航点是否已连接。'**
  String get igateRfDown;

  /// No description provided for @igateIsDown.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS 没连上：网关没有可转递的目标网络。等它连上（链路状态卡里能看到）后数字才会开始涨。'**
  String get igateIsDown;

  /// No description provided for @igateNoRfTraffic.
  ///
  /// In zh, this message translates to:
  /// **'射频上一条报文都没收到：网关条件齐了但无报文可转。查电台音量 / 静噪、天线和日志。'**
  String get igateNoRfTraffic;

  /// No description provided for @igateAllRejected.
  ///
  /// In zh, this message translates to:
  /// **'收到了射频报文但全被环路防护拒收：它们带 TCPIP* / q 构造，本来就从互联网来。这是正常保护。'**
  String get igateAllRejected;

  /// No description provided for @grpSysJoined.
  ///
  /// In zh, this message translates to:
  /// **'{call} 加入了群聊'**
  String grpSysJoined(String call);

  /// No description provided for @grpSysLeft.
  ///
  /// In zh, this message translates to:
  /// **'{call} 离开了群聊'**
  String grpSysLeft(String call);

  /// No description provided for @grpSysJoinReq.
  ///
  /// In zh, this message translates to:
  /// **'{call} 申请加入群聊'**
  String grpSysJoinReq(String call);

  /// No description provided for @grpSysDeclined.
  ///
  /// In zh, this message translates to:
  /// **'{call} 拒绝了邀请'**
  String grpSysDeclined(String call);

  /// No description provided for @grpInviteTitle.
  ///
  /// In zh, this message translates to:
  /// **'群聊邀请'**
  String get grpInviteTitle;

  /// No description provided for @grpInviteBody.
  ///
  /// In zh, this message translates to:
  /// **'{from} 邀请你加入「{name}」'**
  String grpInviteBody(String from, String name);

  /// No description provided for @grpNameInvalid.
  ///
  /// In zh, this message translates to:
  /// **'群名不能为空、不能包含冒号或换行'**
  String get grpNameInvalid;

  /// No description provided for @grpNameTooLong.
  ///
  /// In zh, this message translates to:
  /// **'群名最长 {max} 个字符（过长会让邀请报文超出 APRS 消息上限）'**
  String grpNameTooLong(int max);

  /// No description provided for @grpInviteSent.
  ///
  /// In zh, this message translates to:
  /// **'已向 {n} 位成员发出邀请'**
  String grpInviteSent(int n);

  /// No description provided for @grpSelfPending.
  ///
  /// In zh, this message translates to:
  /// **'等待群主确认'**
  String get grpSelfPending;

  /// No description provided for @deviceOverviewTitle.
  ///
  /// In zh, this message translates to:
  /// **'设备'**
  String get deviceOverviewTitle;

  /// No description provided for @deviceOverviewSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'数据来源、链路状态与自检'**
  String get deviceOverviewSubtitle;

  /// No description provided for @deviceCurrentLink.
  ///
  /// In zh, this message translates to:
  /// **'当前链路'**
  String get deviceCurrentLink;

  /// No description provided for @deviceCurrentLinkDesc.
  ///
  /// In zh, this message translates to:
  /// **'只读摘要 · 改参数请进对应子页'**
  String get deviceCurrentLinkDesc;

  /// No description provided for @deviceEntries.
  ///
  /// In zh, this message translates to:
  /// **'设备与参数'**
  String get deviceEntries;

  /// No description provided for @deviceEntriesDesc.
  ///
  /// In zh, this message translates to:
  /// **'每条链路一个子页，各管各的参数'**
  String get deviceEntriesDesc;

  /// No description provided for @tncDeviceTitle.
  ///
  /// In zh, this message translates to:
  /// **'TNC 设备与参数'**
  String get tncDeviceTitle;

  /// No description provided for @tncDeviceDesc.
  ///
  /// In zh, this message translates to:
  /// **'蓝牙/串口绑定、初始化串、KISS 参数与发射自检'**
  String get tncDeviceDesc;

  /// No description provided for @deviceLogTitle.
  ///
  /// In zh, this message translates to:
  /// **'链路日志'**
  String get deviceLogTitle;

  /// No description provided for @deviceLogDesc.
  ///
  /// In zh, this message translates to:
  /// **'显示当前来源的日志（TNC / 音频自动切换）'**
  String get deviceLogDesc;

  /// No description provided for @tncInitTitle.
  ///
  /// In zh, this message translates to:
  /// **'TNC 初始化串'**
  String get tncInitTitle;

  /// No description provided for @tncInitSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'连接后逐行发送（等价 APRSdroid 的 kiss.init）'**
  String get tncInitSubtitle;

  /// No description provided for @tncInitTip.
  ///
  /// In zh, this message translates to:
  /// **'TNC 能收不能发时先试这里：很多模块上电停在命令模式，需要先收到 KISS ON、RESTART。'**
  String get tncInitTip;

  /// No description provided for @tncInitDelay.
  ///
  /// In zh, this message translates to:
  /// **'行间隔 (ms)'**
  String get tncInitDelay;

  /// No description provided for @tncInitDelayTip.
  ///
  /// In zh, this message translates to:
  /// **'每行命令之间的等待时间。模块处理命令需要时间，太短会丢命令'**
  String get tncInitDelayTip;

  /// No description provided for @tncInitSendAction.
  ///
  /// In zh, this message translates to:
  /// **'立即发送初始化串'**
  String get tncInitSendAction;

  /// No description provided for @tncInitSent.
  ///
  /// In zh, this message translates to:
  /// **'已发送 {n} 行初始化串'**
  String tncInitSent(int n);

  /// No description provided for @tncInitEmpty.
  ///
  /// In zh, this message translates to:
  /// **'未填写初始化串'**
  String get tncInitEmpty;

  /// No description provided for @tncPushParams.
  ///
  /// In zh, this message translates to:
  /// **'连接后下发 KISS 参数'**
  String get tncPushParams;

  /// No description provided for @tncPushParamsTip.
  ///
  /// In zh, this message translates to:
  /// **'默认关闭（与 APRSdroid 一致）。打开后连接时会把上面的参数推给 TNC，覆盖它自己的配置；参数不合适可能让它一直退避不发射。'**
  String get tncPushParamsTip;

  /// No description provided for @tncTxTestTitle.
  ///
  /// In zh, this message translates to:
  /// **'发射自检'**
  String get tncTxTestTitle;

  /// No description provided for @tncTxTestSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'向 TNC 写一帧测试包，判断问题在链路还是 TNC'**
  String get tncTxTestSubtitle;

  /// No description provided for @tncTxTestHint.
  ///
  /// In zh, this message translates to:
  /// **'发出的是状态包（不含坐标），不会移动台站位置。显示已写入却不发射，先查 KISS 初始化串与 TxDelay。'**
  String get tncTxTestHint;

  /// No description provided for @tncTxTestAction.
  ///
  /// In zh, this message translates to:
  /// **'写入测试帧'**
  String get tncTxTestAction;

  /// No description provided for @tncTxTestOkPrefix.
  ///
  /// In zh, this message translates to:
  /// **'已写入'**
  String get tncTxTestOkPrefix;

  /// No description provided for @tncTxTestOk.
  ///
  /// In zh, this message translates to:
  /// **'已写入 TNC（累计 {n} 帧）。若电台仍不发射，问题在 TNC 侧：试初始化串或检查 TxDelay。'**
  String tncTxTestOk(String n);

  /// No description provided for @tncTxTestFail.
  ///
  /// In zh, this message translates to:
  /// **'未写入：{err}'**
  String tncTxTestFail(String err);

  /// No description provided for @tncNeedConnected.
  ///
  /// In zh, this message translates to:
  /// **'请先连接 TNC'**
  String get tncNeedConnected;

  /// No description provided for @msgLenCounter.
  ///
  /// In zh, this message translates to:
  /// **'{chars}/67 字符 · 整包 {bytes}/512 字节'**
  String msgLenCounter(int chars, int bytes);

  /// No description provided for @msgOverSpecAsk.
  ///
  /// In zh, this message translates to:
  /// **'这条消息 {chars} 字符，超过 APRS 规范 67 字符上限。多数客户端能读，但部分会截断或拒收。仍要发送吗？'**
  String msgOverSpecAsk(int chars);

  /// No description provided for @msgOverServerLimit.
  ///
  /// In zh, this message translates to:
  /// **'整包 {bytes} 字节，超过 APRS-IS 单行 512 字节上限，服务器可能丢弃。请缩短约 {over} 字节。'**
  String msgOverServerLimit(int bytes, int over);

  /// No description provided for @msgSendAnyway.
  ///
  /// In zh, this message translates to:
  /// **'仍要发送'**
  String get msgSendAnyway;

  /// No description provided for @msgSpecLimitHint.
  ///
  /// In zh, this message translates to:
  /// **'APRS 规范建议单条消息不超过 67 字符：超长文本在部分客户端上会显示不全或解析失败。'**
  String get msgSpecLimitHint;

  /// No description provided for @msgBlockedTooLong.
  ///
  /// In zh, this message translates to:
  /// **'已阻止发送：整包超出 APRS-IS 上限'**
  String get msgBlockedTooLong;

  /// No description provided for @beaconRfBeaconOff.
  ///
  /// In zh, this message translates to:
  /// **'射频信标未开启'**
  String get beaconRfBeaconOff;

  /// No description provided for @beaconRfEnableHint.
  ///
  /// In zh, this message translates to:
  /// **'射频来源需要先打开「射频信标」才会自动发射位置。'**
  String get beaconRfEnableHint;

  /// No description provided for @beaconRfEnableAction.
  ///
  /// In zh, this message translates to:
  /// **'开启射频信标'**
  String get beaconRfEnableAction;

  /// No description provided for @beaconRfEnabled.
  ///
  /// In zh, this message translates to:
  /// **'已开启射频信标，将按间隔自动发射'**
  String get beaconRfEnabled;

  /// No description provided for @beaconRfEnableWarn.
  ///
  /// In zh, this message translates to:
  /// **'发射将使用你的呼号，请在执照范围内操作'**
  String get beaconRfEnableWarn;

  /// No description provided for @diagTitle.
  ///
  /// In zh, this message translates to:
  /// **'链路自检'**
  String get diagTitle;

  /// No description provided for @diagSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'逐层确认协议、权限、设备到底哪一环有问题'**
  String get diagSubtitle;

  /// No description provided for @diagRun.
  ///
  /// In zh, this message translates to:
  /// **'开始自检'**
  String get diagRun;

  /// No description provided for @diagRunning.
  ///
  /// In zh, this message translates to:
  /// **'自检中…'**
  String get diagRunning;

  /// No description provided for @diagPassed.
  ///
  /// In zh, this message translates to:
  /// **'通过 {n} 项'**
  String diagPassed(int n);

  /// No description provided for @diagFailed.
  ///
  /// In zh, this message translates to:
  /// **'失败 {n} 项'**
  String diagFailed(int n);

  /// No description provided for @diagHint.
  ///
  /// In zh, this message translates to:
  /// **'协议回路不接电台也能跑：先确认软件层没问题，再去查设备与接线'**
  String get diagHint;

  /// No description provided for @diagTncSection.
  ///
  /// In zh, this message translates to:
  /// **'TNC（KISS / AX.25）'**
  String get diagTncSection;

  /// No description provided for @diagAudioSection.
  ///
  /// In zh, this message translates to:
  /// **'音频（AFSK 1200）'**
  String get diagAudioSection;

  /// No description provided for @diagKissEscape.
  ///
  /// In zh, this message translates to:
  /// **'KISS 转义'**
  String get diagKissEscape;

  /// No description provided for @diagKissEscapeFail.
  ///
  /// In zh, this message translates to:
  /// **'KISS 转义还原失败（软件层问题，换设备也没用）'**
  String get diagKissEscapeFail;

  /// No description provided for @diagAx25.
  ///
  /// In zh, this message translates to:
  /// **'AX.25 帧编解码'**
  String get diagAx25;

  /// No description provided for @diagAx25Fail.
  ///
  /// In zh, this message translates to:
  /// **'AX.25 编码失败（报文格式不合法）'**
  String get diagAx25Fail;

  /// No description provided for @diagAx25Mismatch.
  ///
  /// In zh, this message translates to:
  /// **'AX.25 回路不一致，解回：{got}'**
  String diagAx25Mismatch(String got);

  /// No description provided for @diagFcs.
  ///
  /// In zh, this message translates to:
  /// **'FCS 校验'**
  String get diagFcs;

  /// No description provided for @diagFcsFail.
  ///
  /// In zh, this message translates to:
  /// **'FCS 校验异常（改动一个字节本应被拒收）'**
  String get diagFcsFail;

  /// No description provided for @diagTncLoopback.
  ///
  /// In zh, this message translates to:
  /// **'TNC 协议回路'**
  String get diagTncLoopback;

  /// No description provided for @diagTncLoopbackOk.
  ///
  /// In zh, this message translates to:
  /// **'KISS/AX.25 编解码往返一致（{len} 字节）'**
  String diagTncLoopbackOk(int len);

  /// No description provided for @diagAfskLoopback.
  ///
  /// In zh, this message translates to:
  /// **'AFSK 调制解调回路'**
  String get diagAfskLoopback;

  /// No description provided for @diagAfskLoopbackOk.
  ///
  /// In zh, this message translates to:
  /// **'调制→解调一致（{samples} 采样 @{rate}Hz）'**
  String diagAfskLoopbackOk(int samples, int rate);

  /// No description provided for @diagAfskLoopbackFail.
  ///
  /// In zh, this message translates to:
  /// **'解出 {n} 帧（应为 1 帧）'**
  String diagAfskLoopbackFail(int n);

  /// No description provided for @diagAfskLevelFail.
  ///
  /// In zh, this message translates to:
  /// **'波形幅度过低（调制结果接近静音）'**
  String get diagAfskLevelFail;

  /// No description provided for @diagPlatform.
  ///
  /// In zh, this message translates to:
  /// **'平台能力'**
  String get diagPlatform;

  /// No description provided for @diagPlatformOk.
  ///
  /// In zh, this message translates to:
  /// **'可用 · 后端 {name}'**
  String diagPlatformOk(String name);

  /// No description provided for @diagTncPlatformNo.
  ///
  /// In zh, this message translates to:
  /// **'当前平台不支持 TNC 链路'**
  String get diagTncPlatformNo;

  /// No description provided for @diagAudioPlatformWarn.
  ///
  /// In zh, this message translates to:
  /// **'不支持实时音频 · 仍可用 WAV 文件模式'**
  String get diagAudioPlatformWarn;

  /// No description provided for @diagNoRealtime.
  ///
  /// In zh, this message translates to:
  /// **'非实时'**
  String get diagNoRealtime;

  /// No description provided for @diagPermission.
  ///
  /// In zh, this message translates to:
  /// **'录音权限'**
  String get diagPermission;

  /// No description provided for @diagPermissionOk.
  ///
  /// In zh, this message translates to:
  /// **'已授权'**
  String get diagPermissionOk;

  /// No description provided for @diagSkipped.
  ///
  /// In zh, this message translates to:
  /// **'已跳过（平台不支持）'**
  String get diagSkipped;

  /// No description provided for @diagCapture.
  ///
  /// In zh, this message translates to:
  /// **'音频采集'**
  String get diagCapture;

  /// No description provided for @diagCaptureOk.
  ///
  /// In zh, this message translates to:
  /// **'收到 {bytes} 字节 @{rate}Hz'**
  String diagCaptureOk(int bytes, int rate);

  /// No description provided for @diagCaptureNoData.
  ///
  /// In zh, this message translates to:
  /// **'没有收到任何音频数据 · 检查输入设备与权限'**
  String get diagCaptureNoData;

  /// No description provided for @diagCaptureFailed.
  ///
  /// In zh, this message translates to:
  /// **'打开采集失败：{err}'**
  String diagCaptureFailed(String err);

  /// No description provided for @diagSpeaker.
  ///
  /// In zh, this message translates to:
  /// **'扬声器输出'**
  String get diagSpeaker;

  /// No description provided for @diagSpeakerOk.
  ///
  /// In zh, this message translates to:
  /// **'测试音已播放'**
  String get diagSpeakerOk;

  /// No description provided for @diagSpeakerFail.
  ///
  /// In zh, this message translates to:
  /// **'播放失败：{err}'**
  String diagSpeakerFail(String err);

  /// No description provided for @diagFileIo.
  ///
  /// In zh, this message translates to:
  /// **'WAV 文件读写'**
  String get diagFileIo;

  /// No description provided for @diagFileIoOk.
  ///
  /// In zh, this message translates to:
  /// **'写入→读出→解调一致 @{rate}Hz'**
  String diagFileIoOk(int rate);

  /// No description provided for @diagFileWriteFail.
  ///
  /// In zh, this message translates to:
  /// **'文件写入失败：{err}'**
  String diagFileWriteFail(String err);

  /// No description provided for @diagFileReadFail.
  ///
  /// In zh, this message translates to:
  /// **'文件读取失败'**
  String get diagFileReadFail;

  /// No description provided for @diagFileDecodeFail.
  ///
  /// In zh, this message translates to:
  /// **'文件里的音频解不出报文（可能不是 AFSK 1200 录音）'**
  String get diagFileDecodeFail;

  /// No description provided for @connAudioSourceHint.
  ///
  /// In zh, this message translates to:
  /// **'音频模式下不使用服务器、过滤器与 KISS 参数'**
  String get connAudioSourceHint;

  /// No description provided for @testTxTitle.
  ///
  /// In zh, this message translates to:
  /// **'测试发射'**
  String get testTxTitle;

  /// No description provided for @testTxDesc.
  ///
  /// In zh, this message translates to:
  /// **'发一条状态报文，验证链路真的通到空中'**
  String get testTxDesc;

  /// No description provided for @testTxAction.
  ///
  /// In zh, this message translates to:
  /// **'发射测试帧'**
  String get testTxAction;

  /// No description provided for @testTxSent.
  ///
  /// In zh, this message translates to:
  /// **'测试帧已交给链路'**
  String get testTxSent;

  /// No description provided for @testTxFail.
  ///
  /// In zh, this message translates to:
  /// **'测试帧发送失败：{err}'**
  String testTxFail(String err);

  /// No description provided for @testTxNeedsConnect.
  ///
  /// In zh, this message translates to:
  /// **'请先连接链路'**
  String get testTxNeedsConnect;

  /// No description provided for @testTxHint.
  ///
  /// In zh, this message translates to:
  /// **'这是真实发射（状态报文，不含坐标），请确认在呼号与执照范围内。'**
  String get testTxHint;

  /// No description provided for @audioStatsTitle.
  ///
  /// In zh, this message translates to:
  /// **'音频统计'**
  String get audioStatsTitle;

  /// No description provided for @audioStatRx.
  ///
  /// In zh, this message translates to:
  /// **'收 {n} 帧'**
  String audioStatRx(int n);

  /// No description provided for @audioStatTx.
  ///
  /// In zh, this message translates to:
  /// **'发 {n} 帧'**
  String audioStatTx(int n);

  /// No description provided for @audioStatDrop.
  ///
  /// In zh, this message translates to:
  /// **'发射期间丢弃 {n} 字节'**
  String audioStatDrop(int n);

  /// No description provided for @audioRestart.
  ///
  /// In zh, this message translates to:
  /// **'重启音频链路'**
  String get audioRestart;

  /// No description provided for @audioTxDisabled.
  ///
  /// In zh, this message translates to:
  /// **'「允许发射」已关闭，仅接收'**
  String get audioTxDisabled;

  /// No description provided for @audioLoopbackHint.
  ///
  /// In zh, this message translates to:
  /// **'自检会真的做一次调制→解调；Android 发射时会暂停麦克风采集（半双工）'**
  String get audioLoopbackHint;

  /// No description provided for @notifAudioConnected.
  ///
  /// In zh, this message translates to:
  /// **'音频链路在线'**
  String get notifAudioConnected;

  /// No description provided for @notifAudioDisconnected.
  ///
  /// In zh, this message translates to:
  /// **'音频链路已断开'**
  String get notifAudioDisconnected;

  /// No description provided for @connConnectingAudio.
  ///
  /// In zh, this message translates to:
  /// **'正在打开音频（{name}）…'**
  String connConnectingAudio(String name);

  /// No description provided for @connAudioConnected.
  ///
  /// In zh, this message translates to:
  /// **'音频链路在线 · {rate}'**
  String connAudioConnected(String rate);

  /// No description provided for @connRetryAudio.
  ///
  /// In zh, this message translates to:
  /// **'音频链路打开失败 · {seconds}s 后重试…'**
  String connRetryAudio(int seconds);

  /// No description provided for @connRetryAudioDetail.
  ///
  /// In zh, this message translates to:
  /// **'音频打开失败（{detail}）· {seconds}s 后重试…'**
  String connRetryAudioDetail(String detail, int seconds);

  /// No description provided for @connAudioLinkLost.
  ///
  /// In zh, this message translates to:
  /// **'音频链路中断 · {seconds}秒后自动重连…'**
  String connAudioLinkLost(int seconds);

  /// No description provided for @connAudioPositionSent.
  ///
  /// In zh, this message translates to:
  /// **'音频已发射 · 位置已发送 ({call})'**
  String connAudioPositionSent(String call);

  /// No description provided for @dataSourceAudio.
  ///
  /// In zh, this message translates to:
  /// **'音频（声卡）'**
  String get dataSourceAudio;

  /// No description provided for @dataSourceAudioDesc.
  ///
  /// In zh, this message translates to:
  /// **'用麦克风/扬声器或声卡线接电台，收发 AFSK 1200'**
  String get dataSourceAudioDesc;

  /// No description provided for @audioSettings.
  ///
  /// In zh, this message translates to:
  /// **'音频（声卡 TNC）'**
  String get audioSettings;

  /// No description provided for @audioSettingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'用声卡收发 AFSK 1200 报文'**
  String get audioSettingsSubtitle;

  /// No description provided for @audioBackend.
  ///
  /// In zh, this message translates to:
  /// **'音频后端'**
  String get audioBackend;

  /// No description provided for @audioBackendMode.
  ///
  /// In zh, this message translates to:
  /// **'音频引擎'**
  String get audioBackendMode;

  /// No description provided for @audioBackendAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动（优先 WASAPI）'**
  String get audioBackendAuto;

  /// No description provided for @audioBackendWasapi.
  ///
  /// In zh, this message translates to:
  /// **'WASAPI'**
  String get audioBackendWasapi;

  /// No description provided for @audioBackendWinmm.
  ///
  /// In zh, this message translates to:
  /// **'winmm（兼容模式）'**
  String get audioBackendWinmm;

  /// No description provided for @audioBackendTip.
  ///
  /// In zh, this message translates to:
  /// **'WASAPI 支持格式自动转换与系统回环；winmm 仅作兼容回退。'**
  String get audioBackendTip;

  /// No description provided for @audioLoopback.
  ///
  /// In zh, this message translates to:
  /// **'采集系统播放（回环）'**
  String get audioLoopback;

  /// No description provided for @audioLoopbackTip.
  ///
  /// In zh, this message translates to:
  /// **'抓取电脑正在播放的声音，不需要虚拟声卡；采集 USB 电台/声卡输入时请关闭。'**
  String get audioLoopbackTip;

  /// No description provided for @audioLoopbackDeviceHint.
  ///
  /// In zh, this message translates to:
  /// **'当前列出的是播放设备（系统回环）'**
  String get audioLoopbackDeviceHint;

  /// No description provided for @audioBackendChanged.
  ///
  /// In zh, this message translates to:
  /// **'音频引擎已切换，重连后生效'**
  String get audioBackendChanged;

  /// No description provided for @audioWasapiFallback.
  ///
  /// In zh, this message translates to:
  /// **'WASAPI 不可用，已回退 winmm'**
  String get audioWasapiFallback;

  /// No description provided for @audioUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'当前平台不支持实时音频（可用 WAV 文件模式）'**
  String get audioUnsupported;

  /// No description provided for @audioNeedPermission.
  ///
  /// In zh, this message translates to:
  /// **'需要录音权限（RECORD_AUDIO），请授权后重试'**
  String get audioNeedPermission;

  /// No description provided for @audioCaptureTitle.
  ///
  /// In zh, this message translates to:
  /// **'音频采集'**
  String get audioCaptureTitle;

  /// No description provided for @audioCaptureDesc.
  ///
  /// In zh, this message translates to:
  /// **'从麦克风/线路输入解调 AFSK 1200'**
  String get audioCaptureDesc;

  /// No description provided for @audioCaptureStart.
  ///
  /// In zh, this message translates to:
  /// **'打开采集'**
  String get audioCaptureStart;

  /// No description provided for @audioCaptureStop.
  ///
  /// In zh, this message translates to:
  /// **'停止采集'**
  String get audioCaptureStop;

  /// No description provided for @audioSampleRate.
  ///
  /// In zh, this message translates to:
  /// **'采样率'**
  String get audioSampleRate;

  /// No description provided for @audioSampleRateTip.
  ///
  /// In zh, this message translates to:
  /// **'22050Hz 是声卡 TNC 常用值；设备不支持就改 44100 / 48000，改完重启采集。'**
  String get audioSampleRateTip;

  /// No description provided for @audioLevel.
  ///
  /// In zh, this message translates to:
  /// **'输入电平'**
  String get audioLevel;

  /// No description provided for @audioLevelTip.
  ///
  /// In zh, this message translates to:
  /// **'有信号时电平条会抬起；收到 AFSK 时「解调锁定」会点亮'**
  String get audioLevelTip;

  /// No description provided for @audioSynced.
  ///
  /// In zh, this message translates to:
  /// **'解调锁定'**
  String get audioSynced;

  /// No description provided for @audioUnlocked.
  ///
  /// In zh, this message translates to:
  /// **'未锁定'**
  String get audioUnlocked;

  /// No description provided for @audioBadFrames.
  ///
  /// In zh, this message translates to:
  /// **'解码中止 {n} 次（噪声/失步）'**
  String audioBadFrames(int n);

  /// No description provided for @audioBaud.
  ///
  /// In zh, this message translates to:
  /// **'比特率'**
  String get audioBaud;

  /// No description provided for @audioTones.
  ///
  /// In zh, this message translates to:
  /// **'音调（标/空）'**
  String get audioTones;

  /// No description provided for @audioTxTitle.
  ///
  /// In zh, this message translates to:
  /// **'音频发射'**
  String get audioTxTitle;

  /// No description provided for @audioTxDesc.
  ///
  /// In zh, this message translates to:
  /// **'发射前先听信道，避免与其它台站碰撞'**
  String get audioTxDesc;

  /// No description provided for @audioTxEnabled.
  ///
  /// In zh, this message translates to:
  /// **'允许发射'**
  String get audioTxEnabled;

  /// No description provided for @audioTxEnabledTip.
  ///
  /// In zh, this message translates to:
  /// **'关闭后只接收不发射（只想听信标时最省心）'**
  String get audioTxEnabledTip;

  /// No description provided for @audioTxDelayTip.
  ///
  /// In zh, this message translates to:
  /// **'发射前导时长：给对端解调器锁定时间、给电台 PTT 建立时间'**
  String get audioTxDelayTip;

  /// No description provided for @audioToneMark.
  ///
  /// In zh, this message translates to:
  /// **'标号频率 (Hz)'**
  String get audioToneMark;

  /// No description provided for @audioToneSpace.
  ///
  /// In zh, this message translates to:
  /// **'空号频率 (Hz)'**
  String get audioToneSpace;

  /// No description provided for @audioMarkTip.
  ///
  /// In zh, this message translates to:
  /// **'Bell 202：标号 1200Hz、空号 2200Hz，只有几 Hz 容差，别随意改。'**
  String get audioMarkTip;

  /// No description provided for @audioSpaceTip.
  ///
  /// In zh, this message translates to:
  /// **'空号音调。与标号音调一起决定 FSK 频偏（标准为 1000Hz）'**
  String get audioSpaceTip;

  /// No description provided for @audioBaudTip.
  ///
  /// In zh, this message translates to:
  /// **'VHF APRS 固定 1200 bd（Bell 202），HF 才用 300。'**
  String get audioBaudTip;

  /// No description provided for @audioTxDelayLabel.
  ///
  /// In zh, this message translates to:
  /// **'发射前导 (ms)'**
  String get audioTxDelayLabel;

  /// No description provided for @audioTnc2Tip.
  ///
  /// In zh, this message translates to:
  /// **'格式 SRC>DEST,PATH:info，例如 BG7LZQ-9>APALOC:>TEST'**
  String get audioTnc2Tip;

  /// No description provided for @audioCsmaWait.
  ///
  /// In zh, this message translates to:
  /// **'发射前等待信道空闲 (ms)'**
  String get audioCsmaWait;

  /// No description provided for @audioCsmaWaitTip.
  ///
  /// In zh, this message translates to:
  /// **'检测到信道占用时最多等待多久；0 = 不等待直接发射'**
  String get audioCsmaWaitTip;

  /// No description provided for @audioStopTx.
  ///
  /// In zh, this message translates to:
  /// **'停止发射'**
  String get audioStopTx;

  /// No description provided for @audioWavTitle.
  ///
  /// In zh, this message translates to:
  /// **'WAV 文件模式'**
  String get audioWavTitle;

  /// No description provided for @audioWavDesc.
  ///
  /// In zh, this message translates to:
  /// **'离线解码一段录音，或把报文导出成音频文件'**
  String get audioWavDesc;

  /// No description provided for @audioWavPath.
  ///
  /// In zh, this message translates to:
  /// **'文件路径'**
  String get audioWavPath;

  /// No description provided for @audioWavDecodeAction.
  ///
  /// In zh, this message translates to:
  /// **'解码此 WAV'**
  String get audioWavDecodeAction;

  /// No description provided for @audioWavExportAction.
  ///
  /// In zh, this message translates to:
  /// **'导出此报文'**
  String get audioWavExportAction;

  /// No description provided for @audioWavTnC2.
  ///
  /// In zh, this message translates to:
  /// **'待导出报文 (TNC2)'**
  String get audioWavTnC2;

  /// No description provided for @audioWavNone.
  ///
  /// In zh, this message translates to:
  /// **'未解出报文（可能不是 AFSK 1200 录音）'**
  String get audioWavNone;

  /// No description provided for @audioWavFound.
  ///
  /// In zh, this message translates to:
  /// **'解出 {n} 条报文'**
  String audioWavFound(int n);

  /// No description provided for @audioWavWritten.
  ///
  /// In zh, this message translates to:
  /// **'已写入 {path}'**
  String audioWavWritten(String path);

  /// No description provided for @audioWavFailed.
  ///
  /// In zh, this message translates to:
  /// **'文件读写失败：{err}'**
  String audioWavFailed(String err);

  /// No description provided for @connTncConnected.
  ///
  /// In zh, this message translates to:
  /// **'TNC 已连接 · {arg}'**
  String connTncConnected(String arg);

  /// No description provided for @connTncPositionSent.
  ///
  /// In zh, this message translates to:
  /// **'TNC 已连接 · 位置已发送 ({arg})'**
  String connTncPositionSent(String arg);

  /// No description provided for @connRetryTnc.
  ///
  /// In zh, this message translates to:
  /// **'TNC 连接失败 · {n}s 后重试…'**
  String connRetryTnc(int n);

  /// No description provided for @connRetryTncDetail.
  ///
  /// In zh, this message translates to:
  /// **'TNC 连接失败（{e}）· {n}s 后重试…'**
  String connRetryTncDetail(String e, int n);

  /// No description provided for @connTncLinkLost.
  ///
  /// In zh, this message translates to:
  /// **'TNC 链路断开 · {n}秒后自动重连…'**
  String connTncLinkLost(int n);

  /// No description provided for @tncErrNoDevice.
  ///
  /// In zh, this message translates to:
  /// **'未绑定 TNC 设备'**
  String get tncErrNoDevice;

  /// No description provided for @tncErrUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'当前平台不支持'**
  String get tncErrUnsupported;

  /// No description provided for @tncErrNotConnected.
  ///
  /// In zh, this message translates to:
  /// **'链路未连接'**
  String get tncErrNotConnected;

  /// No description provided for @tncErrOpenRead.
  ///
  /// In zh, this message translates to:
  /// **'无法打开设备（读）'**
  String get tncErrOpenRead;

  /// No description provided for @tncErrOpenWrite.
  ///
  /// In zh, this message translates to:
  /// **'无法打开设备（写）， Windows 的 COM 口是独占设备，检查是否被其他软件占用'**
  String get tncErrOpenWrite;

  /// No description provided for @tncErrBadFormat.
  ///
  /// In zh, this message translates to:
  /// **'报文格式不合法'**
  String get tncErrBadFormat;

  /// No description provided for @tncErrFrameTooLong.
  ///
  /// In zh, this message translates to:
  /// **'帧长超出上限'**
  String get tncErrFrameTooLong;

  /// No description provided for @tncErrTimeout.
  ///
  /// In zh, this message translates to:
  /// **'连接超时'**
  String get tncErrTimeout;

  /// No description provided for @translateMyLang.
  ///
  /// In zh, this message translates to:
  /// **'我的语言'**
  String get translateMyLang;

  /// No description provided for @translateMyLangHint.
  ///
  /// In zh, this message translates to:
  /// **'对方发来的消息翻成它'**
  String get translateMyLangHint;

  /// No description provided for @translatePeerLang.
  ///
  /// In zh, this message translates to:
  /// **'对方的语言'**
  String get translatePeerLang;

  /// No description provided for @translatePeerUnknownHint.
  ///
  /// In zh, this message translates to:
  /// **'收到对方消息后由翻译接口自动识别'**
  String get translatePeerUnknownHint;

  /// No description provided for @translateLearned.
  ///
  /// In zh, this message translates to:
  /// **'已自动识别'**
  String get translateLearned;

  /// No description provided for @translatePeerUnknown.
  ///
  /// In zh, this message translates to:
  /// **'还不知道对方使用什么语言 · 先在翻译设置里指定，或收几条对方消息后会自动识别'**
  String get translatePeerUnknown;

  /// No description provided for @translateSideIncoming.
  ///
  /// In zh, this message translates to:
  /// **'对方发来'**
  String get translateSideIncoming;

  /// No description provided for @translateSideOutgoing.
  ///
  /// In zh, this message translates to:
  /// **'我发出'**
  String get translateSideOutgoing;

  /// No description provided for @translateToMeTag.
  ///
  /// In zh, this message translates to:
  /// **'译给我看'**
  String get translateToMeTag;

  /// No description provided for @translateToPeerTag.
  ///
  /// In zh, this message translates to:
  /// **'对方将读到'**
  String get translateToPeerTag;

  /// No description provided for @translateContrast.
  ///
  /// In zh, this message translates to:
  /// **'对照显示原文与译文'**
  String get translateContrast;

  /// No description provided for @translateContrastTip.
  ///
  /// In zh, this message translates to:
  /// **'关闭后只显示译文（原文仍可通过长按查看）'**
  String get translateContrastTip;

  /// No description provided for @translateProviderFree.
  ///
  /// In zh, this message translates to:
  /// **'免费接口（无需密钥）'**
  String get translateProviderFree;

  /// No description provided for @translateProviderFreeDesc.
  ///
  /// In zh, this message translates to:
  /// **'开箱即用 · 使用公开端点，可能被限流或不稳定'**
  String get translateProviderFreeDesc;

  /// No description provided for @translateFreeFailed.
  ///
  /// In zh, this message translates to:
  /// **'免费接口暂时不可用（{e}）· 可在设置里改用 Google / 百度 / 自定义接口'**
  String translateFreeFailed(String e);

  /// No description provided for @translateProviderAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动（推荐）'**
  String get translateProviderAuto;

  /// No description provided for @translateProviderAutoDesc.
  ///
  /// In zh, this message translates to:
  /// **'依次尝试多个免密钥接口，取第一个真正翻译成功的结果'**
  String get translateProviderAutoDesc;

  /// No description provided for @translateProviderGooglePublic.
  ///
  /// In zh, this message translates to:
  /// **'Google 公开端点（免密钥）'**
  String get translateProviderGooglePublic;

  /// No description provided for @translateProviderGooglePublicDesc.
  ///
  /// In zh, this message translates to:
  /// **'质量较好，但可能被限流（实测会返回 429）'**
  String get translateProviderGooglePublicDesc;

  /// No description provided for @translateProviderMyMemory.
  ///
  /// In zh, this message translates to:
  /// **'MyMemory（免密钥）'**
  String get translateProviderMyMemory;

  /// No description provided for @translateProviderMyMemoryDesc.
  ///
  /// In zh, this message translates to:
  /// **'官方免费接口，但本质是翻译记忆库：无匹配语料时会返回原文'**
  String get translateProviderMyMemoryDesc;

  /// No description provided for @translateProviderLibre.
  ///
  /// In zh, this message translates to:
  /// **'LibreTranslate（可自建）'**
  String get translateProviderLibre;

  /// No description provided for @translateProviderLibreDesc.
  ///
  /// In zh, this message translates to:
  /// **'开源、可自建最可靠；公共实例现已要求密钥且常不支持中文'**
  String get translateProviderLibreDesc;

  /// No description provided for @translateLibreUrl.
  ///
  /// In zh, this message translates to:
  /// **'实例地址'**
  String get translateLibreUrl;

  /// No description provided for @translateLibreKey.
  ///
  /// In zh, this message translates to:
  /// **'实例 API Key（公共实例需要，自建可留空）'**
  String get translateLibreKey;

  /// No description provided for @translateUsedProvider.
  ///
  /// In zh, this message translates to:
  /// **'本次实际使用'**
  String get translateUsedProvider;

  /// No description provided for @translateUntranslated.
  ///
  /// In zh, this message translates to:
  /// **'接口没有真正翻译（返回了原文）· 已自动尝试下一个接口'**
  String get translateUntranslated;

  /// No description provided for @translateAutoAllFailed.
  ///
  /// In zh, this message translates to:
  /// **'所有免密钥接口都不可用（{e}）· 建议在设置里改用 Google / 百度密钥或自建实例'**
  String translateAutoAllFailed(String e);

  /// No description provided for @translateLangUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'该接口不支持翻译成这一语言 · 可改用「自动」或其它接口'**
  String get translateLangUnsupported;

  /// No description provided for @translateLangScopeNote.
  ///
  /// In zh, this message translates to:
  /// **'各接口支持的语种范围不同（例如百度标准版支持印尼语 id，但并非所有方向都支持）· 遇到不支持时会提示改用自动或其它接口'**
  String get translateLangScopeNote;

  /// No description provided for @langNameZh.
  ///
  /// In zh, this message translates to:
  /// **'简体中文'**
  String get langNameZh;

  /// No description provided for @langNameZhTw.
  ///
  /// In zh, this message translates to:
  /// **'繁体中文'**
  String get langNameZhTw;

  /// No description provided for @langNameEn.
  ///
  /// In zh, this message translates to:
  /// **'英语'**
  String get langNameEn;

  /// No description provided for @langNameJa.
  ///
  /// In zh, this message translates to:
  /// **'日语'**
  String get langNameJa;

  /// No description provided for @langNameKo.
  ///
  /// In zh, this message translates to:
  /// **'韩语'**
  String get langNameKo;

  /// No description provided for @langNameEs.
  ///
  /// In zh, this message translates to:
  /// **'西班牙语'**
  String get langNameEs;

  /// No description provided for @langNameFr.
  ///
  /// In zh, this message translates to:
  /// **'法语'**
  String get langNameFr;

  /// No description provided for @langNameDe.
  ///
  /// In zh, this message translates to:
  /// **'德语'**
  String get langNameDe;

  /// No description provided for @langNameRu.
  ///
  /// In zh, this message translates to:
  /// **'俄语'**
  String get langNameRu;

  /// No description provided for @langNamePt.
  ///
  /// In zh, this message translates to:
  /// **'葡萄牙语'**
  String get langNamePt;

  /// No description provided for @langNameIt.
  ///
  /// In zh, this message translates to:
  /// **'意大利语'**
  String get langNameIt;

  /// No description provided for @langNameId.
  ///
  /// In zh, this message translates to:
  /// **'印尼语'**
  String get langNameId;

  /// No description provided for @langNameTh.
  ///
  /// In zh, this message translates to:
  /// **'泰语'**
  String get langNameTh;

  /// No description provided for @langNameVi.
  ///
  /// In zh, this message translates to:
  /// **'越南语'**
  String get langNameVi;

  /// No description provided for @langNameAr.
  ///
  /// In zh, this message translates to:
  /// **'阿拉伯语'**
  String get langNameAr;

  /// No description provided for @translateOutgoing.
  ///
  /// In zh, this message translates to:
  /// **'发送前翻译成对方的语言'**
  String get translateOutgoing;

  /// No description provided for @translateOutgoingTip.
  ///
  /// In zh, this message translates to:
  /// **'开启后按发送会先把内容译成对方的语言再发出；请确认对方能读懂该语言'**
  String get translateOutgoingTip;

  /// No description provided for @translateInput.
  ///
  /// In zh, this message translates to:
  /// **'翻译输入内容'**
  String get translateInput;

  /// No description provided for @translateOutPreview.
  ///
  /// In zh, this message translates to:
  /// **'将发送：{text}'**
  String translateOutPreview(String text);

  /// No description provided for @translateOutPreviewHint.
  ///
  /// In zh, this message translates to:
  /// **'已译为 {lang} · 点发送即按此发出'**
  String translateOutPreviewHint(String lang);

  /// No description provided for @translateOutCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消翻译'**
  String get translateOutCancel;

  /// No description provided for @translateOutNeedPeer.
  ///
  /// In zh, this message translates to:
  /// **'还不知道对方使用什么语言 · 先在会话翻译设置里指定'**
  String get translateOutNeedPeer;

  /// No description provided for @translateSentAs.
  ///
  /// In zh, this message translates to:
  /// **'已按对方语言发出：{text}'**
  String translateSentAs(String text);

  /// No description provided for @translateTooLongAfter.
  ///
  /// In zh, this message translates to:
  /// **'译文超出长度上限（{n} 字符），未发送'**
  String translateTooLongAfter(int n);

  /// No description provided for @dateToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In zh, this message translates to:
  /// **'昨天'**
  String get dateYesterday;

  /// No description provided for @dateDividerFull.
  ///
  /// In zh, this message translates to:
  /// **'{y}年{m}月{d}日 {w}'**
  String dateDividerFull(int y, int m, int d, String w);

  /// No description provided for @dateWeekday.
  ///
  /// In zh, this message translates to:
  /// **'{d, select, 1 {周一} 2 {周二} 3 {周三} 4 {周四} 5 {周五} 6 {周六} 7 {周日} other {—}}'**
  String dateWeekday(String d);

  /// No description provided for @translate.
  ///
  /// In zh, this message translates to:
  /// **'翻译'**
  String get translate;

  /// No description provided for @translateText.
  ///
  /// In zh, this message translates to:
  /// **'翻译文本'**
  String get translateText;

  /// No description provided for @translateSettings.
  ///
  /// In zh, this message translates to:
  /// **'翻译设置'**
  String get translateSettings;

  /// No description provided for @translateSettingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'翻译接口、语言与自动翻译'**
  String get translateSettingsSubtitle;

  /// No description provided for @translateProvider.
  ///
  /// In zh, this message translates to:
  /// **'翻译接口'**
  String get translateProvider;

  /// No description provided for @translateProviderGoogle.
  ///
  /// In zh, this message translates to:
  /// **'Google 翻译'**
  String get translateProviderGoogle;

  /// No description provided for @translateProviderBaidu.
  ///
  /// In zh, this message translates to:
  /// **'百度翻译'**
  String get translateProviderBaidu;

  /// No description provided for @translateProviderCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get translateProviderCustom;

  /// No description provided for @translateGoogleKey.
  ///
  /// In zh, this message translates to:
  /// **'Google API Key'**
  String get translateGoogleKey;

  /// No description provided for @translateGoogleKeyTip.
  ///
  /// In zh, this message translates to:
  /// **'Google Cloud Translation v2 的 API Key，需要自行到 Google Cloud 控制台申请'**
  String get translateGoogleKeyTip;

  /// No description provided for @translateBaiduAppId.
  ///
  /// In zh, this message translates to:
  /// **'百度 App ID'**
  String get translateBaiduAppId;

  /// No description provided for @translateBaiduKey.
  ///
  /// In zh, this message translates to:
  /// **'百度密钥'**
  String get translateBaiduKey;

  /// No description provided for @translateBaiduTip.
  ///
  /// In zh, this message translates to:
  /// **'在百度翻译开放平台申请「通用文本翻译」，密钥只保存在本机'**
  String get translateBaiduTip;

  /// No description provided for @translateCustomUrl.
  ///
  /// In zh, this message translates to:
  /// **'接口地址'**
  String get translateCustomUrl;

  /// No description provided for @translateCustomMethod.
  ///
  /// In zh, this message translates to:
  /// **'请求方式'**
  String get translateCustomMethod;

  /// No description provided for @translateCustomHeaders.
  ///
  /// In zh, this message translates to:
  /// **'请求头 (JSON)'**
  String get translateCustomHeaders;

  /// No description provided for @translateCustomBody.
  ///
  /// In zh, this message translates to:
  /// **'请求体模板'**
  String get translateCustomBody;

  /// No description provided for @translateCustomBodyTip.
  ///
  /// In zh, this message translates to:
  /// **'可用占位符：{text} 原文、{from} 源语言、{to} 目标语言。选择 GET 时忽略此项'**
  String translateCustomBodyTip(String text, String from, String to);

  /// No description provided for @translateCustomResultPath.
  ///
  /// In zh, this message translates to:
  /// **'结果字段路径'**
  String get translateCustomResultPath;

  /// No description provided for @translateCustomResultPathTip.
  ///
  /// In zh, this message translates to:
  /// **'用点号表示层级，数组用序号，如 data.translations.0.translatedText'**
  String get translateCustomResultPathTip;

  /// No description provided for @translateTest.
  ///
  /// In zh, this message translates to:
  /// **'测试翻译'**
  String get translateTest;

  /// No description provided for @translateTestOk.
  ///
  /// In zh, this message translates to:
  /// **'接口可用：{text}'**
  String translateTestOk(String text);

  /// No description provided for @translateNeedConfig.
  ///
  /// In zh, this message translates to:
  /// **'请先填写翻译接口配置'**
  String get translateNeedConfig;

  /// No description provided for @translateFailed.
  ///
  /// In zh, this message translates to:
  /// **'翻译失败：{e}'**
  String translateFailed(String e);

  /// No description provided for @translateTargetLang.
  ///
  /// In zh, this message translates to:
  /// **'翻译为'**
  String get translateTargetLang;

  /// No description provided for @translateSourceLang.
  ///
  /// In zh, this message translates to:
  /// **'原文语言'**
  String get translateSourceLang;

  /// No description provided for @translateAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动翻译收到的消息'**
  String get translateAuto;

  /// No description provided for @translateAutoTip.
  ///
  /// In zh, this message translates to:
  /// **'仅对本会话生效；只翻译对方发来的消息'**
  String get translateAutoTip;

  /// No description provided for @translateShowOriginal.
  ///
  /// In zh, this message translates to:
  /// **'显示原文'**
  String get translateShowOriginal;

  /// No description provided for @translateShowTranslation.
  ///
  /// In zh, this message translates to:
  /// **'显示译文'**
  String get translateShowTranslation;

  /// No description provided for @translateRetry.
  ///
  /// In zh, this message translates to:
  /// **'重新翻译'**
  String get translateRetry;

  /// No description provided for @translateTranslating.
  ///
  /// In zh, this message translates to:
  /// **'正在翻译…'**
  String get translateTranslating;

  /// No description provided for @translateCopyOriginal.
  ///
  /// In zh, this message translates to:
  /// **'复制原文'**
  String get translateCopyOriginal;

  /// No description provided for @translateCopyResult.
  ///
  /// In zh, this message translates to:
  /// **'复制译文'**
  String get translateCopyResult;

  /// No description provided for @translateLangAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动检测'**
  String get translateLangAuto;

  /// No description provided for @translateSameLang.
  ///
  /// In zh, this message translates to:
  /// **'译文与原文相同 · 可能无需翻译，或该接口未能翻译'**
  String get translateSameLang;

  /// No description provided for @translateNotNeeded.
  ///
  /// In zh, this message translates to:
  /// **'该内容无需翻译（数字 / 符号 / 呼号）'**
  String get translateNotNeeded;

  /// No description provided for @translateBubbleCount.
  ///
  /// In zh, this message translates to:
  /// **'已翻译 {n} 条'**
  String translateBubbleCount(int n);

  /// No description provided for @translatePrivacyNote.
  ///
  /// In zh, this message translates to:
  /// **'翻译会把消息文本发送到你选择的第三方接口，请自行评估隐私'**
  String get translatePrivacyNote;

  /// No description provided for @notifTncConnected.
  ///
  /// In zh, this message translates to:
  /// **'TNC 已连接'**
  String get notifTncConnected;

  /// No description provided for @notifTncDisconnected.
  ///
  /// In zh, this message translates to:
  /// **'TNC 未连接'**
  String get notifTncDisconnected;

  /// No description provided for @dataSourceTitle.
  ///
  /// In zh, this message translates to:
  /// **'数据来源'**
  String get dataSourceTitle;

  /// No description provided for @dataSourceSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'报文从哪里来'**
  String get dataSourceSubtitle;

  /// No description provided for @dataSourceAprsIs.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS'**
  String get dataSourceAprsIs;

  /// No description provided for @dataSourceAprsIsDesc.
  ///
  /// In zh, this message translates to:
  /// **'通过互联网接入全球 APRS 网络'**
  String get dataSourceAprsIsDesc;

  /// No description provided for @dataSourceTnc.
  ///
  /// In zh, this message translates to:
  /// **'TNC'**
  String get dataSourceTnc;

  /// No description provided for @dataSourceTncDesc.
  ///
  /// In zh, this message translates to:
  /// **'通过蓝牙或串口的 TNC 与电台直接收发'**
  String get dataSourceTncDesc;

  /// No description provided for @dataSourceSwitchHint.
  ///
  /// In zh, this message translates to:
  /// **'切换数据来源会断开当前连接'**
  String get dataSourceSwitchHint;

  /// No description provided for @honorResetRow.
  ///
  /// In zh, this message translates to:
  /// **'清除已阅读荣誉'**
  String get honorResetRow;

  /// No description provided for @honorResetTitle.
  ///
  /// In zh, this message translates to:
  /// **'清除已阅读荣誉？'**
  String get honorResetTitle;

  /// No description provided for @honorResetConfirm.
  ///
  /// In zh, this message translates to:
  /// **'清空「已阅读」记录，下次进入会把当前已拥有的荣誉重新展示一遍。'**
  String get honorResetConfirm;

  /// No description provided for @honorResetButton.
  ///
  /// In zh, this message translates to:
  /// **'清除'**
  String get honorResetButton;

  /// No description provided for @honorResetDone.
  ///
  /// In zh, this message translates to:
  /// **'已阅读荣誉已清除'**
  String get honorResetDone;

  /// No description provided for @heatLevel.
  ///
  /// In zh, this message translates to:
  /// **'热力图档位'**
  String get heatLevel;

  /// No description provided for @heatLevelLow.
  ///
  /// In zh, this message translates to:
  /// **'弱'**
  String get heatLevelLow;

  /// No description provided for @heatLevelMid.
  ///
  /// In zh, this message translates to:
  /// **'中'**
  String get heatLevelMid;

  /// No description provided for @heatLevelHigh.
  ///
  /// In zh, this message translates to:
  /// **'强'**
  String get heatLevelHigh;

  /// No description provided for @mapLabelsAlways.
  ///
  /// In zh, this message translates to:
  /// **'始终显示地图标签'**
  String get mapLabelsAlways;

  /// No description provided for @mapRecent.
  ///
  /// In zh, this message translates to:
  /// **'只显示最近'**
  String get mapRecent;

  /// No description provided for @mapLabelsAlwaysDesc.
  ///
  /// In zh, this message translates to:
  /// **'无论台站多少、缩放多小，都在地图上显示每个台站的呼号标签。'**
  String get mapLabelsAlwaysDesc;

  /// No description provided for @startFromFavorites.
  ///
  /// In zh, this message translates to:
  /// **'从收藏台站开始'**
  String get startFromFavorites;

  /// No description provided for @boxConnectAction.
  ///
  /// In zh, this message translates to:
  /// **'连接盒子'**
  String get boxConnectAction;

  /// No description provided for @boxLinkUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'当前平台暂不支持盒子链路（需要蓝牙或 USB 串口）'**
  String get boxLinkUnsupported;

  /// No description provided for @boxNoDevicePaired.
  ///
  /// In zh, this message translates to:
  /// **'未找到设备 · 先到系统蓝牙设置里配对盒子，或插上 USB 串口线（OTG）'**
  String get boxNoDevicePaired;

  /// No description provided for @dataNoticeTitle.
  ///
  /// In zh, this message translates to:
  /// **'数据与网络使用告知'**
  String get dataNoticeTitle;

  /// No description provided for @dataNoticeBody.
  ///
  /// In zh, this message translates to:
  /// **'连接第三方 APRS 服务器是您自己的选择。本软件不提供、不运营、也不推荐任何服务器地址。 连接后，您的呼号、位置、消息等内容会经该服务器与 APRS-IS 网络传输，可能被他人接收、存储或公开存档；APRS 是明文的，请勿发送国家秘密、商业秘密、个人隐私或敏感位置信息。 请自行确认所连接的服务器以及您的使用行为合法合规，并自行承担因数据出境、个人信息处理、无线电管理等产生的责任。我们不运营任何服务器，与任何第三方服务器之间也不存在隶属、代理或合作关系。 点击「同意并连接」表示您已阅读、理解并接受上述内容（详见《用户协议》第 2.4、2.5、4.8 条）。'**
  String get dataNoticeBody;

  /// No description provided for @dataNoticeAccept.
  ///
  /// In zh, this message translates to:
  /// **'同意并连接'**
  String get dataNoticeAccept;

  /// No description provided for @dataNoticeDecline.
  ///
  /// In zh, this message translates to:
  /// **'暂不连接'**
  String get dataNoticeDecline;

  /// No description provided for @blTitle.
  ///
  /// In zh, this message translates to:
  /// **'本设备已被限制使用'**
  String get blTitle;

  /// No description provided for @agentAuthTitle.
  ///
  /// In zh, this message translates to:
  /// **'智能体需要授权'**
  String get agentAuthTitle;

  /// No description provided for @agentAuthBody.
  ///
  /// In zh, this message translates to:
  /// **'智能体不对普通用户开放。请下载并填写承诺书，发送到下方邮箱；审核通过后，你的呼号会被加入授权名单，软件会从官网自动拉取。'**
  String get agentAuthBody;

  /// No description provided for @agentAuthCallLabel.
  ///
  /// In zh, this message translates to:
  /// **'本机呼号'**
  String get agentAuthCallLabel;

  /// No description provided for @agentAuthStep1Title.
  ///
  /// In zh, this message translates to:
  /// **'下载承诺书'**
  String get agentAuthStep1Title;

  /// No description provided for @agentAuthStep1Desc.
  ///
  /// In zh, this message translates to:
  /// **'点下方「下载承诺书」，用浏览器打开官方承诺书全文。'**
  String get agentAuthStep1Desc;

  /// No description provided for @agentAuthStep2Title.
  ///
  /// In zh, this message translates to:
  /// **'填写并发送'**
  String get agentAuthStep2Title;

  /// No description provided for @agentAuthStep2Desc.
  ///
  /// In zh, this message translates to:
  /// **'如实填写承诺书后，把邮件发送到：'**
  String get agentAuthStep2Desc;

  /// No description provided for @agentAuthStep3Title.
  ///
  /// In zh, this message translates to:
  /// **'等待审核并重新检查'**
  String get agentAuthStep3Title;

  /// No description provided for @agentAuthStep3Desc.
  ///
  /// In zh, this message translates to:
  /// **'审核通过后点「重新检查」即可启用；名单与封禁名单同一套架构，从官网拉取。'**
  String get agentAuthStep3Desc;

  /// No description provided for @agentAuthDownload.
  ///
  /// In zh, this message translates to:
  /// **'下载承诺书'**
  String get agentAuthDownload;

  /// No description provided for @agentAuthEmail.
  ///
  /// In zh, this message translates to:
  /// **'用邮件发送'**
  String get agentAuthEmail;

  /// No description provided for @agentAuthMailTo.
  ///
  /// In zh, this message translates to:
  /// **'申请邮箱：'**
  String get agentAuthMailTo;

  /// No description provided for @agentAuthMailSubject.
  ///
  /// In zh, this message translates to:
  /// **'智能体授权申请'**
  String get agentAuthMailSubject;

  /// No description provided for @agentAuthMailBody.
  ///
  /// In zh, this message translates to:
  /// **'你好，我申请使用 APRSLocus 智能体功能，并已按承诺书内容如实填写、承诺遵守相关约定。我的呼号如下：'**
  String get agentAuthMailBody;

  /// No description provided for @agentAuthRecheck.
  ///
  /// In zh, this message translates to:
  /// **'重新检查授权'**
  String get agentAuthRecheck;

  /// No description provided for @agentAuthChecking.
  ///
  /// In zh, this message translates to:
  /// **'正在检查…'**
  String get agentAuthChecking;

  /// No description provided for @agentAuthBack.
  ///
  /// In zh, this message translates to:
  /// **'暂不启用'**
  String get agentAuthBack;

  /// No description provided for @agentAuthGranted.
  ///
  /// In zh, this message translates to:
  /// **'已获授权，智能体已启用'**
  String get agentAuthGranted;

  /// No description provided for @agentAuthStillPending.
  ///
  /// In zh, this message translates to:
  /// **'暂未查到授权，可能仍在审核中'**
  String get agentAuthStillPending;

  /// No description provided for @agentAuthHint.
  ///
  /// In zh, this message translates to:
  /// **'智能体功能需要授权后才能使用，本机呼号不在授权名单中。'**
  String get agentAuthHint;

  /// No description provided for @blBody.
  ///
  /// In zh, this message translates to:
  /// **'依据《用户协议》第 8.2 条，我们有权限制、暂停或终止违反协议者的使用。本设备（呼号或安装标识）已被列入限制名单，因此无法继续使用本软件。'**
  String get blBody;

  /// No description provided for @blReason.
  ///
  /// In zh, this message translates to:
  /// **'原因'**
  String get blReason;

  /// No description provided for @blMatched.
  ///
  /// In zh, this message translates to:
  /// **'命中项'**
  String get blMatched;

  /// No description provided for @blId.
  ///
  /// In zh, this message translates to:
  /// **'本机安装标识'**
  String get blId;

  /// No description provided for @blContact.
  ///
  /// In zh, this message translates to:
  /// **'如果你认为这是误判，请通过 GitHub 仓库提交 Issue，并附上上面的安装标识，那是我们核对时的唯一依据。'**
  String get blContact;

  /// No description provided for @blRetry.
  ///
  /// In zh, this message translates to:
  /// **'重新检查'**
  String get blRetry;

  /// No description provided for @blChecking.
  ///
  /// In zh, this message translates to:
  /// **'正在检查…'**
  String get blChecking;

  /// No description provided for @donateNotice.
  ///
  /// In zh, this message translates to:
  /// **'赞赏完全出于自愿：不换取任何功能、优先支持或服务承诺，且不予退还；未成年人请在监护人同意后再进行。'**
  String get donateNotice;

  /// No description provided for @boxDeviceTitle.
  ///
  /// In zh, this message translates to:
  /// **'APRSlocusBOX'**
  String get boxDeviceTitle;

  /// No description provided for @boxDeviceDesc.
  ///
  /// In zh, this message translates to:
  /// **'小盒子：连上后用手机改配置、喂位置、发信标'**
  String get boxDeviceDesc;

  /// No description provided for @boxBindTitle.
  ///
  /// In zh, this message translates to:
  /// **'盒子连接'**
  String get boxBindTitle;

  /// No description provided for @boxModeTip.
  ///
  /// In zh, this message translates to:
  /// **'盒子链路模式要先设成 bt 或 both 才能用蓝牙；wifi 模式请用 USB 串口。改完重启。'**
  String get boxModeTip;

  /// No description provided for @boxBtLinkWarn.
  ///
  /// In zh, this message translates to:
  /// **'盒子当前 link = wifi，蓝牙不可用：改成 bt / both 并重启，或插 USB 串口。'**
  String get boxBtLinkWarn;

  /// No description provided for @boxBaud.
  ///
  /// In zh, this message translates to:
  /// **'串口线速（USB / 桌面）'**
  String get boxBaud;

  /// No description provided for @boxStatTitle.
  ///
  /// In zh, this message translates to:
  /// **'盒子状态'**
  String get boxStatTitle;

  /// No description provided for @boxStatLinkMode.
  ///
  /// In zh, this message translates to:
  /// **'链路模式'**
  String get boxStatLinkMode;

  /// No description provided for @boxStatBeacon.
  ///
  /// In zh, this message translates to:
  /// **'自动信标'**
  String get boxStatBeacon;

  /// No description provided for @boxStatHost.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS 服务器'**
  String get boxStatHost;

  /// No description provided for @boxStatGps.
  ///
  /// In zh, this message translates to:
  /// **'GPS 波特率'**
  String get boxStatGps;

  /// No description provided for @boxStatEvents.
  ///
  /// In zh, this message translates to:
  /// **'事件计数'**
  String get boxStatEvents;

  /// No description provided for @boxLastEvent.
  ///
  /// In zh, this message translates to:
  /// **'最近事件'**
  String get boxLastEvent;

  /// No description provided for @boxNoEventYet.
  ///
  /// In zh, this message translates to:
  /// **'还没有事件'**
  String get boxNoEventYet;

  /// No description provided for @boxModeTitle.
  ///
  /// In zh, this message translates to:
  /// **'页面模式'**
  String get boxModeTitle;

  /// No description provided for @boxModeHint.
  ///
  /// In zh, this message translates to:
  /// **'自动识别会按盒子配置选择；AI Passport 卡片模式显示卡片专项设置，通用模式保留 APRS-IS / 信标 / 电台设置。'**
  String get boxModeHint;

  /// No description provided for @boxModeLabel.
  ///
  /// In zh, this message translates to:
  /// **'模式'**
  String get boxModeLabel;

  /// No description provided for @boxModeAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动识别'**
  String get boxModeAuto;

  /// No description provided for @boxModeCard.
  ///
  /// In zh, this message translates to:
  /// **'AI Passport 卡片模式'**
  String get boxModeCard;

  /// No description provided for @boxModeGeneric.
  ///
  /// In zh, this message translates to:
  /// **'通用模式'**
  String get boxModeGeneric;

  /// No description provided for @boxModeCurrent.
  ///
  /// In zh, this message translates to:
  /// **'当前模式'**
  String get boxModeCurrent;

  /// No description provided for @boxAiDesc.
  ///
  /// In zh, this message translates to:
  /// **'AI Passport 卡片：手机推送数据，屏幕显示雷达、位置与台站'**
  String get boxAiDesc;

  /// No description provided for @boxAiSettingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'AI Passport 专项设置'**
  String get boxAiSettingsTitle;

  /// No description provided for @boxAiSettingsHint.
  ///
  /// In zh, this message translates to:
  /// **'配置保存在卡片上；点一项修改，保存后立即生效。'**
  String get boxAiSettingsHint;

  /// No description provided for @boxAiName.
  ///
  /// In zh, this message translates to:
  /// **'设备名称'**
  String get boxAiName;

  /// No description provided for @boxAiSsid.
  ///
  /// In zh, this message translates to:
  /// **'SSID'**
  String get boxAiSsid;

  /// No description provided for @boxAiBright.
  ///
  /// In zh, this message translates to:
  /// **'屏幕亮度（20–100）'**
  String get boxAiBright;

  /// No description provided for @boxAiDim.
  ///
  /// In zh, this message translates to:
  /// **'自动变暗（秒，0=关）'**
  String get boxAiDim;

  /// No description provided for @boxAiDimPct.
  ///
  /// In zh, this message translates to:
  /// **'变暗亮度（0–40）'**
  String get boxAiDimPct;

  /// No description provided for @boxAiSleep.
  ///
  /// In zh, this message translates to:
  /// **'自动息屏（秒，0=关）'**
  String get boxAiSleep;

  /// No description provided for @boxAiBeep.
  ///
  /// In zh, this message translates to:
  /// **'按键提示音'**
  String get boxAiBeep;

  /// No description provided for @boxAiBeepVol.
  ///
  /// In zh, this message translates to:
  /// **'提示音音量（0–100）'**
  String get boxAiBeepVol;

  /// No description provided for @boxAiPageNear.
  ///
  /// In zh, this message translates to:
  /// **'显示附近页'**
  String get boxAiPageNear;

  /// No description provided for @boxAiPageEvt.
  ///
  /// In zh, this message translates to:
  /// **'显示事件页'**
  String get boxAiPageEvt;

  /// No description provided for @boxAiBle.
  ///
  /// In zh, this message translates to:
  /// **'蓝牙'**
  String get boxAiBle;

  /// No description provided for @boxAiRadar.
  ///
  /// In zh, this message translates to:
  /// **'雷达量程（km，0=自动）'**
  String get boxAiRadar;

  /// No description provided for @boxAiRadarTip.
  ///
  /// In zh, this message translates to:
  /// **'0 = 按最远台站自动选档；1–500 = 固定公里数，超出的台站贴在罗盘边缘。'**
  String get boxAiRadarTip;

  /// No description provided for @boxAiRadarInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入 0–500 的整数（0 = 自动）'**
  String get boxAiRadarInvalid;

  /// No description provided for @boxCfgTitle.
  ///
  /// In zh, this message translates to:
  /// **'盒子配置'**
  String get boxCfgTitle;

  /// No description provided for @boxCfgSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'键名与盒子文档逐字一致，点一项即可修改'**
  String get boxCfgSubtitle;

  /// No description provided for @boxCfgRead.
  ///
  /// In zh, this message translates to:
  /// **'读取配置'**
  String get boxCfgRead;

  /// No description provided for @boxCfgEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没读到配置，先连接，再点「读取配置」'**
  String get boxCfgEmpty;

  /// No description provided for @boxCfgRebootHint.
  ///
  /// In zh, this message translates to:
  /// **'link 与 bt 是开机设置：改完必须重启盒子才生效'**
  String get boxCfgRebootHint;

  /// No description provided for @boxCfgSent.
  ///
  /// In zh, this message translates to:
  /// **'已发送到盒子'**
  String get boxCfgSent;

  /// No description provided for @boxCfgEditTitle.
  ///
  /// In zh, this message translates to:
  /// **'修改配置项'**
  String get boxCfgEditTitle;

  /// No description provided for @boxCfgEditHint.
  ///
  /// In zh, this message translates to:
  /// **'会发送 CFG 键=值；留空表示清空该值'**
  String get boxCfgEditHint;

  /// No description provided for @boxCfgMasked.
  ///
  /// In zh, this message translates to:
  /// **'密码不回显：留空表示不改，只有填了新值才会写入'**
  String get boxCfgMasked;

  /// No description provided for @boxCfgNoChange.
  ///
  /// In zh, this message translates to:
  /// **'未修改（密码不回显）'**
  String get boxCfgNoChange;

  /// No description provided for @boxFeedTitle.
  ///
  /// In zh, this message translates to:
  /// **'把位置喂给盒子'**
  String get boxFeedTitle;

  /// No description provided for @boxFeedSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'盒子没有 GPS 时用它；喂进去的位置 60 秒内有效'**
  String get boxFeedSubtitle;

  /// No description provided for @boxFeedAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动喂位置（30 秒一次）'**
  String get boxFeedAuto;

  /// No description provided for @boxFeedSend.
  ///
  /// In zh, this message translates to:
  /// **'发送当前位置'**
  String get boxFeedSend;

  /// No description provided for @boxFeedStop.
  ///
  /// In zh, this message translates to:
  /// **'停止喂位置'**
  String get boxFeedStop;

  /// No description provided for @boxFeedNoFix.
  ///
  /// In zh, this message translates to:
  /// **'手机还没有定位，先在主页拿到定位'**
  String get boxFeedNoFix;

  /// No description provided for @boxActTitle.
  ///
  /// In zh, this message translates to:
  /// **'盒子动作'**
  String get boxActTitle;

  /// No description provided for @boxActBeacon.
  ///
  /// In zh, this message translates to:
  /// **'立即信标'**
  String get boxActBeacon;

  /// No description provided for @boxActStatus.
  ///
  /// In zh, this message translates to:
  /// **'状态报文'**
  String get boxActStatus;

  /// No description provided for @boxActNet.
  ///
  /// In zh, this message translates to:
  /// **'重连 APRS-IS'**
  String get boxActNet;

  /// No description provided for @boxActClear.
  ///
  /// In zh, this message translates to:
  /// **'清空台站'**
  String get boxActClear;

  /// No description provided for @boxActTest.
  ///
  /// In zh, this message translates to:
  /// **'格式自检'**
  String get boxActTest;

  /// No description provided for @boxActReboot.
  ///
  /// In zh, this message translates to:
  /// **'重启盒子'**
  String get boxActReboot;

  /// No description provided for @boxPushTitle.
  ///
  /// In zh, this message translates to:
  /// **'手机状态给盒子'**
  String get boxPushTitle;

  /// No description provided for @boxPushStatus.
  ///
  /// In zh, this message translates to:
  /// **'推送实时状态（心率 / 速度 / 倒计时 / 里程 / 附近台站）'**
  String get boxPushStatus;

  /// No description provided for @boxPushHint.
  ///
  /// In zh, this message translates to:
  /// **'只写盒子屏幕，不上射频；与「喂位置」是两件事。'**
  String get boxPushHint;

  /// No description provided for @boxPassHint.
  ///
  /// In zh, this message translates to:
  /// **'盒子 passcode 是 -1（只收不发）。要发射就改成基础呼号的 passcode（不含 -SSID）。'**
  String get boxPassHint;

  /// No description provided for @boxEvtTitle.
  ///
  /// In zh, this message translates to:
  /// **'盒子事件'**
  String get boxEvtTitle;

  /// No description provided for @dataSourcePkwdwpl.
  ///
  /// In zh, this message translates to:
  /// **'航点（Kenwood / Yaesu）'**
  String get dataSourcePkwdwpl;

  /// No description provided for @dataSourcePkwdwplDesc.
  ///
  /// In zh, this message translates to:
  /// **'读取电台输出的航点语句（Kenwood \$PKWDWPL / Yaesu \$GPWPL），只收不发。'**
  String get dataSourcePkwdwplDesc;

  /// No description provided for @dataSourcePkwdwplHint.
  ///
  /// In zh, this message translates to:
  /// **'航点 是只读链路：能收台站、不参与发射（发射请用 APRS-IS / TNC / 音频）'**
  String get dataSourcePkwdwplHint;

  /// No description provided for @connConnectingPkwdwpl.
  ///
  /// In zh, this message translates to:
  /// **'正在连接 航点（{arg}）…'**
  String connConnectingPkwdwpl(String arg);

  /// No description provided for @connPkwdwplConnected.
  ///
  /// In zh, this message translates to:
  /// **'航点 已连接 · {arg}'**
  String connPkwdwplConnected(String arg);

  /// No description provided for @pkwdwplDeviceTitle.
  ///
  /// In zh, this message translates to:
  /// **'航点 设备'**
  String get pkwdwplDeviceTitle;

  /// No description provided for @pkwdwplDeviceDesc.
  ///
  /// In zh, this message translates to:
  /// **'绑定电台端口 · 查看航点接收状态'**
  String get pkwdwplDeviceDesc;

  /// No description provided for @k10DeviceTitle.
  ///
  /// In zh, this message translates to:
  /// **'泉盛 UV-K10 Pro'**
  String get k10DeviceTitle;

  /// No description provided for @k10DeviceDesc.
  ///
  /// In zh, this message translates to:
  /// **'UV-K10 Pro：蓝牙接收与 USB / 蓝牙设置'**
  String get k10DeviceDesc;

  /// No description provided for @k10WaitingDesc.
  ///
  /// In zh, this message translates to:
  /// **'已启用 · 等待连接电台'**
  String get k10WaitingDesc;

  /// No description provided for @k10Unsupported.
  ///
  /// In zh, this message translates to:
  /// **'K10 Pro 支持 Android 蓝牙及 Android、Linux、Windows USB 配置'**
  String get k10Unsupported;

  /// No description provided for @k10BindTitle.
  ///
  /// In zh, this message translates to:
  /// **'电台连接'**
  String get k10BindTitle;

  /// No description provided for @k10BindSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'先在电台菜单里打开 APRS 与蓝牙，再扫描并选择设备'**
  String get k10BindSubtitle;

  /// No description provided for @k10Hint.
  ///
  /// In zh, this message translates to:
  /// **'连接后，电台收到的 APRS 台站会自动出现在地图上。'**
  String get k10Hint;

  /// No description provided for @k10StatTitle.
  ///
  /// In zh, this message translates to:
  /// **'接收统计'**
  String get k10StatTitle;

  /// No description provided for @k10Frames.
  ///
  /// In zh, this message translates to:
  /// **'已收报文'**
  String get k10Frames;

  /// No description provided for @k10LastRx.
  ///
  /// In zh, this message translates to:
  /// **'最近接收'**
  String get k10LastRx;

  /// No description provided for @k10RxBytes.
  ///
  /// In zh, this message translates to:
  /// **'接收字节'**
  String get k10RxBytes;

  /// No description provided for @k10LastFrame.
  ///
  /// In zh, this message translates to:
  /// **'最近一条报文'**
  String get k10LastFrame;

  /// No description provided for @k10NoFrame.
  ///
  /// In zh, this message translates to:
  /// **'尚未收到 APRS 报文'**
  String get k10NoFrame;

  /// No description provided for @k10LogEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无 K10 日志'**
  String get k10LogEmpty;

  /// No description provided for @k10AprsSettings.
  ///
  /// In zh, this message translates to:
  /// **'电台 APRS 设置'**
  String get k10AprsSettings;

  /// No description provided for @k10AprsModeHint.
  ///
  /// In zh, this message translates to:
  /// **'连接电台后，点击「读取电台」加载当前 APRS 设置。'**
  String get k10AprsModeHint;

  /// No description provided for @k10AprsConnect.
  ///
  /// In zh, this message translates to:
  /// **'先在设备页连接电台。'**
  String get k10AprsConnect;

  /// No description provided for @k10AprsRead.
  ///
  /// In zh, this message translates to:
  /// **'读取电台'**
  String get k10AprsRead;

  /// No description provided for @k10AprsWrite.
  ///
  /// In zh, this message translates to:
  /// **'保存到电台'**
  String get k10AprsWrite;

  /// No description provided for @k10AprsWorking.
  ///
  /// In zh, this message translates to:
  /// **'电台正在处理上一项操作。'**
  String get k10AprsWorking;

  /// No description provided for @k10AprsCommError.
  ///
  /// In zh, this message translates to:
  /// **'电台未返回有效应答。请检查连接后重新读取。'**
  String get k10AprsCommError;

  /// No description provided for @k10AprsUnsupportedFirmware.
  ///
  /// In zh, this message translates to:
  /// **'当前电台固件或参数版本尚未适配。'**
  String get k10AprsUnsupportedFirmware;

  /// No description provided for @k10AprsReadOnlyFirmware.
  ///
  /// In zh, this message translates to:
  /// **'当前固件支持读取 APRS 设置。'**
  String get k10AprsReadOnlyFirmware;

  /// No description provided for @k10AprsProtected.
  ///
  /// In zh, this message translates to:
  /// **'电台启用了编程密码，请使用支持认证的写频软件。'**
  String get k10AprsProtected;

  /// No description provided for @k10AprsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'电台返回的 APRS 配置为空。请确认连接的是目标电台，再读取一次。'**
  String get k10AprsEmpty;

  /// No description provided for @k10AprsConflict.
  ///
  /// In zh, this message translates to:
  /// **'电台或设置已变化。请重新读取后再编辑。'**
  String get k10AprsConflict;

  /// No description provided for @k10AprsUncertain.
  ///
  /// In zh, this message translates to:
  /// **'部分修改可能已经写入。请先重新读取电台确认。'**
  String get k10AprsUncertain;

  /// No description provided for @k10AprsInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请检查「{field}」的输入。'**
  String k10AprsInvalid(String field);

  /// No description provided for @k10AprsSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存并读回校验。按机身 EXIT 返回主屏以应用设置。'**
  String get k10AprsSaved;

  /// No description provided for @k10AprsWriteAndReboot.
  ///
  /// In zh, this message translates to:
  /// **'保存并重启'**
  String get k10AprsWriteAndReboot;

  /// No description provided for @k10AprsRebootHint.
  ///
  /// In zh, this message translates to:
  /// **'读回校验通过后，APP 会请求电台重启以应用设置，当前连接会断开。选择手机位置时，重连后请重新同步定位。'**
  String get k10AprsRebootHint;

  /// No description provided for @k10AprsRebootSent.
  ///
  /// In zh, this message translates to:
  /// **'已校验保存并发送重启命令。请等待电台回到主屏。'**
  String get k10AprsRebootSent;

  /// No description provided for @k10AprsRebootUnconfirmed.
  ///
  /// In zh, this message translates to:
  /// **'设置已保存。重启命令的发送未确认，请手动重启电台以应用设置。'**
  String get k10AprsRebootUnconfirmed;

  /// No description provided for @k10UsbHint.
  ///
  /// In zh, this message translates to:
  /// **'使用机身 USB 数据线并进入 USB 写频。USB 可读写设置，实时 APRS 收包使用蓝牙。'**
  String get k10UsbHint;

  /// No description provided for @k10HistoryTitle.
  ///
  /// In zh, this message translates to:
  /// **'电台 APRS 历史'**
  String get k10HistoryTitle;

  /// No description provided for @k10HistoryInbox.
  ///
  /// In zh, this message translates to:
  /// **'收件箱'**
  String get k10HistoryInbox;

  /// No description provided for @k10HistoryOutbox.
  ///
  /// In zh, this message translates to:
  /// **'发件箱'**
  String get k10HistoryOutbox;

  /// No description provided for @k10HistoryReports.
  ///
  /// In zh, this message translates to:
  /// **'信标与报告'**
  String get k10HistoryReports;

  /// No description provided for @k10HistoryAuto.
  ///
  /// In zh, this message translates to:
  /// **'连接后自动补录'**
  String get k10HistoryAuto;

  /// No description provided for @k10HistoryAutoPaused.
  ///
  /// In zh, this message translates to:
  /// **'蓝牙读取失败，自动补录已暂停。手动读取成功后会恢复自动补录。'**
  String get k10HistoryAutoPaused;

  /// No description provided for @k10HistoryMinutes.
  ///
  /// In zh, this message translates to:
  /// **'最近 15 分钟'**
  String get k10HistoryMinutes;

  /// No description provided for @k10HistoryHours.
  ///
  /// In zh, this message translates to:
  /// **'最近 {hours} 小时'**
  String k10HistoryHours(int hours);

  /// No description provided for @k10HistoryEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有本机历史记录。'**
  String get k10HistoryEmpty;

  /// No description provided for @k10HistoryNoTime.
  ///
  /// In zh, this message translates to:
  /// **'机身时间未知'**
  String get k10HistoryNoTime;

  /// No description provided for @k10HistoryLocal.
  ///
  /// In zh, this message translates to:
  /// **'手动读取当前分类。记录保存在本机。'**
  String get k10HistoryLocal;

  /// No description provided for @k10HistoryFirmware.
  ///
  /// In zh, this message translates to:
  /// **'机身历史读取支持中文 8.01.49 起的 8.01 系列及英文 8.02 系列。'**
  String get k10HistoryFirmware;

  /// No description provided for @k10HistoryFailed.
  ///
  /// In zh, this message translates to:
  /// **'读取或保存历史失败。确认电台处于对应写频模式后再试。'**
  String get k10HistoryFailed;

  /// No description provided for @k10ChannelAprs.
  ///
  /// In zh, this message translates to:
  /// **'存储信道的 APRS 设置'**
  String get k10ChannelAprs;

  /// No description provided for @k10ChannelNumber.
  ///
  /// In zh, this message translates to:
  /// **'机身信道编号（1–999）'**
  String get k10ChannelNumber;

  /// No description provided for @k10ChannelRx.
  ///
  /// In zh, this message translates to:
  /// **'本信道接收 APRS'**
  String get k10ChannelRx;

  /// No description provided for @k10ChannelPtt.
  ///
  /// In zh, this message translates to:
  /// **'PTT 信标（BOT 按下 / EOT 松开）'**
  String get k10ChannelPtt;

  /// No description provided for @k10ChannelTxPreset.
  ///
  /// In zh, this message translates to:
  /// **'APRS 发射信道'**
  String get k10ChannelTxPreset;

  /// No description provided for @k10ChannelCorresponding.
  ///
  /// In zh, this message translates to:
  /// **'对应信道 {channel}'**
  String k10ChannelCorresponding(String channel);

  /// No description provided for @k10ChannelCurrent.
  ///
  /// In zh, this message translates to:
  /// **'当前信道'**
  String get k10ChannelCurrent;

  /// No description provided for @k10AprsFinishDraft.
  ///
  /// In zh, this message translates to:
  /// **'当前只能编辑一组设置。请保存当前修改，或将修改项恢复原值。'**
  String get k10AprsFinishDraft;

  /// No description provided for @k10ChannelEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这个存储信道为空。请输入一个已保存的机身信道编号。'**
  String get k10ChannelEmpty;

  /// No description provided for @k10UsbLineCodingFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法配置 K10 Pro 的 USB 串口。请确认电台已进入 USB 写频模式，然后重新连接。'**
  String get k10UsbLineCodingFailed;

  /// No description provided for @k10AprsBeacon.
  ///
  /// In zh, this message translates to:
  /// **'信标设置'**
  String get k10AprsBeacon;

  /// No description provided for @k10AprsFormat.
  ///
  /// In zh, this message translates to:
  /// **'信标格式'**
  String get k10AprsFormat;

  /// No description provided for @k10AprsSource.
  ///
  /// In zh, this message translates to:
  /// **'信标位置来源'**
  String get k10AprsSource;

  /// No description provided for @k10AprsNormalFormat.
  ///
  /// In zh, this message translates to:
  /// **'普通 APRS'**
  String get k10AprsNormalFormat;

  /// No description provided for @k10AprsRadioGps.
  ///
  /// In zh, this message translates to:
  /// **'电台 GPS'**
  String get k10AprsRadioGps;

  /// No description provided for @k10AprsFixed.
  ///
  /// In zh, this message translates to:
  /// **'固定信标位置'**
  String get k10AprsFixed;

  /// No description provided for @k10AprsPositionFieldsHint.
  ///
  /// In zh, this message translates to:
  /// **'下面经纬度和海拔来自电台保存的固定信标配置，不是机身 GPS 实时读数。选择电台 GPS 或手机位置不会自动更新这些字段；空值表示该固定字段未设置或无效。'**
  String get k10AprsPositionFieldsHint;

  /// No description provided for @k10AprsAppPosition.
  ///
  /// In zh, this message translates to:
  /// **'APP 当前有效定位'**
  String get k10AprsAppPosition;

  /// No description provided for @k10AprsFillFixedPosition.
  ///
  /// In zh, this message translates to:
  /// **'用 APP 当前位置填写固定信标'**
  String get k10AprsFillFixedPosition;

  /// No description provided for @k10AprsFillFixedHint.
  ///
  /// In zh, this message translates to:
  /// **'只填写草稿，不改变位置来源，不发射也不保存。固定信标请选「固定信标位置」后保存；手机位置请选对应来源、保存后再同步。'**
  String get k10AprsFillFixedHint;

  /// No description provided for @k10AprsPhone.
  ///
  /// In zh, this message translates to:
  /// **'手机位置'**
  String get k10AprsPhone;

  /// No description provided for @k10AprsPhoneHint.
  ///
  /// In zh, this message translates to:
  /// **'先保存手机位置来源，再同步 APRSLocus 当前位置。电台重启后需重新同步。'**
  String get k10AprsPhoneHint;

  /// No description provided for @k10AprsSyncPosition.
  ///
  /// In zh, this message translates to:
  /// **'同步当前位置'**
  String get k10AprsSyncPosition;

  /// No description provided for @k10AprsPositionSynced.
  ///
  /// In zh, this message translates to:
  /// **'当前位置已同步到电台。'**
  String get k10AprsPositionSynced;

  /// No description provided for @k10AprsNoFix.
  ///
  /// In zh, this message translates to:
  /// **'APRSLocus 暂无有效定位。'**
  String get k10AprsNoFix;

  /// No description provided for @k10AprsGap.
  ///
  /// In zh, this message translates to:
  /// **'最短信标间隔'**
  String get k10AprsGap;

  /// No description provided for @k10AprsInterval.
  ///
  /// In zh, this message translates to:
  /// **'定时信标周期'**
  String get k10AprsInterval;

  /// No description provided for @k10AprsIntervalHint.
  ///
  /// In zh, this message translates to:
  /// **'0–7200 秒，0 为关闭定时信标'**
  String get k10AprsIntervalHint;

  /// No description provided for @k10AprsSymbol.
  ///
  /// In zh, this message translates to:
  /// **'电台图标编号'**
  String get k10AprsSymbol;

  /// No description provided for @k10AprsSidetone.
  ///
  /// In zh, this message translates to:
  /// **'发包侧音'**
  String get k10AprsSidetone;

  /// No description provided for @k10AprsDestinationSsid.
  ///
  /// In zh, this message translates to:
  /// **'目的 SSID'**
  String get k10AprsDestinationSsid;

  /// No description provided for @k10AprsComment.
  ///
  /// In zh, this message translates to:
  /// **'信标备注'**
  String get k10AprsComment;

  /// No description provided for @k10AprsMessageId.
  ///
  /// In zh, this message translates to:
  /// **'短信序号'**
  String get k10AprsMessageId;

  /// No description provided for @k10AprsAutoReply.
  ///
  /// In zh, this message translates to:
  /// **'自动回复'**
  String get k10AprsAutoReply;

  /// No description provided for @k10AprsReplyDelay.
  ///
  /// In zh, this message translates to:
  /// **'自动回复延时'**
  String get k10AprsReplyDelay;

  /// No description provided for @k10AprsReplyText.
  ///
  /// In zh, this message translates to:
  /// **'自动回复内容'**
  String get k10AprsReplyText;

  /// No description provided for @k10AprsFilter.
  ///
  /// In zh, this message translates to:
  /// **'电台接收过滤'**
  String get k10AprsFilter;

  /// No description provided for @k10AprsPresets.
  ///
  /// In zh, this message translates to:
  /// **'APRS 预设频率与发射参数'**
  String get k10AprsPresets;

  /// No description provided for @k10AprsPreset.
  ///
  /// In zh, this message translates to:
  /// **'预设频率'**
  String get k10AprsPreset;

  /// No description provided for @k10AprsBandwidth.
  ///
  /// In zh, this message translates to:
  /// **'预设带宽'**
  String get k10AprsBandwidth;

  /// No description provided for @k10AprsPower.
  ///
  /// In zh, this message translates to:
  /// **'预设功率'**
  String get k10AprsPower;

  /// No description provided for @k10AprsLow.
  ///
  /// In zh, this message translates to:
  /// **'低功率'**
  String get k10AprsLow;

  /// No description provided for @k10AprsHigh.
  ///
  /// In zh, this message translates to:
  /// **'高功率'**
  String get k10AprsHigh;

  /// No description provided for @k10AprsPreamble.
  ///
  /// In zh, this message translates to:
  /// **'发包前导'**
  String get k10AprsPreamble;

  /// No description provided for @k10AprsTone.
  ///
  /// In zh, this message translates to:
  /// **'发送亚音类型'**
  String get k10AprsTone;

  /// No description provided for @k10AprsToneValue.
  ///
  /// In zh, this message translates to:
  /// **'发送亚音值'**
  String get k10AprsToneValue;

  /// No description provided for @k10AprsOff.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get k10AprsOff;

  /// No description provided for @k10AprsItem.
  ///
  /// In zh, this message translates to:
  /// **'项目'**
  String get k10AprsItem;

  /// No description provided for @k10TxTitle.
  ///
  /// In zh, this message translates to:
  /// **'蓝牙 APRS 发射'**
  String get k10TxTitle;

  /// No description provided for @k10TxAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动发射信标'**
  String get k10TxAuto;

  /// No description provided for @k10TxHint.
  ///
  /// In zh, this message translates to:
  /// **'信标使用手机当前位置。自动发射沿用应用的上报间隔，至少间隔 30 秒，断开蓝牙后关闭。发射使用电台当前设置，请先确认频率。'**
  String get k10TxHint;

  /// No description provided for @k10TxNativeTimer.
  ///
  /// In zh, this message translates to:
  /// **'要由手机自动发射，请先将电台的定时信标周期设为 0 并保存，避免重复发射。'**
  String get k10TxNativeTimer;

  /// No description provided for @k10TxInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请检查呼号、位置或报文长度。短信限 67 个可打印 ASCII 字符，不含左花括号。'**
  String get k10TxInvalid;

  /// No description provided for @k10TxAccepted.
  ///
  /// In zh, this message translates to:
  /// **'电台已接受发射请求，尚未确认空中接收。'**
  String get k10TxAccepted;

  /// No description provided for @k10TxRejected.
  ///
  /// In zh, this message translates to:
  /// **'电台拒绝发射。请检查发射信道、电量和机身设置。'**
  String get k10TxRejected;

  /// No description provided for @k10TxUncertain.
  ///
  /// In zh, this message translates to:
  /// **'本次发射未收到电台应答。短信的送达状态以对方回执为准。'**
  String get k10TxUncertain;

  /// No description provided for @k10TxCancelled.
  ///
  /// In zh, this message translates to:
  /// **'发射已取消。'**
  String get k10TxCancelled;

  /// No description provided for @pkwdwplBindTitle.
  ///
  /// In zh, this message translates to:
  /// **'设备绑定与状态'**
  String get pkwdwplBindTitle;

  /// No description provided for @pkwdwplBindSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'选择输出航点语句（\$PKWDWPL / \$GPWPL）的串口 / 蓝牙端口'**
  String get pkwdwplBindSubtitle;

  /// No description provided for @pkwdwplRxOnly.
  ///
  /// In zh, this message translates to:
  /// **'只收不发'**
  String get pkwdwplRxOnly;

  /// No description provided for @pkwdwplReadOnly.
  ///
  /// In zh, this message translates to:
  /// **'只读接收中 · 本机不会发射任何报文'**
  String get pkwdwplReadOnly;

  /// No description provided for @deviceConflictTitle.
  ///
  /// In zh, this message translates to:
  /// **'两条链路绑定了同一台设备'**
  String get deviceConflictTitle;

  /// No description provided for @deviceConflictDesc.
  ///
  /// In zh, this message translates to:
  /// **'TNC 与航点链路绑同一台设备会互相抢数据（能发不能收），请换一台设备。'**
  String get deviceConflictDesc;

  /// No description provided for @deviceInUseByTnc.
  ///
  /// In zh, this message translates to:
  /// **'已被 TNC 使用，不能重复绑定'**
  String get deviceInUseByTnc;

  /// No description provided for @deviceInUseByPkwdwpl.
  ///
  /// In zh, this message translates to:
  /// **'已被 航点 使用，不能重复绑定'**
  String get deviceInUseByPkwdwpl;

  /// No description provided for @rxOnlyBanner.
  ///
  /// In zh, this message translates to:
  /// **'{arg} 已连接 · 仅接收（当前发射来源未连接）'**
  String rxOnlyBanner(String arg);

  /// No description provided for @pkwdwplTip.
  ///
  /// In zh, this message translates to:
  /// **'电台菜单里把 PC / GPS 口输出设为 \"\$PKWDWPL\"（Kenwood）或 \"\$GPWPL\"（Yaesu），一般 4800 8N1。'**
  String get pkwdwplTip;

  /// No description provided for @pkwdwplStrictChecksum.
  ///
  /// In zh, this message translates to:
  /// **'严格校验和（不符即丢弃）'**
  String get pkwdwplStrictChecksum;

  /// No description provided for @pkwdwplStrictChecksumTip.
  ///
  /// In zh, this message translates to:
  /// **'默认关闭：校验不符只标注、不丢句；本地线缆上的不符多半是固件与手册有出入。'**
  String get pkwdwplStrictChecksumTip;

  /// No description provided for @pkwdwplErrReadOnly.
  ///
  /// In zh, this message translates to:
  /// **'只读链路，不能发射'**
  String get pkwdwplErrReadOnly;

  /// No description provided for @pkwdwplStatTitle.
  ///
  /// In zh, this message translates to:
  /// **'航点接收'**
  String get pkwdwplStatTitle;

  /// No description provided for @pkwdwplStats.
  ///
  /// In zh, this message translates to:
  /// **'已收航点 {rx} 条'**
  String pkwdwplStats(String rx);

  /// No description provided for @pkwdwplStatRejected.
  ///
  /// In zh, this message translates to:
  /// **'丢弃/无效语句'**
  String get pkwdwplStatRejected;

  /// No description provided for @pkwdwplStatMismatch.
  ///
  /// In zh, this message translates to:
  /// **'校验和不符'**
  String get pkwdwplStatMismatch;

  /// No description provided for @pkwdwplStatIgnored.
  ///
  /// In zh, this message translates to:
  /// **'其它 NMEA 语句（已忽略）'**
  String get pkwdwplStatIgnored;

  /// No description provided for @pkwdwplLogEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无 航点 日志'**
  String get pkwdwplLogEmpty;

  /// No description provided for @tncBindTitle.
  ///
  /// In zh, this message translates to:
  /// **'蓝牙 TNC'**
  String get tncBindTitle;

  /// No description provided for @tncBindSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'绑定并连接电台侧的 TNC'**
  String get tncBindSubtitle;

  /// No description provided for @tncFraming.
  ///
  /// In zh, this message translates to:
  /// **'链路帧格式'**
  String get tncFraming;

  /// No description provided for @tncFramingKiss.
  ///
  /// In zh, this message translates to:
  /// **'标准 KISS'**
  String get tncFramingKiss;

  /// No description provided for @tncFramingAx25.
  ///
  /// In zh, this message translates to:
  /// **'AX.25 HDLC 原始帧'**
  String get tncFramingAx25;

  /// No description provided for @tncFramingUvK10.
  ///
  /// In zh, this message translates to:
  /// **'泉盛 K10 Pro（BLE 读取）'**
  String get tncFramingUvK10;

  /// No description provided for @tncFramingUvK10Tip.
  ///
  /// In zh, this message translates to:
  /// **'泉盛 K10 Pro 的 BLE 是自定义帧，不是 KISS，只读取。绑定名含 K10 会自动切换。'**
  String get tncFramingUvK10Tip;

  /// No description provided for @tncFramingTip.
  ///
  /// In zh, this message translates to:
  /// **'八重洲 DATA / PACKET 输出 0x7E 原始帧时选 AX.25；KISS 参数不下发。'**
  String get tncFramingTip;

  /// No description provided for @tncFramingRawHint.
  ///
  /// In zh, this message translates to:
  /// **'原始帧模式：发射时序由电台控制，KISS 参数与 RETURN 已禁用。'**
  String get tncFramingRawHint;

  /// No description provided for @tncFramingChanged.
  ///
  /// In zh, this message translates to:
  /// **'帧格式已切换，重连后生效'**
  String get tncFramingChanged;

  /// No description provided for @tncInitRawTip.
  ///
  /// In zh, this message translates to:
  /// **'原始帧模式通常不需要初始化串；只有电台要求先进入 DATA/PACKET 模式时才填。'**
  String get tncInitRawTip;

  /// No description provided for @tncBoundDevice.
  ///
  /// In zh, this message translates to:
  /// **'已绑定设备'**
  String get tncBoundDevice;

  /// No description provided for @tncNotBound.
  ///
  /// In zh, this message translates to:
  /// **'未绑定设备'**
  String get tncNotBound;

  /// No description provided for @tncScanPaired.
  ///
  /// In zh, this message translates to:
  /// **'扫描设备（蓝牙已配对 + USB 串口）'**
  String get tncScanPaired;

  /// No description provided for @tncNoPaired.
  ///
  /// In zh, this message translates to:
  /// **'未找到设备 · 请先在系统蓝牙设置里配对 TNC，或插上 USB 串口线（OTG）'**
  String get tncNoPaired;

  /// No description provided for @tncUnbind.
  ///
  /// In zh, this message translates to:
  /// **'解除绑定'**
  String get tncUnbind;

  /// No description provided for @tncConnectAction.
  ///
  /// In zh, this message translates to:
  /// **'连接 TNC'**
  String get tncConnectAction;

  /// No description provided for @tncRestart.
  ///
  /// In zh, this message translates to:
  /// **'重启链路'**
  String get tncRestart;

  /// No description provided for @tncSupportedNo.
  ///
  /// In zh, this message translates to:
  /// **'当前平台暂不支持 TNC 链路'**
  String get tncSupportedNo;

  /// No description provided for @tncNeedPermission.
  ///
  /// In zh, this message translates to:
  /// **'需要蓝牙权限（扫描蓝牙设备用）；只用 USB 串口可忽略，插线时系统会单独弹出授权'**
  String get tncNeedPermission;

  /// No description provided for @tncOpenFailedHint.
  ///
  /// In zh, this message translates to:
  /// **'打开设备失败 · Windows 的 COM 口是独占设备，请确认没有被其他软件占用'**
  String get tncOpenFailedHint;

  /// No description provided for @tncStats.
  ///
  /// In zh, this message translates to:
  /// **'收 {rx} 帧 · 发 {tx} 帧'**
  String tncStats(String rx, String tx);

  /// No description provided for @tncLog.
  ///
  /// In zh, this message translates to:
  /// **'链路日志'**
  String get tncLog;

  /// No description provided for @tncLogEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无日志'**
  String get tncLogEmpty;

  /// No description provided for @kissParamsTitle.
  ///
  /// In zh, this message translates to:
  /// **'KISS 参数'**
  String get kissParamsTitle;

  /// No description provided for @kissParamsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'直接下发到 TNC 的链路层参数'**
  String get kissParamsSubtitle;

  /// No description provided for @kissTxDelay.
  ///
  /// In zh, this message translates to:
  /// **'发射延时 (ms)'**
  String get kissTxDelay;

  /// No description provided for @kissTxDelayTip.
  ///
  /// In zh, this message translates to:
  /// **'KISS TXDELAY，单位 10ms。发射前留给自己 PTT 建立的时间'**
  String get kissTxDelayTip;

  /// No description provided for @kissTxTail.
  ///
  /// In zh, this message translates to:
  /// **'发射尾音 (ms)'**
  String get kissTxTail;

  /// No description provided for @kissTxTailTip.
  ///
  /// In zh, this message translates to:
  /// **'KISS TXTAIL，单位 10ms。某些电台需要尾部保持才能收全'**
  String get kissTxTailTip;

  /// No description provided for @kissPersistence.
  ///
  /// In zh, this message translates to:
  /// **'持续度 P'**
  String get kissPersistence;

  /// No description provided for @kissPersistenceTip.
  ///
  /// In zh, this message translates to:
  /// **'KISS PERSISTENCE，0-255。越小越礼让，共用信道时能减少碰撞'**
  String get kissPersistenceTip;

  /// No description provided for @kissSlotTime.
  ///
  /// In zh, this message translates to:
  /// **'时隙 (ms)'**
  String get kissSlotTime;

  /// No description provided for @kissSlotTimeTip.
  ///
  /// In zh, this message translates to:
  /// **'KISS SLOTTIME，单位 10ms。与持续度共同决定信道竞争节奏'**
  String get kissSlotTimeTip;

  /// No description provided for @kissFullDuplex.
  ///
  /// In zh, this message translates to:
  /// **'全双工'**
  String get kissFullDuplex;

  /// No description provided for @kissFullDuplexTip.
  ///
  /// In zh, this message translates to:
  /// **'KISS FULLDUPLEX，普通电台必须关闭（同时收发会互相干扰）'**
  String get kissFullDuplexTip;

  /// No description provided for @kissChannel.
  ///
  /// In zh, this message translates to:
  /// **'信道 / KISS 端口'**
  String get kissChannel;

  /// No description provided for @kissChannelTip.
  ///
  /// In zh, this message translates to:
  /// **'多信道 TNC 才有多端口，单信道电台保持 0'**
  String get kissChannelTip;

  /// No description provided for @kissMaxFrame.
  ///
  /// In zh, this message translates to:
  /// **'帧长上限 (字节)'**
  String get kissMaxFrame;

  /// No description provided for @kissMaxFrameTip.
  ///
  /// In zh, this message translates to:
  /// **'超过此长度的报文不会发出（1200bd 下 AX.25 单帧约 330 字节）'**
  String get kissMaxFrameTip;

  /// No description provided for @kissHardwareCmd.
  ///
  /// In zh, this message translates to:
  /// **'厂商命令码'**
  String get kissHardwareCmd;

  /// No description provided for @kissHardwareVal.
  ///
  /// In zh, this message translates to:
  /// **'参数值'**
  String get kissHardwareVal;

  /// No description provided for @kissHardwareTip.
  ///
  /// In zh, this message translates to:
  /// **'KISS SETHARDWARE (0x06)，厂商自定义；-1 表示不下发'**
  String get kissHardwareTip;

  /// No description provided for @kissApplyParams.
  ///
  /// In zh, this message translates to:
  /// **'下发参数'**
  String get kissApplyParams;

  /// No description provided for @kissParamsSent.
  ///
  /// In zh, this message translates to:
  /// **'KISS 参数已下发'**
  String get kissParamsSent;

  /// No description provided for @kissBackToCommand.
  ///
  /// In zh, this message translates to:
  /// **'回到 TNC 命令模式'**
  String get kissBackToCommand;

  /// No description provided for @kissBackToCommandTip.
  ///
  /// In zh, this message translates to:
  /// **'发送 RETURN (0x0F)。多数 KISS TNC 会就此停止转发，需重启链路才恢复'**
  String get kissBackToCommandTip;

  /// No description provided for @rfToCall.
  ///
  /// In zh, this message translates to:
  /// **'ToCall（目的呼号）'**
  String get rfToCall;

  /// No description provided for @rfToCallTip.
  ///
  /// In zh, this message translates to:
  /// **'外部硬件/射频报文头里的目的呼号。默认 APALOC；按 TNC/电台要求填，例如 APRS、APDW15。'**
  String get rfToCallTip;

  /// No description provided for @kissRfPath.
  ///
  /// In zh, this message translates to:
  /// **'射频中继路径'**
  String get kissRfPath;

  /// No description provided for @kissRfPathTip.
  ///
  /// In zh, this message translates to:
  /// **'射频上使用的中继，如 WIDE1-1,WIDE2-1；留空则不指定'**
  String get kissRfPathTip;

  /// No description provided for @kissRfBeacon.
  ///
  /// In zh, this message translates to:
  /// **'允许射频信标'**
  String get kissRfBeacon;

  /// No description provided for @kissRfBeaconTip.
  ///
  /// In zh, this message translates to:
  /// **'打开后才会在射频上定时发射位置。发射需以自己的呼号并在执照范围内操作'**
  String get kissRfBeaconTip;

  /// No description provided for @kissAutoAck.
  ///
  /// In zh, this message translates to:
  /// **'自动回复 ACK'**
  String get kissAutoAck;

  /// No description provided for @kissAutoAckTip.
  ///
  /// In zh, this message translates to:
  /// **'关闭后不回应收到的消息回执，可减少射频占用'**
  String get kissAutoAckTip;

  /// No description provided for @kissAutoReconnect.
  ///
  /// In zh, this message translates to:
  /// **'断开后自动重连'**
  String get kissAutoReconnect;

  /// No description provided for @kissNeedConnected.
  ///
  /// In zh, this message translates to:
  /// **'请先连接 TNC'**
  String get kissNeedConnected;

  /// No description provided for @tncSwitchOn.
  ///
  /// In zh, this message translates to:
  /// **'已开启'**
  String get tncSwitchOn;

  /// No description provided for @tncSwitchOff.
  ///
  /// In zh, this message translates to:
  /// **'已关闭'**
  String get tncSwitchOff;

  /// No description provided for @connTncSourceHint.
  ///
  /// In zh, this message translates to:
  /// **'TNC 模式下不使用服务器与过滤器，相关设置已停用'**
  String get connTncSourceHint;

  /// No description provided for @connectTncBar.
  ///
  /// In zh, this message translates to:
  /// **'点「连接」建立 TNC 链路'**
  String get connectTncBar;

  /// No description provided for @connectingToTnc.
  ///
  /// In zh, this message translates to:
  /// **'正在连接 TNC · {name}'**
  String connectingToTnc(String name);

  /// No description provided for @tncMsgTitle.
  ///
  /// In zh, this message translates to:
  /// **'射频（TNC）模式'**
  String get tncMsgTitle;

  /// No description provided for @tncMsgDesc.
  ///
  /// In zh, this message translates to:
  /// **'射频信道是共享资源，消息能力相应受限'**
  String get tncMsgDesc;

  /// No description provided for @tncGroupDisabled.
  ///
  /// In zh, this message translates to:
  /// **'射频模式不支持群聊广播'**
  String get tncGroupDisabled;

  /// No description provided for @tncMsgLimitHint.
  ///
  /// In zh, this message translates to:
  /// **'单条限 {n} 字符（APRS 消息规范）'**
  String tncMsgLimitHint(String n);

  /// No description provided for @tncMsgTooLong.
  ///
  /// In zh, this message translates to:
  /// **'超出射频模式单条消息长度上限'**
  String get tncMsgTooLong;

  /// No description provided for @licenseSection.
  ///
  /// In zh, this message translates to:
  /// **'许可证声明'**
  String get licenseSection;

  /// No description provided for @licenseName.
  ///
  /// In zh, this message translates to:
  /// **'GNU GPL v3'**
  String get licenseName;

  /// No description provided for @licenseStatement.
  ///
  /// In zh, this message translates to:
  /// **'本软件依据 GNU GPL v3 开源许可证发布。你可以在遵守许可证条款的前提下运行、研究、修改和再分发本软件；修改和再分发时须遵守 GPL v3 的相应义务。本软件不附带任何担保。'**
  String get licenseStatement;

  /// No description provided for @licenseText.
  ///
  /// In zh, this message translates to:
  /// **'查看许可证'**
  String get licenseText;

  /// No description provided for @oobeAgreeTitle.
  ///
  /// In zh, this message translates to:
  /// **'用户协议与许可'**
  String get oobeAgreeTitle;

  /// No description provided for @oobeAgreeBody.
  ///
  /// In zh, this message translates to:
  /// **'欢迎使用 APRSlocus！在使用前，请阅读并同意以下条款。'**
  String get oobeAgreeBody;

  /// No description provided for @oobeAgreeCheck.
  ///
  /// In zh, this message translates to:
  /// **'我已阅读并同意《用户协议》与 GPL-3.0 开源许可证'**
  String get oobeAgreeCheck;

  /// No description provided for @oobeAgreeNeed.
  ///
  /// In zh, this message translates to:
  /// **'请先阅读并勾选同意《用户协议》'**
  String get oobeAgreeNeed;

  /// No description provided for @oobeDeclineExit.
  ///
  /// In zh, this message translates to:
  /// **'不同意并退出'**
  String get oobeDeclineExit;

  /// No description provided for @userAgreement.
  ///
  /// In zh, this message translates to:
  /// **'用户协议'**
  String get userAgreement;

  /// No description provided for @beaconWarnTitle.
  ///
  /// In zh, this message translates to:
  /// **'信标间隔过短'**
  String get beaconWarnTitle;

  /// No description provided for @beaconWarnBody.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS 建议移动站信标间隔不低于 60 秒。过快的上报可能被视为滥用并导致服务器断开连接。是否仍要使用该间隔？'**
  String get beaconWarnBody;

  /// No description provided for @beaconWarnKeep.
  ///
  /// In zh, this message translates to:
  /// **'仍然使用'**
  String get beaconWarnKeep;

  /// No description provided for @beaconWarnFix.
  ///
  /// In zh, this message translates to:
  /// **'改回 60 秒'**
  String get beaconWarnFix;

  /// No description provided for @features.
  ///
  /// In zh, this message translates to:
  /// **'功能特性'**
  String get features;

  /// No description provided for @openSource.
  ///
  /// In zh, this message translates to:
  /// **'开源致谢'**
  String get openSource;

  /// No description provided for @feedback.
  ///
  /// In zh, this message translates to:
  /// **'用户反馈'**
  String get feedback;

  /// No description provided for @feedbackEntryDesc.
  ///
  /// In zh, this message translates to:
  /// **'到仓库提 Issue'**
  String get feedbackEntryDesc;

  /// No description provided for @openLinkFailed.
  ///
  /// In zh, this message translates to:
  /// **'打开链接失败'**
  String get openLinkFailed;

  /// No description provided for @officialWebsite.
  ///
  /// In zh, this message translates to:
  /// **'官方网站'**
  String get officialWebsite;

  /// No description provided for @projectRepo.
  ///
  /// In zh, this message translates to:
  /// **'项目仓库'**
  String get projectRepo;

  /// No description provided for @testMembers.
  ///
  /// In zh, this message translates to:
  /// **'测试成员'**
  String get testMembers;

  /// No description provided for @aiSupport.
  ///
  /// In zh, this message translates to:
  /// **'AI 算力支持'**
  String get aiSupport;

  /// No description provided for @copyAppInfo.
  ///
  /// In zh, this message translates to:
  /// **'复制应用信息'**
  String get copyAppInfo;

  /// No description provided for @appInfoCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制应用信息'**
  String get appInfoCopied;

  /// No description provided for @shareApp.
  ///
  /// In zh, this message translates to:
  /// **'分享 APRSlocus'**
  String get shareApp;

  /// No description provided for @shareToSystem.
  ///
  /// In zh, this message translates to:
  /// **'分享到系统'**
  String get shareToSystem;

  /// No description provided for @shareToSystemDesc.
  ///
  /// In zh, this message translates to:
  /// **'微信 / QQ / 短信等'**
  String get shareToSystemDesc;

  /// No description provided for @copyShareText.
  ///
  /// In zh, this message translates to:
  /// **'复制分享文案'**
  String get copyShareText;

  /// No description provided for @openDownload.
  ///
  /// In zh, this message translates to:
  /// **'打开下载页'**
  String get openDownload;

  /// No description provided for @shareTextCopied.
  ///
  /// In zh, this message translates to:
  /// **'分享文案已复制，可粘贴发送给好友'**
  String get shareTextCopied;

  /// No description provided for @shareText.
  ///
  /// In zh, this message translates to:
  /// **'APRSlocus · 业余无线电 APRS 定位追踪与地图 📡 实时台站追踪、消息收发、信标上报，Android / Windows 全平台可用。 官网：https://aprslocus.theez.top/ 下载：https://github.com/dariondong/APRSLocus/releases'**
  String get shareText;

  /// No description provided for @enterCallsign.
  ///
  /// In zh, this message translates to:
  /// **'请输入你的呼号'**
  String get enterCallsign;

  /// No description provided for @enterValidCall.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效呼号'**
  String get enterValidCall;

  /// No description provided for @stationSettings2.
  ///
  /// In zh, this message translates to:
  /// **'电台设置'**
  String get stationSettings2;

  /// No description provided for @beaconSettings.
  ///
  /// In zh, this message translates to:
  /// **'定位上报'**
  String get beaconSettings;

  /// No description provided for @displaySettings2.
  ///
  /// In zh, this message translates to:
  /// **'显示设置'**
  String get displaySettings2;

  /// No description provided for @chatSettings2.
  ///
  /// In zh, this message translates to:
  /// **'聊天设置'**
  String get chatSettings2;

  /// No description provided for @dataSettings2.
  ///
  /// In zh, this message translates to:
  /// **'数据设置'**
  String get dataSettings2;

  /// No description provided for @advancedSettings2.
  ///
  /// In zh, this message translates to:
  /// **'高级设置'**
  String get advancedSettings2;

  /// No description provided for @connectionSettings2.
  ///
  /// In zh, this message translates to:
  /// **'服务器'**
  String get connectionSettings2;

  /// No description provided for @myCallsign.
  ///
  /// In zh, this message translates to:
  /// **'我的呼号'**
  String get myCallsign;

  /// No description provided for @beaconEnabled.
  ///
  /// In zh, this message translates to:
  /// **'自动上报'**
  String get beaconEnabled;

  /// No description provided for @smartBeacon.
  ///
  /// In zh, this message translates to:
  /// **'智能信标(按速度分档)'**
  String get smartBeacon;

  /// No description provided for @packetConsole.
  ///
  /// In zh, this message translates to:
  /// **'数据包控制台'**
  String get packetConsole;

  /// No description provided for @rawMode.
  ///
  /// In zh, this message translates to:
  /// **'原始模式'**
  String get rawMode;

  /// No description provided for @parsedMode.
  ///
  /// In zh, this message translates to:
  /// **'解析模式'**
  String get parsedMode;

  /// No description provided for @position.
  ///
  /// In zh, this message translates to:
  /// **'位置'**
  String get position;

  /// No description provided for @statusType.
  ///
  /// In zh, this message translates to:
  /// **'状态'**
  String get statusType;

  /// No description provided for @objectType.
  ///
  /// In zh, this message translates to:
  /// **'对象'**
  String get objectType;

  /// No description provided for @packetStats.
  ///
  /// In zh, this message translates to:
  /// **'收 {rx} · 发 {tx} · {ppm}/分'**
  String packetStats(Object ppm, Object rx, Object tx);

  /// No description provided for @searchPacket.
  ///
  /// In zh, this message translates to:
  /// **'搜索呼号、目的地或原始内容…'**
  String get searchPacket;

  /// No description provided for @noMatchingPackets.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的数据包'**
  String get noMatchingPackets;

  /// No description provided for @inject.
  ///
  /// In zh, this message translates to:
  /// **'注入'**
  String get inject;

  /// No description provided for @manualInject.
  ///
  /// In zh, this message translates to:
  /// **'手动注入 APRS 数据包'**
  String get manualInject;

  /// No description provided for @injected.
  ///
  /// In zh, this message translates to:
  /// **'已注入数据包'**
  String get injected;

  /// No description provided for @clearedPackets.
  ///
  /// In zh, this message translates to:
  /// **'已清除数据包'**
  String get clearedPackets;

  /// No description provided for @clearPackets.
  ///
  /// In zh, this message translates to:
  /// **'清除数据包'**
  String get clearPackets;

  /// No description provided for @noPositionInfo.
  ///
  /// In zh, this message translates to:
  /// **'{call} 暂无位置信息（数据包未含位置）'**
  String noPositionInfo(Object call);

  /// No description provided for @copiedPacket.
  ///
  /// In zh, this message translates to:
  /// **'已复制数据包'**
  String get copiedPacket;

  /// No description provided for @mapPickMode.
  ///
  /// In zh, this message translates to:
  /// **'地图选点模式'**
  String get mapPickMode;

  /// No description provided for @mapPickDesc.
  ///
  /// In zh, this message translates to:
  /// **'点击地图选择我的位置'**
  String get mapPickDesc;

  /// No description provided for @foundStations.
  ///
  /// In zh, this message translates to:
  /// **'找到 {count} 台匹配「{q}」'**
  String foundStations(Object count, Object q);

  /// No description provided for @tapMapHint.
  ///
  /// In zh, this message translates to:
  /// **'点击地图查看台站 · 双指缩放'**
  String get tapMapHint;

  /// No description provided for @myLocationPanel.
  ///
  /// In zh, this message translates to:
  /// **'我的位置 · {call}'**
  String myLocationPanel(Object call);

  /// No description provided for @speedLabel.
  ///
  /// In zh, this message translates to:
  /// **'速度'**
  String get speedLabel;

  /// No description provided for @courseLabel.
  ///
  /// In zh, this message translates to:
  /// **'航向'**
  String get courseLabel;

  /// No description provided for @telemetryTitle.
  ///
  /// In zh, this message translates to:
  /// **'速度 / 高度变化'**
  String get telemetryTitle;

  /// No description provided for @range10m.
  ///
  /// In zh, this message translates to:
  /// **'10 分钟'**
  String get range10m;

  /// No description provided for @range30m.
  ///
  /// In zh, this message translates to:
  /// **'30 分钟'**
  String get range30m;

  /// No description provided for @range1h.
  ///
  /// In zh, this message translates to:
  /// **'1 小时'**
  String get range1h;

  /// No description provided for @range3h.
  ///
  /// In zh, this message translates to:
  /// **'3 小时'**
  String get range3h;

  /// No description provided for @rangeAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get rangeAll;

  /// No description provided for @beaconIntervalLabel.
  ///
  /// In zh, this message translates to:
  /// **'上报间隔'**
  String get beaconIntervalLabel;

  /// No description provided for @beaconsSentLabel.
  ///
  /// In zh, this message translates to:
  /// **'已上报'**
  String get beaconsSentLabel;

  /// No description provided for @nextBeaconLabel.
  ///
  /// In zh, this message translates to:
  /// **'下次上报'**
  String get nextBeaconLabel;

  /// No description provided for @positionBeacon.
  ///
  /// In zh, this message translates to:
  /// **'位置信标 · 网格 {grid}'**
  String positionBeacon(Object grid);

  /// No description provided for @manualBeacon.
  ///
  /// In zh, this message translates to:
  /// **'手动上报'**
  String get manualBeacon;

  /// No description provided for @mapPickNow.
  ///
  /// In zh, this message translates to:
  /// **'地图选点'**
  String get mapPickNow;

  /// No description provided for @pickedCoord.
  ///
  /// In zh, this message translates to:
  /// **'已在地图选点 · {lat}, {lng} · 网格 {grid}'**
  String pickedCoord(Object grid, Object lat, Object lng);

  /// No description provided for @onlineCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 在线'**
  String onlineCount(Object count);

  /// No description provided for @movingCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 移动'**
  String movingCount(Object count);

  /// No description provided for @stationCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 台站'**
  String stationCount(Object count);

  /// No description provided for @locateMe.
  ///
  /// In zh, this message translates to:
  /// **'定位'**
  String get locateMe;

  /// No description provided for @layerFilter.
  ///
  /// In zh, this message translates to:
  /// **'图层筛选'**
  String get layerFilter;

  /// No description provided for @showAll.
  ///
  /// In zh, this message translates to:
  /// **'全部显示'**
  String get showAll;

  /// No description provided for @otherType.
  ///
  /// In zh, this message translates to:
  /// **'其他'**
  String get otherType;

  /// No description provided for @zoomLevel.
  ///
  /// In zh, this message translates to:
  /// **'缩放 {z}'**
  String zoomLevel(Object z);

  /// No description provided for @datumGcj.
  ///
  /// In zh, this message translates to:
  /// **'GCJ-02'**
  String get datumGcj;

  /// No description provided for @datumWgs.
  ///
  /// In zh, this message translates to:
  /// **'WGS-84'**
  String get datumWgs;

  /// No description provided for @distKm.
  ///
  /// In zh, this message translates to:
  /// **'距离 {d}km'**
  String distKm(Object d);

  /// No description provided for @noStationInView.
  ///
  /// In zh, this message translates to:
  /// **'该区域暂无台站 · 点击显示全部'**
  String get noStationInView;

  /// No description provided for @noStationHelp.
  ///
  /// In zh, this message translates to:
  /// **'该区域暂无台站 · 点击查看帮助'**
  String get noStationHelp;

  /// No description provided for @mapHelpTitle.
  ///
  /// In zh, this message translates to:
  /// **'地图帮助'**
  String get mapHelpTitle;

  /// No description provided for @mapHelpIntro.
  ///
  /// In zh, this message translates to:
  /// **'当前视野内没有台站。可能原因：未连接 APRS-IS、接收范围较小或附近暂无活跃台站。'**
  String get mapHelpIntro;

  /// No description provided for @mapHelpMove.
  ///
  /// In zh, this message translates to:
  /// **'拖动 / 缩放：单指拖动地图，双指或滚轮缩放'**
  String get mapHelpMove;

  /// No description provided for @mapHelpStation.
  ///
  /// In zh, this message translates to:
  /// **'查看台站：点击标记选中并居中，双击打开详情'**
  String get mapHelpStation;

  /// No description provided for @mapHelpLayer.
  ///
  /// In zh, this message translates to:
  /// **'图层与底图：右上角按钮筛选台站类型、切换地图样式'**
  String get mapHelpLayer;

  /// No description provided for @mapHelpLocate.
  ///
  /// In zh, this message translates to:
  /// **'定位：点击右下角「定位到我」回到当前位置'**
  String get mapHelpLocate;

  /// No description provided for @mapHelpSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索：顶部搜索框输入呼号可快速定位台站'**
  String get mapHelpSearch;

  /// No description provided for @allChangelog.
  ///
  /// In zh, this message translates to:
  /// **'全部更新日志'**
  String get allChangelog;

  /// No description provided for @tapToView.
  ///
  /// In zh, this message translates to:
  /// **'双击信标查看更多'**
  String get tapToView;

  /// No description provided for @beaconNow.
  ///
  /// In zh, this message translates to:
  /// **'手动上报'**
  String get beaconNow;

  /// No description provided for @meLabel.
  ///
  /// In zh, this message translates to:
  /// **'我'**
  String get meLabel;

  /// No description provided for @mapZoomIn.
  ///
  /// In zh, this message translates to:
  /// **'放大'**
  String get mapZoomIn;

  /// No description provided for @mapZoomOut.
  ///
  /// In zh, this message translates to:
  /// **'缩小'**
  String get mapZoomOut;

  /// No description provided for @mapHome.
  ///
  /// In zh, this message translates to:
  /// **'回到中心'**
  String get mapHome;

  /// No description provided for @mapLocate.
  ///
  /// In zh, this message translates to:
  /// **'定位'**
  String get mapLocate;

  /// No description provided for @mapLayers.
  ///
  /// In zh, this message translates to:
  /// **'图层'**
  String get mapLayers;

  /// No description provided for @featureLiveMap.
  ///
  /// In zh, this message translates to:
  /// **'在线地图'**
  String get featureLiveMap;

  /// No description provided for @featureLiveMapDesc.
  ///
  /// In zh, this message translates to:
  /// **'GCJ-02 坐标，流畅的缩放与拖拽体验'**
  String get featureLiveMapDesc;

  /// No description provided for @featureGps.
  ///
  /// In zh, this message translates to:
  /// **'GPS 定位'**
  String get featureGps;

  /// No description provided for @featureGpsDesc.
  ///
  /// In zh, this message translates to:
  /// **'原生 Android 定位，无需 Google 服务'**
  String get featureGpsDesc;

  /// No description provided for @featureBeacon.
  ///
  /// In zh, this message translates to:
  /// **'信标发送'**
  String get featureBeacon;

  /// No description provided for @featureBeaconDesc.
  ///
  /// In zh, this message translates to:
  /// **'自定义内容、频率、符号，支持 APRS 标准格式'**
  String get featureBeaconDesc;

  /// No description provided for @featureMsg.
  ///
  /// In zh, this message translates to:
  /// **'消息收发'**
  String get featureMsg;

  /// No description provided for @featureMsgDesc.
  ///
  /// In zh, this message translates to:
  /// **'瀑布流 + 会话模式，支持中文和自动应答'**
  String get featureMsgDesc;

  /// No description provided for @featureAutoConnect.
  ///
  /// In zh, this message translates to:
  /// **'自动连接'**
  String get featureAutoConnect;

  /// No description provided for @featureAutoConnectDesc.
  ///
  /// In zh, this message translates to:
  /// **'公共服务器自动连接，后台保持在线'**
  String get featureAutoConnectDesc;

  /// No description provided for @featureLayerFilter.
  ///
  /// In zh, this message translates to:
  /// **'图层筛选'**
  String get featureLayerFilter;

  /// No description provided for @featureLayerFilterDesc.
  ///
  /// In zh, this message translates to:
  /// **'按类型筛选：移动、固定、中继、气象、FMO'**
  String get featureLayerFilterDesc;

  /// No description provided for @featureFmo.
  ///
  /// In zh, this message translates to:
  /// **'FMO 台站'**
  String get featureFmo;

  /// No description provided for @featureFmoDesc.
  ///
  /// In zh, this message translates to:
  /// **'自动识别 FMO 数据，显示结构化信息'**
  String get featureFmoDesc;

  /// No description provided for @osFlutter.
  ///
  /// In zh, this message translates to:
  /// **'Flutter'**
  String get osFlutter;

  /// No description provided for @osFlutterDesc.
  ///
  /// In zh, this message translates to:
  /// **'Google 跨平台 UI 框架'**
  String get osFlutterDesc;

  /// No description provided for @osAmap.
  ///
  /// In zh, this message translates to:
  /// **'高德地图'**
  String get osAmap;

  /// No description provided for @osAmapDesc.
  ///
  /// In zh, this message translates to:
  /// **'地图瓦片服务'**
  String get osAmapDesc;

  /// No description provided for @osAprs.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS'**
  String get osAprs;

  /// No description provided for @osAprsDesc.
  ///
  /// In zh, this message translates to:
  /// **'全球 APRS 数据网络'**
  String get osAprsDesc;

  /// No description provided for @osHam.
  ///
  /// In zh, this message translates to:
  /// **'业余无线电'**
  String get osHam;

  /// No description provided for @osHamDesc.
  ///
  /// In zh, this message translates to:
  /// **'所有 APRS 爱好者的贡献'**
  String get osHamDesc;

  /// No description provided for @authorName.
  ///
  /// In zh, this message translates to:
  /// **'Darion'**
  String get authorName;

  /// No description provided for @authorCall.
  ///
  /// In zh, this message translates to:
  /// **'呼号'**
  String get authorCall;

  /// No description provided for @website.
  ///
  /// In zh, this message translates to:
  /// **'网站'**
  String get website;

  /// No description provided for @sponsorAuthor.
  ///
  /// In zh, this message translates to:
  /// **'作者 BG7LZQ'**
  String get sponsorAuthor;

  /// No description provided for @sponsorAuthorItems.
  ///
  /// In zh, this message translates to:
  /// **'利用课余时间开发维护本项目'**
  String get sponsorAuthorItems;

  /// No description provided for @sponsorGroup.
  ///
  /// In zh, this message translates to:
  /// **'STUDENT HAMS 群组'**
  String get sponsorGroup;

  /// No description provided for @sponsorGroupItems.
  ///
  /// In zh, this message translates to:
  /// **'感谢群组的资金赞助支持'**
  String get sponsorGroupItems;

  /// No description provided for @sponsorBgp.
  ///
  /// In zh, this message translates to:
  /// **'BG7PGW'**
  String get sponsorBgp;

  /// No description provided for @sponsorBgpItems.
  ///
  /// In zh, this message translates to:
  /// **'感谢赞助的蜜雪冰城一杯 🧋'**
  String get sponsorBgpItems;

  /// No description provided for @sponsorEvery.
  ///
  /// In zh, this message translates to:
  /// **'每一位支持者'**
  String get sponsorEvery;

  /// No description provided for @sponsorEveryItems.
  ///
  /// In zh, this message translates to:
  /// **'你们的每一份支持都是动力'**
  String get sponsorEveryItems;

  /// No description provided for @donateWechat.
  ///
  /// In zh, this message translates to:
  /// **'微信赞赏'**
  String get donateWechat;

  /// No description provided for @donateWechatDesc.
  ///
  /// In zh, this message translates to:
  /// **'长按保存赞赏码 · 点击放大'**
  String get donateWechatDesc;

  /// No description provided for @donateAlipay.
  ///
  /// In zh, this message translates to:
  /// **'支付宝赞赏'**
  String get donateAlipay;

  /// No description provided for @donateAlipayDesc.
  ///
  /// In zh, this message translates to:
  /// **'联系作者获取赞赏码'**
  String get donateAlipayDesc;

  /// No description provided for @nonprofitNote.
  ///
  /// In zh, this message translates to:
  /// **'本项目为非盈利学习交流项目 赞助仅用于服务器与开发成本'**
  String get nonprofitNote;

  /// No description provided for @myStation.
  ///
  /// In zh, this message translates to:
  /// **'我的电台'**
  String get myStation;

  /// No description provided for @callSsid.
  ///
  /// In zh, this message translates to:
  /// **'呼号 · SSID'**
  String get callSsid;

  /// No description provided for @ssid.
  ///
  /// In zh, this message translates to:
  /// **'SSID'**
  String get ssid;

  /// No description provided for @ssidDesc.
  ///
  /// In zh, this message translates to:
  /// **'SSID 是呼号后缀用于标识设备，如 BG7ABC-9 中的 -9'**
  String get ssidDesc;

  /// No description provided for @callComment.
  ///
  /// In zh, this message translates to:
  /// **'台站备注'**
  String get callComment;

  /// No description provided for @callCommentHint.
  ///
  /// In zh, this message translates to:
  /// **'信标发送时的备注内容'**
  String get callCommentHint;

  /// No description provided for @callSymbol.
  ///
  /// In zh, this message translates to:
  /// **'台站符号'**
  String get callSymbol;

  /// No description provided for @callSymbolDesc.
  ///
  /// In zh, this message translates to:
  /// **'符号随位置信标一起发送'**
  String get callSymbolDesc;

  /// No description provided for @autoReply.
  ///
  /// In zh, this message translates to:
  /// **'自动应答'**
  String get autoReply;

  /// No description provided for @sendBeacon.
  ///
  /// In zh, this message translates to:
  /// **'发送信标'**
  String get sendBeacon;

  /// No description provided for @mapTypeDesc.
  ///
  /// In zh, this message translates to:
  /// **'「地图 2.0（矢量）」使用客户端实时矢量渲染，数据量小、缩放清晰；栅格图源为在线瓦片，画质取决于网络。'**
  String get mapTypeDesc;

  /// No description provided for @offlineLoading.
  ///
  /// In zh, this message translates to:
  /// **'加载中…'**
  String get offlineLoading;

  /// No description provided for @offlineMap.
  ///
  /// In zh, this message translates to:
  /// **'离线地图'**
  String get offlineMap;

  /// No description provided for @offlineMapDesc.
  ///
  /// In zh, this message translates to:
  /// **'把地图瓦片预先下载到本机，没有网络时也能看地图'**
  String get offlineMapDesc;

  /// No description provided for @offlineMapFooter.
  ///
  /// In zh, this message translates to:
  /// **'瓦片只保存在本机，不会上传；不同图源的瓦片分开缓存'**
  String get offlineMapFooter;

  /// No description provided for @offlineRegions.
  ///
  /// In zh, this message translates to:
  /// **'离线区域'**
  String get offlineRegions;

  /// No description provided for @offlineRegionsDesc.
  ///
  /// In zh, this message translates to:
  /// **'已下载的区域可在地图上离线查看'**
  String get offlineRegionsDesc;

  /// No description provided for @offlineNew.
  ///
  /// In zh, this message translates to:
  /// **'新建区域'**
  String get offlineNew;

  /// No description provided for @offlineNoRegions.
  ///
  /// In zh, this message translates to:
  /// **'还没有离线区域'**
  String get offlineNoRegions;

  /// No description provided for @offlineNoRegionsHint.
  ///
  /// In zh, this message translates to:
  /// **'点右上角「新建区域」，把常去的地方下载下来'**
  String get offlineNoRegionsHint;

  /// No description provided for @offlineCacheUsage.
  ///
  /// In zh, this message translates to:
  /// **'瓦片缓存'**
  String get offlineCacheUsage;

  /// No description provided for @offlineCacheUsageDesc.
  ///
  /// In zh, this message translates to:
  /// **'浏览地图时自动缓存，也可手动下载区域'**
  String get offlineCacheUsageDesc;

  /// No description provided for @offlineClearCache.
  ///
  /// In zh, this message translates to:
  /// **'清除全部瓦片缓存'**
  String get offlineClearCache;

  /// No description provided for @offlineClearCacheConfirm.
  ///
  /// In zh, this message translates to:
  /// **'清除全部已下载的地图瓦片？'**
  String get offlineClearCacheConfirm;

  /// No description provided for @offlineClearCacheConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'已下载的瓦片会被删除，区域记录会保留（需要重新下载才能离线查看）。'**
  String get offlineClearCacheConfirmBody;

  /// No description provided for @offlineAreaHint.
  ///
  /// In zh, this message translates to:
  /// **'当前画面范围就是下载范围'**
  String get offlineAreaHint;

  /// No description provided for @offlineSource.
  ///
  /// In zh, this message translates to:
  /// **'图源'**
  String get offlineSource;

  /// No description provided for @offlineName.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get offlineName;

  /// No description provided for @offlineNameHint.
  ///
  /// In zh, this message translates to:
  /// **'例如：家附近'**
  String get offlineNameHint;

  /// No description provided for @offlineStartDownload.
  ///
  /// In zh, this message translates to:
  /// **'开始下载'**
  String get offlineStartDownload;

  /// No description provided for @offlineStatusPending.
  ///
  /// In zh, this message translates to:
  /// **'等待下载'**
  String get offlineStatusPending;

  /// No description provided for @offlineStatusRunning.
  ///
  /// In zh, this message translates to:
  /// **'下载中'**
  String get offlineStatusRunning;

  /// No description provided for @offlineStatusPaused.
  ///
  /// In zh, this message translates to:
  /// **'已暂停'**
  String get offlineStatusPaused;

  /// No description provided for @offlineStatusDone.
  ///
  /// In zh, this message translates to:
  /// **'已完成'**
  String get offlineStatusDone;

  /// No description provided for @offlineStatusCanceled.
  ///
  /// In zh, this message translates to:
  /// **'已取消'**
  String get offlineStatusCanceled;

  /// No description provided for @offlineStatusFailed.
  ///
  /// In zh, this message translates to:
  /// **'下载失败'**
  String get offlineStatusFailed;

  /// No description provided for @offlinePause.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get offlinePause;

  /// No description provided for @offlineResume.
  ///
  /// In zh, this message translates to:
  /// **'继续'**
  String get offlineResume;

  /// No description provided for @offlineCancelDownload.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get offlineCancelDownload;

  /// No description provided for @offlineDeleteKeepTiles.
  ///
  /// In zh, this message translates to:
  /// **'仅删除记录（保留已下载瓦片）'**
  String get offlineDeleteKeepTiles;

  /// No description provided for @offlineDeleteWithTiles.
  ///
  /// In zh, this message translates to:
  /// **'删除记录并删除瓦片'**
  String get offlineDeleteWithTiles;

  /// No description provided for @offlineDownloadBusy.
  ///
  /// In zh, this message translates to:
  /// **'已有下载任务在进行，请先等待或取消'**
  String get offlineDownloadBusy;

  /// No description provided for @offlineCacheSwitch.
  ///
  /// In zh, this message translates to:
  /// **'缓存地图瓦片'**
  String get offlineCacheSwitch;

  /// No description provided for @offlineCacheSwitchDesc.
  ///
  /// In zh, this message translates to:
  /// **'浏览地图时把瓦片存到本机，之后可离线查看'**
  String get offlineCacheSwitchDesc;

  /// No description provided for @offlineOnlySwitch.
  ///
  /// In zh, this message translates to:
  /// **'仅使用离线瓦片'**
  String get offlineOnlySwitch;

  /// No description provided for @offlineOnlySwitchDesc.
  ///
  /// In zh, this message translates to:
  /// **'不再从网络加载瓦片，只用已下载/已缓存的图（省流量）'**
  String get offlineOnlySwitchDesc;

  /// No description provided for @offlineCacheDisabled.
  ///
  /// In zh, this message translates to:
  /// **'瓦片缓存不可用（当前平台不支持）'**
  String get offlineCacheDisabled;

  /// No description provided for @offlineSwitchFirst.
  ///
  /// In zh, this message translates to:
  /// **'请先打开「缓存地图瓦片」'**
  String get offlineSwitchFirst;

  /// No description provided for @offlineOnlyWarn.
  ///
  /// In zh, this message translates to:
  /// **'已开启「仅使用离线瓦片」，地图可能显示不全'**
  String get offlineOnlyWarn;

  /// No description provided for @offlineTilesDownloaded.
  ///
  /// In zh, this message translates to:
  /// **'已下载 {n} 张瓦片'**
  String offlineTilesDownloaded(String n);

  /// No description provided for @offlineZoomLevels.
  ///
  /// In zh, this message translates to:
  /// **'{min}–{max} 级'**
  String offlineZoomLevels(String min, String max);

  /// No description provided for @offlineEstimate.
  ///
  /// In zh, this message translates to:
  /// **'约 {tiles} 张瓦片 · 约 {size}'**
  String offlineEstimate(String tiles, String size);

  /// No description provided for @offlineTooManyTiles.
  ///
  /// In zh, this message translates to:
  /// **'范围太大（约 {tiles} 张瓦片），请缩小范围或降低最大层级'**
  String offlineTooManyTiles(String tiles);

  /// No description provided for @offlineDeleteRegionConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除离线区域「{name}」？'**
  String offlineDeleteRegionConfirm(String name);

  /// No description provided for @offlineDeleteTileCount.
  ///
  /// In zh, this message translates to:
  /// **'将删除约 {n} 张瓦片'**
  String offlineDeleteTileCount(String n);

  /// No description provided for @offlineDeletingTiles.
  ///
  /// In zh, this message translates to:
  /// **'正在删除 {done}/{total}'**
  String offlineDeletingTiles(String done, String total);

  /// No description provided for @offlineFailedCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 张失败'**
  String offlineFailedCount(String n);

  /// No description provided for @offlineTileProgress.
  ///
  /// In zh, this message translates to:
  /// **'{done}/{total} 张'**
  String offlineTileProgress(String done, String total);

  /// No description provided for @msgHistory.
  ///
  /// In zh, this message translates to:
  /// **'消息记录'**
  String get msgHistory;

  /// No description provided for @statistics.
  ///
  /// In zh, this message translates to:
  /// **'统计'**
  String get statistics;

  /// No description provided for @clearData.
  ///
  /// In zh, this message translates to:
  /// **'清除数据'**
  String get clearData;

  /// No description provided for @favorites.
  ///
  /// In zh, this message translates to:
  /// **'收藏/手动'**
  String get favorites;

  /// No description provided for @favoriteStations.
  ///
  /// In zh, this message translates to:
  /// **'收藏台站'**
  String get favoriteStations;

  /// No description provided for @manualStations.
  ///
  /// In zh, this message translates to:
  /// **'手动台站'**
  String get manualStations;

  /// No description provided for @wgs84.
  ///
  /// In zh, this message translates to:
  /// **'WGS-84'**
  String get wgs84;

  /// No description provided for @gcj02.
  ///
  /// In zh, this message translates to:
  /// **'GCJ-02'**
  String get gcj02;

  /// No description provided for @onlyWgs84.
  ///
  /// In zh, this message translates to:
  /// **'仅标准 WGS-84'**
  String get onlyWgs84;

  /// No description provided for @contactList.
  ///
  /// In zh, this message translates to:
  /// **'联系人'**
  String get contactList;

  /// No description provided for @contactDesc.
  ///
  /// In zh, this message translates to:
  /// **'消息/联系人相关的过滤规则'**
  String get contactDesc;

  /// No description provided for @dataClearDesc.
  ///
  /// In zh, this message translates to:
  /// **'清除消息、数据包、台站等本地数据'**
  String get dataClearDesc;

  /// No description provided for @advancedDesc.
  ///
  /// In zh, this message translates to:
  /// **'实验室与开发者工具'**
  String get advancedDesc;

  /// No description provided for @labDesc.
  ///
  /// In zh, this message translates to:
  /// **'实验室功能仍在测试中，可能影响使用体验。默认锁定竖屏，开启后支持横屏。'**
  String get labDesc;

  /// No description provided for @systemLog.
  ///
  /// In zh, this message translates to:
  /// **'系统日志'**
  String get systemLog;

  /// No description provided for @devDesc.
  ///
  /// In zh, this message translates to:
  /// **'开发者调试工具'**
  String get devDesc;

  /// No description provided for @simData.
  ///
  /// In zh, this message translates to:
  /// **'启用模拟数据（演示台站/数据包）'**
  String get simData;

  /// No description provided for @rxTx.
  ///
  /// In zh, this message translates to:
  /// **'收包 / 发包'**
  String get rxTx;

  /// No description provided for @stationCount2.
  ///
  /// In zh, this message translates to:
  /// **'台站数量'**
  String get stationCount2;

  /// No description provided for @appInfo.
  ///
  /// In zh, this message translates to:
  /// **'应用信息'**
  String get appInfo;

  /// No description provided for @clearMessages.
  ///
  /// In zh, this message translates to:
  /// **'清空全部聊天记录'**
  String get clearMessages;

  /// No description provided for @clearPackets2.
  ///
  /// In zh, this message translates to:
  /// **'清除数据包'**
  String get clearPackets2;

  /// No description provided for @clearStations.
  ///
  /// In zh, this message translates to:
  /// **'清除台站列表'**
  String get clearStations;

  /// No description provided for @stationListDesc.
  ///
  /// In zh, this message translates to:
  /// **'收到的台站与它们的轨迹，保存在本机'**
  String get stationListDesc;

  /// No description provided for @clearStationsConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定清除全部台站（{n} 个）？不可恢复，消息 / 日志 / 数据包不受影响。'**
  String clearStationsConfirm(String n);

  /// No description provided for @stationsCleared.
  ///
  /// In zh, this message translates to:
  /// **'已清除台站列表'**
  String get stationsCleared;

  /// No description provided for @clearCache.
  ///
  /// In zh, this message translates to:
  /// **'清除缓存'**
  String get clearCache;

  /// No description provided for @resetAll.
  ///
  /// In zh, this message translates to:
  /// **'重置全部设置'**
  String get resetAll;

  /// No description provided for @resetAllDesc.
  ///
  /// In zh, this message translates to:
  /// **'恢复出厂设置'**
  String get resetAllDesc;

  /// No description provided for @dataPersistence.
  ///
  /// In zh, this message translates to:
  /// **'台站持久化'**
  String get dataPersistence;

  /// No description provided for @autoSaveStations.
  ///
  /// In zh, this message translates to:
  /// **'自动保存台站数据'**
  String get autoSaveStations;

  /// No description provided for @gridFormat.
  ///
  /// In zh, this message translates to:
  /// **'网格格式'**
  String get gridFormat;

  /// No description provided for @coordsFormat.
  ///
  /// In zh, this message translates to:
  /// **'坐标格式'**
  String get coordsFormat;

  /// No description provided for @appVersion.
  ///
  /// In zh, this message translates to:
  /// **'版本'**
  String get appVersion;

  /// No description provided for @appVersionDesc.
  ///
  /// In zh, this message translates to:
  /// **'当前应用版本'**
  String get appVersionDesc;

  /// No description provided for @stationDetail.
  ///
  /// In zh, this message translates to:
  /// **'台站详情'**
  String get stationDetail;

  /// No description provided for @backToTop.
  ///
  /// In zh, this message translates to:
  /// **'回到顶部'**
  String get backToTop;

  /// No description provided for @installApk.
  ///
  /// In zh, this message translates to:
  /// **'安装 APRSlocus'**
  String get installApk;

  /// No description provided for @install.
  ///
  /// In zh, this message translates to:
  /// **'安装'**
  String get install;

  /// No description provided for @cancelInstall.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get cancelInstall;

  /// No description provided for @openFolder.
  ///
  /// In zh, this message translates to:
  /// **'打开目录'**
  String get openFolder;

  /// No description provided for @browse.
  ///
  /// In zh, this message translates to:
  /// **'浏览'**
  String get browse;

  /// No description provided for @downloadUpdate.
  ///
  /// In zh, this message translates to:
  /// **'下载更新'**
  String get downloadUpdate;

  /// No description provided for @downloadNow.
  ///
  /// In zh, this message translates to:
  /// **'立即下载'**
  String get downloadNow;

  /// No description provided for @downloading.
  ///
  /// In zh, this message translates to:
  /// **'下载中'**
  String get downloading;

  /// No description provided for @downloadProgress.
  ///
  /// In zh, this message translates to:
  /// **'下载中 {p}%'**
  String downloadProgress(Object p);

  /// No description provided for @downloadComplete.
  ///
  /// In zh, this message translates to:
  /// **'下载完成'**
  String get downloadComplete;

  /// No description provided for @downloadFailed.
  ///
  /// In zh, this message translates to:
  /// **'下载失败'**
  String get downloadFailed;

  /// No description provided for @installNow.
  ///
  /// In zh, this message translates to:
  /// **'立即安装'**
  String get installNow;

  /// No description provided for @installComplete.
  ///
  /// In zh, this message translates to:
  /// **'安装完成'**
  String get installComplete;

  /// No description provided for @openInstallDir.
  ///
  /// In zh, this message translates to:
  /// **'打开安装目录'**
  String get openInstallDir;

  /// No description provided for @deletePackage.
  ///
  /// In zh, this message translates to:
  /// **'删除安装包'**
  String get deletePackage;

  /// No description provided for @deletePackageConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除安装包 {file}？'**
  String deletePackageConfirm(Object file);

  /// No description provided for @deleteAllPackages.
  ///
  /// In zh, this message translates to:
  /// **'删除全部安装包'**
  String get deleteAllPackages;

  /// No description provided for @deleteAllPackagesWithCount.
  ///
  /// In zh, this message translates to:
  /// **'删除全部安装包（{count} 个）'**
  String deleteAllPackagesWithCount(Object count);

  /// No description provided for @deleteAllPackagesConfirm.
  ///
  /// In zh, this message translates to:
  /// **'将删除本地已下载的 {count} 个安装包（共 {size}），确定？'**
  String deleteAllPackagesConfirm(Object count, Object size);

  /// No description provided for @historyVersions.
  ///
  /// In zh, this message translates to:
  /// **'历史版本'**
  String get historyVersions;

  /// No description provided for @current.
  ///
  /// In zh, this message translates to:
  /// **'当前'**
  String get current;

  /// No description provided for @newVersion.
  ///
  /// In zh, this message translates to:
  /// **'新版本'**
  String get newVersion;

  /// No description provided for @latestVersion.
  ///
  /// In zh, this message translates to:
  /// **'当前已是最新版本'**
  String get latestVersion;

  /// No description provided for @currentVersion.
  ///
  /// In zh, this message translates to:
  /// **'APRSlocus 当前版本'**
  String get currentVersion;

  /// No description provided for @checking.
  ///
  /// In zh, this message translates to:
  /// **'正在检查新版本…'**
  String get checking;

  /// No description provided for @checkingGitCode.
  ///
  /// In zh, this message translates to:
  /// **'检查 GitCode 仓库'**
  String get checkingGitCode;

  /// No description provided for @updateFailed.
  ///
  /// In zh, this message translates to:
  /// **'检查更新失败'**
  String get updateFailed;

  /// No description provided for @noUpdateFound.
  ///
  /// In zh, this message translates to:
  /// **'当前已是最新版本'**
  String get noUpdateFound;

  /// No description provided for @newVersionFound.
  ///
  /// In zh, this message translates to:
  /// **'发现新版本'**
  String get newVersionFound;

  /// No description provided for @downloadAgain.
  ///
  /// In zh, this message translates to:
  /// **'重新下载安装包'**
  String get downloadAgain;

  /// No description provided for @openDownloads.
  ///
  /// In zh, this message translates to:
  /// **'打开下载目录'**
  String get openDownloads;

  /// No description provided for @releaseNotes.
  ///
  /// In zh, this message translates to:
  /// **'更新日志'**
  String get releaseNotes;

  /// No description provided for @currentVsRepo.
  ///
  /// In zh, this message translates to:
  /// **'本地 v{local} · 仓库最新 v{remote}'**
  String currentVsRepo(Object local, Object remote);

  /// No description provided for @installSize.
  ///
  /// In zh, this message translates to:
  /// **'{os} 安装包大小：{size}'**
  String installSize(Object os, Object size);

  /// No description provided for @alreadyDownloaded.
  ///
  /// In zh, this message translates to:
  /// **'安装包已下载'**
  String get alreadyDownloaded;

  /// No description provided for @downloadReady.
  ///
  /// In zh, this message translates to:
  /// **'下载一份安装包'**
  String get downloadReady;

  /// No description provided for @appInstallDir.
  ///
  /// In zh, this message translates to:
  /// **'安装目录'**
  String get appInstallDir;

  /// No description provided for @runInstaller.
  ///
  /// In zh, this message translates to:
  /// **'运行安装程序'**
  String get runInstaller;

  /// No description provided for @downloadUpdateTip.
  ///
  /// In zh, this message translates to:
  /// **'下载更新并自动打开'**
  String get downloadUpdateTip;

  /// No description provided for @openDownloadFolder.
  ///
  /// In zh, this message translates to:
  /// **'打开下载目录'**
  String get openDownloadFolder;

  /// No description provided for @groupBubble.
  ///
  /// In zh, this message translates to:
  /// **'群·{name}'**
  String groupBubble(String name);

  /// No description provided for @groupInviteTitle.
  ///
  /// In zh, this message translates to:
  /// **'群组邀请'**
  String get groupInviteTitle;

  /// No description provided for @groupInviteFrom.
  ///
  /// In zh, this message translates to:
  /// **'{from} 邀请你加入群组'**
  String groupInviteFrom(String from);

  /// No description provided for @groupNameValue.
  ///
  /// In zh, this message translates to:
  /// **'群名：{name}'**
  String groupNameValue(String name);

  /// No description provided for @groupCallsignValue.
  ///
  /// In zh, this message translates to:
  /// **'群呼号：{call}'**
  String groupCallsignValue(String call);

  /// No description provided for @groupInviteAccepted.
  ///
  /// In zh, this message translates to:
  /// **'已接受邀请，加入 {name}'**
  String groupInviteAccepted(String name);

  /// No description provided for @accept.
  ///
  /// In zh, this message translates to:
  /// **'接受'**
  String get accept;

  /// No description provided for @groupInviteRejected.
  ///
  /// In zh, this message translates to:
  /// **'已拒绝 {name} 的邀请'**
  String groupInviteRejected(String name);

  /// No description provided for @reject.
  ///
  /// In zh, this message translates to:
  /// **'拒绝'**
  String get reject;

  /// No description provided for @appTagline.
  ///
  /// In zh, this message translates to:
  /// **'APRS 定位追踪'**
  String get appTagline;

  /// No description provided for @gridValue.
  ///
  /// In zh, this message translates to:
  /// **'网格 {grid}'**
  String gridValue(String grid);

  /// No description provided for @packetsPerMinute.
  ///
  /// In zh, this message translates to:
  /// **'{count}/分'**
  String packetsPerMinute(int count);

  /// No description provided for @demo.
  ///
  /// In zh, this message translates to:
  /// **'演示'**
  String get demo;

  /// No description provided for @nextBeaconIn.
  ///
  /// In zh, this message translates to:
  /// **'下次上报 {time}'**
  String nextBeaconIn(String time);

  /// No description provided for @beaconCount.
  ///
  /// In zh, this message translates to:
  /// **'信标 {count} 次'**
  String beaconCount(int count);

  /// No description provided for @beaconSentAprsIs.
  ///
  /// In zh, this message translates to:
  /// **'位置已上报 · 网格 {grid} · 已发往 APRS-IS'**
  String beaconSentAprsIs(String grid);

  /// No description provided for @beaconSentDemo.
  ///
  /// In zh, this message translates to:
  /// **'位置已上报 · 网格 {grid} · 演示'**
  String beaconSentDemo(String grid);

  /// No description provided for @getLocation.
  ///
  /// In zh, this message translates to:
  /// **'获取定位'**
  String get getLocation;

  /// No description provided for @disconnect.
  ///
  /// In zh, this message translates to:
  /// **'断开连接'**
  String get disconnect;

  /// No description provided for @connectAprsIs.
  ///
  /// In zh, this message translates to:
  /// **'连接 APRS-IS'**
  String get connectAprsIs;

  /// No description provided for @packetsReceived.
  ///
  /// In zh, this message translates to:
  /// **'收包'**
  String get packetsReceived;

  /// No description provided for @passcodeUnverified.
  ///
  /// In zh, this message translates to:
  /// **'登录未验证'**
  String get passcodeUnverified;

  /// No description provided for @passcodeWarning.
  ///
  /// In zh, this message translates to:
  /// **'Passcode 或账号口令可能不对，无法正常收发消息'**
  String get passcodeWarning;

  /// No description provided for @goSettings.
  ///
  /// In zh, this message translates to:
  /// **'去设置'**
  String get goSettings;

  /// No description provided for @connectingServer.
  ///
  /// In zh, this message translates to:
  /// **'正在连接服务器…'**
  String get connectingServer;

  /// No description provided for @notConnectedAprsServer.
  ///
  /// In zh, this message translates to:
  /// **'未连接 APRS-IS 服务器'**
  String get notConnectedAprsServer;

  /// No description provided for @connectingToServer.
  ///
  /// In zh, this message translates to:
  /// **'正在连接 {server}:{port}…'**
  String connectingToServer(String server, int port);

  /// No description provided for @connectNearbyDesc.
  ///
  /// In zh, this message translates to:
  /// **'连接后可接收附近台站定位与消息'**
  String get connectNearbyDesc;

  /// No description provided for @connectAction.
  ///
  /// In zh, this message translates to:
  /// **'连接'**
  String get connectAction;

  /// No description provided for @backgroundRunTip.
  ///
  /// In zh, this message translates to:
  /// **'为保证后台持续定位，请在系统设置里允许后台运行、关闭省电优化。'**
  String get backgroundRunTip;

  /// No description provided for @connectedAprsIs.
  ///
  /// In zh, this message translates to:
  /// **'已连接 APRS-IS'**
  String get connectedAprsIs;

  /// No description provided for @reselectPoint.
  ///
  /// In zh, this message translates to:
  /// **'重新选点'**
  String get reselectPoint;

  /// No description provided for @disableClustering.
  ///
  /// In zh, this message translates to:
  /// **'关闭聚合'**
  String get disableClustering;

  /// No description provided for @enableClustering.
  ///
  /// In zh, this message translates to:
  /// **'开启聚合'**
  String get enableClustering;

  /// No description provided for @heatmap.
  ///
  /// In zh, this message translates to:
  /// **'台站热力图'**
  String get heatmap;

  /// No description provided for @heatmapHint.
  ///
  /// In zh, this message translates to:
  /// **'缩小地图后显示台站密度热力图'**
  String get heatmapHint;

  /// No description provided for @groupTracking.
  ///
  /// In zh, this message translates to:
  /// **'群组跟踪'**
  String get groupTracking;

  /// No description provided for @groupTrackingHint.
  ///
  /// In zh, this message translates to:
  /// **'把关心的呼号编成组，在大地图上持续跟踪（车队 / 好友结伴），支持横屏。'**
  String get groupTrackingHint;

  /// No description provided for @newTrackGroup.
  ///
  /// In zh, this message translates to:
  /// **'新建跟踪组'**
  String get newTrackGroup;

  /// No description provided for @trackGroupNameHint.
  ///
  /// In zh, this message translates to:
  /// **'组名，如：周末骑行'**
  String get trackGroupNameHint;

  /// No description provided for @editTrackGroup.
  ///
  /// In zh, this message translates to:
  /// **'编辑跟踪组'**
  String get editTrackGroup;

  /// No description provided for @deleteTrackGroup.
  ///
  /// In zh, this message translates to:
  /// **'删除跟踪组'**
  String get deleteTrackGroup;

  /// No description provided for @deleteTrackGroupConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除跟踪组「{name}」吗？'**
  String deleteTrackGroupConfirm(Object name);

  /// No description provided for @pickTrackMembers.
  ///
  /// In zh, this message translates to:
  /// **'选择成员（勾选要跟踪的呼号）'**
  String get pickTrackMembers;

  /// No description provided for @saveAndTrack.
  ///
  /// In zh, this message translates to:
  /// **'保存并跟踪'**
  String get saveAndTrack;

  /// No description provided for @trackGroupsEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'还没有跟踪组，点「新建跟踪组」创建一组要跟踪的呼号。'**
  String get trackGroupsEmptyHint;

  /// No description provided for @trackMemberSub.
  ///
  /// In zh, this message translates to:
  /// **'{type} · {seen}'**
  String trackMemberSub(Object seen, Object type);

  /// No description provided for @trackGroupEmpty.
  ///
  /// In zh, this message translates to:
  /// **'组内成员暂无位置数据（未收到或未上报），点击下方可编辑成员。'**
  String get trackGroupEmpty;

  /// No description provided for @trackActive.
  ///
  /// In zh, this message translates to:
  /// **'在线'**
  String get trackActive;

  /// No description provided for @trackWaitingPos.
  ///
  /// In zh, this message translates to:
  /// **'等待位置…'**
  String get trackWaitingPos;

  /// No description provided for @offlineShort.
  ///
  /// In zh, this message translates to:
  /// **'离线'**
  String get offlineShort;

  /// No description provided for @stoppedShort.
  ///
  /// In zh, this message translates to:
  /// **'静止'**
  String get stoppedShort;

  /// No description provided for @trackHeader.
  ///
  /// In zh, this message translates to:
  /// **'{total} 人 · {online} 在线 · {fixed} 已定位'**
  String trackHeader(Object fixed, Object online, Object total);

  /// No description provided for @groupChatShort.
  ///
  /// In zh, this message translates to:
  /// **'群组'**
  String get groupChatShort;

  /// No description provided for @groupChatTitle.
  ///
  /// In zh, this message translates to:
  /// **'群组 · {name}'**
  String groupChatTitle(Object name);

  /// No description provided for @chatWithTitle.
  ///
  /// In zh, this message translates to:
  /// **'与 {call} 聊天'**
  String chatWithTitle(Object call);

  /// No description provided for @chatToGroupHint.
  ///
  /// In zh, this message translates to:
  /// **'发消息给全群…'**
  String get chatToGroupHint;

  /// No description provided for @chatToHint.
  ///
  /// In zh, this message translates to:
  /// **'发给 {call}…'**
  String chatToHint(Object call);

  /// No description provided for @noMessagesHint.
  ///
  /// In zh, this message translates to:
  /// **'暂无消息，发一条吧'**
  String get noMessagesHint;

  /// No description provided for @trackModeFollow.
  ///
  /// In zh, this message translates to:
  /// **'跟随 {call}'**
  String trackModeFollow(Object call);

  /// No description provided for @trackModeMe.
  ///
  /// In zh, this message translates to:
  /// **'跟随我'**
  String get trackModeMe;

  /// No description provided for @trackModeFitAll.
  ///
  /// In zh, this message translates to:
  /// **'全览保持中'**
  String get trackModeFitAll;

  /// No description provided for @fitAll.
  ///
  /// In zh, this message translates to:
  /// **'全览'**
  String get fitAll;

  /// No description provided for @noStationsYet.
  ///
  /// In zh, this message translates to:
  /// **'暂无台站数据，连接 APRS-IS 后即可选择。'**
  String get noStationsYet;

  /// No description provided for @noPackets.
  ///
  /// In zh, this message translates to:
  /// **'暂无数据包'**
  String get noPackets;

  /// No description provided for @secondsAgo.
  ///
  /// In zh, this message translates to:
  /// **'{count}秒前'**
  String secondsAgo(int count);

  /// No description provided for @minutesAgo.
  ///
  /// In zh, this message translates to:
  /// **'{count}分前'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In zh, this message translates to:
  /// **'{count}小时前'**
  String hoursAgo(int count);

  /// No description provided for @daysAgo.
  ///
  /// In zh, this message translates to:
  /// **'{count}天前'**
  String daysAgo(int count);

  /// No description provided for @copiedCoordsValue.
  ///
  /// In zh, this message translates to:
  /// **'已复制坐标：{coords}'**
  String copiedCoordsValue(String coords);

  /// No description provided for @copiedGridValue.
  ///
  /// In zh, this message translates to:
  /// **'已复制网格：{grid}'**
  String copiedGridValue(String grid);

  /// No description provided for @distanceBearing.
  ///
  /// In zh, this message translates to:
  /// **'距我 {distance}km · 方位 {bearing}°'**
  String distanceBearing(String distance, String bearing);

  /// No description provided for @weatherDataValue.
  ///
  /// In zh, this message translates to:
  /// **'气象数据 · {data}'**
  String weatherDataValue(String data);

  /// No description provided for @symbolLabel.
  ///
  /// In zh, this message translates to:
  /// **'符号'**
  String get symbolLabel;

  /// No description provided for @digipeaterTapHint.
  ///
  /// In zh, this message translates to:
  /// **'点击中继台跳转到对应台站'**
  String get digipeaterTapHint;

  /// No description provided for @copiedFmoInfo.
  ///
  /// In zh, this message translates to:
  /// **'已复制 FMO 信息'**
  String get copiedFmoInfo;

  /// No description provided for @copiedAprslocusInfo.
  ///
  /// In zh, this message translates to:
  /// **'已复制 APRSlocus 信息'**
  String get copiedAprslocusInfo;

  /// No description provided for @trackPoints.
  ///
  /// In zh, this message translates to:
  /// **'轨迹 ({count} 点)'**
  String trackPoints(int count);

  /// No description provided for @sendMessageTo.
  ///
  /// In zh, this message translates to:
  /// **'发消息给 {call}…'**
  String sendMessageTo(String call);

  /// No description provided for @navigationUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'未安装地图应用，且无法打开其他地图应用'**
  String get navigationUnavailable;

  /// No description provided for @stationNoData.
  ///
  /// In zh, this message translates to:
  /// **'台站 {call} 尚未收到数据'**
  String stationNoData(String call);

  /// No description provided for @software.
  ///
  /// In zh, this message translates to:
  /// **'软件'**
  String get software;

  /// No description provided for @close.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get close;

  /// No description provided for @nameLabel.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get nameLabel;

  /// No description provided for @viewSponsorDetails.
  ///
  /// In zh, this message translates to:
  /// **'查看作者与赞助详情 →'**
  String get viewSponsorDetails;

  /// No description provided for @thanks.
  ///
  /// In zh, this message translates to:
  /// **'感谢'**
  String get thanks;

  /// No description provided for @usageNotice.
  ///
  /// In zh, this message translates to:
  /// **'本软件仅供业余无线电爱好者学习交流使用 请遵守当地无线电管理法规'**
  String get usageNotice;

  /// No description provided for @licenseNotice.
  ///
  /// In zh, this message translates to:
  /// **'GNU GPL v3 开源协议 · Copyright © BG7LZQ'**
  String get licenseNotice;

  /// No description provided for @appInfoText.
  ///
  /// In zh, this message translates to:
  /// **'APRSlocus v{version} 作者: BG7LZQ (Darion) 网站: Theez.top'**
  String appInfoText(String version);

  /// No description provided for @eggBg7lzq.
  ///
  /// In zh, this message translates to:
  /// **'哎呦你干嘛~'**
  String get eggBg7lzq;

  /// No description provided for @eggCuriosityWorld.
  ///
  /// In zh, this message translates to:
  /// **'请保持你的好奇心探索世界。'**
  String get eggCuriosityWorld;

  /// No description provided for @eggBg7pgw.
  ///
  /// In zh, this message translates to:
  /// **'闹呢？'**
  String get eggBg7pgw;

  /// No description provided for @eggBg7lmw.
  ///
  /// In zh, this message translates to:
  /// **'默不作声...'**
  String get eggBg7lmw;

  /// No description provided for @eggBg7osl.
  ///
  /// In zh, this message translates to:
  /// **'你的胆子肥嘟嘟的'**
  String get eggBg7osl;

  /// No description provided for @manualCallsignHint.
  ///
  /// In zh, this message translates to:
  /// **'手动输入呼号添加'**
  String get manualCallsignHint;

  /// No description provided for @noPacketReceived.
  ///
  /// In zh, this message translates to:
  /// **'未收到数据包'**
  String get noPacketReceived;

  /// No description provided for @feedMode.
  ///
  /// In zh, this message translates to:
  /// **'瀑布流'**
  String get feedMode;

  /// No description provided for @conversationMode.
  ///
  /// In zh, this message translates to:
  /// **'会话'**
  String get conversationMode;

  /// No description provided for @messageFeed.
  ///
  /// In zh, this message translates to:
  /// **'消息瀑布流'**
  String get messageFeed;

  /// No description provided for @messageTotal.
  ///
  /// In zh, this message translates to:
  /// **'共 {count} 条'**
  String messageTotal(int count);

  /// No description provided for @noMessages.
  ///
  /// In zh, this message translates to:
  /// **'暂无消息'**
  String get noMessages;

  /// No description provided for @copiedClipboard.
  ///
  /// In zh, this message translates to:
  /// **'已复制到剪贴板'**
  String get copiedClipboard;

  /// No description provided for @groupShortLabel.
  ///
  /// In zh, this message translates to:
  /// **'群'**
  String get groupShortLabel;

  /// No description provided for @conversations.
  ///
  /// In zh, this message translates to:
  /// **'会话'**
  String get conversations;

  /// No description provided for @noConversations.
  ///
  /// In zh, this message translates to:
  /// **'暂无会话'**
  String get noConversations;

  /// No description provided for @groupNotFound.
  ///
  /// In zh, this message translates to:
  /// **'群组不存在'**
  String get groupNotFound;

  /// No description provided for @invite.
  ///
  /// In zh, this message translates to:
  /// **'邀请'**
  String get invite;

  /// No description provided for @manage.
  ///
  /// In zh, this message translates to:
  /// **'管理'**
  String get manage;

  /// No description provided for @noGroupMessages.
  ///
  /// In zh, this message translates to:
  /// **'群组暂无消息'**
  String get noGroupMessages;

  /// No description provided for @selectConversation.
  ///
  /// In zh, this message translates to:
  /// **'选择会话开始聊天'**
  String get selectConversation;

  /// No description provided for @newConversation.
  ///
  /// In zh, this message translates to:
  /// **'新建会话'**
  String get newConversation;

  /// No description provided for @newConversationDesc.
  ///
  /// In zh, this message translates to:
  /// **'输入呼号开始新的会话'**
  String get newConversationDesc;

  /// No description provided for @callsignExample.
  ///
  /// In zh, this message translates to:
  /// **'呼号，如 BG7ABC'**
  String get callsignExample;

  /// No description provided for @start.
  ///
  /// In zh, this message translates to:
  /// **'开始'**
  String get start;

  /// No description provided for @broadcastMessage.
  ///
  /// In zh, this message translates to:
  /// **'群发消息'**
  String get broadcastMessage;

  /// No description provided for @noStations.
  ///
  /// In zh, this message translates to:
  /// **'暂无台站'**
  String get noStations;

  /// No description provided for @broadcastHint.
  ///
  /// In zh, this message translates to:
  /// **'提示：每条消息会单独发送给每个接收人'**
  String get broadcastHint;

  /// No description provided for @broadcastSent.
  ///
  /// In zh, this message translates to:
  /// **'已群发给 {count} 人'**
  String broadcastSent(int count);

  /// No description provided for @searchCallsign.
  ///
  /// In zh, this message translates to:
  /// **'搜索呼号…'**
  String get searchCallsign;

  /// No description provided for @broadcastContentHint.
  ///
  /// In zh, this message translates to:
  /// **'输入要群发的内容…'**
  String get broadcastContentHint;

  /// No description provided for @groupNameHint.
  ///
  /// In zh, this message translates to:
  /// **'输入群组名称'**
  String get groupNameHint;

  /// No description provided for @create.
  ///
  /// In zh, this message translates to:
  /// **'创建'**
  String get create;

  /// No description provided for @groupCallsignLine.
  ///
  /// In zh, this message translates to:
  /// **'群呼号: {call}'**
  String groupCallsignLine(String call);

  /// No description provided for @noMembers.
  ///
  /// In zh, this message translates to:
  /// **'暂无成员'**
  String get noMembers;

  /// No description provided for @inviteMembersHint.
  ///
  /// In zh, this message translates to:
  /// **'点击下方「邀请成员」添加'**
  String get inviteMembersHint;

  /// No description provided for @remove.
  ///
  /// In zh, this message translates to:
  /// **'移除'**
  String get remove;

  /// No description provided for @inviteMembers.
  ///
  /// In zh, this message translates to:
  /// **'邀请成员'**
  String get inviteMembers;

  /// No description provided for @deleteGroup.
  ///
  /// In zh, this message translates to:
  /// **'删除群组'**
  String get deleteGroup;

  /// No description provided for @deleteGroupConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除「{name}」？此操作不可撤销。'**
  String deleteGroupConfirm(String name);

  /// No description provided for @deleteConversation.
  ///
  /// In zh, this message translates to:
  /// **'删除会话'**
  String get deleteConversation;

  /// No description provided for @deleteConversationConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除与 {call} 的聊天记录吗？该会话将从列表中移除，此操作不可恢复。'**
  String deleteConversationConfirm(Object call);

  /// No description provided for @clearGroupChatConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定清空「{name}」的聊天记录吗？此操作不可恢复。'**
  String clearGroupChatConfirm(Object name);

  /// No description provided for @memberOnlineCount.
  ///
  /// In zh, this message translates to:
  /// **'{members} 名成员 · {online} 在线'**
  String memberOnlineCount(int members, int online);

  /// No description provided for @leaveGroup.
  ///
  /// In zh, this message translates to:
  /// **'退出群组'**
  String get leaveGroup;

  /// No description provided for @leaveGroupConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定退出「{name}」？你将不再收到该群的消息。'**
  String leaveGroupConfirm(String name);

  /// No description provided for @leftGroup.
  ///
  /// In zh, this message translates to:
  /// **'已退出 {name}'**
  String leftGroup(String name);

  /// No description provided for @leave.
  ///
  /// In zh, this message translates to:
  /// **'退出'**
  String get leave;

  /// No description provided for @inviteMembersTo.
  ///
  /// In zh, this message translates to:
  /// **'邀请成员到 {name}'**
  String inviteMembersTo(String name);

  /// No description provided for @manualCallsign.
  ///
  /// In zh, this message translates to:
  /// **'手动输入呼号'**
  String get manualCallsign;

  /// No description provided for @inviteSent.
  ///
  /// In zh, this message translates to:
  /// **'已发送邀请给 {call}'**
  String inviteSent(String call);

  /// No description provided for @noMoreOnlineStations.
  ///
  /// In zh, this message translates to:
  /// **'暂无更多在线台站'**
  String get noMoreOnlineStations;

  /// No description provided for @invited.
  ///
  /// In zh, this message translates to:
  /// **'已邀请'**
  String get invited;

  /// No description provided for @tapToInvite.
  ///
  /// In zh, this message translates to:
  /// **'点击邀请'**
  String get tapToInvite;

  /// No description provided for @done.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get done;

  /// No description provided for @addContact.
  ///
  /// In zh, this message translates to:
  /// **'添加联系人'**
  String get addContact;

  /// No description provided for @addContactDesc.
  ///
  /// In zh, this message translates to:
  /// **'输入呼号手动添加到联系人列表'**
  String get addContactDesc;

  /// No description provided for @contactAdded.
  ///
  /// In zh, this message translates to:
  /// **'已添加联系人 {call}'**
  String contactAdded(String call);

  /// No description provided for @add.
  ///
  /// In zh, this message translates to:
  /// **'添加'**
  String get add;

  /// No description provided for @stationary.
  ///
  /// In zh, this message translates to:
  /// **'静止'**
  String get stationary;

  /// No description provided for @unknown.
  ///
  /// In zh, this message translates to:
  /// **'未知'**
  String get unknown;

  /// No description provided for @none.
  ///
  /// In zh, this message translates to:
  /// **'无'**
  String get none;

  /// No description provided for @manual.
  ///
  /// In zh, this message translates to:
  /// **'手动'**
  String get manual;

  /// No description provided for @management.
  ///
  /// In zh, this message translates to:
  /// **'管理'**
  String get management;

  /// No description provided for @debugLabel.
  ///
  /// In zh, this message translates to:
  /// **'调试'**
  String get debugLabel;

  /// No description provided for @information.
  ///
  /// In zh, this message translates to:
  /// **'信息'**
  String get information;

  /// No description provided for @warning.
  ///
  /// In zh, this message translates to:
  /// **'警告'**
  String get warning;

  /// No description provided for @errorLabel.
  ///
  /// In zh, this message translates to:
  /// **'错误'**
  String get errorLabel;

  /// No description provided for @countTimes.
  ///
  /// In zh, this message translates to:
  /// **'{count} 次'**
  String countTimes(int count);

  /// No description provided for @countItems.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个'**
  String countItems(int count);

  /// No description provided for @countEntries.
  ///
  /// In zh, this message translates to:
  /// **'{count} 条'**
  String countEntries(int count);

  /// No description provided for @aprsSymbolName.
  ///
  /// In zh, this message translates to:
  /// **'{symbol, select, car {汽车} police {警局} person {人} digitalRepeater {数字中继} telephone {电话} dxCluster {DX 集群} hfGateway {HF 网关} smallAircraft {小型飞机} mobileSatellite {移动卫星} disabled {残障} snowmobile {雪地摩托} redCross {红十字} scouts {童子军} house {房屋} redX {红叉} redDot {红点} fire {火警} campground {露营} motorcycle {摩托} train {火车} fileServer {文件服务器} hurricane {飓风} dfTriangle {DF 三角} postOffice {邮局} largeAircraft {大型飞机} weatherStation {气象站} satelliteDish {卫星天线} ambulance {救护车} bicycle {自行车} commandPost {指挥中心} fireStation {消防站} horse {骑马} fireTruck {消防车} glider {滑翔机} hospital {医院} fmoStation {FMO 台站} jeep {吉普} truck {卡车} laptop {笔记本} micERepeater {Mic-E 中继} node {节点} emergencyOps {应急中心} dog {狗} gridSquare {网格} repeaterTower {中继塔} boat {船} truckStop {卡车停靠站} semiTrailer {半挂车} van {面包车} waterStation {供水站} yagi {八木天线屋} shelter {避难所} rv {房车} weatherSymbol {气象台} balloon {气球} bus {公交} shuttle {航天飞机} policeCar {警车} sailboat {帆船} school {学校} lodging {旅馆} hotel {酒店} other {未知}}'**
  String aprsSymbolName(String symbol);

  /// No description provided for @symbolCategoryName.
  ///
  /// In zh, this message translates to:
  /// **'{category, select, vehicles {车辆 / 交通} facilities {建筑 / 设施} weatherNature {气象 / 自然} emergencyRescue {应急救援} airWater {飞行 / 水域} communications {通信 / 其他} other {其他}}'**
  String symbolCategoryName(String category);

  /// No description provided for @countryName.
  ///
  /// In zh, this message translates to:
  /// **'{code, select, CN {中国} KR {韩国} JP {日本} US {美国} CA {加拿大} GB {英国} DE {德国} FR {法国} IT {意大利} ES {西班牙} RU {俄罗斯} AU {澳大利亚} NZ {新西兰} BR {巴西} AR {阿根廷} MX {墨西哥} ZA {南非} IN {印度} TH {泰国} SG {新加坡} MY {马来西亚} ID {印度尼西亚} PH {菲律宾} TW {台湾} HK {香港} MO {澳门} other {未知}}'**
  String countryName(String code);

  /// No description provided for @locationNotFixed.
  ///
  /// In zh, this message translates to:
  /// **'未定位'**
  String get locationNotFixed;

  /// No description provided for @simulatedLocation.
  ///
  /// In zh, this message translates to:
  /// **'模拟位置'**
  String get simulatedLocation;

  /// No description provided for @savedLocation.
  ///
  /// In zh, this message translates to:
  /// **'已保存位置'**
  String get savedLocation;

  /// No description provided for @locationFailed.
  ///
  /// In zh, this message translates to:
  /// **'定位失败'**
  String get locationFailed;

  /// No description provided for @locationStopped.
  ///
  /// In zh, this message translates to:
  /// **'定位已停止'**
  String get locationStopped;

  /// No description provided for @locationFixed.
  ///
  /// In zh, this message translates to:
  /// **'已定位'**
  String get locationFixed;

  /// No description provided for @locationPermission.
  ///
  /// In zh, this message translates to:
  /// **'请授予定位权限…'**
  String get locationPermission;

  /// No description provided for @gpsLocating.
  ///
  /// In zh, this message translates to:
  /// **'GPS 定位中…'**
  String get gpsLocating;

  /// No description provided for @webLocationUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'Web 平台暂不支持自动定位，请手动输入坐标'**
  String get webLocationUnsupported;

  /// No description provided for @locationStreamError.
  ///
  /// In zh, this message translates to:
  /// **'定位流异常：{error}'**
  String locationStreamError(String error);

  /// No description provided for @locationInitError.
  ///
  /// In zh, this message translates to:
  /// **'定位初始化失败：{error}'**
  String locationInitError(String error);

  /// No description provided for @beaconDisabled.
  ///
  /// In zh, this message translates to:
  /// **'已关闭'**
  String get beaconDisabled;

  /// No description provided for @waitingForLocation.
  ///
  /// In zh, this message translates to:
  /// **'等待定位'**
  String get waitingForLocation;

  /// No description provided for @imminent.
  ///
  /// In zh, this message translates to:
  /// **'即将'**
  String get imminent;

  /// No description provided for @connTapToConnect.
  ///
  /// In zh, this message translates to:
  /// **'未连接 · 点击播放按钮连接 APRS-IS'**
  String get connTapToConnect;

  /// No description provided for @connManuallyDisconnected.
  ///
  /// In zh, this message translates to:
  /// **'未连接 · 已手动断开'**
  String get connManuallyDisconnected;

  /// No description provided for @connAutoReconnect.
  ///
  /// In zh, this message translates to:
  /// **'连接已断开 · {seconds}秒后自动重连…'**
  String connAutoReconnect(int seconds);

  /// No description provided for @connConnectingTarget.
  ///
  /// In zh, this message translates to:
  /// **'正在连接 {target}…'**
  String connConnectingTarget(String target);

  /// No description provided for @connOnline.
  ///
  /// In zh, this message translates to:
  /// **'已连接 · {call} 在线'**
  String connOnline(String call);

  /// No description provided for @connRetry.
  ///
  /// In zh, this message translates to:
  /// **'连接失败 · {seconds}s 后重试…'**
  String connRetry(int seconds);

  /// No description provided for @connPositionSent.
  ///
  /// In zh, this message translates to:
  /// **'已连接 · 位置已上报 ({call})'**
  String connPositionSent(String call);

  /// No description provided for @connDemoBeacon.
  ///
  /// In zh, this message translates to:
  /// **'未连接 · 位置已上报（模拟）'**
  String get connDemoBeacon;

  /// No description provided for @connPasscodeInvalid.
  ///
  /// In zh, this message translates to:
  /// **'已连接 · 未验证（Passcode 可能错误）'**
  String get connPasscodeInvalid;

  /// No description provided for @mapTypeAmap.
  ///
  /// In zh, this message translates to:
  /// **'高德地图'**
  String get mapTypeAmap;

  /// No description provided for @mapTypeAmapSatellite.
  ///
  /// In zh, this message translates to:
  /// **'高德卫星'**
  String get mapTypeAmapSatellite;

  /// No description provided for @mapTypeVector.
  ///
  /// In zh, this message translates to:
  /// **'矢量地图'**
  String get mapTypeVector;

  /// No description provided for @amapGroup.
  ///
  /// In zh, this message translates to:
  /// **'国内地图'**
  String get amapGroup;

  /// No description provided for @domesticMaps.
  ///
  /// In zh, this message translates to:
  /// **'国内地图'**
  String get domesticMaps;

  /// No description provided for @internationalMaps.
  ///
  /// In zh, this message translates to:
  /// **'国际地图'**
  String get internationalMaps;

  /// No description provided for @metricUnits.
  ///
  /// In zh, this message translates to:
  /// **'公制 (km/h, m)'**
  String get metricUnits;

  /// No description provided for @coordDisplay.
  ///
  /// In zh, this message translates to:
  /// **'坐标显示'**
  String get coordDisplay;

  /// No description provided for @mapDefaultCoord.
  ///
  /// In zh, this message translates to:
  /// **'北京 · {level}级'**
  String mapDefaultCoord(int level);

  /// No description provided for @secondsValue.
  ///
  /// In zh, this message translates to:
  /// **'{count} 秒'**
  String secondsValue(int count);

  /// No description provided for @stationSettingsDetail.
  ///
  /// In zh, this message translates to:
  /// **'呼号、SSID、符号与备注'**
  String get stationSettingsDetail;

  /// No description provided for @stationIdentity.
  ///
  /// In zh, this message translates to:
  /// **'电台身份'**
  String get stationIdentity;

  /// No description provided for @aprsCallsignHint.
  ///
  /// In zh, this message translates to:
  /// **'APRS 呼号，如 BV2AAA'**
  String get aprsCallsignHint;

  /// No description provided for @displayInfo.
  ///
  /// In zh, this message translates to:
  /// **'显示信息'**
  String get displayInfo;

  /// No description provided for @ssidSuffix.
  ///
  /// In zh, this message translates to:
  /// **'SSID 后缀'**
  String get ssidSuffix;

  /// No description provided for @chooseSsidSuffix.
  ///
  /// In zh, this message translates to:
  /// **'选择 SSID 后缀'**
  String get chooseSsidSuffix;

  /// No description provided for @mySymbol.
  ///
  /// In zh, this message translates to:
  /// **'我的符号'**
  String get mySymbol;

  /// No description provided for @moreSymbols.
  ///
  /// In zh, this message translates to:
  /// **'更多符号'**
  String get moreSymbols;

  /// No description provided for @allAprsSymbols.
  ///
  /// In zh, this message translates to:
  /// **'全部 APRS 符号'**
  String get allAprsSymbols;

  /// No description provided for @beaconSettingsDetail.
  ///
  /// In zh, this message translates to:
  /// **'GPS 来源、信标与手动定位'**
  String get beaconSettingsDetail;

  /// No description provided for @locationSource.
  ///
  /// In zh, this message translates to:
  /// **'定位来源'**
  String get locationSource;

  /// No description provided for @useDeviceLocation.
  ///
  /// In zh, this message translates to:
  /// **'使用设备定位'**
  String get useDeviceLocation;

  /// No description provided for @manualCoordinates.
  ///
  /// In zh, this message translates to:
  /// **'手动输入坐标'**
  String get manualCoordinates;

  /// No description provided for @locationMode.
  ///
  /// In zh, this message translates to:
  /// **'定位模式'**
  String get locationMode;

  /// No description provided for @settingsLocModeSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'选择定位方式'**
  String get settingsLocModeSubtitle;

  /// No description provided for @locModeGps.
  ///
  /// In zh, this message translates to:
  /// **'纯 GPS'**
  String get locModeGps;

  /// No description provided for @locModeGpsDesc.
  ///
  /// In zh, this message translates to:
  /// **'仅卫星定位，更省电'**
  String get locModeGpsDesc;

  /// No description provided for @locModeGpsNetwork.
  ///
  /// In zh, this message translates to:
  /// **'GPS + 网络'**
  String get locModeGpsNetwork;

  /// No description provided for @locModeGpsNetworkDesc.
  ///
  /// In zh, this message translates to:
  /// **'网络仅作兜底（GPS 停更时），粗定位不写轨迹'**
  String get locModeGpsNetworkDesc;

  /// No description provided for @locModeNetwork.
  ///
  /// In zh, this message translates to:
  /// **'纯网络'**
  String get locModeNetwork;

  /// No description provided for @locModeNetworkDesc.
  ///
  /// In zh, this message translates to:
  /// **'仅基站 / Wi-Fi，误差百米级；最省电，适合没有 GPS 的设备'**
  String get locModeNetworkDesc;

  /// No description provided for @locModeNetworkHint.
  ///
  /// In zh, this message translates to:
  /// **'纯网络模式下只有基站 / Wi-Fi 定位：误差常在几百米，且不会写进轨迹与历史。'**
  String get locModeNetworkHint;

  /// No description provided for @beaconingSection.
  ///
  /// In zh, this message translates to:
  /// **'自动上报'**
  String get beaconingSection;

  /// No description provided for @beaconIntervalTip.
  ///
  /// In zh, this message translates to:
  /// **'位置信标的发送间隔，至少 5 秒'**
  String get beaconIntervalTip;

  /// No description provided for @beaconNetInterval.
  ///
  /// In zh, this message translates to:
  /// **'纯网络上报间隔（秒）'**
  String get beaconNetInterval;

  /// No description provided for @beaconNetIntervalTip.
  ///
  /// In zh, this message translates to:
  /// **'纯网络模式用固定间隔；网络定位没有可靠速度，不做智能信标。'**
  String get beaconNetIntervalTip;

  /// No description provided for @beaconContent.
  ///
  /// In zh, this message translates to:
  /// **'信标上报内容'**
  String get beaconContent;

  /// No description provided for @beaconContentDesc.
  ///
  /// In zh, this message translates to:
  /// **'随位置信标一起发送'**
  String get beaconContentDesc;

  /// No description provided for @beaconTripMileage.
  ///
  /// In zh, this message translates to:
  /// **'本次里程'**
  String get beaconTripMileage;

  /// No description provided for @beaconTotalMileage.
  ///
  /// In zh, this message translates to:
  /// **'累计里程'**
  String get beaconTotalMileage;

  /// No description provided for @iosFeatureUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'iOS 不支持经典蓝牙 / USB 串口链路（仅 MFi 认证配件可用），此功能无法开启。'**
  String get iosFeatureUnsupported;

  /// No description provided for @phoneBattery.
  ///
  /// In zh, this message translates to:
  /// **'手机电量'**
  String get phoneBattery;

  /// No description provided for @locationStatus.
  ///
  /// In zh, this message translates to:
  /// **'定位状态'**
  String get locationStatus;

  /// No description provided for @relocate.
  ///
  /// In zh, this message translates to:
  /// **'重新定位'**
  String get relocate;

  /// No description provided for @startGps.
  ///
  /// In zh, this message translates to:
  /// **'开启 GPS 定位'**
  String get startGps;

  /// No description provided for @trackingBeaconing.
  ///
  /// In zh, this message translates to:
  /// **'定位运行中，正在持续上报位置'**
  String get trackingBeaconing;

  /// No description provided for @manualLocation.
  ///
  /// In zh, this message translates to:
  /// **'手动定位'**
  String get manualLocation;

  /// No description provided for @latitudeHint.
  ///
  /// In zh, this message translates to:
  /// **'纬度 39.9042'**
  String get latitudeHint;

  /// No description provided for @longitudeHint.
  ///
  /// In zh, this message translates to:
  /// **'经度 116.4074'**
  String get longitudeHint;

  /// No description provided for @invalidLatLng.
  ///
  /// In zh, this message translates to:
  /// **'请输入有效经纬度'**
  String get invalidLatLng;

  /// No description provided for @myLocationSetGrid.
  ///
  /// In zh, this message translates to:
  /// **'已设置我的位置，网格 {grid}'**
  String myLocationSetGrid(String grid);

  /// No description provided for @applyCoordinates.
  ///
  /// In zh, this message translates to:
  /// **'应用坐标'**
  String get applyCoordinates;

  /// No description provided for @pickOnMap.
  ///
  /// In zh, this message translates to:
  /// **'在地图选点'**
  String get pickOnMap;

  /// No description provided for @manualLocationHelp.
  ///
  /// In zh, this message translates to:
  /// **'无法自动定位时，可手动输入经纬度或用地图选点，用于信标上报与台站距离计算。'**
  String get manualLocationHelp;

  /// No description provided for @passcodeTip.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS 登录验证码，可在线生成；填 -1 表示未验证'**
  String get passcodeTip;

  /// No description provided for @websocketOptional.
  ///
  /// In zh, this message translates to:
  /// **'WebSocket URL（可选）'**
  String get websocketOptional;

  /// No description provided for @configChanged.
  ///
  /// In zh, this message translates to:
  /// **'配置已修改'**
  String get configChanged;

  /// No description provided for @reconnectToApply.
  ///
  /// In zh, this message translates to:
  /// **'重新连接后生效'**
  String get reconnectToApply;

  /// No description provided for @reconnected.
  ///
  /// In zh, this message translates to:
  /// **'已重新连接'**
  String get reconnected;

  /// No description provided for @connectFailedCheckConfig.
  ///
  /// In zh, this message translates to:
  /// **'连接失败，请检查配置'**
  String get connectFailedCheckConfig;

  /// No description provided for @rangeFilterDesc.
  ///
  /// In zh, this message translates to:
  /// **'只接收设定范围内的台站数据包'**
  String get rangeFilterDesc;

  /// No description provided for @filterCenterFollows.
  ///
  /// In zh, this message translates to:
  /// **'过滤中心跟随我的位置'**
  String get filterCenterFollows;

  /// No description provided for @radiusTip.
  ///
  /// In zh, this message translates to:
  /// **'接收半径（km），点“保存并应用”生效'**
  String get radiusTip;

  /// No description provided for @maxStationsTip.
  ///
  /// In zh, this message translates to:
  /// **'内存中保留的最大台站数量（默认不限制，可设更大值）'**
  String get maxStationsTip;

  /// No description provided for @filterSavedRadius.
  ///
  /// In zh, this message translates to:
  /// **'{saved} · 半径 {radius}km'**
  String filterSavedRadius(String saved, int radius);

  /// No description provided for @receiveFilterDesc2.
  ///
  /// In zh, this message translates to:
  /// **'除范围过滤外，按国家/地区分组或精确呼号接收台站'**
  String get receiveFilterDesc2;

  /// No description provided for @receiveCountryDesc.
  ///
  /// In zh, this message translates to:
  /// **'按呼号前缀批量接收某国家/地区全部台站'**
  String get receiveCountryDesc;

  /// No description provided for @noCountriesSelected.
  ///
  /// In zh, this message translates to:
  /// **'未选择国家/地区'**
  String get noCountriesSelected;

  /// No description provided for @receiveOthersDesc.
  ///
  /// In zh, this message translates to:
  /// **'接收不匹配所选国家的特殊呼号台站'**
  String get receiveOthersDesc;

  /// No description provided for @addCountry.
  ///
  /// In zh, this message translates to:
  /// **'添加国家/地区'**
  String get addCountry;

  /// No description provided for @chatSettingsDetail.
  ///
  /// In zh, this message translates to:
  /// **'消息、联系人与聊天数据'**
  String get chatSettingsDetail;

  /// No description provided for @messageCountLabel.
  ///
  /// In zh, this message translates to:
  /// **'消息条数'**
  String get messageCountLabel;

  /// No description provided for @manageContacts.
  ///
  /// In zh, this message translates to:
  /// **'管理联系人'**
  String get manageContacts;

  /// No description provided for @deleteAllChatsConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要删除全部 {count} 条聊天记录吗？此操作不可恢复。'**
  String deleteAllChatsConfirm(int count);

  /// No description provided for @chatCleared.
  ///
  /// In zh, this message translates to:
  /// **'聊天记录已清空'**
  String get chatCleared;

  /// No description provided for @noContacts.
  ///
  /// In zh, this message translates to:
  /// **'暂无联系人'**
  String get noContacts;

  /// No description provided for @addOrFavoriteContact.
  ///
  /// In zh, this message translates to:
  /// **'点击右上角“添加”或在地图上收藏台站'**
  String get addOrFavoriteContact;

  /// No description provided for @movingWithSpeed.
  ///
  /// In zh, this message translates to:
  /// **'移动中 · {speed}'**
  String movingWithSpeed(String speed);

  /// No description provided for @callsignMin3.
  ///
  /// In zh, this message translates to:
  /// **'呼号至少 3 个字符'**
  String get callsignMin3;

  /// No description provided for @deleteContact.
  ///
  /// In zh, this message translates to:
  /// **'删除联系人'**
  String get deleteContact;

  /// No description provided for @deleteContactConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除联系人 {call}？'**
  String deleteContactConfirm(String call);

  /// No description provided for @contactDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除 {call}'**
  String contactDeleted(String call);

  /// No description provided for @dataMaintenance.
  ///
  /// In zh, this message translates to:
  /// **'数据维护'**
  String get dataMaintenance;

  /// No description provided for @clearAllData.
  ///
  /// In zh, this message translates to:
  /// **'清除所有数据'**
  String get clearAllData;

  /// No description provided for @clearAllDataIntro.
  ///
  /// In zh, this message translates to:
  /// **'此操作将删除以下所有本地数据：'**
  String get clearAllDataIntro;

  /// No description provided for @chatHistory.
  ///
  /// In zh, this message translates to:
  /// **'聊天记录'**
  String get chatHistory;

  /// No description provided for @logs.
  ///
  /// In zh, this message translates to:
  /// **'日志'**
  String get logs;

  /// No description provided for @irreversibleKeepSettings.
  ///
  /// In zh, this message translates to:
  /// **'此操作不可恢复，连接设置和呼号不会被删除。'**
  String get irreversibleKeepSettings;

  /// No description provided for @confirmClearAllData.
  ///
  /// In zh, this message translates to:
  /// **'确认清除所有数据'**
  String get confirmClearAllData;

  /// No description provided for @clearAllDataConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要清除全部本地数据吗？此操作不可恢复。'**
  String get clearAllDataConfirm;

  /// No description provided for @allDataCleared.
  ///
  /// In zh, this message translates to:
  /// **'所有数据已清除'**
  String get allDataCleared;

  /// No description provided for @confirmClear.
  ///
  /// In zh, this message translates to:
  /// **'确认清除'**
  String get confirmClear;

  /// No description provided for @allowLandscape.
  ///
  /// In zh, this message translates to:
  /// **'允许手机横屏显示'**
  String get allowLandscape;

  /// No description provided for @packetParseTest.
  ///
  /// In zh, this message translates to:
  /// **'数据包解析测试'**
  String get packetParseTest;

  /// No description provided for @packetParseHint.
  ///
  /// In zh, this message translates to:
  /// **'粘贴原始 APRS 包，如： BV2XYZ>APRS,TCPIP*:!3904.25N/11624.44E>Test station'**
  String get packetParseHint;

  /// No description provided for @parseAndApply.
  ///
  /// In zh, this message translates to:
  /// **'解析并应用'**
  String get parseAndApply;

  /// No description provided for @oobePasscodeMissing.
  ///
  /// In zh, this message translates to:
  /// **'Passcode 未填写'**
  String get oobePasscodeMissing;

  /// No description provided for @oobePasscodeMissingDesc.
  ///
  /// In zh, this message translates to:
  /// **'Passcode 是 APRS-IS 登录验证码，用于识别你的呼号。默认 -1 可连接，但无法正常收发消息；建议到 https://aprs.cool/AprsPG 查询后填写。'**
  String get oobePasscodeMissingDesc;

  /// No description provided for @continueAnyway.
  ///
  /// In zh, this message translates to:
  /// **'仍然继续'**
  String get continueAnyway;

  /// No description provided for @fillPasscode.
  ///
  /// In zh, this message translates to:
  /// **'去填写'**
  String get fillPasscode;

  /// No description provided for @oobeMapFeatureDesc.
  ///
  /// In zh, this message translates to:
  /// **'在线地图瓦片，查看附近 APRS 台站与轨迹'**
  String get oobeMapFeatureDesc;

  /// No description provided for @oobeGpsFeatureDesc.
  ///
  /// In zh, this message translates to:
  /// **'自动获取位置并发送信标到 APRS-IS'**
  String get oobeGpsFeatureDesc;

  /// No description provided for @oobeMsgFeatureDesc.
  ///
  /// In zh, this message translates to:
  /// **'与台站收发消息，支持自动应答'**
  String get oobeMsgFeatureDesc;

  /// No description provided for @oobeIsFeatureDesc.
  ///
  /// In zh, this message translates to:
  /// **'连接公共服务器，接收全球台站数据'**
  String get oobeIsFeatureDesc;

  /// No description provided for @oobeBackgroundTip.
  ///
  /// In zh, this message translates to:
  /// **'提示：为保证后台持续定位上报，请到系统设置中允许 APRSlocus 后台运行、关闭省电优化，并允许自启动。'**
  String get oobeBackgroundTip;

  /// No description provided for @oobeNextSteps.
  ///
  /// In zh, this message translates to:
  /// **'接下来几步完成基础配置，随时可在设置中修改。'**
  String get oobeNextSteps;

  /// No description provided for @ssidDescShort.
  ///
  /// In zh, this message translates to:
  /// **'SSID 是呼号后面的数字标识，如 BG7ABC-9 中的 -9'**
  String get ssidDescShort;

  /// No description provided for @ssidOptional.
  ///
  /// In zh, this message translates to:
  /// **'SSID 后缀（可选）'**
  String get ssidOptional;

  /// No description provided for @noSsid.
  ///
  /// In zh, this message translates to:
  /// **'无后缀（基本呼号）'**
  String get noSsid;

  /// No description provided for @fullCallsign.
  ///
  /// In zh, this message translates to:
  /// **'完整呼号：{call}'**
  String fullCallsign(String call);

  /// No description provided for @passcodeImportant.
  ///
  /// In zh, this message translates to:
  /// **'Passcode 非常重要'**
  String get passcodeImportant;

  /// No description provided for @passcodeImportantDesc.
  ///
  /// In zh, this message translates to:
  /// **'正确的 Passcode 是接收群组消息和发送确认消息的前提。填 -1 虽然可以连接，但无法正常收发消息。'**
  String get passcodeImportantDesc;

  /// No description provided for @lookupPasscode.
  ///
  /// In zh, this message translates to:
  /// **'点击查询你的 Passcode →'**
  String get lookupPasscode;

  /// No description provided for @passcodeLookupHint.
  ///
  /// In zh, this message translates to:
  /// **'输入你的呼号即可获取，例如 BV2AAA'**
  String get passcodeLookupHint;

  /// No description provided for @sendToGroupHint.
  ///
  /// In zh, this message translates to:
  /// **'发到 {group}…'**
  String sendToGroupHint(String group);

  /// No description provided for @sendToCallHint.
  ///
  /// In zh, this message translates to:
  /// **'发给 {call}…'**
  String sendToCallHint(String call);

  /// No description provided for @selectMessageReply.
  ///
  /// In zh, this message translates to:
  /// **'点选消息以回复…'**
  String get selectMessageReply;

  /// No description provided for @broadcastShort.
  ///
  /// In zh, this message translates to:
  /// **'群发'**
  String get broadcastShort;

  /// No description provided for @memberCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个成员'**
  String memberCount(int count);

  /// No description provided for @memberCountTap.
  ///
  /// In zh, this message translates to:
  /// **'{count} 名成员 · 点击查看'**
  String memberCountTap(int count);

  /// No description provided for @stepRecipients.
  ///
  /// In zh, this message translates to:
  /// **'选人'**
  String get stepRecipients;

  /// No description provided for @stepContent.
  ///
  /// In zh, this message translates to:
  /// **'内容'**
  String get stepContent;

  /// No description provided for @selectAllOnline.
  ///
  /// In zh, this message translates to:
  /// **'全选在线'**
  String get selectAllOnline;

  /// No description provided for @clearSelection.
  ///
  /// In zh, this message translates to:
  /// **'取消全选'**
  String get clearSelection;

  /// No description provided for @onlineOnly.
  ///
  /// In zh, this message translates to:
  /// **'仅在线'**
  String get onlineOnly;

  /// No description provided for @noRecipients.
  ///
  /// In zh, this message translates to:
  /// **'未选择接收人'**
  String get noRecipients;

  /// No description provided for @selectedRecipients.
  ///
  /// In zh, this message translates to:
  /// **'已选 {count} 人'**
  String selectedRecipients(int count);

  /// No description provided for @sendRecipientsList.
  ///
  /// In zh, this message translates to:
  /// **'将发送给 {count} 人：{calls}'**
  String sendRecipientsList(int count, String calls);

  /// No description provided for @stepName.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get stepName;

  /// No description provided for @stepMembers.
  ///
  /// In zh, this message translates to:
  /// **'成员'**
  String get stepMembers;

  /// No description provided for @groupChatExplain.
  ///
  /// In zh, this message translates to:
  /// **'群组使用群呼号广播消息，所有成员都能收到。创建后系统会自动生成群呼号并邀请你选择的成员。'**
  String get groupChatExplain;

  /// No description provided for @noMembersSelected.
  ///
  /// In zh, this message translates to:
  /// **'未选择成员'**
  String get noMembersSelected;

  /// No description provided for @memberBlocked.
  ///
  /// In zh, this message translates to:
  /// **'已屏蔽'**
  String get memberBlocked;

  /// No description provided for @memberJoined.
  ///
  /// In zh, this message translates to:
  /// **'已加入'**
  String get memberJoined;

  /// No description provided for @memberPending.
  ///
  /// In zh, this message translates to:
  /// **'待确认'**
  String get memberPending;

  /// No description provided for @memberDeclined.
  ///
  /// In zh, this message translates to:
  /// **'已拒绝'**
  String get memberDeclined;

  /// No description provided for @memberLeft.
  ///
  /// In zh, this message translates to:
  /// **'已退出'**
  String get memberLeft;

  /// No description provided for @memberTimeout.
  ///
  /// In zh, this message translates to:
  /// **'超时'**
  String get memberTimeout;

  /// No description provided for @unblock.
  ///
  /// In zh, this message translates to:
  /// **'解除屏蔽'**
  String get unblock;

  /// No description provided for @block.
  ///
  /// In zh, this message translates to:
  /// **'屏蔽'**
  String get block;

  /// No description provided for @groupOwner.
  ///
  /// In zh, this message translates to:
  /// **'群主'**
  String get groupOwner;

  /// No description provided for @systemMemberJoined.
  ///
  /// In zh, this message translates to:
  /// **'{call} 加入了群组'**
  String systemMemberJoined(String call);

  /// No description provided for @systemMemberLeft.
  ///
  /// In zh, this message translates to:
  /// **'{call} 离开了群组'**
  String systemMemberLeft(String call);

  /// No description provided for @systemInviteDeclined.
  ///
  /// In zh, this message translates to:
  /// **'{call} 拒绝了邀请'**
  String systemInviteDeclined(String call);

  /// No description provided for @copyAllLogs.
  ///
  /// In zh, this message translates to:
  /// **'复制全部日志'**
  String get copyAllLogs;

  /// No description provided for @copiedLogs.
  ///
  /// In zh, this message translates to:
  /// **'已复制 {count} 条日志'**
  String copiedLogs(int count);

  /// No description provided for @clearLogs.
  ///
  /// In zh, this message translates to:
  /// **'清空日志'**
  String get clearLogs;

  /// No description provided for @noLogs.
  ///
  /// In zh, this message translates to:
  /// **'暂无日志'**
  String get noLogs;

  /// No description provided for @supportProject.
  ///
  /// In zh, this message translates to:
  /// **'你们的支持让项目走得更远'**
  String get supportProject;

  /// No description provided for @continuousIteration.
  ///
  /// In zh, this message translates to:
  /// **'持续迭代'**
  String get continuousIteration;

  /// No description provided for @continuousIterationDesc.
  ///
  /// In zh, this message translates to:
  /// **'不断改进 APRSlocus 功能与体验'**
  String get continuousIterationDesc;

  /// No description provided for @sponsorSupport.
  ///
  /// In zh, this message translates to:
  /// **'赞助支持'**
  String get sponsorSupport;

  /// No description provided for @sponsorMethods.
  ///
  /// In zh, this message translates to:
  /// **'赞助方式'**
  String get sponsorMethods;

  /// No description provided for @qrCodeTitle.
  ///
  /// In zh, this message translates to:
  /// **'{title} 赞赏码'**
  String qrCodeTitle(String title);

  /// No description provided for @qrLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'赞赏码图片加载失败'**
  String get qrLoadFailed;

  /// No description provided for @qrSaveWechat.
  ///
  /// In zh, this message translates to:
  /// **'长按图片可保存 · 微信扫一扫赞赏'**
  String get qrSaveWechat;

  /// No description provided for @tapAnywhereClose.
  ///
  /// In zh, this message translates to:
  /// **'点击任意处关闭'**
  String get tapAnywhereClose;

  /// No description provided for @vectorMapLoadFailed.
  ///
  /// In zh, this message translates to:
  /// **'矢量地图加载失败 {error}'**
  String vectorMapLoadFailed(String error);

  /// No description provided for @loadingVectorMap.
  ///
  /// In zh, this message translates to:
  /// **'加载矢量地图…'**
  String get loadingVectorMap;

  /// No description provided for @updateChannel.
  ///
  /// In zh, this message translates to:
  /// **'更新渠道'**
  String get updateChannel;

  /// No description provided for @updateChannelQinglingHint.
  ///
  /// In zh, this message translates to:
  /// **'自建镜像通道（清零）'**
  String get updateChannelQinglingHint;

  /// No description provided for @serverReturned.
  ///
  /// In zh, this message translates to:
  /// **'服务器返回 {code}'**
  String serverReturned(int code);

  /// No description provided for @invalidResponseData.
  ///
  /// In zh, this message translates to:
  /// **'返回数据格式错误'**
  String get invalidResponseData;

  /// No description provided for @noVersionsFound.
  ///
  /// In zh, this message translates to:
  /// **'没有找到任何版本'**
  String get noVersionsFound;

  /// No description provided for @noWindowsInstaller.
  ///
  /// In zh, this message translates to:
  /// **'该版本没有 Windows 安装包'**
  String get noWindowsInstaller;

  /// No description provided for @noApkInstaller.
  ///
  /// In zh, this message translates to:
  /// **'该版本没有 APK 安装包'**
  String get noApkInstaller;

  /// No description provided for @connectingEllipsis.
  ///
  /// In zh, this message translates to:
  /// **'正在连接…'**
  String get connectingEllipsis;

  /// No description provided for @downloadHttpError.
  ///
  /// In zh, this message translates to:
  /// **'下载失败：HTTP {code}'**
  String downloadHttpError(int code);

  /// No description provided for @downloadedBytes.
  ///
  /// In zh, this message translates to:
  /// **'已下载 {received} / {total}'**
  String downloadedBytes(String received, String total);

  /// No description provided for @androidInstallHelp.
  ///
  /// In zh, this message translates to:
  /// **'安装包已下载到：{path} 点击「安装」后按系统提示确认；若提示未知来源，请在系统设置里允许本应用安装。'**
  String androidInstallHelp(String path);

  /// No description provided for @windowsInstallHelp.
  ///
  /// In zh, this message translates to:
  /// **'安装包已保存到： {path} 点击“立即运行”直接启动安装程序；也可以打开所在目录查看文件。'**
  String windowsInstallHelp(String path);

  /// No description provided for @openContainingFolder.
  ///
  /// In zh, this message translates to:
  /// **'打开所在目录'**
  String get openContainingFolder;

  /// No description provided for @runNow.
  ///
  /// In zh, this message translates to:
  /// **'立即运行'**
  String get runNow;

  /// No description provided for @cannotRunInstaller.
  ///
  /// In zh, this message translates to:
  /// **'无法启动安装程序，请到所在目录手动打开'**
  String get cannotRunInstaller;

  /// No description provided for @cannotLaunchInstaller.
  ///
  /// In zh, this message translates to:
  /// **'无法启动安装器，请手动打开安装包'**
  String get cannotLaunchInstaller;

  /// No description provided for @openPackageManually.
  ///
  /// In zh, this message translates to:
  /// **'请在文件管理器中打开安装包'**
  String get openPackageManually;

  /// No description provided for @cannotOpenPackage.
  ///
  /// In zh, this message translates to:
  /// **'无法打开安装包：{error}'**
  String cannotOpenPackage(String error);

  /// No description provided for @installPermissionTitle.
  ///
  /// In zh, this message translates to:
  /// **'需要允许安装应用'**
  String get installPermissionTitle;

  /// No description provided for @installPermissionDesc.
  ///
  /// In zh, this message translates to:
  /// **'检测到系统未允许 APRSlocus 安装应用。 请点击“去设置”，在“安装未知应用”中允许本应用安装应用，然后返回重新安装。'**
  String get installPermissionDesc;

  /// No description provided for @recheck.
  ///
  /// In zh, this message translates to:
  /// **'重新检查'**
  String get recheck;

  /// No description provided for @newVersionTitle.
  ///
  /// In zh, this message translates to:
  /// **'发现新版本 v{version}'**
  String newVersionTitle(String version);

  /// No description provided for @repoLatestTitle.
  ///
  /// In zh, this message translates to:
  /// **'仓库最新版本 v{version}'**
  String repoLatestTitle(String version);

  /// No description provided for @checkingLatest.
  ///
  /// In zh, this message translates to:
  /// **'正在检查最新版本…'**
  String get checkingLatest;

  /// No description provided for @connectingGitCode.
  ///
  /// In zh, this message translates to:
  /// **'连接 GitCode 服务器'**
  String get connectingGitCode;

  /// No description provided for @noReleaseNotes.
  ///
  /// In zh, this message translates to:
  /// **'暂无更新说明'**
  String get noReleaseNotes;

  /// No description provided for @noInstallerHistoryHint.
  ///
  /// In zh, this message translates to:
  /// **'该版本暂无 {platform} 安装包，请到历史版本中选择可下载的版本'**
  String noInstallerHistoryHint(String platform);

  /// No description provided for @latestVersionLabel.
  ///
  /// In zh, this message translates to:
  /// **'最新版本'**
  String get latestVersionLabel;

  /// No description provided for @packageSize.
  ///
  /// In zh, this message translates to:
  /// **'{platform} 安装包大小：{size}'**
  String packageSize(String platform, String size);

  /// No description provided for @updateContents.
  ///
  /// In zh, this message translates to:
  /// **'更新内容'**
  String get updateContents;

  /// No description provided for @redownload.
  ///
  /// In zh, this message translates to:
  /// **'重新下载'**
  String get redownload;

  /// No description provided for @downloadInstaller.
  ///
  /// In zh, this message translates to:
  /// **'下载安装包'**
  String get downloadInstaller;

  /// No description provided for @downloadAndInstall.
  ///
  /// In zh, this message translates to:
  /// **'下载并安装'**
  String get downloadAndInstall;

  /// No description provided for @localPackageExists.
  ///
  /// In zh, this message translates to:
  /// **'本地已有一份安装包'**
  String get localPackageExists;

  /// No description provided for @packageDeleted.
  ///
  /// In zh, this message translates to:
  /// **'安装包已删除'**
  String get packageDeleted;

  /// No description provided for @versionCount.
  ///
  /// In zh, this message translates to:
  /// **'{count} 个'**
  String versionCount(int count);

  /// No description provided for @noInstaller.
  ///
  /// In zh, this message translates to:
  /// **'无安装包'**
  String get noInstaller;

  /// No description provided for @download.
  ///
  /// In zh, this message translates to:
  /// **'下载'**
  String get download;

  /// No description provided for @viewChangelog.
  ///
  /// In zh, this message translates to:
  /// **'查看更新日志'**
  String get viewChangelog;

  /// No description provided for @versionChangelog.
  ///
  /// In zh, this message translates to:
  /// **'v{version} 更新日志'**
  String versionChangelog(String version);

  /// No description provided for @gotIt.
  ///
  /// In zh, this message translates to:
  /// **'知道了'**
  String get gotIt;

  /// No description provided for @leaveAction.
  ///
  /// In zh, this message translates to:
  /// **'退出'**
  String get leaveAction;

  /// No description provided for @localRepoVersion.
  ///
  /// In zh, this message translates to:
  /// **'本地 v{local} · 仓库最新 v{latest}'**
  String localRepoVersion(Object latest, Object local);

  /// No description provided for @unverified.
  ///
  /// In zh, this message translates to:
  /// **'未验证'**
  String get unverified;

  /// No description provided for @passcodeUnverifiedHint.
  ///
  /// In zh, this message translates to:
  /// **'-1 未验证'**
  String get passcodeUnverifiedHint;

  /// No description provided for @passcodeMessageWarning.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS 登录验证码，填 -1 无法正常收发消息'**
  String get passcodeMessageWarning;

  /// No description provided for @settingsStationIdentitySubtitle.
  ///
  /// In zh, this message translates to:
  /// **'呼号、SSID 与备注'**
  String get settingsStationIdentitySubtitle;

  /// No description provided for @settingsDisplayInfoSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'我的符号与当前定位'**
  String get settingsDisplayInfoSubtitle;

  /// No description provided for @settingsLocSourceSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'选择坐标来源'**
  String get settingsLocSourceSubtitle;

  /// No description provided for @settingsBeaconSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'上报开关、间隔与内容'**
  String get settingsBeaconSubtitle;

  /// No description provided for @settingsManualLocSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'无定位时可手动输入或选点'**
  String get settingsManualLocSubtitle;

  /// No description provided for @settingsManualLocHint.
  ///
  /// In zh, this message translates to:
  /// **'无法自动定位时，可手动输入经纬度或用地图选点，用于信标上报与台站距离计算。'**
  String get settingsManualLocHint;

  /// No description provided for @settingsConnStatusSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'连接状态与信息'**
  String get settingsConnStatusSubtitle;

  /// No description provided for @settingsServerSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS 服务器与验证码'**
  String get settingsServerSubtitle;

  /// No description provided for @settingsFilterSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'过滤中心与接收半径'**
  String get settingsFilterSubtitle;

  /// No description provided for @settingsReceivePrefSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'按国家/地区或呼号接收'**
  String get settingsReceivePrefSubtitle;

  /// No description provided for @settingsGeneralSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'主题、语言与坐标显示'**
  String get settingsGeneralSubtitle;

  /// No description provided for @settingsMapSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'地图类型与显示'**
  String get settingsMapSubtitle;

  /// No description provided for @settingsChatStatsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'消息与联系人统计'**
  String get settingsChatStatsSubtitle;

  /// No description provided for @settingsChatManageSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'联系人与聊天数据'**
  String get settingsChatManageSubtitle;

  /// No description provided for @settingsClearDataSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'删除本地记录'**
  String get settingsClearDataSubtitle;

  /// No description provided for @settingsLabSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'实验性功能'**
  String get settingsLabSubtitle;

  /// No description provided for @settingsDevSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'调试与测试'**
  String get settingsDevSubtitle;

  /// No description provided for @settingsFilterHint.
  ///
  /// In zh, this message translates to:
  /// **'只接收设定范围内的台站数据包'**
  String get settingsFilterHint;

  /// No description provided for @settingsReceivePrefHint.
  ///
  /// In zh, this message translates to:
  /// **'除范围过滤外，按国家/地区分组或精确呼号接收台站'**
  String get settingsReceivePrefHint;

  /// No description provided for @settingsContribCodeOptimization.
  ///
  /// In zh, this message translates to:
  /// **'代码优化'**
  String get settingsContribCodeOptimization;

  /// No description provided for @eggBg2hcb.
  ///
  /// In zh, this message translates to:
  /// **'人生真是喵喵又咪咪啊'**
  String get eggBg2hcb;

  /// No description provided for @deviceInfoTitle.
  ///
  /// In zh, this message translates to:
  /// **'设备识别'**
  String get deviceInfoTitle;

  /// No description provided for @deviceToCall.
  ///
  /// In zh, this message translates to:
  /// **'目的呼号'**
  String get deviceToCall;

  /// No description provided for @deviceModel.
  ///
  /// In zh, this message translates to:
  /// **'设备型号'**
  String get deviceModel;

  /// No description provided for @deviceClass.
  ///
  /// In zh, this message translates to:
  /// **'设备类别'**
  String get deviceClass;

  /// No description provided for @deviceFilter.
  ///
  /// In zh, this message translates to:
  /// **'设备筛选'**
  String get deviceFilter;

  /// No description provided for @lookupQrz.
  ///
  /// In zh, this message translates to:
  /// **'QRZ 呼号'**
  String get lookupQrz;

  /// No description provided for @lookupAprsFi.
  ///
  /// In zh, this message translates to:
  /// **'aprs.fi 位置'**
  String get lookupAprsFi;

  /// No description provided for @aprsTv.
  ///
  /// In zh, this message translates to:
  /// **'APRS.tv'**
  String get aprsTv;

  /// No description provided for @aprsTvInfo.
  ///
  /// In zh, this message translates to:
  /// **'详情页'**
  String get aprsTvInfo;

  /// No description provided for @aprsTvMap.
  ///
  /// In zh, this message translates to:
  /// **'在地图上查看'**
  String get aprsTvMap;

  /// No description provided for @linkOpenFailed.
  ///
  /// In zh, this message translates to:
  /// **'无法打开链接'**
  String get linkOpenFailed;

  /// No description provided for @beaconAutoAskTitle.
  ///
  /// In zh, this message translates to:
  /// **'连接成功，自动上报位置？'**
  String get beaconAutoAskTitle;

  /// No description provided for @beaconAutoAskDesc.
  ///
  /// In zh, this message translates to:
  /// **'连接后是否自动定时上报位置（信标）？移动台建议开启；只想接收可关闭，之后也能手动上报。'**
  String get beaconAutoAskDesc;

  /// No description provided for @beaconAutoYes.
  ///
  /// In zh, this message translates to:
  /// **'自动上报'**
  String get beaconAutoYes;

  /// No description provided for @beaconAutoNo.
  ///
  /// In zh, this message translates to:
  /// **'暂不，仅接收'**
  String get beaconAutoNo;

  /// No description provided for @beaconOffChip.
  ///
  /// In zh, this message translates to:
  /// **'自动上报已关闭'**
  String get beaconOffChip;

  /// No description provided for @quickTrackCreate.
  ///
  /// In zh, this message translates to:
  /// **'新建跟踪组'**
  String get quickTrackCreate;

  /// No description provided for @quickTrackHint.
  ///
  /// In zh, this message translates to:
  /// **'从已接收台站勾选成员，也可手输呼号补充；直接在地图上跟踪这些人，不需要先建聊天群。'**
  String get quickTrackHint;

  /// No description provided for @quickTrackName.
  ///
  /// In zh, this message translates to:
  /// **'组名（可选）'**
  String get quickTrackName;

  /// No description provided for @quickTrackPickLabel.
  ///
  /// In zh, this message translates to:
  /// **'选择要跟踪的台站'**
  String get quickTrackPickLabel;

  /// No description provided for @quickTrackNoStations.
  ///
  /// In zh, this message translates to:
  /// **'暂无已接收台站，可直接手输呼号（多个用逗号分隔）'**
  String get quickTrackNoStations;

  /// No description provided for @quickTrackManualHint.
  ///
  /// In zh, this message translates to:
  /// **'手输呼号，如 BG7PGW,BG7LMW'**
  String get quickTrackManualHint;

  /// No description provided for @quickTrackStart.
  ///
  /// In zh, this message translates to:
  /// **'开始跟踪'**
  String get quickTrackStart;

  /// No description provided for @quickTrackNeedMembers.
  ///
  /// In zh, this message translates to:
  /// **'请至少选择或输入一个呼号'**
  String get quickTrackNeedMembers;

  /// No description provided for @weatherPanelTitle.
  ///
  /// In zh, this message translates to:
  /// **'天气 · 火腿建议'**
  String get weatherPanelTitle;

  /// No description provided for @weatherPanelSub.
  ///
  /// In zh, this message translates to:
  /// **'和风天气 · 当前位置'**
  String get weatherPanelSub;

  /// No description provided for @weatherRefresh.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get weatherRefresh;

  /// No description provided for @weatherPowered.
  ///
  /// In zh, this message translates to:
  /// **'数据由和风天气提供 · APRSlocus'**
  String get weatherPowered;

  /// No description provided for @hfTitle.
  ///
  /// In zh, this message translates to:
  /// **'短波传播'**
  String get hfTitle;

  /// No description provided for @hfSixMeter.
  ///
  /// In zh, this message translates to:
  /// **'6m 波段'**
  String get hfSixMeter;

  /// No description provided for @hfEs.
  ///
  /// In zh, this message translates to:
  /// **'Es 偶发 E 层'**
  String get hfEs;

  /// No description provided for @hfAurora.
  ///
  /// In zh, this message translates to:
  /// **'极光'**
  String get hfAurora;

  /// No description provided for @hfF2.
  ///
  /// In zh, this message translates to:
  /// **'F2 层'**
  String get hfF2;

  /// No description provided for @hfBand.
  ///
  /// In zh, this message translates to:
  /// **'波段'**
  String get hfBand;

  /// No description provided for @hfDay.
  ///
  /// In zh, this message translates to:
  /// **'日间'**
  String get hfDay;

  /// No description provided for @hfNight.
  ///
  /// In zh, this message translates to:
  /// **'夜间'**
  String get hfNight;

  /// No description provided for @hfNow.
  ///
  /// In zh, this message translates to:
  /// **'现在'**
  String get hfNow;

  /// No description provided for @hfSfi.
  ///
  /// In zh, this message translates to:
  /// **'太阳通量'**
  String get hfSfi;

  /// No description provided for @hfKp.
  ///
  /// In zh, this message translates to:
  /// **'地磁 Kp'**
  String get hfKp;

  /// No description provided for @hfAIndex.
  ///
  /// In zh, this message translates to:
  /// **'A 指数'**
  String get hfAIndex;

  /// No description provided for @hfSunspots.
  ///
  /// In zh, this message translates to:
  /// **'太阳黑子'**
  String get hfSunspots;

  /// No description provided for @hfXray.
  ///
  /// In zh, this message translates to:
  /// **'X 射线'**
  String get hfXray;

  /// No description provided for @hfSolarWind.
  ///
  /// In zh, this message translates to:
  /// **'太阳风速'**
  String get hfSolarWind;

  /// No description provided for @hfGeomag.
  ///
  /// In zh, this message translates to:
  /// **'地磁'**
  String get hfGeomag;

  /// No description provided for @hfNoise.
  ///
  /// In zh, this message translates to:
  /// **'底噪'**
  String get hfNoise;

  /// No description provided for @hfMuf.
  ///
  /// In zh, this message translates to:
  /// **'最高可用频率'**
  String get hfMuf;

  /// No description provided for @hfNoData.
  ///
  /// In zh, this message translates to:
  /// **'暂无短波传播数据：联网后自动获取'**
  String get hfNoData;

  /// No description provided for @hfUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'短波传播服务暂时不可用'**
  String get hfUnavailable;

  /// No description provided for @hfQGood.
  ///
  /// In zh, this message translates to:
  /// **'好'**
  String get hfQGood;

  /// No description provided for @hfQFair.
  ///
  /// In zh, this message translates to:
  /// **'一般'**
  String get hfQFair;

  /// No description provided for @hfQPoor.
  ///
  /// In zh, this message translates to:
  /// **'差'**
  String get hfQPoor;

  /// No description provided for @hfQClosed.
  ///
  /// In zh, this message translates to:
  /// **'未开通'**
  String get hfQClosed;

  /// No description provided for @hfPowered.
  ///
  /// In zh, this message translates to:
  /// **'传播数据由 hamqsl.com（N0NBH）提供 · 全球平均，非本地实测'**
  String get hfPowered;

  /// No description provided for @hfTipStorm.
  ///
  /// In zh, this message translates to:
  /// **'地磁暴（Kp≥5）：极区短波路径衰减明显，跨极地 DX 基本中断；改走低纬度路径或转本地 VHF/UHF'**
  String get hfTipStorm;

  /// No description provided for @hfTipGeomagActive.
  ///
  /// In zh, this message translates to:
  /// **'地磁较活跃：短波高纬度路径不如平时稳定，DX 通联建议留出更多呼叫时间'**
  String get hfTipGeomagActive;

  /// No description provided for @hfTipLowSfi.
  ///
  /// In zh, this message translates to:
  /// **'太阳活动偏低（SFI<100）：白天高波段（15m/12m/10m）机会少，优先 40m/30m/20m'**
  String get hfTipLowSfi;

  /// No description provided for @hfTipHighSfi.
  ///
  /// In zh, this message translates to:
  /// **'太阳活动活跃（SFI≥150）：白天高波段（15m/12m/10m）有机会远距离 DX'**
  String get hfTipHighSfi;

  /// No description provided for @hfTipHighNoise.
  ///
  /// In zh, this message translates to:
  /// **'底噪偏高：弱信号接收困难，建议收窄带宽、降低前置增益，必要时用窄带模式'**
  String get hfTipHighNoise;

  /// No description provided for @hfTipBandGood.
  ///
  /// In zh, this message translates to:
  /// **'{b} 传播条件好：本时段优先用这一段呼叫'**
  String hfTipBandGood(String b);

  /// No description provided for @hfTipBandPoor.
  ///
  /// In zh, this message translates to:
  /// **'{b} 条件偏差：换到其它波段，或等日落/日出灰线再试'**
  String hfTipBandPoor(String b);

  /// No description provided for @weatherCurLoc.
  ///
  /// In zh, this message translates to:
  /// **'当前位置'**
  String get weatherCurLoc;

  /// No description provided for @weatherNoLoc.
  ///
  /// In zh, this message translates to:
  /// **'暂无定位：请在“我的电台”开启位置服务后查看天气'**
  String get weatherNoLoc;

  /// No description provided for @weatherUnavail.
  ///
  /// In zh, this message translates to:
  /// **'天气服务暂时不可用'**
  String get weatherUnavail;

  /// No description provided for @weatherDataFail.
  ///
  /// In zh, this message translates to:
  /// **'天气数据获取失败'**
  String get weatherDataFail;

  /// No description provided for @weatherConnFail.
  ///
  /// In zh, this message translates to:
  /// **'天气服务连接失败'**
  String get weatherConnFail;

  /// No description provided for @weatherCloud.
  ///
  /// In zh, this message translates to:
  /// **'云量'**
  String get weatherCloud;

  /// No description provided for @weatherDew.
  ///
  /// In zh, this message translates to:
  /// **'露点'**
  String get weatherDew;

  /// No description provided for @weatherHumidity.
  ///
  /// In zh, this message translates to:
  /// **'湿度'**
  String get weatherHumidity;

  /// No description provided for @weatherWindDir.
  ///
  /// In zh, this message translates to:
  /// **'风向'**
  String get weatherWindDir;

  /// No description provided for @weatherWindScale.
  ///
  /// In zh, this message translates to:
  /// **'风力'**
  String get weatherWindScale;

  /// No description provided for @weatherWindSpeed.
  ///
  /// In zh, this message translates to:
  /// **'风速'**
  String get weatherWindSpeed;

  /// No description provided for @weatherPressure.
  ///
  /// In zh, this message translates to:
  /// **'气压'**
  String get weatherPressure;

  /// No description provided for @weatherVis.
  ///
  /// In zh, this message translates to:
  /// **'能见度'**
  String get weatherVis;

  /// No description provided for @weatherPrecip.
  ///
  /// In zh, this message translates to:
  /// **'降水'**
  String get weatherPrecip;

  /// No description provided for @weatherFeels.
  ///
  /// In zh, this message translates to:
  /// **'体感 {v}°'**
  String weatherFeels(String v);

  /// No description provided for @weatherObserved.
  ///
  /// In zh, this message translates to:
  /// **'观测 {t}'**
  String weatherObserved(String t);

  /// No description provided for @hamTitle.
  ///
  /// In zh, this message translates to:
  /// **'业余无线电建议'**
  String get hamTitle;

  /// No description provided for @hamNoData.
  ///
  /// In zh, this message translates to:
  /// **'获取天气后，将给出适合架台/通联/防雷的安全建议'**
  String get hamNoData;

  /// No description provided for @hamStorm1.
  ///
  /// In zh, this message translates to:
  /// **'雷雨天气：请勿在室外架设/操作天线！断开天线馈线，谨防雷击感应损坏设备'**
  String get hamStorm1;

  /// No description provided for @hamStorm2.
  ///
  /// In zh, this message translates to:
  /// **'如已架设，尽快收纳拉倒；转为室内收听中继与短波，注意设备防潮'**
  String get hamStorm2;

  /// No description provided for @hamRain.
  ///
  /// In zh, this message translates to:
  /// **'有降水：户外架台请备防雨罩/防水箱，接口用胶带或热缩管密封，馈线避免积水'**
  String get hamRain;

  /// No description provided for @hamCold.
  ///
  /// In zh, this message translates to:
  /// **'低温/降雪：锂电池容量明显下降，多备电池并贴身保暖；天线结冰注意驻波变化'**
  String get hamCold;

  /// No description provided for @hamWind.
  ///
  /// In zh, this message translates to:
  /// **'风力 {w} 级：架设天线务必拉好风绳加固，八木/长线收工时放倒，避免倾倒'**
  String hamWind(String w);

  /// No description provided for @hamHot.
  ///
  /// In zh, this message translates to:
  /// **'高温 {t}°C：注意防暑补水，设备避免长时间满功率发射导致过热'**
  String hamHot(String t);

  /// No description provided for @hamHumid.
  ///
  /// In zh, this message translates to:
  /// **'湿度 {h}%：潮湿会降低绝缘与天线效率，VHF/UHF 信号衰减偏大，注意接口防锈'**
  String hamHumid(String h);

  /// No description provided for @hamFog.
  ///
  /// In zh, this message translates to:
  /// **'能见度低（{v}km）：出行架台注意安全；雾天易形成大气波导，可尝试远地 V/U 通联'**
  String hamFog(String v);

  /// No description provided for @hamGood.
  ///
  /// In zh, this message translates to:
  /// **'天气良好，适合架台！UV 段可尝试本地中继与直频；短波留意晚间电离层变化'**
  String get hamGood;

  /// No description provided for @hamWindExtra.
  ///
  /// In zh, this message translates to:
  /// **'虽有 {w} 级风，仍建议为天线加固风绳，野外架台注意安全'**
  String hamWindExtra(String w);

  /// No description provided for @hamStorm3.
  ///
  /// In zh, this message translates to:
  /// **'雷电临近：把天线馈线从设备上拔下并移至室外接地端泄放，关闭电源并拔掉插头，避免浪涌经市电、网线窜入；不要使用室外天线与有线电话'**
  String get hamStorm3;

  /// No description provided for @hamStorm4.
  ///
  /// In zh, this message translates to:
  /// **'雷暴前后静电噪声（QRN）骤增、短波底噪抬升；雷电活动结束后约 30 分钟再恢复架台与发射'**
  String get hamStorm4;

  /// No description provided for @hamExtreme.
  ///
  /// In zh, this message translates to:
  /// **'暴雨/极端降水：注意山洪、积水与落石，勿在河岸、低洼处架台；馈线入墙处做滴水弯，防止雨水顺线灌入室内'**
  String get hamExtreme;

  /// No description provided for @hamGale.
  ///
  /// In zh, this message translates to:
  /// **'风力 {w} 级：禁止上塔、爬杆作业！八木与长线天线务必放倒或降下，检查风绳、地锚与桅杆拉线'**
  String hamGale(String w);

  /// No description provided for @hamIce.
  ///
  /// In zh, this message translates to:
  /// **'天线与馈线结冰会升高驻波（SWR）并增加冰载：切勿满功率硬发，先检查拉线受力，待化冰后再正常通联'**
  String get hamIce;

  /// No description provided for @hamFrost.
  ///
  /// In zh, this message translates to:
  /// **'气温低于 0℃：锂电池容量骤降，备用电池请贴身保温；注意手部与面部冻伤，带上暖手宝'**
  String get hamFrost;

  /// No description provided for @hamHeat2.
  ///
  /// In zh, this message translates to:
  /// **'高温易使功放与电源过热降额：适当降低功率、缩短连续发射时间，并保证通风散热'**
  String get hamHeat2;

  /// No description provided for @hamDust.
  ///
  /// In zh, this message translates to:
  /// **'沙尘天气：细沙渗入接头与绝缘子会造成泄漏和噪声，请加防尘罩；干燥摩擦易积累静电，注意接地泄放'**
  String get hamDust;

  /// No description provided for @hamAir.
  ///
  /// In zh, this message translates to:
  /// **'空气质量差：户外架台请佩戴口罩并减少剧烈活动；污染物附着天线绝缘子会引入泄漏噪声，收工后清洁'**
  String get hamAir;

  /// No description provided for @hamDew.
  ///
  /// In zh, this message translates to:
  /// **'露点差仅 {d}℃，空气接近饱和：设备与馈线易结露，收工后先缓温除湿再通电，避免短路'**
  String hamDew(String d);

  /// No description provided for @hamUV.
  ///
  /// In zh, this message translates to:
  /// **'紫外线指数 {u}，强度偏高：野外架台注意防晒；长期暴晒会加速同轴电缆外皮与扎带老化'**
  String hamUV(String u);

  /// No description provided for @hamLowPressure.
  ///
  /// In zh, this message translates to:
  /// **'气压偏低（{p} hPa）：天气趋于不稳，长时间野外架台请留好退路并留意临近预警'**
  String hamLowPressure(String p);

  /// No description provided for @hamHighPressure.
  ///
  /// In zh, this message translates to:
  /// **'气压较高（{p} hPa）且稳定：易形成逆温层，VHF/UHF 可能出现大气波导，可尝试超视距远地直频或中继通联'**
  String hamHighPressure(String p);

  /// No description provided for @hamGrayLine.
  ///
  /// In zh, this message translates to:
  /// **'正值日出/日落灰线时段：20/40m 短波传播最佳，是跨洲远程（DX）通联的黄金窗口'**
  String get hamGrayLine;

  /// No description provided for @hamNight.
  ///
  /// In zh, this message translates to:
  /// **'夜间 D 层消失：80/40m 吸收减小、噪声较低，适合本土与夜间远程通信'**
  String get hamNight;

  /// No description provided for @hamRainFade.
  ///
  /// In zh, this message translates to:
  /// **'较强降水对 1.2GHz 以上频段有雨衰影响：微波与 EME 通联建议改用较低频段或等雨势减弱'**
  String get hamRainFade;

  /// No description provided for @hamShower.
  ///
  /// In zh, this message translates to:
  /// **'阵雨来去突然：架台请备好防雨罩并留意云团移动，收工前先断开发射再拆馈线'**
  String get hamShower;

  /// No description provided for @hamLevelDanger.
  ///
  /// In zh, this message translates to:
  /// **'安全警示'**
  String get hamLevelDanger;

  /// No description provided for @hamLevelWarn.
  ///
  /// In zh, this message translates to:
  /// **'注意'**
  String get hamLevelWarn;

  /// No description provided for @hamLevelGood.
  ///
  /// In zh, this message translates to:
  /// **'通联机会'**
  String get hamLevelGood;

  /// No description provided for @hamLevelTip.
  ///
  /// In zh, this message translates to:
  /// **'操作提示'**
  String get hamLevelTip;

  /// No description provided for @hamMore.
  ///
  /// In zh, this message translates to:
  /// **'展开全部 {n} 条建议'**
  String hamMore(String n);

  /// No description provided for @hamLess.
  ///
  /// In zh, this message translates to:
  /// **'收起'**
  String get hamLess;

  /// No description provided for @weatherForecast3.
  ///
  /// In zh, this message translates to:
  /// **'三天预报'**
  String get weatherForecast3;

  /// No description provided for @weatherDaily15.
  ///
  /// In zh, this message translates to:
  /// **'查看近 15 日天气'**
  String get weatherDaily15;

  /// No description provided for @weatherDaily15Title.
  ///
  /// In zh, this message translates to:
  /// **'近 15 日天气趋势'**
  String get weatherDaily15Title;

  /// No description provided for @weatherToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get weatherToday;

  /// No description provided for @weatherTomorrow.
  ///
  /// In zh, this message translates to:
  /// **'明天'**
  String get weatherTomorrow;

  /// No description provided for @weatherDayAfter.
  ///
  /// In zh, this message translates to:
  /// **'后天'**
  String get weatherDayAfter;

  /// No description provided for @weatherWeekday.
  ///
  /// In zh, this message translates to:
  /// **'{d, select, 1 {周一} 2 {周二} 3 {周三} 4 {周四} 5 {周五} 6 {周六} 7 {周日} other {—}}'**
  String weatherWeekday(String d);

  /// No description provided for @weatherSunrise.
  ///
  /// In zh, this message translates to:
  /// **'日出'**
  String get weatherSunrise;

  /// No description provided for @weatherSunset.
  ///
  /// In zh, this message translates to:
  /// **'日落'**
  String get weatherSunset;

  /// No description provided for @weatherUV.
  ///
  /// In zh, this message translates to:
  /// **'紫外线'**
  String get weatherUV;

  /// No description provided for @weatherDetails.
  ///
  /// In zh, this message translates to:
  /// **'详细数据'**
  String get weatherDetails;

  /// No description provided for @weatherAQIPrimary.
  ///
  /// In zh, this message translates to:
  /// **'首要污染物'**
  String get weatherAQIPrimary;

  /// No description provided for @airExcellent.
  ///
  /// In zh, this message translates to:
  /// **'优'**
  String get airExcellent;

  /// No description provided for @airGood.
  ///
  /// In zh, this message translates to:
  /// **'良'**
  String get airGood;

  /// No description provided for @airModerate.
  ///
  /// In zh, this message translates to:
  /// **'轻度污染'**
  String get airModerate;

  /// No description provided for @airUnhealthy.
  ///
  /// In zh, this message translates to:
  /// **'中度污染'**
  String get airUnhealthy;

  /// No description provided for @airVeryUnhealthy.
  ///
  /// In zh, this message translates to:
  /// **'重度污染'**
  String get airVeryUnhealthy;

  /// No description provided for @airHazardous.
  ///
  /// In zh, this message translates to:
  /// **'严重污染'**
  String get airHazardous;

  /// No description provided for @weatherAir.
  ///
  /// In zh, this message translates to:
  /// **'空气质量'**
  String get weatherAir;

  /// No description provided for @issStation.
  ///
  /// In zh, this message translates to:
  /// **'ISS 空间站'**
  String get issStation;

  /// No description provided for @applyStationFilter.
  ///
  /// In zh, this message translates to:
  /// **'台站筛选应用到地图'**
  String get applyStationFilter;

  /// No description provided for @stationFilterOn.
  ///
  /// In zh, this message translates to:
  /// **'已按台站面板筛选显示'**
  String get stationFilterOn;

  /// No description provided for @stationList.
  ///
  /// In zh, this message translates to:
  /// **'台站列表'**
  String get stationList;

  /// No description provided for @statsPanel.
  ///
  /// In zh, this message translates to:
  /// **'统计面板'**
  String get statsPanel;

  /// No description provided for @statsOverview.
  ///
  /// In zh, this message translates to:
  /// **'系统总览'**
  String get statsOverview;

  /// No description provided for @statsTotalRx.
  ///
  /// In zh, this message translates to:
  /// **'总接收数'**
  String get statsTotalRx;

  /// No description provided for @statsTotalTx.
  ///
  /// In zh, this message translates to:
  /// **'总发送数'**
  String get statsTotalTx;

  /// No description provided for @statsRate.
  ///
  /// In zh, this message translates to:
  /// **'接收速率'**
  String get statsRate;

  /// No description provided for @statsPerMin.
  ///
  /// In zh, this message translates to:
  /// **'{n}/分'**
  String statsPerMin(String n);

  /// No description provided for @statsStationsTotal.
  ///
  /// In zh, this message translates to:
  /// **'台站总数'**
  String get statsStationsTotal;

  /// No description provided for @statsCap.
  ///
  /// In zh, this message translates to:
  /// **'容量上限'**
  String get statsCap;

  /// No description provided for @statsConn.
  ///
  /// In zh, this message translates to:
  /// **'连接状态'**
  String get statsConn;

  /// No description provided for @statsConnected.
  ///
  /// In zh, this message translates to:
  /// **'已连接'**
  String get statsConnected;

  /// No description provided for @statsDisconnected.
  ///
  /// In zh, this message translates to:
  /// **'未连接'**
  String get statsDisconnected;

  /// No description provided for @statsMyGrid.
  ///
  /// In zh, this message translates to:
  /// **'我的大网格'**
  String get statsMyGrid;

  /// No description provided for @statsAprslocusUsers.
  ///
  /// In zh, this message translates to:
  /// **'APRSlocus 用户'**
  String get statsAprslocusUsers;

  /// No description provided for @statsFarthest.
  ///
  /// In zh, this message translates to:
  /// **'最远台站'**
  String get statsFarthest;

  /// No description provided for @statsStatusDist.
  ///
  /// In zh, this message translates to:
  /// **'台站状态分布'**
  String get statsStatusDist;

  /// No description provided for @statsTypeDist.
  ///
  /// In zh, this message translates to:
  /// **'APRS 类型分布'**
  String get statsTypeDist;

  /// No description provided for @statsGridDist.
  ///
  /// In zh, this message translates to:
  /// **'大网格台站分布'**
  String get statsGridDist;

  /// No description provided for @statsGridHint.
  ///
  /// In zh, this message translates to:
  /// **'按 Maidenhead 大网格（4 位）统计台站数量并排序'**
  String get statsGridHint;

  /// No description provided for @statsGridCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 个网格'**
  String statsGridCount(String n);

  /// No description provided for @statsGridEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无台站位置数据'**
  String get statsGridEmpty;

  /// No description provided for @statsDeviceDist.
  ///
  /// In zh, this message translates to:
  /// **'设备类别分布'**
  String get statsDeviceDist;

  /// No description provided for @statsOther.
  ///
  /// In zh, this message translates to:
  /// **'其他指标'**
  String get statsOther;

  /// No description provided for @statsAvgSpeed.
  ///
  /// In zh, this message translates to:
  /// **'平均速度'**
  String get statsAvgSpeed;

  /// No description provided for @statsLastHeard.
  ///
  /// In zh, this message translates to:
  /// **'最近上报'**
  String get statsLastHeard;

  /// No description provided for @statsPackets.
  ///
  /// In zh, this message translates to:
  /// **'数据包(近期)'**
  String get statsPackets;

  /// No description provided for @statsNoData.
  ///
  /// In zh, this message translates to:
  /// **'暂无数据'**
  String get statsNoData;

  /// No description provided for @noStationsFiltered.
  ///
  /// In zh, this message translates to:
  /// **'当前筛选条件下没有台站'**
  String get noStationsFiltered;

  /// No description provided for @noStationsFilteredHint.
  ///
  /// In zh, this message translates to:
  /// **'筛选或接收范围过窄。可清除筛选后重试，接收范围见「设置 → 接收范围」。'**
  String get noStationsFilteredHint;

  /// No description provided for @clearStationFilter.
  ///
  /// In zh, this message translates to:
  /// **'清除筛选'**
  String get clearStationFilter;

  /// No description provided for @clearSearch.
  ///
  /// In zh, this message translates to:
  /// **'清除搜索'**
  String get clearSearch;

  /// No description provided for @activeConditions.
  ///
  /// In zh, this message translates to:
  /// **'生效条件'**
  String get activeConditions;

  /// No description provided for @statsMovingCount.
  ///
  /// In zh, this message translates to:
  /// **'移动台站'**
  String get statsMovingCount;

  /// No description provided for @statsOnlineRate.
  ///
  /// In zh, this message translates to:
  /// **'在线率'**
  String get statsOnlineRate;

  /// No description provided for @statsGridCountLabel.
  ///
  /// In zh, this message translates to:
  /// **'大网格数'**
  String get statsGridCountLabel;

  /// No description provided for @maxPackets.
  ///
  /// In zh, this message translates to:
  /// **'数据包保留条数'**
  String get maxPackets;

  /// No description provided for @maxPacketsTip.
  ///
  /// In zh, this message translates to:
  /// **'数据包页面保留的历史条数（默认 2000，提高会占用更多内存）'**
  String get maxPacketsTip;

  /// No description provided for @maxTrackPts.
  ///
  /// In zh, this message translates to:
  /// **'轨迹点数上限'**
  String get maxTrackPts;

  /// No description provided for @maxTrackPtsTip.
  ///
  /// In zh, this message translates to:
  /// **'每个台站保留的轨迹点数（默认 300，决定运动轨迹能回溯多长；仅位移超过 20m 才记点）'**
  String get maxTrackPtsTip;

  /// No description provided for @onlineWindow.
  ///
  /// In zh, this message translates to:
  /// **'在线判定时长（分钟）'**
  String get onlineWindow;

  /// No description provided for @onlineWindowTip.
  ///
  /// In zh, this message translates to:
  /// **'台站最后上报超过该时长即视为离线（默认 5 分钟）'**
  String get onlineWindowTip;

  /// No description provided for @chatRecords.
  ///
  /// In zh, this message translates to:
  /// **'聊天记录'**
  String get chatRecords;

  /// No description provided for @chatRecordsCleared.
  ///
  /// In zh, this message translates to:
  /// **'聊天记录已清空'**
  String get chatRecordsCleared;

  /// No description provided for @deviceCat.
  ///
  /// In zh, this message translates to:
  /// **'设备'**
  String get deviceCat;

  /// No description provided for @deviceCatDesc.
  ///
  /// In zh, this message translates to:
  /// **'数据来源 · 链路与网关'**
  String get deviceCatDesc;

  /// No description provided for @deviceSettings2.
  ///
  /// In zh, this message translates to:
  /// **'设备设置'**
  String get deviceSettings2;

  /// No description provided for @deviceSettingsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'连接你的电台设备'**
  String get deviceSettingsSubtitle;

  /// No description provided for @underConstruction.
  ///
  /// In zh, this message translates to:
  /// **'前方施工，尚未开放'**
  String get underConstruction;

  /// No description provided for @underConstructionHint.
  ///
  /// In zh, this message translates to:
  /// **'该功能正在开发中，敬请期待'**
  String get underConstructionHint;

  /// No description provided for @storageLimit.
  ///
  /// In zh, this message translates to:
  /// **'数据上限'**
  String get storageLimit;

  /// No description provided for @storageLimitSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'本地保留的数据量'**
  String get storageLimitSubtitle;

  /// No description provided for @connectionCard2.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS 连接'**
  String get connectionCard2;

  /// No description provided for @immersiveMap.
  ///
  /// In zh, this message translates to:
  /// **'沉浸地图'**
  String get immersiveMap;

  /// No description provided for @immersiveMapTip.
  ///
  /// In zh, this message translates to:
  /// **'导航风格：以我为中心、航向朝上、四角 HUD'**
  String get immersiveMapTip;

  /// No description provided for @headingUp.
  ///
  /// In zh, this message translates to:
  /// **'航向朝上'**
  String get headingUp;

  /// No description provided for @northUp.
  ///
  /// In zh, this message translates to:
  /// **'正北朝上'**
  String get northUp;

  /// No description provided for @followMe.
  ///
  /// In zh, this message translates to:
  /// **'跟随我'**
  String get followMe;

  /// No description provided for @beaconCountdown.
  ///
  /// In zh, this message translates to:
  /// **'发送倒计时'**
  String get beaconCountdown;

  /// No description provided for @beaconOff.
  ///
  /// In zh, this message translates to:
  /// **'未开启'**
  String get beaconOff;

  /// No description provided for @unlocated.
  ///
  /// In zh, this message translates to:
  /// **'未定位'**
  String get unlocated;

  /// No description provided for @platform.
  ///
  /// In zh, this message translates to:
  /// **'平台'**
  String get platform;

  /// No description provided for @nearbyStations.
  ///
  /// In zh, this message translates to:
  /// **'附近台站'**
  String get nearbyStations;

  /// No description provided for @honorWall.
  ///
  /// In zh, this message translates to:
  /// **'荣誉墙'**
  String get honorWall;

  /// No description provided for @accountHonors.
  ///
  /// In zh, this message translates to:
  /// **'账号荣誉'**
  String get accountHonors;

  /// No description provided for @achievementsSection.
  ///
  /// In zh, this message translates to:
  /// **'成就'**
  String get achievementsSection;

  /// No description provided for @notLit.
  ///
  /// In zh, this message translates to:
  /// **'未点亮'**
  String get notLit;

  /// No description provided for @honorCriteriaLine.
  ///
  /// In zh, this message translates to:
  /// **'获得条件：{c}'**
  String honorCriteriaLine(String c);

  /// No description provided for @badgeFallback.
  ///
  /// In zh, this message translates to:
  /// **'徽章'**
  String get badgeFallback;

  /// No description provided for @honoredBadges.
  ///
  /// In zh, this message translates to:
  /// **'已点亮 {n}/{m} 徽章'**
  String honoredBadges(String n, String m);

  /// No description provided for @achievementsProgress.
  ///
  /// In zh, this message translates to:
  /// **'{n}/{m} 成就'**
  String achievementsProgress(String n, String m);

  /// No description provided for @beaconNotConnected.
  ///
  /// In zh, this message translates to:
  /// **'未连接'**
  String get beaconNotConnected;

  /// No description provided for @beaconSendRejected.
  ///
  /// In zh, this message translates to:
  /// **'位置信标发送失败'**
  String get beaconSendRejected;

  /// No description provided for @beaconRecordedLocally.
  ///
  /// In zh, this message translates to:
  /// **'位置信标已在本机记录 · 网格 {grid}'**
  String beaconRecordedLocally(String grid);

  /// No description provided for @beaconQueuedForRadio.
  ///
  /// In zh, this message translates to:
  /// **'位置信标已排队等待电台发射 · 网格 {grid}'**
  String beaconQueuedForRadio(String grid);

  /// No description provided for @beaconWaitingFix.
  ///
  /// In zh, this message translates to:
  /// **'等待定位'**
  String get beaconWaitingFix;

  /// No description provided for @beaconNeedConfirm.
  ///
  /// In zh, this message translates to:
  /// **'待确认上报'**
  String get beaconNeedConfirm;

  /// No description provided for @reportStartNow.
  ///
  /// In zh, this message translates to:
  /// **'开始上报'**
  String get reportStartNow;

  /// No description provided for @beaconSoon.
  ///
  /// In zh, this message translates to:
  /// **'即将'**
  String get beaconSoon;

  /// No description provided for @beaconNextIn.
  ///
  /// In zh, this message translates to:
  /// **'距下次上报 {s}'**
  String beaconNextIn(String s);

  /// No description provided for @beaconImminent.
  ///
  /// In zh, this message translates to:
  /// **'即将上报…'**
  String get beaconImminent;

  /// No description provided for @notifConnected.
  ///
  /// In zh, this message translates to:
  /// **'已连接'**
  String get notifConnected;

  /// No description provided for @notifConnecting.
  ///
  /// In zh, this message translates to:
  /// **'连接中'**
  String get notifConnecting;

  /// No description provided for @notifDisconnected.
  ///
  /// In zh, this message translates to:
  /// **'未连接'**
  String get notifDisconnected;

  /// No description provided for @notifIcomLanConnected.
  ///
  /// In zh, this message translates to:
  /// **'{name} 已连接'**
  String notifIcomLanConnected(String name);

  /// No description provided for @notifIcomLanDisconnected.
  ///
  /// In zh, this message translates to:
  /// **'{name} 未连接'**
  String notifIcomLanDisconnected(String name);

  /// No description provided for @notifOnline.
  ///
  /// In zh, this message translates to:
  /// **'{n} 在线'**
  String notifOnline(String n);

  /// No description provided for @notifRx.
  ///
  /// In zh, this message translates to:
  /// **'收 {n}'**
  String notifRx(String n);

  /// No description provided for @notifBeacon.
  ///
  /// In zh, this message translates to:
  /// **'信标 {v}'**
  String notifBeacon(String v);

  /// No description provided for @selectAll.
  ///
  /// In zh, this message translates to:
  /// **'全选'**
  String get selectAll;

  /// No description provided for @deselectAll.
  ///
  /// In zh, this message translates to:
  /// **'取消全选'**
  String get deselectAll;

  /// No description provided for @selectedCount.
  ///
  /// In zh, this message translates to:
  /// **'已选 {n} 项'**
  String selectedCount(int n);

  /// No description provided for @deleteSelected.
  ///
  /// In zh, this message translates to:
  /// **'删除 ({n})'**
  String deleteSelected(int n);

  /// No description provided for @deleteSelectedConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除选中的 {n} 个会话？此操作不可恢复。'**
  String deleteSelectedConfirm(int n);

  /// No description provided for @chatManageHint.
  ///
  /// In zh, this message translates to:
  /// **'点击会话进行选择，长按也可选中'**
  String get chatManageHint;

  /// No description provided for @conversationsDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除 {n} 个会话'**
  String conversationsDeleted(int n);

  /// No description provided for @stationActions.
  ///
  /// In zh, this message translates to:
  /// **'台站操作'**
  String get stationActions;

  /// No description provided for @deleteStation.
  ///
  /// In zh, this message translates to:
  /// **'删除台站'**
  String get deleteStation;

  /// No description provided for @deleteStationConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定删除台站 {name} 吗？删除后将从台站列表移除；若再次收到其报文会重新出现。'**
  String deleteStationConfirm(String name);

  /// No description provided for @unfavorite.
  ///
  /// In zh, this message translates to:
  /// **'取消收藏'**
  String get unfavorite;

  /// No description provided for @copyCallsign.
  ///
  /// In zh, this message translates to:
  /// **'复制呼号'**
  String get copyCallsign;

  /// No description provided for @callsignCopied.
  ///
  /// In zh, this message translates to:
  /// **'呼号已复制'**
  String get callsignCopied;

  /// No description provided for @stationDeleted.
  ///
  /// In zh, this message translates to:
  /// **'已删除台站'**
  String get stationDeleted;

  /// No description provided for @exportAdif.
  ///
  /// In zh, this message translates to:
  /// **'导出 ADIF'**
  String get exportAdif;

  /// No description provided for @exportAdifDesc.
  ///
  /// In zh, this message translates to:
  /// **'把会话导出为 ADIF，可导入 Log4OM、N3FJP 等日志软件。'**
  String get exportAdifDesc;

  /// No description provided for @export.
  ///
  /// In zh, this message translates to:
  /// **'导出'**
  String get export;

  /// No description provided for @adifHint.
  ///
  /// In zh, this message translates to:
  /// **'每条记录只含呼号与首条消息时间（UTC），不含模式与频段'**
  String get adifHint;

  /// No description provided for @adifNoSelection.
  ///
  /// In zh, this message translates to:
  /// **'请先选择要导出的会话'**
  String get adifNoSelection;

  /// No description provided for @adifExported.
  ///
  /// In zh, this message translates to:
  /// **'已导出 {n} 条记录'**
  String adifExported(int n);

  /// No description provided for @adifExportDone.
  ///
  /// In zh, this message translates to:
  /// **'导出完成'**
  String get adifExportDone;

  /// No description provided for @adifExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出失败，请检查存储权限或剩余空间'**
  String get adifExportFailed;

  /// No description provided for @adifSavedTo.
  ///
  /// In zh, this message translates to:
  /// **'已保存到：{path}'**
  String adifSavedTo(String path);

  /// No description provided for @adifCopyPath.
  ///
  /// In zh, this message translates to:
  /// **'复制路径'**
  String get adifCopyPath;

  /// No description provided for @adifPathCopied.
  ///
  /// In zh, this message translates to:
  /// **'路径已复制'**
  String get adifPathCopied;

  /// No description provided for @chatShortLabel.
  ///
  /// In zh, this message translates to:
  /// **'单聊'**
  String get chatShortLabel;

  /// No description provided for @adifLogFile.
  ///
  /// In zh, this message translates to:
  /// **'会话导出为日志文件'**
  String get adifLogFile;

  /// No description provided for @adifOptions.
  ///
  /// In zh, this message translates to:
  /// **'导出选项'**
  String get adifOptions;

  /// No description provided for @adifMode.
  ///
  /// In zh, this message translates to:
  /// **'模式（MODE）'**
  String get adifMode;

  /// No description provided for @adifNotWritten.
  ///
  /// In zh, this message translates to:
  /// **'不写'**
  String get adifNotWritten;

  /// No description provided for @adifModePkt.
  ///
  /// In zh, this message translates to:
  /// **'PKT（数据包，推荐）'**
  String get adifModePkt;

  /// No description provided for @adifModeFm.
  ///
  /// In zh, this message translates to:
  /// **'FM（语音）'**
  String get adifModeFm;

  /// No description provided for @adifModeData.
  ///
  /// In zh, this message translates to:
  /// **'DATA（数据）'**
  String get adifModeData;

  /// No description provided for @adifSubModeAprs.
  ///
  /// In zh, this message translates to:
  /// **'附加 SUBMODE=APRS'**
  String get adifSubModeAprs;

  /// No description provided for @adifBand.
  ///
  /// In zh, this message translates to:
  /// **'频段（BAND）'**
  String get adifBand;

  /// No description provided for @adifStripSsid.
  ///
  /// In zh, this message translates to:
  /// **'只写基础呼号（去掉 -SSID）'**
  String get adifStripSsid;

  /// No description provided for @adifPreview.
  ///
  /// In zh, this message translates to:
  /// **'预览（将写出的记录）'**
  String get adifPreview;

  /// No description provided for @adifModeRequiredHint.
  ///
  /// In zh, this message translates to:
  /// **'多数日志软件（含 QRZ）要求 MODE，缺少会被拒收'**
  String get adifModeRequiredHint;

  /// No description provided for @adifFreq.
  ///
  /// In zh, this message translates to:
  /// **'频率（FREQ）'**
  String get adifFreq;

  /// No description provided for @adifFreqHint.
  ///
  /// In zh, this message translates to:
  /// **'单位 MHz，留空则不写'**
  String get adifFreqHint;

  /// No description provided for @adifFreqInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请输入 MHz 数字，如 144.640'**
  String get adifFreqInvalid;

  /// No description provided for @sysTitle.
  ///
  /// In zh, this message translates to:
  /// **'系统状态'**
  String get sysTitle;

  /// No description provided for @sysLinkOff.
  ///
  /// In zh, this message translates to:
  /// **'未启用'**
  String get sysLinkOff;

  /// No description provided for @sysRx.
  ///
  /// In zh, this message translates to:
  /// **'收 {n}'**
  String sysRx(String n);

  /// No description provided for @sysTx.
  ///
  /// In zh, this message translates to:
  /// **'发 {n}'**
  String sysTx(String n);

  /// No description provided for @sysBeacon.
  ///
  /// In zh, this message translates to:
  /// **'信标 {t}'**
  String sysBeacon(String t);

  /// No description provided for @sysStations.
  ///
  /// In zh, this message translates to:
  /// **'台站 {n}'**
  String sysStations(String n);

  /// No description provided for @sysFixOk.
  ///
  /// In zh, this message translates to:
  /// **'已定位'**
  String get sysFixOk;

  /// No description provided for @sysLinkAudio.
  ///
  /// In zh, this message translates to:
  /// **'音频'**
  String get sysLinkAudio;

  /// No description provided for @sysEmpty.
  ///
  /// In zh, this message translates to:
  /// **'打开 APRSlocus 并连接后，这里会显示台站运行状态'**
  String get sysEmpty;

  /// No description provided for @backupTitle.
  ///
  /// In zh, this message translates to:
  /// **'备份与恢复'**
  String get backupTitle;

  /// No description provided for @backupSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'导出或导入配置与数据'**
  String get backupSubtitle;

  /// No description provided for @backupEntryDesc.
  ///
  /// In zh, this message translates to:
  /// **'打包配置与数据为 JSON 文件'**
  String get backupEntryDesc;

  /// No description provided for @backupDesc.
  ///
  /// In zh, this message translates to:
  /// **'备份是 JSON 文本，换机 / 重装可恢复；导入按分组覆盖，不能撤销。'**
  String get backupDesc;

  /// No description provided for @backupExport.
  ///
  /// In zh, this message translates to:
  /// **'导出备份'**
  String get backupExport;

  /// No description provided for @backupExportDesc.
  ///
  /// In zh, this message translates to:
  /// **'选择要包含的内容，然后保存为文件或复制到剪贴板'**
  String get backupExportDesc;

  /// No description provided for @backupExportToFile.
  ///
  /// In zh, this message translates to:
  /// **'保存为文件'**
  String get backupExportToFile;

  /// No description provided for @backupCopyJson.
  ///
  /// In zh, this message translates to:
  /// **'复制到剪贴板'**
  String get backupCopyJson;

  /// No description provided for @backupExportDone.
  ///
  /// In zh, this message translates to:
  /// **'备份已导出'**
  String get backupExportDone;

  /// No description provided for @backupExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出失败，请检查存储权限或剩余空间'**
  String get backupExportFailed;

  /// No description provided for @backupCopyDone.
  ///
  /// In zh, this message translates to:
  /// **'备份内容已复制到剪贴板'**
  String get backupCopyDone;

  /// No description provided for @backupSavedTo.
  ///
  /// In zh, this message translates to:
  /// **'已保存到：{path}'**
  String backupSavedTo(String path);

  /// No description provided for @backupCatSettings.
  ///
  /// In zh, this message translates to:
  /// **'设置配置'**
  String get backupCatSettings;

  /// No description provided for @backupCatSettingsDesc.
  ///
  /// In zh, this message translates to:
  /// **'电台、信标、地图、筛选、数据来源、服务器、历史轨迹'**
  String get backupCatSettingsDesc;

  /// No description provided for @backupCatStations.
  ///
  /// In zh, this message translates to:
  /// **'台站与联系人'**
  String get backupCatStations;

  /// No description provided for @backupCatStationsDesc.
  ///
  /// In zh, this message translates to:
  /// **'收藏、手动添加的联系人及其备注'**
  String get backupCatStationsDesc;

  /// No description provided for @backupCatMessages.
  ///
  /// In zh, this message translates to:
  /// **'消息记录'**
  String get backupCatMessages;

  /// No description provided for @backupCatMessagesDesc.
  ///
  /// In zh, this message translates to:
  /// **'单聊消息与已读位置'**
  String get backupCatMessagesDesc;

  /// No description provided for @backupCatChats.
  ///
  /// In zh, this message translates to:
  /// **'群聊'**
  String get backupCatChats;

  /// No description provided for @backupCatChatsDesc.
  ///
  /// In zh, this message translates to:
  /// **'群组、成员与已读状态'**
  String get backupCatChatsDesc;

  /// No description provided for @backupCatTranslate.
  ///
  /// In zh, this message translates to:
  /// **'翻译设置'**
  String get backupCatTranslate;

  /// No description provided for @backupCatTranslateDesc.
  ///
  /// In zh, this message translates to:
  /// **'翻译接口、密钥与语言偏好'**
  String get backupCatTranslateDesc;

  /// No description provided for @backupCatHonors.
  ///
  /// In zh, this message translates to:
  /// **'成就与荣誉'**
  String get backupCatHonors;

  /// No description provided for @backupCatHonorsDesc.
  ///
  /// In zh, this message translates to:
  /// **'解锁记录、计数与默认徽章'**
  String get backupCatHonorsDesc;

  /// No description provided for @backupItems.
  ///
  /// In zh, this message translates to:
  /// **'{n} 项'**
  String backupItems(int n);

  /// No description provided for @backupSelectAll.
  ///
  /// In zh, this message translates to:
  /// **'全选'**
  String get backupSelectAll;

  /// No description provided for @backupNoSelection.
  ///
  /// In zh, this message translates to:
  /// **'请至少选择一个分组'**
  String get backupNoSelection;

  /// No description provided for @backupImport.
  ///
  /// In zh, this message translates to:
  /// **'导入备份'**
  String get backupImport;

  /// No description provided for @backupImportDesc.
  ///
  /// In zh, this message translates to:
  /// **'选择之前导出的 JSON 备份文件'**
  String get backupImportDesc;

  /// No description provided for @backupPickFile.
  ///
  /// In zh, this message translates to:
  /// **'选择备份文件'**
  String get backupPickFile;

  /// No description provided for @backupPaste.
  ///
  /// In zh, this message translates to:
  /// **'从剪贴板粘贴'**
  String get backupPaste;

  /// No description provided for @backupPasteEmpty.
  ///
  /// In zh, this message translates to:
  /// **'剪贴板里没有文本'**
  String get backupPasteEmpty;

  /// No description provided for @backupPreview.
  ///
  /// In zh, this message translates to:
  /// **'备份内容'**
  String get backupPreview;

  /// No description provided for @backupFromVersion.
  ///
  /// In zh, this message translates to:
  /// **'来源版本 {v}'**
  String backupFromVersion(String v);

  /// No description provided for @backupExportedAt.
  ///
  /// In zh, this message translates to:
  /// **'导出时间 {t}'**
  String backupExportedAt(String t);

  /// No description provided for @backupImportSelected.
  ///
  /// In zh, this message translates to:
  /// **'导入所选'**
  String get backupImportSelected;

  /// No description provided for @backupImportConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'确认导入？'**
  String get backupImportConfirmTitle;

  /// No description provided for @backupImportConfirm.
  ///
  /// In zh, this message translates to:
  /// **'所选分组会被备份里的内容覆盖，且无法撤销。建议先导出一次当前数据。'**
  String get backupImportConfirm;

  /// No description provided for @backupImported.
  ///
  /// In zh, this message translates to:
  /// **'已导入 {n} 项'**
  String backupImported(int n);

  /// No description provided for @backupSkipped.
  ///
  /// In zh, this message translates to:
  /// **'跳过 {n} 项（本版本不认识的内容）'**
  String backupSkipped(int n);

  /// No description provided for @backupImportNothing.
  ///
  /// In zh, this message translates to:
  /// **'备份里不包含所选分组的数据'**
  String get backupImportNothing;

  /// No description provided for @backupRestartTitle.
  ///
  /// In zh, this message translates to:
  /// **'导入完成'**
  String get backupRestartTitle;

  /// No description provided for @backupRestartHint.
  ///
  /// In zh, this message translates to:
  /// **'数据已写入，重启应用后完全生效（成就、翻译、服务器连接等）。'**
  String get backupRestartHint;

  /// No description provided for @backupRestartNow.
  ///
  /// In zh, this message translates to:
  /// **'退出应用'**
  String get backupRestartNow;

  /// No description provided for @backupLater.
  ///
  /// In zh, this message translates to:
  /// **'稍后'**
  String get backupLater;

  /// No description provided for @backupSecurityTip.
  ///
  /// In zh, this message translates to:
  /// **'备份文件包含呼号、服务器口令与 API 密钥，请妥善保管。'**
  String get backupSecurityTip;

  /// No description provided for @backupWebHint.
  ///
  /// In zh, this message translates to:
  /// **'Web 版请用「复制到剪贴板 / 从剪贴板粘贴」导入导出。'**
  String get backupWebHint;

  /// No description provided for @backupErrNotJson.
  ///
  /// In zh, this message translates to:
  /// **'文件不是有效的 JSON'**
  String get backupErrNotJson;

  /// No description provided for @backupErrNotBackup.
  ///
  /// In zh, this message translates to:
  /// **'这不是 APRSlocus 的备份文件'**
  String get backupErrNotBackup;

  /// No description provided for @backupErrSchemaNewer.
  ///
  /// In zh, this message translates to:
  /// **'备份来自更新版本的 APRSlocus，请先升级应用'**
  String get backupErrSchemaNewer;

  /// No description provided for @backupErrEmpty.
  ///
  /// In zh, this message translates to:
  /// **'备份里没有可导入的内容'**
  String get backupErrEmpty;

  /// No description provided for @backupErrTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'备份文件超过 32 MB，无法读取'**
  String get backupErrTooLarge;

  /// No description provided for @backupErrRead.
  ///
  /// In zh, this message translates to:
  /// **'读取备份文件失败'**
  String get backupErrRead;

  /// No description provided for @backupErrUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'当前平台暂不支持选择文件，请改用剪贴板粘贴'**
  String get backupErrUnsupported;

  /// No description provided for @themeTitle.
  ///
  /// In zh, this message translates to:
  /// **'主题'**
  String get themeTitle;

  /// No description provided for @themeEntryDesc.
  ///
  /// In zh, this message translates to:
  /// **'自定义颜色、图标与文字'**
  String get themeEntryDesc;

  /// No description provided for @themeSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'把界面配色、图标与常用文案改成你自己的'**
  String get themeSubtitle;

  /// No description provided for @themePresets.
  ///
  /// In zh, this message translates to:
  /// **'预设与我的主题'**
  String get themePresets;

  /// No description provided for @themePresetTag.
  ///
  /// In zh, this message translates to:
  /// **'预设'**
  String get themePresetTag;

  /// No description provided for @themeActive.
  ///
  /// In zh, this message translates to:
  /// **'使用中'**
  String get themeActive;

  /// No description provided for @themePresetDefault.
  ///
  /// In zh, this message translates to:
  /// **'默认'**
  String get themePresetDefault;

  /// No description provided for @themePresetOcean.
  ///
  /// In zh, this message translates to:
  /// **'海洋'**
  String get themePresetOcean;

  /// No description provided for @themePresetForest.
  ///
  /// In zh, this message translates to:
  /// **'森林'**
  String get themePresetForest;

  /// No description provided for @themePresetMidnight.
  ///
  /// In zh, this message translates to:
  /// **'暗夜'**
  String get themePresetMidnight;

  /// No description provided for @themePresetSunset.
  ///
  /// In zh, this message translates to:
  /// **'日落'**
  String get themePresetSunset;

  /// No description provided for @themePresetContrast.
  ///
  /// In zh, this message translates to:
  /// **'高对比'**
  String get themePresetContrast;

  /// No description provided for @themeBuiltinHint.
  ///
  /// In zh, this message translates to:
  /// **'预设主题不可修改，复制为我的主题后即可自由编辑'**
  String get themeBuiltinHint;

  /// No description provided for @themeColors.
  ///
  /// In zh, this message translates to:
  /// **'颜色'**
  String get themeColors;

  /// No description provided for @themeColorsDesc.
  ///
  /// In zh, this message translates to:
  /// **'逐项覆写配色；未修改的项跟随默认'**
  String get themeColorsDesc;

  /// No description provided for @themeRadius.
  ///
  /// In zh, this message translates to:
  /// **'卡片圆角'**
  String get themeRadius;

  /// No description provided for @themeRadiusDesc.
  ///
  /// In zh, this message translates to:
  /// **'作用于卡片与输入框（小徽标等不受影响）'**
  String get themeRadiusDesc;

  /// No description provided for @themeIcons.
  ///
  /// In zh, this message translates to:
  /// **'图标'**
  String get themeIcons;

  /// No description provided for @themeIconsDesc.
  ///
  /// In zh, this message translates to:
  /// **'为底部页签与设置入口换图标'**
  String get themeIconsDesc;

  /// No description provided for @themeTexts.
  ///
  /// In zh, this message translates to:
  /// **'文字'**
  String get themeTexts;

  /// No description provided for @themeTextsDesc.
  ///
  /// In zh, this message translates to:
  /// **'覆写常用文案（按钮与错误提示不开放，避免界面变得不可操作）'**
  String get themeTextsDesc;

  /// No description provided for @themeNew.
  ///
  /// In zh, this message translates to:
  /// **'新建主题'**
  String get themeNew;

  /// No description provided for @themeDuplicate.
  ///
  /// In zh, this message translates to:
  /// **'复制为我的主题'**
  String get themeDuplicate;

  /// No description provided for @themeRename.
  ///
  /// In zh, this message translates to:
  /// **'重命名'**
  String get themeRename;

  /// No description provided for @themeDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除主题'**
  String get themeDelete;

  /// No description provided for @themeDeleteConfirm.
  ///
  /// In zh, this message translates to:
  /// **'删除主题「{name}」？此操作无法撤销。'**
  String themeDeleteConfirm(String name);

  /// No description provided for @themeReset.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认'**
  String get themeReset;

  /// No description provided for @themeResetAll.
  ///
  /// In zh, this message translates to:
  /// **'重置本主题'**
  String get themeResetAll;

  /// No description provided for @themeSaved.
  ///
  /// In zh, this message translates to:
  /// **'主题已保存'**
  String get themeSaved;

  /// No description provided for @themeNameHint.
  ///
  /// In zh, this message translates to:
  /// **'主题名称'**
  String get themeNameHint;

  /// No description provided for @themePickColor.
  ///
  /// In zh, this message translates to:
  /// **'选择颜色'**
  String get themePickColor;

  /// No description provided for @themePickIcon.
  ///
  /// In zh, this message translates to:
  /// **'选择图标'**
  String get themePickIcon;

  /// No description provided for @themePickIconSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索图标名（英文）'**
  String get themePickIconSearch;

  /// No description provided for @themeEditText.
  ///
  /// In zh, this message translates to:
  /// **'修改文字'**
  String get themeEditText;

  /// No description provided for @themeTextHint.
  ///
  /// In zh, this message translates to:
  /// **'留空即恢复默认'**
  String get themeTextHint;

  /// No description provided for @themeIconImport.
  ///
  /// In zh, this message translates to:
  /// **'从图片导入'**
  String get themeIconImport;

  /// No description provided for @themeIconImportHint.
  ///
  /// In zh, this message translates to:
  /// **'PNG/JPG/WebP/GIF/BMP/SVG，≤2MB'**
  String get themeIconImportHint;

  /// No description provided for @themeIconImportDone.
  ///
  /// In zh, this message translates to:
  /// **'已导入图标：{name}'**
  String themeIconImportDone(String name);

  /// No description provided for @themeIconWebHint.
  ///
  /// In zh, this message translates to:
  /// **'Web 版不支持导入图片，请使用内置图标库'**
  String get themeIconWebHint;

  /// No description provided for @themeIconErrFormat.
  ///
  /// In zh, this message translates to:
  /// **'不支持的图片格式（支持 PNG/JPG/WebP/GIF/BMP/SVG）'**
  String get themeIconErrFormat;

  /// No description provided for @themeIconErrTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'图片超过 2MB，请先压缩'**
  String get themeIconErrTooLarge;

  /// No description provided for @themeIconErrFailed.
  ///
  /// In zh, this message translates to:
  /// **'导入图标失败'**
  String get themeIconErrFailed;

  /// No description provided for @themeIconErrUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'当前平台不支持导入图片'**
  String get themeIconErrUnsupported;

  /// No description provided for @themeIo.
  ///
  /// In zh, this message translates to:
  /// **'导入与导出'**
  String get themeIo;

  /// No description provided for @themeIoDesc.
  ///
  /// In zh, this message translates to:
  /// **'主题是 JSON 文本，可以分享给别人，也可以手工编辑'**
  String get themeIoDesc;

  /// No description provided for @themeExport.
  ///
  /// In zh, this message translates to:
  /// **'导出此主题'**
  String get themeExport;

  /// No description provided for @themeExportAll.
  ///
  /// In zh, this message translates to:
  /// **'导出全部主题'**
  String get themeExportAll;

  /// No description provided for @themeImport.
  ///
  /// In zh, this message translates to:
  /// **'导入主题'**
  String get themeImport;

  /// No description provided for @themeImportPaste.
  ///
  /// In zh, this message translates to:
  /// **'从剪贴板导入'**
  String get themeImportPaste;

  /// No description provided for @themeImportDone.
  ///
  /// In zh, this message translates to:
  /// **'已导入 {n} 个主题'**
  String themeImportDone(int n);

  /// No description provided for @themeErrNotJson.
  ///
  /// In zh, this message translates to:
  /// **'文件不是有效的 JSON'**
  String get themeErrNotJson;

  /// No description provided for @themeErrNotTheme.
  ///
  /// In zh, this message translates to:
  /// **'这不是 APRSlocus 主题文件'**
  String get themeErrNotTheme;

  /// No description provided for @themeErrSchemaNewer.
  ///
  /// In zh, this message translates to:
  /// **'主题来自更新版本的 APRSlocus，请先升级应用'**
  String get themeErrSchemaNewer;

  /// No description provided for @themeErrEmpty.
  ///
  /// In zh, this message translates to:
  /// **'文件里没有可用的主题'**
  String get themeErrEmpty;

  /// No description provided for @themeFixedPrimary.
  ///
  /// In zh, this message translates to:
  /// **'当前主题已固定主色，请到「主题」页修改'**
  String get themeFixedPrimary;

  /// No description provided for @themeTokenPrimary.
  ///
  /// In zh, this message translates to:
  /// **'主色'**
  String get themeTokenPrimary;

  /// No description provided for @themeTokenSurface.
  ///
  /// In zh, this message translates to:
  /// **'卡片表面'**
  String get themeTokenSurface;

  /// No description provided for @themeTokenBackground.
  ///
  /// In zh, this message translates to:
  /// **'页面背景'**
  String get themeTokenBackground;

  /// No description provided for @themeTokenBackgroundSoft.
  ///
  /// In zh, this message translates to:
  /// **'次层背景'**
  String get themeTokenBackgroundSoft;

  /// No description provided for @themeTokenTextPrimary.
  ///
  /// In zh, this message translates to:
  /// **'主文字'**
  String get themeTokenTextPrimary;

  /// No description provided for @themeTokenTextSecondary.
  ///
  /// In zh, this message translates to:
  /// **'次要文字'**
  String get themeTokenTextSecondary;

  /// No description provided for @themeTokenTextMuted.
  ///
  /// In zh, this message translates to:
  /// **'弱化文字'**
  String get themeTokenTextMuted;

  /// No description provided for @themeTokenDivider.
  ///
  /// In zh, this message translates to:
  /// **'分隔线'**
  String get themeTokenDivider;

  /// No description provided for @themeTokenSuccess.
  ///
  /// In zh, this message translates to:
  /// **'成功/在线'**
  String get themeTokenSuccess;

  /// No description provided for @themeTokenWarning.
  ///
  /// In zh, this message translates to:
  /// **'警告'**
  String get themeTokenWarning;

  /// No description provided for @themeTokenDanger.
  ///
  /// In zh, this message translates to:
  /// **'危险/离线'**
  String get themeTokenDanger;

  /// No description provided for @themeTokenInfo.
  ///
  /// In zh, this message translates to:
  /// **'信息/强调'**
  String get themeTokenInfo;

  /// No description provided for @themeBg.
  ///
  /// In zh, this message translates to:
  /// **'背景图'**
  String get themeBg;

  /// No description provided for @themeBgDesc.
  ///
  /// In zh, this message translates to:
  /// **'用一张图片做整个界面的底；卡片会自动变得半透明'**
  String get themeBgDesc;

  /// No description provided for @themeBgPick.
  ///
  /// In zh, this message translates to:
  /// **'选择图片'**
  String get themeBgPick;

  /// No description provided for @themeBgReplace.
  ///
  /// In zh, this message translates to:
  /// **'更换图片'**
  String get themeBgReplace;

  /// No description provided for @themeBgRemove.
  ///
  /// In zh, this message translates to:
  /// **'移除背景图'**
  String get themeBgRemove;

  /// No description provided for @themeBgOpacity.
  ///
  /// In zh, this message translates to:
  /// **'不透明度'**
  String get themeBgOpacity;

  /// No description provided for @themeBgOpacityDesc.
  ///
  /// In zh, this message translates to:
  /// **'同时决定遮罩浓度：调高更看见图，也更容易看不清文字'**
  String get themeBgOpacityDesc;

  /// No description provided for @themeBgBlur.
  ///
  /// In zh, this message translates to:
  /// **'模糊'**
  String get themeBgBlur;

  /// No description provided for @themeBgBlurDesc.
  ///
  /// In zh, this message translates to:
  /// **'模糊能把照片的细节压掉，让上面的文字更清楚'**
  String get themeBgBlurDesc;

  /// No description provided for @themeBgFit.
  ///
  /// In zh, this message translates to:
  /// **'填充方式'**
  String get themeBgFit;

  /// No description provided for @themeBgFitCover.
  ///
  /// In zh, this message translates to:
  /// **'铺满'**
  String get themeBgFitCover;

  /// No description provided for @themeBgFitContain.
  ///
  /// In zh, this message translates to:
  /// **'完整显示'**
  String get themeBgFitContain;

  /// No description provided for @themeBgFitStretch.
  ///
  /// In zh, this message translates to:
  /// **'拉伸'**
  String get themeBgFitStretch;

  /// No description provided for @themeBgFitTile.
  ///
  /// In zh, this message translates to:
  /// **'平铺'**
  String get themeBgFitTile;

  /// No description provided for @themeBgNone.
  ///
  /// In zh, this message translates to:
  /// **'未设置'**
  String get themeBgNone;

  /// No description provided for @themeBgErrTooLarge.
  ///
  /// In zh, this message translates to:
  /// **'背景图超过 8MB，请先压缩（图标上限是 2MB）'**
  String get themeBgErrTooLarge;

  /// No description provided for @themeBgLocalOnly.
  ///
  /// In zh, this message translates to:
  /// **'背景图只存在本机：主题文件里只记录引用，不含图片本身，分享给别人后对方会看到无背景的主题。'**
  String get themeBgLocalOnly;

  /// No description provided for @themeBgDisabledHint.
  ///
  /// In zh, this message translates to:
  /// **'当前主题未使用背景图，界面底为纯色'**
  String get themeBgDisabledHint;

  /// No description provided for @themeExportWithImages.
  ///
  /// In zh, this message translates to:
  /// **'导出时包含图片'**
  String get themeExportWithImages;

  /// No description provided for @themeExportWithImagesHint.
  ///
  /// In zh, this message translates to:
  /// **'导出文件会包含图片本体（约 {size}），对方导入后能直接看到同样的背景与图标；文件因此不再适合手工编辑。'**
  String themeExportWithImagesHint(String size);

  /// No description provided for @themeExportNoImages.
  ///
  /// In zh, this message translates to:
  /// **'当前主题没有引用图片，导出文件只含配色与文字'**
  String get themeExportNoImages;

  /// No description provided for @themeExportClipboardTooBig.
  ///
  /// In zh, this message translates to:
  /// **'图片较大，无法通过剪贴板传递，请用「导出全部主题」保存为文件'**
  String get themeExportClipboardTooBig;

  /// No description provided for @themeImportImagesSkipped.
  ///
  /// In zh, this message translates to:
  /// **'有 {n} 张图片未导入（过大或格式不支持）'**
  String themeImportImagesSkipped(int n);

  /// No description provided for @backupThemeImagesHint.
  ///
  /// In zh, this message translates to:
  /// **'备份会包含主题引用的图片本体；不包含时，换机恢复后主题会回退成内置图标'**
  String get backupThemeImagesHint;

  /// No description provided for @backupThemeImagesOff.
  ///
  /// In zh, this message translates to:
  /// **'不含图片：备份更小，但换机恢复后主题会缺少背景与自定义图标'**
  String get backupThemeImagesOff;

  /// No description provided for @themeSurface.
  ///
  /// In zh, this message translates to:
  /// **'卡片表面'**
  String get themeSurface;

  /// No description provided for @themeSurfaceDesc.
  ///
  /// In zh, this message translates to:
  /// **'有背景图时，卡片要多透才既看得见图又读得清字'**
  String get themeSurfaceDesc;

  /// No description provided for @themeSurfaceAlpha.
  ///
  /// In zh, this message translates to:
  /// **'不透明度（越低越透）'**
  String get themeSurfaceAlpha;

  /// No description provided for @themeSurfaceAlphaDesc.
  ///
  /// In zh, this message translates to:
  /// **'0.85 左右既保留遮盖力又透出一点背景；低于 0.6 文字容易糊'**
  String get themeSurfaceAlphaDesc;

  /// No description provided for @themeSurfaceNoBg.
  ///
  /// In zh, this message translates to:
  /// **'当前没有背景图，这一项暂时看不出效果'**
  String get themeSurfaceNoBg;

  /// No description provided for @themeLayout.
  ///
  /// In zh, this message translates to:
  /// **'界面松紧与字体'**
  String get themeLayout;

  /// No description provided for @themeLayoutDesc.
  ///
  /// In zh, this message translates to:
  /// **'只作用于卡片与输入框的留白，不改各处细节间距'**
  String get themeLayoutDesc;

  /// No description provided for @themeDensity.
  ///
  /// In zh, this message translates to:
  /// **'松紧'**
  String get themeDensity;

  /// No description provided for @themeDensityCompact.
  ///
  /// In zh, this message translates to:
  /// **'紧凑'**
  String get themeDensityCompact;

  /// No description provided for @themeDensityNormal.
  ///
  /// In zh, this message translates to:
  /// **'标准'**
  String get themeDensityNormal;

  /// No description provided for @themeDensityComfortable.
  ///
  /// In zh, this message translates to:
  /// **'宽松'**
  String get themeDensityComfortable;

  /// No description provided for @themeDensityHint.
  ///
  /// In zh, this message translates to:
  /// **'改的是卡片内边距；若某项看起来没变，说明那处留白是单独写死的'**
  String get themeDensityHint;

  /// No description provided for @themeFont.
  ///
  /// In zh, this message translates to:
  /// **'字体'**
  String get themeFont;

  /// No description provided for @themeFontDefault.
  ///
  /// In zh, this message translates to:
  /// **'跟随系统'**
  String get themeFontDefault;

  /// No description provided for @themeFontSystem.
  ///
  /// In zh, this message translates to:
  /// **'系统界面字体'**
  String get themeFontSystem;

  /// No description provided for @themeFontMono.
  ///
  /// In zh, this message translates to:
  /// **'等宽'**
  String get themeFontMono;

  /// No description provided for @themeFontHint.
  ///
  /// In zh, this message translates to:
  /// **'只使用系统已装的字体；某台设备没装时会自动回退，不会变方框'**
  String get themeFontHint;

  /// No description provided for @themeTabs.
  ///
  /// In zh, this message translates to:
  /// **'强调色'**
  String get themeTabs;

  /// No description provided for @themeTabsDesc.
  ///
  /// In zh, this message translates to:
  /// **'入口卡片的渐变色，以及每个页签自己的强调色'**
  String get themeTabsDesc;

  /// No description provided for @themeUniformAccent.
  ///
  /// In zh, this message translates to:
  /// **'统一入口卡片配色'**
  String get themeUniformAccent;

  /// No description provided for @themeAccentFrom.
  ///
  /// In zh, this message translates to:
  /// **'渐变起始色'**
  String get themeAccentFrom;

  /// No description provided for @themeAccentTo.
  ///
  /// In zh, this message translates to:
  /// **'渐变结束色'**
  String get themeAccentTo;

  /// No description provided for @themeOverridden.
  ///
  /// In zh, this message translates to:
  /// **'已自定义'**
  String get themeOverridden;

  /// No description provided for @themeFollowsPrimary.
  ///
  /// In zh, this message translates to:
  /// **'跟随主色'**
  String get themeFollowsPrimary;

  /// No description provided for @themeBgAlign.
  ///
  /// In zh, this message translates to:
  /// **'对齐'**
  String get themeBgAlign;

  /// No description provided for @themeAlignCenter.
  ///
  /// In zh, this message translates to:
  /// **'居中'**
  String get themeAlignCenter;

  /// No description provided for @themeAlignTop.
  ///
  /// In zh, this message translates to:
  /// **'上'**
  String get themeAlignTop;

  /// No description provided for @themeAlignBottom.
  ///
  /// In zh, this message translates to:
  /// **'下'**
  String get themeAlignBottom;

  /// No description provided for @themeAlignLeft.
  ///
  /// In zh, this message translates to:
  /// **'左'**
  String get themeAlignLeft;

  /// No description provided for @themeAlignRight.
  ///
  /// In zh, this message translates to:
  /// **'右'**
  String get themeAlignRight;

  /// No description provided for @themeAlignTopLeft.
  ///
  /// In zh, this message translates to:
  /// **'左上'**
  String get themeAlignTopLeft;

  /// No description provided for @themeAlignTopRight.
  ///
  /// In zh, this message translates to:
  /// **'右上'**
  String get themeAlignTopRight;

  /// No description provided for @themeAlignBottomLeft.
  ///
  /// In zh, this message translates to:
  /// **'左下'**
  String get themeAlignBottomLeft;

  /// No description provided for @themeAlignBottomRight.
  ///
  /// In zh, this message translates to:
  /// **'右下'**
  String get themeAlignBottomRight;

  /// No description provided for @themeBgScale.
  ///
  /// In zh, this message translates to:
  /// **'缩放'**
  String get themeBgScale;

  /// No description provided for @themeBgScaleDesc.
  ///
  /// In zh, this message translates to:
  /// **'1.0 = 原始尺寸；放大可用于「只取画面一角」'**
  String get themeBgScaleDesc;

  /// No description provided for @themeAuthor.
  ///
  /// In zh, this message translates to:
  /// **'作者'**
  String get themeAuthor;

  /// No description provided for @themeDescription.
  ///
  /// In zh, this message translates to:
  /// **'说明'**
  String get themeDescription;

  /// No description provided for @themeSkinInfo.
  ///
  /// In zh, this message translates to:
  /// **'皮肤信息'**
  String get themeSkinInfo;

  /// No description provided for @themeSkinInfoDesc.
  ///
  /// In zh, this message translates to:
  /// **'分享给别人时，这两项会跟着皮肤一起走'**
  String get themeSkinInfoDesc;

  /// No description provided for @themeAuthorHint.
  ///
  /// In zh, this message translates to:
  /// **'你的呼号或昵称'**
  String get themeAuthorHint;

  /// No description provided for @themeDescHint.
  ///
  /// In zh, this message translates to:
  /// **'一句话说明这套皮肤'**
  String get themeDescHint;

  /// No description provided for @themePreviewSwatches.
  ///
  /// In zh, this message translates to:
  /// **'预览色板'**
  String get themePreviewSwatches;

  /// No description provided for @themePresetGraphite.
  ///
  /// In zh, this message translates to:
  /// **'石墨'**
  String get themePresetGraphite;

  /// No description provided for @themePresetSakura.
  ///
  /// In zh, this message translates to:
  /// **'樱花'**
  String get themePresetSakura;

  /// No description provided for @themePresetTerminal.
  ///
  /// In zh, this message translates to:
  /// **'终端'**
  String get themePresetTerminal;

  /// No description provided for @themePresetAmber.
  ///
  /// In zh, this message translates to:
  /// **'琥珀'**
  String get themePresetAmber;

  /// No description provided for @sysRecentLabel.
  ///
  /// In zh, this message translates to:
  /// **'最近收到'**
  String get sysRecentLabel;

  /// No description provided for @audioWavImportAction.
  ///
  /// In zh, this message translates to:
  /// **'选择 WAV 文件'**
  String get audioWavImportAction;

  /// No description provided for @audioWavExportToDownloads.
  ///
  /// In zh, this message translates to:
  /// **'导出到下载目录'**
  String get audioWavExportToDownloads;

  /// No description provided for @audioWavSavedTo.
  ///
  /// In zh, this message translates to:
  /// **'已保存到 {path}'**
  String audioWavSavedTo(String path);

  /// No description provided for @audioWavCopyPath.
  ///
  /// In zh, this message translates to:
  /// **'复制路径'**
  String get audioWavCopyPath;

  /// No description provided for @audioWavPathCopied.
  ///
  /// In zh, this message translates to:
  /// **'路径已复制'**
  String get audioWavPathCopied;

  /// No description provided for @audioWavCanceled.
  ///
  /// In zh, this message translates to:
  /// **'已取消（未选择文件）'**
  String get audioWavCanceled;

  /// No description provided for @audioWavVerifyFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出前的自检失败：生成的音频解不出本报文（请反馈）'**
  String get audioWavVerifyFailed;

  /// No description provided for @audioWavMobileHint.
  ///
  /// In zh, this message translates to:
  /// **'Android 导出到「下载 / APRSlocusAudio」，无需填路径；可拷到电脑给 Direwolf 或电台。'**
  String get audioWavMobileHint;

  /// No description provided for @audioWavPickHint.
  ///
  /// In zh, this message translates to:
  /// **'桌面端请在下方填写 WAV 路径'**
  String get audioWavPickHint;

  /// No description provided for @audioTxLevel.
  ///
  /// In zh, this message translates to:
  /// **'发射电平'**
  String get audioTxLevel;

  /// No description provided for @audioTxLevelTip.
  ///
  /// In zh, this message translates to:
  /// **'发射前系统会把媒体音量拉到最大、并暂停麦克风采集；峰值太低或削顶都会让对端解不出'**
  String get audioTxLevelTip;

  /// No description provided for @audioTxPeak.
  ///
  /// In zh, this message translates to:
  /// **'峰值 {p}% · {sec}s · 前导 {flags} flag'**
  String audioTxPeak(int p, String sec, int flags);

  /// No description provided for @audioTxLevelClip.
  ///
  /// In zh, this message translates to:
  /// **'波形削顶：请把「输出幅度」调到 0.8 以下（削顶会产生谐波）'**
  String get audioTxLevelClip;

  /// No description provided for @audioTxLevelLow.
  ///
  /// In zh, this message translates to:
  /// **'电平偏低：对方可能解不出，请调高「输出幅度」与设备音量'**
  String get audioTxLevelLow;

  /// No description provided for @audioWiringHint.
  ///
  /// In zh, this message translates to:
  /// **'接电台请用音频线，手机扬声器在 2200Hz 衰减很大。可用「导出」的 WAV 先验证音频通路。'**
  String get audioWiringHint;

  /// No description provided for @packetLimitRf.
  ///
  /// In zh, this message translates to:
  /// **'整包 {bytes} 字节 · 射频单帧上限 {max} 字节'**
  String packetLimitRf(int bytes, int max);

  /// No description provided for @packetLimitIs.
  ///
  /// In zh, this message translates to:
  /// **'整包 {bytes} 字节 · APRS-IS 单行上限 512 字节'**
  String packetLimitIs(int bytes);

  /// No description provided for @packetTcpipWarning.
  ///
  /// In zh, this message translates to:
  /// **'含 TCPIP*：射频上会被自动剔除（那是 APRS-IS 的路径）'**
  String get packetTcpipWarning;

  /// No description provided for @packetSent.
  ///
  /// In zh, this message translates to:
  /// **'已交给链路发送：{line}'**
  String packetSent(String line);

  /// No description provided for @packetSendFailed.
  ///
  /// In zh, this message translates to:
  /// **'未发送：{err}'**
  String packetSendFailed(String err);

  /// No description provided for @tncSerialBaud.
  ///
  /// In zh, this message translates to:
  /// **'串口线速 (bd)'**
  String get tncSerialBaud;

  /// No description provided for @tncSerialBaudTip.
  ///
  /// In zh, this message translates to:
  /// **'串口线与电台数据口必须同速，否则收不到。常见 9600 / 19200 / 38400 / 115200。'**
  String get tncSerialBaudTip;

  /// No description provided for @tncSerialBaudHint.
  ///
  /// In zh, this message translates to:
  /// **'改完线速后需要重新连接才会生效（点「下发参数」会自动重连一次）'**
  String get tncSerialBaudHint;

  /// No description provided for @tncSerialBaudBluetooth.
  ///
  /// In zh, this message translates to:
  /// **'当前绑的是蓝牙设备：蓝牙 SPP 没有波特率概念，此项不生效'**
  String get tncSerialBaudBluetooth;

  /// No description provided for @uiMaterial.
  ///
  /// In zh, this message translates to:
  /// **'界面材质'**
  String get uiMaterial;

  /// No description provided for @uiMaterialDesc.
  ///
  /// In zh, this message translates to:
  /// **'让卡片、顶栏与弹窗半透明，并在它们背后做真实模糊'**
  String get uiMaterialDesc;

  /// No description provided for @uiMaterialOff.
  ///
  /// In zh, this message translates to:
  /// **'关闭（实色）'**
  String get uiMaterialOff;

  /// No description provided for @uiMaterialOffDesc.
  ///
  /// In zh, this message translates to:
  /// **'表面实色，与旧版完全一致'**
  String get uiMaterialOffDesc;

  /// No description provided for @uiMaterialGlass.
  ///
  /// In zh, this message translates to:
  /// **'磨砂玻璃'**
  String get uiMaterialGlass;

  /// No description provided for @uiMaterialGlassDesc.
  ///
  /// In zh, this message translates to:
  /// **'更透、模糊更强：像 Windows 11 的亚克力（Acrylic）'**
  String get uiMaterialGlassDesc;

  /// No description provided for @uiMaterialMica.
  ///
  /// In zh, this message translates to:
  /// **'云母'**
  String get uiMaterialMica;

  /// No description provided for @uiMaterialMicaDesc.
  ///
  /// In zh, this message translates to:
  /// **'更实、模糊较轻，带一层主色色调：像 Windows 11 的云母（Mica）'**
  String get uiMaterialMicaDesc;

  /// No description provided for @uiMaterialHint.
  ///
  /// In zh, this message translates to:
  /// **'材质只作用于应用自己的表面（卡片、顶栏、导航栏、弹窗、地图浮层），不是系统窗口的透明。模糊要占显卡：旧机型上可能不如关闭时顺滑。'**
  String get uiMaterialHint;

  /// No description provided for @uiMaterialBgHint.
  ///
  /// In zh, this message translates to:
  /// **'当前主题用了背景图：材质不再另画底色，只把顶栏与浮层做成磨砂。'**
  String get uiMaterialBgHint;

  /// No description provided for @uiMaterialPreview.
  ///
  /// In zh, this message translates to:
  /// **'预览'**
  String get uiMaterialPreview;

  /// No description provided for @uiLayout.
  ///
  /// In zh, this message translates to:
  /// **'界面布局'**
  String get uiLayout;

  /// No description provided for @uiLayoutDesc.
  ///
  /// In zh, this message translates to:
  /// **'2.0 把地图当成整个界面的底：其余页面收进底部可上滑的卡片'**
  String get uiLayoutDesc;

  /// No description provided for @uiLayoutClassic.
  ///
  /// In zh, this message translates to:
  /// **'经典布局（1.0）'**
  String get uiLayoutClassic;

  /// No description provided for @uiLayoutClassicDesc.
  ///
  /// In zh, this message translates to:
  /// **'宽屏左侧栏 + 窄屏底部导航，与旧版完全一致'**
  String get uiLayoutClassicDesc;

  /// No description provided for @uiLayoutSheet.
  ///
  /// In zh, this message translates to:
  /// **'地图为基底（2.0）'**
  String get uiLayoutSheet;

  /// No description provided for @uiLayoutSheetDesc.
  ///
  /// In zh, this message translates to:
  /// **'地图常驻整屏；台站 / 消息 / 数据包 / 设置装进底部可拖拽卡片，上滑或点把手即可展开'**
  String get uiLayoutSheetDesc;

  /// No description provided for @uiLayoutHint.
  ///
  /// In zh, this message translates to:
  /// **'切换后立即生效，两种布局的设置各自保留；卡片收起时地图上的按钮会自动上移'**
  String get uiLayoutHint;

  /// No description provided for @linkNotConnected.
  ///
  /// In zh, this message translates to:
  /// **'未连接'**
  String get linkNotConnected;

  /// No description provided for @linkTapForSettings.
  ///
  /// In zh, this message translates to:
  /// **'点一下查看服务器设置'**
  String get linkTapForSettings;

  /// No description provided for @uiMaterialGlassFull.
  ///
  /// In zh, this message translates to:
  /// **'满血磨砂玻璃'**
  String get uiMaterialGlassFull;

  /// No description provided for @uiMaterialGlassFullDesc.
  ///
  /// In zh, this message translates to:
  /// **'最透、最糊，而且小组件也一起糊（工具钮 / 图例 / 小提示都有磨砂）， 观感最重，也最吃显卡'**
  String get uiMaterialGlassFullDesc;

  /// No description provided for @posAccuracy.
  ///
  /// In zh, this message translates to:
  /// **'位置精度'**
  String get posAccuracy;

  /// No description provided for @locationStill.
  ///
  /// In zh, this message translates to:
  /// **'静止'**
  String get locationStill;

  /// No description provided for @dataSourceAudioShort.
  ///
  /// In zh, this message translates to:
  /// **'音频'**
  String get dataSourceAudioShort;

  /// No description provided for @historyTracks.
  ///
  /// In zh, this message translates to:
  /// **'历史轨迹'**
  String get historyTracks;

  /// No description provided for @historyTracksDesc.
  ///
  /// In zh, this message translates to:
  /// **'按天记录自己的速度与里程，保存在本机'**
  String get historyTracksDesc;

  /// No description provided for @historyEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有历史轨迹。开始定位并移动后会自动记录。'**
  String get historyEmpty;

  /// No description provided for @historyTotalDistance.
  ///
  /// In zh, this message translates to:
  /// **'总里程'**
  String get historyTotalDistance;

  /// No description provided for @historyMaxSpeed.
  ///
  /// In zh, this message translates to:
  /// **'最高速度'**
  String get historyMaxSpeed;

  /// No description provided for @historyMovingTime.
  ///
  /// In zh, this message translates to:
  /// **'移动时长'**
  String get historyMovingTime;

  /// No description provided for @historyPoints.
  ///
  /// In zh, this message translates to:
  /// **'轨迹点'**
  String get historyPoints;

  /// No description provided for @historyClearDay.
  ///
  /// In zh, this message translates to:
  /// **'删除这一天的记录'**
  String get historyClearDay;

  /// No description provided for @historyCleared.
  ///
  /// In zh, this message translates to:
  /// **'已删除该天记录'**
  String get historyCleared;

  /// No description provided for @historyClearAll.
  ///
  /// In zh, this message translates to:
  /// **'清空全部历史轨迹'**
  String get historyClearAll;

  /// No description provided for @historyClearAllConfirm.
  ///
  /// In zh, this message translates to:
  /// **'确定要清空全部历史轨迹吗？此操作无法撤销。'**
  String get historyClearAllConfirm;

  /// No description provided for @historyClearedAll.
  ///
  /// In zh, this message translates to:
  /// **'已清空全部历史轨迹'**
  String get historyClearedAll;

  /// No description provided for @sensorAssist.
  ///
  /// In zh, this message translates to:
  /// **'传感器辅助定位'**
  String get sensorAssist;

  /// No description provided for @sensorAssistDesc.
  ///
  /// In zh, this message translates to:
  /// **'用加速度计判断是否真的在移动、用指南针补正低速航向，让轨迹打点更准（仅 Android 生效）。'**
  String get sensorAssistDesc;

  /// No description provided for @historyTapDay.
  ///
  /// In zh, this message translates to:
  /// **'点按某一天可查看地图与回放'**
  String get historyTapDay;

  /// No description provided for @historyPlay.
  ///
  /// In zh, this message translates to:
  /// **'播放'**
  String get historyPlay;

  /// No description provided for @historyPause.
  ///
  /// In zh, this message translates to:
  /// **'暂停'**
  String get historyPause;

  /// No description provided for @historyReplay.
  ///
  /// In zh, this message translates to:
  /// **'重播'**
  String get historyReplay;

  /// No description provided for @historyFollow.
  ///
  /// In zh, this message translates to:
  /// **'跟随'**
  String get historyFollow;

  /// No description provided for @locationCoarse.
  ///
  /// In zh, this message translates to:
  /// **'网络定位（粗）'**
  String get locationCoarse;

  /// No description provided for @locModeNetHint.
  ///
  /// In zh, this message translates to:
  /// **'网络/基站定位误差常在几百米。为免地图上的「我」来回跳，只有 GPS 停更 5 分钟后才用它兜底。'**
  String get locModeNetHint;

  /// No description provided for @tierMinDist.
  ///
  /// In zh, this message translates to:
  /// **'移动距离 (米)'**
  String get tierMinDist;

  /// No description provided for @tierMinDistHint.
  ///
  /// In zh, this message translates to:
  /// **'自上次上报以来移动超过这个距离，就补报一次；0 = 关闭（只按间隔）'**
  String get tierMinDistHint;

  /// No description provided for @orMoveM.
  ///
  /// In zh, this message translates to:
  /// **'或移动 {dist} m'**
  String orMoveM(String dist);

  /// No description provided for @tierMinTurn.
  ///
  /// In zh, this message translates to:
  /// **'航向变化 (度)'**
  String get tierMinTurn;

  /// No description provided for @tierMinTurnHint.
  ///
  /// In zh, this message translates to:
  /// **'转过这个角度就补报一次（可填 10~180）；0 = 关闭。只在行驶中生效（停着不动时航向是噪声）'**
  String get tierMinTurnHint;

  /// No description provided for @orTurnDeg.
  ///
  /// In zh, this message translates to:
  /// **'或转 {deg}°'**
  String orTurnDeg(String deg);

  /// No description provided for @inputTapHint.
  ///
  /// In zh, this message translates to:
  /// **'点击输入'**
  String get inputTapHint;

  /// No description provided for @callCommentEmpty.
  ///
  /// In zh, this message translates to:
  /// **'未填写 · 点这里输入'**
  String get callCommentEmpty;

  /// No description provided for @noticeTitle.
  ///
  /// In zh, this message translates to:
  /// **'公告'**
  String get noticeTitle;

  /// No description provided for @noticeEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无公告'**
  String get noticeEmpty;

  /// No description provided for @noticeLoading.
  ///
  /// In zh, this message translates to:
  /// **'正在获取…'**
  String get noticeLoading;

  /// No description provided for @noticeReadMore.
  ///
  /// In zh, this message translates to:
  /// **'查看全文'**
  String get noticeReadMore;

  /// No description provided for @noticeCached.
  ///
  /// In zh, this message translates to:
  /// **'缓存 · {ago}'**
  String noticeCached(String ago);

  /// No description provided for @noticeOfflineCache.
  ///
  /// In zh, this message translates to:
  /// **'离线缓存 · {time}（联网后会自动更新）'**
  String noticeOfflineCache(String time);

  /// No description provided for @timeJustNow.
  ///
  /// In zh, this message translates to:
  /// **'刚刚'**
  String get timeJustNow;

  /// No description provided for @refresh.
  ///
  /// In zh, this message translates to:
  /// **'刷新'**
  String get refresh;

  /// No description provided for @noticeEntryDesc.
  ///
  /// In zh, this message translates to:
  /// **'查看官网发布的最新公告'**
  String get noticeEntryDesc;

  /// No description provided for @ossLicenseSection.
  ///
  /// In zh, this message translates to:
  /// **'开源与许可'**
  String get ossLicenseSection;

  /// No description provided for @creditsSection.
  ///
  /// In zh, this message translates to:
  /// **'致谢名单'**
  String get creditsSection;

  /// No description provided for @guideTitle.
  ///
  /// In zh, this message translates to:
  /// **'功能引导'**
  String get guideTitle;

  /// No description provided for @guideGotIt.
  ///
  /// In zh, this message translates to:
  /// **'知道了'**
  String get guideGotIt;

  /// No description provided for @guideShowAgain.
  ///
  /// In zh, this message translates to:
  /// **'重看本页引导'**
  String get guideShowAgain;

  /// No description provided for @guideHomeTitle.
  ///
  /// In zh, this message translates to:
  /// **'主页 · 地图与台站'**
  String get guideHomeTitle;

  /// No description provided for @guideHomeBody.
  ///
  /// In zh, this message translates to:
  /// **'点一个台站看它的轨迹与详情；底部按钮把你的位置发出去（需先连接）。'**
  String get guideHomeBody;

  /// No description provided for @guideImmersiveTitle.
  ///
  /// In zh, this message translates to:
  /// **'沉浸地图'**
  String get guideImmersiveTitle;

  /// No description provided for @guideImmersiveBody.
  ///
  /// In zh, this message translates to:
  /// **'全屏看台站：双指缩放、单指拖动，左下角可切换「跟随自己」，左上角返回。'**
  String get guideImmersiveBody;

  /// No description provided for @guideMessagesTitle.
  ///
  /// In zh, this message translates to:
  /// **'消息'**
  String get guideMessagesTitle;

  /// No description provided for @guideMessagesBody.
  ///
  /// In zh, this message translates to:
  /// **'输入呼号即可开聊；右上角能建群组、发广播。收不到回复时，先确认顶部已连接。'**
  String get guideMessagesBody;

  /// No description provided for @guideDeviceTitle.
  ///
  /// In zh, this message translates to:
  /// **'设备与数据源'**
  String get guideDeviceTitle;

  /// No description provided for @guideDeviceBody.
  ///
  /// In zh, this message translates to:
  /// **'选数据从哪来（APRS-IS / TNC / 声卡）以及用哪条链路发射。蓝牙 TNC 要先去「设备」子页配对。'**
  String get guideDeviceBody;

  /// No description provided for @guideSettingsTitle.
  ///
  /// In zh, this message translates to:
  /// **'设置'**
  String get guideSettingsTitle;

  /// No description provided for @guideSettingsBody.
  ///
  /// In zh, this message translates to:
  /// **'八类入口：电台、信标、连接、显示、设备、数据、高级、更新。改完的设置立刻生效，不需要重启。'**
  String get guideSettingsBody;

  /// No description provided for @guideOfflineMapTitle.
  ///
  /// In zh, this message translates to:
  /// **'离线地图'**
  String get guideOfflineMapTitle;

  /// No description provided for @guideOfflineMapBody.
  ///
  /// In zh, this message translates to:
  /// **'框选一块区域下载瓦片，没网也能看地图。下载可随时暂停，之后接着下。'**
  String get guideOfflineMapBody;

  /// No description provided for @guideLogTitle.
  ///
  /// In zh, this message translates to:
  /// **'系统日志'**
  String get guideLogTitle;

  /// No description provided for @guideLogBody.
  ///
  /// In zh, this message translates to:
  /// **'收发包与链路事件都记在这里。排查问题时先看这儿，右上角可以复制全部日志。'**
  String get guideLogBody;

  /// No description provided for @guideBackupTitle.
  ///
  /// In zh, this message translates to:
  /// **'备份与恢复'**
  String get guideBackupTitle;

  /// No description provided for @guideBackupBody.
  ///
  /// In zh, this message translates to:
  /// **'导出设置文件，换机后一键恢复。瓦片与翻译缓存不在备份内，需要重新下载。'**
  String get guideBackupBody;

  /// No description provided for @guideExportAdifTitle.
  ///
  /// In zh, this message translates to:
  /// **'导出 ADIF'**
  String get guideExportAdifTitle;

  /// No description provided for @guideExportAdifBody.
  ///
  /// In zh, this message translates to:
  /// **'把收到的台站位置导成 ADIF 文件，供日志软件导入。可选时间范围与模式。'**
  String get guideExportAdifBody;

  /// No description provided for @guidePacketsTitle.
  ///
  /// In zh, this message translates to:
  /// **'数据包'**
  String get guidePacketsTitle;

  /// No description provided for @guidePacketsBody.
  ///
  /// In zh, this message translates to:
  /// **'原始收发报文列表，用来核对解析结果。点一行可以看到完整内容。'**
  String get guidePacketsBody;

  /// No description provided for @guideResetRow.
  ///
  /// In zh, this message translates to:
  /// **'重新查看功能引导'**
  String get guideResetRow;

  /// No description provided for @guideResetTitle.
  ///
  /// In zh, this message translates to:
  /// **'重新查看功能引导？'**
  String get guideResetTitle;

  /// No description provided for @guideResetConfirm.
  ///
  /// In zh, this message translates to:
  /// **'清空「已看过」记录，各页顶部的小提示卡会再出现一次。'**
  String get guideResetConfirm;

  /// No description provided for @guideResetButton.
  ///
  /// In zh, this message translates to:
  /// **'重新显示'**
  String get guideResetButton;

  /// No description provided for @guideResetDone.
  ///
  /// In zh, this message translates to:
  /// **'功能引导已重置'**
  String get guideResetDone;

  /// No description provided for @guideStationsTitle.
  ///
  /// In zh, this message translates to:
  /// **'台站列表'**
  String get guideStationsTitle;

  /// No description provided for @guideStationsBody.
  ///
  /// In zh, this message translates to:
  /// **'收到的台站都在这里，可搜索、排序、按距离筛选；列表与地图共用同一份筛选条件。'**
  String get guideStationsBody;

  /// No description provided for @guideTrackHistoryTitle.
  ///
  /// In zh, this message translates to:
  /// **'轨迹回放'**
  String get guideTrackHistoryTitle;

  /// No description provided for @guideTrackHistoryBody.
  ///
  /// In zh, this message translates to:
  /// **'按日期回放某个台站当天走过的路线，拖动时间轴可以看每一段。'**
  String get guideTrackHistoryBody;

  /// No description provided for @guideThemeTitle.
  ///
  /// In zh, this message translates to:
  /// **'主题与界面'**
  String get guideThemeTitle;

  /// No description provided for @guideThemeBody.
  ///
  /// In zh, this message translates to:
  /// **'换配色、背景图、界面材质与缩放；改完立刻生效，可以在同一页对比。'**
  String get guideThemeBody;

  /// No description provided for @guideTranslateTitle.
  ///
  /// In zh, this message translates to:
  /// **'翻译'**
  String get guideTranslateTitle;

  /// No description provided for @guideTranslateBody.
  ///
  /// In zh, this message translates to:
  /// **'设置聊天自动翻译的目标语言与接口。没配接口时不会翻译，这里会说明怎么配。'**
  String get guideTranslateBody;

  /// No description provided for @guideAudioTitle.
  ///
  /// In zh, this message translates to:
  /// **'声卡 TNC'**
  String get guideAudioTitle;

  /// No description provided for @guideAudioBody.
  ///
  /// In zh, this message translates to:
  /// **'用耳机口 / 声卡收发 AFSK 报文：选音频设备、调音量与增益，先「测试音」再连接。'**
  String get guideAudioBody;

  /// No description provided for @guideTncDeviceTitle.
  ///
  /// In zh, this message translates to:
  /// **'蓝牙 TNC'**
  String get guideTncDeviceTitle;

  /// No description provided for @guideTncDeviceBody.
  ///
  /// In zh, this message translates to:
  /// **'搜索并配对蓝牙 TNC；配对后回到「链路」页把它选作数据来源。'**
  String get guideTncDeviceBody;

  /// No description provided for @guidePkwdwplTitle.
  ///
  /// In zh, this message translates to:
  /// **'航点 连接器'**
  String get guidePkwdwplTitle;

  /// No description provided for @guidePkwdwplBody.
  ///
  /// In zh, this message translates to:
  /// **'通过串口读取电台输出的航点语句（\$PKWDWPL / \$GPWPL）：选端口与波特率，连上后地图上会出现对方台站。'**
  String get guidePkwdwplBody;

  /// No description provided for @guideMoreInSettings.
  ///
  /// In zh, this message translates to:
  /// **'之后可在「设置 → 重新查看功能引导」里再看'**
  String get guideMoreInSettings;

  /// No description provided for @beaconCoarseFix.
  ///
  /// In zh, this message translates to:
  /// **'网络定位中 · 暂不自动上报'**
  String get beaconCoarseFix;

  /// No description provided for @beaconCoarseHint.
  ///
  /// In zh, this message translates to:
  /// **'当前是网络定位（误差常达几百米），自动上报已暂停，GPS 恢复后继续。'**
  String get beaconCoarseHint;

  /// No description provided for @locationGarmin.
  ///
  /// In zh, this message translates to:
  /// **'佳明 LiveTrack'**
  String get locationGarmin;

  /// No description provided for @hrCardTitle.
  ///
  /// In zh, this message translates to:
  /// **'心率'**
  String get hrCardTitle;

  /// No description provided for @hrCardSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'蓝牙心率带（标准心率服务），可随信标一起上报'**
  String get hrCardSubtitle;

  /// No description provided for @hrIncludeInBeacon.
  ///
  /// In zh, this message translates to:
  /// **'信标附带心率'**
  String get hrIncludeInBeacon;

  /// No description provided for @hrIncludeHint.
  ///
  /// In zh, this message translates to:
  /// **'开启后在位置备注里加 HR=nn；没有读数时不发 HR=0，避免被当成「心率 0」。'**
  String get hrIncludeHint;

  /// No description provided for @hrConnected.
  ///
  /// In zh, this message translates to:
  /// **'已连接 {name}'**
  String hrConnected(Object name);

  /// No description provided for @hrWaitReading.
  ///
  /// In zh, this message translates to:
  /// **'等待读数（把心率带贴紧皮肤）'**
  String get hrWaitReading;

  /// No description provided for @hrSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索心率设备'**
  String get hrSearch;

  /// No description provided for @hrScanning.
  ///
  /// In zh, this message translates to:
  /// **'正在搜索…'**
  String get hrScanning;

  /// No description provided for @hrStopScan.
  ///
  /// In zh, this message translates to:
  /// **'停止搜索'**
  String get hrStopScan;

  /// No description provided for @hrNoDevice.
  ///
  /// In zh, this message translates to:
  /// **'没有找到心率设备。确认心率带正在广播（多数胸带贴上电极片就开始广播），并让它离手机近一些。'**
  String get hrNoDevice;

  /// No description provided for @hrConnect.
  ///
  /// In zh, this message translates to:
  /// **'连接'**
  String get hrConnect;

  /// No description provided for @hrDisconnect.
  ///
  /// In zh, this message translates to:
  /// **'断开'**
  String get hrDisconnect;

  /// No description provided for @hrForget.
  ///
  /// In zh, this message translates to:
  /// **'忘记该设备'**
  String get hrForget;

  /// No description provided for @hrNotSupported.
  ///
  /// In zh, this message translates to:
  /// **'本机不支持蓝牙心率（该功能在 Android / iOS 版提供）'**
  String get hrNotSupported;

  /// No description provided for @hrConflictWithTnc.
  ///
  /// In zh, this message translates to:
  /// **'这个设备正被 TNC / 航点 的蓝牙链路使用，不能同时当心率带'**
  String get hrConflictWithTnc;

  /// No description provided for @hrStrapHint.
  ///
  /// In zh, this message translates to:
  /// **'支持标准心率服务（0x180D）的胸带 / 臂带都行，如 Polar H10、Garmin HRM。心率走 BLE，与 TNC 不冲突。'**
  String get hrStrapHint;

  /// No description provided for @garminCardTitle.
  ///
  /// In zh, this message translates to:
  /// **'佳明 LiveTrack'**
  String get garminCardTitle;

  /// No description provided for @garminCardSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'把佳明手表的活动实时位置接进来，随信标上报'**
  String get garminCardSubtitle;

  /// No description provided for @garminUrlLabel.
  ///
  /// In zh, this message translates to:
  /// **'分享链接'**
  String get garminUrlLabel;

  /// No description provided for @garminPaste.
  ///
  /// In zh, this message translates to:
  /// **'从剪贴板粘贴'**
  String get garminPaste;

  /// No description provided for @garminStart.
  ///
  /// In zh, this message translates to:
  /// **'开始追踪'**
  String get garminStart;

  /// No description provided for @garminStop.
  ///
  /// In zh, this message translates to:
  /// **'停止追踪'**
  String get garminStop;

  /// No description provided for @garminRunning.
  ///
  /// In zh, this message translates to:
  /// **'追踪中'**
  String get garminRunning;

  /// No description provided for @garminStats.
  ///
  /// In zh, this message translates to:
  /// **'已转发 {n} 个点 · 最后更新 {t}'**
  String garminStats(Object n, Object t);

  /// No description provided for @garminBadUrl.
  ///
  /// In zh, this message translates to:
  /// **'链接格式不对。请粘贴完整的 LiveTrack 分享链接（含 /session/…/token/…）'**
  String get garminBadUrl;

  /// No description provided for @garminNoPoints.
  ///
  /// In zh, this message translates to:
  /// **'还没有取到点。活动可能刚开始，或链接已过期。'**
  String get garminNoPoints;

  /// No description provided for @garminError.
  ///
  /// In zh, this message translates to:
  /// **'抓取失败：{error}'**
  String garminError(Object error);

  /// No description provided for @garminHowTo.
  ///
  /// In zh, this message translates to:
  /// **'在佳明 Connect App 打开活动 → 分享 → 选「APRSlocus」，链接会自动填入并开始追踪；也可手动粘贴。'**
  String get garminHowTo;

  /// No description provided for @garminSharedToast.
  ///
  /// In zh, this message translates to:
  /// **'已收到佳明分享链接'**
  String get garminSharedToast;

  /// No description provided for @garminOpen.
  ///
  /// In zh, this message translates to:
  /// **'去设置'**
  String get garminOpen;

  /// No description provided for @garminWebUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'Web 版不支持（浏览器的跨域限制），请在 Android / Windows 版使用'**
  String get garminWebUnsupported;

  /// No description provided for @hrForTncNote.
  ///
  /// In zh, this message translates to:
  /// **'心率带与 TNC 用的是两套蓝牙（BLE / 经典），可以同时连接'**
  String get hrForTncNote;

  /// No description provided for @garminUrlHint.
  ///
  /// In zh, this message translates to:
  /// **'livetrack.garmin.com/session/…/token/…'**
  String get garminUrlHint;

  /// No description provided for @beaconGarminSource.
  ///
  /// In zh, this message translates to:
  /// **'佳明 LiveTrack 上报中'**
  String get beaconGarminSource;

  /// No description provided for @beaconGarminNext.
  ///
  /// In zh, this message translates to:
  /// **'佳明上报 · {s} · ❤{hr}'**
  String beaconGarminNext(String s, String hr);

  /// No description provided for @posSourceLabel.
  ///
  /// In zh, this message translates to:
  /// **'位置来源'**
  String get posSourceLabel;

  /// No description provided for @hrSourceLabel.
  ///
  /// In zh, this message translates to:
  /// **'心率来源'**
  String get hrSourceLabel;

  /// No description provided for @ownSourcePhoneGps.
  ///
  /// In zh, this message translates to:
  /// **'手机 GPS'**
  String get ownSourcePhoneGps;

  /// No description provided for @positionBeaconDetail.
  ///
  /// In zh, this message translates to:
  /// **'位置信标 · 网格 {grid} · {detail}'**
  String positionBeaconDetail(String grid, String detail);

  /// No description provided for @beaconAttachedHr.
  ///
  /// In zh, this message translates to:
  /// **'心率 {hr}'**
  String beaconAttachedHr(String hr);

  /// No description provided for @beaconAttachedNone.
  ///
  /// In zh, this message translates to:
  /// **'未附带心率'**
  String get beaconAttachedNone;

  /// No description provided for @posSourceIdle.
  ///
  /// In zh, this message translates to:
  /// **'未追踪（未启动定位）'**
  String get posSourceIdle;

  /// No description provided for @ownSourceGarminLive.
  ///
  /// In zh, this message translates to:
  /// **'追踪中（手机 GPS 已让位）'**
  String get ownSourceGarminLive;

  /// No description provided for @ownSourceGarminStale.
  ///
  /// In zh, this message translates to:
  /// **'链接有效，但佳明没有新点（暂时用不到）'**
  String get ownSourceGarminStale;

  /// No description provided for @ownSourceHrIdle.
  ///
  /// In zh, this message translates to:
  /// **'未连接（点一下连接心率带）'**
  String get ownSourceHrIdle;

  /// No description provided for @hrLineHr.
  ///
  /// In zh, this message translates to:
  /// **'心率 {hr}'**
  String hrLineHr(String hr);

  /// No description provided for @garminShareNoLink.
  ///
  /// In zh, this message translates to:
  /// **'分享的内容里没有找到佳明 LiveTrack 链接'**
  String get garminShareNoLink;

  /// No description provided for @hrFromGarmin.
  ///
  /// In zh, this message translates to:
  /// **'心率来自佳明 LiveTrack（手表）'**
  String get hrFromGarmin;

  /// No description provided for @sourceMovedHint.
  ///
  /// In zh, this message translates to:
  /// **'电台链路（TNC、WLAN 电台、声卡）在「设置 → 设备」里启用'**
  String get sourceMovedHint;

  /// No description provided for @posSourcePrecedence.
  ///
  /// In zh, this message translates to:
  /// **'同时可用时的优先级：模拟/手动位置 › 外接 GPS 模块 › 佳明（手表有实时数据时）› 手机 GPS'**
  String get posSourcePrecedence;

  /// No description provided for @posSourceUsing.
  ///
  /// In zh, this message translates to:
  /// **'当前使用：{src}'**
  String posSourceUsing(String src);

  /// No description provided for @posSrcSim.
  ///
  /// In zh, this message translates to:
  /// **'模拟/手动位置'**
  String get posSrcSim;

  /// No description provided for @posSrcGarmin.
  ///
  /// In zh, this message translates to:
  /// **'佳明 LiveTrack'**
  String get posSrcGarmin;

  /// No description provided for @posSrcPhone.
  ///
  /// In zh, this message translates to:
  /// **'手机 GPS'**
  String get posSrcPhone;

  /// No description provided for @posSrcNone.
  ///
  /// In zh, this message translates to:
  /// **'未定位'**
  String get posSrcNone;

  /// No description provided for @garminNotStarted.
  ///
  /// In zh, this message translates to:
  /// **'未开启追踪'**
  String get garminNotStarted;

  /// No description provided for @garminAutoFilled.
  ///
  /// In zh, this message translates to:
  /// **'已自动填入分享链接'**
  String get garminAutoFilled;

  /// No description provided for @garminLinkOk.
  ///
  /// In zh, this message translates to:
  /// **'链接有效'**
  String get garminLinkOk;

  /// No description provided for @beaconForceCoarse.
  ///
  /// In zh, this message translates to:
  /// **'强制接受网络定位自动上报'**
  String get beaconForceCoarse;

  /// No description provided for @beaconForceCoarseHint.
  ///
  /// In zh, this message translates to:
  /// **'默认不开：网络定位误差常达几百米，自动发出去等于误报坐标。没有 GPS 的设备才建议打开。'**
  String get beaconForceCoarseHint;

  /// No description provided for @beaconCoarseForced.
  ///
  /// In zh, this message translates to:
  /// **'网络定位（粗）· {s}'**
  String beaconCoarseForced(String s);

  /// No description provided for @beaconCoarseForcedNote.
  ///
  /// In zh, this message translates to:
  /// **'正在用网络定位（粗）上报'**
  String get beaconCoarseForcedNote;

  /// No description provided for @advancedMenu.
  ///
  /// In zh, this message translates to:
  /// **'高级设置'**
  String get advancedMenu;

  /// No description provided for @aprsStatus.
  ///
  /// In zh, this message translates to:
  /// **'独立状态报文'**
  String get aprsStatus;

  /// No description provided for @aprsStatusHint.
  ///
  /// In zh, this message translates to:
  /// **'这里发一条独立的状态报文（> 开头、不含坐标、不影响位置），与上面备注是两条报文。留空用内置在线帧。'**
  String get aprsStatusHint;

  /// No description provided for @beaconAltLabel.
  ///
  /// In zh, this message translates to:
  /// **'高度（米，留空跟随定位）'**
  String get beaconAltLabel;

  /// No description provided for @beaconAltNone.
  ///
  /// In zh, this message translates to:
  /// **'随定位自动发送 · 当前没有海拔'**
  String get beaconAltNone;

  /// No description provided for @beaconAltTip.
  ///
  /// In zh, this message translates to:
  /// **'填了用手填海拔，留空跟随定位。发送时按英尺编成 /A=aaaaaa，与 PHG 的天线高度不是一个量。'**
  String get beaconAltTip;

  /// No description provided for @beaconAltWillSend.
  ///
  /// In zh, this message translates to:
  /// **'当前将发出：'**
  String get beaconAltWillSend;

  /// No description provided for @beaconAntHeightLabel.
  ///
  /// In zh, this message translates to:
  /// **'天线高度（英尺）'**
  String get beaconAntHeightLabel;

  /// No description provided for @beaconGainLabel.
  ///
  /// In zh, this message translates to:
  /// **'增益（dB）'**
  String get beaconGainLabel;

  /// No description provided for @beaconPhgPreview.
  ///
  /// In zh, this message translates to:
  /// **'报文中将包含：{phg}'**
  String beaconPhgPreview(String phg);

  /// No description provided for @beaconPhgTip.
  ///
  /// In zh, this message translates to:
  /// **'功率 / 天线高度 / 增益同属一个 PHG 字段，填一项就一起发出。功率按实际值取最大档，不要虚报。'**
  String get beaconPhgTip;

  /// No description provided for @beaconPhgOverrideHint.
  ///
  /// In zh, this message translates to:
  /// **'设置 PHG 后，位置报文中的速度、航向（方位角）会被 PHG 替代，无法显示。'**
  String get beaconPhgOverrideHint;

  /// No description provided for @phgTitle.
  ///
  /// In zh, this message translates to:
  /// **'PHG 天线信息'**
  String get phgTitle;

  /// No description provided for @phgPower.
  ///
  /// In zh, this message translates to:
  /// **'功率'**
  String get phgPower;

  /// No description provided for @phgHeight.
  ///
  /// In zh, this message translates to:
  /// **'天线高度'**
  String get phgHeight;

  /// No description provided for @phgGain.
  ///
  /// In zh, this message translates to:
  /// **'增益'**
  String get phgGain;

  /// No description provided for @phgDirection.
  ///
  /// In zh, this message translates to:
  /// **'方向'**
  String get phgDirection;

  /// No description provided for @phgOmni.
  ///
  /// In zh, this message translates to:
  /// **'全向'**
  String get phgOmni;

  /// No description provided for @beaconPowerLabel.
  ///
  /// In zh, this message translates to:
  /// **'功率（瓦）'**
  String get beaconPowerLabel;

  /// No description provided for @txButton.
  ///
  /// In zh, this message translates to:
  /// **'发射'**
  String get txButton;

  /// No description provided for @txPartPosition.
  ///
  /// In zh, this message translates to:
  /// **'位置报文'**
  String get txPartPosition;

  /// No description provided for @txPartStatus.
  ///
  /// In zh, this message translates to:
  /// **'状态报文'**
  String get txPartStatus;

  /// No description provided for @txSent.
  ///
  /// In zh, this message translates to:
  /// **'已发射：{parts}'**
  String txSent(String parts);

  /// No description provided for @txNoFixKeptStatus.
  ///
  /// In zh, this message translates to:
  /// **'已发射：{parts}（还没有定位，带 PHG 的位置报文没能发出）'**
  String txNoFixKeptStatus(String parts);

  /// No description provided for @connStatusSent.
  ///
  /// In zh, this message translates to:
  /// **'已连接 · 状态报文已发送 ({call})'**
  String connStatusSent(String call);

  /// No description provided for @connTncStatusSent.
  ///
  /// In zh, this message translates to:
  /// **'TNC 已连接 · 状态报文已发送 ({arg})'**
  String connTncStatusSent(String arg);

  /// No description provided for @connAudioStatusSent.
  ///
  /// In zh, this message translates to:
  /// **'音频已发射 · 状态报文已发送 ({call})'**
  String connAudioStatusSent(String call);

  /// No description provided for @codeContribution.
  ///
  /// In zh, this message translates to:
  /// **'贡献代码'**
  String get codeContribution;

  /// No description provided for @historyCharts.
  ///
  /// In zh, this message translates to:
  /// **'折线图'**
  String get historyCharts;

  /// No description provided for @historyChartsShow.
  ///
  /// In zh, this message translates to:
  /// **'显示折线图'**
  String get historyChartsShow;

  /// No description provided for @historyChartsHide.
  ///
  /// In zh, this message translates to:
  /// **'隐藏折线图'**
  String get historyChartsHide;

  /// No description provided for @historyChartHr.
  ///
  /// In zh, this message translates to:
  /// **'心率'**
  String get historyChartHr;

  /// No description provided for @historyChartSpeed.
  ///
  /// In zh, this message translates to:
  /// **'速度'**
  String get historyChartSpeed;

  /// No description provided for @historyChartDist.
  ///
  /// In zh, this message translates to:
  /// **'里程'**
  String get historyChartDist;

  /// No description provided for @audioOutDevice.
  ///
  /// In zh, this message translates to:
  /// **'播放设备'**
  String get audioOutDevice;

  /// No description provided for @audioInDevice.
  ///
  /// In zh, this message translates to:
  /// **'采集设备'**
  String get audioInDevice;

  /// No description provided for @audioDeviceDefault.
  ///
  /// In zh, this message translates to:
  /// **'系统默认'**
  String get audioDeviceDefault;

  /// No description provided for @audioDeviceHint.
  ///
  /// In zh, this message translates to:
  /// **'设备已保存；重新连接音频链路后生效'**
  String get audioDeviceHint;

  /// No description provided for @tncTxSerial.
  ///
  /// In zh, this message translates to:
  /// **'发射串口'**
  String get tncTxSerial;

  /// No description provided for @tncTxSerialDefault.
  ///
  /// In zh, this message translates to:
  /// **'与接收同一个'**
  String get tncTxSerialDefault;

  /// No description provided for @tncTxSerialHint.
  ///
  /// In zh, this message translates to:
  /// **'已保存。默认与接收共用一个口；分开口可避免 Windows 上读写争用同一 COM 口。'**
  String get tncTxSerialHint;

  /// No description provided for @beaconBarStyle.
  ///
  /// In zh, this message translates to:
  /// **'上报状态栏'**
  String get beaconBarStyle;

  /// No description provided for @beaconBarClassic.
  ///
  /// In zh, this message translates to:
  /// **'经典'**
  String get beaconBarClassic;

  /// No description provided for @beaconBarDetailedOption.
  ///
  /// In zh, this message translates to:
  /// **'详细'**
  String get beaconBarDetailedOption;

  /// No description provided for @beaconBarStyleTip.
  ///
  /// In zh, this message translates to:
  /// **'经典＝一行（状态 + 立即上报）；详细＝多一行判据：当前档位、还差多少秒、距离打点还差多少米、转弯还差多少度，并每秒刷新一次。'**
  String get beaconBarStyleTip;

  /// No description provided for @beaconBarTierNetwork.
  ///
  /// In zh, this message translates to:
  /// **'网络定位固定间隔'**
  String get beaconBarTierNetwork;

  /// No description provided for @beaconBarTierSmart.
  ///
  /// In zh, this message translates to:
  /// **'智能档'**
  String get beaconBarTierSmart;

  /// No description provided for @beaconBarTierSmartFrom.
  ///
  /// In zh, this message translates to:
  /// **'智能档 · ≥{speed} km/h'**
  String beaconBarTierSmartFrom(String speed);

  /// No description provided for @beaconBarTierFixed.
  ///
  /// In zh, this message translates to:
  /// **'固定间隔'**
  String get beaconBarTierFixed;

  /// No description provided for @beaconBarTimeLeft.
  ///
  /// In zh, this message translates to:
  /// **'时间 {time}'**
  String beaconBarTimeLeft(String time);

  /// No description provided for @beaconBarDistLeft.
  ///
  /// In zh, this message translates to:
  /// **'距离 {dist}'**
  String beaconBarDistLeft(String dist);

  /// No description provided for @beaconBarTurnLeft.
  ///
  /// In zh, this message translates to:
  /// **'转弯 {cur}° / {need}°'**
  String beaconBarTurnLeft(String cur, String need);

  /// No description provided for @beaconBarTurnLowSpeed.
  ///
  /// In zh, this message translates to:
  /// **'转弯待机 · 需 ≥{speed} km/h'**
  String beaconBarTurnLowSpeed(String speed);

  /// No description provided for @beaconBarTurnWait.
  ///
  /// In zh, this message translates to:
  /// **'转弯待机 · {time} 后可判'**
  String beaconBarTurnWait(String time);

  /// No description provided for @netSymbol.
  ///
  /// In zh, this message translates to:
  /// **'网络定位时的台站图标'**
  String get netSymbol;

  /// No description provided for @netSymbolHint.
  ///
  /// In zh, this message translates to:
  /// **'纯网络定位的点可能偏几百米到几公里，换一个图标能让别人一眼看出「这是网络标的位」。默认跟随「我的符号」。'**
  String get netSymbolHint;

  /// No description provided for @netSymbolFollow.
  ///
  /// In zh, this message translates to:
  /// **'跟随我的符号'**
  String get netSymbolFollow;

  /// No description provided for @extGpsStandby.
  ///
  /// In zh, this message translates to:
  /// **'外置 GPS 优先时手机 GPS 待机'**
  String get extGpsStandby;

  /// No description provided for @extGpsStandbyTip.
  ///
  /// In zh, this message translates to:
  /// **'外置 GPS 在推数据时停掉手机定位省电；外置失效会自动切回手机 GPS。'**
  String get extGpsStandbyTip;

  /// No description provided for @sponsorEntry.
  ///
  /// In zh, this message translates to:
  /// **'赞助与鸣谢'**
  String get sponsorEntry;

  /// No description provided for @sponsorEntryDesc.
  ///
  /// In zh, this message translates to:
  /// **'名单与赞助方式（服务器与地图流量都靠它）'**
  String get sponsorEntryDesc;

  /// No description provided for @connectingGitHub.
  ///
  /// In zh, this message translates to:
  /// **'正在连接 GitHub'**
  String get connectingGitHub;

  /// No description provided for @expandNotes.
  ///
  /// In zh, this message translates to:
  /// **'展开全部'**
  String get expandNotes;

  /// No description provided for @collapseNotes.
  ///
  /// In zh, this message translates to:
  /// **'收起'**
  String get collapseNotes;

  /// No description provided for @hrAlarmCard.
  ///
  /// In zh, this message translates to:
  /// **'心率异常告警'**
  String get hrAlarmCard;

  /// No description provided for @hrAlarmCardSub.
  ///
  /// In zh, this message translates to:
  /// **'读数越界时弹警告，可一键拨号或向附近台站求助'**
  String get hrAlarmCardSub;

  /// No description provided for @hrAlarmEnabled.
  ///
  /// In zh, this message translates to:
  /// **'启用异常告警'**
  String get hrAlarmEnabled;

  /// No description provided for @hrAlarmEnabledTip.
  ///
  /// In zh, this message translates to:
  /// **'只提醒，不代替你行动：拨号与发求助都必须你亲手按（误报的代价不对称）。判定用的是实时读数，读数过期时不会报警。'**
  String get hrAlarmEnabledTip;

  /// No description provided for @hrAlarmHighLabel.
  ///
  /// In zh, this message translates to:
  /// **'上限（bpm）'**
  String get hrAlarmHighLabel;

  /// No description provided for @hrAlarmHighTip.
  ///
  /// In zh, this message translates to:
  /// **'读数达到或超过它即告警。取值 80~240。这是「明显不正常」而非运动区间，普通运动心率不该设在 150 以下。'**
  String get hrAlarmHighTip;

  /// No description provided for @hrAlarmLowLabel.
  ///
  /// In zh, this message translates to:
  /// **'下限（bpm）'**
  String get hrAlarmLowLabel;

  /// No description provided for @hrAlarmLowTip.
  ///
  /// In zh, this message translates to:
  /// **'读数达到或低于它即告警（取值 20~100）。静息心率偏低的人应向医生确认后再改这个值。'**
  String get hrAlarmLowTip;

  /// No description provided for @hrAlarmTelLabel.
  ///
  /// In zh, this message translates to:
  /// **'紧急号码'**
  String get hrAlarmTelLabel;

  /// No description provided for @hrAlarmTelTip.
  ///
  /// In zh, this message translates to:
  /// **'告警时「拨打」用这个号码，默认 120。不同地区/场景可以改成 112 或队友的号码。'**
  String get hrAlarmTelTip;

  /// No description provided for @hrAlarmTitle.
  ///
  /// In zh, this message translates to:
  /// **'心率异常'**
  String get hrAlarmTitle;

  /// No description provided for @hrAlarmBody.
  ///
  /// In zh, this message translates to:
  /// **'检测到心率 {bpm} bpm，超出设定范围 {low}~{high}。不适请拨打急救电话，或向附近 100 公里内的台站求助。'**
  String hrAlarmBody(String bpm, String low, String high);

  /// No description provided for @hrAlarmDismiss.
  ///
  /// In zh, this message translates to:
  /// **'我没事'**
  String get hrAlarmDismiss;

  /// No description provided for @hrAlarmCall.
  ///
  /// In zh, this message translates to:
  /// **'拨打急救电话'**
  String get hrAlarmCall;

  /// No description provided for @hrAlarmSendNearby.
  ///
  /// In zh, this message translates to:
  /// **'向附近台站求助'**
  String get hrAlarmSendNearby;

  /// No description provided for @hrAlarmNoDialer.
  ///
  /// In zh, this message translates to:
  /// **'这台设备不能打电话'**
  String get hrAlarmNoDialer;

  /// No description provided for @hrAlarmNoNearby.
  ///
  /// In zh, this message translates to:
  /// **'附近 100 公里内没有已知台站'**
  String get hrAlarmNoNearby;

  /// No description provided for @hrAlarmSendConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'确认发送求助'**
  String get hrAlarmSendConfirmTitle;

  /// No description provided for @hrAlarmSendConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'将向最近的 {n} 个台站各发一条消息： {calls} 这些消息会出现在对方的手机上，请确认后再发。'**
  String hrAlarmSendConfirmBody(String n, String calls);

  /// No description provided for @hrAlarmSent.
  ///
  /// In zh, this message translates to:
  /// **'已向 {n} 个台站发出求助'**
  String hrAlarmSent(String n);

  /// No description provided for @hrAlarmNotif.
  ///
  /// In zh, this message translates to:
  /// **'心率异常 {bpm} bpm'**
  String hrAlarmNotif(String bpm);

  /// No description provided for @locExtGpsActive.
  ///
  /// In zh, this message translates to:
  /// **'外置 GPS 供位 · 手机 GPS 已待机'**
  String get locExtGpsActive;

  /// No description provided for @locExtGpsLost.
  ///
  /// In zh, this message translates to:
  /// **'外置 GPS 已失效 · 改用手机 GPS'**
  String get locExtGpsLost;

  /// No description provided for @locPhoneGpsActive.
  ///
  /// In zh, this message translates to:
  /// **'手机 GPS 已接管'**
  String get locPhoneGpsActive;

  /// No description provided for @linkNoServer.
  ///
  /// In zh, this message translates to:
  /// **'还没填服务器地址 · 点一下去设置里填'**
  String get linkNoServer;

  /// No description provided for @linkNoPasscode.
  ///
  /// In zh, this message translates to:
  /// **'还没填验证码 · 点一下去设置里填'**
  String get linkNoPasscode;

  /// No description provided for @lifeGuard.
  ///
  /// In zh, this message translates to:
  /// **'生命守护'**
  String get lifeGuard;

  /// No description provided for @lifeGuardSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'心率异常告警与求助入口'**
  String get lifeGuardSubtitle;

  /// No description provided for @lifeGuardEntryDesc.
  ///
  /// In zh, this message translates to:
  /// **'心率异常时告警、拨打急救、向附近台站求助'**
  String get lifeGuardEntryDesc;

  /// No description provided for @lifeGuardBeta.
  ///
  /// In zh, this message translates to:
  /// **'测试功能'**
  String get lifeGuardBeta;

  /// No description provided for @lifeGuardIntroTitle.
  ///
  /// In zh, this message translates to:
  /// **'这是什么'**
  String get lifeGuardIntroTitle;

  /// No description provided for @lifeGuardIntroBody.
  ///
  /// In zh, this message translates to:
  /// **'连接心率设备后，读数越过上下限会告警并弹系统通知。告警里可拨打急救电话，或向附近台站求助，两者都需要你亲手按。'**
  String get lifeGuardIntroBody;

  /// No description provided for @lifeGuardCondTitle.
  ///
  /// In zh, this message translates to:
  /// **'开启条件'**
  String get lifeGuardCondTitle;

  /// No description provided for @lifeGuardCondSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'满足这些条件它才会说话'**
  String get lifeGuardCondSubtitle;

  /// No description provided for @lifeGuardCondBody.
  ///
  /// In zh, this message translates to:
  /// **'条件：开关已开、心率设备在推数据、读数越过上下限、距上次告警超过 3 分钟。读数过期不报警。'**
  String get lifeGuardCondBody;

  /// No description provided for @lifeGuardNearbyNote.
  ///
  /// In zh, this message translates to:
  /// **'「向附近台站求助」只在告警里手动触发：给 100 公里内最近 5 个台站各发一条求助短信，发送前再确认一次。'**
  String get lifeGuardNearbyNote;

  /// No description provided for @lifeGuardMovedHint.
  ///
  /// In zh, this message translates to:
  /// **'已移到「设置 → 生命守护」'**
  String get lifeGuardMovedHint;

  /// No description provided for @hrAlarmCurrent.
  ///
  /// In zh, this message translates to:
  /// **'当前生效'**
  String get hrAlarmCurrent;

  /// No description provided for @hrAlarmRangeNote.
  ///
  /// In zh, this message translates to:
  /// **'上限 80~240、下限 20~100。这是「明显不正常」的线，不是运动区间。'**
  String get hrAlarmRangeNote;

  /// No description provided for @beaconIncludeSteps.
  ///
  /// In zh, this message translates to:
  /// **'步数'**
  String get beaconIncludeSteps;

  /// No description provided for @stepsTodayLabel.
  ///
  /// In zh, this message translates to:
  /// **'今日步数'**
  String get stepsTodayLabel;

  /// No description provided for @stepsCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 步'**
  String stepsCount(String n);

  /// No description provided for @stepsUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'这台设备没有计步传感器'**
  String get stepsUnsupported;

  /// No description provided for @stepsNeedPermission.
  ///
  /// In zh, this message translates to:
  /// **'需要授权才能读取'**
  String get stepsNeedPermission;

  /// No description provided for @stepsGrant.
  ///
  /// In zh, this message translates to:
  /// **'授予「身体活动」权限'**
  String get stepsGrant;

  /// No description provided for @stepsGranted.
  ///
  /// In zh, this message translates to:
  /// **'已授权，开始计步'**
  String get stepsGranted;

  /// No description provided for @stepsDenied.
  ///
  /// In zh, this message translates to:
  /// **'未授权，步数读不到'**
  String get stepsDenied;

  /// No description provided for @stepsHint.
  ///
  /// In zh, this message translates to:
  /// **'步数来自手机计步传感器，可随信标发出（STEPS=），对方也是 APRSlocus 就能在排行榜看到你。'**
  String get stepsHint;

  /// No description provided for @sportRank.
  ///
  /// In zh, this message translates to:
  /// **'运动排行榜'**
  String get sportRank;

  /// No description provided for @sportRankDesc.
  ///
  /// In zh, this message translates to:
  /// **'今日步数排行（基于信标里的 STEPS=）'**
  String get sportRankDesc;

  /// No description provided for @sportRankToday.
  ///
  /// In zh, this message translates to:
  /// **'今日'**
  String get sportRankToday;

  /// No description provided for @sportRankEmpty.
  ///
  /// In zh, this message translates to:
  /// **'今天还没收到带步数的 APRSlocus 信标。'**
  String get sportRankEmpty;

  /// No description provided for @sportRankNote.
  ///
  /// In zh, this message translates to:
  /// **'排名只统计本机收到的报文，且对方信标里要开着「步数」，所以这是「我听得到的邻居」排行，不是全网。'**
  String get sportRankNote;

  /// No description provided for @sportRankNoSteps.
  ///
  /// In zh, this message translates to:
  /// **'未附带步数'**
  String get sportRankNoSteps;

  /// No description provided for @sportRankMe.
  ///
  /// In zh, this message translates to:
  /// **'我'**
  String get sportRankMe;

  /// No description provided for @sportRankEntryDesc.
  ///
  /// In zh, this message translates to:
  /// **'今日步数排行（只统计本机收到的报文）'**
  String get sportRankEntryDesc;

  /// No description provided for @sportRankGateTitle.
  ///
  /// In zh, this message translates to:
  /// **'要先自己打开才看得到'**
  String get sportRankGateTitle;

  /// No description provided for @sportRankGateSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'这是一份互相可见的榜单'**
  String get sportRankGateSubtitle;

  /// No description provided for @sportRankGateBody.
  ///
  /// In zh, this message translates to:
  /// **'榜单上的数字来自别人主动发出的 STEPS=。这里改成互相可见：你开了上传，才看得到别人的。'**
  String get sportRankGateBody;

  /// No description provided for @sportRankGateWhatSent.
  ///
  /// In zh, this message translates to:
  /// **'打开后信标备注里多一个 STEPS=<今天步数>，对方也是 APRSlocus 才看得懂。'**
  String get sportRankGateWhatSent;

  /// No description provided for @sportRankGateEnable.
  ///
  /// In zh, this message translates to:
  /// **'打开上传，查看榜单'**
  String get sportRankGateEnable;

  /// No description provided for @downloadAlreadyRunning.
  ///
  /// In zh, this message translates to:
  /// **'已经有一个下载在进行'**
  String get downloadAlreadyRunning;

  /// No description provided for @downloadCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消下载'**
  String get downloadCancel;

  /// No description provided for @downloadCanceled.
  ///
  /// In zh, this message translates to:
  /// **'已取消下载'**
  String get downloadCanceled;

  /// No description provided for @downloadBackgroundHint.
  ///
  /// In zh, this message translates to:
  /// **'可以离开这一页或把应用切到后台，下载会继续（进度也在通知栏里）。但应用进程被系统结束时会中断。'**
  String get downloadBackgroundHint;

  /// No description provided for @notifUpdateDownload.
  ///
  /// In zh, this message translates to:
  /// **'正在下载更新 {tag} · {pct}%'**
  String notifUpdateDownload(String tag, String pct);

  /// No description provided for @notifUpdateReady.
  ///
  /// In zh, this message translates to:
  /// **'更新包已下载 · 打开更新页安装'**
  String get notifUpdateReady;

  /// No description provided for @notifUpdateFailed.
  ///
  /// In zh, this message translates to:
  /// **'更新包下载失败'**
  String get notifUpdateFailed;

  /// No description provided for @sportRankGateNoSensor.
  ///
  /// In zh, this message translates to:
  /// **'这台设备没有计步传感器：打开也发不出步数，只是让你能看别人的榜单。'**
  String get sportRankGateNoSensor;

  /// No description provided for @stepsWaiting.
  ///
  /// In zh, this message translates to:
  /// **'等待步数数据 · 走几步就会出现'**
  String get stepsWaiting;

  /// No description provided for @crashCard.
  ///
  /// In zh, this message translates to:
  /// **'碰撞与摔倒检测'**
  String get crashCard;

  /// No description provided for @crashCardSub.
  ///
  /// In zh, this message translates to:
  /// **'用手机加速度判断，检测到就提醒（测试）'**
  String get crashCardSub;

  /// No description provided for @crashEnabled.
  ///
  /// In zh, this message translates to:
  /// **'启用碰撞/摔倒提醒'**
  String get crashEnabled;

  /// No description provided for @crashHowItWorks.
  ///
  /// In zh, this message translates to:
  /// **'摔倒：先失重（总加速度接近 0）、落地冲击、之后 12 秒几乎不动。碰撞：没有失重，冲击要约两倍灵敏度，再加 12 秒不动。只看单个尖峰会把手放桌上、过减速带都算进去，所以加了这些条件。'**
  String get crashHowItWorks;

  /// No description provided for @crashNoSensor.
  ///
  /// In zh, this message translates to:
  /// **'这台设备没有加速度计，检测不了'**
  String get crashNoSensor;

  /// No description provided for @crashPending.
  ///
  /// In zh, this message translates to:
  /// **'检测到冲击，正在观察'**
  String get crashPending;

  /// No description provided for @crashFalsePositive.
  ///
  /// In zh, this message translates to:
  /// **'会误报：过减速带后正好停了 12 秒就满足判据。按「我没事」即可。'**
  String get crashFalsePositive;

  /// No description provided for @crashAlarmTitle.
  ///
  /// In zh, this message translates to:
  /// **'检测到疑似碰撞或摔倒'**
  String get crashAlarmTitle;

  /// No description provided for @crashAlarmBody.
  ///
  /// In zh, this message translates to:
  /// **'检测到强烈冲击后一直没有明显移动（约 12 秒）。如果你没事，按「我没事」；如果无法行动，请拨打急救电话，或向附近 100 公里内的台站求助。这是启发式判断，不是工程级检测。'**
  String get crashAlarmBody;

  /// No description provided for @crashNotif.
  ///
  /// In zh, this message translates to:
  /// **'生命守护：检测到疑似碰撞'**
  String get crashNotif;

  /// No description provided for @icomLanTitle.
  ///
  /// In zh, this message translates to:
  /// **'WLAN 电台直连'**
  String get icomLanTitle;

  /// No description provided for @icomLanEnable.
  ///
  /// In zh, this message translates to:
  /// **'启用 WLAN 电台直连'**
  String get icomLanEnable;

  /// No description provided for @icomLanHost.
  ///
  /// In zh, this message translates to:
  /// **'电台 IP'**
  String get icomLanHost;

  /// No description provided for @icomLanPort.
  ///
  /// In zh, this message translates to:
  /// **'控制端口'**
  String get icomLanPort;

  /// No description provided for @icomLanUsername.
  ///
  /// In zh, this message translates to:
  /// **'用户名（Network User）'**
  String get icomLanUsername;

  /// No description provided for @icomLanPassword.
  ///
  /// In zh, this message translates to:
  /// **'密码（Network User）'**
  String get icomLanPassword;

  /// No description provided for @icomLanHint.
  ///
  /// In zh, this message translates to:
  /// **'在电台 WLAN 设置里开启遥控并设用户名 / 密码，手机与电台上同一网段；音频固定 12000 Hz。'**
  String get icomLanHint;

  /// No description provided for @codeContributionIcomLan.
  ///
  /// In zh, this message translates to:
  /// **'WLAN 电台直连'**
  String get codeContributionIcomLan;

  /// No description provided for @honorCelebrateTitle.
  ///
  /// In zh, this message translates to:
  /// **'恭喜获得新荣誉'**
  String get honorCelebrateTitle;

  /// No description provided for @honorCelebrateOk.
  ///
  /// In zh, this message translates to:
  /// **'太棒了'**
  String get honorCelebrateOk;

  /// No description provided for @confirmSendToGroup.
  ///
  /// In zh, this message translates to:
  /// **'确认发送到 {group}？'**
  String confirmSendToGroup(String group);

  /// No description provided for @confirmInviteMember.
  ///
  /// In zh, this message translates to:
  /// **'确认邀请 {call} 加入群聊？'**
  String confirmInviteMember(String call);

  /// No description provided for @confirmCreateGroup.
  ///
  /// In zh, this message translates to:
  /// **'确认创建群聊并向 {n} 位成员发出邀请？'**
  String confirmCreateGroup(int n);

  /// No description provided for @choosePackage.
  ///
  /// In zh, this message translates to:
  /// **'选择安装包'**
  String get choosePackage;

  /// No description provided for @pkgRecommended.
  ///
  /// In zh, this message translates to:
  /// **'推荐'**
  String get pkgRecommended;

  /// No description provided for @choosePackageHint.
  ///
  /// In zh, this message translates to:
  /// **'64 位包给绝大多数手机（应用内更新也用它）；_armeabi-v7a 是 32 位老机型；_x86_64 只用于模拟器 / Chromebook。'**
  String get choosePackageHint;

  /// No description provided for @lifeGuardStrongHint.
  ///
  /// In zh, this message translates to:
  /// **'告警走高优先级系统通知（响铃 / 震动 / 锁屏横幅），请允许本应用通知并关闭免打扰。'**
  String get lifeGuardStrongHint;

  /// No description provided for @crashSensitivity.
  ///
  /// In zh, this message translates to:
  /// **'检测灵敏度'**
  String get crashSensitivity;

  /// No description provided for @crashSensGentle.
  ///
  /// In zh, this message translates to:
  /// **'灵敏'**
  String get crashSensGentle;

  /// No description provided for @crashSensStandard.
  ///
  /// In zh, this message translates to:
  /// **'标准'**
  String get crashSensStandard;

  /// No description provided for @crashSensFirm.
  ///
  /// In zh, this message translates to:
  /// **'抗颠簸'**
  String get crashSensFirm;

  /// No description provided for @crashSensHint.
  ///
  /// In zh, this message translates to:
  /// **'决定多大的冲击才算数：摔倒按阈值，碰撞要求约两倍。骑车颠簸用「抗颠簸」，默认「标准」。'**
  String get crashSensHint;

  /// No description provided for @crashFallAlarmTitle.
  ///
  /// In zh, this message translates to:
  /// **'检测到疑似摔倒'**
  String get crashFallAlarmTitle;

  /// No description provided for @crashFallAlarmBody.
  ///
  /// In zh, this message translates to:
  /// **'手机先自由落体、随后落地冲击，再之后约 12 秒没有明显移动。若你没事按「我没事」；无法行动就拨打急救电话，或向附近 100 公里内的台站求助。这是启发式判断。'**
  String get crashFallAlarmBody;

  /// No description provided for @crashKindHint.
  ///
  /// In zh, this message translates to:
  /// **'摔倒通常先失重、再落地冲击；碰撞没有失重，冲击要约两倍阈值才认。两者处理方式相同。'**
  String get crashKindHint;

  /// No description provided for @stationRetention.
  ///
  /// In zh, this message translates to:
  /// **'台站保留天数'**
  String get stationRetention;

  /// No description provided for @stationRetentionTip.
  ///
  /// In zh, this message translates to:
  /// **'超过这个天数没再听到的台站，会在启动时自动清理。0 = 关闭自动清理（仍可手动清理）。'**
  String get stationRetentionTip;

  /// No description provided for @pruneOldData.
  ///
  /// In zh, this message translates to:
  /// **'清理过时台站'**
  String get pruneOldData;

  /// No description provided for @pruneOldDataDesc.
  ///
  /// In zh, this message translates to:
  /// **'按天数清理长期没再听到的台站，只留下还有用的'**
  String get pruneOldDataDesc;

  /// No description provided for @pruneHint.
  ///
  /// In zh, this message translates to:
  /// **'只清理普通台站；收藏与手动添加的台站会保留。清理不可恢复。'**
  String get pruneHint;

  /// No description provided for @pruneNone.
  ///
  /// In zh, this message translates to:
  /// **'没有需要清理的台站'**
  String get pruneNone;

  /// No description provided for @pruneConfirm.
  ///
  /// In zh, this message translates to:
  /// **'将清理 {n} 天没有再听到的 {m} 个台站（收藏 / 手动添加的会保留），此操作不可恢复。'**
  String pruneConfirm(String n, String m);

  /// No description provided for @pruneDone.
  ///
  /// In zh, this message translates to:
  /// **'已清理 {n} 个过时台站'**
  String pruneDone(String n);

  /// No description provided for @retentionOff.
  ///
  /// In zh, this message translates to:
  /// **'未启用自动清理（保留天数为 0）；可手动清理，或先设置保留天数'**
  String get retentionOff;

  /// No description provided for @prunePreview.
  ///
  /// In zh, this message translates to:
  /// **'将清理 {n} 个'**
  String prunePreview(String n);

  /// No description provided for @nDays.
  ///
  /// In zh, this message translates to:
  /// **'{n} 天'**
  String nDays(String n);

  /// No description provided for @retentionDaysOff.
  ///
  /// In zh, this message translates to:
  /// **'关闭（不自动清理）'**
  String get retentionDaysOff;

  /// No description provided for @pruneWithin.
  ///
  /// In zh, this message translates to:
  /// **'清理多少天前的台站'**
  String get pruneWithin;

  /// No description provided for @pruneWithinTip.
  ///
  /// In zh, this message translates to:
  /// **'手动清理使用的天数，与上面的自动清理保留天数相互独立，选几天就只清掉「这么多天没再听到」的普通台站。'**
  String get pruneWithinTip;

  /// No description provided for @prunePickDays.
  ///
  /// In zh, this message translates to:
  /// **'请先选择天数'**
  String get prunePickDays;

  /// No description provided for @factoryReset.
  ///
  /// In zh, this message translates to:
  /// **'清除所有数据并重新初始化'**
  String get factoryReset;

  /// No description provided for @factoryResetDesc.
  ///
  /// In zh, this message translates to:
  /// **'连呼号与所有设置一起清除，重新运行首次引导'**
  String get factoryResetDesc;

  /// No description provided for @factoryResetIntro.
  ///
  /// In zh, this message translates to:
  /// **'把本应用恢复到「刚安装」的状态：'**
  String get factoryResetIntro;

  /// No description provided for @factoryResetCallsign.
  ///
  /// In zh, this message translates to:
  /// **'呼号与 SSID'**
  String get factoryResetCallsign;

  /// No description provided for @factoryResetSettings.
  ///
  /// In zh, this message translates to:
  /// **'服务器、信标、界面等全部设置'**
  String get factoryResetSettings;

  /// No description provided for @factoryResetWarn.
  ///
  /// In zh, this message translates to:
  /// **'此操作不可恢复，且会重新运行首次引导。建议先导出一次备份。'**
  String get factoryResetWarn;

  /// No description provided for @factoryResetButton.
  ///
  /// In zh, this message translates to:
  /// **'清除所有数据并重新初始化'**
  String get factoryResetButton;

  /// No description provided for @factoryResetConfirm.
  ///
  /// In zh, this message translates to:
  /// **'将清除呼号、服务器、信标与界面等全部设置，以及台站、消息、日志、轨迹等全部数据，然后重新运行首次引导。此操作不可恢复。'**
  String get factoryResetConfirm;

  /// No description provided for @reportActions.
  ///
  /// In zh, this message translates to:
  /// **'上报'**
  String get reportActions;

  /// No description provided for @reportNow.
  ///
  /// In zh, this message translates to:
  /// **'立即上报'**
  String get reportNow;

  /// No description provided for @reportAutoStart.
  ///
  /// In zh, this message translates to:
  /// **'开启自动上报'**
  String get reportAutoStart;

  /// No description provided for @reportAutoStop.
  ///
  /// In zh, this message translates to:
  /// **'停止自动上报'**
  String get reportAutoStop;

  /// No description provided for @reportTagAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动'**
  String get reportTagAuto;

  /// No description provided for @reportTagOnce.
  ///
  /// In zh, this message translates to:
  /// **'单次'**
  String get reportTagOnce;

  /// No description provided for @reportStatusAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动上报中'**
  String get reportStatusAuto;

  /// No description provided for @reportStatusOnce.
  ///
  /// In zh, this message translates to:
  /// **'单次上报'**
  String get reportStatusOnce;

  /// No description provided for @reportToggleHint.
  ///
  /// In zh, this message translates to:
  /// **'点一下切换：自动上报＝按间隔 / 距离 / 转弯自动发射；单次上报＝只有点「立即上报」才发射（两者都可以随时手动发一次）。'**
  String get reportToggleHint;

  /// No description provided for @reportRfEnabledToast.
  ///
  /// In zh, this message translates to:
  /// **'已开启射频信标并开始自动上报'**
  String get reportRfEnabledToast;

  /// No description provided for @reportEnabledToast.
  ///
  /// In zh, this message translates to:
  /// **'已开启自动上报'**
  String get reportEnabledToast;

  /// No description provided for @reportDisabledToast.
  ///
  /// In zh, this message translates to:
  /// **'已停止自动上报，改为仅单次上报'**
  String get reportDisabledToast;

  /// No description provided for @autoReportEntryHint.
  ///
  /// In zh, this message translates to:
  /// **'开关随时可在主界面改：地图左下/底部的「自动 / 单次」按钮点一下即切换，旁边「立即上报」立即发一次。'**
  String get autoReportEntryHint;

  /// No description provided for @backupTracks.
  ///
  /// In zh, this message translates to:
  /// **'包含 {n} 天的历史轨迹'**
  String backupTracks(int n);

  /// No description provided for @sendPositionBeacon.
  ///
  /// In zh, this message translates to:
  /// **'发射位置信标'**
  String get sendPositionBeacon;

  /// No description provided for @strategyMap.
  ///
  /// In zh, this message translates to:
  /// **'策略地图'**
  String get strategyMap;

  /// No description provided for @strategyMapHint.
  ///
  /// In zh, this message translates to:
  /// **'与同群队友共享标点、路线与集合点（经 APRS 消息）'**
  String get strategyMapHint;

  /// No description provided for @strategyPickGroup.
  ///
  /// In zh, this message translates to:
  /// **'选择群组'**
  String get strategyPickGroup;

  /// No description provided for @strategyNeedGroup.
  ///
  /// In zh, this message translates to:
  /// **'请先加入或选择一个群组'**
  String get strategyNeedGroup;

  /// No description provided for @strategyNoGroup.
  ///
  /// In zh, this message translates to:
  /// **'先加入一个群组才能使用策略地图'**
  String get strategyNoGroup;

  /// No description provided for @strategyAddPoint.
  ///
  /// In zh, this message translates to:
  /// **'标点'**
  String get strategyAddPoint;

  /// No description provided for @strategyAddLine.
  ///
  /// In zh, this message translates to:
  /// **'划线'**
  String get strategyAddLine;

  /// No description provided for @strategyAddCircle.
  ///
  /// In zh, this message translates to:
  /// **'画圈'**
  String get strategyAddCircle;

  /// No description provided for @strategyAddRally.
  ///
  /// In zh, this message translates to:
  /// **'集合点'**
  String get strategyAddRally;

  /// No description provided for @strategyNavigate.
  ///
  /// In zh, this message translates to:
  /// **'导航'**
  String get strategyNavigate;

  /// No description provided for @strategyEditInfo.
  ///
  /// In zh, this message translates to:
  /// **'编辑信息'**
  String get strategyEditInfo;

  /// No description provided for @strategyDeleteItem.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get strategyDeleteItem;

  /// No description provided for @strategyClearAll.
  ///
  /// In zh, this message translates to:
  /// **'清空图层'**
  String get strategyClearAll;

  /// No description provided for @strategyClearConfirm.
  ///
  /// In zh, this message translates to:
  /// **'清空本群共享的全部标点、路线与集合点？此操作会同步给所有队友。'**
  String get strategyClearConfirm;

  /// No description provided for @strategyLabel.
  ///
  /// In zh, this message translates to:
  /// **'名称'**
  String get strategyLabel;

  /// No description provided for @strategyLabelHint.
  ///
  /// In zh, this message translates to:
  /// **'为这个点起个名（可选）'**
  String get strategyLabelHint;

  /// No description provided for @strategyRadius.
  ///
  /// In zh, this message translates to:
  /// **'半径（米）'**
  String get strategyRadius;

  /// No description provided for @strategyRadiusHint.
  ///
  /// In zh, this message translates to:
  /// **'半径（米），例如 800'**
  String get strategyRadiusHint;

  /// No description provided for @strategySend.
  ///
  /// In zh, this message translates to:
  /// **'共享'**
  String get strategySend;

  /// No description provided for @strategyShared.
  ///
  /// In zh, this message translates to:
  /// **'已共享到群'**
  String get strategyShared;

  /// No description provided for @strategyEmpty.
  ///
  /// In zh, this message translates to:
  /// **'图层还是空的，用下方工具放一个标点或集合点。'**
  String get strategyEmpty;

  /// No description provided for @strategySnapshot.
  ///
  /// In zh, this message translates to:
  /// **'同步'**
  String get strategySnapshot;

  /// No description provided for @strategyLineHint.
  ///
  /// In zh, this message translates to:
  /// **'依次点击地图放点（至少 2 个），点「完成」结束'**
  String get strategyLineHint;

  /// No description provided for @strategyNeedTwoPoints.
  ///
  /// In zh, this message translates to:
  /// **'划线至少需要两个点'**
  String get strategyNeedTwoPoints;

  /// No description provided for @strategyItemOf.
  ///
  /// In zh, this message translates to:
  /// **'由 {call} 共享'**
  String strategyItemOf(String call);

  /// No description provided for @strategyPan.
  ///
  /// In zh, this message translates to:
  /// **'平移'**
  String get strategyPan;

  /// No description provided for @strategySendFailed.
  ///
  /// In zh, this message translates to:
  /// **'已显示，但未发送成功（请检查连接）'**
  String get strategySendFailed;

  /// No description provided for @strategyTeammates.
  ///
  /// In zh, this message translates to:
  /// **'队友位置'**
  String get strategyTeammates;

  /// No description provided for @strategyTeammateOf.
  ///
  /// In zh, this message translates to:
  /// **'{call} 的位置'**
  String strategyTeammateOf(String call);

  /// No description provided for @strategyColor.
  ///
  /// In zh, this message translates to:
  /// **'颜色'**
  String get strategyColor;

  /// No description provided for @strategyColorDefault.
  ///
  /// In zh, this message translates to:
  /// **'默认'**
  String get strategyColorDefault;

  /// No description provided for @strategySeeInMap.
  ///
  /// In zh, this message translates to:
  /// **'点击查看策略地图'**
  String get strategySeeInMap;

  /// No description provided for @strategySharedItem.
  ///
  /// In zh, this message translates to:
  /// **'{call} 共享了一个{kind}'**
  String strategySharedItem(String call, String kind);

  /// No description provided for @strategyRetry.
  ///
  /// In zh, this message translates to:
  /// **'重发未确认'**
  String get strategyRetry;

  /// No description provided for @strategyRetryAll.
  ///
  /// In zh, this message translates to:
  /// **'重发全部'**
  String get strategyRetryAll;

  /// No description provided for @strategyAckPending.
  ///
  /// In zh, this message translates to:
  /// **'{n} 帧未被确认（射频丢包时点重发）'**
  String strategyAckPending(int n);

  /// No description provided for @strategyAckOk.
  ///
  /// In zh, this message translates to:
  /// **'队友已确认收到'**
  String get strategyAckOk;

  /// No description provided for @strategyRetryNone.
  ///
  /// In zh, this message translates to:
  /// **'没有未确认的帧'**
  String get strategyRetryNone;

  /// No description provided for @groupRfNotice.
  ///
  /// In zh, this message translates to:
  /// **'射频模式：群聊与策略帧都按广播发送，队友守听同一频段即可收到。策略帧需队友回执确认，丢包时在策略地图页点重发。'**
  String get groupRfNotice;

  /// No description provided for @chatNeedConnect.
  ///
  /// In zh, this message translates to:
  /// **'未连接服务器，无法发送；请先连接数据来源。'**
  String get chatNeedConnect;

  /// No description provided for @strategyUpdatedItem.
  ///
  /// In zh, this message translates to:
  /// **'{call} 更新了{kind}'**
  String strategyUpdatedItem(String call, String kind);

  /// No description provided for @strategyDeletedItem.
  ///
  /// In zh, this message translates to:
  /// **'{call} 删除了{kind}'**
  String strategyDeletedItem(String call, String kind);

  /// No description provided for @strategyClearedMsg.
  ///
  /// In zh, this message translates to:
  /// **'{call} 清空了共享图层'**
  String strategyClearedMsg(String call);

  /// No description provided for @sendLocation.
  ///
  /// In zh, this message translates to:
  /// **'发送位置点'**
  String get sendLocation;

  /// No description provided for @needFixToSendLocation.
  ///
  /// In zh, this message translates to:
  /// **'还没有定位，暂时无法发送位置点'**
  String get needFixToSendLocation;

  /// No description provided for @msgLocation.
  ///
  /// In zh, this message translates to:
  /// **'位置点'**
  String get msgLocation;

  /// No description provided for @locationTapToView.
  ///
  /// In zh, this message translates to:
  /// **'点击在地图查看'**
  String get locationTapToView;

  /// No description provided for @locationPickTitle.
  ///
  /// In zh, this message translates to:
  /// **'选点发送位置点'**
  String get locationPickTitle;

  /// No description provided for @locationPickHint.
  ///
  /// In zh, this message translates to:
  /// **'在地图上点击要发送的坐标'**
  String get locationPickHint;

  /// No description provided for @locationMyPos.
  ///
  /// In zh, this message translates to:
  /// **'我的位置'**
  String get locationMyPos;

  /// No description provided for @locationSendTo.
  ///
  /// In zh, this message translates to:
  /// **'发送给 {call}'**
  String locationSendTo(String call);

  /// No description provided for @chatMore.
  ///
  /// In zh, this message translates to:
  /// **'更多'**
  String get chatMore;

  /// No description provided for @stationTapToView.
  ///
  /// In zh, this message translates to:
  /// **'点击查看台站'**
  String get stationTapToView;

  /// No description provided for @locationPickStations.
  ///
  /// In zh, this message translates to:
  /// **'选择台站'**
  String get locationPickStations;

  /// No description provided for @locationSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索呼号 / 别名'**
  String get locationSearchHint;

  /// No description provided for @locationNoStation.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的台站'**
  String get locationNoStation;

  /// No description provided for @locationPrevPage.
  ///
  /// In zh, this message translates to:
  /// **'上一页'**
  String get locationPrevPage;

  /// No description provided for @locationNextPage.
  ///
  /// In zh, this message translates to:
  /// **'下一页'**
  String get locationNextPage;

  /// No description provided for @shareStation.
  ///
  /// In zh, this message translates to:
  /// **'分享台站'**
  String get shareStation;

  /// No description provided for @shareStationPick.
  ///
  /// In zh, this message translates to:
  /// **'发送到哪个会话？'**
  String get shareStationPick;

  /// No description provided for @shareStationSent.
  ///
  /// In zh, this message translates to:
  /// **'已分享 {call}'**
  String shareStationSent(String call);

  /// No description provided for @locationPageInfo.
  ///
  /// In zh, this message translates to:
  /// **'第 {n} / {m} 页'**
  String locationPageInfo(String n, String m);

  /// No description provided for @packetSource.
  ///
  /// In zh, this message translates to:
  /// **'来源'**
  String get packetSource;

  /// No description provided for @packetSrcLocal.
  ///
  /// In zh, this message translates to:
  /// **'本机'**
  String get packetSrcLocal;

  /// No description provided for @packetSrcAprsIs.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS'**
  String get packetSrcAprsIs;

  /// No description provided for @packetSrcTnc.
  ///
  /// In zh, this message translates to:
  /// **'TNC'**
  String get packetSrcTnc;

  /// No description provided for @packetSrcAudio.
  ///
  /// In zh, this message translates to:
  /// **'声卡'**
  String get packetSrcAudio;

  /// No description provided for @packetSrcK10.
  ///
  /// In zh, this message translates to:
  /// **'K10'**
  String get packetSrcK10;

  /// No description provided for @packetSrcK10History.
  ///
  /// In zh, this message translates to:
  /// **'K10 历史补录'**
  String get packetSrcK10History;

  /// No description provided for @packetSrcPkwdwpl.
  ///
  /// In zh, this message translates to:
  /// **'Kenwood'**
  String get packetSrcPkwdwpl;

  /// No description provided for @audioTxAmplitude.
  ///
  /// In zh, this message translates to:
  /// **'输出幅度（0.05~1.0）'**
  String get audioTxAmplitude;

  /// No description provided for @audioTxAmplitudeTip.
  ///
  /// In zh, this message translates to:
  /// **'发射波形幅度。削顶会毁掉频谱，过低对端收不到。默认 0.6，接电台先试 0.5~0.7。'**
  String get audioTxAmplitudeTip;

  /// No description provided for @audioTxSourceRow.
  ///
  /// In zh, this message translates to:
  /// **'发射来源'**
  String get audioTxSourceRow;

  /// No description provided for @audioTxSourceYes.
  ///
  /// In zh, this message translates to:
  /// **'是本链路'**
  String get audioTxSourceYes;

  /// No description provided for @audioTxNotSourceWarn.
  ///
  /// In zh, this message translates to:
  /// **'音频链路已连上，但发射来源不是它：消息与信标会从「{src}」发出。'**
  String audioTxNotSourceWarn(String src);

  /// No description provided for @audioTxPttHint.
  ///
  /// In zh, this message translates to:
  /// **'音频链路不按 PTT，只播放 AFSK。要发射需电台自身键控：VOX 或支持 PTT 的数据线。'**
  String get audioTxPttHint;

  /// No description provided for @updateChannelAliyunHint.
  ///
  /// In zh, this message translates to:
  /// **'⚠️ 由开发团队付费，请少量使用 🙏'**
  String get updateChannelAliyunHint;

  /// No description provided for @connectingAliyun.
  ///
  /// In zh, this message translates to:
  /// **'正在通过阿里云 OSS 检查更新 ☁️'**
  String get connectingAliyun;

  /// No description provided for @icomAudioSampleRate.
  ///
  /// In zh, this message translates to:
  /// **'音频采样率'**
  String get icomAudioSampleRate;

  /// No description provided for @icomAudioFmtValue.
  ///
  /// In zh, this message translates to:
  /// **'12000 Hz (LPCM 16-bit 单声道)'**
  String get icomAudioFmtValue;

  /// No description provided for @icomLanHotspotRoutingHint.
  ///
  /// In zh, this message translates to:
  /// **'连上电台热点后，电台数据会绑定到 Wi-Fi 局域网，移动数据仍用于 APRS-IS 上网。'**
  String get icomLanHotspotRoutingHint;

  /// No description provided for @posSrcSpp.
  ///
  /// In zh, this message translates to:
  /// **'外接 GPS 模块'**
  String get posSrcSpp;

  /// No description provided for @locationExtGps.
  ///
  /// In zh, this message translates to:
  /// **'外接 GPS（蓝牙）'**
  String get locationExtGps;

  /// No description provided for @dataSourceNmeaGps.
  ///
  /// In zh, this message translates to:
  /// **'外接 GPS（蓝牙）'**
  String get dataSourceNmeaGps;

  /// No description provided for @dataSourceNmeaGpsDesc.
  ///
  /// In zh, this message translates to:
  /// **'读取 GPS 模组输出的 NMEA 0183 定位语句，作为本机位置来源（只收不发）'**
  String get dataSourceNmeaGpsDesc;

  /// No description provided for @dataSourceNmeaGpsHint.
  ///
  /// In zh, this message translates to:
  /// **'这条链路供的是本机位置（不是别人的报文）：接上后位置优先用它，模组断流 30 秒后自动交回手机 GPS'**
  String get dataSourceNmeaGpsHint;

  /// No description provided for @extGpsDeviceTitle.
  ///
  /// In zh, this message translates to:
  /// **'外接 GPS'**
  String get extGpsDeviceTitle;

  /// No description provided for @extGpsDeviceDesc.
  ///
  /// In zh, this message translates to:
  /// **'蓝牙 SPP / K10 Pro BLE (Android) / 串口上的 NMEA 0183 位置来源'**
  String get extGpsDeviceDesc;

  /// No description provided for @extGpsBindTitle.
  ///
  /// In zh, this message translates to:
  /// **'设备与连接'**
  String get extGpsBindTitle;

  /// No description provided for @extGpsBindSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'扫描已配对设备并绑定（蓝牙权限与其它链路共用）'**
  String get extGpsBindSubtitle;

  /// No description provided for @extGpsTip.
  ///
  /// In zh, this message translates to:
  /// **'接上后位置优先用模组（常架在车顶或窗外，比手机与手表准）；拿不到新定位 30 秒后自动交回手机 GPS。'**
  String get extGpsTip;

  /// No description provided for @extGpsReadOnly.
  ///
  /// In zh, this message translates to:
  /// **'只收不发：模组只输出位置，不参与发射'**
  String get extGpsReadOnly;

  /// No description provided for @extGpsStatTitle.
  ///
  /// In zh, this message translates to:
  /// **'定位接收'**
  String get extGpsStatTitle;

  /// No description provided for @extGpsStats.
  ///
  /// In zh, this message translates to:
  /// **'已收定位 {rx} 条'**
  String extGpsStats(String rx);

  /// No description provided for @extGpsStatNoFix.
  ///
  /// In zh, this message translates to:
  /// **'语句有效但还没定上'**
  String get extGpsStatNoFix;

  /// No description provided for @extGpsStatMismatch.
  ///
  /// In zh, this message translates to:
  /// **'校验和不符'**
  String get extGpsStatMismatch;

  /// No description provided for @extGpsStatRejected.
  ///
  /// In zh, this message translates to:
  /// **'丢弃/无效语句'**
  String get extGpsStatRejected;

  /// No description provided for @extGpsStatIgnored.
  ///
  /// In zh, this message translates to:
  /// **'其它 NMEA 语句（已忽略）'**
  String get extGpsStatIgnored;

  /// No description provided for @extGpsSatellites.
  ///
  /// In zh, this message translates to:
  /// **'卫星'**
  String get extGpsSatellites;

  /// No description provided for @extGpsAccuracy.
  ///
  /// In zh, this message translates to:
  /// **'精度'**
  String get extGpsAccuracy;

  /// No description provided for @extGpsWaitingFix.
  ///
  /// In zh, this message translates to:
  /// **'已连接，正在搜星（还没有一次可用定位）'**
  String get extGpsWaitingFix;

  /// No description provided for @extGpsSilent.
  ///
  /// In zh, this message translates to:
  /// **'已连接，但没有收到任何语句（查供电 / 是否被别的应用占着）'**
  String get extGpsSilent;

  /// No description provided for @extGpsLogEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无外接 GPS 日志'**
  String get extGpsLogEmpty;

  /// No description provided for @ownSourceExtGpsLive.
  ///
  /// In zh, this message translates to:
  /// **'外接模块供位（手机 GPS 已让位）'**
  String get ownSourceExtGpsLive;

  /// No description provided for @deviceInUseByOther.
  ///
  /// In zh, this message translates to:
  /// **'已被其它链路占用，不能重复绑定'**
  String get deviceInUseByOther;

  /// No description provided for @extGpsStrictChecksum.
  ///
  /// In zh, this message translates to:
  /// **'严格校验和（不符即丢弃）'**
  String get extGpsStrictChecksum;

  /// No description provided for @extGpsStrictChecksumTip.
  ///
  /// In zh, this message translates to:
  /// **'默认开启：校验和不符的 GPS 语句整条丢弃，避免坏字节带偏定位。杂牌模组可关掉。'**
  String get extGpsStrictChecksumTip;

  /// No description provided for @beaconSppSource.
  ///
  /// In zh, this message translates to:
  /// **'外接 GPS 上报中'**
  String get beaconSppSource;

  /// No description provided for @beaconSppNext.
  ///
  /// In zh, this message translates to:
  /// **'外接 GPS 上报 · {s}'**
  String beaconSppNext(String s);

  /// No description provided for @linkScanAction.
  ///
  /// In zh, this message translates to:
  /// **'扫描设备'**
  String get linkScanAction;

  /// No description provided for @linkConnectAction.
  ///
  /// In zh, this message translates to:
  /// **'连接设备'**
  String get linkConnectAction;

  /// No description provided for @linkBoundDevice.
  ///
  /// In zh, this message translates to:
  /// **'已绑定设备'**
  String get linkBoundDevice;

  /// No description provided for @linkNotBound.
  ///
  /// In zh, this message translates to:
  /// **'未绑定设备'**
  String get linkNotBound;

  /// No description provided for @linkNoPaired.
  ///
  /// In zh, this message translates to:
  /// **'未找到设备 · 请先在系统蓝牙设置里配对，或插上 USB 串口线（OTG）'**
  String get linkNoPaired;

  /// No description provided for @beaconIncludeSats.
  ///
  /// In zh, this message translates to:
  /// **'卫星数'**
  String get beaconIncludeSats;

  /// No description provided for @beaconSatsNow.
  ///
  /// In zh, this message translates to:
  /// **'当前卫星数'**
  String get beaconSatsNow;

  /// No description provided for @beaconSatsHint.
  ///
  /// In zh, this message translates to:
  /// **'卫星数来自供位来源（手机 GPS 或外接 GPS 的 GGA）。SAT=nn 是非标准备注，第三方地图只当文字显示；没有值时不发 0。'**
  String get beaconSatsHint;

  /// No description provided for @extGpsFixTitle.
  ///
  /// In zh, this message translates to:
  /// **'当前定位'**
  String get extGpsFixTitle;

  /// No description provided for @extGpsFixSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'模组最近一条定位；坐标与龄期是这页最该看的两个数。'**
  String get extGpsFixSubtitle;

  /// No description provided for @extGpsFixAge.
  ///
  /// In zh, this message translates to:
  /// **'最近定位'**
  String get extGpsFixAge;

  /// No description provided for @extGpsFixType.
  ///
  /// In zh, this message translates to:
  /// **'定位类型'**
  String get extGpsFixType;

  /// No description provided for @extGpsFixType2d.
  ///
  /// In zh, this message translates to:
  /// **'二维定位（2D）'**
  String get extGpsFixType2d;

  /// No description provided for @extGpsFixType3d.
  ///
  /// In zh, this message translates to:
  /// **'三维定位（3D）'**
  String get extGpsFixType3d;

  /// No description provided for @extGpsFixTypeNoFix.
  ///
  /// In zh, this message translates to:
  /// **'未定位（GSA 说还没定上）'**
  String get extGpsFixTypeNoFix;

  /// No description provided for @extGpsFixTypeNone.
  ///
  /// In zh, this message translates to:
  /// **'模组没报（不发 GSA）'**
  String get extGpsFixTypeNone;

  /// No description provided for @extGpsFixUtc.
  ///
  /// In zh, this message translates to:
  /// **'模组时间（UTC）'**
  String get extGpsFixUtc;

  /// No description provided for @extGpsFixSource.
  ///
  /// In zh, this message translates to:
  /// **'触发语句'**
  String get extGpsFixSource;

  /// No description provided for @extGpsFixRaw.
  ///
  /// In zh, this message translates to:
  /// **'最近语句'**
  String get extGpsFixRaw;

  /// No description provided for @extGpsFixHint.
  ///
  /// In zh, this message translates to:
  /// **'精度按 HDOP 估算（≈ HDOP × 5 m），不是实测；定位类型来自 GSA，只发 RMC / GGA 的模组没有这项。'**
  String get extGpsFixHint;

  /// No description provided for @beaconSatsUnknown.
  ///
  /// In zh, this message translates to:
  /// **'当前来源没有卫星数：网络定位本来就没有，部分机型也不返回。'**
  String get beaconSatsUnknown;

  /// No description provided for @lockMapCenter.
  ///
  /// In zh, this message translates to:
  /// **'锁定地图中心'**
  String get lockMapCenter;

  /// No description provided for @unlockMapCenter.
  ///
  /// In zh, this message translates to:
  /// **'取消锁定地图中心'**
  String get unlockMapCenter;

  /// No description provided for @partners.
  ///
  /// In zh, this message translates to:
  /// **'伙伴'**
  String get partners;

  /// No description provided for @partnerAprsnetCnDesc.
  ///
  /// In zh, this message translates to:
  /// **'信标不止，回响不息'**
  String get partnerAprsnetCnDesc;

  /// No description provided for @serverMissing.
  ///
  /// In zh, this message translates to:
  /// **'未配置'**
  String get serverMissing;

  /// No description provided for @serverMissingWarning.
  ///
  /// In zh, this message translates to:
  /// **'服务器地址没填 · 连不上 APRS-IS，先填一个服务器地址再连接'**
  String get serverMissingWarning;

  /// No description provided for @historyExportGpx.
  ///
  /// In zh, this message translates to:
  /// **'导出 GPX'**
  String get historyExportGpx;

  /// No description provided for @gpxRangeTitle.
  ///
  /// In zh, this message translates to:
  /// **'选择要导出的时间范围'**
  String get gpxRangeTitle;

  /// No description provided for @gpxRangeToday.
  ///
  /// In zh, this message translates to:
  /// **'今天'**
  String get gpxRangeToday;

  /// No description provided for @gpxRangeWeek.
  ///
  /// In zh, this message translates to:
  /// **'最近 7 天'**
  String get gpxRangeWeek;

  /// No description provided for @gpxRangeMonth.
  ///
  /// In zh, this message translates to:
  /// **'最近 30 天'**
  String get gpxRangeMonth;

  /// No description provided for @gpxRangeYear.
  ///
  /// In zh, this message translates to:
  /// **'最近 1 年'**
  String get gpxRangeYear;

  /// No description provided for @gpxRangeCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义时间'**
  String get gpxRangeCustom;

  /// No description provided for @gpxRangeEmpty.
  ///
  /// In zh, this message translates to:
  /// **'这个范围里没有轨迹点。'**
  String get gpxRangeEmpty;

  /// No description provided for @gpxExported.
  ///
  /// In zh, this message translates to:
  /// **'已导出 {days} 天 · {points} 个轨迹点'**
  String gpxExported(String days, String points);

  /// No description provided for @gpxExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出失败，请检查存储权限或剩余空间'**
  String get gpxExportFailed;

  /// No description provided for @gpxSavedTo.
  ///
  /// In zh, this message translates to:
  /// **'已保存到：{path}'**
  String gpxSavedTo(String path);

  /// No description provided for @permCheckTitle.
  ///
  /// In zh, this message translates to:
  /// **'权限被关掉了'**
  String get permCheckTitle;

  /// No description provided for @permCheckLocation.
  ///
  /// In zh, this message translates to:
  /// **'定位权限没开，地图标不出位置，也不能上报。'**
  String get permCheckLocation;

  /// No description provided for @permCheckNotify.
  ///
  /// In zh, this message translates to:
  /// **'通知权限没开，提醒和生命守护告警都看不到。'**
  String get permCheckNotify;

  /// No description provided for @searchHistoryTitle.
  ///
  /// In zh, this message translates to:
  /// **'最近搜过的'**
  String get searchHistoryTitle;

  /// No description provided for @serverHistoryTitle.
  ///
  /// In zh, this message translates to:
  /// **'最近连过的服务器'**
  String get serverHistoryTitle;

  /// No description provided for @serverAccountTitle.
  ///
  /// In zh, this message translates to:
  /// **'账号'**
  String get serverAccountTitle;

  /// No description provided for @serverAccountHint.
  ///
  /// In zh, this message translates to:
  /// **'服务器给的账号'**
  String get serverAccountHint;

  /// No description provided for @serverPasswordTitle.
  ///
  /// In zh, this message translates to:
  /// **'口令'**
  String get serverPasswordTitle;

  /// No description provided for @serverPasswordHint.
  ///
  /// In zh, this message translates to:
  /// **'服务器给的口令'**
  String get serverPasswordHint;

  /// No description provided for @serverAccountNote.
  ///
  /// In zh, this message translates to:
  /// **'只有 APRSNETCN 这类服务器要账号和口令，标准 APRS-IS 留空就行。'**
  String get serverAccountNote;

  /// No description provided for @acnSyncTitle.
  ///
  /// In zh, this message translates to:
  /// **'同步 24 小时台站'**
  String get acnSyncTitle;

  /// No description provided for @acnSyncLast.
  ///
  /// In zh, this message translates to:
  /// **'上次同步'**
  String get acnSyncLast;

  /// No description provided for @acnSyncDone.
  ///
  /// In zh, this message translates to:
  /// **'服务器上有 {total} 台，新并入 {added} 台'**
  String acnSyncDone(String total, String added);

  /// No description provided for @acnSyncNoAccount.
  ///
  /// In zh, this message translates to:
  /// **'填了账号和口令才能同步。'**
  String get acnSyncNoAccount;

  /// No description provided for @stationSource.
  ///
  /// In zh, this message translates to:
  /// **'来源'**
  String get stationSource;

  /// No description provided for @acnCardTitle.
  ///
  /// In zh, this message translates to:
  /// **'APRSNETCN SERVER'**
  String get acnCardTitle;

  /// No description provided for @acnCardSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'基于 APRSNETCN SERVER 协议的服务器，收发都能走它。'**
  String get acnCardSubtitle;

  /// No description provided for @acnLinkSwitch.
  ///
  /// In zh, this message translates to:
  /// **'APRSNETCN'**
  String get acnLinkSwitch;

  /// No description provided for @acnLinkStatus.
  ///
  /// In zh, this message translates to:
  /// **'链路状态'**
  String get acnLinkStatus;

  /// No description provided for @acnLinkNote.
  ///
  /// In zh, this message translates to:
  /// **'报文从你在链路卡片上勾选的那条发。这条链路收来的台站会标成来自服务器，也不做网关转递。'**
  String get acnLinkNote;

  /// No description provided for @acnAccountNote.
  ///
  /// In zh, this message translates to:
  /// **'服务器发给白名单呼号的账号口令。留空就只按 passcode 收报文。'**
  String get acnAccountNote;

  /// No description provided for @packetSrcAcn.
  ///
  /// In zh, this message translates to:
  /// **'APRSNETCN'**
  String get packetSrcAcn;

  /// No description provided for @acnLoginTitle.
  ///
  /// In zh, this message translates to:
  /// **'登录'**
  String get acnLoginTitle;

  /// No description provided for @acnLoginOk.
  ///
  /// In zh, this message translates to:
  /// **'已验证'**
  String get acnLoginOk;

  /// No description provided for @acnLoginRejected.
  ///
  /// In zh, this message translates to:
  /// **'账号或口令不对'**
  String get acnLoginRejected;

  /// No description provided for @acnSyncNow.
  ///
  /// In zh, this message translates to:
  /// **'立即同步'**
  String get acnSyncNow;

  /// No description provided for @acnSyncing.
  ///
  /// In zh, this message translates to:
  /// **'同步中…'**
  String get acnSyncing;

  /// No description provided for @acnSyncHint.
  ///
  /// In zh, this message translates to:
  /// **'按下按钮才拉，连上链路不会自己拉。'**
  String get acnSyncHint;

  /// No description provided for @sourceGroupInternet.
  ///
  /// In zh, this message translates to:
  /// **'互联网链接'**
  String get sourceGroupInternet;

  /// No description provided for @sourceGroupRadio.
  ///
  /// In zh, this message translates to:
  /// **'电台链路'**
  String get sourceGroupRadio;

  /// No description provided for @acnPageLead.
  ///
  /// In zh, this message translates to:
  /// **'基于 APRSNETCN SERVER 协议的 APRS-IS 服务器。地址在「设置 → 服务器」里填，收发都走它；两条链路可同时在线。'**
  String get acnPageLead;

  /// No description provided for @acnServerProto.
  ///
  /// In zh, this message translates to:
  /// **'服务器协议'**
  String get acnServerProto;

  /// No description provided for @acnServerRetention.
  ///
  /// In zh, this message translates to:
  /// **'位置保留 {hours} 小时'**
  String acnServerRetention(String hours);

  /// No description provided for @acnDefaultFilter.
  ///
  /// In zh, this message translates to:
  /// **'默认订阅'**
  String get acnDefaultFilter;

  /// No description provided for @acnAllPackets.
  ///
  /// In zh, this message translates to:
  /// **'全部报文'**
  String get acnAllPackets;

  /// No description provided for @acnOpenMap.
  ///
  /// In zh, this message translates to:
  /// **'台站地图'**
  String get acnOpenMap;

  /// No description provided for @channelsSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'两台服务器可以同时在线，报文两边各收一份。'**
  String get channelsSubtitle;

  /// No description provided for @acnOpenSettings.
  ///
  /// In zh, this message translates to:
  /// **'地址与账号'**
  String get acnOpenSettings;

  /// No description provided for @acnFilterTitle.
  ///
  /// In zh, this message translates to:
  /// **'筛选'**
  String get acnFilterTitle;

  /// No description provided for @acnFilterSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'半径内的台站，加上你列的呼号。'**
  String get acnFilterSubtitle;

  /// No description provided for @acnFilterRadius.
  ///
  /// In zh, this message translates to:
  /// **'半径（公里）'**
  String get acnFilterRadius;

  /// No description provided for @acnFilterCalls.
  ///
  /// In zh, this message translates to:
  /// **'再加上这些呼号'**
  String get acnFilterCalls;

  /// No description provided for @acnFilterCallsHint.
  ///
  /// In zh, this message translates to:
  /// **'呼号，按回车加上'**
  String get acnFilterCallsHint;

  /// No description provided for @txChannel.
  ///
  /// In zh, this message translates to:
  /// **'发送渠道'**
  String get txChannel;

  /// No description provided for @txChannelHint.
  ///
  /// In zh, this message translates to:
  /// **'报文只从这一条发。'**
  String get txChannelHint;

  /// No description provided for @translateProviderBili.
  ///
  /// In zh, this message translates to:
  /// **'B站 Index-Translate'**
  String get translateProviderBili;

  /// No description provided for @translateProviderBiliDesc.
  ///
  /// In zh, this message translates to:
  /// **'免密钥，免费。B 站公开的翻译模型，公共接口不保证一直可用。'**
  String get translateProviderBiliDesc;

  /// No description provided for @translateBiliUrl.
  ///
  /// In zh, this message translates to:
  /// **'接口地址'**
  String get translateBiliUrl;

  /// No description provided for @translateBiliModel.
  ///
  /// In zh, this message translates to:
  /// **'模型'**
  String get translateBiliModel;

  /// No description provided for @translateBiliTip.
  ///
  /// In zh, this message translates to:
  /// **'公共接口可能限流。自己部署时把地址和模型换成自己的。'**
  String get translateBiliTip;

  /// No description provided for @txSourcePick.
  ///
  /// In zh, this message translates to:
  /// **'用这条链路发送'**
  String get txSourcePick;

  /// No description provided for @acnPasscodeHint.
  ///
  /// In zh, this message translates to:
  /// **'留空就用 APRS-IS 那条链路的 passcode'**
  String get acnPasscodeHint;

  /// No description provided for @aprsIsServerTitle.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS 服务器'**
  String get aprsIsServerTitle;

  /// No description provided for @aprsIsServerLead.
  ///
  /// In zh, this message translates to:
  /// **'地址、端口与 passcode 都填在这里。'**
  String get aprsIsServerLead;

  /// No description provided for @aprsIsCardSubtitle.
  ///
  /// In zh, this message translates to:
  /// **'登录参数与连接状态'**
  String get aprsIsCardSubtitle;

  /// No description provided for @aprsIsEntryDesc.
  ///
  /// In zh, this message translates to:
  /// **'地址、端口与 passcode'**
  String get aprsIsEntryDesc;

  /// No description provided for @txKindPosition.
  ///
  /// In zh, this message translates to:
  /// **'位置与状态报文'**
  String get txKindPosition;

  /// No description provided for @notifLiveTitle.
  ///
  /// In zh, this message translates to:
  /// **'实时通知'**
  String get notifLiveTitle;

  /// No description provided for @notifLiveHint.
  ///
  /// In zh, this message translates to:
  /// **'开启后，Android 16 会把常驻通知提成状态栏那一小条，iPhone 上显示在灵动岛和锁屏；显示什么在下面选。'**
  String get notifLiveHint;

  /// No description provided for @notifTitle.
  ///
  /// In zh, this message translates to:
  /// **'通知'**
  String get notifTitle;

  /// No description provided for @notifStyleTitle.
  ///
  /// In zh, this message translates to:
  /// **'通知显示样式'**
  String get notifStyleTitle;

  /// No description provided for @notifStylePlain.
  ///
  /// In zh, this message translates to:
  /// **'普通常驻通知'**
  String get notifStylePlain;

  /// No description provided for @notifStylePlainDesc.
  ///
  /// In zh, this message translates to:
  /// **'通知栏里一条常驻通知，展开看全部文字。'**
  String get notifStylePlainDesc;

  /// No description provided for @notifStyleLive.
  ///
  /// In zh, this message translates to:
  /// **'实时更新'**
  String get notifStyleLive;

  /// No description provided for @notifDiag.
  ///
  /// In zh, this message translates to:
  /// **'通知诊断'**
  String get notifDiag;

  /// No description provided for @notifDiagDesc.
  ///
  /// In zh, this message translates to:
  /// **'看这台手机支持不支持实时更新、焦点通知，缺哪一环。'**
  String get notifDiagDesc;

  /// No description provided for @notifStyleFocus.
  ///
  /// In zh, this message translates to:
  /// **'小米焦点通知'**
  String get notifStyleFocus;

  /// No description provided for @notifStyleFocusDesc.
  ///
  /// In zh, this message translates to:
  /// **'小米、Redmi、POCO 上试小米的焦点通知（超级岛）；没有厂商许可时，照样退回实时更新或普通通知。'**
  String get notifStyleFocusDesc;

  /// No description provided for @notifLiveTextTitle.
  ///
  /// In zh, this message translates to:
  /// **'实时更新的文字'**
  String get notifLiveTextTitle;

  /// No description provided for @notifLiveTextDefault.
  ///
  /// In zh, this message translates to:
  /// **'默认'**
  String get notifLiveTextDefault;

  /// No description provided for @notifLiveTextCounts.
  ///
  /// In zh, this message translates to:
  /// **'收发数'**
  String get notifLiveTextCounts;

  /// No description provided for @notifLiveTextGrid.
  ///
  /// In zh, this message translates to:
  /// **'网格'**
  String get notifLiveTextGrid;

  /// No description provided for @notifLiveTextCourse.
  ///
  /// In zh, this message translates to:
  /// **'朝向'**
  String get notifLiveTextCourse;

  /// No description provided for @notifLiveTextBeacon.
  ///
  /// In zh, this message translates to:
  /// **'发射倒计时'**
  String get notifLiveTextBeacon;

  /// No description provided for @notifLiveOff.
  ///
  /// In zh, this message translates to:
  /// **'这一档暂时停用：在部分系统上它会把常驻通知弄没。现在按普通常驻通知发。'**
  String get notifLiveOff;

  /// No description provided for @notifLiveTextMsgs.
  ///
  /// In zh, this message translates to:
  /// **'未读消息'**
  String get notifLiveTextMsgs;

  /// No description provided for @notifLiveTextNear.
  ///
  /// In zh, this message translates to:
  /// **'附近台站'**
  String get notifLiveTextNear;

  /// No description provided for @notifLiveTextSpeed.
  ///
  /// In zh, this message translates to:
  /// **'速度'**
  String get notifLiveTextSpeed;

  /// No description provided for @notifLiveTextAlt.
  ///
  /// In zh, this message translates to:
  /// **'高度'**
  String get notifLiveTextAlt;

  /// No description provided for @notifLiveTextHr.
  ///
  /// In zh, this message translates to:
  /// **'心率'**
  String get notifLiveTextHr;

  /// No description provided for @notifLiveTextBatt.
  ///
  /// In zh, this message translates to:
  /// **'电量'**
  String get notifLiveTextBatt;

  /// No description provided for @notifLiveTextTrip.
  ///
  /// In zh, this message translates to:
  /// **'本次里程'**
  String get notifLiveTextTrip;

  /// No description provided for @notifLiveNearShort.
  ///
  /// In zh, this message translates to:
  /// **'{n} 台'**
  String notifLiveNearShort(String n);

  /// No description provided for @consentTitle.
  ///
  /// In zh, this message translates to:
  /// **'上传与发射的单独同意'**
  String get consentTitle;

  /// No description provided for @consentLead.
  ///
  /// In zh, this message translates to:
  /// **'开启上传或发射之前，先单独确认下面三件事。'**
  String get consentLead;

  /// No description provided for @consentNatureTitle.
  ///
  /// In zh, this message translates to:
  /// **'信息性质'**
  String get consentNatureTitle;

  /// No description provided for @consentNatureBody.
  ///
  /// In zh, this message translates to:
  /// **'你即将上传的内容包含行踪轨迹，属于《个人信息保护法》下的敏感个人信息。'**
  String get consentNatureBody;

  /// No description provided for @consentNeedTitle.
  ///
  /// In zh, this message translates to:
  /// **'必要性'**
  String get consentNeedTitle;

  /// No description provided for @consentNeedBody.
  ///
  /// In zh, this message translates to:
  /// **'APRS 功能依赖把位置发到公开网络，不存在不上传就能实现同等功能的替代方式。'**
  String get consentNeedBody;

  /// No description provided for @consentImpactTitle.
  ///
  /// In zh, this message translates to:
  /// **'对个人权益的影响'**
  String get consentImpactTitle;

  /// No description provided for @consentImpactBody.
  ///
  /// In zh, this message translates to:
  /// **'数据进入 APRS-IS 后由第三方服务器存储，部分公开服务器对位置的留存可达 180 天或更久。'**
  String get consentImpactBody;

  /// No description provided for @consentAgree.
  ///
  /// In zh, this message translates to:
  /// **'我同意'**
  String get consentAgree;

  /// No description provided for @consentScopeInternet.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS 信标上传'**
  String get consentScopeInternet;

  /// No description provided for @consentScopeRf.
  ///
  /// In zh, this message translates to:
  /// **'射频信标发射'**
  String get consentScopeRf;

  /// No description provided for @consentScopeIgate.
  ///
  /// In zh, this message translates to:
  /// **'iGate 转发'**
  String get consentScopeIgate;

  /// No description provided for @consentAccept.
  ///
  /// In zh, this message translates to:
  /// **'同意并开启'**
  String get consentAccept;

  /// No description provided for @consentCancel.
  ///
  /// In zh, this message translates to:
  /// **'暂不开启'**
  String get consentCancel;

  /// No description provided for @consentPickOne.
  ///
  /// In zh, this message translates to:
  /// **'至少勾选一项要开启的功能。'**
  String get consentPickOne;

  /// No description provided for @consentPickAgree.
  ///
  /// In zh, this message translates to:
  /// **'请先勾选「我同意」。'**
  String get consentPickAgree;

  /// No description provided for @consentSection.
  ///
  /// In zh, this message translates to:
  /// **'单独同意'**
  String get consentSection;

  /// No description provided for @consentSectionHint.
  ///
  /// In zh, this message translates to:
  /// **'关掉一项，对应功能立刻停止发送新数据；已经发出去的收不回。'**
  String get consentSectionHint;

  /// No description provided for @consentLogTitle.
  ///
  /// In zh, this message translates to:
  /// **'同意日志'**
  String get consentLogTitle;

  /// No description provided for @consentLogEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有记录。'**
  String get consentLogEmpty;

  /// No description provided for @consentLogClear.
  ///
  /// In zh, this message translates to:
  /// **'清除同意日志'**
  String get consentLogClear;

  /// No description provided for @consentLogClearHint.
  ///
  /// In zh, this message translates to:
  /// **'只清日志，已经作出的同意不受影响。'**
  String get consentLogClearHint;

  /// No description provided for @consentLogCleared.
  ///
  /// In zh, this message translates to:
  /// **'同意日志已清除'**
  String get consentLogCleared;

  /// No description provided for @consentActGrant.
  ///
  /// In zh, this message translates to:
  /// **'同意'**
  String get consentActGrant;

  /// No description provided for @consentActRevoke.
  ///
  /// In zh, this message translates to:
  /// **'撤回'**
  String get consentActRevoke;

  /// No description provided for @autoStartTitle.
  ///
  /// In zh, this message translates to:
  /// **'打开软件时'**
  String get autoStartTitle;

  /// No description provided for @autoStartNone.
  ///
  /// In zh, this message translates to:
  /// **'不做操作'**
  String get autoStartNone;

  /// No description provided for @autoStartConnect.
  ///
  /// In zh, this message translates to:
  /// **'自动连接'**
  String get autoStartConnect;

  /// No description provided for @autoStartReport.
  ///
  /// In zh, this message translates to:
  /// **'自动上报'**
  String get autoStartReport;

  /// No description provided for @autoStartNoneHint.
  ///
  /// In zh, this message translates to:
  /// **'打开软件后什么都不做。'**
  String get autoStartNoneHint;

  /// No description provided for @autoStartConnectHint.
  ///
  /// In zh, this message translates to:
  /// **'打开软件后自动连上服务器，上报仍然要你自己点。'**
  String get autoStartConnectHint;

  /// No description provided for @autoStartReportHint.
  ///
  /// In zh, this message translates to:
  /// **'打开软件后自动连上服务器，并直接开始上报位置。'**
  String get autoStartReportHint;

  /// No description provided for @autoStartAskTitle.
  ///
  /// In zh, this message translates to:
  /// **'要开启吗'**
  String get autoStartAskTitle;

  /// No description provided for @autoStartAskConnect.
  ///
  /// In zh, this message translates to:
  /// **'以后每次打开软件都会自动连接服务器。'**
  String get autoStartAskConnect;

  /// No description provided for @autoStartAskReport.
  ///
  /// In zh, this message translates to:
  /// **'以后每次打开软件都会自动连接服务器，并开始上报位置。'**
  String get autoStartAskReport;

  /// No description provided for @autoStartAskOk.
  ///
  /// In zh, this message translates to:
  /// **'开启'**
  String get autoStartAskOk;

  /// No description provided for @autoStartAskCancel.
  ///
  /// In zh, this message translates to:
  /// **'取消'**
  String get autoStartAskCancel;

  /// No description provided for @mvTitle.
  ///
  /// In zh, this message translates to:
  /// **'需要更新'**
  String get mvTitle;

  /// No description provided for @mvBody.
  ///
  /// In zh, this message translates to:
  /// **'本版本已停止支持。更新到 {min} 或更高版本之后才能继续使用。'**
  String mvBody(String min);

  /// No description provided for @mvCurrent.
  ///
  /// In zh, this message translates to:
  /// **'当前版本'**
  String get mvCurrent;

  /// No description provided for @mvRequired.
  ///
  /// In zh, this message translates to:
  /// **'最低版本'**
  String get mvRequired;

  /// No description provided for @mvReason.
  ///
  /// In zh, this message translates to:
  /// **'说明'**
  String get mvReason;

  /// No description provided for @mvUpdate.
  ///
  /// In zh, this message translates to:
  /// **'去更新'**
  String get mvUpdate;

  /// No description provided for @mvExit.
  ///
  /// In zh, this message translates to:
  /// **'退出应用'**
  String get mvExit;

  /// No description provided for @mvChecking.
  ///
  /// In zh, this message translates to:
  /// **'正在检查…'**
  String get mvChecking;

  /// No description provided for @featureCat.
  ///
  /// In zh, this message translates to:
  /// **'功能'**
  String get featureCat;

  /// No description provided for @featureCatDesc.
  ///
  /// In zh, this message translates to:
  /// **'自选模块与精简模式'**
  String get featureCatDesc;

  /// No description provided for @featureLite.
  ///
  /// In zh, this message translates to:
  /// **'精简模式'**
  String get featureLite;

  /// No description provided for @featureLiteDesc.
  ///
  /// In zh, this message translates to:
  /// **'只留 APRS 收发，界面换成极简布局。'**
  String get featureLiteDesc;

  /// No description provided for @featureModules.
  ///
  /// In zh, this message translates to:
  /// **'模块'**
  String get featureModules;

  /// No description provided for @featureLiteBlocks.
  ///
  /// In zh, this message translates to:
  /// **'精简模式下模块都关着，关掉精简模式再选。'**
  String get featureLiteBlocks;

  /// No description provided for @featureWeather.
  ///
  /// In zh, this message translates to:
  /// **'天气'**
  String get featureWeather;

  /// No description provided for @featureTranslate.
  ///
  /// In zh, this message translates to:
  /// **'翻译'**
  String get featureTranslate;

  /// No description provided for @manualTitle.
  ///
  /// In zh, this message translates to:
  /// **'使用手册'**
  String get manualTitle;

  /// No description provided for @ssidCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义后缀'**
  String get ssidCustom;

  /// No description provided for @ssidCustomHint.
  ///
  /// In zh, this message translates to:
  /// **'1–2 位数字或字母'**
  String get ssidCustomHint;

  /// No description provided for @ssidInvalid.
  ///
  /// In zh, this message translates to:
  /// **'后缀只能是 1–2 位数字或字母'**
  String get ssidInvalid;

  /// No description provided for @ssidUse.
  ///
  /// In zh, this message translates to:
  /// **'用这个'**
  String get ssidUse;

  /// No description provided for @icomTxTailLabel.
  ///
  /// In zh, this message translates to:
  /// **'发射后置延迟 (Post TX Delay, ms)'**
  String get icomTxTailLabel;

  /// No description provided for @cracCertTitle.
  ///
  /// In zh, this message translates to:
  /// **'操作证书查询'**
  String get cracCertTitle;

  /// No description provided for @cracCertName.
  ///
  /// In zh, this message translates to:
  /// **'姓名'**
  String get cracCertName;

  /// No description provided for @cracCertNumber.
  ///
  /// In zh, this message translates to:
  /// **'证书编号'**
  String get cracCertNumber;

  /// No description provided for @cracCertId.
  ///
  /// In zh, this message translates to:
  /// **'身份证件 ID'**
  String get cracCertId;

  /// No description provided for @cracCertPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'姓名和证书编号只用于这次查询验证。服务器不收集，软件也不收集，结果只留在本机。'**
  String get cracCertPrivacy;

  /// No description provided for @cracCertQuery.
  ///
  /// In zh, this message translates to:
  /// **'查询'**
  String get cracCertQuery;

  /// No description provided for @cracCertQuerying.
  ///
  /// In zh, this message translates to:
  /// **'查询中…'**
  String get cracCertQuerying;

  /// No description provided for @cracCertResult.
  ///
  /// In zh, this message translates to:
  /// **'查询结果'**
  String get cracCertResult;

  /// No description provided for @cracCertNeedName.
  ///
  /// In zh, this message translates to:
  /// **'先填姓名'**
  String get cracCertNeedName;

  /// No description provided for @cracCertNeedKey.
  ///
  /// In zh, this message translates to:
  /// **'证书编号要填'**
  String get cracCertNeedKey;

  /// No description provided for @cracCertNotFound.
  ///
  /// In zh, this message translates to:
  /// **'没有查到记录'**
  String get cracCertNotFound;

  /// No description provided for @cracCertFailed.
  ///
  /// In zh, this message translates to:
  /// **'查询失败：'**
  String get cracCertFailed;

  /// No description provided for @cracCertSaved.
  ///
  /// In zh, this message translates to:
  /// **'已记到呼号 {call}'**
  String cracCertSaved(String call);

  /// No description provided for @cracCertOtherCall.
  ///
  /// In zh, this message translates to:
  /// **'这条登记的是 {call}，没记到当前呼号'**
  String cracCertOtherCall(String call);

  /// No description provided for @cracCertType.
  ///
  /// In zh, this message translates to:
  /// **'证书类别'**
  String get cracCertType;

  /// No description provided for @cracCertCall.
  ///
  /// In zh, this message translates to:
  /// **'呼号'**
  String get cracCertCall;

  /// No description provided for @cracCertPassDate.
  ///
  /// In zh, this message translates to:
  /// **'通过日期'**
  String get cracCertPassDate;

  /// No description provided for @cracCertIssueDate.
  ///
  /// In zh, this message translates to:
  /// **'核发日期'**
  String get cracCertIssueDate;

  /// No description provided for @cracCertRegion.
  ///
  /// In zh, this message translates to:
  /// **'地点'**
  String get cracCertRegion;

  /// No description provided for @cracCertValid.
  ///
  /// In zh, this message translates to:
  /// **'有效期至'**
  String get cracCertValid;

  /// No description provided for @cracCertBadge.
  ///
  /// In zh, this message translates to:
  /// **'{type} 类操作证'**
  String cracCertBadge(String type);

  /// No description provided for @cracCertInfo.
  ///
  /// In zh, this message translates to:
  /// **'认证信息'**
  String get cracCertInfo;

  /// No description provided for @cracCertChecked.
  ///
  /// In zh, this message translates to:
  /// **'查询时间'**
  String get cracCertChecked;

  /// No description provided for @cracCertClear.
  ///
  /// In zh, this message translates to:
  /// **'清除认证信息'**
  String get cracCertClear;

  /// No description provided for @cracCertClearAsk.
  ///
  /// In zh, this message translates to:
  /// **'清除后这一页不再显示认证信息，可以重新查。'**
  String get cracCertClearAsk;

  /// No description provided for @cracCertClearDone.
  ///
  /// In zh, this message translates to:
  /// **'已清除认证信息'**
  String get cracCertClearDone;

  /// No description provided for @devLockTitle.
  ///
  /// In zh, this message translates to:
  /// **'开发人员口令'**
  String get devLockTitle;

  /// No description provided for @devLockTip.
  ///
  /// In zh, this message translates to:
  /// **'已锁定，长按输口令'**
  String get devLockTip;

  /// No description provided for @devLockWrong.
  ///
  /// In zh, this message translates to:
  /// **'口令不对'**
  String get devLockWrong;

  /// No description provided for @cracCertVerified.
  ///
  /// In zh, this message translates to:
  /// **'已认证'**
  String get cracCertVerified;

  /// No description provided for @gpsSampleTitle.
  ///
  /// In zh, this message translates to:
  /// **'GPS 采样间隔'**
  String get gpsSampleTitle;

  /// No description provided for @gpsSampleSec.
  ///
  /// In zh, this message translates to:
  /// **'{s} 秒'**
  String gpsSampleSec(String s);

  /// No description provided for @historyRecord.
  ///
  /// In zh, this message translates to:
  /// **'记录历史轨迹'**
  String get historyRecord;

  /// No description provided for @historyEmptyOff.
  ///
  /// In zh, this message translates to:
  /// **'记录没开。打开上面的开关才会记。'**
  String get historyEmptyOff;

  /// No description provided for @cracCertClosed.
  ///
  /// In zh, this message translates to:
  /// **'暂不开放'**
  String get cracCertClosed;

  /// No description provided for @cracCertWhyRequired.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS 协议 软件开发者有责任与义务验证软件使用者为业余无线电爱好者'**
  String get cracCertWhyRequired;

  /// No description provided for @cracCertEntry.
  ///
  /// In zh, this message translates to:
  /// **'操作证验证'**
  String get cracCertEntry;

  /// No description provided for @cracCertVoluntary.
  ///
  /// In zh, this message translates to:
  /// **'验证自愿，不验证也能照常用。'**
  String get cracCertVoluntary;

  /// No description provided for @cracCertLocal.
  ///
  /// In zh, this message translates to:
  /// **'查询由程序直接完成，没有人工审核。结果只回本机，只保留是否通过和证书类别。'**
  String get cracCertLocal;

  /// No description provided for @oobeCallInvalid.
  ///
  /// In zh, this message translates to:
  /// **'呼号格式不对。常见的写法是 BG7LZQ 或 JA1AA。'**
  String get oobeCallInvalid;

  /// No description provided for @oobeSsidInvalid.
  ///
  /// In zh, this message translates to:
  /// **'后缀只能是一位或两位数字、字母。'**
  String get oobeSsidInvalid;

  /// No description provided for @oobeFinishLocal.
  ///
  /// In zh, this message translates to:
  /// **'完成'**
  String get oobeFinishLocal;

  /// No description provided for @oobeDoneTitle.
  ///
  /// In zh, this message translates to:
  /// **'配置完成'**
  String get oobeDoneTitle;

  /// No description provided for @oobeDoneLocalNote.
  ///
  /// In zh, this message translates to:
  /// **'地址留空，现在是纯本地模式。要联网去设置里的服务器。'**
  String get oobeDoneLocalNote;

  /// No description provided for @oobeDoneConnectNote.
  ///
  /// In zh, this message translates to:
  /// **'点完成后会连接 {link}。'**
  String oobeDoneConnectNote(String link);

  /// No description provided for @oobeDoneSymbolLabel.
  ///
  /// In zh, this message translates to:
  /// **'符号'**
  String get oobeDoneSymbolLabel;

  /// No description provided for @oobeDoneUnset.
  ///
  /// In zh, this message translates to:
  /// **'未填'**
  String get oobeDoneUnset;

  /// No description provided for @oobeDoneMap.
  ///
  /// In zh, this message translates to:
  /// **'看台站'**
  String get oobeDoneMap;

  /// No description provided for @oobeDoneMapDesc.
  ///
  /// In zh, this message translates to:
  /// **'地图和台站两个页签里是附近的台站。'**
  String get oobeDoneMapDesc;

  /// No description provided for @oobeDoneBeacon.
  ///
  /// In zh, this message translates to:
  /// **'发位置'**
  String get oobeDoneBeacon;

  /// No description provided for @oobeDoneBeaconDesc.
  ///
  /// In zh, this message translates to:
  /// **'连上之后，地图页底部有开始上报的按钮。'**
  String get oobeDoneBeaconDesc;

  /// No description provided for @oobeDoneManualDesc.
  ///
  /// In zh, this message translates to:
  /// **'设置里有使用手册。设备怎么接、发不出去怎么查都写在里面。'**
  String get oobeDoneManualDesc;

  /// No description provided for @oobeRestore.
  ///
  /// In zh, this message translates to:
  /// **'从备份恢复'**
  String get oobeRestore;

  /// No description provided for @trayCloseToTray.
  ///
  /// In zh, this message translates to:
  /// **'关闭窗口时最小化到托盘'**
  String get trayCloseToTray;

  /// No description provided for @trayMenuShow.
  ///
  /// In zh, this message translates to:
  /// **'显示主窗口'**
  String get trayMenuShow;

  /// No description provided for @trayMenuHide.
  ///
  /// In zh, this message translates to:
  /// **'隐藏到托盘'**
  String get trayMenuHide;

  /// No description provided for @trayMenuQuit.
  ///
  /// In zh, this message translates to:
  /// **'退出 APRSLocus'**
  String get trayMenuQuit;

  /// No description provided for @beaconFuzz.
  ///
  /// In zh, this message translates to:
  /// **'定位模糊'**
  String get beaconFuzz;

  /// No description provided for @beaconFuzzOff.
  ///
  /// In zh, this message translates to:
  /// **'关'**
  String get beaconFuzzOff;

  /// No description provided for @beaconFuzz200m.
  ///
  /// In zh, this message translates to:
  /// **'约 200 米'**
  String get beaconFuzz200m;

  /// No description provided for @beaconFuzz2km.
  ///
  /// In zh, this message translates to:
  /// **'约 2 公里'**
  String get beaconFuzz2km;

  /// No description provided for @beaconFuzz20km.
  ///
  /// In zh, this message translates to:
  /// **'约 20 公里'**
  String get beaconFuzz20km;

  /// No description provided for @subsTitle.
  ///
  /// In zh, this message translates to:
  /// **'订阅'**
  String get subsTitle;

  /// No description provided for @subsLead.
  ///
  /// In zh, this message translates to:
  /// **'盯住一个台站、一个中继，或者报文里的一个词。命中记在下面。'**
  String get subsLead;

  /// No description provided for @subsAdd.
  ///
  /// In zh, this message translates to:
  /// **'加一条订阅'**
  String get subsAdd;

  /// No description provided for @subsKindStation.
  ///
  /// In zh, this message translates to:
  /// **'台站'**
  String get subsKindStation;

  /// No description provided for @subsKindDigi.
  ///
  /// In zh, this message translates to:
  /// **'中继'**
  String get subsKindDigi;

  /// No description provided for @subsKindKeyword.
  ///
  /// In zh, this message translates to:
  /// **'关键词'**
  String get subsKindKeyword;

  /// No description provided for @subsFieldStation.
  ///
  /// In zh, this message translates to:
  /// **'呼号，可省略 SSID'**
  String get subsFieldStation;

  /// No description provided for @subsFieldDigi.
  ///
  /// In zh, this message translates to:
  /// **'中继或网关呼号'**
  String get subsFieldDigi;

  /// No description provided for @subsFieldKeyword.
  ///
  /// In zh, this message translates to:
  /// **'报文里出现的词'**
  String get subsFieldKeyword;

  /// No description provided for @subsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有订阅'**
  String get subsEmpty;

  /// No description provided for @subsEmptyNote.
  ///
  /// In zh, this message translates to:
  /// **'加一条之后，命中的报文会出现在这里。'**
  String get subsEmptyNote;

  /// No description provided for @subsHitsTitle.
  ///
  /// In zh, this message translates to:
  /// **'命中记录'**
  String get subsHitsTitle;

  /// No description provided for @subsNoHits.
  ///
  /// In zh, this message translates to:
  /// **'还没有命中。'**
  String get subsNoHits;

  /// No description provided for @subsHitsCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 条'**
  String subsHitsCount(String n);

  /// No description provided for @subsClear.
  ///
  /// In zh, this message translates to:
  /// **'清空'**
  String get subsClear;

  /// No description provided for @subsAdded.
  ///
  /// In zh, this message translates to:
  /// **'已订阅 {v}'**
  String subsAdded(String v);

  /// No description provided for @subsExists.
  ///
  /// In zh, this message translates to:
  /// **'{v} 已经订阅过了'**
  String subsExists(String v);

  /// No description provided for @subsRemoved.
  ///
  /// In zh, this message translates to:
  /// **'已取消订阅'**
  String get subsRemoved;

  /// No description provided for @subsMenuOn.
  ///
  /// In zh, this message translates to:
  /// **'订阅这个台站'**
  String get subsMenuOn;

  /// No description provided for @subsMenuOff.
  ///
  /// In zh, this message translates to:
  /// **'取消订阅'**
  String get subsMenuOff;

  /// No description provided for @subsCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制报文'**
  String get subsCopied;

  /// No description provided for @msgSendId.
  ///
  /// In zh, this message translates to:
  /// **'发送 ID'**
  String get msgSendId;

  /// No description provided for @msgOtherSsid.
  ///
  /// In zh, this message translates to:
  /// **'该消息由其他 SSID 接收，可以选用 {to} 或本机 ID 发送。'**
  String msgOtherSsid(String to);

  /// No description provided for @beaconIncludeLoad.
  ///
  /// In zh, this message translates to:
  /// **'电脑 CPU 与内存占用'**
  String get beaconIncludeLoad;

  /// No description provided for @myOtherSsidLabel.
  ///
  /// In zh, this message translates to:
  /// **'我的其他 SSID'**
  String get myOtherSsidLabel;

  /// No description provided for @ssidCmdActivate.
  ///
  /// In zh, this message translates to:
  /// **'激活'**
  String get ssidCmdActivate;

  /// No description provided for @ssidCmdBeacon.
  ///
  /// In zh, this message translates to:
  /// **'发信标'**
  String get ssidCmdBeacon;

  /// No description provided for @ssidCmdStop.
  ///
  /// In zh, this message translates to:
  /// **'停止上报'**
  String get ssidCmdStop;

  /// No description provided for @ssidCmdSent.
  ///
  /// In zh, this message translates to:
  /// **'已发给 {call}：{cmd}'**
  String ssidCmdSent(String call, String cmd);

  /// No description provided for @ssidCmdNoLink.
  ///
  /// In zh, this message translates to:
  /// **'链路没连上，指令发不出去'**
  String get ssidCmdNoLink;

  /// No description provided for @msgRecvTitle.
  ///
  /// In zh, this message translates to:
  /// **'消息接收'**
  String get msgRecvTitle;

  /// No description provided for @msgRecvSsid.
  ///
  /// In zh, this message translates to:
  /// **'其他 SSID 的消息也收'**
  String get msgRecvSsid;

  /// No description provided for @subsRoleTitle.
  ///
  /// In zh, this message translates to:
  /// **'看它做什么'**
  String get subsRoleTitle;

  /// No description provided for @subsRoleSource.
  ///
  /// In zh, this message translates to:
  /// **'自己发出的'**
  String get subsRoleSource;

  /// No description provided for @subsRolePath.
  ///
  /// In zh, this message translates to:
  /// **'经它中继的'**
  String get subsRolePath;

  /// No description provided for @subsPacketTitle.
  ///
  /// In zh, this message translates to:
  /// **'报文'**
  String get subsPacketTitle;

  /// No description provided for @subsPacketAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get subsPacketAll;

  /// No description provided for @subsPacketBeacon.
  ///
  /// In zh, this message translates to:
  /// **'信标'**
  String get subsPacketBeacon;

  /// No description provided for @subsPacketMessage.
  ///
  /// In zh, this message translates to:
  /// **'消息'**
  String get subsPacketMessage;

  /// No description provided for @subsHitSource.
  ///
  /// In zh, this message translates to:
  /// **'发出'**
  String get subsHitSource;

  /// No description provided for @subsHitPath.
  ///
  /// In zh, this message translates to:
  /// **'中继'**
  String get subsHitPath;

  /// No description provided for @myOtherSsidNone.
  ///
  /// In zh, this message translates to:
  /// **'还没收到同一呼号的其他 SSID'**
  String get myOtherSsidNone;

  /// No description provided for @subsEdit.
  ///
  /// In zh, this message translates to:
  /// **'修改订阅'**
  String get subsEdit;

  /// No description provided for @subsNotify.
  ///
  /// In zh, this message translates to:
  /// **'系统通知'**
  String get subsNotify;

  /// No description provided for @subsNotifyTitle.
  ///
  /// In zh, this message translates to:
  /// **'订阅命中 · {value}'**
  String subsNotifyTitle(String value);

  /// No description provided for @subsNotifyMore.
  ///
  /// In zh, this message translates to:
  /// **'另有 {n} 条'**
  String subsNotifyMore(String n);

  /// No description provided for @coordFormat.
  ///
  /// In zh, this message translates to:
  /// **'经纬度格式'**
  String get coordFormat;

  /// No description provided for @coordFormatDec.
  ///
  /// In zh, this message translates to:
  /// **'十进制度'**
  String get coordFormatDec;

  /// No description provided for @coordFormatDm.
  ///
  /// In zh, this message translates to:
  /// **'度分'**
  String get coordFormatDm;

  /// No description provided for @coordFormatDms.
  ///
  /// In zh, this message translates to:
  /// **'度分秒'**
  String get coordFormatDms;

  /// No description provided for @mapCenterCoord.
  ///
  /// In zh, this message translates to:
  /// **'中心经纬度'**
  String get mapCenterCoord;

  /// No description provided for @oobeServerSkip.
  ///
  /// In zh, this message translates to:
  /// **'跳过，稍后在设置里填'**
  String get oobeServerSkip;

  /// No description provided for @advChannels.
  ///
  /// In zh, this message translates to:
  /// **'高级连接通道设置'**
  String get advChannels;

  /// No description provided for @codeContributionEncoding.
  ///
  /// In zh, this message translates to:
  /// **'中文编码兼容'**
  String get codeContributionEncoding;

  /// No description provided for @oobeFeatureTitle.
  ///
  /// In zh, this message translates to:
  /// **'要哪些功能'**
  String get oobeFeatureTitle;

  /// No description provided for @oobeFeatureDesc.
  ///
  /// In zh, this message translates to:
  /// **'关掉的模块不会出现在设置里。以后想改，设置 → 功能。'**
  String get oobeFeatureDesc;

  /// No description provided for @historyOverlay.
  ///
  /// In zh, this message translates to:
  /// **'历史叠层'**
  String get historyOverlay;

  /// No description provided for @historyOverlayShare.
  ///
  /// In zh, this message translates to:
  /// **'分享图片'**
  String get historyOverlayShare;

  /// No description provided for @historyOverlayExport.
  ///
  /// In zh, this message translates to:
  /// **'导出图片'**
  String get historyOverlayExport;

  /// No description provided for @historyOverlayExportFailed.
  ///
  /// In zh, this message translates to:
  /// **'导出图片失败'**
  String get historyOverlayExportFailed;

  /// No description provided for @historyOverlayEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有可叠加的轨迹。'**
  String get historyOverlayEmpty;

  /// No description provided for @historyOverlayAll.
  ///
  /// In zh, this message translates to:
  /// **'全部显示'**
  String get historyOverlayAll;

  /// No description provided for @historyOverlaySummary.
  ///
  /// In zh, this message translates to:
  /// **'{days}/{total} 天 · {km}'**
  String historyOverlaySummary(String days, String total, String km);

  /// No description provided for @powerSave.
  ///
  /// In zh, this message translates to:
  /// **'省电模式'**
  String get powerSave;

  /// No description provided for @powerSaveTip.
  ///
  /// In zh, this message translates to:
  /// **'GPS 每 30 秒取一次位置，地图上的台站动画停下。'**
  String get powerSaveTip;

  /// No description provided for @lowBatteryWarn.
  ///
  /// In zh, this message translates to:
  /// **'电量只剩 {level}%，开省电模式？'**
  String lowBatteryWarn(String level);

  /// No description provided for @syncTitle.
  ///
  /// In zh, this message translates to:
  /// **'云同步'**
  String get syncTitle;

  /// No description provided for @syncLead.
  ///
  /// In zh, this message translates to:
  /// **'消息与历史轨迹存到服务器上，换设备再拉回来。'**
  String get syncLead;

  /// No description provided for @syncAccount.
  ///
  /// In zh, this message translates to:
  /// **'账号'**
  String get syncAccount;

  /// No description provided for @syncPassword.
  ///
  /// In zh, this message translates to:
  /// **'口令'**
  String get syncPassword;

  /// No description provided for @syncLogin.
  ///
  /// In zh, this message translates to:
  /// **'登录'**
  String get syncLogin;

  /// No description provided for @syncLogout.
  ///
  /// In zh, this message translates to:
  /// **'退出登录'**
  String get syncLogout;

  /// No description provided for @syncLoggedIn.
  ///
  /// In zh, this message translates to:
  /// **'已登录 {call}'**
  String syncLoggedIn(String call);

  /// No description provided for @syncNeedLogin.
  ///
  /// In zh, this message translates to:
  /// **'先登录'**
  String get syncNeedLogin;

  /// No description provided for @syncMode.
  ///
  /// In zh, this message translates to:
  /// **'同步方式'**
  String get syncMode;

  /// No description provided for @syncModeOff.
  ///
  /// In zh, this message translates to:
  /// **'关闭'**
  String get syncModeOff;

  /// No description provided for @syncModeManual.
  ///
  /// In zh, this message translates to:
  /// **'手动'**
  String get syncModeManual;

  /// No description provided for @syncModeAuto.
  ///
  /// In zh, this message translates to:
  /// **'自动'**
  String get syncModeAuto;

  /// No description provided for @syncModeAutoHint.
  ///
  /// In zh, this message translates to:
  /// **'自动那档启动时拉一次，之后按上面的间隔跑。'**
  String get syncModeAutoHint;

  /// No description provided for @syncMessages.
  ///
  /// In zh, this message translates to:
  /// **'消息'**
  String get syncMessages;

  /// No description provided for @syncTracks.
  ///
  /// In zh, this message translates to:
  /// **'历史轨迹'**
  String get syncTracks;

  /// No description provided for @syncNow.
  ///
  /// In zh, this message translates to:
  /// **'立即同步'**
  String get syncNow;

  /// No description provided for @syncRunDone.
  ///
  /// In zh, this message translates to:
  /// **'同步完成'**
  String get syncRunDone;

  /// No description provided for @syncClear.
  ///
  /// In zh, this message translates to:
  /// **'清空云端数据'**
  String get syncClear;

  /// No description provided for @syncClearHint.
  ///
  /// In zh, this message translates to:
  /// **'服务器上这个呼号的消息、轨迹与备份全部删掉，本机不动。'**
  String get syncClearHint;

  /// No description provided for @syncClearAsk.
  ///
  /// In zh, this message translates to:
  /// **'确认清空云端数据？'**
  String get syncClearAsk;

  /// No description provided for @syncClearDone.
  ///
  /// In zh, this message translates to:
  /// **'云端数据已清空'**
  String get syncClearDone;

  /// No description provided for @syncPlainHint.
  ///
  /// In zh, this message translates to:
  /// **'连接是明文 HTTP，口令与内容不加密。'**
  String get syncPlainHint;

  /// No description provided for @syncLastAt.
  ///
  /// In zh, this message translates to:
  /// **'上次同步'**
  String get syncLastAt;

  /// No description provided for @syncNever.
  ///
  /// In zh, this message translates to:
  /// **'还没同步过'**
  String get syncNever;

  /// No description provided for @syncFailed.
  ///
  /// In zh, this message translates to:
  /// **'同步失败'**
  String get syncFailed;

  /// No description provided for @syncTrackSummary.
  ///
  /// In zh, this message translates to:
  /// **'{days} 天 · {points} 个点'**
  String syncTrackSummary(String days, String points);

  /// No description provided for @syncMsgSummary.
  ///
  /// In zh, this message translates to:
  /// **'{n} 条'**
  String syncMsgSummary(String n);

  /// No description provided for @syncBackupElsewhere.
  ///
  /// In zh, this message translates to:
  /// **'云端备份在「备份与恢复」页里上传与取回。'**
  String get syncBackupElsewhere;

  /// No description provided for @syncNoWeb.
  ///
  /// In zh, this message translates to:
  /// **'网页版不能用'**
  String get syncNoWeb;

  /// No description provided for @syncBusy.
  ///
  /// In zh, this message translates to:
  /// **'正在同步'**
  String get syncBusy;

  /// No description provided for @backupCloud.
  ///
  /// In zh, this message translates to:
  /// **'云端备份'**
  String get backupCloud;

  /// No description provided for @backupCloudUpload.
  ///
  /// In zh, this message translates to:
  /// **'存到云端'**
  String get backupCloudUpload;

  /// No description provided for @backupCloudRestore.
  ///
  /// In zh, this message translates to:
  /// **'从云端取回'**
  String get backupCloudRestore;

  /// No description provided for @backupCloudHint.
  ///
  /// In zh, this message translates to:
  /// **'云端备份不带历史轨迹，轨迹在「云同步」里单独存。'**
  String get backupCloudHint;

  /// No description provided for @backupCloudDone.
  ///
  /// In zh, this message translates to:
  /// **'已存到云端'**
  String get backupCloudDone;

  /// No description provided for @backupCloudEmpty.
  ///
  /// In zh, this message translates to:
  /// **'云端还没有备份'**
  String get backupCloudEmpty;

  /// No description provided for @backupCloudFailed.
  ///
  /// In zh, this message translates to:
  /// **'云端操作失败'**
  String get backupCloudFailed;

  /// No description provided for @syncServer.
  ///
  /// In zh, this message translates to:
  /// **'服务器'**
  String get syncServer;

  /// No description provided for @syncServerNow.
  ///
  /// In zh, this message translates to:
  /// **'当前地址'**
  String get syncServerNow;

  /// No description provided for @syncServerHint.
  ///
  /// In zh, this message translates to:
  /// **'换地址要重新登录，旧地址上的数据不搬。'**
  String get syncServerHint;

  /// No description provided for @syncCloudData.
  ///
  /// In zh, this message translates to:
  /// **'云端数据'**
  String get syncCloudData;

  /// No description provided for @syncAccountHint.
  ///
  /// In zh, this message translates to:
  /// **'账号就是服务器接入名单里那条，与「APRSNETCN」链路页填的是同一个。'**
  String get syncAccountHint;

  /// No description provided for @syncContent.
  ///
  /// In zh, this message translates to:
  /// **'同步内容'**
  String get syncContent;

  /// No description provided for @syncContentHint.
  ///
  /// In zh, this message translates to:
  /// **'两个都关掉就只登录，不传也不收。'**
  String get syncContentHint;

  /// No description provided for @syncAutoEvery.
  ///
  /// In zh, this message translates to:
  /// **'自动同步间隔'**
  String get syncAutoEvery;

  /// No description provided for @syncEveryMin.
  ///
  /// In zh, this message translates to:
  /// **'{n} 分钟'**
  String syncEveryMin(String n);

  /// No description provided for @syncDevicesTitle.
  ///
  /// In zh, this message translates to:
  /// **'登录的设备'**
  String get syncDevicesTitle;

  /// No description provided for @syncDeviceThis.
  ///
  /// In zh, this message translates to:
  /// **'本机'**
  String get syncDeviceThis;

  /// No description provided for @syncDeviceRemove.
  ///
  /// In zh, this message translates to:
  /// **'移除'**
  String get syncDeviceRemove;

  /// No description provided for @syncDeviceRemoved.
  ///
  /// In zh, this message translates to:
  /// **'这台设备已移除，它下次同步要重新登录。'**
  String get syncDeviceRemoved;

  /// No description provided for @syncBackups.
  ///
  /// In zh, this message translates to:
  /// **'云端备份'**
  String get syncBackups;

  /// No description provided for @syncBackupsCount.
  ///
  /// In zh, this message translates to:
  /// **'共 {n} 份'**
  String syncBackupsCount(String n);

  /// No description provided for @syncDeviceHint.
  ///
  /// In zh, this message translates to:
  /// **'列表里是登录过这台服务器的设备。移除一台，它下次同步要重新登录。'**
  String get syncDeviceHint;

  /// No description provided for @syncNoServer.
  ///
  /// In zh, this message translates to:
  /// **'先在上面填 APRSNETCN 服务器地址。'**
  String get syncNoServer;

  /// No description provided for @acnHttpPort.
  ///
  /// In zh, this message translates to:
  /// **'HTTP 端口'**
  String get acnHttpPort;

  /// No description provided for @updatePkgWelcomeTitle.
  ///
  /// In zh, this message translates to:
  /// **'欢迎更新到 {v}'**
  String updatePkgWelcomeTitle(String v);

  /// No description provided for @updatePkgWelcomeBody.
  ///
  /// In zh, this message translates to:
  /// **'新版本已经装好了。这次下载的安装包还在「下载」文件夹里，留着可以装到别的设备，删掉能腾出空间。'**
  String get updatePkgWelcomeBody;

  /// No description provided for @updatePkgInDownloads.
  ///
  /// In zh, this message translates to:
  /// **'在「下载」文件夹'**
  String get updatePkgInDownloads;

  /// No description provided for @updatePkgRemember.
  ///
  /// In zh, this message translates to:
  /// **'以后也这样处理，不再询问'**
  String get updatePkgRemember;

  /// No description provided for @updatePkgDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除安装包'**
  String get updatePkgDelete;

  /// No description provided for @updatePkgKeep.
  ///
  /// In zh, this message translates to:
  /// **'保留安装包'**
  String get updatePkgKeep;

  /// No description provided for @updatePkgKept.
  ///
  /// In zh, this message translates to:
  /// **'安装包留在「下载」文件夹'**
  String get updatePkgKept;

  /// No description provided for @updatePkgSigOk.
  ///
  /// In zh, this message translates to:
  /// **'签名已校验'**
  String get updatePkgSigOk;

  /// No description provided for @updatePkgSigBad.
  ///
  /// In zh, this message translates to:
  /// **'安装包签名与本机不一致，已经删掉。请从官方渠道重新下载。'**
  String get updatePkgSigBad;

  /// No description provided for @updatePkgSigUnknown.
  ///
  /// In zh, this message translates to:
  /// **'读不出安装包的签名，已经删掉。请重新下载。'**
  String get updatePkgSigUnknown;

  /// No description provided for @updatePkgNoFile.
  ///
  /// In zh, this message translates to:
  /// **'「下载」里找不到这个安装包，请重新下载。'**
  String get updatePkgNoFile;

  /// No description provided for @updatePkgAction.
  ///
  /// In zh, this message translates to:
  /// **'安装包处理'**
  String get updatePkgAction;

  /// No description provided for @updatePkgAfterUpdate.
  ///
  /// In zh, this message translates to:
  /// **'装上新版后'**
  String get updatePkgAfterUpdate;

  /// No description provided for @updatePkgActionAsk.
  ///
  /// In zh, this message translates to:
  /// **'每次询问'**
  String get updatePkgActionAsk;

  /// No description provided for @updatePkgActionDelete.
  ///
  /// In zh, this message translates to:
  /// **'自动删除'**
  String get updatePkgActionDelete;

  /// No description provided for @updatePkgActionKeep.
  ///
  /// In zh, this message translates to:
  /// **'一直保留'**
  String get updatePkgActionKeep;

  /// No description provided for @updatePkgSigChecking.
  ///
  /// In zh, this message translates to:
  /// **'正在校验签名'**
  String get updatePkgSigChecking;

  /// No description provided for @updatePkgSigMismatch.
  ///
  /// In zh, this message translates to:
  /// **'签名与本机不一致'**
  String get updatePkgSigMismatch;

  /// No description provided for @updateSigMismatchTitle.
  ///
  /// In zh, this message translates to:
  /// **'签名不一致，不能直接覆盖安装'**
  String get updateSigMismatchTitle;

  /// No description provided for @updateSigMismatchHelp.
  ///
  /// In zh, this message translates to:
  /// **'安装包与手机上 APRSlocus 的签名不同，系统会拒绝安装。2.2.0 起换过签名：旧版本请先在「备份」导出数据，卸载旧版后再装新包。'**
  String get updateSigMismatchHelp;

  /// No description provided for @updateSigGoBackup.
  ///
  /// In zh, this message translates to:
  /// **'先去备份'**
  String get updateSigGoBackup;

  /// No description provided for @updatePkgSigUnchecked.
  ///
  /// In zh, this message translates to:
  /// **'读不出签名'**
  String get updatePkgSigUnchecked;

  /// No description provided for @connectingChannel.
  ///
  /// In zh, this message translates to:
  /// **'正在连 {name}'**
  String connectingChannel(String name);

  /// No description provided for @updatePkgWhatsNew.
  ///
  /// In zh, this message translates to:
  /// **'这一版改了什么'**
  String get updatePkgWhatsNew;

  /// No description provided for @updatePkgWelcomeHello.
  ///
  /// In zh, this message translates to:
  /// **'新版本已经装好了。'**
  String get updatePkgWelcomeHello;

  /// No description provided for @updatePkgDeleteTitle.
  ///
  /// In zh, this message translates to:
  /// **'安装包还要不要留'**
  String get updatePkgDeleteTitle;

  /// No description provided for @powerSaveOn.
  ///
  /// In zh, this message translates to:
  /// **'省电模式已开启'**
  String get powerSaveOn;

  /// No description provided for @powerSaveTurnOff.
  ///
  /// In zh, this message translates to:
  /// **'关掉省电模式'**
  String get powerSaveTurnOff;

  /// No description provided for @powerSaveNotice.
  ///
  /// In zh, this message translates to:
  /// **'在界面上提示'**
  String get powerSaveNotice;

  /// No description provided for @msgResend.
  ///
  /// In zh, this message translates to:
  /// **'消息重发'**
  String get msgResend;

  /// No description provided for @msgResendTip.
  ///
  /// In zh, this message translates to:
  /// **'对方没回执时按下面的间隔重发。'**
  String get msgResendTip;

  /// No description provided for @msgResendGap.
  ///
  /// In zh, this message translates to:
  /// **'重发间隔'**
  String get msgResendGap;

  /// No description provided for @msgResendTimes.
  ///
  /// In zh, this message translates to:
  /// **'重发次数'**
  String get msgResendTimes;

  /// No description provided for @msgResendSeconds.
  ///
  /// In zh, this message translates to:
  /// **'每 {n} 秒'**
  String msgResendSeconds(String n);

  /// No description provided for @msgResendCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 次'**
  String msgResendCount(String n);

  /// No description provided for @msgResendPlan.
  ///
  /// In zh, this message translates to:
  /// **'每 {gap} 秒重发 · 最多 {max} 次'**
  String msgResendPlan(String gap, String max);

  /// No description provided for @msgResendWaiting.
  ///
  /// In zh, this message translates to:
  /// **'{s} 秒后重发 · 已重发 {done}/{max} 次'**
  String msgResendWaiting(String s, String done, String max);

  /// No description provided for @msgResendFailed.
  ///
  /// In zh, this message translates to:
  /// **'已重发 {max} 次，未收到回执'**
  String msgResendFailed(String max);

  /// No description provided for @msgResendOk.
  ///
  /// In zh, this message translates to:
  /// **'重发 {times} 次后收到回执'**
  String msgResendOk(String times);

  /// No description provided for @lowBatteryAsk.
  ///
  /// In zh, this message translates to:
  /// **'电量低时提示开启'**
  String get lowBatteryAsk;

  /// No description provided for @msgResendTapRetry.
  ///
  /// In zh, this message translates to:
  /// **'点一下再发'**
  String get msgResendTapRetry;

  /// No description provided for @msgResendNoLink.
  ///
  /// In zh, this message translates to:
  /// **'现在没有可用的链路，发不出去。'**
  String get msgResendNoLink;

  /// No description provided for @msgResendStopped.
  ///
  /// In zh, this message translates to:
  /// **'已取消重发'**
  String get msgResendStopped;

  /// No description provided for @rigLinkTitle.
  ///
  /// In zh, this message translates to:
  /// **'Hamlib（电脑专用）'**
  String get rigLinkTitle;

  /// No description provided for @rigLinkLead.
  ///
  /// In zh, this message translates to:
  /// **'通过 rigctld 控制频率、模式与 PTT。本机 rigctld 支持 Windows / Linux / macOS；手机可连局域网里的电脑或树莓派。'**
  String get rigLinkLead;

  /// No description provided for @rigConnection.
  ///
  /// In zh, this message translates to:
  /// **'连接'**
  String get rigConnection;

  /// No description provided for @rigAddr.
  ///
  /// In zh, this message translates to:
  /// **'地址'**
  String get rigAddr;

  /// No description provided for @rigAddrHint.
  ///
  /// In zh, this message translates to:
  /// **'跑 rigctld 的那台机器'**
  String get rigAddrHint;

  /// No description provided for @rigStatus.
  ///
  /// In zh, this message translates to:
  /// **'状态'**
  String get rigStatus;

  /// No description provided for @rigFreqMhz.
  ///
  /// In zh, this message translates to:
  /// **'频率 (MHz)'**
  String get rigFreqMhz;

  /// No description provided for @rigMode.
  ///
  /// In zh, this message translates to:
  /// **'模式'**
  String get rigMode;

  /// No description provided for @rigControl.
  ///
  /// In zh, this message translates to:
  /// **'控制'**
  String get rigControl;

  /// No description provided for @rigApply.
  ///
  /// In zh, this message translates to:
  /// **'设置到电台'**
  String get rigApply;

  /// No description provided for @rigPttTest.
  ///
  /// In zh, this message translates to:
  /// **'发射 3 秒'**
  String get rigPttTest;

  /// No description provided for @rigConnectNow.
  ///
  /// In zh, this message translates to:
  /// **'连接'**
  String get rigConnectNow;

  /// No description provided for @rigTxLink.
  ///
  /// In zh, this message translates to:
  /// **'发报'**
  String get rigTxLink;

  /// No description provided for @rigKeyTxTitle.
  ///
  /// In zh, this message translates to:
  /// **'发报时按下 PTT'**
  String get rigKeyTxTitle;

  /// No description provided for @rigTxMode.
  ///
  /// In zh, this message translates to:
  /// **'发射模式'**
  String get rigTxMode;

  /// No description provided for @rigTxModeKeep.
  ///
  /// In zh, this message translates to:
  /// **'不改变'**
  String get rigTxModeKeep;

  /// No description provided for @rigTxFreq.
  ///
  /// In zh, this message translates to:
  /// **'发报频率'**
  String get rigTxFreq;

  /// No description provided for @rigDaemonCard.
  ///
  /// In zh, this message translates to:
  /// **'本机 rigctld（电脑专用）'**
  String get rigDaemonCard;

  /// No description provided for @rigDesktopOnlyHint.
  ///
  /// In zh, this message translates to:
  /// **'手机不能跑本机 rigctld。请填同一局域网内电脑 / 树莓派的地址；高级用户可在 Termux 自跑后填 127.0.0.1。'**
  String get rigDesktopOnlyHint;

  /// No description provided for @rigDaemonSwitch.
  ///
  /// In zh, this message translates to:
  /// **'由 APRSLocus 启动'**
  String get rigDaemonSwitch;

  /// No description provided for @rigDaemonReuse.
  ///
  /// In zh, this message translates to:
  /// **'复用已运行的 rigctld'**
  String get rigDaemonReuse;

  /// No description provided for @rigDaemonReuseHint.
  ///
  /// In zh, this message translates to:
  /// **'端口上已有 rigctld 时直接连它，不再起第二个去抢同一个串口；其他程序也应连这个 TCP 端口。'**
  String get rigDaemonReuseHint;

  /// No description provided for @rigDaemonReused.
  ///
  /// In zh, this message translates to:
  /// **'运行中（复用已有）'**
  String get rigDaemonReused;

  /// No description provided for @rigDaemonEnableHint.
  ///
  /// In zh, this message translates to:
  /// **'打开后才需要型号、串口与波特率；手机/平板不可用。'**
  String get rigDaemonEnableHint;

  /// No description provided for @rigDaemonModel.
  ///
  /// In zh, this message translates to:
  /// **'型号编号'**
  String get rigDaemonModel;

  /// No description provided for @rigDaemonDevice.
  ///
  /// In zh, this message translates to:
  /// **'串口'**
  String get rigDaemonDevice;

  /// No description provided for @rigDaemonBaud.
  ///
  /// In zh, this message translates to:
  /// **'波特率'**
  String get rigDaemonBaud;

  /// No description provided for @rigDaemonPickModel.
  ///
  /// In zh, this message translates to:
  /// **'从列表选择型号'**
  String get rigDaemonPickModel;

  /// No description provided for @rigDaemonNoModels.
  ///
  /// In zh, this message translates to:
  /// **'没读到型号列表：确认本机 rigctld 可用，或直接手填编号。'**
  String get rigDaemonNoModels;

  /// No description provided for @rigScanPorts.
  ///
  /// In zh, this message translates to:
  /// **'扫描串口'**
  String get rigScanPorts;

  /// No description provided for @rigNoPorts.
  ///
  /// In zh, this message translates to:
  /// **'没找到串口，可以手动输入。'**
  String get rigNoPorts;

  /// No description provided for @rigDaemonPtt.
  ///
  /// In zh, this message translates to:
  /// **'PTT 方式'**
  String get rigDaemonPtt;

  /// No description provided for @rigAdvanced.
  ///
  /// In zh, this message translates to:
  /// **'高级设置（波特率 / PTT / 端口）'**
  String get rigAdvanced;

  /// No description provided for @rigDaemonLog.
  ///
  /// In zh, this message translates to:
  /// **'rigctld 日志'**
  String get rigDaemonLog;

  /// No description provided for @rigDaemonLogEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无输出'**
  String get rigDaemonLogEmpty;

  /// No description provided for @rigDaemonState.
  ///
  /// In zh, this message translates to:
  /// **'运行状态'**
  String get rigDaemonState;

  /// No description provided for @rigDaemonRunning.
  ///
  /// In zh, this message translates to:
  /// **'运行中'**
  String get rigDaemonRunning;

  /// No description provided for @rigDaemonStopped.
  ///
  /// In zh, this message translates to:
  /// **'未运行'**
  String get rigDaemonStopped;

  /// No description provided for @rigDaemonStarting.
  ///
  /// In zh, this message translates to:
  /// **'正在启动…'**
  String get rigDaemonStarting;

  /// No description provided for @rigDaemonExe.
  ///
  /// In zh, this message translates to:
  /// **'程序'**
  String get rigDaemonExe;

  /// No description provided for @rigDaemonRestart.
  ///
  /// In zh, this message translates to:
  /// **'重启 rigctld'**
  String get rigDaemonRestart;

  /// No description provided for @rigDaemonNoBinary.
  ///
  /// In zh, this message translates to:
  /// **'没找到 rigctld。装一份 Hamlib，或者改用上面的地址。'**
  String get rigDaemonNoBinary;

  /// No description provided for @rigDaemonNoModel.
  ///
  /// In zh, this message translates to:
  /// **'先填型号编号。'**
  String get rigDaemonNoModel;

  /// No description provided for @rigDaemonInUse.
  ///
  /// In zh, this message translates to:
  /// **'TCP 端口被占用，但连接测试失败。确认占用该端口的是 rigctld，或换一个端口。'**
  String get rigDaemonInUse;

  /// No description provided for @rigDaemonExited.
  ///
  /// In zh, this message translates to:
  /// **'rigctld 起来了又退出，型号或串口不对。'**
  String get rigDaemonExited;

  /// No description provided for @rigDaemonPortBusy.
  ///
  /// In zh, this message translates to:
  /// **'串口被其他程序占用（Windows 的 COM 口独占）。请关闭 WSJTX / flrig / HRD 等程序，或让它们连本机 rigctld。'**
  String get rigDaemonPortBusy;

  /// No description provided for @rigDaemonTimeout.
  ///
  /// In zh, this message translates to:
  /// **'rigctld 在跑，但端口一直连不上。'**
  String get rigDaemonTimeout;

  /// No description provided for @rigDaemonFailed.
  ///
  /// In zh, this message translates to:
  /// **'rigctld 起不来。'**
  String get rigDaemonFailed;

  /// No description provided for @rigDaemonUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'这个平台不能自己起 rigctld。'**
  String get rigDaemonUnsupported;

  /// No description provided for @rigDaemonPort.
  ///
  /// In zh, this message translates to:
  /// **'端口'**
  String get rigDaemonPort;

  /// No description provided for @ossHamlib.
  ///
  /// In zh, this message translates to:
  /// **'Hamlib · 电台控制'**
  String get ossHamlib;

  /// No description provided for @ossAllLicenses.
  ///
  /// In zh, this message translates to:
  /// **'开源组件与许可'**
  String get ossAllLicenses;

  /// No description provided for @ossView.
  ///
  /// In zh, this message translates to:
  /// **'查看'**
  String get ossView;

  /// No description provided for @ossBundledNote.
  ///
  /// In zh, this message translates to:
  /// **'Windows 安装包内附 Hamlib 的 rigctld，按 GPL-2.0-or-later 分发。'**
  String get ossBundledNote;

  /// No description provided for @onAirTitle.
  ///
  /// In zh, this message translates to:
  /// **'On-Air Friends'**
  String get onAirTitle;

  /// No description provided for @onAirOff.
  ///
  /// In zh, this message translates to:
  /// **'未开启'**
  String get onAirOff;

  /// No description provided for @onAirNoFreq.
  ///
  /// In zh, this message translates to:
  /// **'未设置频率'**
  String get onAirNoFreq;

  /// No description provided for @onAirNeedServer.
  ///
  /// In zh, this message translates to:
  /// **'需连接 APRS 服务器'**
  String get onAirNeedServer;

  /// No description provided for @onAirFriendCount.
  ///
  /// In zh, this message translates to:
  /// **'{n} 个友台'**
  String onAirFriendCount(String n);

  /// No description provided for @onAirLead.
  ///
  /// In zh, this message translates to:
  /// **'守听频率写进信标备注，开着 On-Air Friends 的人就能看到。'**
  String get onAirLead;

  /// No description provided for @onAirEnable.
  ///
  /// In zh, this message translates to:
  /// **'开启 On-Air Friends'**
  String get onAirEnable;

  /// No description provided for @onAirFreq.
  ///
  /// In zh, this message translates to:
  /// **'守听频率'**
  String get onAirFreq;

  /// No description provided for @onAirMode.
  ///
  /// In zh, this message translates to:
  /// **'模式'**
  String get onAirMode;

  /// No description provided for @onAirExtra.
  ///
  /// In zh, this message translates to:
  /// **'附加参数'**
  String get onAirExtra;

  /// No description provided for @onAirExtraHint.
  ///
  /// In zh, this message translates to:
  /// **'天线、功率，可以留空'**
  String get onAirExtraHint;

  /// No description provided for @onAirLegacyCompat.
  ///
  /// In zh, this message translates to:
  /// **'兼容旧版备注'**
  String get onAirLegacyCompat;

  /// No description provided for @onAirLegacyCompatHint.
  ///
  /// In zh, this message translates to:
  /// **'同时写旧版 OAF: 段，方便 2.1.5 及更早的客户端读取；备注会变长。'**
  String get onAirLegacyCompatHint;

  /// No description provided for @onAirSave.
  ///
  /// In zh, this message translates to:
  /// **'保存'**
  String get onAirSave;

  /// No description provided for @onAirSaved.
  ///
  /// In zh, this message translates to:
  /// **'已保存'**
  String get onAirSaved;

  /// No description provided for @onAirFreqBad.
  ///
  /// In zh, this message translates to:
  /// **'频率填 145.500 这样'**
  String get onAirFreqBad;

  /// No description provided for @onAirFriends.
  ///
  /// In zh, this message translates to:
  /// **'在线友台'**
  String get onAirFriends;

  /// No description provided for @onAirEmpty.
  ///
  /// In zh, this message translates to:
  /// **'30 分钟内没有收到开着的友台。'**
  String get onAirEmpty;

  /// No description provided for @onAirFilterFreq.
  ///
  /// In zh, this message translates to:
  /// **'按频率筛选'**
  String get onAirFilterFreq;

  /// No description provided for @onAirFilterAll.
  ///
  /// In zh, this message translates to:
  /// **'全部'**
  String get onAirFilterAll;

  /// No description provided for @onAirQso.
  ///
  /// In zh, this message translates to:
  /// **'约通联'**
  String get onAirQso;

  /// No description provided for @onAirQsoHint.
  ///
  /// In zh, this message translates to:
  /// **'写一句约通联的话'**
  String get onAirQsoHint;

  /// No description provided for @onAirQsoSend.
  ///
  /// In zh, this message translates to:
  /// **'发送'**
  String get onAirQsoSend;

  /// No description provided for @onAirQsoSent.
  ///
  /// In zh, this message translates to:
  /// **'已发送'**
  String get onAirQsoSent;

  /// No description provided for @onAirQsoNoLink.
  ///
  /// In zh, this message translates to:
  /// **'消息链路没连上，先在「服务器」里连一条。'**
  String get onAirQsoNoLink;

  /// No description provided for @onAirTtlNote.
  ///
  /// In zh, this message translates to:
  /// **'30 分钟内还在信标里才算在线。'**
  String get onAirTtlNote;

  /// No description provided for @satQso.
  ///
  /// In zh, this message translates to:
  /// **'卫星 QSO'**
  String get satQso;

  /// No description provided for @satLead.
  ///
  /// In zh, this message translates to:
  /// **'同步星历后选一颗星，下一次过境会跟着信标发出去。'**
  String get satLead;

  /// No description provided for @satSync.
  ///
  /// In zh, this message translates to:
  /// **'同步星历'**
  String get satSync;

  /// No description provided for @satSyncOk.
  ///
  /// In zh, this message translates to:
  /// **'星历已更新'**
  String get satSyncOk;

  /// No description provided for @satSyncFail.
  ///
  /// In zh, this message translates to:
  /// **'星历没取到，稍后再试'**
  String get satSyncFail;

  /// No description provided for @satSatellite.
  ///
  /// In zh, this message translates to:
  /// **'卫星'**
  String get satSatellite;

  /// No description provided for @satNextPass.
  ///
  /// In zh, this message translates to:
  /// **'下次过境'**
  String get satNextPass;

  /// No description provided for @satPass.
  ///
  /// In zh, this message translates to:
  /// **'{pass} · 最高 {el}°'**
  String satPass(String pass, String el);

  /// No description provided for @satNoPass.
  ///
  /// In zh, this message translates to:
  /// **'24 小时内没有过境'**
  String get satNoPass;

  /// No description provided for @satNeedSync.
  ///
  /// In zh, this message translates to:
  /// **'先同步星历'**
  String get satNeedSync;

  /// No description provided for @satEstimate.
  ///
  /// In zh, this message translates to:
  /// **'过境时间按星历估算，实际可能差几分钟。'**
  String get satEstimate;

  /// No description provided for @satFriend.
  ///
  /// In zh, this message translates to:
  /// **'{name} {pass}'**
  String satFriend(String name, String pass);

  /// No description provided for @onAirSameFreq.
  ///
  /// In zh, this message translates to:
  /// **'{n} 人同频'**
  String onAirSameFreq(String n);

  /// No description provided for @mapOnlyOnAir.
  ///
  /// In zh, this message translates to:
  /// **'只看 On-Air 友台'**
  String get mapOnlyOnAir;

  /// No description provided for @satAddTle.
  ///
  /// In zh, this message translates to:
  /// **'添加卫星'**
  String get satAddTle;

  /// No description provided for @satTlePaste.
  ///
  /// In zh, this message translates to:
  /// **'粘贴三行：名称、两行数据'**
  String get satTlePaste;

  /// No description provided for @satTleBad.
  ///
  /// In zh, this message translates to:
  /// **'TLE 格式不对'**
  String get satTleBad;

  /// No description provided for @satDelete.
  ///
  /// In zh, this message translates to:
  /// **'删除'**
  String get satDelete;

  /// No description provided for @satCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get satCustom;

  /// No description provided for @featureModeTitle.
  ///
  /// In zh, this message translates to:
  /// **'模式与功能'**
  String get featureModeTitle;

  /// No description provided for @featureModeDesc.
  ///
  /// In zh, this message translates to:
  /// **'标准、轻便、精简、APRS 卫星模式与模块开关'**
  String get featureModeDesc;

  /// No description provided for @featureModes.
  ///
  /// In zh, this message translates to:
  /// **'模式'**
  String get featureModes;

  /// No description provided for @satMode.
  ///
  /// In zh, this message translates to:
  /// **'APRS 卫星模式'**
  String get satMode;

  /// No description provided for @satModeDesc.
  ///
  /// In zh, this message translates to:
  /// **'过境、多普勒与卫星频率；射频路径改用卫星路径（默认 ARISS）。'**
  String get satModeDesc;

  /// No description provided for @satModeOpen.
  ///
  /// In zh, this message translates to:
  /// **'打开卫星面板'**
  String get satModeOpen;

  /// No description provided for @satElevation.
  ///
  /// In zh, this message translates to:
  /// **'仰角'**
  String get satElevation;

  /// No description provided for @satRange.
  ///
  /// In zh, this message translates to:
  /// **'距离'**
  String get satRange;

  /// No description provided for @satRangeRate.
  ///
  /// In zh, this message translates to:
  /// **'距离变化率'**
  String get satRangeRate;

  /// No description provided for @satUplink.
  ///
  /// In zh, this message translates to:
  /// **'上行频率'**
  String get satUplink;

  /// No description provided for @satDownlink.
  ///
  /// In zh, this message translates to:
  /// **'下行频率'**
  String get satDownlink;

  /// No description provided for @satDoppler.
  ///
  /// In zh, this message translates to:
  /// **'多普勒修正'**
  String get satDoppler;

  /// No description provided for @satPath.
  ///
  /// In zh, this message translates to:
  /// **'卫星路径'**
  String get satPath;

  /// No description provided for @satPathHint.
  ///
  /// In zh, this message translates to:
  /// **'卫星模式下，TNC / 音频的射频路径改用此值（ISS APRS 用 ARISS）。'**
  String get satPathHint;

  /// No description provided for @satCopyDown.
  ///
  /// In zh, this message translates to:
  /// **'复制下行频率'**
  String get satCopyDown;

  /// No description provided for @satUseAsOnAir.
  ///
  /// In zh, this message translates to:
  /// **'设为我的守听频率'**
  String get satUseAsOnAir;

  /// No description provided for @satAos.
  ///
  /// In zh, this message translates to:
  /// **'升起'**
  String get satAos;

  /// No description provided for @satLos.
  ///
  /// In zh, this message translates to:
  /// **'落下'**
  String get satLos;

  /// No description provided for @satNoPosition.
  ///
  /// In zh, this message translates to:
  /// **'先等定位，才能算仰角/方位。'**
  String get satNoPosition;

  /// No description provided for @satDopplerHint.
  ///
  /// In zh, this message translates to:
  /// **'上行按到达卫星时落在标称频率补偿；下行按实际接收频率补偿。'**
  String get satDopplerHint;

  /// No description provided for @satCopied.
  ///
  /// In zh, this message translates to:
  /// **'已复制'**
  String get satCopied;

  /// No description provided for @satPoint.
  ///
  /// In zh, this message translates to:
  /// **'指向卫星'**
  String get satPoint;

  /// No description provided for @satPointHint.
  ///
  /// In zh, this message translates to:
  /// **'按箭头转动手机；仰角是手机要抬起的高度。'**
  String get satPointHint;

  /// No description provided for @satPointNoCompass.
  ///
  /// In zh, this message translates to:
  /// **'本机没有指南针，无法显示相对方向。'**
  String get satPointNoCompass;

  /// No description provided for @satPointBelow.
  ///
  /// In zh, this message translates to:
  /// **'卫星在地平线下，等下一次过境。'**
  String get satPointBelow;

  /// No description provided for @satPointTurnRight.
  ///
  /// In zh, this message translates to:
  /// **'向右转'**
  String get satPointTurnRight;

  /// No description provided for @satPointTurnLeft.
  ///
  /// In zh, this message translates to:
  /// **'向左转'**
  String get satPointTurnLeft;

  /// No description provided for @satPointAligned.
  ///
  /// In zh, this message translates to:
  /// **'方向已对准'**
  String get satPointAligned;

  /// No description provided for @satPointElev.
  ///
  /// In zh, this message translates to:
  /// **'抬头'**
  String get satPointElev;

  /// No description provided for @satPointTarget.
  ///
  /// In zh, this message translates to:
  /// **'目标方位'**
  String get satPointTarget;

  /// No description provided for @satMini.
  ///
  /// In zh, this message translates to:
  /// **'小窗'**
  String get satMini;

  /// No description provided for @satMiniOn.
  ///
  /// In zh, this message translates to:
  /// **'小窗已开启：切到其他应用也能一键发信标'**
  String get satMiniOn;

  /// No description provided for @satMiniOff.
  ///
  /// In zh, this message translates to:
  /// **'小窗已关闭'**
  String get satMiniOff;

  /// No description provided for @satMiniPermission.
  ///
  /// In zh, this message translates to:
  /// **'开启小窗需要「显示在其他应用上层」权限'**
  String get satMiniPermission;

  /// No description provided for @satMiniUnsupported.
  ///
  /// In zh, this message translates to:
  /// **'小窗仅支持 Android'**
  String get satMiniUnsupported;

  /// No description provided for @satMiniTip.
  ///
  /// In zh, this message translates to:
  /// **'开启后小窗浮在其他应用上，显示过境倒计时、方位/仰角和多普勒频率，并可直接发信标。'**
  String get satMiniTip;

  /// No description provided for @satSent.
  ///
  /// In zh, this message translates to:
  /// **'已发送'**
  String get satSent;

  /// No description provided for @satCatalog.
  ///
  /// In zh, this message translates to:
  /// **'卫星目录'**
  String get satCatalog;

  /// No description provided for @satPasses.
  ///
  /// In zh, this message translates to:
  /// **'过境列表'**
  String get satPasses;

  /// No description provided for @satFavorites.
  ///
  /// In zh, this message translates to:
  /// **'收藏'**
  String get satFavorites;

  /// No description provided for @satFavHint.
  ///
  /// In zh, this message translates to:
  /// **'过境列表只扫描收藏的卫星；点 ☆ 收藏，列表会跟着变。'**
  String get satFavHint;

  /// No description provided for @satNoFavorites.
  ///
  /// In zh, this message translates to:
  /// **'还没有收藏卫星：先收藏几颗，过境列表才有内容。'**
  String get satNoFavorites;

  /// No description provided for @satFavAprs.
  ///
  /// In zh, this message translates to:
  /// **'收藏 APRS 卫星'**
  String get satFavAprs;

  /// No description provided for @sat24h.
  ///
  /// In zh, this message translates to:
  /// **'24 小时'**
  String get sat24h;

  /// No description provided for @sat48h.
  ///
  /// In zh, this message translates to:
  /// **'48 小时'**
  String get sat48h;

  /// No description provided for @sat72h.
  ///
  /// In zh, this message translates to:
  /// **'72 小时'**
  String get sat72h;

  /// No description provided for @satAutoDoppler.
  ///
  /// In zh, this message translates to:
  /// **'自动多普勒'**
  String get satAutoDoppler;

  /// No description provided for @satAutoDopplerHint.
  ///
  /// In zh, this message translates to:
  /// **'过境中每 2 秒把多普勒修正后的下行频率写进已连接的电台（需 rigctld）。'**
  String get satAutoDopplerHint;

  /// No description provided for @satTransponders.
  ///
  /// In zh, this message translates to:
  /// **'转发器'**
  String get satTransponders;

  /// No description provided for @satNoTransponders.
  ///
  /// In zh, this message translates to:
  /// **'这颗星没有内置转发器；可以手动填写上/下行频率。'**
  String get satNoTransponders;

  /// No description provided for @satApply.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get satApply;

  /// No description provided for @satRigOff.
  ///
  /// In zh, this message translates to:
  /// **'电台未连接：先在「电台控制」里连上 rigctld'**
  String get satRigOff;

  /// No description provided for @satHeading.
  ///
  /// In zh, this message translates to:
  /// **'航向'**
  String get satHeading;

  /// No description provided for @satPhonePitch.
  ///
  /// In zh, this message translates to:
  /// **'手机仰角'**
  String get satPhonePitch;

  /// No description provided for @satTone.
  ///
  /// In zh, this message translates to:
  /// **'亚音'**
  String get satTone;

  /// No description provided for @satTune.
  ///
  /// In zh, this message translates to:
  /// **'调到电台'**
  String get satTune;

  /// No description provided for @satLinkNeeded.
  ///
  /// In zh, this message translates to:
  /// **'卫星需要 TNC / 音频射频链路；当前是网络链路。'**
  String get satLinkNeeded;

  /// No description provided for @satAosNow.
  ///
  /// In zh, this message translates to:
  /// **'卫星已升起！'**
  String get satAosNow;

  /// No description provided for @satInPass.
  ///
  /// In zh, this message translates to:
  /// **'过境中'**
  String get satInPass;

  /// No description provided for @satWaitAos.
  ///
  /// In zh, this message translates to:
  /// **'等待过境'**
  String get satWaitAos;

  /// No description provided for @satPassOver.
  ///
  /// In zh, this message translates to:
  /// **'过境已结束'**
  String get satPassOver;

  /// No description provided for @onAirModeCustom.
  ///
  /// In zh, this message translates to:
  /// **'自定义'**
  String get onAirModeCustom;

  /// No description provided for @onAirModeCustomHint.
  ///
  /// In zh, this message translates to:
  /// **'模式，例如 FM'**
  String get onAirModeCustomHint;

  /// No description provided for @onAirModeBad.
  ///
  /// In zh, this message translates to:
  /// **'模式只填字母数字和 + / .'**
  String get onAirModeBad;

  /// No description provided for @qsyRequest.
  ///
  /// In zh, this message translates to:
  /// **'改频请求'**
  String get qsyRequest;

  /// No description provided for @qsySetMine.
  ///
  /// In zh, this message translates to:
  /// **'设为我的守听频率'**
  String get qsySetMine;

  /// No description provided for @qsySetDone.
  ///
  /// In zh, this message translates to:
  /// **'已设为守听频率'**
  String get qsySetDone;

  /// No description provided for @qsyAuto.
  ///
  /// In zh, this message translates to:
  /// **'对方请求自动改频（可以拒绝）'**
  String get qsyAuto;

  /// No description provided for @qsyNow.
  ///
  /// In zh, this message translates to:
  /// **'对方请求立即改频'**
  String get qsyNow;

  /// No description provided for @qsyManual.
  ///
  /// In zh, this message translates to:
  /// **'对方请求手动改频'**
  String get qsyManual;

  /// No description provided for @oobeAdImport.
  ///
  /// In zh, this message translates to:
  /// **'从 APRSdroid 导入'**
  String get oobeAdImport;

  /// No description provided for @oobeAdImportHint.
  ///
  /// In zh, this message translates to:
  /// **'已装过 APRSdroid？选择它导出的 .aprs 文件，呼号、后缀、passcode 与服务器一次带过来。'**
  String get oobeAdImportHint;

  /// No description provided for @oobeAdImportOk.
  ///
  /// In zh, this message translates to:
  /// **'已从 APRSdroid 导入配置'**
  String get oobeAdImportOk;

  /// No description provided for @oobeAdImportBad.
  ///
  /// In zh, this message translates to:
  /// **'这不是 APRSdroid 导出的配置文件（请选择 .aprs 文件）'**
  String get oobeAdImportBad;

  /// No description provided for @oobeAdImportRead.
  ///
  /// In zh, this message translates to:
  /// **'读取文件失败，请重新选择'**
  String get oobeAdImportRead;

  /// No description provided for @oobePasscodeAuto.
  ///
  /// In zh, this message translates to:
  /// **'按呼号自动计算 passcode'**
  String get oobePasscodeAuto;

  /// No description provided for @oobePasscodeAutoHint.
  ///
  /// In zh, this message translates to:
  /// **'APRS-IS passcode 由呼号按公开规则算出，不需要申请。只想接收可留空（-1）。'**
  String get oobePasscodeAutoHint;

  /// No description provided for @oobePasscodeAutoDone.
  ///
  /// In zh, this message translates to:
  /// **'已按呼号自动填写 passcode'**
  String get oobePasscodeAutoDone;

  /// No description provided for @oobeChinaTitle.
  ///
  /// In zh, this message translates to:
  /// **'中国大陆操作员（可选）'**
  String get oobeChinaTitle;

  /// No description provided for @oobeChinaDesc.
  ///
  /// In zh, this message translates to:
  /// **'已考取操作证可在这里验证；成功后会记录到「电台」页并自动填好 passcode。没有证书可跳过（留空 = 只接收）。'**
  String get oobeChinaDesc;

  /// No description provided for @oobeChinaVerify.
  ///
  /// In zh, this message translates to:
  /// **'验证操作证'**
  String get oobeChinaVerify;

  /// No description provided for @oobeChinaConsent.
  ///
  /// In zh, this message translates to:
  /// **'同意将姓名与证书编号用于本次查询'**
  String get oobeChinaConsent;

  /// No description provided for @oobeChinaDone.
  ///
  /// In zh, this message translates to:
  /// **'验证成功，已自动生成并填好 passcode'**
  String get oobeChinaDone;

  /// No description provided for @oobeChinaOtherCall.
  ///
  /// In zh, this message translates to:
  /// **'证书登记的呼号与输入不同，已按证书呼号填入'**
  String get oobeChinaOtherCall;

  /// No description provided for @oobeChinaNeedCall.
  ///
  /// In zh, this message translates to:
  /// **'请先在上方填写呼号'**
  String get oobeChinaNeedCall;

  /// No description provided for @settingsSearch.
  ///
  /// In zh, this message translates to:
  /// **'搜索设置'**
  String get settingsSearch;

  /// No description provided for @settingsSearchEmpty.
  ///
  /// In zh, this message translates to:
  /// **'没有找到匹配的设置'**
  String get settingsSearchEmpty;

  /// No description provided for @settingsResults.
  ///
  /// In zh, this message translates to:
  /// **'搜索结果'**
  String get settingsResults;

  /// No description provided for @settingsSectionDaily.
  ///
  /// In zh, this message translates to:
  /// **'电台与连接'**
  String get settingsSectionDaily;

  /// No description provided for @settingsSectionDisplay.
  ///
  /// In zh, this message translates to:
  /// **'显示与数据'**
  String get settingsSectionDisplay;

  /// No description provided for @settingsSectionFeatures.
  ///
  /// In zh, this message translates to:
  /// **'功能与扩展'**
  String get settingsSectionFeatures;

  /// No description provided for @settingsSectionSystem.
  ///
  /// In zh, this message translates to:
  /// **'系统与更新'**
  String get settingsSectionSystem;

  /// No description provided for @settingsSectionSupport.
  ///
  /// In zh, this message translates to:
  /// **'备份与支持'**
  String get settingsSectionSupport;

  /// No description provided for @themeDesc.
  ///
  /// In zh, this message translates to:
  /// **'配色 · 图标 · 字体'**
  String get themeDesc;

  /// No description provided for @oobeChinaPrompt.
  ///
  /// In zh, this message translates to:
  /// **'检测到 B 呼号：验证操作证后，软件会自动生成并填好 APRS-IS passcode，不用自己找。'**
  String get oobeChinaPrompt;

  /// No description provided for @oobeChinaVerifyFree.
  ///
  /// In zh, this message translates to:
  /// **'验证操作证（自动生成 passcode）'**
  String get oobeChinaVerifyFree;

  /// No description provided for @oobeChinaSkipHint.
  ///
  /// In zh, this message translates to:
  /// **'不验证也能继续；passcode 留空 = 只接收。'**
  String get oobeChinaSkipHint;

  /// No description provided for @oobeChinaNoService.
  ///
  /// In zh, this message translates to:
  /// **'当前构建未配置操作证查询服务，暂时无法在线验证；passcode 可留空（只接收），或稍后在「电台」页重试。'**
  String get oobeChinaNoService;

  /// No description provided for @settingsLayoutTitle.
  ///
  /// In zh, this message translates to:
  /// **'布局'**
  String get settingsLayoutTitle;

  /// No description provided for @settingsLayoutList.
  ///
  /// In zh, this message translates to:
  /// **'列表'**
  String get settingsLayoutList;

  /// No description provided for @settingsLayoutClassic.
  ///
  /// In zh, this message translates to:
  /// **'经典卡片'**
  String get settingsLayoutClassic;

  /// No description provided for @cracPasscodeGenerated.
  ///
  /// In zh, this message translates to:
  /// **'已按呼号生成 APRS-IS passcode'**
  String get cracPasscodeGenerated;

  /// No description provided for @settingsContents.
  ///
  /// In zh, this message translates to:
  /// **'目录'**
  String get settingsContents;

  /// No description provided for @msgTxPath.
  ///
  /// In zh, this message translates to:
  /// **'消息发送路径'**
  String get msgTxPath;

  /// No description provided for @msgTxPathTip.
  ///
  /// In zh, this message translates to:
  /// **'私聊、群发、位置查询和回执都从这条链路发出。位置/状态报文仍按上面的发射设置发送。'**
  String get msgTxPathTip;

  /// No description provided for @beaconRateSection.
  ///
  /// In zh, this message translates to:
  /// **'上报频率'**
  String get beaconRateSection;

  /// No description provided for @beaconContentSection.
  ///
  /// In zh, this message translates to:
  /// **'上报内容'**
  String get beaconContentSection;

  /// No description provided for @beaconStatusSection.
  ///
  /// In zh, this message translates to:
  /// **'运行状态'**
  String get beaconStatusSection;

  /// No description provided for @chatNew.
  ///
  /// In zh, this message translates to:
  /// **'新建'**
  String get chatNew;

  /// No description provided for @chatSearchHint.
  ///
  /// In zh, this message translates to:
  /// **'搜索会话或呼号'**
  String get chatSearchHint;

  /// No description provided for @chatNoResult.
  ///
  /// In zh, this message translates to:
  /// **'没有匹配的会话'**
  String get chatNoResult;

  /// No description provided for @telemetryWaiting.
  ///
  /// In zh, this message translates to:
  /// **'等待遥测数据'**
  String get telemetryWaiting;

  /// No description provided for @telemetryRawOnly.
  ///
  /// In zh, this message translates to:
  /// **'未收到参数定义，显示原始值'**
  String get telemetryRawOnly;

  /// No description provided for @telemetryAnalog.
  ///
  /// In zh, this message translates to:
  /// **'模拟量'**
  String get telemetryAnalog;

  /// No description provided for @telemetryBits.
  ///
  /// In zh, this message translates to:
  /// **'数字量'**
  String get telemetryBits;

  /// No description provided for @telemetryProject.
  ///
  /// In zh, this message translates to:
  /// **'项目'**
  String get telemetryProject;

  /// No description provided for @aprsTelemetry.
  ///
  /// In zh, this message translates to:
  /// **'遥测'**
  String get aprsTelemetry;

  /// No description provided for @startTitle.
  ///
  /// In zh, this message translates to:
  /// **'开始使用'**
  String get startTitle;

  /// No description provided for @quickTipsTitle.
  ///
  /// In zh, this message translates to:
  /// **'常用操作'**
  String get quickTipsTitle;

  /// No description provided for @tipMapGestures.
  ///
  /// In zh, this message translates to:
  /// **'地图：点台站看详情；长按台站快速发消息；双指缩放。'**
  String get tipMapGestures;

  /// No description provided for @tipChatGestures.
  ///
  /// In zh, this message translates to:
  /// **'会话：左滑删除；长按进入管理；右上角＋新建会话 / 广播 / 群聊。'**
  String get tipChatGestures;

  /// No description provided for @tipMessageActions.
  ///
  /// In zh, this message translates to:
  /// **'消息：长按气泡复制、翻译或重发；发送失败时点一下气泡可再试。'**
  String get tipMessageActions;

  /// No description provided for @tipCopyRaw.
  ///
  /// In zh, this message translates to:
  /// **'数据包 / 日志：长按任意一条可复制原始报文。'**
  String get tipCopyRaw;

  /// No description provided for @tipSettingsSearch.
  ///
  /// In zh, this message translates to:
  /// **'设置：顶部搜索可直接找项；子页右上角目录可跳到指定区块。'**
  String get tipSettingsSearch;

  /// No description provided for @tipBeacon.
  ///
  /// In zh, this message translates to:
  /// **'发位置：先连接链路并取得定位，再点地图 / 消息页的发送按钮。'**
  String get tipBeacon;

  /// No description provided for @chatEmptyHint.
  ///
  /// In zh, this message translates to:
  /// **'点右上角＋开始新会话，或从左侧选择已有会话。'**
  String get chatEmptyHint;

  /// No description provided for @chatNoConvHint.
  ///
  /// In zh, this message translates to:
  /// **'点右上角＋新建会话、广播或群聊。'**
  String get chatNoConvHint;

  /// No description provided for @codeContributionK10.
  ///
  /// In zh, this message translates to:
  /// **'UV-K10 Pro 蓝牙 APRS'**
  String get codeContributionK10;

  /// No description provided for @codeContributionsSource.
  ///
  /// In zh, this message translates to:
  /// **'名单来自 GitHub 仓库 · 联网时自动更新'**
  String get codeContributionsSource;

  /// No description provided for @quickTexts.
  ///
  /// In zh, this message translates to:
  /// **'常用文本'**
  String get quickTexts;

  /// No description provided for @quickTextsHint.
  ///
  /// In zh, this message translates to:
  /// **'点一下直接发送，长按填入输入框'**
  String get quickTextsHint;

  /// No description provided for @quickTextsEmpty.
  ///
  /// In zh, this message translates to:
  /// **'还没有常用文本，点右侧「管理」添加'**
  String get quickTextsEmpty;

  /// No description provided for @quickTextsManage.
  ///
  /// In zh, this message translates to:
  /// **'管理常用文本'**
  String get quickTextsManage;

  /// No description provided for @quickTextsAddHint.
  ///
  /// In zh, this message translates to:
  /// **'输入一条常用文本（最多 67 字符）'**
  String get quickTextsAddHint;

  /// No description provided for @miniShowItems.
  ///
  /// In zh, this message translates to:
  /// **'小窗显示内容'**
  String get miniShowItems;

  /// No description provided for @miniShowItemsHint.
  ///
  /// In zh, this message translates to:
  /// **'勾选要显示在小窗里的读数；卫星模式下仍会显示过境倒计时与方位/仰角。'**
  String get miniShowItemsHint;

  /// No description provided for @miniStyle.
  ///
  /// In zh, this message translates to:
  /// **'小窗样式'**
  String get miniStyle;

  /// No description provided for @miniStyleStandard.
  ///
  /// In zh, this message translates to:
  /// **'标准'**
  String get miniStyleStandard;

  /// No description provided for @miniStyleCompact.
  ///
  /// In zh, this message translates to:
  /// **'紧凑'**
  String get miniStyleCompact;

  /// No description provided for @miniStyleLarge.
  ///
  /// In zh, this message translates to:
  /// **'大号'**
  String get miniStyleLarge;

  /// No description provided for @miniBeaconCountdown.
  ///
  /// In zh, this message translates to:
  /// **'发射倒计时'**
  String get miniBeaconCountdown;

  /// No description provided for @packetLive.
  ///
  /// In zh, this message translates to:
  /// **'实时刷新中'**
  String get packetLive;

  /// No description provided for @packetPaused.
  ///
  /// In zh, this message translates to:
  /// **'已暂停实时刷新'**
  String get packetPaused;

  /// No description provided for @packetResume.
  ///
  /// In zh, this message translates to:
  /// **'恢复实时'**
  String get packetResume;

  /// No description provided for @packetCopyFiltered.
  ///
  /// In zh, this message translates to:
  /// **'复制当前筛选结果'**
  String get packetCopyFiltered;

  /// No description provided for @mapSourcesTitle.
  ///
  /// In zh, this message translates to:
  /// **'地图数据来源'**
  String get mapSourcesTitle;

  /// No description provided for @mapSourcesDesc.
  ///
  /// In zh, this message translates to:
  /// **'底图与瓦片来自以下服务，矢量地图由客户端实时渲染；感谢它们让 APRS 台站有地图可看。'**
  String get mapSourcesDesc;

  /// No description provided for @osMapSources.
  ///
  /// In zh, this message translates to:
  /// **'地图图源'**
  String get osMapSources;

  /// No description provided for @osMapSourcesDesc.
  ///
  /// In zh, this message translates to:
  /// **'高德 · 腾讯 · 百度 · 天地图 · OpenStreetMap · CARTO · Esri · OpenTopoMap'**
  String get osMapSourcesDesc;

  /// No description provided for @tncFramingText.
  ///
  /// In zh, this message translates to:
  /// **'电台文本输出（直读）'**
  String get tncFramingText;

  /// No description provided for @tncFramingTextHint.
  ///
  /// In zh, this message translates to:
  /// **'不是 TNC：直接读电台 PC / GPS 口的两行文本，不组 AX.25。只收不发，报文照常上图、走网关。'**
  String get tncFramingTextHint;

  /// No description provided for @onAirTtlMinutes.
  ///
  /// In zh, this message translates to:
  /// **'时间范围（分钟）'**
  String get onAirTtlMinutes;

  /// No description provided for @onAirMaxKm.
  ///
  /// In zh, this message translates to:
  /// **'距离范围（km，0 = 不限）'**
  String get onAirMaxKm;

  /// No description provided for @onAirRangeHint.
  ///
  /// In zh, this message translates to:
  /// **'只显示范围内的友台；距离按本机定位计算，没有坐标的友台不参与距离过滤。'**
  String get onAirRangeHint;

  /// No description provided for @gpsAdaptive.
  ///
  /// In zh, this message translates to:
  /// **'静止时自动降频'**
  String get gpsAdaptive;

  /// No description provided for @gpsAdaptiveHint.
  ///
  /// In zh, this message translates to:
  /// **'低速或静止时自动把 GPS 采样降到 5–15 秒，移动后恢复上面选的间隔；省电，也降低发热。'**
  String get gpsAdaptiveHint;

  /// No description provided for @k10TxSchedule.
  ///
  /// In zh, this message translates to:
  /// **'计时方式'**
  String get k10TxSchedule;

  /// No description provided for @k10TxScheduleFollow.
  ///
  /// In zh, this message translates to:
  /// **'跟随应用计时'**
  String get k10TxScheduleFollow;

  /// No description provided for @k10TxScheduleIndependent.
  ///
  /// In zh, this message translates to:
  /// **'独立计时'**
  String get k10TxScheduleIndependent;

  /// No description provided for @k10TxInterval.
  ///
  /// In zh, this message translates to:
  /// **'独立间隔（秒）'**
  String get k10TxInterval;

  /// No description provided for @k10TxFollowHint.
  ///
  /// In zh, this message translates to:
  /// **'跟随模式：应用自动上报发信标时，K10 同步在射频上发一帧；应用本身已走射频时不会重复发。'**
  String get k10TxFollowHint;

  /// No description provided for @k10TxIndependentHint.
  ///
  /// In zh, this message translates to:
  /// **'独立模式：K10 按自己的间隔发射，不受应用自动上报开关影响；实际间隔还会取电台配置里的最短信标间隔。'**
  String get k10TxIndependentHint;

  /// No description provided for @k10TxFollowNeedsApp.
  ///
  /// In zh, this message translates to:
  /// **'先在主页开启「自动上报」，跟随计时才有来源。'**
  String get k10TxFollowNeedsApp;

  /// No description provided for @k10TxFollowUseIndependent.
  ///
  /// In zh, this message translates to:
  /// **'应用的发射来源本身是射频，跟随模式会重复发射；请改用独立计时，或换发射来源。'**
  String get k10TxFollowUseIndependent;

  /// No description provided for @k10TxDuplicateRf.
  ///
  /// In zh, this message translates to:
  /// **'应用「射频信标」已开启，再开 K10 独立计时会重复占用信道；请先关闭射频信标。'**
  String get k10TxDuplicateRf;

  /// No description provided for @k10TxMessage.
  ///
  /// In zh, this message translates to:
  /// **'短信'**
  String get k10TxMessage;

  /// No description provided for @autoPerf.
  ///
  /// In zh, this message translates to:
  /// **'自动性能模式'**
  String get autoPerf;

  /// No description provided for @autoPerfHint.
  ///
  /// In zh, this message translates to:
  /// **'检测到持续掉帧时自动关闭磨砂玻璃与脉冲动画，帧率恢复后自动还原；关掉则始终用当前画质。'**
  String get autoPerfHint;

  /// No description provided for @k10GuideTitle.
  ///
  /// In zh, this message translates to:
  /// **'K10 Pro 使用向导'**
  String get k10GuideTitle;

  /// No description provided for @k10GuideConnect.
  ///
  /// In zh, this message translates to:
  /// **'连接电台'**
  String get k10GuideConnect;

  /// No description provided for @k10GuideConnectHint.
  ///
  /// In zh, this message translates to:
  /// **'打开机身蓝牙，退出占用电台的原厂 App，再到设备页扫描并连接 K10 Pro。'**
  String get k10GuideConnectHint;

  /// No description provided for @k10GuidePrepare.
  ///
  /// In zh, this message translates to:
  /// **'准备通过电台发短信'**
  String get k10GuidePrepare;

  /// No description provided for @k10GuideReadHint.
  ///
  /// In zh, this message translates to:
  /// **'先开启电台蓝牙，再在 App 中连接电台并点击「读取电台」。使用数据线时，在电台上选择 USB 写频。'**
  String get k10GuideReadHint;

  /// No description provided for @k10GuideCallCompare.
  ///
  /// In zh, this message translates to:
  /// **'呼号（App / 电台）'**
  String get k10GuideCallCompare;

  /// No description provided for @k10GuideReceiveHint.
  ///
  /// In zh, this message translates to:
  /// **'在常用 APRS 信道开启 APRS 接收，打开链路拓扑看收包数。蓝牙用于实时收发，USB 用于设置和读取历史。'**
  String get k10GuideReceiveHint;

  /// No description provided for @k10GuideSeparateCalls.
  ///
  /// In zh, this message translates to:
  /// **'射频发射使用电台的呼号和 SSID，APRS-IS 使用 App 登录呼号。请让对方回复电台的完整呼号。'**
  String get k10GuideSeparateCalls;

  /// No description provided for @k10GuideBeaconTitle.
  ///
  /// In zh, this message translates to:
  /// **'发送位置与信标'**
  String get k10GuideBeaconTitle;

  /// No description provided for @k10GuideBeaconRadio.
  ///
  /// In zh, this message translates to:
  /// **'机身 GPS 需要先定位。固定信标填写经纬度和海拔，手机位置可通过蓝牙同步。由电台自动发信标时，在机身设置周期。'**
  String get k10GuideBeaconRadio;

  /// No description provided for @k10GuideBeaconApp.
  ///
  /// In zh, this message translates to:
  /// **'让 App 控制发射时，把电台定时信标设为 0，再切到 App 计时。先手动发一次并确认接收，再开启自动发射。'**
  String get k10GuideBeaconApp;

  /// No description provided for @k10GuideHistoryHint.
  ///
  /// In zh, this message translates to:
  /// **'选收件箱、发件箱或信标与报告，再点「读取电台」。可通过蓝牙或 USB 读取，已保存的记录可离线查看。'**
  String get k10GuideHistoryHint;

  /// No description provided for @k10GuideRelayHint.
  ///
  /// In zh, this message translates to:
  /// **'同频射频转发选离线数字中继。需要 App 自动回执时，先关闭机身自动回复，再启用离线短信 ACK。'**
  String get k10GuideRelayHint;

  /// No description provided for @k10GuideGateHint.
  ///
  /// In zh, this message translates to:
  /// **'把收到的射频报文上传到已验证的 APRS-IS 连接时用单向网关。需要向本地电台转发网络短信时选双向网关，并按设备页提示授权。'**
  String get k10GuideGateHint;

  /// No description provided for @k10GuideEnableHint.
  ///
  /// In zh, this message translates to:
  /// **'启用后，本次连接的普通短信通过 K10 Pro 发射。位置发送线路由位置设置决定。'**
  String get k10GuideEnableHint;

  /// No description provided for @k10GuideTest.
  ///
  /// In zh, this message translates to:
  /// **'试发一条短信'**
  String get k10GuideTest;

  /// No description provided for @k10GuideTestHint.
  ///
  /// In zh, this message translates to:
  /// **'让两台电台使用同一 APRS 频率，对方开启 APRS 接收。在消息页填写对方的完整呼号和后缀，先发一条简短英文，例如 hello。'**
  String get k10GuideTestHint;

  /// No description provided for @k10GuidePreamble.
  ///
  /// In zh, this message translates to:
  /// **'请在电台 APRS 设置中检查发包前导，首次测试可用 300 ms。'**
  String get k10GuidePreamble;

  /// No description provided for @k10GuideNativeReply.
  ///
  /// In zh, this message translates to:
  /// **'请先关闭电台内置自动回复，再启用 App 自动回执。'**
  String get k10GuideNativeReply;

  /// No description provided for @k10GuideHeader.
  ///
  /// In zh, this message translates to:
  /// **'请检查电台 APRS 设置里的呼号、目的地址和中继路径。'**
  String get k10GuideHeader;

  /// No description provided for @k10GuideUnavailable.
  ///
  /// In zh, this message translates to:
  /// **'当前条件下无法启用电台发射，请查看设备页状态。'**
  String get k10GuideUnavailable;

  /// No description provided for @k10AdvancedTitle.
  ///
  /// In zh, this message translates to:
  /// **'高级发射、中继与网关'**
  String get k10AdvancedTitle;

  /// No description provided for @k10SmsEnable.
  ///
  /// In zh, this message translates to:
  /// **'启用本次电台短信'**
  String get k10SmsEnable;

  /// No description provided for @k10SmsRoute.
  ///
  /// In zh, this message translates to:
  /// **'经 K10 Pro 射频发送'**
  String get k10SmsRoute;

  /// No description provided for @k10SmsReady.
  ///
  /// In zh, this message translates to:
  /// **'电台短信已就绪'**
  String get k10SmsReady;

  /// No description provided for @k10SmsSetupHint.
  ///
  /// In zh, this message translates to:
  /// **'打开使用向导，检查电台连接和短信发送设置。'**
  String get k10SmsSetupHint;

  /// No description provided for @k10SmsBytesHint.
  ///
  /// In zh, this message translates to:
  /// **'射频短信字节数有限，请缩短正文或中继路径。'**
  String get k10SmsBytesHint;

  /// No description provided for @k10SmsInvalid.
  ///
  /// In zh, this message translates to:
  /// **'请检查完整收件呼号和消息格式。'**
  String get k10SmsInvalid;

  /// No description provided for @k10SmsQueued.
  ///
  /// In zh, this message translates to:
  /// **'正在排队，等待电台发射'**
  String get k10SmsQueued;

  /// No description provided for @k10SmsAck.
  ///
  /// In zh, this message translates to:
  /// **'收到对方回执'**
  String get k10SmsAck;

  /// No description provided for @k10SmsRouteChanged.
  ///
  /// In zh, this message translates to:
  /// **'发送线路有变化，请确认后再次发送。'**
  String get k10SmsRouteChanged;

  /// No description provided for @k10TopoTitle.
  ///
  /// In zh, this message translates to:
  /// **'K10 Pro 链路拓扑'**
  String get k10TopoTitle;

  /// No description provided for @k10TopoBle.
  ///
  /// In zh, this message translates to:
  /// **'蓝牙已连接'**
  String get k10TopoBle;

  /// No description provided for @k10TopoUsb.
  ///
  /// In zh, this message translates to:
  /// **'USB 已连接 · 写频和历史'**
  String get k10TopoUsb;

  /// No description provided for @k10TopoRf.
  ///
  /// In zh, this message translates to:
  /// **'附近射频台站'**
  String get k10TopoRf;

  /// No description provided for @k10TopoReceiving.
  ///
  /// In zh, this message translates to:
  /// **'实时接收可用'**
  String get k10TopoReceiving;

  /// No description provided for @k10TopoActivity.
  ///
  /// In zh, this message translates to:
  /// **'收发活动'**
  String get k10TopoActivity;

  /// No description provided for @k10TopoRx.
  ///
  /// In zh, this message translates to:
  /// **'已收到的原生包'**
  String get k10TopoRx;

  /// No description provided for @k10TopoTx.
  ///
  /// In zh, this message translates to:
  /// **'电台已接受的发射'**
  String get k10TopoTx;

  /// No description provided for @k10TopoQueue.
  ///
  /// In zh, this message translates to:
  /// **'待发队列'**
  String get k10TopoQueue;

  /// No description provided for @k10TopoSubmitting.
  ///
  /// In zh, this message translates to:
  /// **'正在向电台提交'**
  String get k10TopoSubmitting;

  /// No description provided for @k10TopoLastSms.
  ///
  /// In zh, this message translates to:
  /// **'最近一条电台短信'**
  String get k10TopoLastSms;

  /// No description provided for @k10InteropTitle.
  ///
  /// In zh, this message translates to:
  /// **'K10 互联'**
  String get k10InteropTitle;

  /// No description provided for @k10InteropMode.
  ///
  /// In zh, this message translates to:
  /// **'谁来发信标'**
  String get k10InteropMode;

  /// No description provided for @k10ModeRadio.
  ///
  /// In zh, this message translates to:
  /// **'电台自己发（推荐）'**
  String get k10ModeRadio;

  /// No description provided for @k10ModeApp.
  ///
  /// In zh, this message translates to:
  /// **'App 计时（实验）'**
  String get k10ModeApp;

  /// No description provided for @k10AutoFeed.
  ///
  /// In zh, this message translates to:
  /// **'自动同步位置到电台'**
  String get k10AutoFeed;

  /// No description provided for @k10AutoFeedHint.
  ///
  /// In zh, this message translates to:
  /// **'电台连上后，每 30 秒把手机定位写进电台（电台屏幕/菜单能看到当前点）；信标仍由电台自己的周期发。'**
  String get k10AutoFeedHint;

  /// No description provided for @k10AppModeHint.
  ///
  /// In zh, this message translates to:
  /// **'App 负责计时和组帧，K10 负责发射。请将电台定时信标设为 0。'**
  String get k10AppModeHint;

  /// No description provided for @rfRelayTitle.
  ///
  /// In zh, this message translates to:
  /// **'射频中继与反馈'**
  String get rfRelayTitle;

  /// No description provided for @rfRelayHint.
  ///
  /// In zh, this message translates to:
  /// **'TNC、声卡/WLAN 和 K10 共用中继规则；一次只选一条射频链路。下行复用上方双向网关开关，断开后需重新开启中继。'**
  String get rfRelayHint;

  /// No description provided for @rfK10Arm.
  ///
  /// In zh, this message translates to:
  /// **'允许本次连接参与公共中继与网关'**
  String get rfK10Arm;

  /// No description provided for @rfK10Hint.
  ///
  /// In zh, this message translates to:
  /// **'K10 转发需要 App 模式和已读取的电台配置。将电台定时信标设为 0，再按提示授权。'**
  String get rfK10Hint;

  /// No description provided for @k10RfExtensionsHint.
  ///
  /// In zh, this message translates to:
  /// **'射频扩展仅在本次连接生效。网关下行需开启全局双向网关，射频使用电台呼号。数字中继使用原始 AX.25 帧。'**
  String get k10RfExtensionsHint;

  /// No description provided for @k10RfDigi.
  ///
  /// In zh, this message translates to:
  /// **'数字中继（RF → RF）'**
  String get k10RfDigi;

  /// No description provided for @k10RfWideLimit.
  ///
  /// In zh, this message translates to:
  /// **'最大 WIDE 类别 n'**
  String get k10RfWideLimit;

  /// No description provided for @k10RfWideHint.
  ///
  /// In zh, this message translates to:
  /// **'默认只处理 WIDE1-1；可选择 WIDE2 至 WIDE7。仅在符合当地 APRS 中继规划时提高上限，避免占用信道。'**
  String get k10RfWideHint;

  /// No description provided for @k10RfGate.
  ///
  /// In zh, this message translates to:
  /// **'网关下行（APRS-IS → RF）'**
  String get k10RfGate;

  /// No description provided for @k10RfAllowlist.
  ///
  /// In zh, this message translates to:
  /// **'位置信标呼号白名单（逗号分隔，提交生效）'**
  String get k10RfAllowlist;

  /// No description provided for @k10RfAutoAck.
  ///
  /// In zh, this message translates to:
  /// **'射频自动 ACK'**
  String get k10RfAutoAck;

  /// No description provided for @k10RfBeaconFeedback.
  ///
  /// In zh, this message translates to:
  /// **'射频信标接收反馈'**
  String get k10RfBeaconFeedback;

  /// No description provided for @k10RfWaitIngress.
  ///
  /// In zh, this message translates to:
  /// **'等待射频网关反馈（120 秒）'**
  String get k10RfWaitIngress;

  /// No description provided for @k10RfIngress.
  ///
  /// In zh, this message translates to:
  /// **'检测到射频网关接收'**
  String get k10RfIngress;

  /// No description provided for @k10RfNoIngress.
  ///
  /// In zh, this message translates to:
  /// **'未观察到射频网关反馈（不代表发射失败）'**
  String get k10RfNoIngress;

  /// No description provided for @k10RfWaitAck.
  ///
  /// In zh, this message translates to:
  /// **'等待消息 ACK（5 分钟）'**
  String get k10RfWaitAck;

  /// No description provided for @k10RfAck.
  ///
  /// In zh, this message translates to:
  /// **'收到消息 ACK'**
  String get k10RfAck;

  /// No description provided for @k10RfRej.
  ///
  /// In zh, this message translates to:
  /// **'收到消息 REJ'**
  String get k10RfRej;

  /// No description provided for @k10RfNoAck.
  ///
  /// In zh, this message translates to:
  /// **'未观察到 ACK（不代表发送失败）'**
  String get k10RfNoAck;

  /// No description provided for @k10RfTxAccepted.
  ///
  /// In zh, this message translates to:
  /// **'链路已接受发射请求（非送达确认）'**
  String get k10RfTxAccepted;

  /// No description provided for @k10RfTxUnconfirmed.
  ///
  /// In zh, this message translates to:
  /// **'发射未确认，请检查电台与连接'**
  String get k10RfTxUnconfirmed;

  /// No description provided for @rfDigiConfirmTitle.
  ///
  /// In zh, this message translates to:
  /// **'开启射频中继？'**
  String get rfDigiConfirmTitle;

  /// No description provided for @rfDigiConfirmBody.
  ///
  /// In zh, this message translates to:
  /// **'会把收到的其他台站报文原样转发到射频，占用本地信道；请确认符合当地法规与你的执照范围。只在本次连接有效。'**
  String get rfDigiConfirmBody;

  /// No description provided for @rfForwardCallsHint.
  ///
  /// In zh, this message translates to:
  /// **'例如 N0CALL, BG7LZQ-9（留空 = 不转发下行信标）'**
  String get rfForwardCallsHint;

  /// No description provided for @rfBlockMode.
  ///
  /// In zh, this message translates to:
  /// **'先切到「App 计时」模式'**
  String get rfBlockMode;

  /// No description provided for @rfBlockLink.
  ///
  /// In zh, this message translates to:
  /// **'先连接电台'**
  String get rfBlockLink;

  /// No description provided for @rfBlockConsent.
  ///
  /// In zh, this message translates to:
  /// **'缺少「射频发射」授权'**
  String get rfBlockConsent;

  /// No description provided for @rfBlockNoSnapshot.
  ///
  /// In zh, this message translates to:
  /// **'先到「电台 APRS 设置」读取配置'**
  String get rfBlockNoSnapshot;

  /// No description provided for @rfBlockFirmware.
  ///
  /// In zh, this message translates to:
  /// **'需要中文 8.01.49 起的 8.01 系列或英文 8.02 系列'**
  String get rfBlockFirmware;

  /// No description provided for @rfBlockStale.
  ///
  /// In zh, this message translates to:
  /// **'配置已过期，重新读取'**
  String get rfBlockStale;

  /// No description provided for @rfBlockInterval.
  ///
  /// In zh, this message translates to:
  /// **'电台定时信标需设为 0'**
  String get rfBlockInterval;

  /// No description provided for @rfBlockCall.
  ///
  /// In zh, this message translates to:
  /// **'请配置有效的电台呼号和 SSID'**
  String get rfBlockCall;

  /// No description provided for @rfBlockUncertain.
  ///
  /// In zh, this message translates to:
  /// **'电台发射应答超时，重新读取电台 APRS 设置以检查链路。'**
  String get rfBlockUncertain;

  /// No description provided for @clockMode.
  ///
  /// In zh, this message translates to:
  /// **'时钟模式'**
  String get clockMode;

  /// No description provided for @clockModeDesc.
  ///
  /// In zh, this message translates to:
  /// **'横屏信息板：呼号、UTC 时间与传播'**
  String get clockModeDesc;

  /// No description provided for @clockLayout.
  ///
  /// In zh, this message translates to:
  /// **'布局'**
  String get clockLayout;

  /// No description provided for @clockLayoutClassic.
  ///
  /// In zh, this message translates to:
  /// **'经典双栏'**
  String get clockLayoutClassic;

  /// No description provided for @clockLayoutMinimal.
  ///
  /// In zh, this message translates to:
  /// **'极简大字'**
  String get clockLayoutMinimal;

  /// No description provided for @clockLayoutRetro.
  ///
  /// In zh, this message translates to:
  /// **'复古面板'**
  String get clockLayoutRetro;

  /// No description provided for @clockStyle.
  ///
  /// In zh, this message translates to:
  /// **'风格'**
  String get clockStyle;

  /// No description provided for @clockStyleDark.
  ///
  /// In zh, this message translates to:
  /// **'深空黑'**
  String get clockStyleDark;

  /// No description provided for @clockStyleAmber.
  ///
  /// In zh, this message translates to:
  /// **'琥珀荧光'**
  String get clockStyleAmber;

  /// No description provided for @clockShowSeconds.
  ///
  /// In zh, this message translates to:
  /// **'显示秒'**
  String get clockShowSeconds;

  /// No description provided for @clockShowLocal.
  ///
  /// In zh, this message translates to:
  /// **'显示本地时间'**
  String get clockShowLocal;

  /// No description provided for @clockShowDate.
  ///
  /// In zh, this message translates to:
  /// **'显示日期'**
  String get clockShowDate;

  /// No description provided for @clockShowGrid.
  ///
  /// In zh, this message translates to:
  /// **'显示网格'**
  String get clockShowGrid;

  /// No description provided for @clockShowBands.
  ///
  /// In zh, this message translates to:
  /// **'显示波段条件'**
  String get clockShowBands;

  /// No description provided for @clockShowStats.
  ///
  /// In zh, this message translates to:
  /// **'显示收包统计'**
  String get clockShowStats;

  /// No description provided for @clockApply.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get clockApply;

  /// No description provided for @clockLayoutHamclock.
  ///
  /// In zh, this message translates to:
  /// **'HamClock 仪表盘'**
  String get clockLayoutHamclock;

  /// No description provided for @clockBoardMode.
  ///
  /// In zh, this message translates to:
  /// **'仪表盘模式'**
  String get clockBoardMode;

  /// No description provided for @clockBoardStandard.
  ///
  /// In zh, this message translates to:
  /// **'标准'**
  String get clockBoardStandard;

  /// No description provided for @clockBoardContest.
  ///
  /// In zh, this message translates to:
  /// **'竞赛'**
  String get clockBoardContest;

  /// No description provided for @clockBoardPropagation.
  ///
  /// In zh, this message translates to:
  /// **'传播'**
  String get clockBoardPropagation;

  /// No description provided for @viewOnAprsTv.
  ///
  /// In zh, this message translates to:
  /// **'在 APRS.tv 上查看'**
  String get viewOnAprsTv;

  /// No description provided for @viewOnOtherMaps.
  ///
  /// In zh, this message translates to:
  /// **'在其他地图上查看'**
  String get viewOnOtherMaps;

  /// No description provided for @mapGoogle.
  ///
  /// In zh, this message translates to:
  /// **'Google 地图'**
  String get mapGoogle;

  /// No description provided for @mapOsm.
  ///
  /// In zh, this message translates to:
  /// **'OpenStreetMap'**
  String get mapOsm;

  /// No description provided for @mapAmap.
  ///
  /// In zh, this message translates to:
  /// **'高德地图'**
  String get mapAmap;

  /// No description provided for @mapBaidu.
  ///
  /// In zh, this message translates to:
  /// **'百度地图'**
  String get mapBaidu;

  /// No description provided for @featureLight.
  ///
  /// In zh, this message translates to:
  /// **'轻便模式'**
  String get featureLight;

  /// No description provided for @featureLightDesc.
  ///
  /// In zh, this message translates to:
  /// **'地图常驻、页签更简；比标准模式少掉可拖拽面板、浮层与悬浮导航。'**
  String get featureLightDesc;

  /// No description provided for @featureLightBlocks.
  ///
  /// In zh, this message translates to:
  /// **'轻便模式下模块都关着，换回标准或经典模式再选。'**
  String get featureLightBlocks;

  /// No description provided for @mapTools.
  ///
  /// In zh, this message translates to:
  /// **'地图工具'**
  String get mapTools;

  /// No description provided for @trackGroup.
  ///
  /// In zh, this message translates to:
  /// **'跟踪组'**
  String get trackGroup;

  /// No description provided for @onAirShowFriends.
  ///
  /// In zh, this message translates to:
  /// **'显示 On-Air Friends'**
  String get onAirShowFriends;

  /// No description provided for @onAirShowFriendsHint.
  ///
  /// In zh, this message translates to:
  /// **'关闭后只隐藏地图上的 On-Air Friends 行，守听与发送设置不受影响。'**
  String get onAirShowFriendsHint;

  /// No description provided for @aprsStatusInterval.
  ///
  /// In zh, this message translates to:
  /// **'状态包上传间隔'**
  String get aprsStatusInterval;

  /// No description provided for @aprsStatusIntervalHint.
  ///
  /// In zh, this message translates to:
  /// **'0 = 连接后不再重复上传；连接时的注册状态包（版本号与平台）仍会发送。'**
  String get aprsStatusIntervalHint;

  /// No description provided for @stationSourceFilter.
  ///
  /// In zh, this message translates to:
  /// **'数据来源'**
  String get stationSourceFilter;

  /// No description provided for @stationTimeRange.
  ///
  /// In zh, this message translates to:
  /// **'时间范围'**
  String get stationTimeRange;

  /// No description provided for @boxProtocolTitle.
  ///
  /// In zh, this message translates to:
  /// **'BOX 协议文档'**
  String get boxProtocolTitle;

  /// No description provided for @boxProtocolHint.
  ///
  /// In zh, this message translates to:
  /// **'串口 / 蓝牙行协议：命令、配置键、事件与示例'**
  String get boxProtocolHint;

  /// No description provided for @boxProtocolOpen.
  ///
  /// In zh, this message translates to:
  /// **'打开协议文档'**
  String get boxProtocolOpen;

  /// No description provided for @propagationLayer.
  ///
  /// In zh, this message translates to:
  /// **'传播预测'**
  String get propagationLayer;

  /// No description provided for @propagationGrayline.
  ///
  /// In zh, this message translates to:
  /// **'灰线'**
  String get propagationGrayline;

  /// No description provided for @k10SetupChoose.
  ///
  /// In zh, this message translates to:
  /// **'想用电台做什么？'**
  String get k10SetupChoose;

  /// No description provided for @k10SetupAllFeatures.
  ///
  /// In zh, this message translates to:
  /// **'全功能 · 短信、中继与信标'**
  String get k10SetupAllFeatures;

  /// No description provided for @k10SetupFirstSteps.
  ///
  /// In zh, this message translates to:
  /// **'先开机身蓝牙并连接 K10 Pro，再让两台电台使用同一 APRS 频率。点「一键配置」，确认预览并等蓝牙回连。到消息页用对方完整呼号试发一条短信，再用链路拓扑查看收包、待发和回执。'**
  String get k10SetupFirstSteps;

  /// No description provided for @k10SetupHowItWorks.
  ///
  /// In zh, this message translates to:
  /// **'每项功能怎么用'**
  String get k10SetupHowItWorks;

  /// No description provided for @k10TopoReady.
  ///
  /// In zh, this message translates to:
  /// **'可用'**
  String get k10TopoReady;

  /// No description provided for @k10SetupAllFeaturesHint.
  ///
  /// In zh, this message translates to:
  /// **'手机收发电台短信、自动回复回执、数字中继和手动发送位置信标可同时使用。同频中继按现有路径规则转发。定时发信标和双向网关可另外开启。'**
  String get k10SetupAllFeaturesHint;

  /// No description provided for @k10SetupReceive.
  ///
  /// In zh, this message translates to:
  /// **'看附近台站'**
  String get k10SetupReceive;

  /// No description provided for @k10SetupMessages.
  ///
  /// In zh, this message translates to:
  /// **'用手机发电台短信'**
  String get k10SetupMessages;

  /// No description provided for @k10SetupRadioBeacon.
  ///
  /// In zh, this message translates to:
  /// **'让电台自动发位置'**
  String get k10SetupRadioBeacon;

  /// No description provided for @k10SetupAppBeacon.
  ///
  /// In zh, this message translates to:
  /// **'让 App 发位置'**
  String get k10SetupAppBeacon;

  /// No description provided for @k10SetupDigi.
  ///
  /// In zh, this message translates to:
  /// **'离线数字中继'**
  String get k10SetupDigi;

  /// No description provided for @k10SetupAck.
  ///
  /// In zh, this message translates to:
  /// **'自动给电台短信回执'**
  String get k10SetupAck;

  /// No description provided for @k10SetupReceiveGate.
  ///
  /// In zh, this message translates to:
  /// **'单向网关 · 电台到互联网'**
  String get k10SetupReceiveGate;

  /// No description provided for @k10SetupTwoWay.
  ///
  /// In zh, this message translates to:
  /// **'双向网关 · 含本地短信下行'**
  String get k10SetupTwoWay;

  /// No description provided for @k10SetupUsb.
  ///
  /// In zh, this message translates to:
  /// **'USB 写频和历史记录'**
  String get k10SetupUsb;

  /// No description provided for @k10SetupConfigure.
  ///
  /// In zh, this message translates to:
  /// **'一键配置'**
  String get k10SetupConfigure;

  /// No description provided for @k10SetupReview.
  ///
  /// In zh, this message translates to:
  /// **'确认配置变更'**
  String get k10SetupReview;

  /// No description provided for @k10SetupTakeover.
  ///
  /// In zh, this message translates to:
  /// **'中继和网关的共用射频来源将从 {source} 切换到 K10 Pro。'**
  String k10SetupTakeover(String source);

  /// No description provided for @k10SetupRestartHint.
  ///
  /// In zh, this message translates to:
  /// **'保存后会请求电台重启。请保持电台开机，等蓝牙重新连上并读回校验。'**
  String get k10SetupRestartHint;

  /// No description provided for @k10SetupNoWrite.
  ///
  /// In zh, this message translates to:
  /// **'这次只应用 App 配置，电台无需写入或重启。'**
  String get k10SetupNoWrite;

  /// No description provided for @k10SetupConnectionHint.
  ///
  /// In zh, this message translates to:
  /// **'打开电台蓝牙，关闭正在占用连接的原厂 App。点搜索并选中你的电台，名称以电台当前设置为准。'**
  String get k10SetupConnectionHint;

  /// No description provided for @k10SetupBluetoothPermission.
  ///
  /// In zh, this message translates to:
  /// **'请允许 APRSLocus 搜索和连接蓝牙设备。'**
  String get k10SetupBluetoothPermission;

  /// No description provided for @k10SetupNetworkHint.
  ///
  /// In zh, this message translates to:
  /// **'需要已验证的 APRS-IS 登录。请先在连接设置中填写服务器和登录信息，连接后等待验证。'**
  String get k10SetupNetworkHint;

  /// No description provided for @k10SetupWaiting.
  ///
  /// In zh, this message translates to:
  /// **'电台正在重启，等待蓝牙回连…'**
  String get k10SetupWaiting;

  /// No description provided for @k10SetupVerifying.
  ///
  /// In zh, this message translates to:
  /// **'重新读取电台，确认配置…'**
  String get k10SetupVerifying;

  /// No description provided for @k10SetupReconnectFailed.
  ///
  /// In zh, this message translates to:
  /// **'设置已写入，等待回连超时。电台回到主屏后请重新连接并读取确认。'**
  String get k10SetupReconnectFailed;

  /// No description provided for @k10SetupVerifyFailed.
  ///
  /// In zh, this message translates to:
  /// **'已请求电台重启，但未能确认设置。请确认蓝牙已连接，再点击「读取电台」。'**
  String get k10SetupVerifyFailed;

  /// No description provided for @k10SetupConsent.
  ///
  /// In zh, this message translates to:
  /// **'请先完成该模式需要的授权，再重新配置。'**
  String get k10SetupConsent;

  /// No description provided for @k10SetupIdentity.
  ///
  /// In zh, this message translates to:
  /// **'电台呼号和 SSID'**
  String get k10SetupIdentity;

  /// No description provided for @k10SetupIdentityHint.
  ///
  /// In zh, this message translates to:
  /// **'留空沿用电台已保存的值。填写时，呼号和 SSID 分开，SSID 为 0 至 15。'**
  String get k10SetupIdentityHint;

  /// No description provided for @k10SetupUseStoredFix.
  ///
  /// In zh, this message translates to:
  /// **'使用电台已保存的固定位置'**
  String get k10SetupUseStoredFix;

  /// No description provided for @k10SetupApplied.
  ///
  /// In zh, this message translates to:
  /// **'配置已应用。可在链路拓扑查看连接和收发计数。'**
  String get k10SetupApplied;

  /// No description provided for @k10SetupLive.
  ///
  /// In zh, this message translates to:
  /// **'当前配置的路线'**
  String get k10SetupLive;

  /// No description provided for @k10SetupPreview.
  ///
  /// In zh, this message translates to:
  /// **'路线预览'**
  String get k10SetupPreview;

  /// No description provided for @k10SetupManual.
  ///
  /// In zh, this message translates to:
  /// **'只在手动点击时发送'**
  String get k10SetupManual;

  /// No description provided for @k10SetupSendBeacon.
  ///
  /// In zh, this message translates to:
  /// **'发一次位置信标'**
  String get k10SetupSendBeacon;

  /// No description provided for @k10SetupAppBeaconHint.
  ///
  /// In zh, this message translates to:
  /// **'用 App 当前定位经蓝牙让电台发射。可手动发一次，也可以开启 App 定时。配置会关闭电台自己的定时信标。'**
  String get k10SetupAppBeaconHint;

  /// No description provided for @k10SetupDigiHint.
  ///
  /// In zh, this message translates to:
  /// **'在同一 APRS 频率转发符合中继规则的报文。发送台使用 WIDE1-1 等可中继路径，App 和电台保持蓝牙连接。'**
  String get k10SetupDigiHint;

  /// No description provided for @k10SetupAckHint.
  ///
  /// In zh, this message translates to:
  /// **'有编号的短信发到电台的完整呼号时，App 让电台回 ACK。配置会关闭电台自带的自动回复。'**
  String get k10SetupAckHint;

  /// No description provided for @k10SetupReceiveGateHint.
  ///
  /// In zh, this message translates to:
  /// **'通过已验证的 APRS-IS 连接上传电台收到的合规报文。网关不会从互联网向电台下发。'**
  String get k10SetupReceiveGateHint;

  /// No description provided for @k10SetupTwoWayHint.
  ///
  /// In zh, this message translates to:
  /// **'上传合规射频报文，只把符合现有网关规则的互联网短信发给近期在本地听到的台站。'**
  String get k10SetupTwoWayHint;

  /// No description provided for @k10SetupReplacesRoles.
  ///
  /// In zh, this message translates to:
  /// **'应用后会结束之前由 K10 Pro 承担的 App 短信、信标、中继或网关任务，并恢复它临时接管的 App 路线。'**
  String get k10SetupReplacesRoles;

  /// No description provided for @k10SetupGateShared.
  ///
  /// In zh, this message translates to:
  /// **'其他已连接的射频设备也可沿用项目的上行网关规则。'**
  String get k10SetupGateShared;
  /// No description provided for @gpsDebug.
  ///
  /// In zh, this message translates to:
  /// **'GPS 调试'**
  String get gpsDebug;

  /// No description provided for @gpsDebugDesc.
  ///
  /// In zh, this message translates to:
  /// **'记录原始定位与筛选过程，排查定位漂移、无定位等问题'**
  String get gpsDebugDesc;

  /// No description provided for @gpsDebugRecord.
  ///
  /// In zh, this message translates to:
  /// **'记录详细数据'**
  String get gpsDebugRecord;

  /// No description provided for @gpsDebugHint.
  ///
  /// In zh, this message translates to:
  /// **'开启后记录每条原始定位、状态变化，以及粗定位、跳变、静止判定结果；最多保留 2000 条，仅本次运行有效，可复制导出。'**
  String get gpsDebugHint;

  /// No description provided for @gpsDebugOpen.
  ///
  /// In zh, this message translates to:
  /// **'打开 GPS 调试记录'**
  String get gpsDebugOpen;

  /// No description provided for @gpsDebugTitle.
  ///
  /// In zh, this message translates to:
  /// **'GPS 调试记录'**
  String get gpsDebugTitle;

  /// No description provided for @gpsDebugLive.
  ///
  /// In zh, this message translates to:
  /// **'当前定位状态'**
  String get gpsDebugLive;

  /// No description provided for @gpsDebugService.
  ///
  /// In zh, this message translates to:
  /// **'定位服务'**
  String get gpsDebugService;

  /// No description provided for @gpsDebugRunning.
  ///
  /// In zh, this message translates to:
  /// **'运行中'**
  String get gpsDebugRunning;

  /// No description provided for @gpsDebugStopped.
  ///
  /// In zh, this message translates to:
  /// **'未运行'**
  String get gpsDebugStopped;

  /// No description provided for @gpsDebugCounts.
  ///
  /// In zh, this message translates to:
  /// **'原始 {raw} · 采用 {accepted} · 忽略 {ignored} · 轨迹 {track}'**
  String gpsDebugCounts(String raw, String accepted, String ignored, String track);

  /// No description provided for @gpsDebugEmpty.
  ///
  /// In zh, this message translates to:
  /// **'暂无记录。打开上方开关并等待定位，或切换前后台、检查定位服务后重试。'**
  String get gpsDebugEmpty;

  /// No description provided for @gpsDebugOff.
  ///
  /// In zh, this message translates to:
  /// **'记录已关闭；打开上方开关后开始记录。'**
  String get gpsDebugOff;

  /// No description provided for @gpsDebugCheck.
  ///
  /// In zh, this message translates to:
  /// **'检查定位服务'**
  String get gpsDebugCheck;

  /// No description provided for @gpsDebugPrivacy.
  ///
  /// In zh, this message translates to:
  /// **'仅记录在本机内存，不会上传，也不写入数据库；关闭开关后停止记录，清空记录或退出应用后清除。记录包含经纬度、精度、速度、卫星数等，复制或分享前请确认接收方。'**
  String get gpsDebugPrivacy;

  /// No description provided for @beaconIncludePressure.
  ///
  /// In zh, this message translates to:
  /// **'气压'**
  String get beaconIncludePressure;

  /// No description provided for @beaconPressureHint.
  ///
  /// In zh, this message translates to:
  /// **'安卓气压计读数（hPa）。开启后信标备注追加 BARO=1013.2hPa；没有气压计或还没读到就不发。'**
  String get beaconPressureHint;

  /// No description provided for @themePresetNewYear.
  ///
  /// In zh, this message translates to:
  /// **'新年'**
  String get themePresetNewYear;

  /// No description provided for @propSectionTitle.
  ///
  /// In zh, this message translates to:
  /// **'附加图层'**
  String get propSectionTitle;

  /// No description provided for @propVhfLayer.
  ///
  /// In zh, this message translates to:
  /// **'VHF/UHF 传播'**
  String get propVhfLayer;

  /// No description provided for @propHfLayer.
  ///
  /// In zh, this message translates to:
  /// **'HF 灰线'**
  String get propHfLayer;

  /// No description provided for @propModeRx.
  ///
  /// In zh, this message translates to:
  /// **'RX 接收'**
  String get propModeRx;

  /// No description provided for @propModeTx.
  ///
  /// In zh, this message translates to:
  /// **'TX 发射'**
  String get propModeTx;

  /// No description provided for @propLegendRxTitle.
  ///
  /// In zh, this message translates to:
  /// **'所需远端功率'**
  String get propLegendRxTitle;

  /// No description provided for @propLegendTxTitle.
  ///
  /// In zh, this message translates to:
  /// **'接收信号裕量'**
  String get propLegendTxTitle;

  /// No description provided for @propLegendHfTitle.
  ///
  /// In zh, this message translates to:
  /// **'HF 传播'**
  String get propLegendHfTitle;

  /// No description provided for @propConfigTitle.
  ///
  /// In zh, this message translates to:
  /// **'传播参数'**
  String get propConfigTitle;

  /// No description provided for @propTxPower.
  ///
  /// In zh, this message translates to:
  /// **'发射功率'**
  String get propTxPower;

  /// No description provided for @propRxTiers.
  ///
  /// In zh, this message translates to:
  /// **'RX 功率档位 (W)'**
  String get propRxTiers;

  /// No description provided for @propTabBasic.
  String get propTabBasic;

  /// No description provided for @propTabAdvanced.
  String get propTabAdvanced;

  /// No description provided for @propFrequency.
  ///
  /// In zh, this message translates to:
  /// **'频率 (MHz)'**
  String get propFrequency;

  /// No description provided for @propTxHeight.
  ///
  /// In zh, this message translates to:
  /// **'本台天线高 (m)'**
  String get propTxHeight;

  /// No description provided for @propRxHeight.
  ///
  /// In zh, this message translates to:
  /// **'对端天线高 (m)'**
  String get propRxHeight;

  /// No description provided for @propTxGain.
  ///
  /// In zh, this message translates to:
  /// **'本台增益 (dBi)'**
  String get propTxGain;

  /// No description provided for @propRxGain.
  ///
  /// In zh, this message translates to:
  /// **'对端增益 (dBi)'**
  String get propRxGain;

  /// No description provided for @propCableLoss.
  ///
  /// In zh, this message translates to:
  /// **'馈线损耗 (dB)'**
  String get propCableLoss;

  /// No description provided for @propRxSensitivity.
  ///
  /// In zh, this message translates to:
  /// **'接收灵敏度 (dBm)'**
  String get propRxSensitivity;

  /// No description provided for @propNoiseEnv.
  ///
  /// In zh, this message translates to:
  /// **'环境底噪'**
  String get propNoiseEnv;

  /// No description provided for @propNoiseQuietRural.
  ///
  /// In zh, this message translates to:
  /// **'极静乡村'**
  String get propNoiseQuietRural;

  /// No description provided for @propNoiseRural.
  ///
  /// In zh, this message translates to:
  /// **'乡村'**
  String get propNoiseRural;

  /// No description provided for @propNoiseSuburban.
  ///
  /// In zh, this message translates to:
  /// **'郊区'**
  String get propNoiseSuburban;

  /// No description provided for @propNoiseUrban.
  ///
  /// In zh, this message translates to:
  /// **'城市'**
  String get propNoiseUrban;

  /// No description provided for @propRadius.
  ///
  /// In zh, this message translates to:
  /// **'预测半径'**
  String get propRadius;

  /// No description provided for @propOpacity.
  ///
  /// In zh, this message translates to:
  /// **'透明度'**
  String get propOpacity;

  /// No description provided for @propPalette.
  ///
  /// In zh, this message translates to:
  /// **'色带'**
  String get propPalette;

  /// No description provided for @propPaletteStandard.
  ///
  /// In zh, this message translates to:
  /// **'标准'**
  String get propPaletteStandard;

  /// No description provided for @propPaletteColorblind.
  ///
  /// In zh, this message translates to:
  /// **'色盲友好'**
  String get propPaletteColorblind;

  /// No description provided for @propResetDefaults.
  ///
  /// In zh, this message translates to:
  /// **'恢复默认'**
  String get propResetDefaults;

  /// No description provided for @propTropoSub.
  ///
  /// In zh, this message translates to:
  /// **'次折射'**
  String get propTropoSub;

  /// No description provided for @propTropoStd.
  ///
  /// In zh, this message translates to:
  /// **'标准大气'**
  String get propTropoStd;

  /// No description provided for @propTropoSuper.
  ///
  /// In zh, this message translates to:
  /// **'超折射'**
  String get propTropoSuper;

  /// No description provided for @propTropoDuct.
  ///
  /// In zh, this message translates to:
  /// **'大气波导'**
  String get propTropoDuct;

  /// No description provided for @propWeatherStdHint.
  ///
  /// In zh, this message translates to:
  /// **'无气象，按标准大气'**
  String get propWeatherStdHint;

  /// No description provided for @propErrDemOffline.
  ///
  /// In zh, this message translates to:
  /// **'离线无高程瓦片'**
  String get propErrDemOffline;

  /// No description provided for @propErrDemLoad.
  ///
  /// In zh, this message translates to:
  /// **'高程加载失败'**
  String get propErrDemLoad;

  /// No description provided for @propRetry.
  ///
  /// In zh, this message translates to:
  /// **'重试'**
  String get propRetry;

  /// No description provided for @propInspectLoss.
  ///
  /// In zh, this message translates to:
  /// **'损耗'**
  String get propInspectLoss;

  /// No description provided for @propInspectRx.
  ///
  /// In zh, this message translates to:
  /// **'电平'**
  String get propInspectRx;

  /// No description provided for @propInspectReqTx.
  ///
  /// In zh, this message translates to:
  /// **'需对端'**
  String get propInspectReqTx;

  /// No description provided for @propApply.
  ///
  /// In zh, this message translates to:
  /// **'应用'**
  String get propApply;

  /// No description provided for @propAntennaLength.
  ///
  /// In en, this message translates to:
  /// **'Antenna length (cm)'**
  String get propAntennaLength;

  /// No description provided for @propStationElevation.
  ///
  /// In en, this message translates to:
  /// **'Station elevation (m ASL)'**
  String get propStationElevation;

  /// No description provided for @propAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get propAuto;

  /// No description provided for @propElevSourceGps.
  ///
  /// In en, this message translates to:
  /// **'GPS'**
  String get propElevSourceGps;

  /// No description provided for @propElevSourceDem.
  ///
  /// In en, this message translates to:
  /// **'DEM'**
  String get propElevSourceDem;

  /// No description provided for @propInvalidRange.
  ///
  /// In zh, this message translates to:
  /// **'数值超出范围'**
  String get propInvalidRange;

  /// No description provided for @propInvalidTiers.
  ///
  /// In zh, this message translates to:
  /// **'档位须严格递增'**
  String get propInvalidTiers;

}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'id', 'ja', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'id':
      return AppLocalizationsId();
    case 'ja':
      return AppLocalizationsJa();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
