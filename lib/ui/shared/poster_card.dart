import 'package:flutter/material.dart';
import '/common/app_theme.dart';
import '/common/apipath.dart';
import '/ui/screens/video_detail_screen.dart';
import '/common/route_paths.dart';
import '/models/datum.dart';
import '/models/episode.dart';

/// Modern poster card: 2:3 artwork, rounded 14, gradient scrim,
/// title + year/rating meta, live badge. Used by home rails/grids.
class PosterCard extends StatelessWidget {
  final Datum datum;
  final double width;
  const PosterCard({Key? key, required this.datum, this.width = 128})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final imgPath = datum.thumbnail ?? datum.poster;
    final meta = <String>[];
    final year = datum.publishYear?.toString();
    if (year != null && year.isNotEmpty && year != 'null') meta.add(year);
    final rating = datum.rating?.toString();
    final hasRating = rating != null && rating.isNotEmpty && rating != 'null' && rating != '0' && rating != '0.0';
    return SizedBox(
      width: width,
      child: InkWell(
        borderRadius: BorderRadius.circular(NX.radiusCard),
        onTap: () => Navigator.pushNamed(
          context,
          RoutePaths.videoDetail,
          arguments: VideoDetailScreen(datum),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 2 / 3,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(NX.radiusCard),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (imgPath != null && imgPath.isNotEmpty)
                      FadeInImage.assetNetwork(
                        placeholder: 'assets/placeholder_box.jpg',
                        image: APIData.img(datum.type == DatumType.T ? APIData.tvImageUriTv : APIData.movieImageUri, imgPath),
                        fit: BoxFit.cover,
                        imageErrorBuilder: (c, e, s) => Image.asset(
                          'assets/placeholder_box.jpg',
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      Image.asset('assets/placeholder_box.jpg', fit: BoxFit.cover),
                    // bottom scrim for legibility
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black54],
                          stops: [0.55, 1.0],
                        ),
                      ),
                    ),
                    if (hasRating)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            const Icon(Icons.star, size: 11, color: NX.rating),
                            const SizedBox(width: 3),
                            Text(rating,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700)),
                          ]),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              datum.title ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: NX.text(context),
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (meta.isNotEmpty)
              Text(meta.join(' · '),
                  style: TextStyle(color: NX.muted(context), fontSize: 11)),
          ],
        ),
      ),
    );
  }
}

/// Horizontal rail of [PosterCard]s with section padding.
class PosterRail extends StatelessWidget {
  final List<Datum> items;
  final double cardWidth;
  const PosterRail({Key? key, required this.items, this.cardWidth = 128})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: cardWidth * 1.5 + 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (c, i) => PosterCard(datum: items[i], width: cardWidth),
      ),
    );
  }
}
