import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';
import '../../common/global.dart';
import '/common/route_paths.dart';

Widget registerHereText(context) {
  return ListTile(
    title: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Flexible(
          flex: 1,
          fit: FlexFit.loose,
          child: InkWell(
            child: RichText(
              text: TextSpan(children: [
                TextSpan(
                  text: "If_you_dont_have_an_account".tr() + " ",
                  style: new TextStyle(
                    color: isLight ? Colors.black54 : Colors.white,
                    fontSize: 16.5,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: "Sign_Up".tr(),
                  style: new TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontSize: 17.5,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                  ),
                )
              ]),
            ),
            onTap: () => Navigator.pushNamed(context, RoutePaths.register),
          ),
        ),
      ],
    ),
  );
}

Widget loginHereText(context) {
  return ListTile(
    title: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Flexible(
          flex: 1,
          fit: FlexFit.loose,
          child: InkWell(
            child: new RichText(
              text: new TextSpan(children: [
                new TextSpan(
                  text: "Already_have_an_account".tr() + " ",
                  style: new TextStyle(
                    color: isLight ? Colors.black54 : Colors.white,
                    fontSize: 16.5,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                TextSpan(
                  text: "Sign_In".tr(),
                  style: new TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontSize: 17.5,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.bold,
                  ),
                )
              ]),
            ),
            onTap: () => Navigator.pushNamed(context, RoutePaths.login),
          ),
        ),
      ],
    ),
  );
}
