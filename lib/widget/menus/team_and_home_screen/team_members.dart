import 'package:flow/model/team.dart';
import 'package:flow/model/team_members.dart';
import 'package:flow/service/team_member_service.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/check_access.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/user_service.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/home_screen/member_team.dart';
import 'package:flow/widget/menus/common/delete_menu.dart';
import 'package:flow/widget/menus/common/header_menus.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/menus/common/search_member.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TeamMembersMenu extends StatefulWidget {
  final Function(int) onChangedMenu;
  final int teamId;
  const TeamMembersMenu({
    super.key,
    required this.onChangedMenu,
    required this.teamId,
  });

  @override
  State<TeamMembersMenu> createState() => _TeamMembersMenuState();
}

class _TeamMembersMenuState extends State<TeamMembersMenu> {
  final RxList<TeamMemberModel> _teamMembers = <TeamMemberModel>[].obs;
  final MainController controller = Get.find<MainController>();

  bool searchMood = false;
  bool showdeleteMenu = false;
  TeamMemberModel? memberSelect;

  @override
  void initState() {
    super.initState();
    _loadTeamMembers();
  }

  void _loadTeamMembers() {
    // ✅ تغییر: استفاده از متد جدید
    _teamMembers.value = controller.getTeamMembersByTeam(widget.teamId);
  }

  void _removeMemberFromTeam(TeamMemberModel member) async {
    final backup = member;

    // ✅ تغییر: حذف از Hive
    _teamMembers.removeWhere((m) => m.id == member.id);
    controller.hive.deleteTeamMember(member.id);

    await AsyncQueue.addToQueue(
      task: () async {
        await TeamMemberService.removeMember(
          teamId: widget.teamId.toString(),
          memberId: member.userid.toString(),
        );
      },
      onError: (e) {
        // در صورت خطا، بازگرداندن به Hive
        _teamMembers.add(backup);
        controller.hive.saveTeamMember(backup);
        dd("Error removing member: $e");
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Obx(() {
          final bool checkAccess = CheckAccess.editTeam(widget.teamId);
          final team = controller.getTeamById(widget.teamId);

          return StyleMenu(
            mainAxisAlignment: MainAxisAlignment.center,
            dynamicHeight: true,
            height: null,
            hpadding: 0,
            marginR: 0,
            column: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!searchMood)
                  _buildTeamMembersList(checkAccess, team!)
                else
                  AddMemberSearchWidget(
                    targetId: widget.teamId,
                    type: "team",
                    existingMembers: _teamMembers,
                    onReturnToMembersList: _returnToMembersList,
                    onLoadMembers: _loadTeamMembers,
                    getUserIdFromMember: (member) {
                      final teamMember = member as TeamMemberModel;
                      return teamMember.userid.toString();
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
                ? "خروج از تیم"
                : "حذف از تیم",
            desc: memberSelect!.id == UserService().currentUser!.id
                ? "شما از تمام کارت‌های این صفحه حذف خواهید شد."
                : "${memberSelect!.name} از تمامی کارت های این تابلو حذف می شود.",
            textButton: memberSelect!.id == UserService().currentUser!.id
                ? "خروج"
                : "حذف",
            onChangedMenu: (p0) => setState(() {
              showdeleteMenu = false;
            }),
            task: () {
              dd("alert");
              _removeMemberFromTeam(memberSelect!);
              setState(() => showdeleteMenu = false);
            },
          ),
      ],
    );
  }


  Widget _buildTeamMembersList(bool checkAccess, TeamModel team) {
    return Obx(
      () => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: HeaderMenus(
              close: () => widget.onChangedMenu(0),
              title: "اعضای تیم",
            ),
          ),

          Container(
            constraints: BoxConstraints(
              maxHeight: heightContext(context) - 173,
            ),
            child: MScrollBar(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildSectionTitle(
                    "اعضای تیم",
                    canAdd: CheckAccess.addTeamMember(widget.teamId),
                  ),
                  const SizedBox(height: 4),

                  if (_teamMembers.isEmpty)
                    _buildEmptyState("هیچ عضوی در این تیم نیست")
                  else
                    ..._teamMembers.map((member) {
                      final bool isSelf =
                          member.userid == UserService().currentUser!.id;

                      final bool canChangeRole =
                          !isSelf &&
                          CheckAccess.canChangeTeamMemberRole(
                            team: team,
                            targetMember: member,
                          );

                      final bool canRemove = CheckAccess.canRemoveTeamMember(
                        team: team,
                        targetMember: member,
                      );

                      return MemberItemTeam(
                        canChangeRole: canChangeRole,
                        ownerId: team.ownerId.toString(),
                        member: member,
                        canRemove: canRemove,
                        onTap: (action) async {
                          print(
                            '🖱️ MemberItemTeam tapped: ${member.name}, action: $action',
                          );

                          if (action == "admin" || action == "member") {
                            await TeamMemberService.update(
                              widget.teamId.toString(),
                              member.userid.toString(),
                              action,
                            );
                            _loadTeamMembers();
                          } else if (action == "delete") {
                            print('🗑️ Delete requested for ${member.name}');
                            setState(() {
                              showdeleteMenu = true;
                              memberSelect = member;
                            });
                          }
                        },
                      );
                    }).toList(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String text, {required bool canAdd}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (canAdd)
            MIcon(
              icon: Icons.person_add_alt,
              ontap: () {
                setState(() {
                  searchMood = true;
                });
              },
            )
          else
            const SizedBox(width: 24),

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
      _loadTeamMembers();
    }
  }

}
