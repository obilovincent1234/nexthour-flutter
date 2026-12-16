class EbookOrderListResponse {
  EbookOrderListResponse({this.status, this.orders, this.total});

  EbookOrderListResponse.fromJson(dynamic json) {
    status = json['status'];
    if (json['orders'] is List) {
      orders =
          (json['orders'] as List).map((e) => EbookOrder.fromJson(e)).toList();
    } else {
      orders = [];
    }
    total = json['total'];
  }

  String? status;
  List<EbookOrder>? orders;
  int? total;
}

class EbookOrder {
  EbookOrder({
    this.id,
    this.orderId,
    this.ebookId,
    this.title,
    this.thumbnail,
    this.transactionId,
    this.paymentMethod,
    this.totalAmount,
    this.currency,
    this.status,
    this.purchasedAt,
    this.downloadUrl,
    this.previewUrl,
    this.message,
  });

  EbookOrder.fromJson(dynamic json) {
    id = json['id'];
    orderId = json['order_id']?.toString();
    ebookId = json['ebook_id'];
    title = json['title']?.toString();
    thumbnail = json['thumbnail']?.toString();
    transactionId = json['transaction_id']?.toString();
    paymentMethod = json['payment_method']?.toString();
    totalAmount = json['total_amount']?.toString();
    currency = json['currency']?.toString();
    status = json['status'];
    purchasedAt = json['purchased_at']?.toString();
    downloadUrl = json['download_url']?.toString();
    previewUrl = json['preview_url']?.toString();
    message = json['message']?.toString();
  }

  int? id;
  String? orderId;
  dynamic ebookId;
  String? title;
  String? thumbnail;
  String? transactionId;
  String? paymentMethod;
  String? totalAmount;
  String? currency;
  dynamic status;
  String? purchasedAt;
  String? downloadUrl;
  String? previewUrl;
  String? message;
}
