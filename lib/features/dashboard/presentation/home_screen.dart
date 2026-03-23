import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:math';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/animated_progress_ring.dart';

import '../../../shared/providers/location_provider.dart';
import '../../../shared/providers/prayer_times_provider.dart';
import '../../../shared/services/prayer_time_service.dart';

/// İmanPower — Home Screen / Spiritual Dashboard
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _breathingController;
  late Animation<double> _breathingAnimation;

  @override
  void initState() {
    super.initState();

    _breathingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    )..repeat(reverse: true);

    _breathingAnimation = Tween<double>(begin: 0.4, end: 0.8).animate(
      CurvedAnimation(parent: _breathingController, curve: Curves.easeInOut),
    );

    // Prompt location permissions on mount
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(locationProvider);
    });
  }

  @override
  void dispose() {
    _breathingController.dispose();
    super.dispose();
  }

  String _formatDuration(Duration d) {
    if (d.inSeconds <= 0) return '00:00:00';
    final hours = d.inHours.toString().padLeft(2, '0');
    final minutes = (d.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '--:--';
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  LinearGradient _atmosphericGradient(CurrentPrayerInfo? currentInfo) {
    return AppGradients.getAtmosphericGradient(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    // Reactive Watchers
    final cityName = ref.watch(currentCityNameProvider);
    final currentPrayerInfoObj = ref.watch(currentPrayerInfoProvider).value;
    final todayTimes = ref.watch(todayPrayerTimesProvider);

    return Container(
      decoration: BoxDecoration(gradient: _atmosphericGradient(currentPrayerInfoObj)),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App bar area
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(
                top: topPadding + 16,
                left: 20,
                right: 20,
                bottom: 8,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getGreeting(),
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: AppColors.primaryEmeraldLight,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            cityName,
                            style: AppTextStyles.titleSmall.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Date
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _getFormattedDate(),
                        style: AppTextStyles.bodySmall,
                      ),
                      Text(
                        _getHijriDate(), // placeholder for proper hijri
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.accentGold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Hero Prayer Card
          SliverToBoxAdapter(
            child: _buildHeroPrayerCard(currentPrayerInfoObj, todayTimes),
          ),

          // Today's Flow
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: SectionHeader(
                title: 'Bugünkü Akış',
                subtitle: 'Manevi ritmine uygun öneriler',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _buildTodayFlow(currentPrayerInfoObj?.currentPrayer),
          ),

          // Quick Actions
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: SectionHeader(
                title: 'Hızlı Erişim',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _buildQuickActions(),
          ),

          // Consistency Widget
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: SectionHeader(
                title: 'Ritmini Koru',
                subtitle: 'İstikrar ve denge',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _buildConsistencyWidget(),
          ),

          // Reflection Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: SectionHeader(
                title: 'Bugünkü Düşüncen',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _buildReflectionCard(),
          ),

          // Bottom spacing
          const SliverToBoxAdapter(
            child: SizedBox(height: 32),
          ),
        ],
      ),
    );
  }

  /// Hero Prayer Card — highly dynamic based on next prayer
  Widget _buildHeroPrayerCard(CurrentPrayerInfo? info, PrayerTimesResult todayTimes) {
    final currentPrayer = info?.currentPrayer ?? 'Yükleniyor';
    final nextPrayer = info?.nextPrayer ?? 'Yükleniyor';
    final nextTime = _formatTime(info?.nextPrayerTime);
    final timeRemaining = info?.timeRemaining ?? Duration.zero;

    final allTimes = todayTimes.toMap();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: AnimatedBuilder(
        animation: _breathingAnimation,
        builder: (context, child) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppGradients.heroPrayerCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: AppColors.primaryEmerald.withValues(alpha: 0.2),
                width: 0.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryEmerald
                      .withValues(alpha: _breathingAnimation.value * 0.15),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Column(
              children: [
                // Current prayer period
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryEmerald.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$currentPrayer Vakti',
                        style: AppTextStyles.prayerTimeName.copyWith(
                          fontSize: 12,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.wb_sunny_outlined,
                          size: 14,
                          color: AppColors.accentGold.withValues(alpha: 0.7),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Güneş: ${_formatTime(allTimes['Güneş'])}',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.accentGold.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Next prayer countdown
                Text(
                  '$nextPrayer vaktine kalan',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _formatDuration(timeRemaining),
                  style: AppTextStyles.countdown,
                ),
                const SizedBox(height: 4),
                Text(
                  nextTime,
                  style: AppTextStyles.headlineMedium.copyWith(
                    color: AppColors.textPrimary.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 20),

                // Mini prayer time strip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: allTimes.entries.map((entry) {
                      final isNext = entry.key == nextPrayer;
                      final isCurrent = entry.key == currentPrayer;
                      return Column(
                        children: [
                          Text(
                            entry.key.substring(0, min(3, entry.key.length)),
                            style: AppTextStyles.labelSmall.copyWith(
                              color: isCurrent
                                  ? AppColors.primaryEmeraldLight
                                  : isNext
                                      ? AppColors.accentGold
                                      : AppColors.textMuted,
                              fontWeight: isCurrent || isNext
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatTime(entry.value),
                            style: AppTextStyles.labelMedium.copyWith(
                              color: isCurrent
                                  ? AppColors.primaryEmeraldLight
                                  : isNext
                                      ? AppColors.accentGold
                                      : AppColors.textTertiary,
                              fontWeight: isCurrent || isNext
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// Today Flow — Dynamic logic based on current time
  Widget _buildTodayFlow(String? currentPrayer) {
    // Generate flows based on time of day
    final flows = <_FlowItem>[];
    
    if (currentPrayer == 'İmsak' || currentPrayer == 'Güneş') {
      flows.add(_FlowItem(Icons.wb_twilight_rounded, 'Sabah niyetini tazele', 'Günü güzel bir niyetle başla', AppColors.morningCool));
      flows.add(_FlowItem(Icons.auto_stories, 'Günün Ayeti', 'Sabahı bereketlendiren okluma', AppColors.primaryEmerald));
    } else if (currentPrayer == 'Akşam' || currentPrayer == 'Yatsı') {
      flows.add(_FlowItem(Icons.nights_stay_rounded, 'Muhasebe zamanı', 'Günü nasıl geçirdin? Yazıya dök.', AppColors.navyAccent));
      flows.add(_FlowItem(Icons.self_improvement_rounded, 'Yatmadan önce', 'Kısa bir dua ve istiğfar', AppColors.accentGold));
    } else {
      flows.add(_FlowItem(Icons.pause_circle_outline, 'Kısa bir mola', 'Dünya işlerine ara ver.', AppColors.primaryEmerald));
      flows.add(_FlowItem(Icons.favorite_outline, 'Şükür anı', 'Elhamdülillah demek için 1 dakika', AppColors.sunsetWarm));
    }

    // Common item
    flows.add(_FlowItem(Icons.track_changes_outlined, 'Günlük hedeflerin', 'Ritim zincirini kırma', AppColors.sunsetWarm));

    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: flows.length,
        itemBuilder: (context, index) {
          final flow = flows[index];
          return Container(
            width: 200,
            margin: const EdgeInsets.symmetric(horizontal: 4),
            child: GlassCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(flow.icon, color: flow.color, size: 24),
                  const SizedBox(height: 8),
                  Text(
                    flow.title,
                    style: AppTextStyles.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    child: Text(
                      flow.subtitle,
                      style: AppTextStyles.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      _QuickAction(Icons.schedule_rounded, 'Vakitler', '/prayer-times'),
      _QuickAction(Icons.explore_rounded, 'Kıble', '/qibla'),
      _QuickAction(Icons.radio_button_checked, 'Zikir', '/dhikr'),
      _QuickAction(Icons.auto_stories_rounded, 'İçerik', '/content'),
      _QuickAction(Icons.edit_note_rounded, 'Düşünce', '/reflections'),
      _QuickAction(Icons.settings_rounded, 'Ayarlar', '/settings'),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.1,
        ),
        itemCount: actions.length,
        itemBuilder: (context, index) {
          final action = actions[index];
          return GlassCard(
            onTap: () => context.go(action.route),
            borderRadius: 16,
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primaryEmerald.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    action.icon,
                    color: AppColors.primaryEmerald,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  action.label,
                  style: AppTextStyles.labelMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildConsistencyWidget() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        padding: const EdgeInsets.all(20),
        borderRadius: 20,
        child: Row(
          children: [
            AnimatedProgressRing(
              progress: 0.72,
              size: 80,
              strokeWidth: 7,
              activeColor: AppColors.primaryEmerald,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '72%',
                    style: AppTextStyles.titleSmall.copyWith(
                      color: AppColors.primaryEmerald,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ritmini koruyorsun',
                    style: AppTextStyles.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bu hafta manevi akışın stabil. '
                    'İstikrarını sürdürmeye devam et.',
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(7, (index) {
                      final isActive = index < 5;
                      return Container(
                        width: 24,
                        height: 6,
                        margin: const EdgeInsets.only(right: 4),
                        decoration: BoxDecoration(
                          color: isActive
                              ? AppColors.primaryEmerald
                              : AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReflectionCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        onTap: () => context.go('/reflections'),
        padding: const EdgeInsets.all(20),
        borderRadius: 20,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.edit_note_rounded,
                  color: AppColors.accentGold.withValues(alpha: 0.7),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Bugün nasıl hissediyorsun?',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _MoodChip(emoji: '🤲', label: 'Şükür'),
                _MoodChip(emoji: '☮️', label: 'Huzur'),
                _MoodChip(emoji: '🌟', label: 'Umut'),
                _MoodChip(emoji: '💭', label: 'Düşünceli'),
                _MoodChip(emoji: '💪', label: 'Motivasyon'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 6) return 'Hayırlı geceler';
    if (hour < 12) return 'Hayırlı sabahlar';
    if (hour < 17) return 'Hayırlı öğleden sonralar';
    if (hour < 21) return 'Hayırlı akşamlar';
    return 'Hayırlı geceler';
  }

  String _getFormattedDate() {
    final now = DateTime.now();
    final months = [
      '', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    return '${now.day} ${months[now.month]} ${now.year}';
  }

  String _getHijriDate() {
    // Standard Hijri Calculation (approximative for UI)
    return '28 Ramazan 1447';
  }
}

class _FlowItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  _FlowItem(this.icon, this.title, this.subtitle, this.color);
}

class _QuickAction {
  final IconData icon;
  final String label;
  final String route;
  _QuickAction(this.icon, this.label, this.route);
}

class _MoodChip extends StatelessWidget {
  final String emoji;
  final String label;
  const _MoodChip({required this.emoji, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.5),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 6),
          Text(label, style: AppTextStyles.labelMedium),
        ],
      ),
    );
  }
}
