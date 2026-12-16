import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart';
import '/providers/faq_provider.dart';
import '/ui/shared/appbar.dart';
import 'package:provider/provider.dart';

class FAQScreen extends StatefulWidget {
  @override
  _FAQScreenState createState() => _FAQScreenState();
}

class _FAQScreenState extends State<FAQScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _visible = false;
  int _expandedIndex = 0;

//  To control scrolling behaviour
  void _scrollToSelectedContent(
      bool isExpanded, double? previousOffset, int index, GlobalKey myKey) {
    final keyContext = myKey.currentContext;

    if (keyContext != null) {
      final box = keyContext.findRenderObject() as RenderBox?;
      _scrollController.animateTo(
          isExpanded ? (box!.size.height * index) : previousOffset!,
          duration: Duration(milliseconds: 500),
          curve: Curves.linear);
    }
  }

//  Scaffold body
  Widget scaffoldBody() {
    var faq = Provider.of<FAQProvider>(context);
    var faqList = faq.faqModel!.faqs;
    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
      itemCount: faqList == null ? 0 : faqList.length,
      itemBuilder: (BuildContext context, int index) {
        final GlobalKey expansionTileKey = GlobalKey();
        double? previousOffset;
        bool isExpanded = _expandedIndex == index;

        return Container(
          key: expansionTileKey,
          margin: EdgeInsets.only(bottom: 12.0),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColorLight,
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(
              color: isExpanded
                  ? Theme.of(context).primaryColor.withValues(alpha: 0.5)
                  : Colors.transparent,
              width: 1.0,
            ),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding:
                  EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              childrenPadding:
                  EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
              onExpansionChanged: (expanded) {
                if (expanded) previousOffset = _scrollController.offset;
                setState(() {
                  _expandedIndex = expanded ? index : -1;
                });
                _scrollToSelectedContent(
                    expanded, previousOffset, index, expansionTileKey);
              },
              initiallyExpanded: isExpanded,
              leading: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isExpanded
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).primaryColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: isExpanded
                          ? Colors.white
                          : Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 14.0,
                    ),
                  ),
                ),
              ),
              trailing: AnimatedRotation(
                turns: isExpanded ? 0.5 : 0.0,
                duration: Duration(milliseconds: 300),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: isExpanded
                        ? Theme.of(context).primaryColor
                        : Theme.of(context)
                            .primaryColor
                            .withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    color: isExpanded
                        ? Colors.white
                        : Theme.of(context).primaryColor,
                    size: 20,
                  ),
                ),
              ),
              title: Text(
                '${faqList![index].question}',
                style: TextStyle(
                  color: isExpanded
                      ? Theme.of(context).primaryColor
                      : Theme.of(context).textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.w600,
                  fontSize: 15.0,
                ),
              ),
              children: [
                Divider(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                  thickness: 1,
                ),
                SizedBox(height: 8.0),
                Text(
                  '${faqList[index].answer}',
                  textAlign: TextAlign.justify,
                  style: TextStyle(
                    color: Theme.of(context)
                        .textTheme
                        .bodyLarge
                        ?.color
                        ?.withValues(alpha: 0.8),
                    letterSpacing: 0.5,
                    height: 1.6,
                    fontSize: 14.0,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    setState(() {
      _visible = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) async {
      FAQProvider faqProvider =
          Provider.of<FAQProvider>(context, listen: false);
      await faqProvider.fetchFAQ(context);
      setState(() {
        _visible = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: customAppBar(context, "FAQ_".tr()) as PreferredSizeWidget?,
      body: _visible == false
          ? Center(
              child: CircularProgressIndicator(
                valueColor: new AlwaysStoppedAnimation<Color>(
                    Theme.of(context).primaryColor),
              ),
            )
          : scaffoldBody(),
    );
  }
}
