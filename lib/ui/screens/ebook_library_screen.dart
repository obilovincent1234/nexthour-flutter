import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:nexthour/common/route_paths.dart';
import 'package:nexthour/models/ebook_order_model.dart';
import 'package:nexthour/providers/ebook_purchase_provider.dart';
import 'package:nexthour/ui/screens/ebook_preview_screen.dart';
import 'package:provider/provider.dart';

class EbookLibraryScreen extends StatefulWidget {
  @override
  _EbookLibraryScreenState createState() => _EbookLibraryScreenState();
}

class _EbookLibraryScreenState extends State<EbookLibraryScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      Future.microtask(() => Provider.of<EbookPurchaseProvider>(context,
              listen: false)
          .fetchLibrary());
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.primaryColorDark,
      appBar: AppBar(
        title: Text("My Library"),
        backgroundColor: theme.primaryColorDark,
        elevation: 0.0,
      ),
      body: Consumer<EbookPurchaseProvider>(
        builder: (context, p, _) {
          if (p.loading && p.library == null) {
            return Center(child: CircularProgressIndicator());
          }
          final orders = p.library?.orders ?? [];
          if (orders.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  p.error ?? "You haven't purchased any ebooks yet.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.hintColor),
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () async => p.fetchLibrary(),
            child: ListView.separated(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              itemCount: orders.length,
              separatorBuilder: (_, __) => Divider(height: 1),
              itemBuilder: (_, i) => _orderTile(orders[i]),
            ),
          );
        },
      ),
    );
  }

  Widget _orderTile(EbookOrder o) {
    return ListTile(
      leading: o.thumbnail != null && o.thumbnail!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(4.0),
              child: Image.network(
                o.thumbnail!,
                width: 50,
                height: 70,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _placeholder(),
              ),
            )
          : _placeholder(),
      title: Text(o.title ?? ""),
      subtitle: Text(
        "Order ${o.orderId ?? ''} • ${o.purchasedAt ?? ''}",
        style: TextStyle(fontSize: 11.5),
      ),
      trailing: Wrap(
        spacing: 4.0,
        children: [
          IconButton(
            icon: Icon(Icons.menu_book_outlined),
            tooltip: "Read",
            onPressed: () => _openPreview(o),
          ),
          IconButton(
            icon: Icon(Icons.download_outlined),
            tooltip: "Download",
            onPressed: () => _openDownload(o),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() => Container(
        width: 50,
        height: 70,
        color: Colors.black26,
        child: Icon(Icons.menu_book, color: Colors.white54),
      );

  Future<void> _openPreview(EbookOrder o) async {
    String? url = o.previewUrl;
    if ((url == null || url.isEmpty) && o.ebookId != null) {
      final id = o.ebookId is int
          ? o.ebookId as int
          : int.tryParse(o.ebookId.toString());
      if (id != null) {
        final fresh = await context.read<EbookPurchaseProvider>().fetchAsset(id);
        url = fresh?.previewUrl ?? fresh?.downloadUrl;
      }
    }
    if (url == null || url.isEmpty) {
      Fluttertoast.showToast(msg: "Preview not available");
      return;
    }
    Navigator.pushNamed(
      context,
      RoutePaths.ebookPreview,
      arguments:
          EbookPreviewScreen(fileUrl: url, title: o.title ?? "Preview"),
    );
  }

  Future<void> _openDownload(EbookOrder o) async {
    String? url = o.downloadUrl;
    if ((url == null || url.isEmpty) && o.ebookId != null) {
      final id = o.ebookId is int
          ? o.ebookId as int
          : int.tryParse(o.ebookId.toString());
      if (id != null) {
        final fresh = await context.read<EbookPurchaseProvider>().fetchAsset(id);
        url = fresh?.downloadUrl;
      }
    }
    if (url == null || url.isEmpty) {
      Fluttertoast.showToast(msg: "Download not available");
      return;
    }
    Navigator.pushNamed(
      context,
      RoutePaths.ebookPreview,
      arguments:
          EbookPreviewScreen(fileUrl: url, title: o.title ?? "Ebook"),
    );
  }
}
