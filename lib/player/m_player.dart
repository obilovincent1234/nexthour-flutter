import 'dart:async';
import 'dart:io';
import 'package:chewie/chewie.dart' as chewei;
import 'package:flutter/services.dart';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:nexthour/common/styles.dart';

import 'package:provider/provider.dart';
import 'package:subtitle_wrapper_package/data/models/style/subtitle_position.dart';
import 'package:subtitle_wrapper_package/data/models/style/subtitle_style.dart';
import 'package:subtitle_wrapper_package/subtitle_controller.dart';
import 'package:subtitle_wrapper_package/subtitle_wrapper.dart';
import 'package:video_player/video_player.dart';
import '../common/apipath.dart';
import '../common/google-ads.dart';
import '../models/Subtitles.dart';
import '../providers/app_config.dart';
import '../providers/user_profile_provider.dart';
import '/common/global.dart';
import '/services/torrent_service.dart';
import '/services/playback_refresh.dart';
import 'package:flutter/material.dart';
import '/common/app_theme.dart';
//import 'package:wakelock/wakelock.dart';

// ignore: must_be_immutable
class MyCustomPlayer extends StatefulWidget {
  MyCustomPlayer({
    required this.title,
    required this.url,
    this.downloadStatus,
    required this.subtitles,
    this.httpHeaders,
    this.refreshOwnerType,
    this.refreshOwnerId,
  });

  final String title;
  String url;
  final dynamic downloadStatus;
  final Subtitles1? subtitles;
  // Headers required by the upstream host (TMDB-Embed-API links).
  final Map<String, String>? httpHeaders;
  // When set, a playback error triggers ONE refresh via
  // POST /api/playback/refresh and a retry with the fresh URL+headers.
  final String? refreshOwnerType; // "movie" | "episode"
  final int? refreshOwnerId;

  @override
  State<StatefulWidget> createState() {
    return _MyCustomPlayerState();
  }
}

class _MyCustomPlayerState extends State<MyCustomPlayer>
    with WidgetsBindingObserver {
  TargetPlatform? platform;
  chewei.ChewieController? _betterPlayerController;
  VideoPlayerController? _videoPlayerController;
  SubtitleController? _subtitleController;

  var betterPlayerConfiguration;
  DateTime? currentBackPressTime;
  bool _subtitleOn = false;
  Map<String, String> _activeHeaders = {};
  bool _refreshTried = false;

  dynamic selectedVideoIndex;

  //  Handle back press
  Future<bool> onWillPopS() {
    DateTime now = DateTime.now();
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
      currentBackPressTime = now;
      Navigator.pop(context);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);

      return Future.value(true);
    }
    return Future.value(true);
  }

  Future<void> didChangeAppLifecycleState(AppLifecycleState state) async {
    switch (state) {
      case AppLifecycleState.inactive:
        if (_betterPlayerController != null) _betterPlayerController!.pause();
        debugPrint("Inactive");
        break;
      case AppLifecycleState.resumed:
        if (_betterPlayerController != null) _betterPlayerController!.pause();
        break;
      case AppLifecycleState.paused:
        if (_betterPlayerController != null) _betterPlayerController!.pause();
        break;
      case AppLifecycleState.detached:
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  BannerAd? _bannerAd;
  AdWidget? adWidget;

  @override
  void initState() {
    initializePlayer();
    super.initState();

    // Ad
    _bannerAd = BannerAd(
      adUnitId: Platform.isAndroid ? bannerAdIDAndroid : bannerAdIDiOS,
      request: AdRequest(),
      size: AdSize.banner,
      listener: BannerAdListener(
        onAdLoaded: (Ad ad) {
          print('$BannerAd loaded.');
        },
        onAdFailedToLoad: (Ad ad, LoadAdError error) {
          print('$BannerAd failedToLoad: $error');
        },
        onAdOpened: (Ad ad) => print('$BannerAd onAdOpened.'),
        onAdClosed: (Ad ad) => print('$BannerAd onAdClosed.'),
      ),
    );
    _bannerAd?.load();
    adWidget = AdWidget(ad: _bannerAd!);

    setState(() {
      playerTitle = widget.title;
    });

    WidgetsBinding.instance.addObserver(this);
    Future.delayed(Duration.zero, () {
      initializePlayer();
    });

    String os = Platform.operatingSystem;

    if (os == 'android') {
      setState(() {
        platform = TargetPlatform.android;
      });
    } else {
      setState(() {
        platform = TargetPlatform.iOS;
      });
    }
  }

  Future<void> initializePlayer() async {
    _activeHeaders = widget.httpHeaders ?? _activeHeaders;
    widget.url = widget.url.contains(' ')
        ? widget.url.replaceAll(RegExp(r' '), '%20')
        : widget.url;
    print('Video URL :-> ${widget.url}');

    if (widget.subtitles != null) {
      if ((widget.subtitles?.subtitles?.length)! > 0) {
        for (int i = 0; i < (widget.subtitles?.subtitles?.length)!; i++) {
          _subtitleController = SubtitleController(
              subtitleType: SubtitleType.srt,
              subtitleUrl:
                  '${APIData.subtitlePlayer}${widget.subtitles!.subtitles![0].subT}',
              showSubtitles: true);
        }
      }
      // print('hello${_subtitleController!.subtitleUrl}');
    }

    try {
      // ignore: unused_local_variable
      int _startAt = 0;
      if (await storage.containsKey(key: widget.url)) {
        String? s = await storage.read(key: widget.url);
        _startAt = int.parse(s!);
      }

      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(widget.url),
        httpHeaders: _activeHeaders.isEmpty ? null : _activeHeaders,
      );
      await _videoPlayerController!.initialize();

      _betterPlayerController = chewei.ChewieController(
        videoPlayerController: _videoPlayerController!,
        showControls: true,
        showControlsOnInitialize: true,
        autoPlay: true,
        looping: false,
        allowFullScreen: true,
        aspectRatio: _videoPlayerController!.value.aspectRatio,
        materialProgressColors: chewei.ChewieProgressColors(
          playedColor: NX.accent,
          handleColor: Colors.redAccent,
          backgroundColor: Colors.grey,
          bufferedColor: Colors.white,
        ),
        placeholder: Container(
          color: Colors.black,
        ),
        autoInitialize: true,
        additionalOptions: (context) {
          List<chewei.OptionItem> options = [
            chewei.OptionItem(
                onTap: (_) {
                  setState(() {
                    _subtitleOn = !_subtitleOn;
                  });
                },
                iconData: Icons.subtitles,
                title: 'Subtitles'),
          ];
          var z = widget.subtitles!.subtitles;
          for (int i = 0; i < z!.length; i++) {
            options.add(chewei.OptionItem(
              onTap: (_) {
                print('${APIData.subtitlePlayer}${z[i].subT}');
                _subtitleController!.updateSubtitleUrl(
                    url: '${APIData.subtitlePlayer}${z[i].subT}');
              },
              iconData: Icons.sign_language,
              title: "${z[i].subLang}",
            ));
          }

          return options;
        },
        optionsBuilder: (context, defaultOptions) async {
          await showModalBottomSheet<void>(
            context: context,
            builder: (BuildContext ctx) {
              return Container(
                height: 300,
                decoration: BoxDecoration(color: kDarkBgDark),
                child: ListView.builder(
                  itemCount: defaultOptions.length,
                  itemBuilder: (_, i) => ListTile(
                    leading: Icon(defaultOptions[i].iconData),
                    title: Text(defaultOptions[i].title),
                    onTap: () {
                      Navigator.pop(context); // Close the bottom sheet
                      defaultOptions[i]
                          .onTap; // Execute the selected option's onTap function
                    },
                  ),
                ),
              );
            },
          );
        },
      );

      _betterPlayerController!.play();

      _betterPlayerController!.videoPlayerController.addListener(
        () {
          if (currentPositionInSec == 0) setState(() {});
          currentPositionInSec = _betterPlayerController!
              .videoPlayerController.value.position.inSeconds;
          print('Position in Seconds : $currentPositionInSec');
        },
      );
    } catch (e) {
      print('Chewei Player Error :-> $e');
      // Expired signed link? Re-resolve once via Laravel and retry fresh.
      if (!_refreshTried &&
          widget.refreshOwnerType != null &&
          widget.refreshOwnerId != null) {
        _refreshTried = true;
        final fresh = await PlaybackRefresher.refresh(
            widget.refreshOwnerType!, widget.refreshOwnerId!);
        if (fresh != null && fresh.url.isNotEmpty && fresh.url != widget.url) {
          widget.url = fresh.url;
          _activeHeaders = fresh.headers;
          try {
            _betterPlayerController?.dispose();
          } catch (_) {}
          try {
            _videoPlayerController?.dispose();
          } catch (_) {}
          if (mounted) {
            setState(() {
              _betterPlayerController = null;
              _videoPlayerController = null;
            });
          }
          await initializePlayer();
        }
      }
    }
  }

  int currentPositionInSec = 0, durationInSec = 0;

  void saveCurrentPosition() {
    durationInSec =
        _betterPlayerController!.videoPlayerController.value.duration.inSeconds;
    print('Duration in Seconds :$durationInSec');
    if (currentPositionInSec == durationInSec) {
      storage.write(key: widget.url, value: '0');
    } else {
      storage.write(key: widget.url, value: '$currentPositionInSec');
    }
  }

  @override
  void dispose() async {
    // Stop native torrent engine (deletes temp pieces) if this play was torrent-backed.
    if (widget.url.startsWith('http://127.0.0.1')) {
      TorrentService.stop();
    }
    saveCurrentPosition();
    _videoPlayerController!.dispose();
    _betterPlayerController!.dispose();

    // Ad
    _bannerAd?.dispose();
    _bannerAd = null;

    super.dispose();
  }

  bool canPop = false;
  @override
  Widget build(BuildContext context) {
    final userDetails = Provider.of<UserProfileProvider>(context, listen: false)
        .userProfileModel!;
    final appconfig = Provider.of<AppConfig>(context, listen: false).appModel;
    return PopScope(
      child: Scaffold(
        appBar: MediaQuery.of(context).orientation == Orientation.landscape
            ? null
            : AppBar(
                backgroundColor: Colors.transparent,
              ),
        backgroundColor: Theme.of(context).primaryColorDark,
        body: Stack(
          children: [
            _betterPlayerController == null
                ? Center(child: CircularProgressIndicator())
                : Center(
                    // flex: 8,
                    child: _betterPlayerController != null
                        ? GestureDetector(
                            child: SizedBox(
                              height: MediaQuery.of(context).orientation ==
                                      Orientation.landscape
                                  ? MediaQuery.of(context).size.longestSide
                                  : 360,
                              child: Stack(children: [
                                if (_subtitleController == null &&
                                    _betterPlayerController != null)
                                  chewei.Chewie(
                                    controller: _betterPlayerController!,
                                  ),
                                if (_subtitleController != null)
                                  SubtitleWrapper(
                                    videoPlayerController:
                                        _betterPlayerController!
                                            .videoPlayerController,
                                    subtitleController: _subtitleController!,
                                    subtitleStyle: SubtitleStyle(
                                      position:
                                          MediaQuery.of(context).orientation ==
                                                  Orientation.portrait
                                              ? SubtitlePosition(
                                                  bottom: 0,
                                                  top: 150,
                                                  left: 0,
                                                  right: 0)
                                              : SubtitlePosition(
                                                  bottom: 0,
                                                  top: 300,
                                                  left: 0,
                                                  right: 0),
                                      textColor: Colors.white,
                                      hasBorder: true,
                                    ),
                                    videoChild: chewei.Chewie(
                                      controller: _betterPlayerController!,
                                    ),
                                  ),
                                Positioned(
                                    bottom: 0,
                                    top: 247,
                                    left: MediaQuery.of(context).size.width *
                                            0.9 -
                                        24,
                                    right: 0,
                                    child: MediaQuery.of(context).orientation ==
                                            Orientation.portrait
                                        ? AnimatedOpacity(
                                            duration: Duration(seconds: 3),
                                            opacity: 0.0,
                                            child: IconButton(
                                                onPressed: () {
                                                  SystemChrome
                                                      .setPreferredOrientations([
                                                    DeviceOrientation
                                                        .landscapeLeft,
                                                    DeviceOrientation
                                                        .landscapeRight,
                                                  ]);
                                                },
                                                icon: Icon(
                                                  Icons.fullscreen,
                                                  size: 25,
                                                  color: Colors.white,
                                                )),
                                          )
                                        : SizedBox()),
                                Positioned(
                                  bottom: 0,
                                  top: 310,
                                  left: MediaQuery.of(context).size.width * 0.9,
                                  right: 0,
                                  child: MediaQuery.of(context).orientation ==
                                          Orientation.portrait
                                      ? SizedBox()
                                      : AnimatedOpacity(
                                          opacity: 0.0,
                                          duration: Duration(seconds: 3),
                                          child: IconButton(
                                            icon: Icon(
                                              Icons.fullscreen_exit,
                                              size: 25,
                                              color: Colors.white,
                                            ),
                                            onPressed: () {
                                              SystemChrome
                                                  .setPreferredOrientations([
                                                DeviceOrientation.portraitUp,
                                                DeviceOrientation.portraitDown,
                                              ]);
                                            },
                                          ),
                                        ),
                                ),
                              ]),
                            ),
                          )
                        : SizedBox.shrink(),
                  ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if ((userDetails.removeAds == "0" ||
                        userDetails.removeAds == 0) &&
                    (appconfig?.appConfig?.removeAds == 0 ||
                        appconfig?.appConfig?.removeAds == '0'))
                  Expanded(
                    flex: 1,
                    child: Align(
                      alignment: FractionalOffset.topCenter,
                      child: Padding(
                        padding: EdgeInsets.only(top: 20.0),
                        child: Container(
                          alignment: Alignment.center,
                          child: adWidget,
                          width: _bannerAd!.size.width.toDouble(),
                          height: _bannerAd!.size.height.toDouble(),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            // GestureDetector(
            //   // behavior: HitTestBehavior.opaque,
            //   onTap: () {
            //     print('Hello');
            //   },
            // )
          ],
        ),
      ),
      canPop: canPop,
      onPopInvokedWithResult: (didPop, context) async {
        canPop = await onWillPopS();
        if (canPop == true) {
          canPop = true;
        }
      },
    );
  }
}
