import 'package:flutter/material.dart';

import '../models/farmer_profile.dart';
import '../models/farmer_listing.dart';
import '../services/farmer_profile_service_factory.dart';
import '../services/inventory_service_factory.dart';
import '../state/farmer_profile_controller.dart';
import '../state/farmer_inventory_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/farmer_side_widgets.dart';

class FarmerProfileTabScreen extends StatefulWidget {
  const FarmerProfileTabScreen({
    super.key,
    required this.userName,
    required this.farmName,
    required this.location,
    required this.onOpenShop,
    required this.onOpenAnalytics,
    required this.onOpenSupport,
    required this.onLogout,
  });

  final String userName;
  final String farmName;
  final String location;
  final VoidCallback onOpenShop;
  final VoidCallback onOpenAnalytics;
  final VoidCallback onOpenSupport;
  final VoidCallback onLogout;

  @override
  State<FarmerProfileTabScreen> createState() => _FarmerProfileTabScreenState();
}

class _FarmerProfileTabScreenState extends State<FarmerProfileTabScreen> {
  late final FarmerProfileController _controller;
  late final FarmerInventoryController _inventoryController;

  @override
  void initState() {
    super.initState();
    _controller = FarmerProfileController(
      profileService: buildFarmerProfileService(
        userName: widget.userName,
        farmName: widget.farmName,
        location: widget.location,
      ),
    );
    _controller.loadProfile();
    _inventoryController = FarmerInventoryController(
      inventoryService: buildInventoryService(),
    );
    _inventoryController.loadListings();
  }

  @override
  void dispose() {
    _controller.dispose();
    _inventoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[_controller, _inventoryController]),
      builder: (BuildContext context, Widget? child) {
        final FarmerProfileData? profile = _controller.profile;
        final List<FarmerListing> listings = _inventoryController.allListings;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FarmerAppHeader(userName: profile?.fullName ?? widget.userName),
                const SizedBox(height: 10),
                if (_controller.isLoading && profile == null)
                  const _ProfileStatusCard(
                    title: 'Loading farm profile...',
                    message:
                        'Please wait while we fetch your farm information.',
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                          image: DecorationImage(
                            fit: BoxFit.cover,
                            image: NetworkImage(profile.avatarUrl),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              profile.fullName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.location_on,
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    profile.location,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textGrey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.edit_square,
                        color: AppColors.primary,
                        size: 22,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Farm Name',
                    style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                  ),
                  Text(
                    profile.farmName,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Description',
                    style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    profile.description,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.25,
                      color: AppColors.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: profile.badges
                        .map((String badge) {
                          return FarmerTag(
                            label: badge,
                            background: const Color(0xFFD1FAE5),
                            foreground: AppColors.primary,
                          );
                        })
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Quick Actions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  _QuickActionTile(
                    icon: Icons.inventory_2,
                    label: 'My Products (${listings.length})',
                    onTap: widget.onOpenShop,
                  ),
                  _QuickActionTile(
                    icon: Icons.insights,
                    label: 'Analytics',
                    onTap: widget.onOpenAnalytics,
                  ),
                  _QuickActionTile(
                    icon: Icons.support_agent,
                    label: 'Help & Support',
                    onTap: widget.onOpenSupport,
                  ),
                  const SizedBox(height: 4),
                  _MyProductsPreview(
                    listings: listings,
                    onTapShop: widget.onOpenShop,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton.icon(
                      onPressed: widget.onLogout,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFEF4444)),
                        foregroundColor: const Color(0xFFEF4444),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: const Icon(Icons.logout, size: 16),
                      label: const Text('Logout'),
                    ),
                  ),
                ] else
                  const _ProfileStatusCard(
                    title: 'Profile unavailable',
                    message: 'No farm profile data is available right now.',
                  ),
              ],
            ),
          ),
        );
      },
    );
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

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: ListTile(
        dense: true,
        onTap: onTap,
        leading: Icon(icon, color: AppColors.primary, size: 18),
        title: Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.textDark,
          ),
        ),
        trailing: const Icon(Icons.chevron_right, color: AppColors.cardBorder),
      ),
    );
  }
}

class _MyProductsPreview extends StatelessWidget {
  const _MyProductsPreview({
    required this.listings,
    required this.onTapShop,
  });

  final List<FarmerListing> listings;
  final VoidCallback onTapShop;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 4, bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.inventory_2_outlined, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'My Products',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              TextButton(
                onPressed: onTapShop,
                child: const Text('Open shop'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            listings.isEmpty
                ? 'No products published yet.'
                : '${listings.length} product${listings.length == 1 ? '' : 's'} published.',
            style: const TextStyle(fontSize: 12, color: AppColors.textGrey),
          ),
          if (listings.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: listings
                  .take(3)
                  .map(
                    (FarmerListing listing) => Chip(
                      label: Text(
                        listing.cropName,
                        overflow: TextOverflow.ellipsis,
                      ),
                      backgroundColor: AppColors.white,
                      side: const BorderSide(color: AppColors.inputBorder),
                    ),
                  )
                  .toList(growable: false),
            ),
          ],
        ],
      ),
    );
  }
}
