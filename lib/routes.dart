import 'package:get/get.dart';
import 'package:flutter_application_2/pages/login_page.dart';
import 'package:flutter_application_2/pages/mainmenu.dart';

class Routes {
  static const String login = '/login';
  static const String mainMenu = '/mainmenu';

  // Backwards compatibility alias
  static const String loginClone = '/login';
  static const String mainMenuPages = '/mainmenu';

  static final myPages = [
    GetPage(name: login, page: () => LoginPage()),
    GetPage(name: mainMenu, page: () => MainMenuPage()),
  ];
}
