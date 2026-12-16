import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import '../../common/global.dart';
import '../../models/CountViewModel.dart' as CVM;
import '../../models/datum.dart';
import '../../models/seasons.dart';
import '../../providers/count_view_provider.dart';

class SeasonsTab extends StatelessWidget {
  SeasonsTab(this.season, this.videoDetail);
  final Season season;
  final Datum videoDetail;

  @override
  Widget build(BuildContext context) {
    CVM.CountViewModel countViewModel =
        Provider.of<CountViewProvider>(context, listen: false).countViewModel;

    int views = 0;

    print("Season ID :-> ${season.id}");
    print("Series ID :-> ${videoDetail.id}");

    countViewModel.season?.forEach((element) {
      if (element.tvSeriesId == videoDetail.id && element.id == season.id) {
        // View Count
        views = element.views! + element.uniqueViewsCount!;
        // Protected Content Password
        if (element.isProtect == 1) {
          String password =
              element.password != null ? element.password.toString() : "N/A";
          if (protectedContentPwd.length > 0) {
            if (!protectedContentPwd
                .containsKey('${videoDetail.id}_${season.id}')) {
              protectedContentPwd['${videoDetail.id}_${season.id}'] = password;
            }
          } else {
            protectedContentPwd['${videoDetail.id}_${season.id}'] = password;
          }
        }
      }
    });

    String currency(code) {
      var format = NumberFormat.simpleCurrency(
        name: code, //currencyCode
      );
      print("CURRENCY SYMBOL ${format.currencySymbol}"); // $
      print("CURRENCY NAME ${format.currencyName}"); // USD
      return "${format.currencySymbol}";
    }

    return Container(
      alignment: Alignment.center,
      // padding: EdgeInsets.only(left: 5.0, right: 5.0),
      margin: EdgeInsets.only(
          top: 7.0,
          bottom: (season.ppv == 1 || season.ppv == "1") &&
                  (season.rentActive == 0 || season.rentActive == "0")
              ? 4.0
              : 0.0),
      child: (season.ppv == 1 || season.ppv == "1") &&
              (season.rentActive == 0 || season.rentActive == "0")
          ? Row(
              children: [
                Column(
                  children: [
                    new Text(
                      (season.ppv == 1 || season.ppv == "1") &&
                              (season.rentActive == 0 ||
                                  season.rentActive == "0")
                          ? 'Rent ' + "Season_".tr() + ':${season.seasonNo} '
                          : "Season_".tr() + ' ${season.seasonNo}',
                      style: TextStyle(
                        fontFamily: 'Lato',
                        fontSize: season.ppv == 1 ||
                                season.ppv == "1" && season.rentActive == 0 ||
                                season.rentActive == "0"
                            ? 12.0
                            : 15.0,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.9,
                      ),
                    ),
                    Row(
                      children: <Widget>[
                        Icon(
                          Icons.visibility,
                          size: 16,
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                            left: 2.0,
                          ),
                          child: Text(
                            "${valueToKMB(value: views)}",
                            style: TextStyle(
                              fontSize: 12.0,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(
                  width: 5.0,
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    // border: Border.all(
                    //   color: Colors.amber,
                    // ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: EdgeInsets.all(5.0),
                  child: RichText(
                    text: TextSpan(children: <TextSpan>[
                      new TextSpan(
                        text: '${currency(season.currencyCode)}${season.price}',
                        style: new TextStyle(
                          color: season.offerPrice == null
                              ? Colors.black
                              : Colors.black.withValues(alpha: 0.6),
                          fontSize: season.offerPrice == null ? 20 : 14,
                          fontWeight: FontWeight.bold,
                          decoration: season.offerPrice == null
                              ? TextDecoration.none
                              : TextDecoration.lineThrough,
                        ),
                      ),
                      new TextSpan(
                          text: season.offerPrice == null
                              ? ''
                              : '${currency(season.currencyCode)}${season.offerPrice}',
                          style: TextStyle(fontSize: 18, color: Colors.black)),
                    ]),
                  ),
                ),
              ],
            )
          : Column(
              children: [
                new Text(
                  (season.ppv == 1 || season.ppv == "1") &&
                          (season.rentActive == 0 || season.rentActive == "0")
                      ? 'Rent ' + "Season_".tr() + ':${season.seasonNo} '
                      : "Season_".tr() + ' ${season.seasonNo}',
                  style: TextStyle(
                    fontFamily: 'Lato',
                    fontSize: (season.ppv == 1 || season.ppv == "1") &&
                            (season.rentActive == 0 || season.rentActive == "0")
                        ? 12.0
                        : 15.0,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.9,
                  ),
                ),
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.visibility,
                      size: 16,
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        left: 2.0,
                      ),
                      child: Text(
                        "${valueToKMB(value: views)}",
                        style: TextStyle(
                          fontSize: 12.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
