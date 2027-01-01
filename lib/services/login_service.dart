// 本地登录 —— 仅 SharedPreferences 存昵称/邮箱/首次登录
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String nickname;
  final String? email;
  final int createdAtMillis;

  const UserProfile({required this.nickname, this.email, required this.createdAtMillis});

  Map<String, dynamic> toJson() => {
    'nickname': nickname, 'email': email, 'created_at': createdAtMillis,
  };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    nickname: j['nickname'] as String,
    email: j['email'] as String?,
    createdAtMillis: j['created_at'] as int,
  );
}

class LoginService {
  static final instance = LoginService._();
  LoginService._();

  late final SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  bool get hasUser => _prefs.getString('user_nickname') != null;

  UserProfile? get user {
    final n = _prefs.getString('user_nickname');
    if (n == null) return null;
    return UserProfile(
      nickname: n,
      email: _prefs.getString('user_email'),
      createdAtMillis: _prefs.getInt('user_created_at') ?? 0,
    );
  }

  Future<UserProfile> login({required String nickname, String? email}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _prefs.setString('user_nickname', nickname.trim());
    if (email != null && email.trim().isNotEmpty) {
      await _prefs.setString('user_email', email.trim());
    } else {
      await _prefs.remove('user_email');
    }
    await _prefs.setInt('user_created_at', now);
    return UserProfile(nickname: nickname.trim(), email: email, createdAtMillis: now);
  }

  Future<void> logout() async {
    await _prefs.remove('user_nickname');
    await _prefs.remove('user_email');
    await _prefs.remove('user_created_at');
  }
}
