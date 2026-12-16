import 'package:flutter/material.dart';
import 'package:nexthour/common/apipath.dart';
import 'package:nexthour/common/route_paths.dart';
import 'package:nexthour/ui/screens/ebook_detail_screen.dart';
import '../../models/menu_by_category.dart';

class EbookList extends StatefulWidget {
  final loading;
  final List<Ebook> ebooks;
  EbookList({this.loading, required this.ebooks});

  @override
  _EbookListState createState() => _EbookListState();
}

class _EbookListState extends State<EbookList> {
  @override
  Widget build(BuildContext context) {
    return widget.loading == true
        ? _shimmerRow()
        : widget.ebooks.length == 0
            ? SizedBox.shrink()
            : Container(
                height: 170,
                margin: EdgeInsets.only(top: 15.0),
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: ClampingScrollPhysics(),
                  padding: EdgeInsets.only(left: 15.0),
                  scrollDirection: Axis.horizontal,
                  itemCount: widget.ebooks.length,
                  itemBuilder: (BuildContext context, int index) {
                    final ebook = widget.ebooks[index];
                    return InkWell(
                      borderRadius: BorderRadius.circular(5.0),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          RoutePaths.ebookDetail,
                          arguments: EbookDetailScreen(ebook: ebook),
                        );
                      },
                      child: Container(
                        margin: EdgeInsets.only(right: 15.0),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(5.0),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(5.0),
                            child: ebook.thumbnail == null
                                ? Image.asset(
                                    "assets/placeholder_box.jpg",
                                    height: 170,
                                    width: 120.0,
                                    fit: BoxFit.cover,
                                  )
                                : FadeInImage.assetNetwork(
                                    image: APIData.img(APIData.ebookThumbnail, ebook.thumbnail!),
                                    placeholder: "assets/placeholder_box.jpg",
                                    height: 170,
                                    width: 120.0,
                                    imageScale: 1.0,
                                    fit: BoxFit.cover,
                                    imageErrorBuilder:
                                        (context, error, stackTrace) {
                                      return Image.asset(
                                        "assets/placeholder_box.jpg",
                                        height: 170,
                                        width: 120.0,
                                        fit: BoxFit.cover,
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
  }

  Widget _shimmerRow() {
    return Container(
      height: 170,
      margin: EdgeInsets.only(top: 15.0),
      child: ListView.builder(
        shrinkWrap: true,
        physics: ClampingScrollPhysics(),
        padding: EdgeInsets.only(left: 15.0),
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        itemBuilder: (BuildContext context, int index) {
          return Container(
            margin: EdgeInsets.only(right: 15.0),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(5.0),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(5.0),
                child: Image.asset(
                  "assets/placeholder_box.jpg",
                  height: 170,
                  width: 120.0,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

}
