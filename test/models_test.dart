import 'dart:convert';
import 'dart:io';

import 'package:ecommerce_app/core/formatters.dart';
import 'package:ecommerce_app/core/validators.dart';
import 'package:ecommerce_app/models/cart_item.dart';
import 'package:ecommerce_app/models/category.dart';
import 'package:ecommerce_app/models/product.dart';
import 'package:ecommerce_app/models/product_detail.dart';
import 'package:ecommerce_app/services/action_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// Fayllar serverdan olingan haqiqiy javoblar.
dynamic fixture(String name) =>
    jsonDecode(File('test/fixtures/$name.json').readAsStringSync());

void main() {
  test('kategoriyalar o\'qiladi', () {
    final list = (fixture('categories') as List)
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();

    expect(list, isNotEmpty);
    expect(list.first.imageUrl, startsWith('https://'));
  });

  test('mahsulotlar ro\'yxati: nisbiy rasm manzili to\'liq bo\'ladi', () {
    final list = (fixture('product_list') as List)
        .map((e) => Product.fromJson(e as Map<String, dynamic>))
        .toList();

    expect(list, isNotEmpty);
    expect(list.every((p) => p.id > 0 && p.price > 0), isTrue);
    expect(
      list.first.mainPicture,
      startsWith('https://ecommercev01.pythonanywhere.com/media/'),
    );
  });

  test('mahsulot tafsiloti: rasm obyektlari va xususiyatlar', () {
    final detail = ProductDetail.fromJson(
      fixture('product_detail') as Map<String, dynamic>,
    );

    expect(detail.product.pictures, isNotEmpty);
    expect(detail.properties['size'], isNotEmpty);
    expect(detail.quantity, greaterThanOrEqualTo(0));
  });

  test('chegirma narxi asosiy narxga teng bo\'lsa chegirma yo\'q', () {
    final product = Product.fromJson({
      'id': 1,
      'title': 'A',
      'price': '100.00',
      'discount_price': '100.00',
    });

    expect(product.hasDiscount, isFalse);
    expect(product.finalPrice, 100);
  });

  test('savat elementi: ichki obyekt va tekis ko\'rinish', () {
    final nested = CartItem.fromJson({
      'id': 5,
      'quantity': 2,
      'product': {'id': 1, 'title': 'A', 'price': '10.00'},
      'properties': [
        {'key': 'size', 'value': 'L'},
      ],
    });
    final flat = CartItem.fromJson({'id': 6, 'product': 3, 'count': 4});

    expect(nested.total, 20);
    expect(nested.properties, {'size': 'L'});
    expect(flat.product.id, 3);
    expect(flat.quantity, 4);
  });

  test('istaklar: ikkala javob ko\'rinishi', () {
    final products = ActionService.parseWishlist([
      {'id': 1, 'title': 'Tekis', 'price': '1.00', 'category': 1},
      {
        'user': 'u',
        'product': {'id': 2, 'title': 'Ichki'},
      },
    ]);

    expect(products.map((p) => p.id), [1, 2]);
  });

  test('narx formati', () {
    expect(formatPrice(1250000), "1 250 000 so'm");
    expect(formatPrice(79999.99), "79 999.99 so'm");
  });

  test('email yoki telefon tekshiruvi', () {
    expect(Validators.emailOrPhone('a@b.uz'), isNull);
    expect(Validators.emailOrPhone('+998901234567'), isNull);
    expect(Validators.emailOrPhone('salom'), isNotNull);
  });
}
