import 'package:flow/config.dart';
import 'package:flow/model/card.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/date_convertor.dart';
import 'package:flow/utils/message_controller.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CardWidget extends StatelessWidget {
  final CardModel card;
  final Function(int) onChangedMenu;
  final Function(int) selectedCardId;

  const CardWidget({
    super.key,
    required this.card,
    required this.onChangedMenu,
    required this.selectedCardId,
  });

  @override
  Widget build(BuildContext context) {
        final MessageController messageController = Get.find<MessageController>();

    return InkWell(
      // هدایت به صفحه جزئیات کارت هنگام کلیک
      onTap: () {
        onChangedMenu(1);
        selectedCardId(card.id);
        messageController.markCardAsRead(card.id);
        
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 7, left: 7, right: 7),
        decoration: BoxDecoration(
          color: ThemeHelper.secondBackground(context),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 9),
          child: Row(children: [_buildContentCard(context)]),
        ),
      ),
    );
  }

  /// ساخت بخش محتوای کارت
  Widget _buildContentCard(context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // _buildLabelCard(),
          _buildTitleCard(),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildDateCard(context),
              SizedBox(width: 12),
            ],
          ),
        ],
      ),
    );
  }

  /// ساخت عنوان کارت
  Widget _buildTitleCard() {
    return MText(
      text: card.title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.right,
    );
  }

  /// تاریخ سررسید یا شروع کارت
  /// تاریخ سررسید یا شروع کارت
  Widget _buildDateCard(context) {
    // از اول بررسی کن اگر تاریخی وجود نداره
    final hasDueDate = card.dueAt != null;
    final hasStartDate = card.startAt != null ;

    // اگر هیچ تاریخی وجود ندارد، مستقیماً شیرینک برگردون
    if (!hasDueDate && !hasStartDate) {
      return const SizedBox.shrink();
    }

    // فقط اگر به اینجا رسیدیم، یعنی حداقل یک تاریخ وجود داره
    Color getBackgroundColor() {
      if (hasDueDate) {
        final dueDate = card.dueAt!;
        final now = DateTime.now();
        final difference = dueDate.difference(now);

        if (difference.isNegative) {
          return Colors.red.shade800.withAlpha(100);
        } else if (difference.inHours <= 24) {
          return Colors.amber.shade600.withAlpha(200);
        }
      }
      return Colors.transparent;
    }

    String getDateText() {
      if (hasDueDate) {
        return DateConverter.getJalaaliDayAndMonth(card.dueAt!);
      } else {
        final startDate = DateConverter.getJalaaliDayAndMonth(card.startAt!);
        return "شروع $startDate";
      }
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: getBackgroundColor(),
        borderRadius: BorderRadius.circular(mSradius - 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 12,
            color: ThemeHelper.icon(context),
          ),
          SizedBox(width: 4),
          MText(text: getDateText(), fontSize: 12),
        ],
      ),
    );
  }


}
