import 'dart:async';
import 'package:flow/config.dart';
import 'package:flow/model/message.dart';
import 'package:flow/model/message_changes.dart';
import 'package:flow/service/polling.dart';
import 'package:flow/utils/message_hive_controller.dart';
import 'package:get/get.dart';

class MessageController extends GetxController {
  final MessageHiveController hive = MessageHiveController.instance;
  
  Timer? _messagePollTimer;

  // Observable State
  final RxMap<int, List<MessageModel>> messagesByCard = <int, List<MessageModel>>{}.obs;
  final RxMap<int, MessageModel> messagesMap = <int, MessageModel>{}.obs;
  final RxInt messageSyncToken = 0.obs;
  final RxMap<int, DateTime> lastVisitTimeByCard = <int, DateTime>{}.obs;

  // =============== INITIALIZATION ===============

  @override
  void onInit() {
    super.onInit();
    _initialize();
  }

  Future<void> _initialize() async {
    await hive.init();
    await _loadFromHive();
    await loadInitialMessages();
    _startPolling();
    _setupHiveListeners();
  }

  Future<void> _loadFromHive() async {
    print('📂 Loading messages from Hive...');
    
    // بارگذاری همه پیام‌ها
    final allMessages = hive.getAllMessages();
    messagesMap.clear();
    for (var message in allMessages) {
      messagesMap[message.id] = message;
    }
    
    // بارگذاری پیام‌های گروه‌بندی شده
    messagesByCard.value = hive.getAllMessagesByCard();
    
    // بارگذاری syncToken
    messageSyncToken.value = hive.getMessageSyncToken();
    
    // بارگذاری آخرین بازدیدها
    _loadLastVisits();
    
    print('✅ Messages loaded from Hive: ${messagesMap.length} messages');
  }

  void _loadLastVisits() {
    // اینجا می‌تونیم lastVisitها رو از طریق hive واکشی کنیم
    // فعلاً از hive استفاده نمی‌کنیم چون lastVisitها در hive ذخیره می‌شن
  }

  void _setupHiveListeners() {
    hive.watchMessages().listen((messages) {
      _updateFromHive(messages);
    });
  }

  void _updateFromHive(List<MessageModel> messages) {
    // به‌روزرسانی messagesMap
    messagesMap.clear();
    for (var message in messages) {
      messagesMap[message.id] = message;
    }
    
    // به‌روزرسانی messagesByCard
    messagesByCard.value = hive.getAllMessagesByCard();
    
    update();
    print('🔄 Messages updated from Hive listener');
  }

  @override
  void onClose() {
    _messagePollTimer?.cancel();
    _messagePollTimer = null;
    hive.close();
    print('🛑 Message polling stopped');
    super.onClose();
  }

  // =============== DATA LOADING ===============

  Future<void> loadInitialMessages() async {
    try {
      final changes = await PollingService.fetchChangesMessages(
        messageSyncToken.value,
      );
      
      messageSyncToken.value = changes.syncToken;
      await hive.setMessageSyncToken(changes.syncToken);

      // پردازش پیام‌های جدید
      if (changes.messages.isNotEmpty) {
        await hive.saveMessages(changes.messages);
        for (var message in changes.messages) {
          _addToMaps(message);
        }
      }

      // پردازش پیام‌های حذف شده
      if (changes.deletedMessages.isNotEmpty) {
        await _processDeletedMessagesFromHive(changes.deletedMessages);
      }

      print('✅ Initial messages loaded. Sync token: ${messageSyncToken.value}');
    } catch (e) {
      print('❌ Error loading initial messages: $e');
    }
  }

  Future<void> _processDeletedMessagesFromHive(List<int> deletedMessageIds) async {
    for (var messageId in deletedMessageIds) {
      await hive.deleteMessage(messageId);
      _removeFromMaps(messageId);
    }
  }

  // =============== MESSAGE METHODS ===============

  List<MessageModel> getMessagesByCard(int cardId) {
    return messagesByCard[cardId] ?? [];
  }

  MessageModel? getMessageById(int messageId) {
    return messagesMap[messageId];
  }

  List<MessageModel> getRecentMessagesByUser(int userId, {int limit = 20}) {
    final List<MessageModel> result = [];

    for (final message in messagesMap.values) {
      if (message.senderId == userId) {
        result.add(message);
        if (result.length >= limit) break;
      }
    }

    return result;
  }

  // =============== MESSAGE OPTIMISTIC UPDATE ===============

  void optimisticUpdateMessage(MessageModel updatedMessage) async {
    final messageId = updatedMessage.id;
    final oldMessage = messagesMap[messageId];

    if (oldMessage == null) return;

    // ذخیره در Hive
    await hive.saveMessage(updatedMessage);

    // به‌روزرسانی در messagesMap
    messagesMap[messageId] = updatedMessage;

    // اگر cardId تغییر کرده باشد
    final oldCardId = oldMessage.cardId;
    final newCardId = updatedMessage.cardId;

    if (oldCardId != newCardId) {
      // حذف از card قدیم
      if (messagesByCard.containsKey(oldCardId)) {
        messagesByCard[oldCardId]?.removeWhere((m) => m.id == messageId);
      }

      // اضافه به card جدید
      messagesByCard[newCardId] ??= [];
      messagesByCard[newCardId]!.removeWhere((m) => m.id == messageId);
      messagesByCard[newCardId]!.add(updatedMessage);

      // مرتب‌سازی
      messagesByCard[newCardId]!.sort(
        (a, b) => b.createdAt.compareTo(a.createdAt),
      );
    } else {
      // اگر card تغییر نکرده، فقط پیام رو در card فعلی به‌روز کن
      if (messagesByCard.containsKey(oldCardId)) {
        final index = messagesByCard[oldCardId]!.indexWhere(
          (m) => m.id == messageId,
        );
        if (index != -1) {
          messagesByCard[oldCardId]![index] = updatedMessage;
        }
      }
    }

    update();
    print('🔄 Message updated optimistically: ${messageId}');
  }

  void replaceTempMessage(int tempId, MessageModel serverMessage) async {
    // 1. حذف پیام موقت از Hive
    await hive.deleteMessage(tempId);
    
    // 2. ذخیره پیام سرور در Hive
    await hive.saveMessage(serverMessage);

    // 3. حذف از messagesMap
    messagesMap.remove(tempId);

    // 4. حذف از messagesByCard
    final cardId = serverMessage.cardId;
    if (messagesByCard.containsKey(cardId)) {
      messagesByCard[cardId]?.removeWhere((m) => m.id == tempId);
    }

    // 5. اضافه کردن پیام سرور
    _addToMaps(serverMessage);

    update();
    print('🔄 Temp message replaced: $tempId → ${serverMessage.id}');
  }

  void updateMessageId(int oldId, int newId) async {
    final message = messagesMap[oldId];
    if (message != null) {
      // حذف قدیمی از Hive
      await hive.deleteMessage(oldId);
      
      // اضافه کردن جدید با ID درست
      final updatedMessage = message.copyWith(id: newId);
      await hive.saveMessage(updatedMessage);
      
      // حذف از مپ‌ها
      _removeFromMaps(oldId);
      
      // اضافه به مپ‌ها
      _addToMaps(updatedMessage);

      update();
      print('🔄 Message ID updated: $oldId → $newId');
    }
  }

  // ارسال پیام جدید (اپتیمایز)
  Future<MessageModel> sendMessageOptimistic({
    required String content,
    required int senderId,
    required int cardId,
    required String senderName,
    String? senderImage,
    String type = 'text',
  }) async {
    final tempId = -DateTime.now().millisecondsSinceEpoch;

    final newMessage = MessageModel(
      id: tempId,
      type: type,
      content: content,
      senderId: senderId,
      cardId: cardId,
      activityId: null,
      isEdited: false,
      senderName: senderName,
      senderImage: senderImage,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    // ذخیره در Hive
    await hive.saveMessage(newMessage);
    
    // اضافه به مپ‌ها
    _addToMaps(newMessage);
    update();

    print('🔄 Message sent optimistically: $tempId');
    return newMessage;
  }

  // =============== NEW MESSAGES METHODS ===============

  void markCardAsRead(int cardId) async {
    final now = DateTime.now();
    lastVisitTimeByCard[cardId] = now;
    await hive.setCardLastVisit(cardId, now);
    update();
    print('✅ Card marked as read: $cardId');
  }

  int getNewMessagesCount(int cardId) {
    final lastVisit = hive.getCardLastVisit(cardId) ?? lastVisitTimeByCard[cardId];
    if (lastVisit == null) {
      return getMessagesByCard(cardId).length;
    }
    
    final messages = getMessagesByCard(cardId);
    return messages.where((m) => m.createdAt.isAfter(lastVisit)).length;
  }

  List<MessageModel> getNewMessages(int cardId) {
    final lastVisit = hive.getCardLastVisit(cardId) ?? lastVisitTimeByCard[cardId];
    if (lastVisit == null) {
      return getMessagesByCard(cardId);
    }
    
    return getMessagesByCard(cardId)
        .where((m) => m.createdAt.isAfter(lastVisit))
        .toList();
  }

  int getTotalNewMessagesCount() {
    int total = 0;
    for (final cardId in messagesByCard.keys) {
      total += getNewMessagesCount(cardId);
    }
    return total;
  }

  Map<int, int> getCardsWithNewMessages() {
    final Map<int, int> result = {};
    
    for (final cardId in messagesByCard.keys) {
      final newCount = getNewMessagesCount(cardId);
      if (newCount > 0) {
        result[cardId] = newCount;
      }
    }
    
    return result;
  }

  void resetNewMessagesCount(int cardId) async {
     markCardAsRead(cardId);
  }

  void resetAllNewMessagesCounts() async {
    await hive.resetAllLastVisits();
    lastVisitTimeByCard.clear();
    update();
  }

  List<MessageModel> getUnreadMessages() {
    final List<MessageModel> allUnread = [];
    for (final cardId in messagesByCard.keys) {
      allUnread.addAll(getNewMessages(cardId));
    }
    return allUnread;
  }

  bool hasNewMessages(int cardId) {
    return getNewMessagesCount(cardId) > 0;
  }

  MessageModel? getLatestNewMessage() {
    final unreadMessages = getUnreadMessages();
    if (unreadMessages.isEmpty) return null;
    unreadMessages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return unreadMessages.first;
  }

  // =============== POLLING ===============

  void _startPolling() {
    _messagePollTimer?.cancel();
    _messagePollTimer = Timer.periodic(
      Duration(seconds: messagePolling), 
      (_) async => await _fetchMessageChanges(),
    );
    print('🔄 Message polling started every $messagePolling seconds');
  }

  Future<void> _fetchMessageChanges() async {
    try {
      final changes = await PollingService.fetchChangesMessages(
        messageSyncToken.value,
      );

      if (changes.hasChanges) {
        await _processMessageChanges(changes);
      }
    } catch (e) {
      print('❌ Error fetching message changes: $e');
    }
  }

  Future<void> _processMessageChanges(MessageChangesModel changes) async {
    // ذخیره در Hive
    if (changes.messages.isNotEmpty) {
      await hive.saveMessages(changes.messages);
    }
    
    // حذف از Hive
    if (changes.deletedMessages.isNotEmpty) {
      for (var id in changes.deletedMessages) {
        await hive.deleteMessage(id);
      }
    }

    // به‌روزرسانی syncToken
    if (changes.syncToken > 0) {
      messageSyncToken.value = changes.syncToken;
      await hive.setMessageSyncToken(changes.syncToken);
    }

    // به‌روزرسانی مپ‌ها
    _refreshMapsFromHive();

    print('🔄 Message changes applied. New token: ${changes.syncToken}');
  }

  void _refreshMapsFromHive() {
    final allMessages = hive.getAllMessages();
    messagesMap.clear();
    for (var message in allMessages) {
      messagesMap[message.id] = message;
    }
    messagesByCard.value = hive.getAllMessagesByCard();
    update();
  }

  // =============== PRIVATE HELPER METHODS ===============

  void _addToMaps(MessageModel message) {
    messagesMap[message.id] = message;
    
    messagesByCard[message.cardId] ??= [];
    final index = messagesByCard[message.cardId]!.indexWhere(
      (m) => m.id == message.id,
    );
    
    if (index != -1) {
      messagesByCard[message.cardId]![index] = message;
    } else {
      messagesByCard[message.cardId]!.add(message);
    }
    
    messagesByCard[message.cardId]!.sort(
      (a, b) => b.createdAt.compareTo(a.createdAt),
    );
  }

  void _removeFromMaps(int messageId) {
    final message = messagesMap[messageId];
    if (message != null) {
      final cardId = message.cardId;
      if (messagesByCard.containsKey(cardId)) {
        messagesByCard[cardId]?.removeWhere((m) => m.id == messageId);
      }
    }
    messagesMap.remove(messageId);
  }

  int? _findTempMessageId(MessageModel serverMessage) {
    return messagesMap.values
        .where(
          (m) =>
              m.id < 0 &&
              m.cardId == serverMessage.cardId &&
              m.senderId == serverMessage.senderId &&
              m.content == serverMessage.content,
        )
        .map((m) => m.id)
        .cast<int?>()
        .firstWhere((id) => id != null, orElse: () => null);
  }

  // =============== SYNC STATUS ===============

  int get currentMessageSyncToken => messageSyncToken.value;

  // =============== SEARCH & FILTER METHODS ===============

  List<MessageModel> searchMessages(String query) {
    return messagesMap.values
        .where(
          (message) =>
              message.content.toLowerCase().contains(query.toLowerCase()),
        )
        .toList();
  }

  List<MessageModel> getMessagesBySender(int senderId) {
    return messagesMap.values
        .where((message) => message.senderId == senderId)
        .toList();
  }

  List<MessageModel> getMessagesByType(String type) {
    return messagesMap.values
        .where((message) => message.type == type)
        .toList();
  }

  // =============== CLEANUP METHODS ===============

  void clearCardMessages(int cardId) async {
    await hive.deleteMessagesByCard(cardId);
    messagesByCard.remove(cardId);
    messagesMap.removeWhere((_, m) => m.cardId == cardId);
    update();
    print('🗑️ All messages cleared for card: $cardId');
  }

  void clearAllMessages() async {
    await hive.clearAllMessages();
    messagesMap.clear();
    messagesByCard.clear();
    messageSyncToken.value = 0;
    await hive.setMessageSyncToken(0);
    update();
    print('🗑️ All messages cleared');
  }

  void deleteMessage(int messageId) async {
    await hive.deleteMessage(messageId);
    _removeFromMaps(messageId);
    update();
    print('🗑️ Message deleted: $messageId');
  }
}