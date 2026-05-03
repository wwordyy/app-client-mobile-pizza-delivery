import 'package:flutter/material.dart';
import 'package:flutter_application_1/feature/orders/api/orders_service.dart';
import 'package:flutter_application_1/feature/orders/data/models/order_response.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});

  final int orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final _service = OrdersService();

  static String _formatDate(DateTime? d) {
    if (d == null) return '—';
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day.$month.${d.year} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
  }

  static String _formatPrice(double v) {
    if (v % 1 == 0) return v.toInt().toString();
    return v.toStringAsFixed(2).replaceAll('.', ',');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFFFF7A2D),
        elevation: 0,
        title: Text(
          'Заказ №${widget.orderId}',
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w700),
        ),
      ),
      body: FutureBuilder<OrderResponse?>(
        future: _service.getById(widget.orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFFF7A2D)));
          }
          final o = snapshot.data;
          if (o == null) {
            return const Center(child: Text('Заказ не найден', style: TextStyle(color: Colors.black54)));
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DetailRow(label: 'Статус', value: o.statusOrder.isEmpty ? '—' : o.statusOrder),
                _DetailRow(label: 'Сумма', value: '${_formatPrice(o.sumOrder)} ₽'),
                _DetailRow(label: 'Создан', value: _formatDate(o.displayCreatedAt)),
                _DetailRow(
                  label: 'Доставка',
                  value: o.deliveryDate != null ? _formatDate(o.deliveryDate) : 'Не назначена',
                ),
                if (o.addresses.trim().isNotEmpty)
                  _DetailRow(label: 'Адрес', value: o.addresses),
                if (o.paymentMethod.trim().isNotEmpty)
                  _DetailRow(label: 'Оплата', value: o.paymentMethod),
                if (o.items != null && o.items!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const Text(
                    'Состав заказа',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  ...o.items!.map((row) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        row.entries.map((e) => '${e.key}: ${e.value}').join(', '),
                        style: const TextStyle(fontSize: 14, color: Colors.black87),
                      ),
                    );
                  }),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: const TextStyle(color: Colors.black54, fontSize: 14)),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          ),
        ],
      ),
    );
  }
}
