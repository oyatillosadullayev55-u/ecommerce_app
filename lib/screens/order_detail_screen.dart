import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../widgets/common.dart';
import 'checkout_screen.dart';

class OrderDetailScreen extends StatelessWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Buyurtma #$orderId')),
      body: SafeArea(
        child: AsyncView<OrderDetails>(
          load: () => context.read<OrderService>().orderDetail(orderId),
          builder: (context, order, _) {
            final summary = order.summary;
            final address = [
              order.city,
              order.streetAddress,
              order.apartment,
            ].where((s) => s.isNotEmpty).join(', ');

            Widget info(IconData icon, String label, String value) =>
                value.isEmpty
                ? const SizedBox.shrink()
                : ListTile(
                    leading: Icon(icon),
                    title: Text(value),
                    subtitle: Text(label),
                  );

            return ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                info(Icons.event, 'Sana', formatDate(summary.dateTime)),
                info(Icons.location_on_outlined, 'Manzil', address),
                info(Icons.phone_outlined, 'Telefon', order.phone),
                info(Icons.email_outlined, 'Email', order.email),
                info(Icons.business, 'Kompaniya', order.company),
                info(
                  Icons.payments_outlined,
                  paymentTypes[summary.paymentType] ?? summary.paymentType,
                  formatPrice(summary.payingAmount),
                ),
                const Divider(),
                for (final line in order.lines)
                  ListTile(
                    leading: SizedBox.square(
                      dimension: 56,
                      child: NetworkPicture(line.product.mainPicture),
                    ),
                    title: Text(line.product.title),
                    subtitle: Text(
                      [
                        '${line.quantity} dona',
                        for (final p in line.properties.entries)
                          '${p.key}: ${p.value}',
                      ].join(' • '),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
