import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:math' as math;
import 'package:flutter_compass/flutter_compass.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../shared/widgets/glass_card.dart';

import '../../../shared/providers/qibla_provider.dart';

/// İmanPower — Qibla Finder Screen
class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});

  @override
  ConsumerState<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends ConsumerState<QiblaScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    final qiblaDirection = ref.watch(qiblaDirectionProvider);
    final compassDataInfo = ref.watch(compassStreamProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.getAtmosphericGradient(DateTime.now()),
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
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Kıble', style: AppTextStyles.headlineLarge),
                    const SizedBox(height: 4),
                    Text(
                      'Pusulayı yatay tutun',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceCard,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.explore_rounded,
                    color: AppColors.primaryEmeraldLight,
                  ),
                ),
              ],
            ),
          ),

          // Compass Engine
          Expanded(
            child: compassDataInfo.when(
              data: (compassEvent) {
                final double heading = compassEvent.heading ?? 0;
                // Calculate the deviation from current heading to Qibla
                final qiblaAngle = (qiblaDirection - heading) * (math.pi / 180) * -1;
                
                // If heading is exactly facing Qibla (approximate 5 degrees)
                final isFacingQibla = (heading - qiblaDirection).abs() < 5 || (heading - qiblaDirection).abs() > 355;

                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Status Text
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: Text(
                          isFacingQibla ? 'Kıble\'desiniz' : 'Dönün',
                          key: ValueKey(isFacingQibla),
                          style: AppTextStyles.headlineMedium.copyWith(
                            color: isFacingQibla
                                ? AppColors.primaryEmeraldLight
                                : AppColors.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 40),

                      // Compass UI
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Glow effect behind compass (active when facing Qibla)
                          if (isFacingQibla)
                            AnimatedBuilder(
                              animation: _pulseAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: _pulseAnimation.value,
                                  child: Container(
                                    width: 250,
                                    height: 250,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primaryEmerald
                                              .withValues(alpha: 0.3),
                                          blurRadius: 40,
                                          spreadRadius: 10,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),

                          // Outer Compass Ring
                          Container(
                            width: 300,
                            height: 300,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.border.withValues(alpha: 0.3),
                                width: 2,
                              ),
                            ),
                          ),

                          // Compass Ticks and Cardinal Directions
                          Transform.rotate(
                            angle: (heading * (math.pi / 180) * -1),
                            child: SizedBox(
                              width: 280,
                              height: 280,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // N
                                  Positioned(
                                    top: 10,
                                    child: Text(
                                      'K',
                                      style: AppTextStyles.titleMedium.copyWith(
                                        color: AppColors.accentGold,
                                      ),
                                    ),
                                  ),
                                  // S
                                  Positioned(
                                    bottom: 10,
                                    child: Text(
                                      'G',
                                      style: AppTextStyles.titleMedium.copyWith(
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                  // E
                                  Positioned(
                                    right: 15,
                                    child: Text(
                                      'D',
                                      style: AppTextStyles.titleMedium.copyWith(
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),
                                  // W
                                  Positioned(
                                    left: 15,
                                    child: Text(
                                      'B',
                                      style: AppTextStyles.titleMedium.copyWith(
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ),

                                  // Standard pointer
                                  const Icon(
                                    Icons.navigation,
                                    size: 48,
                                    color: AppColors.textMuted,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // The Kaaba indicator
                          Transform.rotate(
                            angle: qiblaAngle,
                            child: SizedBox(
                              width: 240,
                              height: 240,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Indicator pointing to Qibla
                                  Positioned(
                                    top: 0,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: isFacingQibla
                                            ? AppColors.primaryEmerald
                                            : AppColors.surfaceCard,
                                        shape: BoxShape.circle,
                                        boxShadow: isFacingQibla
                                            ? [
                                                BoxShadow(
                                                  color: AppColors.primaryEmerald
                                                      .withValues(alpha: 0.5),
                                                  blurRadius: 10,
                                                )
                                              ]
                                            : null,
                                      ),
                                      child: const Icon(
                                        Icons.location_on,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                  // Line pointing
                                  Positioned(
                                    top: 35,
                                    child: Container(
                                      width: 2,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            isFacingQibla
                                                ? AppColors.primaryEmerald
                                                : AppColors.textSecondary,
                                            Colors.transparent,
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryEmerald)),
              error: (err, stack) => Center(child: Text('Hata: $err', style: AppTextStyles.bodyMedium)),
            ),
          ),

          // Info / Calibration Card
          Padding(
            padding: const EdgeInsets.all(20),
            child: GlassCard(
              padding: const EdgeInsets.all(20),
              borderRadius: 20,
              child: Row(
                children: [
                  Icon(
                    Icons.screen_rotation_rounded,
                    color: AppColors.accentGold.withValues(alpha: 0.8),
                    size: 28,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kalibrasyon', style: AppTextStyles.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          'Pusula hatalıysa cihazınızı "8" çizecek şekilde hareket ettirin. Telefonu uzağınızdaki elektronik cihazlardan uzak tutun (Manyetik alan hatası almamak için).',
                          style: AppTextStyles.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    ));
  }
}
