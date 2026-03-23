import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/providers/reflections_provider.dart';

/// İmanPower — Reflections / Journal Screen connected to Supabase
class ReflectionsScreen extends ConsumerStatefulWidget {
  const ReflectionsScreen({super.key});

  @override
  ConsumerState<ReflectionsScreen> createState() => _ReflectionsScreenState();
}

class _ReflectionsScreenState extends ConsumerState<ReflectionsScreen> {
  String? _selectedMood;
  final TextEditingController _noteController = TextEditingController();

  final List<String> _moodTags = [
    'Şükür',
    'Huzur',
    'Umut',
    'Düşünceli',
    'Motivasyon',
    'Hüzün',
    'Kararsız',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _saveReflection() async {
    final note = _noteController.text.trim();
    if (note.isEmpty) return;

    await ref.read(reflectionsProvider.notifier).addReflection(note, _selectedMood);

    _noteController.clear();
    setState(() {
      _selectedMood = null;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Notun başarıyla kaydedildi.', style: AppTextStyles.labelMedium.copyWith(color: Colors.white)),
        backgroundColor: AppColors.primaryEmeraldLight,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final reflectionsState = ref.watch(reflectionsProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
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
                  bottom: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Düşünceler', style: AppTextStyles.headlineLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Bugünkü ruh halin ve niyetlerin',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // New Entry Section
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GlassCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Emotion Tags
                      Text('Nasıl hissediyorsun?',
                          style: AppTextStyles.titleMedium),
                      const SizedBox(height: 12),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        child: Row(
                          children: _moodTags.map((tag) {
                            final isSelected = _selectedMood == tag;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    if (_selectedMood == tag) {
                                      _selectedMood = null;
                                    } else {
                                      _selectedMood = tag;
                                    }
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primaryEmerald
                                        : AppColors.surfaceCard,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primaryEmerald
                                          : AppColors.border
                                              .withValues(alpha: 0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    tag,
                                    style: AppTextStyles.labelMedium.copyWith(
                                      color: isSelected
                                          ? Colors.white
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Text Field
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.border.withValues(alpha: 0.5),
                            width: 0.5,
                          ),
                        ),
                        child: TextField(
                          controller: _noteController,
                          maxLines: 4,
                          minLines: 1,
                          keyboardType: TextInputType.multiline,
                          style: AppTextStyles.bodyMedium,
                          decoration: InputDecoration(
                            hintText: 'Bugün için bir şeyler yaz...',
                            hintStyle: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textMuted,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Save Button
                      Align(
                        alignment: Alignment.centerRight,
                        child: GestureDetector(
                          onTap: _saveReflection,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.primaryEmeraldLight,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryEmerald
                                      .withValues(alpha: 0.3),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: reflectionsState.isLoading 
                              ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : Text(
                                'Kaydet',
                                style: AppTextStyles.labelLarge.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Timeline Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(
                    left: 20, right: 20, top: 32, bottom: 16),
                child: Text('Geçmiş Kayıtlar', style: AppTextStyles.titleLarge),
              ),
            ),

            // Timeline List representing existing entries
            reflectionsState.when(
              data: (reflections) {
                if (reflections.isEmpty) {
                  return SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'Henüz bir kayıt girmediniz.',
                          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                    ),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final reflection = reflections[index];
                        final dateStr = DateFormat('dd MMM yyyy, HH:mm', 'tr_TR').format(reflection.reflectionDate);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Timeline line and dot
                              Column(
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    margin: const EdgeInsets.only(top: 8),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryEmeraldLight,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primaryEmerald
                                              .withValues(alpha: 0.4),
                                          blurRadius: 6,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (index < reflections.length - 1)
                                    Container(
                                      width: 2,
                                      height: 100, // Approximate
                                      color: AppColors.border
                                          .withValues(alpha: 0.3),
                                    ),
                                ],
                              ),
                              const SizedBox(width: 16),
                              // Entry Card
                              Expanded(
                                child: GlassCard(
                                  padding: const EdgeInsets.all(16),
                                  borderRadius: 16,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            dateStr,
                                            style: AppTextStyles.labelSmall
                                                .copyWith(
                                              color: AppColors.textMuted,
                                            ),
                                          ),
                                          if (reflection.moodTag != null)
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                  horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: AppColors.primaryEmerald
                                                    .withValues(alpha: 0.1),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                reflection.moodTag!,
                                                style: AppTextStyles.labelSmall
                                                    .copyWith(
                                                  color:
                                                      AppColors.primaryEmerald,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        reflection.note,
                                        style: AppTextStyles.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                      childCount: reflections.length,
                    ),
                  ),
                );
              },
              loading: () => const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
              error: (e, st) => SliverToBoxAdapter(child: Center(child: Text('Hata: $e'))),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }
}
