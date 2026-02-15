import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/board_observer.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/common/app_header.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/home_screen/starred_boards_ui.dart';
import 'package:flow/widget/home_screen/team_ui.dart';
import 'package:flow/model/team.dart';
import 'package:flow/widget/common/circle_loading.dart';
import 'package:flow/widget/menus/team_and_home_screen/manager_menu.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int showMenu = 0;
  int mainDevshow = 0;
  TeamModel? teamSelected;
  int refreshKey = 0;
  int starredRefreshKey = 0;

  final MainController mainController = Get.find<MainController>();

  @override
  void initState() {
    super.initState();

    // تنظیم callback برای تغییرات ستاره‌دار
    BoardsObserver().setStarCallback(() {
      if (mounted) {
        setState(() {
          refreshKey++;
          starredRefreshKey++;
        });
      }
    });

    // اگر داده‌ای نداریم، بارگذاری کن
    _checkAndLoadData();
  }

  Future<void> _checkAndLoadData() async {
    try {
      if (mainController.teams.isEmpty && !mainController.isLoading.value) {
        // این متد باید در MainController تعریف شود
        mainController.refreshData();
      }
    } catch (e) {
      print('Error checking data: $e');
    }
  }

  @override
  void dispose() {
    // تمیزکاری
    BoardsObserver().clearStarCallback();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = widthContext(context);
    double screenHeight = heightContext(context);

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Obx(() {
        // استفاده از isLoading از MainController
        if (mainController.isLoading.value && mainController.teams.isEmpty) {
          return Center(child: MLoading());
        }

        return Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AppHeader(
                  screenWidth: screenWidth,
                  onChangedMenu: (p0) => setState(() {
                    showMenu = p0;
                  }),
                ),
                Expanded(child: _buildMainContent(screenWidth)),
              ],
            ),
            Positioned.fill(
              child: ManagerMenu(
                teamSelected: teamSelected,
                showMenu: showMenu,
                screenWidth: screenWidth,
                screenHeight: screenHeight,
                // ✅ تغییر: دسترسی مستقیم به تیم‌ها
                teams: mainController.teams,
                onMenuChanged: (value) => setState(() {
                  showMenu = value;
                }),
                onThemeChanged: (p) => setState(() {}),
              ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMainContent(double screenWidth) {
    double mainhPaddeing = screenWidth >= 820 ? 48 : 24;

    double widthboard() {
      final double minBoardWidth = 150;
      final double maxBoardWidth = 350;
      final double gapPerColumn = 12;

      double availableWidth = screenWidth - (mainhPaddeing * 2);

      // محاسبه تعداد ستون‌ها
      int calculateColumns() {
        if (availableWidth <= 340) return 1;
        if (availableWidth <= 600) return 2;
        if (availableWidth <= 820) return 3;
        if (availableWidth <= 1100) return 4;
        return 5;
      }

      final columns = calculateColumns();
      double totalGapWidth = columns * gapPerColumn;
      double boardWidth = (availableWidth - totalGapWidth) / columns;

      return boardWidth.clamp(minBoardWidth, maxBoardWidth);
    }

    return Obx(() {
      // ✅ دسترسی مستقیم به تیم‌ها
      final teams = mainController.teams;

      // ✅ نیاز داریم این متد را در MainController اضافه کنیم
      final allStarredBoards = mainController.getAllStarredBoards();

      if (teams.isEmpty) {
        return Center(child: MText(text: "تیمی وجود ندارد"));
      }

      return MScrollBar(
        alwaysVisible: true,
        showArrowButtons: false,
        showOnMobile: false,
        axis: Axis.vertical,
        verticalThickness: 10,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: mainhPaddeing),
          child: Align(
            alignment: Alignment.bottomRight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (allStarredBoards.isNotEmpty)
                  StarredBoardsUi(
                    widthboard: widthboard(),
                    boards: allStarredBoards,
                    key: ValueKey('starred-$starredRefreshKey'),
                  ),
                ...teams.map(
                  (team) => TeamUi(
                    key: ValueKey('team-${team.id}-$refreshKey'),
                    team: team,
                    boardWidth: widthboard(),
                    onChangedMenu: (p0) => setState(() {
                      showMenu = p0;
                      teamSelected = team;
                      // ✅ تغییر: استفاده از متد selectTeam
                      mainController.selectTeam(team.id);
                    }),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}