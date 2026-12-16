import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';
import '/providers/app_config.dart';
import '/ui/shared/appbar.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';

class DonationScreen extends StatefulWidget {
  @override
  _DonationScreenState createState() => _DonationScreenState();
}

class _DonationScreenState extends State<DonationScreen> {
  var donationURL = null;
  late WebViewController controller;
  @override
  void initState() {
    super.initState();
    setState(() {
      donationURL =
          Provider.of<AppConfig>(context).appModel!.config!.donationLink;
    });

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse('$donationURL'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(context, "Donate_".tr()) as PreferredSizeWidget?,
      body: donationURL == null
          ? Center(
              child: Text("Donation_link_not_available".tr()),
            )
          : Container(
              child: WebViewWidget(
                controller: controller,
              ),
            ),
    );
  }
}
