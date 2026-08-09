import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../features/home/data/models/church_model.dart';


enum ChurchImageVariant { hero, thumbnail }

class ChurchImage extends StatelessWidget {
  final ChurchModel church;
  final ChurchImageVariant variant;
  final BoxFit fit;

  const ChurchImage({
    super.key,
    required this.church,
    required this.variant,
    this.fit = BoxFit.cover,
  });

  // Bundled default images (see assets/images/, registered in pubspec.yaml).
  static const _defaultHero = 'assets/images/church_primary.jpg';
  static const _defaultThumbnail = 'assets/images/church_exterior_preview.jpg';

  String get _fallbackAsset =>
      variant == ChurchImageVariant.hero ? _defaultHero : _defaultThumbnail;

  bool _isLocalAsset(String path) => path.startsWith('assets/');

  @override
  Widget build(BuildContext context) {
    final url = church.images.isNotEmpty ? church.images.first : null;

    if (url == null || url.isEmpty) {
      return Image.asset(_fallbackAsset, fit: fit);
    }

    if (_isLocalAsset(url)) {
      return Image.asset(
        url,
        fit: fit,
        errorBuilder: (_, __, ___) => Image.asset(_fallbackAsset, fit: fit),
      );
    }

    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      placeholder: (_, __) => Image.asset(_fallbackAsset, fit: fit),
      errorWidget: (_, __, ___) => Image.asset(_fallbackAsset, fit: fit),
    );
  }
}
