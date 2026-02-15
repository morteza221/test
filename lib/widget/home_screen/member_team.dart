import 'package:flow/config.dart';
import 'package:flow/model/team_members.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/user_service.dart';
import 'package:flow/widget/common/custom_select.dart';
import 'package:flow/widget/common/profile.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class MemberItemTeam extends StatelessWidget {
  final TeamMemberModel member;
  final String ownerId;
  final bool canRemove;
  final bool canChangeRole; // این پارامتر رو اضافه کردم
  final Function(String) onTap;

  const MemberItemTeam({
    super.key,
    required this.member,
    required this.onTap,
    required this.ownerId,
    required this.canRemove, // required کردم
    required this.canChangeRole, // required کردم
  });

  @override
  Widget build(BuildContext context) {
    String roleP = switch (member.role) {
      "owner" => "مالک",
      "admin" => "مدیر",
      String() => "کاربر",
    };

    final bool isSelf = member.userid == UserService().currentUser!.id;
    final bool isOwner = int.parse(ownerId) == UserService().currentUser!.id;

    return Padding(
      padding: const EdgeInsets.only(right: 16.0, left: 24, top: 4, bottom: 4),
      child: SizedBox(
        height: 40,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // سمت چپ: تغییر نقش / حذف
            if (canChangeRole || canRemove) // این شرط رو تغییر دادم
              SizedBox(
                height: 36,
                child: CustomSelect(
                  selectedTextColor: Colors.white,
                  value: member.role.toString(),
                  placeholder: roleP,
                  showIcon: false,
                  width: 80,
                  options: _buildOptions(isSelf, canChangeRole, canRemove),
                  onChanged: (v) {
                    print('🎯 MemberItemTeam: Action selected: $v');
                    onTap(v);
                  },
                ),
              )
            else
              // دسترسی نداریم یا خودمان هستیم
              Container(
                width: 80,
                height: 36,
                alignment: Alignment.center,
                child: Opacity(
                  opacity: 0.5,
                  child: MText(text: roleP),
                ),
              ),

            // سمت راست: اطلاعات کاربر
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  MText(text: member.name),
                  const SizedBox(width: 8),
                  Profile(name: member.name, size: 30, fontsize: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<SelectOption> _buildOptions(bool isSelf, bool canChangeRole, bool canRemove) {
    final options = <SelectOption>[];
    
    // 1. گزینه‌های تغییر نقش (فقط اگر canChangeRole باشه)
    if (canChangeRole && member.role != "owner") {
      options.addAll([
        SelectOption(value: "admin", label: "مدیر"),
        SelectOption(value: "member", label: "کاربر"),
      ]);
    }
    
    // 2. گزینه حذف (اگر canRemove باشه)
    if (canRemove) {
      options.add(
        SelectOption(
          value: "delete",
          label: "",
          leading: MText(
            text: isSelf ? "خروج از تیم" : "حذف",
            color: Colors.red,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }
    
    return options;
  }
}