import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/animated_progress_ring.dart';
import '../../../shared/providers/dhikr_provider.dart';

/// İmanPower — Dhikr Counter Screen (Riverpod Connected)
class DhikrScreen extends ConsumerStatefulWidget {
  const DhikrScreen({super.key});

  @override
  ConsumerState<DhikrScreen> createState() => _DhikrScreenState();
}

class _DhikrScreenState extends ConsumerState<DhikrScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 300));
    _pulseAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // İlk açıldığında veritabanı boşsa veya henüz seçili preset yoksa ilkini seç
    WidgetsBinding.instance.addPostFrameCallback((_) async {
       final presets = await ref.read(dhikrPresetsProvider.future);
       final current = ref.read(dhikrProvider).currentPreset;
       if (current == null && presets.isNotEmpty) {
         ref.read(dhikrProvider.notifier).setPreset(presets.first);
       }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  void _onTap() {
    final dhikrState = ref.read(dhikrProvider);
    final isHaptic = ref.read(hapticFeedbackProvider);

    if (dhikrState.currentPreset == null) return;
    
    // Titreşim
    if (isHaptic) HapticFeedback.lightImpact();

    // Pulse animasyonu oynat
    _pulseController.forward().then((_) => _pulseController.reverse());

    // Sayacı artır
    ref.read(dhikrProvider.notifier).increment();

    // Limit check -> Ağır titreşim
    if (dhikrState.count + 1 >= dhikrState.currentPreset!.targetCount && dhikrState.currentPreset!.targetCount > 0) {
      if (isHaptic) HapticFeedback.heavyImpact();
    }
  }

  void _onReset() {
    if (ref.read(hapticFeedbackProvider)) HapticFeedback.mediumImpact();
    ref.read(dhikrProvider.notifier).reset();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final dhikrState = ref.watch(dhikrProvider);
    final isHaptic = ref.watch(hapticFeedbackProvider);
    final presetsAsync = ref.watch(dhikrPresetsProvider);

    final target = dhikrState.currentPreset?.targetCount ?? 33;
    final progress = dhikrState.count / (target > 0 ? target : 1);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: AppGradients.dhikrBackground,
        ),
        child: Column(
          children: [
            // Header
            Padding(
              padding: EdgeInsets.only(
                top: topPadding + 16,
                left: 20,
                right: 20,
                bottom: 24,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Zikir', style: AppTextStyles.headlineLarge),
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: Icon(
                        isHaptic
                            ? Icons.vibration_rounded
                            : Icons.smartphone_rounded,
                        color: isHaptic
                            ? AppColors.primaryEmeraldLight
                            : AppColors.textMuted,
                      ),
                      onPressed: () {
                        ref.read(hapticFeedbackProvider.notifier).state = !isHaptic;
                        HapticFeedback.mediumImpact();
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Main Counter Area
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: _onTap,
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _pulseAnimation.value,
                        child: AnimatedProgressRing(
                          progress: progress.clamp(0.0, 1.0),
                          size: 280,
                          strokeWidth: 8,
                          activeColor: AppColors.primaryEmeraldLight,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${dhikrState.count}',
                                style: AppTextStyles.dhikrCounter,
                              ),
                              if (target > 0)
                                Text(
                                  '/ $target',
                                  style: AppTextStyles.headlineMedium.copyWith(
                                    color: AppColors.textTertiary,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),

            // Controls & Presets
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: GlassCard(
                padding: const EdgeInsets.all(20),
                borderRadius: 24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dhikrState.currentPreset?.name ?? 'Zikir Seçiliyor...',
                                style: AppTextStyles.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              if (dhikrState.currentPreset?.arabicText != null &&
                                  dhikrState.currentPreset!.arabicText!.isNotEmpty)
                                Text(
                                  dhikrState.currentPreset!.arabicText!,
                                  style: AppTextStyles.arabicMedium.copyWith(
                                    color: AppColors.accentGold,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded,
                              color: AppColors.textSecondary),
                          onPressed: _onReset,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Preset Selector Array
                    presetsAsync.when(
                      data: (presets) {
                         if(presets.isEmpty) return const SizedBox.shrink();
                         return SizedBox(
                            height: 40,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: presets.length,
                              itemBuilder: (context, index) {
                                final preset = presets[index];
                                final isSelected = preset.id == dhikrState.currentPreset?.id;
                                return GestureDetector(
                                  onTap: () {
                                    ref.read(dhikrProvider.notifier).setPreset(preset);
                                    if (isHaptic) HapticFeedback.lightImpact();
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primaryEmerald
                                          : AppColors.surfaceCard,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primaryEmerald
                                            : AppColors.border.withValues(alpha: 0.3),
                                        width: 1,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      preset.name,
                                      style: AppTextStyles.labelMedium.copyWith(
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (err, _) => Text('Zikirler Yüklenemedi: $err'),
                    ),
                  ],
                ),
              ),
            ),
            // Bottom Nav Offset
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}
