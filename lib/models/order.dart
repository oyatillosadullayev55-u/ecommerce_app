import '../core/json.dart';
import 'product.dart';

/// `/order/list/` elementi.
class OrderSummary {
  const OrderSummary({
    required this.id,
    required this.payingAmount,
    required this.paymentType,
    this.dateTime,
  });

  final int id;
  final double payingAmount;
  final String paymentType;
  final DateTime? dateTime;

  factory OrderSummary.fromJson(Json json) => OrderSummary(
    id: asInt(json['id']),
    payingAmount: asDouble(json['paying_amount']),
    paymentType: asString(json['payment_type']),
    dateTime: asDate(json['datetime']),
  );
}

class OrderLine {
  const OrderLine({
    required this.product,
    required this.quantity,
    this.properties = const {},
  });

  final Product product;
  final int quantity;
  final Map<String, String> properties;

  factory OrderLine.fromJson(Json json) {
    final raw = json['product'];
    final map = asMap(raw);
    return OrderLine(
      product: map != null
          ? Product.fromJson(map)
          : Product(id: asInt(raw), title: 'Mahsulot #${asInt(raw)}'),
      quantity: asInt(json['quantity'], 1),
      properties: asProperties(json['properties']),
    );
  }
}

/// `/order/detail/` javobi.
class OrderDetails {
  const OrderDetails({
    required this.summary,
    required this.streetAddress,
    required this.city,
    required this.phone,
    required this.email,
    required this.lines,
    this.company = '',
    this.apartment = '',
  });

  final OrderSummary summary;
  final String company;
  final String streetAddress;
  final String apartment;
  final String city;
  final String phone;
  final String email;
  final List<OrderLine> lines;

  factory OrderDetails.fromJson(Json json) => OrderDetails(
    summary: OrderSummary.fromJson(json),
    company: asString(json['company']),
    streetAddress: asString(json['street_address']),
    apartment: asString(json['apartment']),
    city: asString(json['city']),
    phone: asString(json['phone']),
    email: asString(json['email']),
    lines: asMapList(json['details'] ?? json['order_details'])
        .map(OrderLine.fromJson)
        .toList(),
  );
}

/// `/order/create/` so'rovi.
class OrderRequest {
  const OrderRequest({
    required this.streetAddress,
    required this.city,
    required this.phone,
    required this.email,
    required this.payingAmount,
    required this.paymentType,
    required this.cartItemIds,
    this.company = '',
    this.apartment = '',
    this.couponCode = '',
    this.saveData = false,
  });

  final String company;
  final String streetAddress;
  final String apartment;
  final String city;
  final String phone;
  final String email;
  final double payingAmount;
  final String paymentType;
  final String couponCode;
  final bool saveData;
  final List<int> cartItemIds;

  Json toJson() => {
    if (company.isNotEmpty) 'company': company,
    'street_address': streetAddress,
    if (apartment.isNotEmpty) 'apartment': apartment,
    'city': city,
    'phone': phone,
    'email': email,
    'paying_amount': payingAmount.toStringAsFixed(2),
    'payment_type': paymentType,
    if (couponCode.isNotEmpty) 'coupon_code': couponCode,
    'save_data': saveData,
    'cart_item_ids': cartItemIds,
  };
}
