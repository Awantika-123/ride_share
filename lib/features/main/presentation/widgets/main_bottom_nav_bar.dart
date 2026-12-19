import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';

/// Shared 5-tab bottom navigation bar matching SafarShare Stitch design:
/// Search, Publish, Your rides, Inbox, Profile.
class MainBottomNavBar extends StatelessWidget {
  const MainBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
    this.unreadChats = 0,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;
  final int unreadChats;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        border: Border(
          top: BorderSide(color: cs.outlineVariant, width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: EdgeInsets.only(
        left: 8,
        right: 8,
        top: 6,
        bottom: bottomPadding > 0 ? bottomPadding : 8,
      ),
      child: Row(
        children: [
          Expanded(
            child: _NavItem(
              label: 'Search',
              icon: Iconsax.search_normal_copy,
              activeIcon: Iconsax.search_normal_1,
              isSelected: currentIndex == 0,
              onTap: () => onTabSelected(0),
            ),
          ),
          Expanded(
            child: _NavItem(
              label: 'Publish',
              icon: Iconsax.add_circle_copy,
              activeIcon: Iconsax.add_circle,
              isSelected: currentIndex == 1,
              onTap: () => onTabSelected(1),
            ),
          ),
          Expanded(
            child: _NavItem(
              label: 'Your rides',
              icon: Iconsax.car_copy,
              activeIcon: Iconsax.car,
              isSelected: currentIndex == 2,
              onTap: () => onTabSelected(2),
            ),
          ),
          Expanded(
            child: _NavItem(
              label: 'Inbox',
              icon: Iconsax.message_copy,
              activeIcon: Iconsax.message,
              isSelected: currentIndex == 3,
              badgeCount: unreadChats,
              onTap: () => onTabSelected(3),
            ),
          ),
          Expanded(
            child: _NavItem(
              label: 'Profile',
              icon: Iconsax.user_copy,
              activeIcon: Iconsax.user,
              isSelected: currentIndex == 4,
              onTap: () => onTabSelected(4),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final activeTextColor = cs.onSurface;
    final color = isSelected ? activeTextColor : cs.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? cs.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Icon(
                    isSelected ? activeIcon : icon,
                    size: 20,
                    color: isSelected ? cs.onPrimary : cs.onSurfaceVariant,
                  ),
                ),
                if (badgeCount > 0)
                  Positioned(
                    right: 4,
                    top: 0,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: cs.error,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: cs.surfaceContainerLowest,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                height: 1.15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
