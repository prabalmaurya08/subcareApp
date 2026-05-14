import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'controller/theme_controller.dart';
import 'core/app_pages.dart';
import 'core/app_theme.dart';

void main()async {
  WidgetsFlutterBinding.ensureInitialized();
  await MobileAds.instance.initialize();

// final configuration = RequestConfiguration(
//   testDeviceIds: ['815A0CF712B1B272C50C77FCC9FCE02B'],
// );

// MobileAds.instance.updateRequestConfiguration(configuration);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  Get.put(ThemeController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(
          () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
       
        themeMode: themeController.themeMode.value == AppThemeMode.light
            ? ThemeMode.light
            : themeController.themeMode.value == AppThemeMode.dark
            ? ThemeMode.dark
            : ThemeMode.system,
        initialRoute: AppPages.INITIAL,
        getPages: AppPages.routes,
      ),
    );
  }
}


