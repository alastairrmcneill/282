import 'package:two_eight_two/support/app_haptics.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/repos/repos.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class FullScreenPhotoViewerArgs {
  final List<MunroPicture> initialPictures;
  final int initialIndex;
  final Future<List<MunroPicture>> Function() fetchMorePhotos;

  FullScreenPhotoViewerArgs({
    required this.initialPictures,
    required this.initialIndex,
    required this.fetchMorePhotos,
  });
}

class FullScreenPhotoViewer extends StatefulWidget {
  static const String route = "/fullScreenPhotoViewer";
  final FullScreenPhotoViewerArgs args;

  const FullScreenPhotoViewer({super.key, required this.args});

  @override
  _FullScreenPhotoViewerState createState() => _FullScreenPhotoViewerState();
}

class _FullScreenPhotoViewerState extends State<FullScreenPhotoViewer> {
  late PageController _pageController;
  List<MunroPicture> photos = [];
  int currentIndex = 0;
  bool isLoading = false;
  final Map<String, Post?> _postCache = {};
  Post? get _currentPost => currentIndex < photos.length
      ? _postCache[photos[currentIndex].postId]
      : null;
  bool _expanded = false;
  bool _zoomed = false;
  final ValueNotifier<double> _dragProgress = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    photos = widget.args.initialPictures;
    currentIndex = widget.args.initialIndex;
    _pageController = PageController(initialPage: currentIndex);
    _fetchPostForCurrentPhoto(currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _dragProgress.dispose();
    super.dispose();
  }

  Future<void> _loadMorePhotos() async {
    if (!isLoading) {
      setState(() => isLoading = true);

      await widget.args.fetchMorePhotos();

      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchPostForCurrentPhoto(int index) async {
    if (index < photos.length) {
      final postId = photos[index].postId;
      if (!_postCache.containsKey(postId)) {
        try {
          final post = await context.read<PostsRepository>().readPostFromUid(
            uid: postId,
          );
          if (mounted) setState(() => _postCache[postId] = post);
        } catch (error, stackTrace) {
          if (mounted) {
            context.read<Logger>().error(
              'Failed to fetch post for photo',
              error: error,
              stackTrace: stackTrace,
              context: {'postId': postId},
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        children: [
          ValueListenableBuilder<double>(
            valueListenable: _dragProgress,
            builder: (context, progress, _) => ColoredBox(
              color: Colors.black.withValues(alpha: 1 - progress),
              child: const SizedBox.expand(),
            ),
          ),
          DragToDismiss(
            enabled: !_zoomed && !_expanded,
            onDismissed: () => Navigator.of(context).pop(),
            onProgress: (progress) => _dragProgress.value = progress,
            child: PhotoViewGallery.builder(
              itemCount: photos.length,
              pageController: _pageController,
              onPageChanged: (index) async {
                setState(() => currentIndex = index);
                if (currentIndex + 1 < photos.length) {
                  await _fetchPostForCurrentPhoto(currentIndex + 1);
                }
                if (index == photos.length - 1) await _loadMorePhotos();
              },
              scaleStateChangedCallback: (state) {
                final zoomed =
                    state != PhotoViewScaleState.initial &&
                    state != PhotoViewScaleState.zoomedOut;
                if (zoomed != _zoomed) {
                  setState(() => _zoomed = zoomed);
                }
              },
              builder: (context, index) {
                return PhotoViewGalleryPageOptions(
                  tightMode: false,
                  heroAttributes: PhotoViewHeroAttributes(
                    tag: photos[index].heroTag,
                  ),
                  imageProvider: CachedNetworkImageProvider(
                    photos[index].imageUrl,
                  ),
                  initialScale: PhotoViewComputedScale.contained,
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 2,
                  errorBuilder: (context, error, stackTrace) {
                    context.read<Logger>().logPossibleNetworkError(
                      'Failed to load photo',
                      error,
                      stackTrace: stackTrace,
                      context: {'imageUrl': photos[index].imageUrl},
                    );
                    return const Center(
                      child: Icon(
                        PhosphorIconsRegular.warning,
                        color: Colors.white,
                      ),
                    );
                  },
                );
              },
              loadingBuilder: (context, event) => const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
              scrollPhysics: const BouncingScrollPhysics(),
              backgroundDecoration: const BoxDecoration(
                color: Colors.transparent,
              ),
            ),
          ),
          ValueListenableBuilder<double>(
            valueListenable: _dragProgress,
            builder: (context, progress, child) => Opacity(
              opacity: (1 - progress * 3).clamp(0.0, 1.0),
              child: child,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (_currentPost != null)
                  ExpandablePhotoInfo(
                    currentPost: _currentPost,
                    expanded: _expanded,
                    onMoreTapped: () => setState(() => _expanded = true),
                    onDismissed: () => setState(() => _expanded = false),
                  ),
                Positioned(
                  top: 60,
                  left: 20,
                  child: IconButton(
                    icon: const Icon(PhosphorIconsBold.x, color: Colors.white),
                    onPressed: () {
                      context.read<AppHaptics>().success();
                      Navigator.pop(context);
                    },
                  ),
                ),
              ],
            ),
          ),
          if (isLoading) LoadingWidget(size: 32),
        ],
      ),
    );
  }
}
