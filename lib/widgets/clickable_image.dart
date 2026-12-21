import 'package:material_ui/material_ui.dart';
import 'package:two_eight_two/models/models.dart';
import 'package:two_eight_two/widgets/widgets.dart';

class ClickableImage extends StatelessWidget {
  final String imageUrl;
  final List<MunroPicture> munroPictures;
  final int initialIndex;
  final Future<List<MunroPicture>> Function() fetchMorePhotos;
  const ClickableImage({
    super.key,
    required this.munroPictures,
    required this.initialIndex,
    required this.fetchMorePhotos,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pushNamed(
          FullScreenPhotoViewer.route,
          arguments: FullScreenPhotoViewerArgs(
            initialPictures: munroPictures,
            initialIndex: initialIndex,
            fetchMorePhotos: () async {
              List<MunroPicture> newPhotos = await fetchMorePhotos();
              return newPhotos;
            },
          ),
        );
      },
      child: Hero(
        tag: munroPictures[initialIndex].heroTag,
        child: AppCachedImage(imageUrl: imageUrl),
      ),
    );
  }
}
