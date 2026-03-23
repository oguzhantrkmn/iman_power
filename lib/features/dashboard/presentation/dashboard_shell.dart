import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../app/theme/app_colors.dart';

/// İmanPower — Dashboard Shell
/// Bottom navigation container for the main app sections
class DashboardShell extends StatelessWidget {
  final Widget child;

  const DashboardShell({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/prayer-times')) return 1;
    if (location.startsWith('/dhikr')) return 2;
    if (location.startsWith('/content')) return 3;
    if (location.startsWith('/settings')) return 4;
    return 0;
  }

  void _onTab(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/home');
        break;
      case 1:
        context.go('/prayer-times');
        break;
      case 2:
        context.go('/dhikr');
        break;
      case 3:
        context.go('/content');
        break;
      case 4:
        context.go('/settings');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = _currentIndex(context);
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.navBackground,
          border: Border(
            top: BorderSide(
              color: AppColors.border.withValues(alpha: 0.3),
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _NavItem(
                  icon: Icons.home_rounded,
                  label: 'Ana Sayfa',
                  isActive: currentIndex == 0,
                  onTap: () => _onTab(context, 0),
                ),
                _NavItem(
                  icon: Icons.schedule_rounded,
                  label: 'Vakitler',
                  isActive: currentIndex == 1,
                  onTap: () => _onTab(context, 1),
                ),
                _NavItem(
                  icon: Icons.radio_button_checked_rounded,
                  label: 'Zikir',
                  isActive: currentIndex == 2,
                  onTap: () => _onTab(context, 2),
                  isCenter: true,
                ),
                _NavItem(
                  icon: Icons.auto_stories_rounded,
                  label: 'İçerik',
                  isActive: currentIndex == 3,
                  onTap: () => _onTab(context, 3),
                ),
                _NavItem(
                  icon: Icons.settings_rounded,
                  label: 'Ayarlar',
                  isActive: currentIndex == 4,
                  onTap: () => _onTab(context, 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final bool isCenter;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.isCenter = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 64,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: isCenter
                  ? const EdgeInsets.all(10)
                  : EdgeInsets.zero,
              decoration: isCenter
                  ? BoxDecoration(
                      color: isActive
                          ? AppColors.primaryEmerald.withValues(alpha: 0.15)
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    )
                  : null,
              child: Icon(
                icon,
                size: isCenter ? 28 : 24,
                color: isActive
                    ? AppColors.navActive
                    : AppColors.navInactive,
              ),
            ),
            if (!isCenter) ...[
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight:
                      isActive ? FontWeight.w600 : FontWeight.w400,
                  color: isActive
                      ? AppColors.navActive
                      : AppColors.navInactive,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
