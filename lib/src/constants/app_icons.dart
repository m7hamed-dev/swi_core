import 'package:flutter/widgets.dart';
import 'package:iconsax/iconsax.dart';

/// Every icon the app and the dashboard draw, named for what it means rather
/// than what it looks like.
///
/// One set, Iconsax (`iconsax` 0.0.8), in one style: linear. The package's
/// numbered variants (`home1` to `home5`) are its other styles, and several of
/// their glyphs are drawn incomplete, so they are not used: an active item is
/// told apart by its colour and its background, not by a filled icon.
///
/// The call sites say `AppIcons.warehouse`, so changing an icon, or the set,
/// is a change to this file alone. Iconsax's own names are an implementation
/// detail and are not used anywhere else, nor are Material's `Icons`.
///
/// Never map `Iconsax.call_minus4`: the package defines it at codepoint 0,
/// which stops the release build's icon tree shaking.
///
/// Not here: the bare tick, which Iconsax lacks and `AppCheckMark` draws;
/// the logo, the language flags and the empty-state illustrations,
/// which stay as SVG assets in the apps' `AppAssets`.
class AppIcons {
  const AppIcons._();

  static const String _family = 'iconsax';
  static const String _package = 'iconsax';

  //! Navigation and arrows
  /// Chevrons and arrows that point "forward" or "back" flip with the text
  /// direction, as Material's did; Iconsax's own constants do not, so these
  /// four are declared here by codepoint. The codepoints are the glyphs as
  /// drawn: in this package a few names sit one glyph off their picture
  /// (`arrow_right` draws a chevron in a square), so every icon in this file
  /// was picked by looking at it.
  static const IconData chevronRight = IconData(0xe936, fontFamily: _family, fontPackage: _package, matchTextDirection: true);
  static const IconData chevronLeft = IconData(0xe931, fontFamily: _family, fontPackage: _package, matchTextDirection: true);
  static const IconData back = IconData(0xe92f, fontFamily: _family, fontPackage: _package, matchTextDirection: true);
  static const IconData forward = IconData(0xe934, fontFamily: _family, fontPackage: _package, matchTextDirection: true);
  static const IconData chevronDown = Iconsax.arrow_down_1;
  static const IconData chevronUp = Iconsax.arrow_up_2;
  static const IconData arrowDown = Iconsax.arrow_down;
  static const IconData arrowUp = Iconsax.arrow_up_3;
  static const IconData arrowLeft = Iconsax.arrow_left;
  static const IconData arrowRight = Iconsax.arrow_right_1;
  static const IconData collapseLeft = Iconsax.sidebar_left;
  static const IconData collapseRight = Iconsax.sidebar_right;
  static const IconData menu = Iconsax.menu_1;
  static const IconData homePage = Iconsax.home;
  static const IconData dashboard = Iconsax.element_4;
  static const IconData navigation = Iconsax.gps;
  static const IconData myLocation = Iconsax.gps;
  static const IconData routing = Iconsax.routing;
  static const IconData openExternal = Iconsax.export_3;
  static const IconData maximize = Iconsax.maximize_4;

  //! Entities
  static const IconData refrigerator = Iconsax.driver;
  static const IconData store = Iconsax.shop;
  static const IconData pointOfSale = Iconsax.shop_add;
  static const IconData warehouse = Iconsax.buildings;
  static const IconData region = Iconsax.map;
  static const IconData marker = Iconsax.location;
  static const IconData locationOff = Iconsax.location_slash;
  static const IconData mapAdd = Iconsax.location_add;
  static const IconData box = Iconsax.box;
  static const IconData product = Iconsax.bag_2;
  static const IconData unit = Iconsax.ruler;
  static const IconData category = Iconsax.category;
  static const IconData type = Iconsax.tag;
  static const IconData status = Iconsax.colorfilter;
  static const IconData maintenance = Iconsax.cpu_setting;
  static const IconData note = Iconsax.note_text;
  static const IconData comment = Iconsax.message_text;
  static const IconData id = Iconsax.personalcard;
  static const IconData job = Iconsax.briefcase;
  static const IconData number = Iconsax.hashtag;
  static const IconData flag = Iconsax.flag;
  static const IconData receipt = Iconsax.receipt_text;
  static const IconData award = Iconsax.cup;

  //! People
  static const IconData user = Iconsax.user;
  static const IconData users = Iconsax.profile_2user;
  static const IconData employee = Iconsax.user;
  static const IconData customer = Iconsax.profile_circle;
  static const IconData userCircle = Iconsax.profile_circle;
  static const IconData userProfile = Iconsax.profile_circle;
  static const IconData manager = Iconsax.security_user;
  static const IconData representative = Iconsax.user_tag;

  //! Operations
  static const IconData operations = Iconsax.task_square;
  static const IconData visit = Iconsax.location_tick;
  static const IconData feed = Iconsax.box_add;
  static const IconData lost = Iconsax.box_remove;
  static const IconData withdraw = Iconsax.receive_square;
  static const IconData move = Iconsax.arrow_swap_horizontal;
  static const IconData transfer = Iconsax.arrow_swap;
  static const IconData other = Iconsax.more_square;
  static const IconData more = Iconsax.more;
  static const IconData moreVertical = Iconsax.more;

  //! Actions
  static const IconData edit = Iconsax.edit;
  static const IconData trash = Iconsax.trash;
  static const IconData trashTow = Iconsax.trash;
  static const IconData add = Iconsax.add;
  static const IconData minus = Iconsax.minus;
  static const IconData close = Iconsax.close_circle;
  static const IconData search = Iconsax.search_normal_1;
  static const IconData searchEmpty = Iconsax.search_status;
  static const IconData emptyBox = Iconsax.box_search;
  static const IconData filter = Iconsax.filter;
  static const IconData filterOff = Iconsax.filter_remove;
  static const IconData filterActive = Iconsax.filter_search;
  static const IconData sort = Iconsax.sort;
  static const IconData refresh = Iconsax.refresh;
  static const IconData rotateLeft = Iconsax.rotate_left;
  static const IconData share = Iconsax.share;
  static const IconData export = Iconsax.export;
  static const IconData print = Iconsax.printer;
  static const IconData link = Iconsax.link;
  static const IconData copy = Iconsax.copy;
  static const IconData login = Iconsax.login;
  static const IconData logout = Iconsax.logout;

  //! Files
  static const IconData file = Iconsax.document;
  static const IconData filePlus = Iconsax.document_upload;
  static const IconData pdf = Iconsax.document_text;
  static const IconData csv = Iconsax.clipboard_text;
  static const IconData excel = Iconsax.document;
  static const IconData sheet = Iconsax.document_normal;
  static const IconData image = Iconsax.gallery;
  static const IconData imageAdd = Iconsax.gallery_add;
  static const IconData imageOff = Iconsax.gallery_slash;
  static const IconData attach = Iconsax.paperclip_2;
  static const IconData folder = Iconsax.folder_open;
  static const IconData folderEmpty = Iconsax.folder_cross;

  //! Forms and fields
  static const IconData calendar = Iconsax.calendar;
  static const IconData date = Iconsax.calendar;
  static const IconData dateDone = Iconsax.calendar_tick;
  static const IconData time = Iconsax.clock;
  static const IconData email = Iconsax.sms;
  static const IconData phone = Iconsax.call;
  static const IconData key = Iconsax.key;
  static const IconData lock = Iconsax.lock;
  static const IconData eye = Iconsax.eye;
  static const IconData eyeSlash = Iconsax.eye_slash;
  static const IconData money = Iconsax.money_recive;
  static const IconData wallet = Iconsax.wallet_2;
  static const IconData text = Iconsax.text;
  static const IconData keyboard = Iconsax.keyboard;
  static const IconData language = Iconsax.translate;
  static const IconData checkboxOn = Iconsax.tick_square;
  static const IconData checkboxOff = Iconsax.stop;
  static const IconData radioOn = Iconsax.record_circle;
  static const IconData radioOff = Iconsax.record;

  //! Status and feedback
  static const IconData checkCircle = Iconsax.tick_circle;
  static const IconData circle = Iconsax.record;
  static const IconData warning = Iconsax.danger;
  static const IconData error = Iconsax.information;
  static const IconData info = Iconsax.info_circle;
  static const IconData offline = Iconsax.cloud_cross;
  static const IconData pending = Iconsax.timer_1;
  static const IconData pause = Iconsax.pause;
  static const IconData switchOn = Iconsax.toggle_on_circle;
  static const IconData switchOff = Iconsax.toggle_off_circle;
  static const IconData activity = Iconsax.activity;

  //! Charts
  static const IconData chartBar = Iconsax.chart;
  static const IconData chartPie = Iconsax.graph;
  static const IconData chartLine = Iconsax.trend_up;
  static const IconData insights = Iconsax.status_up;

  //! System
  static const IconData settings = Iconsax.setting_2;
  static const IconData settingsOperations = Iconsax.setting_4;
  static const IconData report = Iconsax.chart_square;
  static const IconData notification = Iconsax.notification;
  static const IconData notificationActive = Iconsax.notification_bing;
  static const IconData lightMode = Iconsax.sun_1;
  static const IconData darkMode = Iconsax.moon;
  static const IconData gridView = Iconsax.element_3;
  static const IconData listView = Iconsax.row_vertical;
  static const IconData delivery = Iconsax.truck_fast;
}
