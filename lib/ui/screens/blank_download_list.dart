import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '/common/route_paths.dart';

import 'package:easy_localization/easy_localization.dart';

class BlankDownloadList extends StatefulWidget {
  @override
  _BlankDownloadListState createState() => _BlankDownloadListState();
}

class _BlankDownloadListState extends State<BlankDownloadList> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(
              FontAwesomeIcons.download.data,
              size: 80,
            ),
          ],
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 35.0, vertical: 15.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                flex: 1,
                child: Text(
                  "Download_movies_&_TV_shows_to_your_Device_so_you_can_easily_watch_them_later"
                      .tr(),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.0,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 40.0,
        ),
        TextButton(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.all<Color?>(
              Theme.of(context).primaryColor,
            ),
          ),
          onPressed: () {
            Navigator.pushNamed(context, RoutePaths.bottomNavigationHome);
          },
          child: Text(
            "Find_Something_to_watch".tr().toUpperCase(),
            style: TextStyle(color: Colors.white70),
          ),
        )
      ],
    );
  }
}
