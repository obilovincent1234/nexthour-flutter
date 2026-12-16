import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class EbookPreviewScreen extends StatefulWidget {
  final String? fileUrl;
  final String? title;
  EbookPreviewScreen({this.fileUrl, this.title});

  @override
  _EbookPreviewScreenState createState() => _EbookPreviewScreenState();
}

class _EbookPreviewScreenState extends State<EbookPreviewScreen> {
  InAppWebViewController? _controller;
  double _progress = 0.0;

  @override
  void initState() {
    super.initState();
    debugPrint("EBOOK PREVIEW URL = ${widget.fileUrl}");
  }

  bool get _isPdf => (widget.fileUrl ?? "").toLowerCase().endsWith(".pdf");

  String get _viewerUrl {
    final raw = widget.fileUrl ?? "";
    final encoded = Uri.encodeComponent(raw);
    final lower = raw.toLowerCase();

    // Office docs render through Google Docs viewer (PDFs render directly).
    if (lower.endsWith(".doc") ||
        lower.endsWith(".docx") ||
        lower.endsWith(".ppt") ||
        lower.endsWith(".pptx") ||
        lower.endsWith(".xls") ||
        lower.endsWith(".xlsx")) {
      return "https://docs.google.com/gview?embedded=true&url=$encoded";
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).primaryColorDark,
      appBar: AppBar(
        backgroundColor: Theme.of(context).primaryColorDark,
        elevation: 0.0,
        title: Text(
          widget.title ?? "Preview".tr(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(fontSize: 16.0),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () => _controller?.reload(),
          ),
        ],
      ),
      body: widget.fileUrl == null || widget.fileUrl!.isEmpty
          ? Center(
              child: Text(
                "No preview available",
                style: TextStyle(
                  color: Theme.of(context).textSelectionTheme.selectionColor,
                ),
              ),
            )
          : _isPdf
              // PDFs load directly from the server (works on local/LAN too),
              // instead of going through Google's viewer.
              ? SfPdfViewer.network(widget.fileUrl!)
              : Column(
              children: [
                if (_progress < 1.0)
                  LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Colors.transparent,
                    color: Theme.of(context).primaryColor,
                    minHeight: 2.0,
                  ),
                Expanded(
                  child: InAppWebView(
                    initialUrlRequest: URLRequest(url: WebUri(_viewerUrl)),
                    initialSettings: InAppWebViewSettings(
                      javaScriptEnabled: true,
                      transparentBackground: true,
                      useShouldOverrideUrlLoading: false,
                      mediaPlaybackRequiresUserGesture: false,
                      supportZoom: true,
                      builtInZoomControls: true,
                      displayZoomControls: false,
                    ),
                    onWebViewCreated: (c) => _controller = c,
                    onProgressChanged: (c, p) {
                      setState(() => _progress = p / 100.0);
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
