import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../app/theme/app_gradients.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../../shared/providers/content_provider.dart';

/// İmanPower — Content Screen (Dua, Ayet, Hadis) via Supabase
class ContentScreen extends ConsumerStatefulWidget {
  const ContentScreen({super.key});

  @override
  ConsumerState<ContentScreen> createState() => _ContentScreenState();
}

class _ContentScreenState extends ConsumerState<ContentScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final contentAsync = ref.watch(contentCardsProvider);

    return Container(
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
              bottom: 16,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('İçerik', style: AppTextStyles.headlineLarge),
                IconButton(
                  icon: const Icon(Icons.search_rounded,
                      color: AppColors.textSecondary),
                  onPressed: () {},
                ),
              ],
            ),
          ),

          // Custom TabBar
          Container(
            height: 48,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.glassWhite,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.glassBorder,
                width: 0.5,
              ),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.primaryEmerald.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryEmerald.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: AppColors.primaryEmeraldLight,
              unselectedLabelColor: AppColors.textTertiary,
              labelStyle: AppTextStyles.labelMedium.copyWith(fontWeight: FontWeight.w600),
              unselectedLabelStyle: AppTextStyles.labelMedium,
              tabs: const [
                Tab(text: 'Dua'),
                Tab(text: 'Ayet'),
                Tab(text: 'Hadis'),
                Tab(icon: Icon(Icons.favorite_rounded, size: 18)),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Tab Views
          Expanded(
            child: contentAsync.when(
              data: (cards) {
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _ContentList(type: 'dua', cards: cards),
                    _ContentList(type: 'ayet', cards: cards),
                    _ContentList(type: 'hadis', cards: cards),
                    _ContentList(type: 'favorites', cards: cards), // Will filter dynamically
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Bir hata oluştu: $err')),
            ),
          ),
        ],
      ),
    );
  }
}

class _ContentList extends StatelessWidget {
  final String type;
  final List<ContentCardModel> cards;

  const _ContentList({required this.type, required this.cards});

  @override
  Widget build(BuildContext context) {
    // Filter cards
    final filtered = type == 'favorites'
        ? cards.where((c) => c.isFavorite).toList()
        : cards.where((c) => c.contentType == type).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Text(
          type == 'favorites' ? 'Henüz favori içerik yok.' : 'Kayıt bulunamadı.',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
      physics: const BouncingScrollPhysics(),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _ContentCard(card: filtered[index]),
        );
      },
    );
  }
}

class _ContentCard extends StatelessWidget {
  final ContentCardModel card;

  const _ContentCard({required this.card});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primaryEmerald.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  card.category ?? card.title,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.primaryEmeraldLight,
                  ),
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      card.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: card.isFavorite ? AppColors.accentGold : AppColors.textTertiary,
                      size: 20,
                    ),
                    onPressed: () {
                      // Implementation for favorites toggling via Supabase mutation
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 16),
                  const Icon(
                    Icons.share_rounded,
                    color: AppColors.textTertiary,
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (card.arabicText != null && card.arabicText!.isNotEmpty) ...[
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                card.arabicText!,
                style: AppTextStyles.arabicLarge.copyWith(height: 1.8),
                textAlign: TextAlign.right,
              ),
            ),
            const SizedBox(height: 16),
          ],
          
          Text(card.translation, style: AppTextStyles.bodyMedium),
          
          if (card.source != null && card.source!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              '— ${card.source}',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
