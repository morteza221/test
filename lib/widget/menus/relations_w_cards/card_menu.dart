import 'package:flow/config.dart';
import 'package:flow/model/card.dart';
import 'package:flow/model/card_member.dart';
import 'package:flow/model/list.dart';
import 'package:flow/model/message.dart';
import 'package:flow/service/card_service.dart';
import 'package:flow/service/message_service.dart';
import 'package:flow/theme/dark_color.dart';
import 'package:flow/theme/theme_helper.dart';
import 'package:flow/utils/async_queue.dart';
import 'package:flow/utils/date_convertor.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/message_controller.dart';
import 'package:flow/utils/user_service.dart';
import 'package:flow/utils/width_a_height_context.dart';
import 'package:flow/widget/card_screen/editable_message_bubble.dart';
import 'package:flow/widget/card_screen/new_message_input.dart';
import 'package:flow/widget/common/btn.dart';
import 'package:flow/widget/common/icon.dart';
import 'package:flow/widget/menus/relations_w_cards/manager_card_menu.dart';
import 'package:flow/widget/menus/common/style_menu.dart';
import 'package:flow/widget/card_screen/message_bubble.dart';
import 'package:flow/widget/common/profile.dart';
import 'package:flow/widget/common/scrollbar_side.dart';
import 'package:flow/widget/common/text.dart';
import 'package:flow/widget/common/text_button.dart';
import 'package:flow/widget/common/text_field.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CardMenu extends StatefulWidget {
  final Function(int) onChangedMenu;
  final int cardId;
  final int boardId;

  const CardMenu({
    super.key,
    required this.onChangedMenu,
    required this.cardId,
    required this.boardId,
  });

  @override
  State<CardMenu> createState() => _CardMenuState();
}

class _CardMenuState extends State<CardMenu> {
  final MainController mainController = Get.find<MainController>();
  final MessageController messageCtrl = Get.find<MessageController>();
  final TextEditingController _newTitleCardController = TextEditingController();
  final TextEditingController _newDescController = TextEditingController();
  bool showTextFieldCard = false;
  int showMenu = 0;
  bool showdescField = false;
  MessageModel? messageSelect;
  bool messageEdit = false;
  bool newMessage = false;
  late TextEditingController _editMessageController;

  String get newTitleCard => _newTitleCardController.text.trim();

  @override
  void initState() {
    super.initState();
    _editMessageController = TextEditingController();
  }

  @override
  dispose() {
    _newTitleCardController.dispose();
    _newDescController.dispose();
    _editMessageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = widthContext(context);
    final bool isWideScreen = screenWidth > 1120;
    final screenHeight = MediaQuery.of(context).size.height;
    return Obx(() {
      CardModel? card = mainController.getCardById(widget.cardId);
      // ✅ تغییر: استفاده از متد جدید getListsWithCards
      Map<ListModel, List<CardModel>> lists = mainController.getListsWithCards(
        widget.boardId,
      );

      List<MessageModel> messages = messageCtrl.getMessagesByCard(
        widget.cardId,
      );

      return Stack(
        alignment: Alignment.topCenter,
        children: [
          // Background overlay
          GestureDetector(
            onTap: () {
              FocusScope.of(context).unfocus();
              widget.onChangedMenu(0);
            },
            behavior: HitTestBehavior.opaque,
            child: Container(color: Colors.black12),
          ),

          // Main menu content
          StyleMenu(
            backgroundColor: isWideScreen
                ? ThemeHelper.secondBackground(context)
                : null,
            dynamicHeight: true,
            marginT: 54,
            marginR: 0,
            wpadding: 0,
            hpadding: 0,
            width: _calculateWidth(context),
            column: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: screenHeight - 50),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeaderMenus(card!, lists),
                  card.deletedAt == null
                      ? _buildCardContent(
                          card,
                          messages,
                          isWideScreen,
                          screenHeight - 104,
                        )
                      : _buildCardArchived(),
                ],
              ),
            ),
          ),

          // Manager Card Menu
          if (showMenu > 0)
            ManagerCardMenu(
              onChangedMenu: (p0) => setState(() {
                showMenu = p0;
                messageSelect = null;
              }),
              showMenu: showMenu,
              lists: lists,
              card: card,
              messageId: messageSelect?.id,
              boardId: widget.boardId,
            ),
        ],
      );
    });
  }

  // =============== MAIN CONTENT LAYOUT ===============
  Widget _buildCardArchived() {
    return SizedBox(
      height: 200,
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            MTextBtn(
              onprossed: () {
                AsyncQueue.addToQueue(
                  task: () async {
                    await CardService.restore(widget.cardId);
                  },
                );
              },
              text: "بازگردانی",
              hpadding: 12,
              radius: mSradius,
              color: Colors.blue,
            ),
            SizedBox(width: 7),
            MText(text: "این کارت حذف شده است."),
          ],
        ),
      ),
    );
  }

  Widget _buildCardContent(
    CardModel card,
    List<MessageModel> messages,
    bool isWideScreen,
    double maxHeight,
  ) {
    if (_calculateWidth(context) == 1080) {
      return Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        padding: const EdgeInsets.symmetric(horizontal: 0.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildMessagesColumn(messages, true)),
            Expanded(child: MScrollBar(child: _buildCardInfoColumn(card))),
          ],
        ),
      );
    } else {
      return Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: MScrollBar(
          verticalThickness: 8,
          child: Padding(
            padding: const EdgeInsets.only(left: 10.0, right: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildCardInfoColumn(card),
                SizedBox(height: 24),
                _buildMessagesColumn(messages, false),
              ],
            ),
          ),
        ),
      );
    }
  }

  // =============== CARD INFO COLUMN ===============
  Widget _buildCardInfoColumn(CardModel card) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(height: 12),
          _buildTitleCard(card),
          SizedBox(height: 16),
          _buildRowOptions(),
          SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [_buildDate(card), _buildMember(card)],
          ),
          _buildDesc(card),
          SizedBox(height: 16),
        ],
      ),
    );
  }

  // =============== MESSAGES COLUMN ===============
  Widget _buildMessagesColumn(List<MessageModel> messages, bool isWideScreen) {
    return Container(
      color: ThemeHelper.mainBackground(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          SizedBox(height: 12),
          !isWideScreen
              ? Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: _buildtitleDevs("پیام ها"),
                )
              : Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: MText(
                    text: "پیام ها",
                    fontWeight: FontWeight.w400,
                    fontSize: 18,
                  ),
                ),
          SizedBox(height: 12),

          // نمایش تکست فیلد برای پیام جدید
          if (newMessage)
            NewMessageInput(
              onSend: (text) => _handleSendMessage(text, isNewMessage: true),
              onCancel: () => setState(() => newMessage = false),
            ),

          // نمایش دکمه نوشتن پیام جدید
          if (!newMessage && !messageEdit)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: MBtn(
                text: "نوشتن پیام جدید ...",
                backgroundColor: ThemeHelper.secondBackground(context),
                color: ThemeHelper.mainText(context).withAlpha(160),
                radius: mSradius,
                fontSize: 13,
                fontWeight: FontWeight.w300,
                onprossed: () {
                  setState(() {
                    newMessage = true;
                    messageEdit = false;
                    messageSelect = null;
                  });
                },
              ),
            ),

          SizedBox(height: 16),
          Flexible(
            child: _calculateWidth(context) > 1000
                ? MScrollBar(
                    alwaysVisible: true,
                    verticalThickness: 10,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 12.0, right: 4),
                      child: _buildListMessage(messages),
                    ),
                  )
                : _buildListMessage(messages),
          ),
          SizedBox(height: 8),
        ],
      ),
    );
  }

  // =============== List Message ===============
  Widget _buildListMessage(List<MessageModel> messages) {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: messages.length,
      itemBuilder: (context, index) {
        bool showDate = _shouldShowDate(messages, index);
        MessageModel message = messages[index];

        // اگر این پیام در حال ویرایش است، از EditableMessageBubble استفاده کن
        if (messageEdit && messageSelect?.id == message.id) {
          return EditableMessageBubble(
            message: message,
            isMe: message.senderId == UserService().currentUser?.id,
            showDate: showDate,
            initialText: message.content,
            onSave: (text) => _handleSendMessage(text, isEdit: true),
            onCancel: () => setState(() {
              messageEdit = false;
              messageSelect = null;
            }),
          );
        }

        // در غیر این صورت حباب معمولی نمایش بده
        return MessageBubble(
          showDate: showDate,
          onTapEdit: () {
            setState(() {
              messageEdit = true;
              newMessage = false;
              messageSelect = message;
            });
          },
          onTapDelete: () {
            setState(() {
              messageSelect = message;
              showMenu = 6;
            });
          },
          message: message,
          isMe: message.senderId == UserService().currentUser?.id,
          boardId: widget.boardId,
        );
      },
    );
  }

  // =============== WIDGET BUILDERS ===============
  Widget _buildtitleDevs(String text) {
    return Opacity(
      opacity: 0.4,
      child: MText(text: text, fontSize: 12, fontWeight: FontWeight.w200),
    );
  }

  // Header with close button and list info
  Widget _buildHeaderMenus(
    CardModel card,
    Map<ListModel, List<CardModel>> lists,
  ) {
    ListModel list = lists.keys.firstWhere((e) => e.id == card.itemListId);
    return Material(
      borderRadius: BorderRadius.vertical(top: Radius.circular(mLradius)),
      child: Ink(
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(mLradius)),
          color: ThemeHelper.secondBackground(context),
        ),
        padding: EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            MIcon(icon: Icons.close, ontap: () => widget.onChangedMenu(0)),
            InkWell(
              borderRadius: BorderRadius.circular(mSradius),
              onTap: () => setState(() => showMenu = 1),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 6,
                ),
                child: MText(text: list.title),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Card title and completion checkbox
  Widget _buildTitleCard(CardModel card) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildTitleField(card),
        if (showTextFieldCard) SizedBox(width: 12),
        InkWell(
          borderRadius: BorderRadius.circular(mLradius),
          onTap: () => _toggleCompletion(card),
          hoverColor: ThemeHelper.hover(context),
          child: Ink(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: card.isComplete ? Colors.blue : null,
              shape: BoxShape.circle,
              border: Border.all(
                width: 1.4,
                color: ThemeHelper.border(context),
              ),
            ),
            child: card.isComplete
                ? Icon(Icons.check, size: 14, weight: 1, color: darkColors.icon)
                : null,
          ),
        ),
      ],
    );
  }

  // Title field or editable text field
  Widget _buildTitleField(CardModel card) {
    if (showTextFieldCard) {
      return Row(
        children: [
          Material(
            borderRadius: BorderRadius.circular(mSradius),
            color: ThemeHelper.mainBackground(context),
            child: MIcon(
              icon: Icons.check,
              color: Colors.green,
              ontap: () => _editTitle(card),
            ),
          ),
          const SizedBox(width: 2),
          Material(
            borderRadius: BorderRadius.circular(mSradius),
            color: ThemeHelper.mainBackground(context),
            child: MIcon(
              icon: Icons.close,
              color: Colors.red,
              ontap: () => setState(() => showTextFieldCard = false),
            ),
          ),
          const SizedBox(width: 7),
          IntrinsicWidth(
            child: SizedBox(
              height: 40,
              child: MTextField(
                controller: _newTitleCardController,
                padding: 16,
                fontSize: 16,
                onSubmitted: (_) => _editTitle(card),
              ),
            ),
          ),
        ],
      );
    } else {
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(mSradius),
          onTap: () => _activateTitleEdit(card),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6),
            child: MText(
              text: card.title,
              fontSize: 18,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.right,
            ),
          ),
        ),
      );
    }
  }

  Widget _buildRowOptions() {
    Widget optionsButton(title, onprossed) {
      return Container(
        height: 32,
        margin: EdgeInsets.only(left: 6),
        decoration: BoxDecoration(
          border: Border.all(color: ThemeHelper.border(context), width: 1.2),
          borderRadius: BorderRadius.circular(mSradius),
        ),
        child: IntrinsicWidth(
          child: MBtn(
            color: ThemeHelper.mainText(context).withAlpha(200),
            text: title,
            radius: mSradius,
            onprossed: onprossed,
            hpadding: 12,
            fontSize: 13,
            backgroundColor: ThemeHelper.secondBackground(context),
          ),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        optionsButton("آرشیو", () => setState(() => showMenu = 5)),
        optionsButton("تاریخ", () => setState(() => showMenu = 4)),
        optionsButton("اعضاء", () => setState(() => showMenu = 3)),
        if (widthContext(context) > 340)
          optionsButton("توضیحات", () => setState(() => showMenu = 2)),
      ],
    );
  }

  Widget _buildDesc(CardModel card) {
    if (card.description != null &&
        card.description != "" &&
        card.description != "null") {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SizedBox(height: 12),
                _buildtitleDevs("توضیحات"),
                SizedBox(height: 7),
                MText(
                  text: card.description!,
                  textAlign: TextAlign.justify,
                  overflow: TextOverflow.clip,
                ),
              ],
            ),
          ),
        ],
      );
    }
    return SizedBox.shrink();
  }

  Widget _buildMember(CardModel card) {
    final List<CardMemberModel> cardMembers = mainController
        .getCardMembersByCard(widget.cardId);
    if (cardMembers.isNotEmpty) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Opacity(
                opacity: 0.4,
                child: MText(
                  text: "اعضا",
                  fontSize: 12,
                  fontWeight: FontWeight.w200,
                ),
              ),
              SizedBox(height: 7),
              Row(
                children: [
                  MIcon(
                    icon: Icons.add,
                    ontap: () {
                      setState(() {
                        showMenu = 3;
                      });
                    },
                    radius: 50,
                    sizeHBox: 32,
                    sizeWBox: 32,
                    bgColor: ThemeHelper.secondBackground(context),
                  ),
                  ...cardMembers
                      .take(
                        _handleCountMember(context, cardMembers.length, card),
                      )
                      .map((e) {
                        return Container(
                          margin: EdgeInsets.only(left: 4),
                          child: Profile(name: e.name),
                        );
                      }),
                ],
              ),
            ],
          ),
        ],
      );
    }
    return SizedBox.shrink();
  }

  // date widget
  Widget _buildDate(CardModel card) {
    final List<CardMemberModel> cardMembers = mainController
        .getCardMembersByCard(widget.cardId);
    String dateText() {
      if (card.dueAt != null && card.startAt != null) {
        final startLocal = (card.startAt?.toLocal());
        final dueLocal = (card.dueAt?.toLocal());

        if (startLocal != null && dueLocal != null) {
          // گرفتن تاریخ شمسی
          String start = DateConverter.getJalaaliDayAndMonth(startLocal);
          String due = DateConverter.getJalaaliDayAndMonth(dueLocal);

          // جدا کردن روز و ماه
          List<String> startParts = start.split(' ');
          List<String> dueParts = due.split(' ');

          // بررسی اگر ماه یکسان باشد
          if (startParts.length >= 2 &&
              dueParts.length >= 2 &&
              startParts[1] == dueParts[1]) {
            // فقط یکبار ماه بیاید
            return "${startParts[0]} - ${dueParts[0]} ${startParts[1]}";
          } else {
            // نمایش کامل هر دو
            return "$start - $due";
          }
        }
        return "تاریخ شروع - تاریخ پایان";
      } else if (card.startAt != null && card.dueAt == null) {
        final startLocal = (card.startAt?.toLocal());
        return startLocal != null
            ? "از ${DateConverter.getJalaaliDayAndMonth(startLocal)}"
            : "تاریخ شروع";
      } else if (card.dueAt != null && card.startAt == null) {
        final dueLocal = (card.dueAt?.toLocal());
        return dueLocal != null
            ? "تا ${DateConverter.getJalaaliDayAndMonth(dueLocal)}"
            : "تاریخ پایان";
      }
      return "بدون تاریخ";
    }

    if (card.dueAt != null || card.startAt != null) {
      return Padding(
        padding: EdgeInsets.only(right: cardMembers.isNotEmpty ? 16 : 0),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(mSradius),
            border: Border.all(width: 0.7, color: ThemeHelper.border(context)),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(mSradius),
            onTap: () => setState(() => showMenu = 4),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  MText(text: dateText(), fontSize: 13),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: ThemeHelper.icon(context).withAlpha(170),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  // =============== HELPER METHODS ===============
  void _editTitle(CardModel card) async {
    if (card.title == newTitleCard) {
      setState(() => showTextFieldCard = false);
      return;
    }
    AsyncQueue.addToQueue(
      task: () async {
        await CardService.edit(
          id: widget.cardId.toString(),
          title: newTitleCard,
        );
      },
    );
    setState(() => showTextFieldCard = false);
  }

  void _activateTitleEdit(CardModel card) {
    setState(() {
      showTextFieldCard = true;
      _newTitleCardController.text = card.title;
    });
  }

  void _toggleCompletion(CardModel card) async {
    bool isComplete = !card.isComplete;
    AsyncQueue.addToQueue(
      task: () async {
        await CardService.edit(
          id: widget.cardId.toString(),
          isComplete: isComplete,
        );
      },
    );
  }

  void _handleSendMessage(
    String text, {
    bool isEdit = false,
    bool isNewMessage = false,
  }) async {
    if (text.trim().isEmpty) {
      setState(() {
        newMessage = false;
        messageEdit = false;
        messageSelect = null;
      });
      return;
    }

    if (isEdit && messageSelect != null) {
      final updatedMessage = messageSelect!.copyWith(
        content: text,
        isEdited: true,
        updatedAt: DateTime.now(),
      );
      messageCtrl.optimisticUpdateMessage(updatedMessage);
      AsyncQueue.addToQueue(
        task: () async {
          await MessageService.edit(
            id: messageSelect!.id.toString(),
            content: text,
          );
        },
      );
      setState(() {
        messageEdit = false;
        messageSelect = null;
      });
    } else if (isNewMessage) {
      AsyncQueue.addToQueue(
        task: () async {
          await MessageService.create(widget.cardId, text);
        },
      );
      setState(() {
        newMessage = false;
      });
    } else {
      AsyncQueue.addToQueue(
        task: () async {
          await MessageService.create(widget.cardId, text);
        },
      );
      setState(() {
        newMessage = false;
        messageEdit = false;
        messageSelect = null;
      });
    }
  }

  // Calculate menu width based on screen size
  double _calculateWidth(BuildContext context) {
    final screenWidth = widthContext(context);
    if (screenWidth > 1120) return 1080;
    if (screenWidth > 640) return 600;
    return screenWidth - 12;
  }

  int _handleCountMember(BuildContext context, int count, CardModel card) {
    final screenWidth = widthContext(context);

    double availableWidth;

    if (screenWidth < 640) {
      // برای موبایل
      final double menuWidth = screenWidth - 48; // کل عرض منو
      final double innerPadding = 16.0 * 2; // پدینگ دو طرف
      final double addIconWidth = 32.0; // عرض دکمه اضافه
      final double dateBoxWidth = (card.dueAt != null || card.startAt != null)
          ? 175 +
                16 // عرض تاریخ + فاصله سمت چپ
          : 0;

      availableWidth = menuWidth - innerPadding - addIconWidth - dateBoxWidth;
    } else {
      // برای دسکتاپ (عرض منو 600)
      final double menuWidth = 600.0;
      final double innerPadding = 16.0 * 2; // پدینگ دو طرف
      final double addIconWidth = 32.0; // عرض دکمه اضافه
      final double dateBoxWidth = (card.dueAt != null || card.startAt != null)
          ? 175 +
                16 // عرض تاریخ + فاصله سمت چپ
          : 0;

      availableWidth = menuWidth - innerPadding - addIconWidth - dateBoxWidth;
    }

    const double profileItemWidth = 32.0; // عرض هر پروفایل
    const double spacing = 4.0; // فاصله بین پروفایل‌ها

    // محاسبه تعداد پروفایل‌هایی که جا می‌شوند
    int maxVisible = 0;
    double currentWidth = 0;

    for (int i = 0; i < count; i++) {
      currentWidth += profileItemWidth;
      if (i > 0) currentWidth += spacing; // بعد از اولین آیتم فاصله اضافه کن

      if (currentWidth <= availableWidth) {
        maxVisible = i + 1;
      } else {
        break;
      }
    }

    // حداقل 2 نفر و حداکثر 7 نفر نشان بده
    maxVisible = maxVisible.clamp(0, 7);

    return maxVisible;
  }

  bool _shouldShowDate(List<MessageModel> messages, int index) {
    if (index == 0) return true;
    final currentMessage = messages[index];
    final previousMessage = messages[index - 1];
    return !_isSameDay(
      currentMessage.createdAt.toLocal(),
      previousMessage.createdAt.toLocal(),
    );
  }

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
