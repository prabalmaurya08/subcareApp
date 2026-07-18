import 'package:get/get.dart';
import 'package:subcare/views/home_screen.dart';
import 'package:subcare/views/payment/payment_screen.dart';

import '../views/auth/splash_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages(_);

  static const INITIAL = Routes.SPLASH;

  static final routes = [
    GetPage(
      name: Routes.SPLASH,
      page: () => const SplashView(),
      transition: Transition.fade,
    ),

    GetPage(name: Routes.MAINSCREEN, page: () => HomeScreen()),
   
  ];
}
