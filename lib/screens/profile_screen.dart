import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/customer_profile.dart';
import '../services/customer_profile_service_factory.dart';
import '../state/customer_profile_controller.dart';
import '../state/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/customer_side_widgets.dart';
import 'login_home_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final CustomerProfileController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CustomerProfileController(
      profileService: buildCustomerProfileService(),
    );
    _controller.loadProfile();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authController = context.watch<AuthController>();
    final currentUser = authController.currentUser;
    final fallbackName = currentUser?.fullName ?? 'Customer';
    final fallbackEmail = currentUser?.email ?? 'No email provided';

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final CustomerProfileData? profile = _controller.profile;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const CustomerAppHeader(),
                const SizedBox(height: 10),
                if (_controller.isLoading && profile == null)
                  const _ProfileStatusCard(
                    title: 'Loading profile...',
                    message: 'Please wait while we fetch your profile details.',
                    showLoader: true,
                  )
                else if (_controller.errorMessage != null && profile == null)
                  _ProfileStatusCard(
                    title: 'Unable to load profile',
                    message: _controller.errorMessage!,
                    actionLabel: 'Retry',
                    onAction: _controller.loadProfile,
                  )
                else if (profile != null) ...<Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 2,
                          ),
                          image: DecorationImage(
                            fit: BoxFit.cover,
                            image: profile.avatarUrl.isNotEmpty
                                ? NetworkImage(profile.avatarUrl)
                                : const NetworkImage(
                                    'https://ui-avatars.com/api/?name=Customer&background=random'),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              profile.fullName.isNotEmpty ? profile.fullName : fallbackName,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.badgeText,
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textGrey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            InkWell(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Edit Profile is not available yet.')));
                              },
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 4.0),
                                child: Text(
                                  'Edit Profile',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (profile.phone.isNotEmpty) _InfoLine(icon: Icons.call, text: profile.phone),
                  _InfoLine(icon: Icons.email_outlined, text: profile.email.isNotEmpty ? profile.email : fallbackEmail),
                  if (profile.location.isNotEmpty)
                    _InfoLine(
                      icon: Icons.location_on_outlined,
                      text: profile.location,
                    ),
                  const SizedBox(height: 10),
                  const Divider(color: AppColors.inputBorder),
                  const SizedBox(height: 8),
                  _ActionTile(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings coming soon')));
                    },
                  ),
                  _ActionTile(
                    icon: Icons.location_on_outlined,
                    title: 'Saved Addresses',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Addresses coming soon')));
                    },
                  ),
                  _ActionTile(
                    icon: Icons.payment_outlined,
                    title: 'Payment Methods',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment Methods coming soon')));
                    },
                  ),
                  _ActionTile(
                    icon: Icons.help_outline,
                    title: 'Help & Support',
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Help & Support coming soon')));
                    },
                  ),
                  const SizedBox(height: 10),
                  const Divider(color: AppColors.inputBorder),
                  const SizedBox(height: 8),
                  const Text(
                    'Recent Orders',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (profile.recentOrders.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text('No recent orders.', style: TextStyle(color: AppColors.textGrey, fontSize: 14)),
                    )
                  else
                    ...profile.recentOrders.map((CustomerProfileOrder order) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: InkWell(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Opening Order ${order.id}...')));
                          },
                          child: _ProfileOrderCard(
                            order: order,
                            statusColor: _statusColor(order.status),
                          ),
                        ),
                      );
                    }),
                  const SizedBox(height: 10),
                  const Text(
                    'Favorite Shops',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (profile.favoriteShops.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text('No favorite shops yet.', style: TextStyle(color: AppColors.textGrey, fontSize: 14)),
                    )
                  else
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: profile.favoriteShops
                          .map((CustomerFavoriteShop shop) {
                            return InkWell(
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Opening ${shop.name}...')));
                              },
                              child: _FavoriteShop(
                                name: shop.name,
                                category: shop.category,
                              ),
                            );
                          })
                          .toList(growable: false),
                    ),
                  const SizedBox(height: 12),
                  const Text(
                    'My Reviews',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (profile.reviews.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text('You have not written any reviews yet.', style: TextStyle(color: AppColors.textGrey, fontSize: 14)),
                    )
                  else
                    ...profile.reviews.map((CustomerReview review) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: InkWell(
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Opening review for ${review.shop}...')));
                          },
                          child: _ReviewCard(review: review),
                        ),
                      );
                    }),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.read<AuthController>().logout();
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          LoginHomeScreen.routeName,
                          (Route<dynamic> route) => false,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFEF4444),
                        side: const BorderSide(color: Color(0xFFEF4444)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text('Log Out'),
                    ),
                  ),
                  const SizedBox(height: 20),
                ] else
                  const _ProfileStatusCard(
                    title: 'Profile unavailable',
                    message: 'No profile data is available right now.',
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _statusColor(CustomerProfileOrderStatus status) {
    switch (status) {
      case CustomerProfileOrderStatus.shipping:
        return const Color(0xFF3B82F6);
      case CustomerProfileOrderStatus.delivered:
        return AppColors.primary;
      case CustomerProfileOrderStatus.pending:
        return const Color(0xFFD97706);
      case CustomerProfileOrderStatus.cancelled:
        return const Color(0xFFEF4444);
    }
  }
}

class _ProfileStatusCard extends StatelessWidget {
  const _ProfileStatusCard({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.showLoader = false,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showLoader;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (showLoader) ...<Widget>[
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: 8),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: <Widget>[
          Icon(icon, size: 15, color: AppColors.textDark),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileOrderCard extends StatelessWidget {
  const _ProfileOrderCard({required this.order, required this.statusColor});

  final CustomerProfileOrder order;
  final Color statusColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'Order ${order.id}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  order.status.name[0].toUpperCase() +
                      order.status.name.substring(1),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            order.date,
            style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            order.title,
            style: const TextStyle(color: AppColors.textDark, fontSize: 13),
          ),
          const SizedBox(height: 2),
          Text(
            order.quantity,
            style: const TextStyle(color: AppColors.textGrey, fontSize: 12),
          ),
          const SizedBox(height: 6),
          Text(
            'RS ${order.amount.toStringAsFixed(0)}',
            style: const TextStyle(
              color: AppColors.textDark,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _FavoriteShop extends StatelessWidget {
  const _FavoriteShop({required this.name, required this.category});

  final String name;
  final String category;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: <Color>[Color(0xFF93C5FD), Color(0xFF2563EB)],
            ),
          ),
          child: const Icon(Icons.person, color: AppColors.white, size: 20),
        ),
        const SizedBox(height: 6),
        Text(
          name,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textDark,
          ),
        ),
        Text(
          category,
          style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final CustomerReview review;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.inputBorder)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                review.shop,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textDark,
                  fontSize: 15,
                ),
              ),
              const Spacer(),
              ..._ratingStars(review.rating),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            review.review,
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          const SizedBox(height: 3),
          Text(
            review.date,
            style: const TextStyle(fontSize: 11, color: AppColors.cardBorder),
          ),
        ],
      ),
    );
  }

  List<Widget> _ratingStars(double rating) {
    final int fullStars = rating.floor();
    final bool hasHalf = (rating - fullStars) >= 0.5;

    return List<Widget>.generate(5, (int index) {
      if (index < fullStars) {
        return const Icon(Icons.star, color: Color(0xFFFBBF24), size: 15);
      }
      if (index == fullStars && hasHalf) {
        return const Icon(Icons.star_half, color: Color(0xFFFBBF24), size: 15);
      }
      return const Icon(Icons.star_border, color: Color(0xFFFBBF24), size: 15);
    });
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 20, color: AppColors.textDark),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, size: 20, color: AppColors.textGrey),
          ],
        ),
      ),
    );
  }
}
