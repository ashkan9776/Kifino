import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../localization/app_localizations.dart';
import '../theme/app_colors.dart';
import '../../core/design_system/tokens/colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../../core/widgets/app_bottom_sheet.dart';
import '../../core/design_system/fx/motion_prefs.dart';
import '../../core/design_system/fx/pressable.dart';

class ScaffoldWithNavBar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  void _onTap(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  void _openQuickAddSheet(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final actions = [
      (
        Icons.trending_up_rounded,
        l10n.isPersian ? 'درآمد' : 'Income',
        isDark ? AppColors.incomeDark : AppColors.incomeLight,
        () => context.push('/transaction/new', extra: 'income'),
      ),
      (
        Icons.trending_down_rounded,
        l10n.isPersian ? 'هزینه' : 'Expense',
        isDark ? AppColors.expenseDark : AppColors.expenseLight,
        () => context.push('/transaction/new', extra: 'expense'),
      ),
      (
        Icons.swap_horiz_rounded,
        l10n.isPersian ? 'انتقال' : 'Transfer',
        isDark ? AppColors.transferDark : AppColors.transferLight,
        () => context.push('/transaction/new', extra: 'transfer'),
      ),
      (
        Icons.event_repeat_rounded,
        l10n.isPersian ? 'تکراری' : 'Recurring',
        isDark ? AppColors.primaryBlueDark : AppColors.primaryBlueLight,
        () => context.push('/recurring'),
      ),
      (
        Icons.handshake_rounded,
        l10n.isPersian ? 'بدهی' : 'Debt',
        isDark ? AppColors.debtOrangeDark : AppColors.debtOrangeLight,
        () => context.push('/debts'),
      ),
      (
        Icons.credit_card_rounded,
        l10n.isPersian ? 'قسط' : 'Installment',
        isDark ? AppColors.accentIndigoLight : AppColors.accentIndigo,
        () => context.push('/installments'),
      ),
    ];

    showAppModalSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SingleChildScrollView(
          child: Padding(
            // The frame's drag handle already gives the top breathing room.
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.isPersian ? 'افزودن' : 'Add',
                  style: AppTypography.titleMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                GridView.count(
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.05,
                  children: [
                    for (final (icon, label, color, onTap) in actions)
                      _QuickAddTile(
                        icon: icon,
                        label: label,
                        color: color,
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          onTap();
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final isDesktopOrTablet = width >= AppSpacing.mobileBreakpoint;
    final isDesktop = width >= 1000.0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (isDesktopOrTablet) {
      // Rail layout has no bottomNavigationBar, so inset the whole shell from
      // the system gesture bar; the strip below stays in scaffold background.
      return ColoredBox(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SafeArea(
          top: false,
          child: Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: _onTap,
                  extended: isDesktop,
                  minExtendedWidth: 230,
                  labelType: isDesktop
                      ? NavigationRailLabelType.none
                      : NavigationRailLabelType.all,
                  leading: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                      horizontal: AppSpacing.sm,
                    ),
                    child: isDesktop
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.xs,
                                    ),
                                    decoration: BoxDecoration(
                                      gradient: KifinoPalette.actionLight,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.account_balance_wallet_rounded,
                                      color: Colors.white,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Text(
                                    l10n.isPersian ? 'کیفینو' : 'Kifino',
                                    style: AppTypography.titleMedium.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              SizedBox(
                                width: 195,
                                child: FilledButton.icon(
                                  onPressed: () => _openQuickAddSheet(context),
                                  icon: const Icon(Icons.add_rounded, size: 20),
                                  label: Text(
                                    l10n.isPersian
                                        ? 'ثبت تراکنش'
                                        : 'Add Transaction',
                                  ),
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : FloatingActionButton(
                            onPressed: () => _openQuickAddSheet(context),
                            elevation: 0,
                            backgroundColor: isDark
                                ? AppColors.primaryBlueDark
                                : AppColors.primaryBlueLight,
                            foregroundColor: isDark
                                ? AppColors.darkBackground
                                : Colors.white,
                            child: const Icon(Icons.add_rounded, size: 28),
                          ),
                  ),
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: IconButton(
                          tooltip: l10n.isPersian
                              ? 'تنظیمات و بیشتر'
                              : 'Settings & More',
                          icon: const Icon(Icons.settings_outlined),
                          onPressed: () => context.push('/more'),
                        ),
                      ),
                    ),
                  ),
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.dashboard_outlined),
                      selectedIcon: const Icon(Icons.dashboard_rounded),
                      label: Text(l10n.navHome),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.receipt_long_outlined),
                      selectedIcon: const Icon(Icons.receipt_long_rounded),
                      label: Text(l10n.navActivity),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.insights_outlined),
                      selectedIcon: const Icon(Icons.insights_rounded),
                      label: Text(l10n.navAnalytics),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.business_center_outlined),
                      selectedIcon: const Icon(Icons.business_center_rounded),
                      label: Text(l10n.navBusiness),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.menu_rounded),
                      selectedIcon: const Icon(Icons.menu_open_rounded),
                      label: Text(l10n.navMore),
                    ),
                  ],
                ),
                const VerticalDivider(thickness: 1, width: 1),
                Expanded(child: navigationShell),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: _FloatingNavBar(
        currentIndex: navigationShell.currentIndex,
        onTap: _onTap,
        onAdd: () => _openQuickAddSheet(context),
      ),
    );
  }
}

/// Floating glass dock: a frosted pill holding the five destinations with
/// a lit indicator that glides to the selected tab, and the glowing add
/// button beside it.
class _FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  const _FloatingNavBar({
    required this.currentIndex,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final reduce = reduceMotionOf(context);

    final destinations = [
      (
        Icons.space_dashboard_outlined,
        Icons.space_dashboard_rounded,
        l10n.navHome,
      ),
      (
        Icons.receipt_long_outlined,
        Icons.receipt_long_rounded,
        l10n.navActivity,
      ),
      (Icons.insights_outlined, Icons.insights_rounded, l10n.navAnalytics),
      (Icons.storefront_outlined, Icons.storefront_rounded, l10n.navBusiness),
      (Icons.grid_view_outlined, Icons.grid_view_rounded, l10n.navMore),
    ];
    final primary = isDark
        ? AppColors.primaryBlueDark
        : AppColors.primaryBlueLight;
    const radius = BorderRadius.all(Radius.circular(26));

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: SizedBox(
        height: 66,
        child: Row(
          children: [
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: radius,
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Colors.black : const Color(0xFF0F1B2E))
                          .withValues(alpha: isDark ? 0.5 : 0.12),
                      blurRadius: 24,
                      spreadRadius: -4,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: radius,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: radius,
                        color:
                            (isDark
                                    ? AppColors.darkSurface
                                    : AppColors.lightSurface)
                                .withValues(alpha: isDark ? 0.78 : 0.86),
                        border: Border.all(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: LayoutBuilder(
                        builder: (context, c) {
                          final itemW = c.maxWidth / destinations.length;
                          return Stack(
                            children: [
                              AnimatedPositionedDirectional(
                                duration: reduce
                                    ? Duration.zero
                                    : const Duration(milliseconds: 420),
                                curve: Curves.easeOutBack,
                                start: currentIndex * itemW + 5,
                                top: 6,
                                bottom: 6,
                                width: itemW - 10,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: [
                                        primary.withValues(alpha: 0.2),
                                        primary.withValues(alpha: 0.1),
                                      ],
                                    ),
                                    border: Border.all(
                                      color: primary.withValues(alpha: 0.22),
                                    ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  for (final (
                                        index,
                                        (icon, selectedIcon, label),
                                      )
                                      in destinations.indexed)
                                    _NavItem(
                                      icon: icon,
                                      selectedIcon: selectedIcon,
                                      label: label,
                                      selected: currentIndex == index,
                                      onTap: () => onTap(index),
                                    ),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            _NavAddButton(onTap: onAdd),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark
        ? AppColors.primaryBlueDark
        : AppColors.primaryBlueLight;
    final idle = isDark
        ? AppColors.darkTextTertiary
        : AppColors.lightTextTertiary;
    final color = selected ? primary : idle;

    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        label: label,
        excludeSemantics: true,
        child: Pressable(
          onTap: onTap,
          pressedScale: 0.9,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.12 : 1,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutBack,
                child: Icon(
                  selected ? selectedIcon : icon,
                  size: 23,
                  color: color,
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: AppTypography.labelSmall.copyWith(
                    color: color,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavAddButton extends StatelessWidget {
  final VoidCallback onTap;

  const _NavAddButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: context.l10n.addTransaction,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        pressedScale: 0.88,
        child: Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                KifinoPalette.firoozeh400,
                KifinoPalette.firoozeh500,
                KifinoPalette.firoozeh800,
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: KifinoPalette.firoozeh500.withValues(
                  alpha: isDark ? 0.55 : 0.45,
                ),
                blurRadius: 20,
                spreadRadius: -2,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                left: 6,
                right: 6,
                top: 4,
                height: 26,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(alpha: 0.35),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
              const Center(
                child: Icon(Icons.add_rounded, color: Colors.white, size: 32),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAddTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAddTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark
        ? AppColors.darkSurfaceVariant
        : AppColors.lightSurfaceVariant;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppSpacing.borderRadiusLg,
        child: Container(
          decoration: BoxDecoration(
            color: surface.withValues(alpha: 0.6),
            borderRadius: AppSpacing.borderRadiusLg,
            border: Border.all(color: Theme.of(context).dividerColor),
          ),
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                label,
                style: AppTypography.labelMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
