import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ProductImageGallery extends StatefulWidget {
  final List<String> images;
  final String thumbnail;

  const ProductImageGallery({
    super.key,
    required this.images,
    required this.thumbnail,
  });

  @override
  State<ProductImageGallery> createState() => _ProductImageGalleryState();
}

class _ProductImageGalleryState extends State<ProductImageGallery> {
  int currentIndex = 0;

  List<String> get galleryImages {
    final images = widget.images.isNotEmpty
        ? widget.images
        : [widget.thumbnail];

    return images.where((image) => image.isNotEmpty).toList();
  }

  @override
  Widget build(BuildContext context) {
    final images = galleryImages;

    if (images.isEmpty) {
      return Container(
        height: 280,
        color: Colors.grey.shade100,
        child: const Center(
          child: Icon(Icons.image_not_supported_outlined, size: 50),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 280,
          child: PageView.builder(
            itemCount: images.length,
            onPageChanged: (index) {
              setState(() => currentIndex = index);
            },
            itemBuilder: (context, index) {
              return Container(
                color: Colors.grey.shade100,
                padding: const EdgeInsets.all(20),
                child: CachedNetworkImage(
                  imageUrl: images[index],
                  fit: BoxFit.contain,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: const Color(0xFFE5E7EB),
                    highlightColor: const Color(0xFFF9FAFB),
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.white,
                    ),
                  ),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.image_not_supported_outlined),
                ),
              );
            },
          ),
        ),

        if (images.length > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              images.length,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: currentIndex == index ? 18 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: currentIndex == index
                      ? Colors.black
                      : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
