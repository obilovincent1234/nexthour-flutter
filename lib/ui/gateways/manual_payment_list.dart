import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:nexthour/common/route_paths.dart';
import 'package:nexthour/models/manual_payment_model.dart';
import 'package:nexthour/ui/shared/appbar.dart';
import 'manual_payment_screen.dart';

class ManualPaymentList extends StatefulWidget {
  ManualPaymentList(
      {required this.manualPaymentModel,
      required this.planIndex,
      required this.payAmount});

  final ManualPaymentModel manualPaymentModel;
  final int planIndex;
  final payAmount;

  @override
  _ManualPaymentListState createState() => _ManualPaymentListState();
}

final scaffoldKey = new GlobalKey<ScaffoldState>();

class _ManualPaymentListState extends State<ManualPaymentList> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textColor = theme.textTheme.bodyLarge?.color;
    final hintColor = theme.hintColor;
    
    print('Amount :-> ${widget.payAmount}');
    
    // Check if manual payment data is null or empty
    if (widget.manualPaymentModel.manualPayment == null ||
        widget.manualPaymentModel.manualPayment!.isEmpty) {
      return Scaffold(
        key: scaffoldKey,
        appBar: customAppBar(context, "Manual Payment List")
            as PreferredSizeWidget?,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.payment_outlined, size: 64, color: hintColor),
              SizedBox(height: 16),
              Text(
                "No manual payment methods available",
                style: TextStyle(fontSize: 16, color: hintColor),
              ),
              SizedBox(height: 8),
              Text(
                "Please contact support or try another payment method",
                style: TextStyle(fontSize: 14, color: hintColor),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    
    final paymentCount = widget.manualPaymentModel.manualPayment!.length;
    print('Manual Payment Options Count :-> $paymentCount');
    
    return Scaffold(
      key: scaffoldKey,
      appBar:
          customAppBar(context, "Manual Payment List ($paymentCount)") as PreferredSizeWidget?,
      body: ListView.builder(
        itemBuilder: (BuildContext context, int index) {
          final payment = widget.manualPaymentModel.manualPayment![index];
          print('Payment Method ${index + 1}: ${payment.paymentName} (Status: ${payment.status})');
          
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 5.0,
            ),
            child: Card(
              color: theme.cardColor,
              elevation: 4,
              child: ListTile(
                leading: payment.thumbPath != null && payment.thumbnail != null
                    ? Image.network(
                        '${payment.thumbPath}/${payment.thumbnail}',
                        height: 45,
                        width: 45,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          print('Image load error for ${payment.paymentName}: $error');
                          return Icon(Icons.payment, size: 45, color: theme.iconTheme.color);
                        },
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return SizedBox(
                            height: 45,
                            width: 45,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: theme.primaryColor,
                                value: loadingProgress.expectedTotalBytes != null
                                    ? loadingProgress.cumulativeBytesLoaded /
                                        loadingProgress.expectedTotalBytes!
                                    : null,
                              ),
                            ),
                          );
                        },
                      )
                    : Icon(Icons.payment, size: 45, color: theme.iconTheme.color),
                title: Text(
                  payment.paymentName?.toUpperCase() ?? 'Manual Payment',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                subtitle: Text(
                  payment.description ?? '',
                  style: TextStyle(
                    fontSize: 15,
                    overflow: TextOverflow.ellipsis,
                    color: hintColor,
                  ),
                  maxLines: 2,
                ),
                trailing: payment.status == 1
                    ? Icon(Icons.check_circle, color: Colors.green)
                    : Icon(Icons.cancel, color: Colors.red),
                onTap: () {
                  if (payment.status == 1) {
                    Navigator.pushNamed(
                      context,
                      RoutePaths.ManualPayment,
                      arguments: ManualPaymentScreen(
                        manualPayment: payment,
                        planIndex: widget.planIndex,
                        payAmount: widget.payAmount,
                      ),
                    );
                  } else {
                    Fluttertoast.showToast(
                      msg: "This payment method is not active",
                      toastLength: Toast.LENGTH_SHORT,
                      gravity: ToastGravity.CENTER,
                      backgroundColor: Colors.red,
                      textColor: Colors.white,
                      fontSize: 16.0,
                    );
                  }
                },
              ),
            ),
          );
        },
        itemCount: paymentCount,
      ),
    );
  }
}
