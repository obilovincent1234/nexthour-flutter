import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:nexthour/common/apipath.dart';
import 'package:nexthour/common/global.dart';
import 'package:nexthour/models/ebook_checkout_model.dart';
import 'package:nexthour/models/ebook_coupon_response.dart';
import 'package:nexthour/models/ebook_order_model.dart';

class EbookPurchaseProvider with ChangeNotifier {
  EbookCheckoutModel? checkout;
  EbookCouponResponse? coupon;
  EbookOrder? lastOrder;
  EbookOrderListResponse? library;

  bool loading = false;
  String? error;

  int? _ebookId;
  int? get ebookId => _ebookId;

  double get baseAmount =>
      checkout?.ebook?.finalPrice ?? checkout?.ebook?.price ?? 0;

  double get amountToCharge {
    if (coupon != null && coupon!.finalAmount != null) {
      return coupon!.finalAmount!;
    }
    return baseAmount;
  }

  String? get currency => checkout?.currency;
  String? get currencySymbol => checkout?.currencySymbol;

  Map<String, String> get _authHeader => {
        HttpHeaders.authorizationHeader: "Bearer $authToken",
      };

  Map<String, String> get _jsonHeaders => {
        HttpHeaders.authorizationHeader: "Bearer $authToken",
        HttpHeaders.contentTypeHeader: "application/json",
      };

  void reset() {
    checkout = null;
    coupon = null;
    lastOrder = null;
    error = null;
    _ebookId = null;
    notifyListeners();
  }

  Future<bool> fetchDetails(int id) async {
    loading = true;
    error = null;
    _ebookId = id;
    notifyListeners();
    try {
      final url = "${APIData.ebookDetails}$id?secret=${APIData.secretKey}";
      final res = await http.get(Uri.parse(url), headers: _authHeader);
      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        checkout = EbookCheckoutModel.fromJson(body);
        loading = false;
        notifyListeners();
        return true;
      }
      error = "Failed to load (${res.statusCode})";
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
    return false;
  }

  Future<bool> applyCoupon(String code) async {
    if (_ebookId == null) return false;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final res = await http.post(
        Uri.parse(APIData.ebookCoupon),
        headers: _jsonHeaders,
        body: json.encode({
          "secret": APIData.secretKey,
          "ebook_id": _ebookId,
          "coupon_code": code,
        }),
      );
      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        if (body['status'] == 'OK') {
          coupon = EbookCouponResponse.fromJson(body);
          loading = false;
          notifyListeners();
          return true;
        }
        error = body['message']?.toString() ?? "Invalid coupon";
      } else {
        error = "Failed (${res.statusCode})";
      }
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
    return false;
  }

  void clearCoupon() {
    coupon = null;
    notifyListeners();
  }

  Future<EbookOrder?> placeOrder({
    required String paymentMethod,
    required String transactionId,
  }) async {
    if (_ebookId == null) return null;
    loading = true;
    error = null;
    notifyListeners();
    try {
      final body = <String, dynamic>{
        "secret": APIData.secretKey,
        "ebook_id": _ebookId,
        "payment_method": paymentMethod,
        "transaction_id": transactionId,
        "total_amount": amountToCharge,
      };
      if (coupon != null && coupon!.couponCode != null) {
        body["coupon"] = coupon!.couponCode;
        body["coupon_amount"] = coupon!.discountAmount ?? 0;
      }
      final res = await http.post(
        Uri.parse(APIData.ebookSave),
        headers: _jsonHeaders,
        body: json.encode(body),
      );
      if (res.statusCode == 200) {
        final decoded = json.decode(res.body);
        if (decoded['status'] == 'OK') {
          lastOrder = EbookOrder.fromJson(decoded);
          loading = false;
          notifyListeners();
          return lastOrder;
        }
        error = decoded['message']?.toString() ?? "Order failed";
      } else {
        error = "Failed (${res.statusCode})";
      }
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
    return null;
  }

  Future<EbookOrderListResponse?> fetchLibrary() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final res =
          await http.get(Uri.parse(APIData.ebookList), headers: _authHeader);
      if (res.statusCode == 200) {
        library = EbookOrderListResponse.fromJson(json.decode(res.body));
        loading = false;
        notifyListeners();
        return library;
      }
      error = "Failed (${res.statusCode})";
    } catch (e) {
      error = e.toString();
    }
    loading = false;
    notifyListeners();
    return null;
  }

  Future<bool> ownsEbook(int id) async {
    final lib = library ?? await fetchLibrary();
    final orders = lib?.orders ?? const [];
    for (final o in orders) {
      final raw = o.ebookId;
      final oid = raw is int ? raw : int.tryParse("$raw");
      if (oid == id) return true;
    }
    return false;
  }

  Future<EbookOrder?> fetchAsset(int id) async {
    try {
      final url = "${APIData.ebookAsset}$id?secret=${APIData.secretKey}";
      final res = await http.get(Uri.parse(url), headers: _authHeader);
      if (res.statusCode == 200) {
        final decoded = json.decode(res.body);
        if (decoded['status'] == 'OK') {
          return EbookOrder.fromJson(decoded);
        }
      }
    } catch (_) {}
    return null;
  }
}
