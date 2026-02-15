import 'package:flow/config.dart';
import 'package:flow/screen/mobile/home.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/user_service.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/profile.dart';
import 'package:flow/widget/menus/common/main_header_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AppHeader extends StatefulWidget {
  final double screenWidth;
  final Function(int) onChangedMenu;
  const AppHeader({
    super.key,
    required this.screenWidth,
    required this.onChangedMenu,
  });

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> {
  @override
  Widget build(BuildContext context) {
    return MainHeaderStyle(
      row: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          leftHeader(),
          //     if (widget.screenWidth < 450)
          //       MIcon(
          //         icon: Icons.more_horiz_rounded,
          //         ontap: () {              widget.onChangedMenu(4);
          // },
          //       ),
          centerHeader(),
          logo(),
        ],
      ),
    );
  }

  Widget logo() {
    return InkWell(
      onTap: () {
        Get.to(() => HomeScreen());
      },
      borderRadius: BorderRadius.circular(mSradius),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: const EdgeInsets.all(4.0),
          child: Image.asset("assets/images/logo.png", height: 30, width: 30),
        ),
      ),
    );
  }

  // search and create button
  Widget centerHeader() {
    return Row(
      children: [
        SizedBox(
          height: 32,
          child: MBtn(
            text: "افزودن",
            onprossed: () {
              widget.onChangedMenu(1);
            },
            radius: mSradius,
            fontSize: 16,
          ),
        ),
        // SizedBox(width: 6),
        // MIcon(
        //   icon: Icons.search,
        //   ontap: () {
        //     Get.to(() => SearchScreen());
        //   },
        // ),
      ],
    );
  }

  // activity , guide , account
  Widget leftHeader() {
    String name = UserService().currentUser!.name.split("")[0];
    return Row(
      children: [
        
        InkWell(
          borderRadius: BorderRadius.circular(8),
          hoverColor: ThemeHelper.hover(context),
          onTap: () {
            widget.onChangedMenu(5);
          },
          child: Profile(name: name,size: 26,)
        ),
        // SizedBox(width: 6),
        // MIcon(
        //   icon: Icons.notifications_none,
        //   ontap: () {
        //     widget.onChangedMenu(6);
        //   },
        // ),
        // MIcon(
        //   icon: Icons.help_outline_outlined,
        //   ontap: () {
        //     widget.onChangedMenu(7);
        //   },
        // ),
      ],
    );
  }
}
