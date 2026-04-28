import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/login_home_screen.dart';
import '../state/auth_controller.dart';
import '../state/notification_controller.dart';
import '../theme/app_theme.dart';

class FarmerAppHeader extends StatelessWidget {
  const FarmerAppHeader({
    super.key,
    required this.userName,
    this.onNotificationTap,
    this.onAvatarTap,
  });

  final String userName;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const _MiniFarmMark(),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Farm LINK',
                maxLines: 1,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                ),
              ),
              Text(
                userName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Consumer<NotificationController>(
          builder: (context, controller, child) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/notifications');
                  },
                  icon: const Icon(Icons.notifications_none, color: AppColors.textDark, size: 22),
                  splashRadius: 18,
                ),
                if (controller.unreadCount > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        controller.unreadCount > 9 ? '9+' : '${controller.unreadCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        IconButton(
          onPressed: () {
            context.read<AuthController>().logout();
            Navigator.pushNamedAndRemoveUntil(
              context,
              LoginHomeScreen.routeName,
              (Route<dynamic> route) => false,
            );
          },
          icon: const Icon(Icons.logout, color: AppColors.textDark, size: 20),
          splashRadius: 18,
        ),
        const SizedBox(width: 4),
        GestureDetector(
          onTap: onAvatarTap,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.cardBorder.withValues(alpha: 0.6),
              ),
              color: AppColors.primary.withValues(alpha: 0.12),
            ),
            child: const Icon(Icons.person, size: 16, color: AppColors.primary),
          ),
        ),
      ],
    );
  }
}

class FarmerBottomNavigation extends StatelessWidget {
  const FarmerBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const List<_FarmerNavItem> items = <_FarmerNavItem>[
      _FarmerNavItem(label: 'Home', icon: Icons.home_filled),
      _FarmerNavItem(label: 'Orders', icon: Icons.receipt_long),
      _FarmerNavItem(
        label: 'Wallet',
        icon: Icons.account_balance_wallet_outlined,
      ),
      _FarmerNavItem(label: 'Shop', icon: Icons.storefront_outlined),
      _FarmerNavItem(label: 'Profile', icon: Icons.person_outline),
    ];

    return Container(
      height: 66,
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(top: BorderSide(color: AppColors.inputBorder)),
      ),
      child: Row(
        children: List<Widget>.generate(items.length, (int index) {
          final bool selected = currentIndex == index;
          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    items[index].icon,
                    size: 18,
                    color: selected ? AppColors.primary : AppColors.cardBorder,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    items[index].label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: selected
                          ? AppColors.primary
                          : AppColors.cardBorder,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

class FarmerTag extends StatelessWidget {
  const FarmerTag({
    super.key,
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _FarmerNavItem {
  const _FarmerNavItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class _MiniFarmMark extends StatelessWidget {
  const _MiniFarmMark();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16,
      height: 14,
      child: Stack(
        children: <Widget>[
          Positioned(
            left: 0,
            child: Transform.rotate(
              angle: -0.7,
              child: const Icon(
                Icons.spa_rounded,
                size: 12,
                color: AppColors.primaryLight,
              ),
            ),
          ),
          Positioned(
            right: 0,
            child: Transform.rotate(
              angle: 0.7,
              child: const Icon(
                Icons.spa_rounded,
                size: 12,
                color: AppColors.primaryLight,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
