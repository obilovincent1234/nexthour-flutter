import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:nexthour/common/apipath.dart';
import 'package:nexthour/common/route_paths.dart';
import 'package:nexthour/models/menu_by_category.dart';
import 'package:nexthour/providers/ebook_purchase_provider.dart';
import 'package:nexthour/ui/screens/ebook_preview_screen.dart';
import 'package:nexthour/ui/screens/select_payment_screen.dart';
import 'package:nexthour/ui/shared/tab_widget.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '/services/platform_router.dart';
import '/services/torrent_service.dart';

class EbookDetailScreen extends StatefulWidget {
  final Ebook? ebook;
  EbookDetailScreen({this.ebook});

  @override
  _EbookDetailScreenState createState() => _EbookDetailScreenState();
}

class _EbookDetailScreenState extends State<EbookDetailScreen>
    with SingleTickerProviderStateMixin {
  Ebook get ebook => widget.ebook!;
  late TabController _tabController;

  bool get _isFree =>
      (ebook.free ?? "").toLowerCase() == "yes" || _toDouble(ebook.price) <= 0;

  double _toDouble(String? v) => double.tryParse(v ?? "") ?? 0.0;

  bool get _hasDiscount {
    final dp = ebook.discountPrice;
    if (dp == null || dp.isEmpty) return false;
    final discountVal = _toDouble(dp);
    if (discountVal <= 0) return false;
    final priceVal = _toDouble(ebook.price);
    return priceVal <= 0 || discountVal < priceVal;
  }

  String get _displayPrice =>
      _hasDiscount ? ebook.discountPrice! : (ebook.price ?? "0");

  bool _alreadyPurchased = false;
  bool _checkingPurchase = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    if (!_isFree && ebook.id != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _refreshPurchase());
    }
  }

  Future<void> _refreshPurchase() async {
    if (!mounted || _checkingPurchase) return;
    setState(() => _checkingPurchase = true);
    final provider = Provider.of<EbookPurchaseProvider>(context, listen: false);
    final ok = await provider.fetchDetails(ebook.id!);
    bool purchased = ok && (provider.checkout?.alreadyPurchased == true);
    if (!purchased) {
      purchased = await provider.ownsEbook(ebook.id!);
    }
    if (!mounted) return;
    setState(() {
      _alreadyPurchased = purchased;
      _checkingPurchase = false;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ep = context.watch<EbookPurchaseProvider>();
    if (!_alreadyPurchased &&
        ep.lastOrder != null &&
        ebook.id != null &&
        "${ep.lastOrder!.ebookId}" == "${ebook.id}") {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && !_alreadyPurchased) {
          setState(() => _alreadyPurchased = true);
        }
      });
    }
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColorDark,
      body: SingleChildScrollView(
        physics: ClampingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _bannerHeader(),
            Transform.translate(
              offset: Offset(0, -30),
              child: _thumbnailAndPrimary(),
            ),
            _iconActionRow(),
            SizedBox(height: 16.0),
            _tabsSection(),
            SizedBox(height: 30.0),
          ],
        ),
      ),
    );
  }

  // ---------- Banner header ----------
  Widget _bannerHeader() {
    final bannerHeight = MediaQuery.of(context).size.height * 0.28;
    return Stack(
      children: [
        SizedBox(
          height: bannerHeight,
          width: double.infinity,
          child: ebook.banner == null
              ? Image.asset("assets/placeholder_box.jpg", fit: BoxFit.cover)
              : FadeInImage.assetNetwork(
                  image: APIData.img(APIData.ebookBanner, ebook.banner!),
                  placeholder: "assets/placeholder_box.jpg",
                  fit: BoxFit.cover,
                  imageErrorBuilder: (c, e, s) => Image.asset(
                      "assets/placeholder_box.jpg",
                      fit: BoxFit.cover),
                ),
        ),
        Container(
          height: bannerHeight,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.45),
                Colors.transparent,
                Theme.of(context).primaryColorDark.withValues(alpha: 0.85),
                Theme.of(context).primaryColorDark,
              ],
              stops: [0.0, 0.45, 0.85, 1.0],
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 8,
          left: 8,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24.0),
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                padding: EdgeInsets.all(8.0),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.4),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- Thumbnail card + title/price/primary buttons ----------
  Widget _thumbnailAndPrimary() {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: ebook.thumbnail == null
                ? Image.asset(
                    "assets/placeholder_box.jpg",
                    height: 180,
                    width: 130,
                    fit: BoxFit.cover,
                  )
                : FadeInImage.assetNetwork(
                    image: APIData.img(APIData.ebookThumbnail, ebook.thumbnail!),
                    placeholder: "assets/placeholder_box.jpg",
                    height: 180,
                    width: 130,
                    fit: BoxFit.cover,
                    imageErrorBuilder: (c, e, s) => Image.asset(
                      "assets/placeholder_box.jpg",
                      height: 180,
                      width: 130,
                      fit: BoxFit.cover,
                    ),
                  ),
          ),
          SizedBox(width: 14.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ebook.title ?? "",
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 20.0,
                    fontWeight: FontWeight.w800,
                    color: theme.textSelectionTheme.selectionColor,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 6.0),
                if (ebook.publication != null && ebook.publication!.isNotEmpty)
                  Text(
                    ebook.publication!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: theme.hintColor,
                    ),
                  ),
                SizedBox(height: 10.0),
                _priceBadge(),
                SizedBox(height: 12.0),
                _videoStyleButton(
                  icon: _alreadyPurchased
                      ? Icons.menu_book_outlined
                      : Icons.flash_on,
                  label: _checkingPurchase
                      ? "Loading..."
                      : (_alreadyPurchased
                          ? "Read Now"
                          : (_isFree ? "Read Now" : "Buy Now")),
                  onPressed: _checkingPurchase
                      ? () {}
                      : (_alreadyPurchased ? _onReadPurchased : _onBuyNow),
                  isLight: isLight,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _priceBadge() {
    if (_isFree) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(4.0),
        ),
        child: Text(
          "FREE",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12.5,
            letterSpacing: 0.5,
          ),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            borderRadius: BorderRadius.circular(4.0),
          ),
          child: Text(
            "\$$_displayPrice",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 13.0,
            ),
          ),
        ),
        if (_hasDiscount) ...[
          SizedBox(width: 8.0),
          Text(
            "\$${ebook.price}",
            style: TextStyle(
              fontSize: 12.0,
              color: Theme.of(context).hintColor,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    );
  }

  Widget _videoStyleButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    required bool isLight,
  }) {
    final theme = Theme.of(context);
    return OutlinedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        overlayColor: WidgetStateProperty.all<Color?>(theme.primaryColorLight),
        padding: WidgetStateProperty.all<EdgeInsetsGeometry?>(
          const EdgeInsets.fromLTRB(6.0, 0.0, 12.0, 0.0),
        ),
        shape: WidgetStateProperty.all<OutlinedBorder?>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
            side: BorderSide(
              color: theme.primaryColor,
              width: 2.0,
            ),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Expanded(
            flex: 0,
            child: Icon(icon, color: theme.primaryColor),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0.0, 0.0, 5.0, 0.0),
          ),
          Expanded(
            flex: 1,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Lato',
                fontSize: 15.0,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
                color: isLight ? Colors.black54 : Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Icon row ----------
  Widget _iconActionRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _iconAction(
            icon: Icons.remove_red_eye_outlined,
            label: "Views",
            onTap: () {},
          ),
          _iconAction(
            icon: Icons.share_outlined,
            label: "Share",
            onTap: _onShare,
          ),
          if (ebook.files != null && ebook.files!.isNotEmpty)
            _iconAction(
              icon: Icons.menu_book_outlined,
              label: "Preview",
              onTap: _openPreview,
            ),
        ],
      ),
    );
  }

  Widget _iconAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(6.0),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: Theme.of(context).textSelectionTheme.selectionColor,
                size: 26.0),
            SizedBox(height: 4.0),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.0,
                color: Theme.of(context).textSelectionTheme.selectionColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Tabs section (mirrors video_detail_screen tabs) ----------
  Widget _tabsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabBar(
          controller: _tabController,
          indicator: UnderlineTabIndicator(
            borderSide: BorderSide(
              color: Theme.of(context).primaryColor,
              width: 2.5,
            ),
            insets: EdgeInsets.fromLTRB(0.0, 0.0, 0.0, 46.0),
          ),
          indicatorColor: Colors.orangeAccent,
          indicatorSize: TabBarIndicatorSize.tab,
          indicatorWeight: 3.0,
          indicatorPadding: EdgeInsets.fromLTRB(10, 0, 10, 0),
          unselectedLabelColor: Color.fromRGBO(95, 95, 95, 1.0),
          tabs: [
            TabWidget("DESCRIPTION".tr()),
            TabWidget("MORE_DETAILS".tr()),
          ],
        ),
        SizedBox(height: 12.0),
        AnimatedBuilder(
          animation: _tabController,
          builder: (context, _) {
            return _tabController.index == 0
                ? _descriptionTab()
                : _detailsTab();
          },
        ),
      ],
    );
  }

  Widget _descriptionTab() {
    final desc = ebook.detail;
    if (desc == null || desc.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Text(
          "No_description_available".tr(),
          style: TextStyle(
            fontSize: 13.0,
            color: Theme.of(context).hintColor,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Text(
        desc,
        style: TextStyle(
          fontSize: 13.5,
          height: 1.5,
          color: Theme.of(context).hintColor,
        ),
      ),
    );
  }

  Widget _detailsTab() {
    final rows = <Widget>[];
    if (ebook.publication != null && ebook.publication!.isNotEmpty) {
      rows.add(_metaRow("Publication".tr(), ebook.publication!));
    }
    if (ebook.edition != null && ebook.edition!.isNotEmpty) {
      rows.add(_metaRow("Edition".tr(), ebook.edition!));
    }
    if (ebook.categoryName != null && ebook.categoryName!.isNotEmpty) {
      rows.add(_metaRow("Category".tr(), ebook.categoryName!));
    }
    if (_isFree) {
      rows.add(_metaRow("Price".tr(), "Free"));
    } else if (ebook.price != null) {
      String priceLine = "\$${ebook.price}";
      if (_hasDiscount) priceLine += "  →  \$${ebook.discountPrice}";
      rows.add(_metaRow("Price".tr(), priceLine));
    }
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Text(
          "No_details_available".tr(),
          style: TextStyle(
            fontSize: 13.0,
            color: Theme.of(context).hintColor,
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rows,
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.0,
                color: Theme.of(context).hintColor,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.0,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textSelectionTheme.selectionColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Action handlers ----------

  bool _looksLikeFileUrl(String? u) {
    if (u == null || u.isEmpty) return false;
    if (PlatformRouter.isMagnet(u)) return false; // torrent ebooks handled via native engine
    if (u.endsWith("/")) return false;
    final last = u.split("/").last;
    return last.contains(".");
  }

  Future<void> _onReadPurchased() async {
    if (ebook.id == null) {
      Fluttertoast.showToast(msg: "Invalid ebook");
      return;
    }
    final provider = Provider.of<EbookPurchaseProvider>(context, listen: false);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(child: CircularProgressIndicator()),
    );
    final asset = await provider.fetchAsset(ebook.id!);
    if (mounted) Navigator.of(context, rootNavigator: true).pop();

    // Torrent ebook: stream PDF from native engine localhost server into the PDF viewer.
    final magnetSrc = (ebook.allFile != null && PlatformRouter.isMagnet(ebook.allFile))
        ? ebook.allFile
        : (asset?.downloadUrl != null && PlatformRouter.isMagnet(asset!.downloadUrl) ? asset!.downloadUrl : null);
    if (magnetSrc != null) {
      Fluttertoast.showToast(msg: "Connecting to torrent peers…");
      try {
        final local = await TorrentService.start(magnetSrc);
        if (!mounted) return;
        if (local == null) throw Exception("Torrent engine returned no URL");
        Navigator.pushNamed(
          context,
          RoutePaths.ebookPreview,
          arguments: EbookPreviewScreen(fileUrl: local, title: ebook.title ?? "Ebook"),
        );
        return;
      } catch (e) {
        if (mounted) Fluttertoast.showToast(msg: "Torrent ebook failed: $e");
        return;
      }
    }

    String? url;
    if (ebook.allFile != null && ebook.allFile!.isNotEmpty) {
      final raw = ebook.allFile!;
      url = raw.startsWith("http")
          ? raw
          : "${APIData.ebookAllFile}${Uri.encodeComponent(raw)}";
    } else if (ebook.files != null && ebook.files!.isNotEmpty) {
      final raw = ebook.files!;
      url = raw.startsWith("http")
          ? raw
          : "${APIData.ebookFile}${Uri.encodeComponent(raw)}";
    } else if (asset?.downloadUrl != null &&
        _looksLikeFileUrl(asset!.downloadUrl)) {
      url = asset.downloadUrl;
    } else if (asset?.previewUrl != null &&
        _looksLikeFileUrl(asset!.previewUrl)) {
      url = asset.previewUrl;
    }

    if (url == null || url.isEmpty) {
      Fluttertoast.showToast(msg: "File not available");
      return;
    }
    debugPrint("EBOOK READ URL = $url");
    Navigator.pushNamed(
      context,
      RoutePaths.ebookPreview,
      arguments: EbookPreviewScreen(
        fileUrl: url,
        title: ebook.title ?? "Ebook",
      ),
    );
  }

  void _onBuyNow() async {
    if (_isFree) {
      _openPreview();
      return;
    }
    if (ebook.id == null) {
      Fluttertoast.showToast(msg: "Invalid ebook");
      return;
    }
    final provider = Provider.of<EbookPurchaseProvider>(context, listen: false);
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(child: CircularProgressIndicator()),
    );
    final ok = await provider.fetchDetails(ebook.id!);
    if (mounted) Navigator.of(context, rootNavigator: true).pop();
    if (!ok) {
      Fluttertoast.showToast(msg: provider.error ?? "Could not load checkout");
      return;
    }
    if (provider.checkout?.alreadyPurchased == true) {
      Fluttertoast.showToast(msg: "You already own this ebook");
      _openPreview();
      return;
    }
    Navigator.pushNamed(
      context,
      RoutePaths.selectPayment,
      arguments: SelectPaymentScreen(
        0,
        ebook: ebook,
        ebookAmount: provider.amountToCharge,
      ),
    );
  }

  void _onShare() {
    final title = ebook.title ?? "Ebook";
    Share.share("$title — ${APIData.domainLink}");
  }

  void _openPreview() {
    final filename = ebook.files;
    if (filename == null || filename.isEmpty) {
      Fluttertoast.showToast(msg: "No preview available");
      return;
    }
    final fileUrl = APIData.ebookFile + filename;
    Navigator.pushNamed(
      context,
      RoutePaths.ebookPreview,
      arguments: EbookPreviewScreen(
        fileUrl: fileUrl,
        title: ebook.title ?? "Preview".tr(),
      ),
    );
  }
}
