// ignore: must_be_immutable
import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:nexthour/providers/live_event_provider.dart';
import 'package:nexthour/ui/shared/grid_audio_container.dart';
import 'package:nexthour/ui/shared/grid_liveEvent_container.dart';
import '../../models/AudioModel.dart' as audio_;
import '../../providers/audio_provider.dart';
import '/providers/menu_data_provider.dart';
import '/ui/shared/appbar.dart';
import '/ui/shared/grid_video_container.dart';
import 'package:provider/provider.dart';

// ignore: must_be_immutable
class GridMovieTV extends StatelessWidget {
  final String type;
  GridMovieTV(this.type);
  var moviesList = [];
  var tvSeriesList = [];
  var newList = [];
  var upcomingList = [];
  var audioList = [];
  var liveEventList = [];
  List<Widget> videoList = [];
  @override
  Widget build(BuildContext context) {
    moviesList = Provider.of<MenuDataProvider>(context).menuCatMoviesList;
    tvSeriesList = Provider.of<MenuDataProvider>(context).menuCatTvSeriesList;
    newList = new List.from(moviesList)..addAll(tvSeriesList);
    var featuredList = List.from(
        newList.where((item) => item.featured == "1" || item.featured == 1));
    upcomingList = List.from(newList
        .where((item) => item.isUpcoming == "1" || item.isUpcoming == 1));
    // Provider.of<AudioProvider>(context, listen: false).getAudioData(context);
    // var audioList1 = Provider.of<AudioProvider>(context, listen: false);
    // var audioList2 = audioList1.audioModel;

    // Use the same audio the home page shows (menuByCategory.audio), converted to
    // the grid's Audio type. Fall back to the /api/audio provider if that's empty.
    audioList = (Provider.of<MenuDataProvider>(context).menuByCategory.audio ??
            [])
        .map((a) => audio_.Audio.fromJson(a.toJson()))
        .toList();
    if (audioList.isEmpty) {
      audioList =
          ((Provider.of<AudioProvider>(context, listen: false).audioModel.audio ??
              []) as List);
    }
    // print(audioList1.data.audio);

    liveEventList = Provider.of<LiveEventProvider>(context, listen: false)
        .liveEventModel
        .liveEvent!;
    videoList.clear();
    videoList = List.generate(
      type == "M"
          ? moviesList.length
          : type == 'T'
              ? tvSeriesList.length
              : type == "U"
                  ? upcomingList.length
                  : type == "A"
                      ? audioList.length
                      : type == "E"
                          ? liveEventList.length
                          : featuredList.length,
      (index) {
        return type == "M"
            ? GridVideoContainer(context, moviesList[index])
            : type == 'T'
                ? GridVideoContainer(context, tvSeriesList[index])
                : type == 'U'
                    ? GridVideoContainer(context, upcomingList[index])
                    : type == 'A'
                        ? GridAudioContainer(context, audioList[index])
                        : type == 'E'
                            ? GridLiveEventContainer(
                                context, liveEventList[index])
                            : GridVideoContainer(context, featuredList[index]);
      },
    );

    return Scaffold(
      appBar: customAppBar(
        context,
        type == "M"
            ? "Movies_".tr()
            : type == 'T'
                ? "TV_Series".tr()
                : type == 'U'
                    ? "Coming_Soon".tr()
                    : type == 'A'
                        ? "Audio_".tr()
                        : type == 'E'
                            ? "Live_Event".tr()
                            : "Featured_".tr(),
      ) as PreferredSizeWidget?,
      body: GridView.count(
        padding: EdgeInsets.only(
          left: 15.0,
          right: 15.0,
          top: 15.0,
          bottom: 15.0,
        ),
        shrinkWrap: true,
        scrollDirection: Axis.vertical,
        physics: ClampingScrollPhysics(),
        crossAxisCount: 3,
        childAspectRatio: 18 / 28,
        crossAxisSpacing: 10.0,
        mainAxisSpacing: 8.0,
        children: videoList,
      ),
    );
  }
}
