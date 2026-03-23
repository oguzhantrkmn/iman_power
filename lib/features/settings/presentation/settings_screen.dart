import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../shared/widgets/glass_card.dart';

import '../../../shared/providers/shared_providers.dart';
import '../../../shared/providers/auth_provider.dart';
import '../../../shared/providers/prayer_times_provider.dart';
import '../../../shared/providers/location_provider.dart';
import '../../../shared/providers/dhikr_provider.dart';

/// İmanPower — Settings Screen
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    
    final authState = ref.watch(authStateProvider).value;
    final user = authState?.session?.user;
    final profileQuery = ref.watch(userProfileProvider);
    
    final prayerSettings = ref.watch(prayerCalculationSettingsProvider);
    final cityName = ref.watch(currentCityNameProvider);
    final isHaptic = ref.watch(hapticFeedbackProvider);

    return Container(
        decoration: BoxDecoration(gradient: AppGradients.getAtmosphericGradient(DateTime.now())),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(top: topPadding + 16, left: 20, right: 20, bottom: 8),
                child: Text('Ayarlar', style: AppTextStyles.headlineLarge),
              ),
            ),

            // Profile Section
            SliverToBoxAdapter(
              child: _buildSection('Hesap', [
                if (user == null)
                  _SettingTile(
                    icon: Icons.login_rounded, 
                    title: 'Google ile Giriş Yap', 
                    subtitle: 'Tek tıkla güvenli giriş ve yedekleme', 
                    onTap: _signInWithGoogle,
                  )
                else
                  _SettingTile(
                    icon: Icons.person_outline, 
                    title: profileQuery.value?['display_name'] ?? user.email ?? 'Profil', 
                    subtitle: 'Çıkış Yapmak İçin Dokun', 
                    onTap: () async {
                      await Supabase.instance.client.auth.signOut();
                    }
                  ),
              ])
            ),

            // Prayer Settings
            SliverToBoxAdapter(child: _buildSection('Namaz Ayarları', [
              _SettingTile(icon: Icons.location_on_outlined, title: 'Konum', subtitle: cityName, onTap: () {}),
            ])),

            // Notifications (Premium)
            SliverToBoxAdapter(child: _buildSection('Bildirimler', [
              _SettingTile(icon: Icons.notifications_none, title: 'Bildirimler', subtitle: 'Namaz vakti uyarıları (Premium 👑)', onTap: _showPremiumDialog),
              _SettingTile(icon: Icons.tune_rounded, title: 'Vakit Bildirimleri', subtitle: 'Her vakit için ayrı ayarla (Premium 👑)', onTap: _showPremiumDialog),
            ])),

            // General
            SliverToBoxAdapter(child: _buildSection('Genel', [
              _SettingToggle(
                  icon: Icons.vibration, 
                  title: 'Titreşim', 
                  subtitle: 'Zikir geri bildirimi', 
                  value: isHaptic, 
                  onChanged: (v) => ref.read(hapticFeedbackProvider.notifier).state = v
              ),
              _SettingTile(icon: Icons.language_rounded, title: 'Dil / Language', subtitle: 'Türkçe', onTap: _changeLanguage),
              _SettingTile(icon: Icons.info_outline_rounded, title: 'Hakkında', subtitle: 'İmanPower v1.0.0 (Beta)', onTap: _showAbout),
            ])),

            const SliverToBoxAdapter(child: SizedBox(height: 32)),
          ],
        ),
      );
  }

  Widget _buildSection(String title, List<Widget> children) {
    if (children.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: AppTextStyles.labelLarge.copyWith(color: AppColors.primaryEmeraldLight, letterSpacing: 1)),
        ),
        GlassCard(
          padding: EdgeInsets.zero,
          borderRadius: 16,
          child: Column(children: List.generate(children.length, (i) {
            return Column(children: [
              children[i],
              if (i < children.length - 1) Divider(height: 0.5, color: AppColors.border.withValues(alpha: 0.3), indent: 56),
            ]);
          })),
        ),
      ]),
    );
  }

  static bool _isGoogleInitialized = false;

  Future<void> _signInWithGoogle() async {
    try {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google ile bağlantı kuruluyor...')),
      );

      const webClientId = '110783288244-g6h3oc12jg2r257gsvlvmbrdqgvso6mm.apps.googleusercontent.com';

      // 7.2.0 yapısına uygun Singleton Başlatma (Sadece bir kere)
      if (!_isGoogleInitialized) {
        await GoogleSignIn.instance.initialize(
          serverClientId: webClientId,
        );
        _isGoogleInitialized = true;
      }
      
      final googleUser = await GoogleSignIn.instance.authenticate();
      
      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw 'ID Token alınamadı.';
      }

      await Supabase.instance.client.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Başarıyla giriş yapıldı. Hoş geldiniz!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata Detayı: $e', maxLines: 5)),
        );
      }
    }
  }

  void _showPremiumDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: Row(
          children: [
            const Text('👑', style: TextStyle(fontSize: 24)),
            const SizedBox(width: 8),
            Text('Premium Özellik', style: AppTextStyles.titleMedium),
          ]
        ),
        content: Text('Namaz vakitleri öncesinde akıllı alarm ve titreşim bildirimleri sadece İman Power Premium aboneleri için aktiftir.', style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), 
            child: Text('Vazgeç', style: AppTextStyles.labelLarge.copyWith(color: AppColors.textSecondary))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryEmerald),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Satın alma altyapısı yükleniyor...')));
            }, 
            child: Text('Premium\'a Geç', style: AppTextStyles.labelLarge.copyWith(color: AppColors.backgroundDark))
          ),
        ]
      )
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: 'İman Power',
      applicationVersion: '1.0.0 (Beta)',
      applicationIcon: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset('assets/icons/logo.png', width: 64, height: 64)
      ),
      children: [
        const SizedBox(height: 16),
        Text('Hayatın Karmaşasında Manevi Pusulanız.', style: AppTextStyles.bodyMedium),
        const SizedBox(height: 8),
        Text('Tüm Hakları Saklıdır © 2026', style: AppTextStyles.labelSmall.copyWith(color: AppColors.textSecondary)),
      ]
    );
  }

  void _changeLanguage() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: Text('Dil Seçimi', style: AppTextStyles.titleMedium),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('Türkçe', style: AppTextStyles.bodyMedium),
              trailing: const Icon(Icons.check, color: AppColors.primaryEmeraldLight),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              title: Text('English', style: AppTextStyles.bodyMedium),
              trailing: const Text('🔜', style: TextStyle(fontSize: 16)),
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('İngilizce dil paketi yakında yayınlanacaktır!')));
              },
            ),
          ]
        )
      )
    );
  }
}

class _SettingTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SettingTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: AppColors.textSecondary),
      ),
      title: Text(title, style: AppTextStyles.titleSmall),
      subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}

class _SettingToggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingToggle({required this.icon, required this.title, required this.subtitle, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: AppColors.surfaceCard, borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, size: 18, color: AppColors.textSecondary),
      ),
      title: Text(title, style: AppTextStyles.titleSmall),
      subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
      trailing: Switch(value: value, onChanged: onChanged),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
