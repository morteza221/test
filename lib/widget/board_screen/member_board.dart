import 'package:flow/config.dart';
import 'package:flow/model/board_member.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/user_service.dart';
import 'package:flow/widget/common/custom_select.dart';
import 'package:flow/widget/common/profile.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';

class MemberItem extends StatelessWidget {
  final BoardMemberModel member;

  final bool canEdit; // آیا می‌توان نقش را تغییر داد؟
  final bool canRemove; // آیا می‌توان حذف کرد؟
  final Function(String) onTap;

  const MemberItem({
    super.key,
    required this.canEdit,
    required this.canRemove,
    required this.onTap,
    required this.member,
  });

  @override
  Widget build(BuildContext context) {
    String roleS = member.role ?? "member";
    final bool isSelf =
       member.userId == UserService().currentUser!.id;

    return Padding(
      padding: const EdgeInsets.only(right: 16.0, left: 24, top: 4, bottom: 4),
      child: SizedBox(
        height: 40,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // سمت چپ: تغییر نقش / حذف
            if (canEdit && !isSelf)
              SizedBox(
                height: 36,
                child: CustomSelect(
                  selectedTextColor: Colors.white,
                  value: roleS,
                  placeholder: roleS,
                  showIcon: false,
                  width: 80,
                  options: [
                    SelectOption(value: "admin", label: "مدیر"),
                    SelectOption(value: "member", label: "کاربر"),
                    if (canRemove)
                      SelectOption(
                        value: "remove",
                        label: "",
                        leading: MText(
                          text:isSelf?"خروج از تخته": "حذف",
                          color: Colors.red,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                  onChanged: (v) {
                    if (member.role == v) return;
                    onTap(v);
                  },
                ),
              )
            else
              Container(
                width: 80,
                height: 36,
                alignment: Alignment.center,
                child: Opacity(opacity: 0.5, child: MText(text: roleS)),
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
}
