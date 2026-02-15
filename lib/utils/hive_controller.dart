import 'dart:async';
import 'dart:convert';
import 'package:flow/utils/hive_adapters.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flow/model/team.dart';
import 'package:flow/model/board.dart';
import 'package:flow/model/list.dart';
import 'package:flow/model/card.dart';
import 'package:flow/model/team_members.dart';
import 'package:flow/model/board_member.dart';
import 'package:flow/model/card_member.dart';
import 'package:flow/model/activities.dart';
import 'package:flow/model/background_board.dart';

class HiveController {
  // Singleton
  static final HiveController instance = HiveController._internal();
  factory HiveController() => instance;
  HiveController._internal();

  // Boxها
  late Box<TeamModel> teamsBox;
  late Box<BoardModel> boardsBox;
  late Box<ListModel> listsBox;
  late Box<CardModel> cardsBox;
  late Box<TeamMemberModel> teamMembersBox;
  late Box<BoardMemberModel> boardMembersBox;
  late Box<CardMemberModel> cardMembersBox;
  late Box<ActivityModel> activitiesBox;
  late Box<BackgroundBoard> backgroundsBox;
  late Box<dynamic> settingsBox; // تغییر به dynamic

  // Streamها برای GetX
  final _teamsStream = StreamController<List<TeamModel>>.broadcast();
  final _boardsStream = StreamController<List<BoardModel>>.broadcast();
  final _listsStream = StreamController<List<ListModel>>.broadcast();
  final _cardsStream = StreamController<List<CardModel>>.broadcast();
  final _teamMembersStream = StreamController<List<TeamMemberModel>>.broadcast();
  final _boardMembersStream = StreamController<List<BoardMemberModel>>.broadcast();
  final _cardMembersStream = StreamController<List<CardMemberModel>>.broadcast();
  final _activitiesStream = StreamController<List<ActivityModel>>.broadcast();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    try {
      await Hive.initFlutter();

      // Register Adapters
      HiveAdapters.register();

      // Open Boxes
      teamsBox = await Hive.openBox<TeamModel>('teams');
      boardsBox = await Hive.openBox<BoardModel>('boards');
      listsBox = await Hive.openBox<ListModel>('lists');
      cardsBox = await Hive.openBox<CardModel>('cards');
      teamMembersBox = await Hive.openBox<TeamMemberModel>('team_members');
      boardMembersBox = await Hive.openBox<BoardMemberModel>('board_members');
      cardMembersBox = await Hive.openBox<CardMemberModel>('card_members');
      activitiesBox = await Hive.openBox<ActivityModel>('activities');
      backgroundsBox = await Hive.openBox<BackgroundBoard>('backgrounds');
      settingsBox = await Hive.openBox<dynamic>('settings'); // تغییر به dynamic

      _initialized = true;
      _startWatchingBoxes();

      print('''
      ✅ Hive Initialized Successfully
      📊 Initial Stats:
        Teams: ${teamsBox.length}
        Boards: ${boardsBox.length}
        Lists: ${listsBox.length}
        Cards: ${cardsBox.length}
        Team Members: ${teamMembersBox.length}
        Board Members: ${boardMembersBox.length}
        Card Members: ${cardMembersBox.length}
        Activities: ${activitiesBox.length}
        Backgrounds: ${backgroundsBox.length}
      ''');
    } catch (e) {
      print('❌ Hive Init Error: $e');
      rethrow;
    }
  }

  // ==================== TEAM METHODS ====================
  Future<void> saveTeam(TeamModel team) async {
    await teamsBox.put(team.id, team);
    _teamsStream.add(getAllTeams());
  }

  Future<void> saveTeams(List<TeamModel> teams) async {
    for (var team in teams) {
      await teamsBox.put(team.id, team);
    }
    _teamsStream.add(getAllTeams());
  }

  List<TeamModel> getAllTeams() => teamsBox.values.toList();

  TeamModel? getTeamById(int id) => teamsBox.get(id);

  Future<void> deleteTeam(int id) async {
    await teamsBox.delete(id);
    _teamsStream.add(getAllTeams());
  }

  Stream<List<TeamModel>> watchTeams() => _teamsStream.stream;

  // ==================== BOARD METHODS ====================
  Future<void> saveBoard(BoardModel board) async {
    await boardsBox.put(board.id, board);
    _boardsStream.add(getAllBoards());
  }

  Future<void> saveBoards(List<BoardModel> boards) async {
    for (var board in boards) {
      await boardsBox.put(board.id, board);
    }
    _boardsStream.add(getAllBoards());
  }

  List<BoardModel> getAllBoards() => boardsBox.values.toList();

  BoardModel? getBoardById(int id) => boardsBox.get(id);

  List<BoardModel> getBoardsByTeam(int teamId) {
    return boardsBox.values.where((board) => board.teamId == teamId).toList();
  }

  List<BoardModel> getArchivedBoardsByTeam(int teamId) {
    return getBoardsByTeam(teamId)
        .where((board) => board.deletedAt != null)
        .toList();
  }

  Stream<List<BoardModel>> watchBoards() => _boardsStream.stream;

  // ==================== LIST METHODS ====================
  Future<void> saveList(ListModel list) async {
    await listsBox.put(list.id, list);
    _listsStream.add(getAllLists());
  }

  Future<void> saveLists(List<ListModel> lists) async {
    for (var list in lists) {
      await listsBox.put(list.id, list);
    }
    _listsStream.add(getAllLists());
  }

  List<ListModel> getAllLists() => listsBox.values.toList();

  List<ListModel> getListsByBoard(int boardId) {
    return listsBox.values.where((list) => list.boardId == boardId).toList();
  }

  List<ListModel> getArchivedListsByBoard(int boardId) {
    return getListsByBoard(boardId)
        .where((list) => list.deletedAt != null)
        .toList();
  }

  Stream<List<ListModel>> watchLists() => _listsStream.stream;

  // ==================== CARD METHODS ====================
  Future<void> saveCard(CardModel card) async {
    await cardsBox.put(card.id, card);
    _cardsStream.add(getAllCards());
  }

  Future<void> saveCards(List<CardModel> cards) async {
    for (var card in cards) {
      await cardsBox.put(card.id, card);
    }
    _cardsStream.add(getAllCards());
  }

  List<CardModel> getAllCards() => cardsBox.values.toList();

  CardModel? getCardById(int id) => cardsBox.get(id);

  List<CardModel> getCardsByList(int listId) {
    return cardsBox.values.where((card) => card.itemListId == listId).toList();
  }

  List<CardModel> getArchivedCardsByBoard(int boardId) {
    final lists = getListsByBoard(boardId);
    final listIds = lists.map((list) => list.id).toSet();

    return cardsBox.values
        .where(
          (card) => listIds.contains(card.itemListId) && card.deletedAt != null,
        )
        .toList();
  }

  Stream<List<CardModel>> watchCards() => _cardsStream.stream;

  // ==================== TEAM MEMBER METHODS ====================
  Future<void> saveTeamMember(TeamMemberModel member) async {
    await teamMembersBox.put(member.id, member);
    _teamMembersStream.add(getAllTeamMembers());
  }

  Future<void> saveTeamMembers(List<TeamMemberModel> members) async {
    for (var member in members) {
      await teamMembersBox.put(member.id, member);
    }
    _teamMembersStream.add(getAllTeamMembers());
  }

  List<TeamMemberModel> getAllTeamMembers() => teamMembersBox.values.toList();

  TeamMemberModel? getTeamMemberById(int id) => teamMembersBox.get(id);

  List<TeamMemberModel> getTeamMembersByTeam(int teamId) {
    return teamMembersBox.values
        .where((member) => member.teamid == teamId)
        .toList();
  }

  Future<void> deleteTeamMember(int id) async {
    await teamMembersBox.delete(id);
    _teamMembersStream.add(getAllTeamMembers());
  }

  Stream<List<TeamMemberModel>> watchTeamMembers() => _teamMembersStream.stream;

  // ==================== BOARD MEMBER METHODS ====================
  Future<void> saveBoardMember(BoardMemberModel member) async {
    await boardMembersBox.put(member.id, member);
    _boardMembersStream.add(getAllBoardMembers());
  }

  Future<void> saveBoardMembers(List<BoardMemberModel> members) async {
    for (var member in members) {
      await boardMembersBox.put(member.id, member);
    }
    _boardMembersStream.add(getAllBoardMembers());
  }

  List<BoardMemberModel> getAllBoardMembers() => boardMembersBox.values.toList();

  BoardMemberModel? getBoardMemberById(int id) => boardMembersBox.get(id);

  List<BoardMemberModel> getBoardMembersByBoard(int boardId) {
    return boardMembersBox.values
        .where((member) => member.boardId == boardId)
        .toList();
  }

  List<BoardMemberModel> getBoardMembersByUser(int userId) {
    return boardMembersBox.values
        .where((member) => member.userId == userId)
        .toList();
  }

  Future<void> deleteBoardMember(int id) async {
    await boardMembersBox.delete(id);
    _boardMembersStream.add(getAllBoardMembers());
  }

  Stream<List<BoardMemberModel>> watchBoardMembers() => _boardMembersStream.stream;

  // ==================== CARD MEMBER METHODS ====================
  Future<void> saveCardMember(CardMemberModel member) async {
    await cardMembersBox.put(member.id, member);
    _cardMembersStream.add(getAllCardMembers());
  }

  Future<void> saveCardMembers(List<CardMemberModel> members) async {
    for (var member in members) {
      await cardMembersBox.put(member.id, member);
    }
    _cardMembersStream.add(getAllCardMembers());
  }

  List<CardMemberModel> getAllCardMembers() => cardMembersBox.values.toList();

  CardMemberModel? getCardMemberById(int id) => cardMembersBox.get(id);

  List<CardMemberModel> getCardMembersByCard(int cardId) {
    return cardMembersBox.values
        .where((member) => member.cardId == cardId)
        .toList();
  }

  Future<void> deleteCardMember(int id) async {
    await cardMembersBox.delete(id);
    _cardMembersStream.add(getAllCardMembers());
  }

  Stream<List<CardMemberModel>> watchCardMembers() => _cardMembersStream.stream;

  // ==================== ACTIVITY METHODS ====================
  Future<void> saveActivity(ActivityModel activity) async {
    await activitiesBox.put(activity.id, activity);
    _activitiesStream.add(getAllActivities());
  }

  Future<void> saveActivities(List<ActivityModel> activities) async {
    for (var activity in activities) {
      await activitiesBox.put(activity.id, activity);
    }
    _activitiesStream.add(getAllActivities());
  }

  List<ActivityModel> getAllActivities() => activitiesBox.values.toList();

  ActivityModel? getActivityById(int id) => activitiesBox.get(id);

  List<ActivityModel> getActivitiesByCard(int cardId) {
    return activitiesBox.values
        .where((activity) => activity.cardId == cardId)
        .toList();
  }

  List<ActivityModel> getActivitiesByBoard(int boardId) {
    return activitiesBox.values
        .where((activity) => activity.boardId == boardId)
        .toList();
  }

  Future<void> deleteActivity(int id) async {
    await activitiesBox.delete(id);
    _activitiesStream.add(getAllActivities());
  }

  Stream<List<ActivityModel>> watchActivities() => _activitiesStream.stream;

  // ==================== BACKGROUND METHODS ====================
  Future<void> saveBackground(BackgroundBoard background) async {
    await backgroundsBox.put(background.id, background);
  }

  BackgroundBoard? getBackgroundById(int id) => backgroundsBox.get(id);

  List<BackgroundBoard> getAllBackgrounds() => backgroundsBox.values.toList();

  // ==================== SETTINGS METHODS ====================
  Future<void> setSyncToken(int token) async {
    try {
      final settings = _getSettingsMap();
      settings['sync_token'] = token;
      await settingsBox.put('settings', settings);
    } catch (e) {
      print('⚠️ Error saving sync token: $e');
      await settingsBox.put('settings', {'sync_token': token});
    }
  }

  int getSyncToken() {
    try {
      final settings = settingsBox.get('settings');
      if (settings != null) {
        if (settings is Map) {
          final token = settings['sync_token'];
          if (token is int) return token;
          if (token is String) return int.tryParse(token) ?? 0;
        } else if (settings is int) {
          return settings;
        } else if (settings is String) {
          return int.tryParse(settings) ?? 0;
        }
      }
    } catch (e) {
      print('⚠️ Error getting sync token: $e');
    }
    
    return 0;
  }

  Future<void> setCurrentTeam(int teamId) async {
    try {
      final settings = _getSettingsMap();
      settings['current_team_id'] = teamId;
      await settingsBox.put('settings', settings);
      print('✅ Current team saved: $teamId');
    } catch (e) {
      print('⚠️ Error saving current team: $e');
      // روش جایگزین
      await settingsBox.put('settings', {'current_team_id': teamId});
    }
  }

  int? getCurrentTeam() {
    try {
      final settings = settingsBox.get('settings');
      if (settings != null) {
        if (settings is Map) {
          final teamId = settings['current_team_id'];
          if (teamId is int) return teamId;
          if (teamId is String) return int.tryParse(teamId);
        } else if (settings is int) {
          return settings;
        } else if (settings is String) {
          return int.tryParse(settings);
        }
      }
    } catch (e) {
      print('⚠️ Error getting current team: $e');
    }
    
    return null;
  }

 Map<String, dynamic> _getSettingsMap() {
  try {
    final settings = settingsBox.get('settings');
    if (settings != null) {
      // اگر settings از نوع Map باشه
      if (settings is Map) {
        final Map<String, dynamic> result = {};
        // تبدیل کلیدها به String
        settings.forEach((key, value) {
          final stringKey = key.toString();
          result[stringKey] = value;
        });
        return result;
      }
      // اگر settings از نوع String باشه (مثلاً JSON)
      else if (settings is String) {
        try {
          final decoded = jsonDecode(settings);
          if (decoded is Map) {
            final Map<String, dynamic> result = {};
            decoded.forEach((key, value) {
              result[key.toString()] = value;
            });
            return result;
          }
        } catch (e) {
          print('⚠️ Error decoding settings JSON: $e');
        }
      }
      // اگر settings از نوع int یا چیز دیگه باشه
      else {
        return {'value': settings};
      }
    }
  } catch (e) {
    print('⚠️ Error parsing settings map: $e');
  }
  
  return {};
}

  // ==================== HELPER METHODS ====================
  void _startWatchingBoxes() {
    teamsBox.watch().listen((_) => _teamsStream.add(getAllTeams()));
    boardsBox.watch().listen((_) => _boardsStream.add(getAllBoards()));
    listsBox.watch().listen((_) => _listsStream.add(getAllLists()));
    cardsBox.watch().listen((_) => _cardsStream.add(getAllCards()));
    teamMembersBox.watch().listen((_) => _teamMembersStream.add(getAllTeamMembers()));
    boardMembersBox.watch().listen((_) => _boardMembersStream.add(getAllBoardMembers()));
    cardMembersBox.watch().listen((_) => _cardMembersStream.add(getAllCardMembers()));
    activitiesBox.watch().listen((_) => _activitiesStream.add(getAllActivities()));
  }

  bool hasData() => teamsBox.isNotEmpty || 
                    boardsBox.isNotEmpty || 
                    listsBox.isNotEmpty || 
                    cardsBox.isNotEmpty;

  Map<String, int> getStats() {
    return {
      'teams': teamsBox.length,
      'boards': boardsBox.length,
      'lists': listsBox.length,
      'cards': cardsBox.length,
      'team_members': teamMembersBox.length,
      'board_members': boardMembersBox.length,
      'card_members': cardMembersBox.length,
      'activities': activitiesBox.length,
      'backgrounds': backgroundsBox.length,
    };
  }

  Future<void> clearAll() async {
    await teamsBox.clear();
    await boardsBox.clear();
    await listsBox.clear();
    await cardsBox.clear();
    await teamMembersBox.clear();
    await boardMembersBox.clear();
    await cardMembersBox.clear();
    await activitiesBox.clear();
    await backgroundsBox.clear();
    await settingsBox.clear();

    _teamsStream.add([]);
    _boardsStream.add([]);
    _listsStream.add([]);
    _cardsStream.add([]);
    _teamMembersStream.add([]);
    _boardMembersStream.add([]);
    _cardMembersStream.add([]);
    _activitiesStream.add([]);
  }

  Future<void> close() async {
    await teamsBox.close();
    await boardsBox.close();
    await listsBox.close();
    await cardsBox.close();
    await teamMembersBox.close();
    await boardMembersBox.close();
    await cardMembersBox.close();
    await activitiesBox.close();
    await backgroundsBox.close();
    await settingsBox.close();

    _teamsStream.close();
    _boardsStream.close();
    _listsStream.close();
    _cardsStream.close();
    _teamMembersStream.close();
    _boardMembersStream.close();
    _cardMembersStream.close();
    _activitiesStream.close();
  }

  // ==================== DELETE METHODS ====================
  Future<void> deleteCard(int id) async {
    await cardsBox.delete(id);
    _cardsStream.add(getAllCards());
    print('🗑️ Card deleted from Hive: $id');
  }

  Future<void> deleteList(int id) async {
    await listsBox.delete(id);
    _listsStream.add(getAllLists());
    print('🗑️ List deleted from Hive: $id');
  }

  Future<void> deleteBoard(int id) async {
    await boardsBox.delete(id);
    _boardsStream.add(getAllBoards());
    print('🗑️ Board deleted from Hive: $id');
  }

  void printDetailedStats() {
    print('''
    📊 Detailed Hive Stats:
      Teams: ${teamsBox.length}
      Boards: ${boardsBox.length}
      Lists: ${listsBox.length}
      Cards: ${cardsBox.length}
      Team Members: ${teamMembersBox.length}
      Board Members: ${boardMembersBox.length}
      Card Members: ${cardMembersBox.length}
      Activities: ${activitiesBox.length}
      Backgrounds: ${backgroundsBox.length}
    ''');
  }
}