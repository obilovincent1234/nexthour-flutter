class EbookCheckoutModel {
  EbookCheckoutModel({
    this.status,
    this.ebook,
    this.currency,
    this.currencySymbol,
    this.alreadyPurchased,
    this.paymentMethods,
  });

  EbookCheckoutModel.fromJson(dynamic json) {
    status = json['status'];
    if (json['ebook'] != null && json['ebook'] is Map) {
      ebook = EbookCheckoutInfo.fromJson(json['ebook']);
    }
    currency = json['currency'];
    currencySymbol = json['currency_symbol'];
    alreadyPurchased = _parseBool(json['already_purchased']);
    if (json['payment_methods'] is List) {
      paymentMethods =
          (json['payment_methods'] as List).map((e) => e.toString()).toList();
    } else {
      paymentMethods = [];
    }
  }

  static bool _parseBool(dynamic v) {
    if (v == null) return false;
    if (v is bool) return v;
    if (v is num) return v != 0;
    final s = v.toString().toLowerCase();
    return s == "true" || s == "1" || s == "yes";
  }

  String? status;
  EbookCheckoutInfo? ebook;
  String? currency;
  String? currencySymbol;
  bool? alreadyPurchased;
  List<String>? paymentMethods;
}

class EbookCheckoutInfo {
  EbookCheckoutInfo({
    this.id,
    this.title,
    this.thumbnail,
    this.banner,
    this.detail,
    this.price,
    this.discountPrice,
    this.finalPrice,
  });

  EbookCheckoutInfo.fromJson(dynamic json) {
    id = json['id'];
    title = json['title'];
    thumbnail = json['thumbnail'];
    banner = json['banner'];
    detail = json['detail'];
    price = _toDouble(json['price']);
    discountPrice = _toDouble(json['discount_price']);
    finalPrice = _toDouble(json['final_price']);
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  int? id;
  String? title;
  String? thumbnail;
  String? banner;
  String? detail;
  double? price;
  double? discountPrice;
  double? finalPrice;
}
