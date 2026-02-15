import 'package:flow/service/auth.dart';
import 'package:flow/theme/theme.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/user_service.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/text_button.dart';
import 'package:flow/widget/menus/team_and_home_screen/theme_menu.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainAccountMenu extends StatefulWidget {
  final Function(int) onChanged;
  final Function(int) onChangedTheme;
  final double screenWidth;
  const MainAccountMenu({
    super.key,
    required this.onChanged,
    required this.onChangedTheme,
    required this.screenWidth,
  });

  @override
  State<MainAccountMenu> createState() => _MainAccountMenuState();
}

class _MainAccountMenuState extends State<MainAccountMenu> {
  int themeMenu = 0;
  final user = UserService().currentUser;
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        StyleMenu(
          mainAxisAlignment: MainAxisAlignment.start,
          dynamicHeight: true,
          hpadding: 0.0,
          column: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(height: 20),
                _buildText("حساب کاربری"),
                _buildProfile(user!.name, user!.email),
                // MTextBtn(onprossed: () {}, text: "تغییر حساب"),
                // MTextBtn(
                //   onprossed: () {},
                //   text: "مدیریت حساب",
                //   afterIcon: Icons.open_in_new_rounded,
                // ),
                // _buildLine(),
                _buildLine(),
                MTextBtn(
                  onprossed: () {
                    setState(() => widget.onChanged(8));
                  },
                  text: "افزودن تیم",
                  beforeIcon: Icons.group_outlined,
                ),MTextBtn(
                  onprossed: () {
                    setState(() => widget.onChanged(2));
                  },
                  text: "افزودن تخته",
                  beforeIcon: Icons.dashboard_customize_rounded,
                ),
                _buildLine(),
                MTextBtn(
                  onprossed: () {
                    setState(() => themeMenu = 1);
                  },
                  text: "تم",
                  afterIcon: Icons.arrow_forward_ios_rounded,
                ),
                _buildLine(),

                MTextBtn(
                  onprossed: () async {
                    await Auth.logout();
                  },
                  text: "خروج از حساب",
                ),
              ],
            ),
          ),
        ),
        if (themeMenu != 0)
          GestureDetector(
            onTap: () => setState(() => themeMenu = 0),
            child: Container(color: Colors.black12),
          ),
        if (themeMenu == 1) _buildThemeMenu(),
      ],
    );
  }

  Widget _buildText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: MText(text: text, fontSize: 14),
    );
  }

  Widget _buildProfile(String name, gmail) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 11),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green,
              ),
              child: Center(
                child: MText(
                  text: name.split("")[0].toUpperCase(),
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MText(text: name),
                MText(text: gmail, fontSize: 13, fontWeight: FontWeight.w300),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLine() {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      width: double.infinity,
      height: 1,
      color: ThemeHelper.border(context),
    );
  }

  //background menu
  Widget _buildThemeMenu() {
    return CheckboxGroupWithImages(
      screenWidth: widget.screenWidth,
      items: [
        CheckboxItem(
          value: "ligth",
          text: "روشن",
          imageAsset: "images/light.jpg",
        ),
        CheckboxItem(
          value: "dark",
          text: "تاریک",
          imageAsset: "images/dark.jpg",
        ),
        CheckboxItem(
          value: "system",
          text: "سیستم",
          imageAsset: "images/system.jpg",
        ),
      ],
      onSelectionChanged: (value) {
        final controller = Get.find<ThemeController>();
        widget.onChangedTheme(1);
        setState(() {
          switch (value) {
            case 0:
              controller.setThemeMode(ThemeMode.light);
              break;
            case 1:
              controller.setThemeMode(ThemeMode.dark);
              break;
            case 2:
              controller.setThemeMode(ThemeMode.system);
              break;
          }
        });
      },
    );
  }
}
