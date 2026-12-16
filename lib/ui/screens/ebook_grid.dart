import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:nexthour/common/apipath.dart';
import 'package:nexthour/common/route_paths.dart';
import 'package:nexthour/models/menu_by_category.dart';
import 'package:nexthour/providers/menu_data_provider.dart';
import 'package:nexthour/ui/screens/ebook_detail_screen.dart';
import 'package:nexthour/ui/shared/appbar.dart';
import 'package:provider/provider.dart';

class EbookGrid extends StatelessWidget {
  final List<Ebook>? ebookList;
  EbookGrid({this.ebookList});

  @override
  Widget build(BuildContext context) {
    final List<Ebook> ebooks = ebookList ??
        (Provider.of<MenuDataProvider>(context, listen: false)
                .menuByCategory
                .ebooks ??
            []);

    return Scaffold(
      backgroundColor: Theme.of(context).primaryColorDark,
      appBar:
          customAppBar(context, "Ebook".tr()) as PreferredSizeWidget?,
      body: ebooks.isEmpty
          ? Center(
              child: Text(
                "No_data_available".tr(),
                style: TextStyle(fontSize: 16.0),
              ),
            )
          : GridView.count(
              padding: EdgeInsets.only(
                left: 15.0,
                right: 15.0,
                top: 15.0,
                bottom: 15.0,
              ),
              shrinkWrap: true,
              scrollDirection: Axis.vertical,
              physics: ClampingScrollPhysics(),
              crossAxisCount: 3,
              childAspectRatio: 18 / 28,
              crossAxisSpacing: 10.0,
              mainAxisSpacing: 8.0,
              children: List.generate(
                ebooks.length,
                (index) => _GridEbookContainer(ebooks[index]),
              ),
            ),
    );
  }
}

class _GridEbookContainer extends StatelessWidget {
  final Ebook ebook;
  _GridEbookContainer(this.ebook);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(5.0),
      onTap: () {
        Navigator.pushNamed(
          context,
          RoutePaths.ebookDetail,
          arguments: EbookDetailScreen(ebook: ebook),
        );
      },
      child: Material(
        borderRadius: BorderRadius.circular(5.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5.0),
          child: ebook.thumbnail == null
              ? Image.asset(
                  "assets/placeholder_box.jpg",
                  height: 200,
                  width: 60.0,
                  fit: BoxFit.cover,
                )
              : FadeInImage.assetNetwork(
                  image: APIData.img(APIData.ebookThumbnail, ebook.thumbnail!),
                  placeholder: "assets/placeholder_box.jpg",
                  height: 200,
                  width: 60.0,
                  imageScale: 1.0,
                  fit: BoxFit.cover,
                  imageErrorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      "assets/placeholder_box.jpg",
                      height: 200,
                      width: 60.0,
                      fit: BoxFit.cover,
                    );
                  },
                ),
        ),
      ),
    );
  }
}
