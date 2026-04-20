import 'package:flutter/material.dart';

import '../models/customer_catalog.dart';
import '../services/customer_catalog_service_factory.dart';
import '../state/customer_catalog_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/customer_side_widgets.dart';

class CustomerHomeTabScreen extends StatefulWidget {
  const CustomerHomeTabScreen({super.key, required this.onOpenCart});

  final VoidCallback onOpenCart;

  @override
  State<CustomerHomeTabScreen> createState() => _CustomerHomeTabScreenState();
}

class _CustomerHomeTabScreenState extends State<CustomerHomeTabScreen> {
  late final CustomerCatalogController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CustomerCatalogController(
      catalogService: buildCustomerCatalogService(),
    );
    _controller.loadCatalog();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        return RefreshIndicator(
          onRefresh: _controller.loadCatalog,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CustomerAppHeader(
                    onCartTap: widget.onOpenCart,
                    showCart: true,
                  ),
                  const SizedBox(height: 12),
                  CustomerSearchBar(
                    hint: 'Search products...',
                    onChanged: _controller.setSearchQuery,
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: _controller.categories
                          .map((CustomerCatalogCategory category) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: CustomerFilterChip(
                                label: category.label,
                                selected:
                                    _controller.selectedCategory == category,
                                onTap: () =>
                                    _controller.selectCategory(category),
                              ),
                            );
                          })
                          .toList(growable: false),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Text(
                        '${_controller.filteredProducts.length} Products',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textGrey,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.sort,
                        size: 16,
                        color: AppColors.textGrey,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Sort by: Popular',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (_controller.isLoading && _controller.products.isEmpty)
                    const _CatalogStatusCard(
                      title: 'Loading products...',
                      message: 'Please wait while we fetch the latest catalog.',
                      showLoader: true,
                    )
                  else if (_controller.errorMessage != null &&
                      _controller.products.isEmpty)
                    _CatalogStatusCard(
                      title: 'Unable to load products',
                      message: _controller.errorMessage!,
                      actionLabel: 'Retry',
                      onAction: _controller.loadCatalog,
                    )
                  else if (_controller.filteredProducts.isEmpty)
                    const _CatalogStatusCard(
                      title: 'No products found',
                      message:
                          'Try a different category or come back later for fresh listings.',
                    )
                  else
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _controller.filteredProducts.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio: 0.74,
                          ),
                      itemBuilder: (BuildContext context, int index) {
                        final CustomerProduct product =
                            _controller.filteredProducts[index];

                        return _ProductCard(
                          product: product,
                          isAdding: _controller.isAddingToCart(product.id),
                          isWishlisted: _controller.isWishlisted(product.id),
                          onAdd: () => _addToCart(product),
                          onToggleWishlist: () =>
                              _controller.toggleWishlist(product.id),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _addToCart(CustomerProduct product) async {
    final bool success = await _controller.addToCart(product);

    if (!mounted) {
      return;
    }

    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('${product.name} added to cart')));
      return;
    }

    final String message = _controller.errorMessage?.trim().isNotEmpty == true
        ? _controller.errorMessage!
        : 'Failed to add item to cart.';
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
    _controller.clearError();
  }
}

class _CatalogStatusCard extends StatelessWidget {
  const _CatalogStatusCard({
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

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onAdd,
    required this.isAdding,
    required this.isWishlisted,
    required this.onToggleWishlist,
  });

  final CustomerProduct product;
  final VoidCallback onAdd;
  final bool isAdding;
  final bool isWishlisted;
  final VoidCallback onToggleWishlist;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Stack(
            children: <Widget>[
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(9),
                ),
                child: SizedBox(
                  height: 90,
                  width: double.infinity,
                  child: Image.network(
                    product.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return Container(
                        color: const Color(0xFFE5E7EB),
                        child: const Icon(
                          Icons.image_outlined,
                          color: AppColors.cardBorder,
                        ),
                      );
                    },
                  ),
                ),
              ),
              Positioned(
                top: 4,
                right: 4,
                child: GestureDetector(
                  onTap: onToggleWishlist,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      isWishlisted ? Icons.favorite : Icons.favorite_border,
                      size: 16,
                      color: isWishlisted ? Colors.red : AppColors.textGrey,
                    ),
                  ),
                ),
              ),
              if (product.badge != null)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      product.badge!,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  product.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGrey,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'RS ${product.pricePerUnit.toStringAsFixed(0)}/${product.unitLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: isAdding ? null : onAdd,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: isAdding
                              ? AppColors.primary.withValues(alpha: 0.6)
                              : AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: isAdding
                            ? const Padding(
                                padding: EdgeInsets.all(4),
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.white,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.add,
                                size: 16,
                                color: AppColors.white,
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
    );
  }
}
