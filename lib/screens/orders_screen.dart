import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/formatters.dart';
import '../models/order.dart';
import '../services/order_service.dart';
import '../widgets/common.dart';
import 'checkout_screen.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buyurtmalarim')),
      body: AsyncView<List<OrderSummary>>(
        load: () => context.read<OrderService>().orders(),
        builder: (context, orders, reload) {
          if (orders.isEmpty) {
            return MessageView(
              icon: Icons.receipt_long,
              message: 'Hali buyurtma yo\'q',
              actionLabel: 'Yangilash',
              onAction: reload,
            );
          }
          return ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: orders.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final order = orders[i];
              return ListTile(
                leading: const Icon(Icons.receipt_long),
                title: Text('Buyurtma #${order.id}'),
                subtitle: Text(
                  '${formatDate(order.dateTime)}\n'
                  '${paymentTypes[order.paymentType] ?? order.paymentType}',
                ),
                isThreeLine: true,
                trailing: Text(formatPrice(order.payingAmount)),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => OrderDetailScreen(orderId: order.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
