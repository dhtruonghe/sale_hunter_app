import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/shopping_list_viewmodel.dart';
import 'auth_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ShoppingListViewModel>();
    final isLoggedIn = vm.currentUserId != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hồ sơ cá nhân', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      // Bật công tắc: Nếu đã login thì hiện Profile, chưa thì hiện form Yêu cầu
      body: isLoggedIn ? _buildProfileData(context, vm) : _buildGuestPrompt(context),
    );
  }

  // GIAO DIỆN 1: KHI CHƯA ĐĂNG NHẬP (KHÁCH)
  Widget _buildGuestPrompt(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.account_circle, size: 100, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            const Text('Bạn đang sử dụng ẩn danh', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text(
              'Đăng ký tài khoản để lưu trữ danh sách sắm Tết vĩnh viễn và đồng bộ trên nhiều thiết bị.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen(isLoginMode: true))),
                    child: const Text('Đăng nhập'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AuthScreen(isLoginMode: false))),
                    child: const Text('Đăng ký'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  // GIAO DIỆN 2: KHI ĐÃ ĐĂNG NHẬP
  Widget _buildProfileData(BuildContext context, ShoppingListViewModel vm) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Theme.of(context).primaryColor,
                  child: Text(
                    vm.currentUserName?.substring(0, 1).toUpperCase() ?? 'U',
                    style: const TextStyle(fontSize: 32, color: Colors.white),
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(vm.currentUserName ?? 'Người dùng', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Mã ID: ${vm.currentUserId?.substring(0, 8)}...', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                )
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // Nút Đăng xuất
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text('Đăng xuất', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          tileColor: Colors.red.withOpacity(0.1),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onTap: () {
            _showLogoutConfirmDialog(context);
          },
        )
      ],
    );
  }

  void _showLogoutConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () {
              context.read<ShoppingListViewModel>().logout();
              Navigator.pop(ctx);
            },
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }
}