// 登录页：欢迎引导 + 表单校验 + 首次 / 再次登录
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../services/login_service.dart';

class LoginPage extends StatefulWidget {
  static const routeName = '/login';
  const LoginPage({super.key});

  @override State<LoginPage> createState() => _State();
}

class _State extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nickCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  int _step = 0;   // 0→欢迎；1→表单

  @override void dispose() { _nickCtrl.dispose(); _emailCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_step == 0) {
      // ---- 欢迎页 ----
      return Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              children: [
                const Spacer(),
                // Logo
                Container(
                  width: 108, height: 108,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.auto_awesome_rounded, size: 56, color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 28),
                Text('心流', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: theme.colorScheme.primary)),
                const SizedBox(height: 4),
                Text('FocusFlow', style: TextStyle(fontSize: 14, color: Colors.grey.shade500, letterSpacing: 6)),
                const SizedBox(height: 24),
                Text('专注计时 · 习惯打卡 · 心情记录',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700), textAlign: TextAlign.center),
                const Spacer(),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  onPressed: () => setState(() => _step = 1),
                  child: const Text('开始使用', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () async {
                    // 跳过登录（自动生成匿名昵称）
                    final anon = '访客${DateTime.now().millisecondsSinceEpoch % 1000}';
                    await LoginService.instance.login(nickname: anon);
                    if (context.mounted) {
                      context.read<AppState>().setUser(LoginService.instance.user);
                      Navigator.pushReplacementNamed(context, '/shell');
                    }
                  },
                  child: Text('稍后再说，先逛逛', style: TextStyle(color: Colors.grey.shade600)),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      );
    }

    // ---- 表单页 ----
    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('欢迎加入', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: theme.colorScheme.primary)),
                const SizedBox(height: 6),
                Text('先告诉我们怎么称呼你吧', style: TextStyle(color: Colors.grey.shade500)),
                const SizedBox(height: 32),
                // 昵称
                TextFormField(
                  controller: _nickCtrl,
                  decoration: InputDecoration(
                    labelText: '昵称 *',
                    hintText: '例如：小明',
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return '请输入昵称';
                    if (v.trim().length > 12) return '昵称不超过 12 字';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // 邮箱（可选，表单但不是登录用）
                TextFormField(
                  controller: _emailCtrl,
                  decoration: InputDecoration(
                    labelText: '邮箱（可选）',
                    hintText: '用于导出数据时标记身份',
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    final re = RegExp(r'^[\w\.-]+@[\w\.-]+\.\w+$');
                    if (!re.hasMatch(v.trim())) return '邮箱格式不正确';
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                      : const Text('完成登录', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 12),
                Text(
                  '所有数据保存在本地，我们不会上传任何信息。',
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final u = await LoginService.instance.login(
        nickname: _nickCtrl.text,
        email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      );
      if (!mounted) return;
      context.read<AppState>().setUser(u);
      Navigator.pushReplacementNamed(context, '/shell');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}
