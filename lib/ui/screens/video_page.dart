import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:nexthour/models/AppUiShortingModel.dart';
import 'package:nexthour/providers/app_ui_shorting_provider.dart';
import 'package:nexthour/common/route_paths.dart';
import 'package:nexthour/ui/screens/ebook_grid.dart';
import 'package:nexthour/ui/screens/horizontal_audio_list.dart';
import 'package:nexthour/ui/screens/horizontal_ebook_list.dart';
import 'package:nexthour/ui/screens/horizontal_liveEvent_list.dart';
import 'package:nexthour/ui/screens/recommended_video_list.dart';
import '../../common/facebook_ads.dart';
import '/models/episode.dart';
import '/models/datum.dart';
import '/models/blog_model.dart';
import '/models/genre_model.dart' as genre;
import '/models/menu_by_category.dart';
import '/localization/language_model.dart';
import '/providers/app_config.dart';
import '/providers/main_data_provider.dart';
import '/providers/menu_data_provider.dart';
import '/ui/shared/actors_horizontal_list.dart';
import '/ui/shared/heading1.dart';
import '/ui/screens/horizental_genre_list.dart';
import '/ui/screens/horizontal_movies_list.dart';
import '/ui/screens/horizontal_tvseries_list.dart';
import '/ui/screens/top_video_list.dart';
import '/ui/shared/live_video_list.dart';
import '/ui/widgets/blog_view.dart';
import 'package:provider/provider.dart';
import 'featured-list.dart';
import 'home-screen-shimmer.dart';
import 'movie_tv_language_list.dart';

class VideosPage extends StatefulWidget {
  VideosPage({Key? key, this.loading, this.menuId, this.menuSlug})
      : super(key: key);
  final loading;
  final menuId;
  final menuSlug;

  @override
  _VideosPageState createState() => _VideosPageState();
}

class _VideosPageState extends State<VideosPage>
    with AutomaticKeepAliveClientMixin, TickerProviderStateMixin {
  late AnimationController animation;
  late Animation<double> _fadeInFadeOut;

  @override
  bool get wantKeepAlive => true;

  GlobalKey _keyRed = GlobalKey();
  var refreshKey = GlobalKey<RefreshIndicatorState>();
  var meData;
  ScrollController controller = ScrollController(initialScrollOffset: 0.0);
  bool _visible = false;
  List<Datum> menuDataList = [];
  List<Datum> moviesList = [];
  List<Datum> tvSeriesList = [];
  List<Datum> liveDataList = [];
  List<Datum> topVideosList = [];
  List<Datum> recommendedVideosList = [];
  List<Language> movieTVLanguageList = [];
  List<Blog> blogList = [];
  List<genre.Actor> actorsList = [];
  int actorsListLen = 0;
  int topVideosListLen = 0;
  int recommendedVideosListLen = 0;
  int movieTVLanguageListLen = 0;
  int liveDataListLen = 0;
  int moviesListLen = 0;
  List<Datum> upComingMovie = [];
  int upComingMovieLen = 0;
  int tvSeriesListLen = 0;
  int blogListLen = 0;
  List<Datum> featuredList = [];
  int featuredListLen = 0;
  List<Audio> audioList = [];
  int audioListLen = 0;
  List<LiveEvent> liveEventList = [];
  int liveEventListLen = 0;
  List<Ebook> ebookList = [];
  int ebookListLen = 0;

  MenuDataProvider menuDataProvider = MenuDataProvider();
  @override
  void initState() {
    super.initState();

    animation = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    );
    _fadeInFadeOut = Tween<double>(begin: 0.2, end: 1.0).animate(animation);

    animation.forward();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      try {
        await Provider.of<AppUIShortingProvider>(context, listen: false)
            .loadData(context);

        menuDataProvider =
            Provider.of<MenuDataProvider>(context, listen: false);
        await menuDataProvider.getMenusData(context, widget.menuId);
        await Future.wait([
          menuDataProvider.getTopData(context, widget.menuSlug),
          menuDataProvider.getRecommendedData(context, widget.menuSlug),
        ]);

        moviesList = menuDataProvider.menuCatMoviesList ?? [];
        tvSeriesList = menuDataProvider.menuCatTvSeriesList ?? [];
        liveDataList = menuDataProvider.liveDataList ?? [];
        menuDataList = menuDataProvider.menuDataList ?? [];
        topVideosList = menuDataProvider.topMovieTVSeries ?? [];
        recommendedVideosList = menuDataProvider.recommendedMovieTVSeries ?? [];

        if (menuDataList.isNotEmpty) {
          menuDataProvider.getVideoLanguage(context, menuDataList);
        }
        movieTVLanguageList = menuDataProvider.videoLanguages ?? [];

        blogList =
            Provider.of<AppConfig>(context, listen: false).appModel?.blogs ??
                [];
        actorsList =
            Provider.of<MainProvider>(context, listen: false).actorList ?? [];

        if (moviesList.isNotEmpty) {
          moviesList.removeWhere((item) =>
              item.live == '1' || item.live == 1 || item.type != DatumType.M);
        }
        if (tvSeriesList.isNotEmpty) {
          tvSeriesList.removeWhere((item) =>
              item.live == '1' || item.live == 1 || item.type != DatumType.T);
        }

        var newList = new List.from(moviesList)..addAll(tvSeriesList);
        featuredList = List.from(newList
            .where((item) => item.featured == "1" || item.featured == 1));
        upComingMovie = List.from(moviesList
            .where((item) => item.isUpcoming == "1" || item.isUpcoming == 1));

        if (actorsList.isNotEmpty) actorsList = actorsList..shuffle();
        if (topVideosList.isNotEmpty) topVideosList = topVideosList..shuffle();
        if (recommendedVideosList.isNotEmpty)
          recommendedVideosList = recommendedVideosList..shuffle();
        if (blogList.isNotEmpty) blogList = blogList..shuffle();
        if (menuDataList.isNotEmpty) menuDataList = menuDataList..shuffle();
        if (moviesList.isNotEmpty) moviesList = moviesList..shuffle();
        if (tvSeriesList.isNotEmpty) tvSeriesList = tvSeriesList..shuffle();

        featuredListLen = featuredList.length;
        actorsListLen = actorsList.length;
        topVideosListLen = topVideosList.length;
        recommendedVideosListLen = recommendedVideosList.length;
        movieTVLanguageListLen = movieTVLanguageList.length;
        liveDataListLen = liveDataList.length;
        moviesListLen = moviesList.length;
        tvSeriesListLen = tvSeriesList.length;
        blogListLen = blogList.length;
        upComingMovieLen = upComingMovie.length;

        audioList = menuDataProvider.menuByCategory?.audio ?? [];
        audioListLen = menuDataProvider.menuByCategory?.audio?.length ?? 0;

        liveEventList = menuDataProvider.menuByCategory?.liveEvent ?? [];
        liveEventListLen =
            menuDataProvider.menuByCategory?.liveEvent?.length ?? 0;

        ebookList = menuDataProvider.menuByCategory.ebooks ?? [];
        ebookListLen = menuDataProvider.menuByCategory.ebooks?.length ?? 0;

        if (mounted) {
          setState(() {
            _visible = true;
          });
        }
        print("Video page data loaded successfully");
      } catch (err) {
        print("Video page error: $err");
        return null;
      }
    });
  }

  Future<Null> refreshList() async {
    await Future.delayed(Duration(seconds: 2));
    getMenuData();
  }

  getMenuData() async {
    try {
      await Provider.of<AppUIShortingProvider>(context, listen: false)
          .loadData(context);

      menuDataProvider = Provider.of<MenuDataProvider>(context, listen: false);
      await menuDataProvider.getMenusData(context, widget.menuId);
      await Future.wait([
        menuDataProvider.getTopData(context, widget.menuSlug),
        menuDataProvider.getRecommendedData(context, widget.menuSlug),
      ]);

      moviesList = menuDataProvider.menuCatMoviesList;
      tvSeriesList = menuDataProvider.menuCatTvSeriesList;
      liveDataList = menuDataProvider.liveDataList;
      menuDataList = menuDataProvider.menuDataList;
      topVideosList = menuDataProvider.topMovieTVSeries;
      recommendedVideosList = menuDataProvider.recommendedMovieTVSeries;

      menuDataProvider.getVideoLanguage(context, menuDataList);
      movieTVLanguageList = menuDataProvider.videoLanguages;

      blogList =
          Provider.of<AppConfig>(context, listen: false).appModel?.blogs ?? [];
      actorsList = Provider.of<MainProvider>(context, listen: false).actorList;

      var newList = new List.from(moviesList)..addAll(tvSeriesList);

      featuredList = List.from(
          newList.where((item) => item.featured == "1" || item.featured == 1));
      upComingMovie = List.from(moviesList
          .where((item) => item.isUpcoming == "1" || item.isUpcoming == 1));
      moviesList.removeWhere((item) =>
          item.live == '1' || item.live == 1 || item.type != DatumType.M);
      tvSeriesList = menuDataProvider.menuCatTvSeriesList;

      tvSeriesList.removeWhere((item) =>
          item.live == '1' || item.live == 1 || item.type != DatumType.T);
      print("dta count: ${liveDataList.length}");

      audioList = menuDataProvider.menuByCategory?.audio ?? [];
      audioListLen = menuDataProvider.menuByCategory?.audio?.length ?? 0;

      liveEventList = menuDataProvider.menuByCategory?.liveEvent ?? [];
      liveEventListLen =
          menuDataProvider.menuByCategory?.liveEvent?.length ?? 0;

      ebookList = menuDataProvider.menuByCategory.ebooks ?? [];
      ebookListLen = menuDataProvider.menuByCategory.ebooks?.length ?? 0;

      setState(() {
        actorsList = actorsList..shuffle();
        topVideosList = topVideosList..shuffle();
        recommendedVideosList = recommendedVideosList..shuffle();
        blogList = blogList..shuffle();
        menuDataList = menuDataList..shuffle();
        moviesList = moviesList..shuffle();
        tvSeriesList = tvSeriesList..shuffle();
      });
    } catch (err) {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  List<Widget> widgetList() {
    List<Widget> widgets = [
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      SizedBox.shrink(),
      showNativeAd_(),
    ];

    AppUiShortingModel appUiShortingModel =
        Provider.of<AppUIShortingProvider>(context, listen: false)
            .appUiShortingModel;

    appUiShortingModel.appUiShorting?.forEach((element) {
      if (element.position == null) return;

      int index = element.position! - 1;

      if (index < 0 || index >= widgets.length) return;
      if (element.name == "genre") {
        widgets[index] = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 20.0),
            HorizontalGenreList(
              loading: widget.loading,
            ),
            SizedBox(height: 15),
            // -----
            if (movieTVLanguageListLen > 0) ...{
              SizedBox(height: 10),
              Container(
                height: 45,
                child: MovieTVLanguageList(
                  loading: widget.loading,
                  movieTVLanguageList: movieTVLanguageList,
                  movieTV: menuDataList,
                ),
              ),
              SizedBox(height: 15),
            }
            // -----
          ],
        );
      } else if (element.name == "movies") {
        widgets[index] = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            moviesListLen == 0
                ? SizedBox.shrink()
                : Heading1("Movies_".tr(), "Mov", widget.loading),
            moviesListLen == 0
                ? SizedBox.shrink()
                : MoviesList(
                    type: DatumType.M,
                    loading: widget.loading,
                    data: moviesList,
                  ),
            moviesListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
          ],
        );
      } else if (element.name == "tv_series") {
        widgets[index] = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            tvSeriesListLen == 0
                ? SizedBox.shrink()
                : Heading1("TV_Series".tr(), "TV", widget.loading),
            tvSeriesListLen == 0
                ? SizedBox.shrink()
                : TvSeriesList(
                    type: DatumType.T,
                    loading: widget.loading,
                    data: tvSeriesList,
                  ),
            tvSeriesListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
          ],
        );
      } else if (element.name == "trending") {
        widgets[index] = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            topVideosListLen == 0
                ? SizedBox.shrink()
                : Heading1(
                    topVideosList.first.type == DatumType.T
                        ? "Top_TV_Series".tr()
                        : "Top_Movies".tr(),
                    "Top",
                    widget.loading,
                    videoList: topVideosList,
                  ),
            topVideosListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
            topVideosListLen == 0
                ? SizedBox.shrink()
                : Container(
                    height: 320,
                    child: TopVideoList(
                      loading: widget.loading,
                      topMovieTV: topVideosList,
                    ),
                  ),
            featuredListLen == 0 || featuredList == null
                ? SizedBox.shrink()
                : Heading1("Featured_".tr(), "F", widget.loading),
            featuredListLen == 0 || featuredList == null
                ? SizedBox.shrink()
                : FeaturedList(menuByCat: featuredList),
            recommendedVideosListLen == 0
                ? SizedBox.shrink()
                : Heading1(
                    "Recommended_".tr(),
                    "Recommended",
                    widget.loading,
                    videoList: recommendedVideosList,
                  ),
            recommendedVideosListLen == 0
                ? SizedBox.shrink()
                : SizedBox(height: 15.0),
            recommendedVideosListLen == 0
                ? SizedBox.shrink()
                : Container(
                    height: 180,
                    child: RecommendedVideoList(
                      loading: widget.loading,
                      videoList: recommendedVideosList,
                    ),
                  ),
          ],
        );
      } else if (element.name == "coming_soon") {
        widgets[index] = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            upComingMovieLen == 0 || upComingMovieLen == null
                ? SizedBox.shrink()
                : Heading1("Coming_Soon".tr(), "U", widget.loading),
            upComingMovieLen == 0 || upComingMovieLen == null
                ? SizedBox.shrink()
                : FeaturedList(menuByCat: upComingMovie),
          ],
        );
      } else if (element.name == "blog") {
        widgets[index] = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            blogListLen == 0
                ? SizedBox.shrink()
                : Heading1("Our_Blog_Posts".tr(), "Blog", widget.loading),
            blogListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
            blogListLen == 0 ? SizedBox.shrink() : BlogView(),
          ],
        );
      } else if (element.name == "live") {
        widgets[index] = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            liveDataListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
            liveDataListLen == 0
                ? SizedBox.shrink()
                : Heading2("LIVE_".tr(), "Live"),
            liveDataListLen == 0 ? SizedBox.shrink() : LiveVideoList(),
            liveDataListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
            liveEventListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
            liveEventListLen == 0
                ? SizedBox.shrink()
                : Heading1("Live_Event".tr(), "Event", widget.loading),
            liveEventListLen == 0
                ? SizedBox.shrink()
                : LiveEventList(
                    loading: widget.loading, liveEvents: liveEventList),
            liveEventListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
          ],
        );
      } else if (element.name == "artist") {
        widgets[index] = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            actorsListLen == 0
                ? SizedBox.shrink()
                : Heading1("Artist_".tr(), "Actor", widget.loading),
            actorsListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
            actorsListLen == 0
                ? SizedBox.shrink()
                : ActorsHorizontalList(loading: widget.loading),
            actorsListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
          ],
        );
      } else if (element.name == "audio") {
        widgets[index] = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            audioListLen == 0
                ? SizedBox.shrink()
                : Heading1("Audio_".tr(), "Audio", widget.loading),
            audioListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
            audioListLen == 0
                ? SizedBox.shrink()
                : AudioList(loading: widget.loading, audios: audioList),
            audioListLen == 0 ? SizedBox.shrink() : SizedBox(height: 15.0),
          ],
        );
      } else if (element.name == "ebook") {
        widgets[index] = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            ebookListLen == 0 ? SizedBox.shrink() : _ebookHeader(),
            ebookListLen == 0
                ? SizedBox.shrink()
                : EbookList(loading: widget.loading, ebooks: ebookList),
          ],
        );
      }
    });

    bool ebookHandled = appUiShortingModel.appUiShorting
            ?.any((e) => e.name == "ebook" && e.position != null) ??
        false;
    if (!ebookHandled && ebookListLen > 0) {
      Widget ebookSection = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _ebookHeader(),
          EbookList(loading: widget.loading, ebooks: ebookList),
        ],
      );

      int? artistPosition;
      appUiShortingModel.appUiShorting?.forEach((e) {
        if (e.name == "artist" && e.position != null) {
          artistPosition = e.position;
        }
      });

      if (artistPosition != null) {
        int insertIndex = artistPosition!;
        if (insertIndex < 0) insertIndex = 0;
        if (insertIndex > widgets.length) insertIndex = widgets.length;
        widgets.insert(insertIndex, ebookSection);
      } else {
        widgets.add(ebookSection);
      }
    }

    // Only on the Audio tab: move the audio section to sit right after
    // the artist section. Other tabs (home, movies, ebook, etc.) keep
    // their original section order unchanged.
    if (widget.menuSlug == "audio") {
      int? artistPos2;
      int? audioPos2;
      appUiShortingModel.appUiShorting?.forEach((e) {
        if (e.name == "artist" && e.position != null) artistPos2 = e.position;
        if (e.name == "audio" && e.position != null) audioPos2 = e.position;
      });
      if (artistPos2 != null &&
          audioPos2 != null &&
          audioListLen > 0) {
        int artistIdx = artistPos2! - 1;
        int audioIdx = audioPos2! - 1;
        if (audioIdx >= 0 &&
            audioIdx < widgets.length &&
            audioIdx != artistIdx + 1) {
          Widget audioSection = widgets[audioIdx];
          widgets[audioIdx] = SizedBox.shrink();
          int insertIndex = artistIdx + 1;
          if (insertIndex < 0) insertIndex = 0;
          if (insertIndex > widgets.length) insertIndex = widgets.length;
          widgets.insert(insertIndex, audioSection);
        }
      }
    }

    return widgets;
  }

  Widget _ebookHeader() {
    return Padding(
      padding: EdgeInsets.only(top: 15.0, left: 15.0, right: 15.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Ebook".tr(),
            style: TextStyle(
              fontFamily: 'Lato',
              fontSize: 16.0,
              fontWeight: FontWeight.w700,
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              child: Text(
                "View_All".tr(),
                style: TextStyle(
                  fontFamily: 'Lato',
                  fontSize: 16.0,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).primaryColor,
                ),
              ),
              onTap: () {
                Navigator.pushNamed(
                  context,
                  RoutePaths.ebookGrid,
                  arguments: EbookGrid(ebookList: ebookList),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  // ignore: must_call_super
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: refreshList,
      color: Theme.of(context).primaryColor,
      backgroundColor: Theme.of(context).primaryColorLight,
      child: FadeTransition(
        opacity: _fadeInFadeOut,
        child: Container(
          child: _visible == false
              ? Center(
                  child: HomeScreenShimmer(
                    loading: true,
                  ),
                )
              : (menuDataList.length == 0 &&
                      ebookList.length == 0 &&
                      audioList.length == 0 &&
                      liveEventList.length == 0)
                  ? Center(
                      child: Text(
                        "No_data_available".tr(),
                        style: TextStyle(fontSize: 16.0),
                      ),
                    )
                  : Container(
                      child: SingleChildScrollView(
                        physics: ClampingScrollPhysics(),
                        child: Column(
                          key: _keyRed,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: widgetList(),
                        ),
                      ),
                    ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    animation.dispose();
    controller.dispose();
    super.dispose();
  }
}

void showDemoActionSheet(
    {required BuildContext context, required Widget child}) {
  showCupertinoModalPopup<String>(
      context: context,
      builder: (BuildContext context) => child).then((String? value) {});
}
