import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/theme.dart';
import '../providers/auth_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(title: const Text('حسابي')),
      body: ListView(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            color: Colors.white,
            child: Column(
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: AppColors.primaryLight,
                  child: Text(
                    user?.initials ?? '?',
                    style: const TextStyle(color: AppColors.primaryDark, fontSize: 28, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 12),
                Text(user?.fullName ?? '-', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 4),
                Text(user?.roleArabic ?? '', style: const TextStyle(color: AppColors.gray500)),
                const SizedBox(height: 4),
                Text(user?.email ?? '', style: const TextStyle(color: AppColors.gray400, fontSize: 13)),
              ],
            ),
          ),

          const SizedBox(height: 16),

          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('بياناتي الشخصية'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
            tileColor: Colors.white,
          ),
          ListTile(
            leading: const Icon(Icons.beach_access_outlined),
            title: const Text('رصيد الإجازات'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
            tileColor: Colors.white,
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('قسائم الراتب'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
            tileColor: Colors.white,
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('الإعدادات'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
            tileColor: Colors.white,
          ),

          const SizedBox(height: 16),

          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.danger),
            title: const Text('تسجيل الخروج', style: TextStyle(color: AppColors.danger)),
            tileColor: Colors.white,
            onTap: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('تسجيل الخروج'),
                  content: const Text('هل أنت متأكد من تسجيل الخروج؟'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('خروج', style: TextStyle(color: AppColors.danger)),
                    ),
                  ],
                ),
              );
              if (confirm == true) await auth.logout();
            },
          ),
        ],
      ),
    );
  }
}
