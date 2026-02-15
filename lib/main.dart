import 'package:flow/screen/mobile/board.dart';
import 'package:flow/theme/theme.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/light_color.dart';
import 'package:flow/utils/hive_controller.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/message_controller.dart';
import 'package:flow/utils/message_hive_controller.dart';
import 'package:flow/utils/user_service.dart';
import 'package:flow/widget/common/circle_loading.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flow/service/auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize UserService
  await UserService.init();
  await UserService().loadUser();

  // Initialize HiveController (it's a Future)
  await HiveController().init();
  await MessageHiveController().init();

  // Initialize GetX Controllers
  // Get.put(HiveController.instance);
  Get.put(MainController());
  Get.put(MessageController());

  if (kIsWeb) {
    print('🌍 حالت: وب');
  } else {
    print('📱 حالت: موبایل');
  }
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeController themeController = Get.put(ThemeController());

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      getPages: [
        // ... مسیرهای دیگه
        GetPage(
          name: '/BoardScreen',
          page: () => BoardScreen(
            board: Get.arguments, // دریافت از arguments
          ),
        ),
      ],
      theme: _buildLightTheme(),
      darkTheme: _buildDarkTheme(),
      themeMode: themeController.themeMode.value,
      home: FutureBuilder(
        future: Auth.isLogin(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return snapshot.data!;
          }
          return MLoading();
        },
      ),
    );
  }

  ThemeData _buildLightTheme() {
    return ThemeData(
      scaffoldBackgroundColor: lightColors.mainBackground,
      // سایر تنظیمات تم روشن
    );
  }

  ThemeData _buildDarkTheme() {
    return ThemeData(
      scaffoldBackgroundColor: darkColors.mainBackground,
      // سایر تنظیمات تم تاریک
    );
  }
}
