import 'dart:ui';

import 'package:abeltech_assignment/features/products/presentation/widgets/product_details_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/product_details_bloc.dart';
import '../bloc/product_details_event.dart';
import '../bloc/product_details_state.dart';
import '../widgets/product_image_gallery.dart';

class ProductDetailsPage extends StatelessWidget {
  const ProductDetailsPage({super.key});

  static const Color bg = Color(0xFFF6F7F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color ink = Color(0xFF0D0F12);
  static const Color inkMuted = Color(0xFF5F6672);
  static const Color border = Color(0xFFE5E7EB);
  static const Color accent = Color(0xFF2563EB);
  static const Color discountRed = Color(0xFFE11D48);
  static const Color inStockGreen = Color(0xFF059669);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: BlocBuilder<ProductDetailsBloc, ProductDetailsState>(
        builder: (context, state) {
          if (state is ProductDetailsLoading) {
            return const ProductDetailsShimmer();
          }

          if (state is ProductDetailsError) {
            return _StateView(
              message: state.message,
              onRetry: () {
                final id = int.tryParse(
                  GoRouterState.of(context).pathParameters['id'] ?? '',
                );
                if (id != null) {
                  context.read<ProductDetailsBloc>().add(
                    RetryFetchProductDetails(id),
                  );
                }
              },
            );
          }

          if (state is ProductDetailsLoaded) {
            final product = state.product;
            final inStock = product.stock > 0;

            return Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: double.infinity,
                            decoration: const BoxDecoration(
                              color: surface,
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.circular(28),
                              ),
                              border: Border(bottom: BorderSide(color: border)),
                            ),
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                bottom: Radius.circular(28),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  top: 40,
                                  bottom: 12,
                                ),
                                child: ProductImageGallery(
                                  images: product.images,
                                  thumbnail: product.thumbnail,
                                ),
                              ),
                            ),
                          ),

                          SafeArea(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _CircleIconButton(
                                    icon: Icons.arrow_back_ios_new_rounded,
                                    onTap: () => context.canPop()
                                        ? context.pop()
                                        : Navigator.pop(context),
                                  ),
                                  if (product.discountPercentage > 0)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: discountRed,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '-${product.discountPercentage.toStringAsFixed(0)}%',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  product.category.toUpperCase(),
                                  style: const TextStyle(
                                    color: accent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.4,
                                  ),
                                ),
                                if (product.brand?.isNotEmpty == true) ...[
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: Text(
                                      '·',
                                      style: TextStyle(
                                        color: inkMuted,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  Text(
                                    product.brand!,
                                    style: const TextStyle(
                                      color: inkMuted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ],
                            ),

                            const SizedBox(height: 10),

                            Text(
                              product.title,
                              style: const TextStyle(
                                color: ink,
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                height: 1.18,
                                letterSpacing: -0.6,
                              ),
                            ),

                            const SizedBox(height: 16),

                            Wrap(
                              spacing: 10,
                              runSpacing: 8,
                              children: [
                                _MetaPill(
                                  icon: Icons.star_rounded,
                                  iconColor: const Color(0xFFF59E0B),
                                  text: product.rating.toStringAsFixed(1),
                                ),
                                _MetaPill(
                                  dotColor: inStock
                                      ? inStockGreen
                                      : discountRed,
                                  text: inStock
                                      ? '${product.stock} in stock'
                                      : 'Out of stock',
                                ),
                                if (product.discountPercentage > 0)
                                  _MetaPill(
                                    text:
                                        'Save ${product.discountPercentage.toStringAsFixed(1)}%',
                                    textColor: discountRed,
                                    bgColor: discountRed.withValues(
                                      alpha: 0.06,
                                    ),
                                    borderColor: discountRed.withValues(
                                      alpha: 0.18,
                                    ),
                                  ),
                              ],
                            ),

                            const SizedBox(height: 28),

                            const _SectionHeader(title: 'Overview'),
                            const SizedBox(height: 10),
                            _CleanCard(
                              child: Text(
                                product.description.isEmpty
                                    ? 'No description available.'
                                    : product.description,
                                style: const TextStyle(
                                  color: inkMuted,
                                  fontSize: 14.5,
                                  height: 1.65,
                                ),
                              ),
                            ),

                            const SizedBox(height: 26),

                            const _SectionHeader(title: 'Specifications'),
                            const SizedBox(height: 10),
                            _CleanCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 8,
                              ),
                              child: Column(
                                children: [
                                  _DetailRow(
                                    label: 'Brand',
                                    value: product.brand?.isNotEmpty == true
                                        ? product.brand!
                                        : '—',
                                  ),
                                  const Divider(height: 1, color: border),
                                  _DetailRow(
                                    label: 'Category',
                                    value: _capitalize(product.category),
                                  ),
                                  const Divider(height: 1, color: border),
                                  _DetailRow(
                                    label: 'Product ID',
                                    value:
                                        '#${product.id.toString().padLeft(4, '0')}',
                                  ),
                                  const Divider(height: 1, color: border),
                                  _DetailRow(
                                    label: 'Availability',
                                    value: inStock
                                        ? 'In stock'
                                        : 'Out of stock',
                                    valueColor: inStock
                                        ? inStockGreen
                                        : discountRed,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: ClipRect(
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                      child: Container(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                        decoration: BoxDecoration(
                          color: surface.withValues(alpha: 0.88),
                          border: const Border(top: BorderSide(color: border)),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Row(
                            children: [
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Total price',
                                    style: TextStyle(
                                      color: inkMuted,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '\$${product.price.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: ink,
                                      fontSize: 23,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: SizedBox(
                                  height: 52,
                                  child: FilledButton(
                                    onPressed: inStock ? () {} : null,
                                    style: FilledButton.styleFrom(
                                      backgroundColor: ink,
                                      disabledBackgroundColor:
                                          Colors.grey.shade300,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    child: const Text(
                                      'Add to cart',
                                      style: TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: -0.1,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  static String _capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ProductDetailsPage.surface.withValues(alpha: 0.92),
      shape: const CircleBorder(
        side: BorderSide(color: ProductDetailsPage.border),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: ProductDetailsPage.ink, size: 17),
        ),
      ),
    );
  }
}

class _CleanCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _CleanCard({
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: ProductDetailsPage.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProductDetailsPage.border),
      ),
      child: child,
    );
  }
}

class _MetaPill extends StatelessWidget {
  final IconData? icon;
  final Color? iconColor;
  final Color? dotColor;
  final String text;
  final Color? textColor;
  final Color? bgColor;
  final Color? borderColor;

  const _MetaPill({
    this.icon,
    this.iconColor,
    this.dotColor,
    required this.text,
    this.textColor,
    this.bgColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: bgColor ?? ProductDetailsPage.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor ?? ProductDetailsPage.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: iconColor ?? ProductDetailsPage.ink),
            const SizedBox(width: 5),
          ],
          if (dotColor != null) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
          ],
          Text(
            text,
            style: TextStyle(
              color: textColor ?? ProductDetailsPage.ink,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: ProductDetailsPage.ink,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: ProductDetailsPage.inkMuted,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: valueColor ?? ProductDetailsPage.ink,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StateView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _StateView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: ProductDetailsPage.surface,
                shape: BoxShape.circle,
                border: Border.all(color: ProductDetailsPage.border),
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 32,
                color: ProductDetailsPage.inkMuted,
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Unable to load product',
              style: TextStyle(
                color: ProductDetailsPage.ink,
                fontWeight: FontWeight.w700,
                fontSize: 18,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: ProductDetailsPage.inkMuted,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try again'),
              style: FilledButton.styleFrom(
                backgroundColor: ProductDetailsPage.ink,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
