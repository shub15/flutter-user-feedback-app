import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/app_colors.dart';
import '../../core/app_router.dart';
import '../../core/formatters.dart';
import '../../data/models/feedback_draft.dart';
import '../../data/models/media.dart';
import '../../data/models/owner.dart';
import '../../logic/auth/auth_bloc.dart';
import '../../logic/feedback/feedback_bloc.dart';
import '../../logic/feedback/feedback_event.dart';
import '../../logic/feedback/feedback_state.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_snack_bar.dart';
import '../widgets/flow_scaffold.dart';
import '../widgets/flow_top_bar.dart';
import '../widgets/media_widgets.dart';
import '../widgets/owner_avatar.dart';
import 'thank_you_screen.dart';

enum _MediaAction { photos, cameraPhoto, galleryVideo, cameraVideo }

class MediaCollectionScreen extends StatefulWidget {
  const MediaCollectionScreen({super.key});

  @override
  State<MediaCollectionScreen> createState() => _MediaCollectionScreenState();
}

class _MediaCollectionScreenState extends State<MediaCollectionScreen> {
  static const Uuid _uuid = Uuid();
  final ImagePicker _picker = ImagePicker();

  bool get _isSubmitting => context.read<FeedbackBloc>().state.isSubmitting;

  Future<void> _openSourceSheet() async {
    if (_isSubmitting) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final _MediaAction? action = await showModalBottomSheet<_MediaAction>(
      context: context,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Add media',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontSize: 21),
              ),
              const SizedBox(height: 16),
              _SourceOption(
                icon: Icons.photo_library_outlined,
                title: 'Photos',
                onTap: () => Navigator.of(context).pop(_MediaAction.photos),
              ),
              _SourceOption(
                icon: Icons.camera_alt_outlined,
                title: 'Take a photo',
                onTap: () =>
                    Navigator.of(context).pop(_MediaAction.cameraPhoto),
              ),
              _SourceOption(
                icon: Icons.video_library_outlined,
                title: 'Choose a video',
                onTap: () =>
                    Navigator.of(context).pop(_MediaAction.galleryVideo),
              ),
              _SourceOption(
                icon: Icons.videocam_outlined,
                title: 'Record a video',
                onTap: () =>
                    Navigator.of(context).pop(_MediaAction.cameraVideo),
              ),
            ],
          ),
        );
      },
    );

    if (action == null || !mounted) return;
    await _handleAction(action);
  }

  Future<void> _handleAction(_MediaAction action) async {
    try {
      final List<XFile> files = <XFile>[];
      switch (action) {
        case _MediaAction.photos:
          files.addAll(
            await _picker.pickMultiImage(imageQuality: 88, maxWidth: 2400),
          );
        case _MediaAction.cameraPhoto:
          final XFile? photo = await _picker.pickImage(
            source: ImageSource.camera,
            imageQuality: 88,
            maxWidth: 2400,
          );
          if (photo != null) files.add(photo);
        case _MediaAction.galleryVideo:
          final XFile? video = await _picker.pickVideo(
            source: ImageSource.gallery,
            maxDuration: const Duration(minutes: 2),
          );
          if (video != null) files.add(video);
        case _MediaAction.cameraVideo:
          final XFile? video = await _picker.pickVideo(
            source: ImageSource.camera,
            maxDuration: const Duration(minutes: 2),
          );
          if (video != null) files.add(video);
      }

      if (files.isEmpty || !mounted) return;

      final FeedbackState state = context.read<FeedbackBloc>().state;
      final int remaining = state.maxMedia - state.draft.media.length;
      if (remaining <= 0) {
        showAppSnackBar(
          context,
          'You can attach up to ${state.maxMedia} files.',
          isError: true,
        );
        return;
      }

      final List<XFile> accepted = files
          .take(remaining)
          .toList(growable: false);
      final List<PendingMedia> pending = <PendingMedia>[];
      for (final XFile file in accepted) {
        final String fileName = file.name.trim().isEmpty
            ? Formatters.fileName(file.path)
            : file.name;
        final String? detectedMime =
            file.mimeType ??
            lookupMimeType(file.path) ??
            lookupMimeType(fileName);
        final String mimeType = detectedMime ?? _fallbackMime(fileName);
        final MediaKind kind = mimeType.startsWith('video/')
            ? MediaKind.video
            : MediaKind.image;
        final int size = await file.length();
        pending.add(
          PendingMedia(
            id: _uuid.v4(),
            path: file.path,
            fileName: fileName,
            mimeType: mimeType,
            sizeBytes: size,
            kind: kind,
          ),
        );
      }

      if (!mounted || pending.isEmpty) return;
      HapticFeedback.lightImpact();
      context.read<FeedbackBloc>().add(MediaAdded(pending));

      if (files.length > accepted.length) {
        showAppSnackBar(
          context,
          'Only $remaining more ${remaining == 1 ? 'file was' : 'files were'} '
          'added — the limit is ${state.maxMedia}.',
        );
      }
    } on PlatformException catch (error) {
      if (!mounted) return;
      final String message = switch (error.code) {
        'photo_access_denied' =>
          'Photo access is denied. Enable it in system settings to attach '
              'screenshots.',
        'camera_access_denied' =>
          'Camera access is denied. Enable it in system settings to take '
              'photos or videos.',
        _ => 'The picker could not open (${error.code}). Please try again.',
      };
      showAppSnackBar(context, message, isError: true);
    } catch (_) {
      if (!mounted) return;
      showAppSnackBar(
        context,
        'That file could not be attached. Please try another one.',
        isError: true,
      );
    }
  }

  String _fallbackMime(String fileName) {
    final String lower = fileName.toLowerCase();
    if (lower.endsWith('.mp4') ||
        lower.endsWith('.mov') ||
        lower.endsWith('.mkv') ||
        lower.endsWith('.webm')) {
      return 'video/mp4';
    }
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }

  void _submit(Owner owner) {
    if (_isSubmitting) return;
    FocusManager.instance.primaryFocus?.unfocus();
    HapticFeedback.mediumImpact();
    context.read<FeedbackBloc>().add(FeedbackSubmitRequested(owner: owner));
  }

  void _goToThankYou() {
    HapticFeedback.heavyImpact();
    Navigator.of(context).pushAndRemoveUntil(
      fadeScalePageRoute<void>(const ThankYouScreen()),
      (Route<dynamic> route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Owner? owner = context.watch<AuthBloc>().state.owner;

    return BlocConsumer<FeedbackBloc, FeedbackState>(
      listenWhen: (FeedbackState previous, FeedbackState current) =>
          (current.status == FeedbackStatus.submitted &&
              previous.status != FeedbackStatus.submitted) ||
          (current.errorMessage != null &&
              current.errorMessage != previous.errorMessage),
      listener: (BuildContext context, FeedbackState state) {
        if (state.status == FeedbackStatus.submitted) {
          _goToThankYou();
          return;
        }
        if (state.errorMessage != null) {
          showAppSnackBar(context, state.errorMessage!, isError: true);
          context.read<FeedbackBloc>().add(const FeedbackErrorDismissed());
        }
      },
      builder: (BuildContext context, FeedbackState state) {
        final FeedbackDraft draft = state.draft;
        final List<PendingMedia> media = draft.media;
        final bool canAdd = state.canAddMedia && !state.isSubmitting;

        return PopScope(
          canPop: !state.isSubmitting,
          child: FlowScaffold(
            topBar: FlowTopBar(
              onBack: state.isSubmitting
                  ? null
                  : () => Navigator.of(context).pop(),
              trailing: owner == null
                  ? null
                  : OwnerAvatar(owner: owner, size: 36, showBorder: false),
            ),
            step: 3,
            stepLabel: media.isEmpty
                ? 'Media'
                : '${media.length} of ${state.maxMedia} files',
            title: 'Add media',
            subtitle: 'Optional screenshots or a short video.',
            bottom: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                PrimaryButton(
                  label: 'Submit',
                  icon: Icons.send_rounded,
                  isLoading: state.isSubmitting,
                  loadingLabel: 'Saving…',
                  onPressed: owner == null ? null : () => _submit(owner),
                ),
                const SizedBox(height: 10),
                Text(
                  'Saved to this device.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontSize: 11, color: AppColors.muted),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 320),
                  switchInCurve: Curves.easeOutCubic,
                  child: media.isEmpty
                      ? MediaDropZone(
                          key: const ValueKey<String>('empty-media'),
                          onAdd: _openSourceSheet,
                          remaining: state.maxMedia,
                        )
                      : Column(
                          key: const ValueKey<String>('media-grid'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Text(
                                  'ATTACHMENTS',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: AppColors.muted,
                                        fontSize: 10,
                                        letterSpacing: 1.2,
                                      ),
                                ),
                                const Spacer(),
                                Text(
                                  '${media.length}/${state.maxMedia}',
                                  style: Theme.of(context).textTheme.labelSmall
                                      ?.copyWith(
                                        color: AppColors.muted,
                                        fontSize: 10.5,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: media.length + (canAdd ? 1 : 0),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing: 11,
                                    mainAxisSpacing: 11,
                                    childAspectRatio: 1.12,
                                  ),
                              itemBuilder: (BuildContext context, int index) {
                                if (index >= media.length) {
                                  return _AddMoreTile(onTap: _openSourceSheet);
                                }
                                final PendingMedia item = media[index];
                                return MediaThumbnail(
                                  media: item,
                                  index: index,
                                  onRemove: () {
                                    HapticFeedback.selectionClick();
                                    context.read<FeedbackBloc>().add(
                                      MediaRemoved(item.id),
                                    );
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 18),
                _ReportSummary(draft: draft),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AddMoreTile extends StatelessWidget {
  const _AddMoreTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Add more media',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.fieldFill,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: AppColors.primary,
                    size: 21,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Add more',
                  style: TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.inkSoft,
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

class _ReportSummary extends StatelessWidget {
  const _ReportSummary({required this.draft});

  final FeedbackDraft draft;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    final String name = draft.userName.isEmpty ? 'Unknown' : draft.userName;
    final String issue = draft.issueTitle.isEmpty
        ? 'No title'
        : draft.issueTitle;

    return AppCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 16,
      color: AppColors.surface,
      borderColor: AppColors.border,
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 17,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  issue,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall?.copyWith(
                    fontSize: 11.5,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SourceOption extends StatelessWidget {
  const _SourceOption({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.fieldFill,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: <Widget>[
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, size: 19, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.muted,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
