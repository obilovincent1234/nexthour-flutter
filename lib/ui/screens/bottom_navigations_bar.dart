import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import '/common/app_theme.dart';
import 'package:flutter/services.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:nexthour/providers/all_user_provider.dart';
import 'package:nexthour/providers/app_config.dart';
import 'package:nexthour/providers/user_profile_provider.dart';
import 'package:nexthour/common/facebook_ads.dart';
import '/common/global.dart';
import '/common/google-ads.dart';
import 'package:provider/provider.dart';
import 'Downloaded_videos.dart';
import 'menu_screen.dart';
import 'search_screen.dart';
import 'wishlist_screen.dart';
import 'home_screen.dart';

class MyBottomNavigationBar extends StatefulWidget {
  MyBottomNavigationBar({this.pageInd});
  final pageInd;

  @override
  _MyBottomNavigationBarState createState() => _MyBottomNavigationBarState();
}

class _MyBottomNavigationBarState extends State<MyBottomNavigationBar> {
  BannerAd? _bannerAd;
  BannerAd? _anchoredBanner;
  bool _loadingAnchoredBanner = false;
  bool canPop = false;

  dynamic _selectedIndex;
  // Per-instance key + list so a second mount of the bottom nav can't collide
  // on a shared GlobalKey (was a static list + top-level global key, which
  // flooded "Multiple widgets used the same GlobalKey").
  final GlobalKey<WishListScreenState> _wishListKey =
      GlobalKey<WishListScreenState>();
  late final List<Widget> _widgetOptions = <Widget>[
    HomeScreen(),
    SearchScreen(),
    WishListScreen(key: _wishListKey),
    DownloadedVideos(),
    MenuScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    if (index == 2) {
      _wishListKey.currentState?.refresh();
    }
  }

  Future<void> _createAnchoredBanner(BuildContext context) async {
    final AnchoredAdaptiveBannerAdSize? size =
        await AdSize.getAnchoredAdaptiveBannerAdSize(
      Orientation.portrait,
      MediaQuery.of(context).size.width.truncate() - 10,
    );

    if (size == null) {
      print('Unable to get height of anchored banner.');
      return;
    }

    if (isGoogleAdEnabled) {
      _bannerAd = BannerAd(
        size: size,
        request: request,
        adUnitId: Platform.isAndroid ? bannerAdIDAndroid : bannerAdIDiOS,
        listener: BannerAdListener(
          onAdLoaded: (Ad ad) {
            print('$BannerAd loaded.');
            setState(() {
              _anchoredBanner = ad as BannerAd?;
            });
          },
          onAdFailedToLoad: (Ad ad, LoadAdError error) {
            print('$BannerAd failedToLoad: $error');
            ad.dispose();
          },
          onAdOpened: (Ad ad) => print('$BannerAd onAdOpened.'),
          onAdClosed: (Ad ad) => print('$BannerAd onAdClosed.'),
        ),
      );
      return _bannerAd!.load();
    }
  }

  var userDetails;
  var appconfig;
  @override
  void initState() {
    super.initState();

    Provider.of<AllUsersProvider>(context, listen: false).loadData(context);

    userDetails = Provider.of<UserProfileProvider>(context, listen: false);
    appconfig = Provider.of<AppConfig>(context, listen: false).appModel;
    print("adv status= ${appconfig.appConfig.removeAds}");
    if ((userDetails.userProfileModel!.removeAds == "0" ||
            userDetails.userProfileModel!.removeAds == 0) &&
        (appconfig.appConfig.removeAds == 0 ||
            appconfig.appConfig.removeAds == '0')) {}
    _selectedIndex = widget.pageInd != null ? widget.pageInd : 0;

    initializeFBAd();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if ((userDetails.userProfileModel!.removeAds == "0" ||
            userDetails.userProfileModel!.removeAds == 0) &&
        (appconfig.appConfig.removeAds == 0 ||
            appconfig.appConfig.removeAds == '0')) {
      if (!_loadingAnchoredBanner) {
        _loadingAnchoredBanner = true;
        _createAnchoredBanner(context);
      }
    }

    return PopScope(
      child: Scaffold(
              backgroundColor: Theme.of(context).primaryColorDark,
              persistentFooterButtons: (userDetails
                              .userProfileModel!.removeAds ==
                          "0" ||
                      userDetails.userProfileModel!.removeAds == 0) &&
                      (appconfig.appConfig.removeAds == 0 ||
                          appconfig.appConfig.removeAds == '0') &&
                      _anchoredBanner != null &&
                      isGoogleAdEnabled
                  ? <Widget>[
                      Center(
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border(
                              top:
                                  Divider.createBorderSide(context, width: 1.0),
                            ),
                          ),
                          width: _anchoredBanner!.size.width.toDouble(),
                          height: _anchoredBanner!.size.height.toDouble(),
                          child: AdWidget(ad: _anchoredBanner!),
                        ),
                      ),
                    ]
                  : null,
              bottomNavigationBar: NavigationBar(
                backgroundColor: NX.panel(context),
                indicatorColor: NX.accent.withValues(alpha: 0.16),
                elevation: 0,
                destinations: <Widget>[
                  NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: "Home_".tr()),
                  NavigationDestination(icon: const Icon(Icons.search_outlined), selectedIcon: const Icon(Icons.search_rounded), label: "Search_".tr()),
                  NavigationDestination(icon: const Icon(Icons.favorite_border), selectedIcon: const Icon(Icons.favorite_rounded), label: "Wishlist_".tr()),
                  NavigationDestination(icon: const Icon(Icons.file_download_outlined), selectedIcon: const Icon(Icons.file_download_rounded), label: "Download_".tr()),
                  NavigationDestination(icon: const Icon(Icons.menu_rounded), label: "Menu_".tr()),
                ],
                selectedIndex: _selectedIndex!,
                onDestinationSelected: _onItemTapped,
              ),
              body: IndexedStack(
                index: _selectedIndex!,
                children: _widgetOptions,
              )),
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

// Handle back press to exit
Future<bool> onWillPopS() {
  DateTime now = DateTime.now();
  if (currentBackPressTime == null ||
      now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
    currentBackPressTime = now;
    Fluttertoast.showToast(msg: "Press_again_to_exit".tr());
    return Future.value(false);
  }

  if (Platform.isAndroid) {
    SystemChannels.platform.invokeMethod('SystemNavigator.pop');
    return Future.value(true);
  } else if (Platform.isIOS) {
    return exit(0);
  }
  return exit(0);
}
//}
