import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:nexthour/common/route_paths.dart';
import 'package:nexthour/models/ebook_order_model.dart';
import 'package:nexthour/providers/ebook_purchase_provider.dart';
import 'package:nexthour/ui/screens/ebook_preview_screen.dart';
import 'package:provider/provider.dart';

class EbookSuccessScreen extends StatefulWidget {
  final EbookOrder? order;
  EbookSuccessScreen({this.order});

  @override
  _EbookSuccessScreenState createState() => _EbookSuccessScreenState();
}

class _EbookSuccessScreenState extends State<EbookSuccessScreen> {
  String? _downloadUrl;
  String? _previewUrl;
  bool _resolvingAsset = false;

  @override
  void initState() {
    super.initState();
    final o = widget.order;
    _downloadUrl = o?.downloadUrl;
    _previewUrl = o?.previewUrl;
    final needAsset =
        (_downloadUrl == null || _downloadUrl!.isEmpty) &&
            (_previewUrl == null || _previewUrl!.isEmpty);
    if (needAsset && o?.ebookId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _resolveAsset());
    }
  }

  Future<void> _resolveAsset() async {
    final raw = widget.order?.ebookId;
    final id = raw is int ? raw : int.tryParse("$raw");
    if (id == null) return;
    setState(() => _resolvingAsset = true);
    final asset =
        await Provider.of<EbookPurchaseProvider>(context, listen: false)
            .fetchAsset(id);
    if (!mounted) return;
    setState(() {
      _downloadUrl = asset?.downloadUrl ?? _downloadUrl;
      _previewUrl = asset?.previewUrl ?? _previewUrl;
      _resolvingAsset = false;
    });
  }

  void _open(String? url) {
    if (url == null || url.isEmpty) {
      Fluttertoast.showToast(msg: "File not available");
      return;
    }
    Navigator.pushNamed(
      context,
      RoutePaths.ebookPreview,
      arguments: EbookPreviewScreen(
        fileUrl: url,
        title: widget.order?.title ?? "Ebook",
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final o = widget.order;
    final hasReadable = (_previewUrl != null && _previewUrl!.isNotEmpty) ||
        (_downloadUrl != null && _downloadUrl!.isNotEmpty);
    return Scaffold(
      backgroundColor: theme.primaryColorDark,
      appBar: AppBar(
        backgroundColor: theme.primaryColorDark,
        elevation: 0.0,
        title: Text("Purchase Successful"),
        leading: IconButton(
          icon: Icon(Icons.close),
          onPressed: () => Navigator.popUntil(
              context, ModalRoute.withName(RoutePaths.bottomNavigationHome)),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: 24.0),
            Icon(Icons.check_circle, color: Colors.green, size: 88.0),
            SizedBox(height: 16.0),
            Text(
              o?.message ?? "Purchase completed successfully",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.w700,
                color: theme.textSelectionTheme.selectionColor,
              ),
            ),
            SizedBox(height: 12.0),
            if (o?.orderId != null)
              Text(
                "Order ID: ${o!.orderId}",
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.hintColor, fontSize: 12.5),
              ),
            SizedBox(height: 32.0),
            if (_resolvingAsset)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (!_resolvingAsset && hasReadable) ...[
              if (_previewUrl != null && _previewUrl!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.menu_book_outlined),
                    label: Text("Read Now"),
                    onPressed: () => _open(_previewUrl),
                  ),
                ),
              if (_downloadUrl != null && _downloadUrl!.isNotEmpty)
                ElevatedButton.icon(
                  icon: Icon(Icons.download_outlined),
                  label: Text("Open File"),
                  onPressed: () => _open(_downloadUrl),
                ),
            ],
            if (!_resolvingAsset && !hasReadable)
              ElevatedButton.icon(
                icon: Icon(Icons.refresh),
                label: Text("Get Download Link"),
                onPressed: _resolveAsset,
              ),
            SizedBox(height: 24.0),
            TextButton(
              onPressed: () =>
                  Navigator.pushNamed(context, RoutePaths.ebookLibrary),
              child: Text("Go to My Library"),
            ),
          ],
        ),
      ),
    );
  }
}
