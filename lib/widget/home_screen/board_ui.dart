import 'package:flow/config.dart';
import 'package:flow/model/board.dart';
import 'package:flow/screen/mobile/board.dart';
import 'package:flow/service/board_service.dart';
import 'package:flow/theme/light_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/background_decoration.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/board_observer.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MBoardUi extends StatefulWidget {
  final BoardModel board;
  const MBoardUi({super.key, required this.board});

  @override
  State<MBoardUi> createState() => _MBoardUiState();
}

class _MBoardUiState extends State<MBoardUi> {
  bool updating = false;
  final MainController mainController = Get.find<MainController>(); // ✅ استفاده از Get.find

  @override
  void initState() {
    super.initState();
  }

  BoardModel? realBoard() {
    // ✅ استفاده از mainController موجود به جای ایجاد نمونه جدید
    return mainController.getBoardById(widget.board.id);
  }

  bool isStarred() {
    final board = realBoard();
    return board?.isStarred ?? widget.board.isStarred ?? false;
  }

  // method
  void _toggleStarred() async {
    final board = realBoard();
    if (board == null || updating) return;

    final newStarredStatus = !isStarred();

    // ✅ استفاده از متد به‌روزرسانی اپتیمایستیک
    _optimisticUpdateBoardStar(newStarredStatus);

    setState(() {});

    AsyncQueue.addToQueue(
      task: () async {
        await BoardService.toggleStarred(widget.board.id);
        BoardsObserver().notifyStarChanged();
        setState(() => updating = false);
      },
    );
  }

  // ✅ متد کمکی برای به‌روزرسانی اپتیمایستیک ستاره
  void _optimisticUpdateBoardStar(bool isStarred) {
    final board = realBoard();
    if (board == null) return;
    
    final updatedBoard = board.copyWith(isStarred: isStarred);
    // ذخیره در Hive
    mainController.hive.saveBoard(updatedBoard);
    
    // UI را به‌روزرسانی کنید
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(mLradius),
      hoverColor: lightColors.hover,
      onTap: () {
        // ✅ انتخاب تیم صحیح (teamId به جای board.id)
        mainController.selectTeam(widget.board.teamId);
        Get.to(() => BoardScreen(board: widget.board));
      },
      child: mainBody(),
    );
  }

  Widget mainBody() {
    return Ink(
      height: 108,
      decoration: imageDecoration(
        type: widget.board.background.type,
        value: widget.board.background.value,
        radius: mLradius,
      ).copyWith(
        border: Border.all(
          color: ThemeHelper.mainText(context),
          width: 0.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [star(), nameBoard()],
      ),
    );
  }

  Widget star() {
    return Obx(() {
      // ✅ استفاده از Obx برای reactive شدن با تغییرات برد
      final board = mainController.getBoardById(widget.board.id);
      final starred = board?.isStarred ?? widget.board.isStarred ?? false;
      
      return Container(
        margin: EdgeInsets.only(left: 7, top: 7),
        child: MIcon(
          ontap: _toggleStarred,
          icon: starred ? Icons.star_rate_rounded : Icons.star_border_rounded,
          sizeIcon: 18,
          sizeHBox: 24,
          sizeWBox: 24,
          color: Colors.white,
        ),
      );
    });
  }

  Widget nameBoard() {
    return Obx(() {
      // ✅ استفاده از Obx برای reactive شدن با تغییرات عنوان برد
      final board = mainController.getBoardById(widget.board.id);
      final title = board?.title ?? widget.board.title;
      
      return Ink(
        height: 36,
        decoration: BoxDecoration(
          color: ThemeHelper.secondBackground(context),
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(mLradius),
            bottomRight: Radius.circular(mLradius),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: MText(
                text: title,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    });
  }
}