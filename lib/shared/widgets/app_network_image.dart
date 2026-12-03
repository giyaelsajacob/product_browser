import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// Builds a widget that displays a remote image.
///
/// Injected through [Provider] so tests can replace network images with a
/// static placeholder (widget tests have no network access).
typedef NetworkImageBuilder = Widget Function(
  BuildContext context,
  String url,
  BoxFit fit,
);

/// Default builder: disk-cached images, so pictures already seen remain
/// visible offline.
Widget cachedNetworkImageBuilder(BuildContext context, String url, BoxFit fit) {
  return CachedNetworkImage(
    imageUrl: url,
    fit: fit,
    fadeInDuration: const Duration(milliseconds: 200),
    placeholder: (context, _) => const ImagePlaceholder(loading: true),
    errorWidget: (context, _, _) => const ImagePlaceholder(),
  );
}

class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage(this.url, {super.key, this.fit = BoxFit.contain});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    if (url.isEmpty) return const ImagePlaceholder();
    return context.read<NetworkImageBuilder>()(context, url, fit);
  }
}

class ImagePlaceholder extends StatelessWidget {
  const ImagePlaceholder({super.key, this.loading = false});

  final bool loading;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerHigh,
      child: Center(
        child: loading
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                Icons.image_not_supported_outlined,
                color: scheme.onSurfaceVariant,
              ),
      ),
    );
  }
}
