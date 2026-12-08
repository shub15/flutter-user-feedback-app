import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/app_colors.dart';
import '../../data/models/media.dart';
import 'dashed_border.dart';

/// Empty / add-more surface for attachments.
class MediaDropZone extends StatelessWidget {
  const MediaDropZone({
    super.key,
    required this.onAdd,
    this.compact = false,
    this.remaining = 6,
  });

  final VoidCallback onAdd;
  final bool compact;
  final int remaining;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: 'Add photos or a video',
      child: InkWell(
        onTap: onAdd,
        borderRadius: BorderRadius.circular(22),
        child: DashedBorder(
          radius: 22,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 20,
              vertical: compact ? 18 : 30,
            ),
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: <Widget>[
                Container(
                  width: compact ? 40 : 50,
                  height: compact ? 40 : 50,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    Icons.add_photo_alternate_rounded,
                    color: Colors.white,
                    size: compact ? 20 : 24,
                  ),
                ),
                SizedBox(height: compact ? 10 : 14),
                Text(
                  compact ? 'Add more' : 'Add photos or video',
                  style: text.titleSmall?.copyWith(
                    fontSize: compact ? 13 : 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  compact ? '$remaining left' : 'Up to $remaining files',
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MediaThumbnail extends StatelessWidget {
  const MediaThumbnail({
    super.key,
    required this.media,
    required this.onRemove,
    this.index = 0,
  });

  final PendingMedia media;
  final VoidCallback onRemove;
  final int index;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if (media.kind.isVideo)
            Container(color: AppColors.navy)
          else
            Image.file(
              File(media.path),
              fit: BoxFit.cover,
              cacheWidth: 700,
              errorBuilder: (_, _, _) => Container(
                color: AppColors.fieldFill,
                alignment: Alignment.center,
                child: const Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.muted,
                ),
              ),
            ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 52,
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.55)),
          ),
          if (media.kind.isVideo)
            const Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(0xCCFFFFFF),
                  shape: BoxShape.circle,
                ),
                child: SizedBox(
                  width: 46,
                  height: 46,
                  child: Icon(
                    Icons.play_arrow_rounded,
                    color: AppColors.ink,
                    size: 27,
                  ),
                ),
              ),
            ),
          Positioned(
            left: 11,
            right: 44,
            bottom: 10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  media.fileName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    color: Colors.white,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  media.formattedSize,
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: Semantics(
              label: 'Remove ${media.fileName}',
              button: true,
              child: Material(
                color: Colors.black.withValues(alpha: 0.5),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onRemove,
                  child: const SizedBox(
                    width: 28,
                    height: 28,
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
