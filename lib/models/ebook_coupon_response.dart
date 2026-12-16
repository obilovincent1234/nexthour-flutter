class EbookCouponResponse {
  EbookCouponResponse({
    this.status,
    this.couponCode,
    this.originalPrice,
    this.discountAmount,
    this.finalAmount,
    this.message,
  });

  EbookCouponResponse.fromJson(dynamic json) {
    status = json['status'];
    couponCode = json['coupon_code']?.toString();
    originalPrice = _toDouble(json['original_price']);
    discountAmount = _toDouble(json['discount_amount']);
    finalAmount = _toDouble(json['final_amount']);
    message = json['message']?.toString();
  }

  static double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  String? status;
  String? couponCode;
  double? originalPrice;
  double? discountAmount;
  double? finalAmount;
  String? message;
}
