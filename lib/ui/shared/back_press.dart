import 'package:flutter/services.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '/common/global.dart';

class OnBackPress {
  //  Handle back press
  static Future<bool> onWillPopS() {
    DateTime now = DateTime.now();
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
      currentBackPressTime = now;
      Fluttertoast.showToast(msg: "Press_again_to_exit".tr());
      return Future.value(false);
    }
    return SystemNavigator.pop() as Future<bool>;
  }
}
