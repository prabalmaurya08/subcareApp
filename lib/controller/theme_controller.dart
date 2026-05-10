import 'package:flutter/material.dart';
import 'package:get/get.dart';

enum AppThemeMode { light, dark, system }

class ThemeController extends GetxController {
  var themeMode = AppThemeMode.system.obs;

  void changeTheme(AppThemeMode mode) {
    themeMode.value = mode;

    switch (mode) {
      case AppThemeMode.light:
        Get.changeThemeMode(ThemeMode.light);
        break;

      case AppThemeMode.dark:
        Get.changeThemeMode(ThemeMode.dark);
        break;

      case AppThemeMode.system:
        Get.changeThemeMode(ThemeMode.system);
        break;
    }
  }
}