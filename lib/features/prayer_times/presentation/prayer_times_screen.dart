import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../shared/widgets/glass_card.dart';

import '../../../shared/providers/location_provider.dart';
import '../../../shared/providers/prayer_times_provider.dart';

/// İmanPower — Prayer Times Detail Screen
class PrayerTimesScreen extends ConsumerStatefulWidget {
  const PrayerTimesScreen({super.key});

  @override
  ConsumerState<PrayerTimesScreen> createState() => _PrayerTimesScreenState();
}

class _PrayerTimesScreenState extends ConsumerState<PrayerTimesScreen> {
  bool _isWeeklyView = false;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    initializeDateFormatting('tr_TR', null);
  }

  void _changeDate(int offsetDays) {
    setState(() {
      _selectedDate = _selectedDate.add(Duration(days: offsetDays));
    });
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '--:--';
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    final cityName = ref.watch(currentCityNameProvider);
    final currentPrayerInfo = ref.watch(currentPrayerInfoProvider).value;
    final selectedTimes = ref.watch(prayerTimesProvider(_selectedDate));
    final settings = ref.watch(prayerCalculationSettingsProvider);

    // Build the dynamic list
    final List<_PrayerTime> times = [
      _PrayerTime('İmsak', _formatTime(selectedTimes.fajr), Icons.dark_mode_outlined, currentPrayerInfo?.currentPrayer == 'İmsak' && DateUtils.isSameDay(_selectedDate, DateTime.now())),
      _PrayerTime('Güneş', _formatTime(selectedTimes.sunrise), Icons.wb_sunny_outlined, currentPrayerInfo?.currentPrayer == 'Güneş' && DateUtils.isSameDay(_selectedDate, DateTime.now())),
      _PrayerTime('Öğle', _formatTime(selectedTimes.dhuhr), Icons.light_mode_outlined, currentPrayerInfo?.currentPrayer == 'Öğle' && DateUtils.isSameDay(_selectedDate, DateTime.now())),
      _PrayerTime('İkindi', _formatTime(selectedTimes.asr), Icons.wb_cloudy_outlined, currentPrayerInfo?.currentPrayer == 'İkindi' && DateUtils.isSameDay(_selectedDate, DateTime.now())),
      _PrayerTime('Akşam', _formatTime(selectedTimes.maghrib), Icons.wb_twilight_outlined, currentPrayerInfo?.currentPrayer == 'Akşam' && DateUtils.isSameDay(_selectedDate, DateTime.now())),
      _PrayerTime('Yatsı', _formatTime(selectedTimes.isha), Icons.nightlight_outlined, currentPrayerInfo?.currentPrayer == 'Yatsı' && DateUtils.isSameDay(_selectedDate, DateTime.now())),
    ];

    return Container(
      decoration: BoxDecoration(
        gradient: AppGradients.getAtmosphericGradient(DateTime.now()),
      ),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Header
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
                      Text('Namaz Vakitleri',
                          style: AppTextStyles.headlineLarge),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 14, color: AppColors.primaryEmeraldLight),
                          const SizedBox(width: 4),
                          Text(cityName,
                              style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary)),
                        ],
                      ),
                    ],
                  ),
                  // Toggle daily / weekly
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        _ViewToggle(
                          label: 'Gün',
                          isActive: !_isWeeklyView,
                          onTap: () =>
                              setState(() => _isWeeklyView = false),
                        ),
                        _ViewToggle(
                          label: 'Hafta',
                          isActive: _isWeeklyView,
                          onTap: () =>
                              setState(() => _isWeeklyView = true),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Date navigation
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left_rounded,
                        color: AppColors.textSecondary),
                    onPressed: () => _changeDate(-1),
                  ),
                  Column(
                    children: [
                      Text(
                        DateFormat('d MMMM yyyy, EEEE', 'tr_TR').format(_selectedDate),
                        style: AppTextStyles.titleSmall,
                      ),
                      Text(
                        'Ramazan 1447', // will dynamically calc in future
                        style: AppTextStyles.labelMedium.copyWith(
                          color: AppColors.accentGold,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right_rounded,
                        color: AppColors.textSecondary),
                    onPressed: () => _changeDate(1),
                  ),
                ],
              ),
            ),
          ),

          // Prayer time cards (Daily view)
          if (!_isWeeklyView)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final prayer = times[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _PrayerTimeCard(prayer: prayer),
                    );
                  },
                  childCount: times.length,
                ),
              ),
            ),

          if (_isWeeklyView)
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final date = _selectedDate.add(Duration(days: index));
                    final dayTimes = ref.watch(prayerTimesProvider(date));
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: 14,
                        child: Row(
                          children: [
                            SizedBox(
                              width: 64,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('${date.day}', style: AppTextStyles.headlineMedium.copyWith(color: AppColors.textPrimary)),
                                  Text(DateFormat('EEE', 'tr_TR').format(date).toUpperCase(), style: AppTextStyles.labelMedium.copyWith(color: AppColors.primaryEmeraldLight)),
                                ],
                              ),
                            ),
                            Container(width: 1, height: 40, color: AppColors.border.withValues(alpha: 0.2), margin: const EdgeInsets.only(right: 12)),
                            Expanded(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _WeeklyTimeCol('İms', _formatTime(dayTimes.fajr)),
                                  _WeeklyTimeCol('Öğl', _formatTime(dayTimes.dhuhr)),
                                  _WeeklyTimeCol('İki', _formatTime(dayTimes.asr)),
                                  _WeeklyTimeCol('Aks', _formatTime(dayTimes.maghrib)),
                                  _WeeklyTimeCol('Yat', _formatTime(dayTimes.isha)),
                                ],
                              )
                            )
                          ],
                        )
                      ),
                    );
                  },
                  childCount: 7,
                ),
              ),
            ),

          // Info card removed by user request

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _PrayerTimeCard extends StatelessWidget {
  final _PrayerTime prayer;

  const _PrayerTimeCard({required this.prayer});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: prayer.isActive
            ? AppColors.primaryEmerald.withValues(alpha: 0.12)
            : AppColors.glassWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: prayer.isActive
              ? AppColors.primaryEmerald.withValues(alpha: 0.3)
              : AppColors.glassBorder,
          width: prayer.isActive ? 1.0 : 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: prayer.isActive
                  ? AppColors.primaryEmerald.withValues(alpha: 0.2)
                  : AppColors.surfaceCard,
              shape: BoxShape.circle,
            ),
            child: Icon(
              prayer.icon,
              size: 20,
              color: prayer.isActive
                  ? AppColors.primaryEmeraldLight
                  : AppColors.textTertiary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              prayer.name,
              style: AppTextStyles.titleMedium.copyWith(
                color: prayer.isActive
                    ? AppColors.primaryEmeraldLight
                    : AppColors.textPrimary,
              ),
            ),
          ),
          Text(
            prayer.time,
            style: AppTextStyles.headlineMedium.copyWith(
              color: prayer.isActive
                  ? AppColors.primaryEmeraldLight
                  : AppColors.textPrimary,
              fontWeight: prayer.isActive ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          if (prayer.isActive) ...[
            const SizedBox(width: 12),
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.primaryEmerald,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryEmerald.withValues(alpha: 0.5),
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ViewToggle extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _ViewToggle({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primaryEmerald : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelMedium.copyWith(
            color: isActive ? Colors.white : AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}

class _PrayerTime {
  final String name;
  final String time;
  final IconData icon;
  final bool isActive;

  _PrayerTime(this.name, this.time, this.icon, this.isActive);
}

class _WeeklyTimeCol extends StatelessWidget {
  final String label;
  final String time;

  const _WeeklyTimeCol(this.label, this.time);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTextStyles.labelSmall.copyWith(color: AppColors.textTertiary, fontSize: 10)),
        const SizedBox(height: 4),
        Text(time, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600)),
      ]
    );
  }
}
