import 'dart:io';

import 'package:andillo/app/theme/theme_extensions.dart';
import 'package:andillo/features/library/domain/library_models.dart';
import 'package:material_ui/material_ui.dart';

class ShowCover extends StatelessWidget {
  const ShowCover({
    required this.show,
    this.width,
    this.height,
    this.radius = AndilloRadii.md,
    super.key,
  });

  final Show show;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = context.andillo;
    final cover = show.coverPath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: width,
        height: height,
        child: cover != null && File(cover).existsSync()
            ? Image.file(
                File(cover),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _Placeholder(title: show.title, colors: colors),
              )
            : _Placeholder(title: show.title, colors: colors),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title, required this.colors});

  final String title;
  final AndilloColors colors;

  @override
  Widget build(BuildContext context) {
    final initials = title.trim().isEmpty
        ? '?'
        : title.trim().substring(0, title.trim().length >= 2 ? 2 : 1);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.surfaceAlt, colors.surfaceHi],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          color: colors.primary.withValues(alpha: 0.7),
          fontSize: 34,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
