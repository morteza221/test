import 'dart:async';
import 'dart:convert';

import 'package:flow/config.dart';
import 'package:flow/service/auth.dart';
import 'package:flow/utils/dd.dart';
import 'package:flow/utils/user_service.dart';
import 'package:http/http.dart' as http;

class CardService {
  static Future<void> create(listId, title) async {
    dd(UserService().token);
    final r = await http.post(
      Uri.parse("$url/cards"),
      body: {"item_list_id": listId.toString(), "title": title},
      headers: Auth.header,
    );
  }

  static Future<void> edit({
    required String id,
    String? title,
    String? desc,
    DateTime? startedAt,
    DateTime? dueDate,
    bool? isComplete,
    bool updateStartAt = false,
    bool updateDueDate = false,
  }) async {
    try {
      Map<String, dynamic> body = {
        if (title != null) "title": title,
        if (desc != null) "description": desc,
        if (updateStartAt)
          "start_at": startedAt
              ?.toUtc()
              .toIso8601String(), // اگر null باشد → null می‌فرستد
        if (updateDueDate) "due_date": dueDate?.toUtc().toIso8601String(),
        if (isComplete != null) "is_complete": isComplete ? "1" : "0",
      };
      final r = await http.put(
        Uri.parse("$url/cards/$id"),
        body: jsonEncode(body),
        headers: {...Auth.header, "Content-Type": "application/json"},
      );
      dd(r.statusCode);
    } catch (e) {
      dd(e);
    }
  }

  static Future<void> archive(cardId) async {
    final r = await http.post(
      Uri.parse("$url/cards/$cardId/archive"),
      headers: Auth.header,
    );
    dd(r.statusCode);
  }

  static Future<void> restore(cardId) async {
    final r = await http.post(
      Uri.parse("$url/cards/$cardId/restore"),
      headers: Auth.header,
    );
    dd(r.statusCode);
  }

  static Future<void> delete(cardId) async {
    final r = await http.delete(
      Uri.parse("$url/cards/$cardId"),
      headers: Auth.header,
    );
    dd(r.statusCode);
  }

  static Future<void> move(
  {required  String cardId,
 required   String listId,
    String? position,}
  ) async {
    dd("start");
    final r = await http.put(
      Uri.parse("$url/move-card/$cardId"),
      body: {"item_list_id": listId, "position": position},
      headers: Auth.header,
    );
    dd(r.statusCode);

    dd(jsonDecode(r.body));
  }
}
