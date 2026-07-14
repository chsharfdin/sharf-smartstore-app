import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../auth/login_screen.dart';
import '../orders/order_history_screen.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out', style: TextStyle(color: AppTheme.danger)),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<AuthProvider>().logout();
      if (context.mounted) {
        Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AuthProvider>().profile;

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Column(
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: AppTheme.primaryDark,
                  backgroundImage: (profile?.avatar != null && profile!.avatar!.isNotEmpty)
                      ? NetworkImage(profile.avatar!)
                      : null,
                  child: (profile?.avatar == null || profile!.avatar!.isEmpty)
                      ? const Icon(Icons.person, color: Colors.white, size: 44)
                      : null,
                ),
                const SizedBox(height: 12),
                Text(profile?.fullName ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(profile?.email ?? '', style: TextStyle(color: Colors.grey.shade600)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _menuTile(context, Icons.edit_outlined, 'Edit Profile', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const EditProfileScreen()))),
          _menuTile(context, Icons.receipt_long_outlined, 'Order History', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const OrderHistoryScreen()))),
          _menuTile(context, Icons.lock_outline, 'Change Password', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ChangePasswordScreen()))),
          const Divider(height: 32),
          _menuTile(context, Icons.logout, 'Log Out', () => _confirmLogout(context), color: AppTheme.danger),
        ],
      ),
    );
  }

  Widget _menuTile(BuildContext context, IconData icon, String title, VoidCallback onTap, {Color? color}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon, color: color ?? AppTheme.primaryDark),
        title: Text(title, style: TextStyle(color: color)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
