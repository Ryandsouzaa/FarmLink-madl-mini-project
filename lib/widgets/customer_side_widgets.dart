import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../screens/login_home_screen.dart';
import '../state/auth_controller.dart';
import '../state/notification_controller.dart';
import '../theme/app_theme.dart';

class CustomerAppHeader extends StatelessWidget {
  const CustomerAppHeader({
    super.key,
    this.userName = 'Customer',
    this.onCartTap,
    this.showCart = false,
  });

  final String userName;
  final VoidCallback? onCartTap;
  final bool showCart;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const _MiniFarmLinkMark(),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                'Farm LINK',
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
                  fontSize: 10,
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
                  icon: const Icon(Icons.notifications_none, size: 18, color: AppColors.textDark),
                  constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
                  padding: EdgeInsets.zero,
                  splashRadius: 18,
                ),
                if (controller.unreadCount > 0)
                  Positioned(
                    top: 4,
                    right: 4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        controller.unreadCount > 9 ? '9+' : '${controller.unreadCount}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 8,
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
          icon: const Icon(Icons.logout, size: 18, color: AppColors.textDark),
          constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
          padding: EdgeInsets.zero,
          splashRadius: 18,
        ),
        if (showCart)
          IconButton(
            onPressed: onCartTap,
            icon: const Icon(
              Icons.shopping_bag_outlined,
              size: 18,
              color: AppColors.textDark,
            ),
            constraints: const BoxConstraints(minHeight: 32, minWidth: 32),
            padding: EdgeInsets.zero,
            splashRadius: 18,
          ),
        const SizedBox(width: 8),
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: const LinearGradient(
              colors: <Color>[Color(0xFFD6D3D1), Color(0xFFA8A29E)],
            ),
          ),
          child: const Icon(Icons.person, color: Colors.white, size: 16),
        ),
      ],
    );
  }
}

class CustomerSearchBar extends StatelessWidget {
  const CustomerSearchBar({super.key, required this.hint, this.onChanged});

  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.inputBorder),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: <Widget>[
          const Icon(Icons.search, size: 18, color: AppColors.cardBorder),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(
                  color: AppColors.cardBorder,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.only(bottom: 2),
              ),
              style: const TextStyle(fontSize: 14, color: AppColors.textDark),
            ),
          ),
        ],
      ),
    );
  }
}

class CustomerFilterChip extends StatelessWidget {
  const CustomerFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.16)
              : AppColors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.inputBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primary : AppColors.textDark,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class CustomerBottomNavigation extends StatelessWidget {
  const CustomerBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const List<_NavData> items = <_NavData>[
      _NavData(label: 'Home', icon: Icons.home),
      _NavData(label: 'Orders', icon: Icons.receipt_long),
      _NavData(label: 'Delivery', icon: Icons.local_shipping),
      _NavData(label: 'Profile', icon: Icons.person_outline),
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

class _MiniFarmLinkMark extends StatelessWidget {
  const _MiniFarmLinkMark();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 22,
      height: 16,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            left: 1,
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
            right: 1,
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

class _NavData {
  const _NavData({required this.label, required this.icon});

  final String label;
  final IconData icon;
}
