import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';

Widget toast = Container(
  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(25.0),
    color: Colors.red,
  ),
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        Icons.close,
        color: Colors.white,
      ),
      SizedBox(
        width: 12.0,
      ),
      Text(
        "The_user_credentials_were_incorrect".tr(),
        style: TextStyle(color: Colors.white),
      ),
    ],
  ),
);
