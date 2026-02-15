import 'package:flow/model/board.dart';
import 'package:flow/model/team.dart';
import 'package:flow/model/team_members.dart';
import 'package:flow/utils/main_controller.dart';
import 'package:flow/utils/user_service.dart';
import 'package:get/get.dart';

class CheckAccess {
  static final MainController _controller = Get.find<MainController>();
  
  // Helper method to get current user ID
  static int? get _currentUserId => UserService().currentUser?.id;

  // ================= TEAM =================

  /// فقط Owner می‌تواند تیم را حذف کند
  static bool deleteTeam(TeamModel team) {
    return team.roleUser == "owner";
  }

  /// Owner و Admin تیم
  static bool editTeam(int teamId) {
    final team = _controller.getTeamById(teamId);
    if (team == null) return false;

    return team.roleUser == "owner" || team.roleUser == "admin";
  }

  /// افزودن عضو به تیم
  static bool addTeamMember(int teamId) {
    return editTeam(teamId);
  }

  /// بررسی آیا کاربر می‌تواند عضو را از تیم حذف کند
  static bool canRemoveTeamMember({
    required TeamModel team,
    required TeamMemberModel targetMember,
  }) {
    final currentUserId = _currentUserId;
    if (currentUserId == null) return false;
    
    final targetUserId = targetMember.userid;

    // 1. کاربر می‌تواند خودش را حذف کند (خروج از تیم)
    if (currentUserId == targetUserId) {
      // اما مالک نمی‌تواند خودش را حذف کند
      if (currentUserId == team.ownerId) {
        return false;
      }
      return true;
    }

    // 2. مالک می‌تواند هر کسی را حذف کند (به جز خودش که در بالا چک شد)
    if (team.roleUser == "owner") {
      return true;
    }

    // 3. مدیر می‌تواند فقط کاربران عادی (member) را حذف کند
    final currentUserRole = team.roleUser;
    if (currentUserRole == "admin" && targetMember.role == "member") {
      return true;
    }

    return false;
  }

  /// بررسی آیا کاربر می‌تواند نقش عضو را تغییر دهد
  static bool canChangeTeamMemberRole({
    required TeamModel team,
    required TeamMemberModel targetMember,
  }) {
    final currentUserId = _currentUserId;
    if (currentUserId == null) return false;
    
    final targetUserId = targetMember.userid;

    // 1. فقط مالک می‌تواند نقش اعضا را تغییر دهد
    if (team.roleUser != "owner") {
      return false;
    }

    // 2. مالک نمی‌تواند نقش خودش را تغییر دهد
    if (currentUserId == targetUserId) {
      return false;
    }
    return true;
  }

  // ================= BOARD =================

  /// ویرایش برد
  static bool editBoard(int boardId) {
    final board = _controller.getBoardById(boardId);
    if (board == null) return false;

    // اگر کاربر نقش admin در برد دارد
    if (board.role == "admin") return true;
    
    // چک نقش در تیم
    final team = _controller.getTeamById(board.teamId);
    if (team == null) return false;
    
    return team.roleUser == "owner" || team.roleUser == "admin";
  }

  /// حذف برد
  static bool deleteBoard(int boardId) {
    final board = _controller.getBoardById(boardId);
    if (board == null) return false;

    // فقط مالک یا admin تیم می‌توانند برد را حذف کنند
    final team = _controller.getTeamById(board.teamId);
    if (team == null) return false;
    
    return team.roleUser == "owner" || team.roleUser == "admin";
  }

  /// افزودن عضو به برد
  static bool addBoardMember(int boardId) {
    return editBoard(boardId);
  }

  /// تغییر نقش عضو برد
  static bool changeBoardMemberRole(int boardId) {
    return editBoard(boardId);
  }

  /// خروج از برد (همه می‌توانند)
  static bool leaveBoard() => true;

  // ================= CARD =================

  /// ایجاد کارت
  static bool createCard(int boardId) {
    // برای ایجاد کارت، کاربر باید اجازه ویرایش برد را داشته باشد
    return editBoard(boardId);
  }

  /// ویرایش کارت - نسخه ساده‌شده
  static bool editCardSimple(int boardId) {
    // در نسخه ساده، فقط کسانی که می‌توانند برد را ویرایش کنند می‌توانند کارت را هم ویرایش کنند
    return editBoard(boardId);
  }

  /// ویرایش کارت - نسخه پیشرفته
  static bool editCardAdvanced({
    required int boardId,
    required int cardId,
  }) {
    final currentUserId = _currentUserId;
    if (currentUserId == null) return false;
    
    final board = _controller.getBoardById(boardId);
    if (board == null) return false;

    // 1. چک نقش در برد
    if (board.role == "admin") return true;
    
    // 2. چک نقش در تیم
    final team = _controller.getTeamById(board.teamId);
    if (team != null && (team.roleUser == "owner" || team.roleUser == "admin")) {
      return true;
    }
    
    // 3. چک visibility برد
    switch (board.visibility) {
      case "private":
        // برای private باید عضو برد باشی
        // اینجا نیاز به getBoardMembersByBoard داریم
        return false; // موقتاً false
        
      case "team":
        // برای team باید عضو تیم باشی
        final isTeamMember = _isUserInTeam(team?.id, currentUserId);
        return isTeamMember;
        
      case "public":
        // public برای همه قابل ویرایش است
        return true;
        
      default:
        return false;
    }
  }

  /// حذف کارت
  static bool deleteCard(int boardId) {
    // حذف کارت همان شرایط ویرایش برد را دارد
    return editBoard(boardId);
  }

  /// افزودن عضو به کارت
  static bool addCardMember(int boardId) {
    return editBoard(boardId);
  }

  // ================= HELPER METHODS =================
  
  /// بررسی آیا کاربر در تیم عضو است
  static bool _isUserInTeam(int? teamId, int userId) {
    if (teamId == null) return false;
    
    // اینجا نیاز به متدی داریم که اعضای تیم را برگرداند
    // فعلاً true برمی‌گردانیم (برای تست)
    return true;
    
    // در آینده این متد را کامل کنید:
    // final teamMembers = _controller.getTeamMembersByTeam(teamId);
    // return teamMembers.any((member) => member.userid == userId);
  }

  /// بررسی آیا کاربر در برد عضو است
  static bool _isUserInBoard(int boardId, int userId) {
    // اینجا نیاز به متدی داریم که اعضای برد را برگرداند
    // فعلاً true برمی‌گردانیم (برای تست)
    return true;
    
    // در آینده این متد را کامل کنید:
    // final boardMembers = _controller.getBoardMembersByBoard(boardId);
    // return boardMembers.any((member) => member.userId == userId);
  }

  /// بررسی دسترسی کاربر به برد بر اساس visibility
  static bool canAccessBoard(int boardId) {
    final currentUserId = _currentUserId;
    if (currentUserId == null) return false;
    
    final board = _controller.getBoardById(boardId);
    if (board == null) return false;
    
    switch (board.visibility) {
      case "private":
        return _isUserInBoard(boardId, currentUserId);
        
      case "team":
        final team = _controller.getTeamById(board.teamId);
        return _isUserInTeam(team?.id, currentUserId);
        
      case "public":
        return true;
        
      default:
        return false;
    }
  }
}