import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:nexthour/common/apipath.dart';
import 'package:nexthour/common/global.dart';
import 'package:nexthour/models/manual_payment_model.dart';

class ManualPaymentProvider extends ChangeNotifier {
  ManualPaymentModel? manualPaymentModel;
  bool isLoading = false;
  String? errorMessage;
  
  Future<void> fetchData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    
    String url = APIData.manualPayments;
    try {
      http.Response response = await http.get(
        Uri.parse(url),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $authToken',
        },
      );
      
      print("Manual Payment URL :-> $url");
      print("Manual Payment Status Code :-> ${response.statusCode}");
      
      if (response.statusCode == 200) {
        String data = response.body;
        print("Manual Payment Response :-> $data");
        
        final jsonData = jsonDecode(data);
        manualPaymentModel = ManualPaymentModel.fromJson(jsonData);
        
        // Log the number of payment methods received
        final count = manualPaymentModel?.manualPayment?.length ?? 0;
        print("Manual Payment Methods Count :-> $count");
        
        if (count == 0) {
          errorMessage = "No manual payment methods available from API";
        }
      } else {
        errorMessage = "Failed to load payment methods. Status: ${response.statusCode}";
        print("Manual Payment Response Code :-> ${response.statusCode}");
        print("Manual Payment Response Body :-> ${response.body}");
      }
    } catch (e) {
      errorMessage = "Error loading payment methods: $e";
      print("Manual Payment Exception :-> $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
