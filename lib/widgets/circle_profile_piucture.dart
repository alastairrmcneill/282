import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:two_eight_two/logging/logging.dart';
import 'package:two_eight_two/support/app_haptics.dart';

import '../screens/profile/screens/screens.dart';

class CircularProfilePicture extends StatelessWidget {
  final String? profileUid;
  final String? profilePictureURL;
  final int radius;

  const CircularProfilePicture({
    super.key,
    this.profileUid,
    this.profilePictureURL,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        if (profileUid == null) return;
        context.read<AppHaptics>().selection();

        Navigator.of(context).pushNamed(
          ProfileScreen.route,
          arguments: ProfileScreenArgs(userId: profileUid!),
        );
      },
      child: Container(
        width: radius * 2,
        height: radius * 2,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.grey[350],
          image: profilePictureURL == null || profilePictureURL == ''
              ? null
              : DecorationImage(
                  fit: BoxFit.cover,
                  image: CachedNetworkImageProvider(
                    profilePictureURL!,
                  ),
                  onError: (error, stackTrace) {
                    context.read<Logger>().logPossibleNetworkError(
                      'Failed to load photo',
                      error,
                      stackTrace: stackTrace,
                      context: {'imageUrl': profilePictureURL},
                    );
                  },
                ),
        ),
        child: profilePictureURL == null || profilePictureURL == ''
            ? ClipOval(
                child: Icon(
                  Icons.person_rounded,
                  color: Colors.grey[600],
                  size: radius * 1.4,
                ),
              )
            : null,
      ),
    );
  }
}
