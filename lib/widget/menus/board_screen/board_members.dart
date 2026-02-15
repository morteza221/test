import 'package:flow/model/board_member.dart';
import 'package:flow/service/board_member_service.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/check_access.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/user_service.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/board_screen/member_board.dart';
import 'package:flow/widget/menus/common/delete_menu.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/menus/common/search_member.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class BoardMembersMenu extends StatefulWidget {
  final Function(int) onChangedMenu;
  final int boardId;
  const BoardMembersMenu({
    super.key,
    required this.onChangedMenu,
    required this.boardId,
  });

  @override
  State<BoardMembersMenu> createState() => _BoardMembersMenuState();
}

class _BoardMembersMenuState extends State<BoardMembersMenu> {
  final MainController controller = Get.find<MainController>();
  
  bool searchMood = false;
  bool showdeleteMenu = false;
  BoardMemberModel? memberSelect;
  List<BoardMemberModel> _boardMembers = [];

  @override
  void initState() {
    super.initState();
    _loadBoardMembers();
  }

  int get countAdmin {
    return _boardMembers.where((e) => e.role == "admin").length;
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Obx(() {
          final bool checkAccess = CheckAccess.editBoard(widget.boardId);

          return StyleMenu(
            mainAxisAlignment: MainAxisAlignment.start,
            marginT: 103,
            dynamicHeight: true,
            height: null,
            hpadding: 0,
            marginR: 0,
            column: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!searchMood)
                  _buildBoardMembersList(checkAccess)
                else
                  AddMemberSearchWidget(
                    targetId: widget.boardId,
                    existingMembers: _boardMembers,
                    onReturnToMembersList: _returnToMembersList,
                    onLoadMembers: _loadBoardMembers,
                    getUserIdFromMember: (member) {
                      final boardMember = member as BoardMemberModel;
                      return boardMember.userId.toString();
                    },
                  ),
              ],
            ),
          );
        }),
        if (showdeleteMenu)
          DeleteMenu(
            alignment: Alignment.center,
            title: memberSelect!.id == UserService().currentUser!.id
                ? "خروج از تخته"
                : "حذف از تخته",
            desc: countAdmin > 2 && memberSelect!.role == "admin"
                ? "آخرین مدیر را نمی توان حذف کرد"
                : memberSelect!.id == UserService().currentUser!.id
                ? "شما از تمام کارت‌های این صفحه حذف خواهید شد."
                : "${memberSelect!.name} از تمامی کارت های این تابلو حذف می شود.",
            textButton: memberSelect!.id == UserService().currentUser!.id
                ? "خروج"
                : "حذف",
            onChangedMenu: (p0) => setState(() {
              showdeleteMenu = false;
            }),
            task: () {
              _removeMemberFromBoard(memberSelect!);
              setState(() => showdeleteMenu = false);
            },
            bgColor: countAdmin > 2 && memberSelect!.role == "admin"
                ? ThemeHelper.secondBackground(context)
                : Colors.redAccent,
          ),
      ],
    );
  }

  void _loadBoardMembers() {
    setState(() {
      // استفاده از MainController جدید
      _boardMembers = controller.getBoardMembersByBoard(widget.boardId);
    });
  }

  Widget _buildBoardMembersList(bool checkAccess) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: HeaderMenus(
            close: () => widget.onChangedMenu(0),
            title: "اعضاء تخته",
          ),
        ),

        Container(
          constraints: BoxConstraints(maxHeight: heightContext(context) - 173),
          child: MScrollBar(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildSectionTitle("اعضای تخته"),
                SizedBox(height: 4),

                if (_boardMembers.isEmpty)
                  _buildEmptyState("هیچ عضوی در این تخته نیست")
                else
                  ..._boardMembers.map((e) {
                    String role = switch (e.role) {
                      "admin" => "مدیر",
                      "observer" => "ناظر",
                      String() => "کاربر",
                    };

                    final bool isSelf = e.userId == UserService().currentUser!.id;
                    final bool canEditRole = CheckAccess.editBoard(widget.boardId) && !isSelf;
                    final bool canRemoveMember = !isSelf;

                    return MemberItem(
                      member: e,
                      canEdit: canEditRole,
                      canRemove: canRemoveMember,
                      onTap: (v) async {
                        if (v == "member" || v == "admin") {
                          await BoardMemberService.update(
                            widget.boardId.toString(),
                            e.id.toString(),
                            v,
                          );
                          _loadBoardMembers();
                        } else if (v == "remove") {
                          setState(() {
                            showdeleteMenu = true;
                            memberSelect = e;
                          });
                        }
                      },
                    );
                  }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: CheckAccess.editBoard(widget.boardId) 
            ? MainAxisAlignment.spaceBetween 
            : MainAxisAlignment.end,
        children: [
          if(CheckAccess.editBoard(widget.boardId)) 
            MIcon(
              icon: Icons.person_add_alt,
              ontap: () {
                setState(() {
                  searchMood = true;
                });
              },
            ),
          Opacity(opacity: 0.5, child: MText(text: text)),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String text) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Center(
        child: Opacity(opacity: 0.5, child: MText(text: text)),
      ),
    );
  }

  void _returnToMembersList() {
    if (mounted) {
      setState(() {
        searchMood = false;
      });
      _loadBoardMembers();
    }
  }

  void _removeMemberFromBoard(BoardMemberModel member) async {
    final backup = member;

    setState(() {
      _boardMembers.removeWhere((m) => m.id == member.id);
    });

    await AsyncQueue.addToQueue(
      task: () async {
        await BoardMemberService.removeMember(
          teamId: widget.boardId.toString(),
          memberId: member.userId.toString(),
        );
      },
      onError: (e) {
        setState(() {
          _boardMembers.add(backup);
          dd("print $e");
        });
      },
    );
  }
}