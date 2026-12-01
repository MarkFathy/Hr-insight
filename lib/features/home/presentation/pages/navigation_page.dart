import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hr_app/core/extensions/extensions.dart';
import 'package:hr_app/core/utils/connectivity_auto_restore_mixin.dart';
import 'package:hr_app/features/home/presentation/pages/home_page.dart';
import 'package:hr_app/features/profile/presentation/pages/profile_page.dart';

class NavigationPage extends StatefulWidget {
  final bool isEmployee;
  static const routeName = '/nav';
  const NavigationPage({required this.isEmployee, super.key});

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage>
    with AutoConnectivityRestoreMixin {
  int _currentIndex = 0;

  @override
  void onConnectivityRestored() {}

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: Stack(
      alignment: Alignment.bottomCenter,
      children: [
        IndexedStack(
          index: _currentIndex,
          children: [
            HomePage(isEmployee: widget.isEmployee),
            ProfilePage(isEmployee: widget.isEmployee),
          ],
        ),
        SafeArea(
          child: ResponsiveContainer(
            maxWidth: 340,
            alignment: Alignment.bottomCenter,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
            child: _ModernBottomNavBar(
              currentIndex: _currentIndex,
              onSelect: (index) {
                if (_currentIndex != index) {
                  unawaited(HapticFeedback.selectionClick());
                  setState(() => _currentIndex = index);
                }
              },
            ),
          ),
        ),
      ],
    ),
  );
}

class _ModernBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;

  const _ModernBottomNavBar({
    required this.currentIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) => Container(
    height: 56,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: context.colors.surface,
      borderRadius: context.radius.lgBorder,
      border: Border.all(color: context.colors.border),
    ),
    child: Stack(
      children: [
        AnimatedAlign(
          duration: context.durations.normal,
          curve: context.durations.easeOut,
          alignment: currentIndex == 0
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.centerEnd,
          child: FractionallySizedBox(
            widthFactor: 0.5,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.surfaceContainer,
                borderRadius: context.radius.mdBorder,
                border: Border.all(color: const Color(0x1EEEF0F5)),
              ),
            ),
          ),
        ),
        Row(
          children: [
            Expanded(
              child: _NavItem(
                icon: Icons.grid_view_rounded,
                selectedIcon: Icons.grid_view_rounded,
                label: 'الرئيسية',
                isSelected: currentIndex == 0,
                onTap: () => onSelect(0),
              ),
            ),
            Expanded(
              child: _NavItem(
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                label: 'الملف الشخصي',
                isSelected: currentIndex == 1,
                onTap: () => onSelect(1),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: context.radius.mdBorder,
    child: SizedBox.expand(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedContainer(
            duration: context.durations.fast,
            curve: context.durations.easeOut,
            width: isSelected ? 6 : 0,
            height: isSelected ? 6 : 0,
            margin: EdgeInsetsDirectional.only(end: isSelected ? 6 : 0),
            decoration: BoxDecoration(
              color: context.colors.primary,
              shape: BoxShape.circle,
            ),
          ),
          Icon(
            isSelected ? selectedIcon : icon,
            color: isSelected
                ? context.colors.primary
                : context.colors.textSecondary,
            size: 18,
          ),
          8.pw,
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.typography.labelMedium.copyWith(
                color: isSelected
                    ? context.colors.textPrimary
                    : context.colors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

typedef NavigationScreen = NavigationPage;
