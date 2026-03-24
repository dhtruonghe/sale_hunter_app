import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/shopping_list_viewmodel.dart'; // Chỉnh lại đường dẫn nếu cần

class AuthScreen extends StatefulWidget {
  final bool isLoginMode; // true: Mở form Đăng nhập, false: Mở form Đăng ký

  const AuthScreen({super.key, required this.isLoginMode});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool _isLogin;
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isLogin = widget.isLoginMode; // Nhận trạng thái từ màn Hồ sơ truyền sang
  }

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_usernameCtrl.text.isEmpty || _passwordCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng nhập đủ thông tin!')));
      return;
    }

    setState(() => _isLoading = true);
    final vm = context.read<ShoppingListViewModel>();
    bool success;

    if (_isLogin) {
      success = await vm.login(_usernameCtrl.text, _passwordCtrl.text);
    } else {
      success = await vm.register(_usernameCtrl.text, _passwordCtrl.text);
    }

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (success) {
      Navigator.pop(context); // Thành công thì đóng màn hình này lại, quay về tab Hồ sơ
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isLogin ? '✅ Đăng nhập thành công!' : '🎉 Đăng ký & Đồng bộ dữ liệu thành công!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_isLogin ? '❌ Sai tài khoản hoặc mật khẩu!' : '⚠️ Tên đăng nhập đã tồn tại!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isLogin ? 'Đăng nhập' : 'Đăng ký tài khoản'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_person, size: 80, color: Theme.of(context).primaryColor),
            const SizedBox(height: 24),
            TextField(
              controller: _usernameCtrl,
              decoration: const InputDecoration(
                labelText: 'Tên đăng nhập',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Mật khẩu',
                prefixIcon: Icon(Icons.key),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            // Nút Xác nhận
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                ),
                onPressed: _isLoading ? null : _submit,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_isLogin ? 'ĐĂNG NHẬP' : 'ĐĂNG KÝ NGAY', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),

            // Nút chuyển đổi giữa Đăng nhập / Đăng ký
            TextButton(
              onPressed: () {
                setState(() {
                  _isLogin = !_isLogin; // Lật ngược trạng thái
                });
              },
              child: Text(_isLogin ? 'Chưa có tài khoản? Đăng ký mới' : 'Đã có tài khoản? Đăng nhập'),
            )
          ],
        ),
      ),
    );
  }
}