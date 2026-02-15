import 'package:flow/utils/main_controller.dart';
import 'package:flow/widget/menus/common/main_header_style.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flow/config.dart';
import 'package:flow/model/board.dart';
import 'package:flow/model/team.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/light_color.dart';
import 'package:flow/utils/check_access.dart';
import 'package:flow/utils/board_observer.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/service/board_service.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_button.dart';
import 'package:flow/widget/common/text_field.dart';

class BoardHeader extends StatefulWidget {
  final int boardId;
  final double screenWidth;
  final TeamModel? team;
  final Function(int) onChangedMenu;

  const BoardHeader({
    super.key,
    required this.boardId,
    required this.screenWidth,
    this.team,
    required this.onChangedMenu,
  });

  @override
  State<BoardHeader> createState() => _BoardHeaderState();
}

class _BoardHeaderState extends State<BoardHeader> {
  final TextEditingController _titleController = TextEditingController();
  final MainController mainController = Get.find<MainController>();
  bool _isEditTitle = false;
  bool isLoadingStar = false;

  @override
  void initState() {
    super.initState();
    // مقداردهی اولیه
    final board = mainController.getBoardById(widget.boardId);
    _titleController.text = board?.title ?? '';
  }

  @override
  void didUpdateWidget(BoardHeader oldWidget) {
    super.didUpdateWidget(oldWidget);
    // اگر boardId تغییر کرد، title را آپدیت کن
    if (oldWidget.boardId != widget.boardId) {
      final board = mainController.getBoardById(widget.boardId);
      _titleController.text = board?.title ?? '';
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  // این تابع reactive است - هر بار برد جدید می‌گیرد
  BoardModel? get _currentBoard {
    return mainController.getBoardById(widget.boardId);
  }

  TeamModel? get _team {
    return widget.team ?? mainController.currentTeam.value;
  }

  void _handleTitleUpdate() async {
    final newTitle = _titleController.text.trim();
    final board = _currentBoard;
    if (board == null) return;
    
    final currentTitle = board.title;

    if (_isEditTitle && (newTitle.isEmpty || newTitle == currentTitle)) {
      setState(() => _isEditTitle = false);
      return;
    }

    if (_isEditTitle && newTitle.isNotEmpty) {
      // Optimistic update - باید این متد را به MainController اضافه کنید
      _optimisticUpdateBoardTitle(newTitle);

      setState(() => _isEditTitle = false);

      AsyncQueue.addToQueue(
        task: () async {
          await BoardService.edit(
            boardId: widget.boardId.toString(), 
            title: newTitle
          );
        },
      );
    }
  }

  // متد کمکی برای به‌روزرسانی اپتیمایستیک عنوان برد
  void _optimisticUpdateBoardTitle(String title) {
    final board = _currentBoard;
    if (board == null) return;
    
    final updatedBoard = board.copyWith(title: title);
    // ذخیره در Hive
    mainController.hive.saveBoard(updatedBoard);
    
    // UI را به‌روزرسانی کنید
    if (mounted) {
      setState(() {});
    }
  }

  void _toggleStarred() async {
    final board = _currentBoard;
    if (board == null) return;

    final newStarredStatus = !board.isStarred!;

    // به‌روزرسانی اپتیمایستیک - باید این متد را به MainController اضافه کنید
    _optimisticUpdateBoardStar(newStarredStatus);

    setState(() {});

    AsyncQueue.addToQueue(
      task: () async {
        await BoardService.toggleStarred(widget.boardId);
        BoardsObserver().notifyStarChanged();
        setState(() => isLoadingStar = false);
      },
    );
  }

  // متد کمکی برای به‌روزرسانی اپتیمایستیک ستاره
  void _optimisticUpdateBoardStar(bool isStarred) {
    final board = _currentBoard;
    if (board == null) return;
    
    final updatedBoard = board.copyWith(isStarred: isStarred);
    // ذخیره در Hive
    mainController.hive.saveBoard(updatedBoard);
    
    // UI را به‌روزرسانی کنید
    if (mounted) {
      setState(() {});
    }
  }

  Widget _buildBoardTitle() {
    return Obx(() {
      // این Obx باعث می‌شود هر بار برد آپدیت شد، این قسمت rebuild شود
      final board = mainController.getBoardById(widget.boardId);
      if (board == null) return SizedBox();

      Widget buildChild() {
        if (_isEditTitle) {
          return MTextField(
            controller: _titleController,
            textInputAction: TextInputAction.done,
            padding: 18,
            textColor: Colors.white,
            borderColor: Colors.white30,
            directionality: TextDirection.rtl,
            textAlign: TextAlign.right,
            onSubmitted: (_) => _handleTitleUpdate(),
          );
        }

        if (_team == null || !CheckAccess.editBoard(widget.boardId)) {
          return Center(
            child: MText(
              text: board.title,
              fontSize: 18,
              color: Colors.white,
            ),
          );
        }

        return MTextBtn(
          color: Colors.white,
          radius: 6,
          onprossed: () {
            setState(() {
              _isEditTitle = true;
              _titleController.text = board.title;
            });
          },
          fontSize: 18,
          text: board.title,
        );
      }

      return SizedBox(
        height: 36, 
        child: IntrinsicWidth(child: buildChild())
      );
    });
  }

  Widget _buildVisibility(BoardModel board) {
    final visibility = board.visibility;

    void ontap() => widget.onChangedMenu(1);

    switch (visibility) {
      case "team":
        return MIcon(
          icon: Icons.group_outlined,
          color: darkColors.icon,
          sizeIcon: 21,
          ontap: () => ontap(),
        );
      case "public":
        return MIcon(
          icon: Icons.public_rounded,
          color: darkColors.icon,
          sizeIcon: 18,
          ontap: () => ontap(),
        );
      default:
        return MIcon(
          icon: Icons.lock_outline_rounded,
          color: darkColors.icon,
          sizeIcon: 17,
          ontap: () => ontap(),
        );
    }
  }

  Widget _buildStar(BoardModel board) {
    return MIcon(
      icon: board.isStarred == true
          ? Icons.star_rate_rounded
          : Icons.star_border_rounded,
      ontap: _toggleStarred,
      color: darkColors.icon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      // کل هدر را در Obx بپیچ تا با تغییرات برد rebuild شود
      final board = mainController.getBoardById(widget.boardId);

      if (board == null) {
        return MainHeaderStyle(
          height: 56, 
          bgColor: Colors.black45, 
          row: Row()
        );
      }

      final team = _team;

      return MainHeaderStyle(
        height: 56,
        bgColor: Colors.black45,
        row: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                MIcon(
                  icon: Icons.more_vert_rounded,
                  color: darkColors.icon,
                  ontap: () => widget.onChangedMenu(4),
                ),
                if (team != null &&
                    CheckAccess.editBoard(widget.boardId) &&
                    widget.screenWidth > 504)
                  _buildShareBoard(),
                if (team != null && CheckAccess.editBoard(widget.boardId))
                  _buildVisibility(board),
                _buildStar(board),
                buildActivity(board),
                buildArchived(),
              ],
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [_buildBoardTitle()],
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget buildActivity(BoardModel board) {
    return MIcon(
      icon: Icons.format_list_bulleted_rounded,
      ontap: () => widget.onChangedMenu(2),
      color: darkColors.icon,
    );
  }

  Widget buildArchived() {
    return MIcon(
      icon: Icons.archive_outlined,
      ontap: () => widget.onChangedMenu(3),
      color: darkColors.icon,
    );
  }

  Widget _buildShareBoard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6.0),
      child: MBtn(
        hpadding: 10,
        text: "اشتراک گذاری",
        onprossed: () => widget.onChangedMenu(5),
        backgroundColor: Colors.white,
        radius: mSradius,
        color: lightColors.mainText,
        fontSize: 14,
      ),
    );
  }
}