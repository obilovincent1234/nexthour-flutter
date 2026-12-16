import 'package:flutter/material.dart';
import '/common/apipath.dart';
import '/common/route_paths.dart';
import '/models/episode.dart';
import '/ui/screens/video_detail_screen.dart';
import '/ui/shared/poster_card.dart';
import '/models/datum.dart';

class MoviesList extends StatefulWidget {
  final DatumType? type;
  final loading;
  final data;
  MoviesList({this.type, this.loading, this.data});
  @override
  _MoviesListState createState() => _MoviesListState();
}

class _MoviesListState extends State<MoviesList> {
  @override
  Widget build(BuildContext context) {
    if (widget.loading == true) {
      return Container(
        height: 190,
        margin: const EdgeInsets.only(top: 15.0),
        child: ListView.builder(
          shrinkWrap: true,
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.only(left: 16.0),
          scrollDirection: Axis.horizontal,
          itemCount: 4,
          itemBuilder: (BuildContext context, int index) {
            return Container(
              margin: const EdgeInsets.only(right: 12.0),
              width: 128,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(14),
              ),
            );
          },
        ),
      );
    }
    final List<dynamic> data = (widget.data as List?) ?? const [];
    if (data.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 12.0),
      child: PosterRail(items: List<Datum>.from(data), cardWidth: 128),
    );
  }
}
