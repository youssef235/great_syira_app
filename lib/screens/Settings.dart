import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../cubit/auth/AuthCubit.dart';
import '../../cubit/auth/AuthState.dart';
import '../../cubit/localiza/locall_cubit.dart';
import '../../widgets/CustomAppBar.dart';
import 'EditProfileScreen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void _changeLanguage() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Colors.white,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'اختر اللغة',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFamily: 'Tajawal',
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            _buildLanguageOption('العربية', () => context.read<LocaleCubit>().changeLocale('Arabic')),
            _buildLanguageOption('English', () => context.read<LocaleCubit>().changeLocale('English')),
            _buildLanguageOption('کوردی', () => context.read<LocaleCubit>().changeLocale('Kurdish')),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String title, VoidCallback onTap) {
    return Card(
      elevation: 0,
      color: Colors.grey[100],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Tajawal',
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        onTap: () {
          onTap();
          Navigator.pop(context);
        },
      ),
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'تأكيد',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'Tajawal'),
        ),
        content: Text(
          'هل أنت متأكد أنك تريد تسجيل الخروج؟',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontFamily: 'Tajawal'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'إلغاء',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontFamily: 'Tajawal',
                color: Colors.grey[600],
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<AuthCubit>().logout(context);
              Navigator.pop(ctx);
            },
            child: Text(
              'تسجيل الخروج',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontFamily: 'Tajawal',
                color: Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _support() async {
    final phoneNumber = '+9647817437959';
    final url = Uri.parse('https://wa.me/$phoneNumber');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'لا يمكن فتح واتساب. تأكد من تثبيت التطبيق.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontFamily: 'Tajawal',
              color: Colors.white,
            ),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  void _navigateToEditProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: CustomAppBar(
        title: 'الإعدادات',
        actions: [],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                _buildListTile(
                  icon: Icons.person,
                  color: Colors.purple,
                  title: 'تعديل الملف الشخصي',
                  onTap: _navigateToEditProfile,
                ),
                const Divider(height: 1),
                _buildListTile(
                  icon: Icons.language,
                  color: Colors.blue,
                  title: 'تغيير اللغة',
                  onTap: _changeLanguage,
                ),
                const Divider(height: 1),
                _buildListTile(
                  icon: Icons.logout,
                  color: Colors.red,
                  title: 'تسجيل الخروج',
                  onTap: _logout,
                ),
                const Divider(height: 1),
                _buildListTile(
                  icon: Icons.support_agent,
                  color: Colors.green,
                  title: 'الدعم الفني',
                  onTap: _support,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required Color color,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    );
  }
}