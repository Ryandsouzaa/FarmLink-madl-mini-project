import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/farmer_listing.dart';
import '../services/inventory_service_factory.dart';
import '../state/farmer_inventory_controller.dart';
import 'farmer_add_product_screen.dart';
import '../theme/app_theme.dart';
import '../utils/image_source_utils.dart';
import '../widgets/farmer_side_widgets.dart';

class FarmerInventoryTabScreen extends StatefulWidget {
  const FarmerInventoryTabScreen({super.key, required this.userName});

  final String userName;

  @override
  State<FarmerInventoryTabScreen> createState() =>
      _FarmerInventoryTabScreenState();
}

class _FarmerInventoryTabScreenState extends State<FarmerInventoryTabScreen> {
  late final FarmerInventoryController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FarmerInventoryController(
      inventoryService: buildInventoryService(),
    );
    _controller.loadListings();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openAddProduct() async {
    final FarmerListing? newListing = await Navigator.push<FarmerListing>(
      context,
      MaterialPageRoute<FarmerListing>(
        builder: (_) => const FarmerAddProductScreen(),
      ),
    );

    if (!mounted || newListing == null) {
      return;
    }

    final bool success = await _controller.addListing(newListing);
    if (!mounted || success) {
      return;
    }

    _showErrorMessage('Failed to add listing. Please try again.');
  }

  Future<void> _openEditProduct(FarmerListing listing) async {
    final FarmerListing? updatedListing = await Navigator.push<FarmerListing>(
      context,
      MaterialPageRoute<FarmerListing>(
        builder: (_) => FarmerAddProductScreen(initialListing: listing),
      ),
    );

    if (!mounted || updatedListing == null) {
      return;
    }

    final bool success = await _controller.updateListing(updatedListing);
    if (!mounted || success) {
      return;
    }

    _showErrorMessage('Failed to update listing. Please try again.');
  }

  Future<void> _setAvailability(FarmerListing listing, bool value) async {
    final bool success = await _controller.setAvailability(listing, value);
    if (!mounted || success) {
      return;
    }

    _showErrorMessage('Failed to update availability. Please try again.');
  }

  Future<void> _confirmRemoveListing(FarmerListing listing) async {
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete listing?'),
          content: Text(
            'This will remove "${listing.cropName}" from your catalog.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: Color(0xFFDC2626)),
              ),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true || !mounted) {
      return;
    }

    final bool success = await _controller.deleteListing(listing);
    if (!mounted || success) {
      return;
    }

    _showErrorMessage('Failed to delete listing. Please try again.');
  }

  void _showErrorMessage(String fallbackMessage) {
    final String message = _controller.errorMessage?.trim().isNotEmpty == true
        ? _controller.errorMessage!
        : fallbackMessage;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    _controller.clearError();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final FarmerListingCategory? selectedCategory =
            _controller.selectedCategory;
        final List<FarmerListing> filteredListings =
            _controller.filteredListings;

        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                FarmerAppHeader(userName: widget.userName),
                const SizedBox(height: 10),
                const Text(
                  'Product Catalog',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Manage listings, stock, and visibility in your marketplace.',
                  style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: _openAddProduct,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add New Listing'),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _FilterChip(
                      label: 'All',
                      selected: selectedCategory == null,
                      onTap: () => _controller.setCategory(null),
                    ),
                    ...FarmerListingCategory.values.map((
                      FarmerListingCategory category,
                    ) {
                      return _FilterChip(
                        label: category.label,
                        selected: selectedCategory == category,
                        onTap: () => _controller.setCategory(category),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 10),
                if (_controller.isLoading)
                  const _InventoryStatusCard(
                    title: 'Loading listings...',
                    message: 'Please wait while we fetch your product catalog.',
                    showLoader: true,
                  )
                else if (_controller.errorMessage != null &&
                    _controller.allListings.isEmpty)
                  _InventoryStatusCard(
                    title: 'Unable to load listings',
                    message: _controller.errorMessage!,
                    actionLabel: 'Retry',
                    onAction: _controller.loadListings,
                  )
                else if (filteredListings.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.inputBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'No listings found for this category.',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Tap "Add New Listing" to publish your first product.',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...filteredListings.map((FarmerListing listing) {
                    return _ListingCard(
                      listing: listing,
                      onToggleAvailability: (bool value) {
                        _setAvailability(listing, value);
                      },
                      onEdit: () => _openEditProduct(listing),
                      onDelete: () => _confirmRemoveListing(listing),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _InventoryStatusCard extends StatelessWidget {
  const _InventoryStatusCard({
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

class _FilterChip extends StatelessWidget {
  const _FilterChip({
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
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.inputBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.white : AppColors.textDark,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _ListingCard extends StatelessWidget {
  const _ListingCard({
    required this.listing,
    required this.onToggleAvailability,
    required this.onEdit,
    required this.onDelete,
  });

  final FarmerListing listing;
  final ValueChanged<bool> onToggleAvailability;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 70,
                  height: 70,
                  child: _ListingImage(source: listing.imageUrl),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            listing.cropName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                        FarmerTag(
                          label: listing.category.label,
                          background: const Color(0xFFECFDF5),
                          foreground: AppColors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'RS ${listing.pricePerKg.toStringAsFixed(0)}/kg  •  ${listing.quantityKg} kg',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: AppColors.textGrey,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            listing.location,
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
            ],
          ),
          const SizedBox(height: 8),
          Text(
            listing.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textGrey,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              const Text(
                'Available',
                style: TextStyle(fontSize: 13, color: AppColors.textGrey),
              ),
              Switch(
                value: listing.isAvailable,
                activeColor: AppColors.primary,
                onChanged: onToggleAvailability,
              ),
              const Spacer(),
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                color: const Color(0xFF2563EB),
                splashRadius: 18,
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, size: 18),
                color: const Color(0xFFDC2626),
                splashRadius: 18,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ListingImage extends StatelessWidget {
  const _ListingImage({required this.source});

  final String source;

  @override
  Widget build(BuildContext context) {
    final Uint8List? bytes = decodeDataImageUri(source);
    if (bytes != null) {
      return Image.memory(bytes, fit: BoxFit.cover);
    }

    return Image.network(
      source,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          color: const Color(0xFFF3F4F6),
          child: const Icon(
            Icons.image_not_supported_outlined,
            color: AppColors.cardBorder,
          ),
        );
      },
    );
  }
}
