import 'package:flutter/material.dart';
import 'package:flutter_application_1/feature/delivery/api/delivery_addresses_service.dart';
import 'package:flutter_application_1/feature/delivery/data/models/delivery_address_response.dart';
import 'package:flutter_application_1/feature/delivery/presentation/edit_delivery_address_screen.dart';

class DeliveryAddressesScreen extends StatefulWidget {
  const DeliveryAddressesScreen({super.key});

  static const routeName = '/delivery-addresses';

  @override
  State<DeliveryAddressesScreen> createState() => _DeliveryAddressesScreenState();
}

class _DeliveryAddressesScreenState extends State<DeliveryAddressesScreen> {
  final _service = DeliveryAddressesService();
  List<DeliveryAddressResponse> _items = const [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    final list = await _service.getAll();
    if (!mounted) return;
    if (list == null) {
      setState(() {
        _loading = false;
        _failed = true;
      });
      return;
    }
    setState(() {
      _items = list;
      _loading = false;
      _failed = false;
    });
  }

  Future<void> _openEdit(DeliveryAddressResponse? existing) async {
    final ok = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditDeliveryAddressScreen(existing: existing),
      ),
    );
    if (ok == true && mounted) _load();
  }

  Future<void> _setDefault(DeliveryAddressResponse a) async {
    if (a.isDefault) return;
    final r = await _service.update(id: a.id, isDefault: true);
    if (!mounted) return;
    if (r.ok) {
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(r.error ?? 'Не удалось обновить')),
      );
    }
  }

  Future<void> _confirmDelete(DeliveryAddressResponse a) async {
    final go = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить адрес?'),
        content: Text(a.line),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Удалить')),
        ],
      ),
    );
    if (go != true || !mounted) return;
    final r = await _service.delete(a.id);
    if (!mounted) return;
    if (r.ok) {
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(r.error ?? 'Не удалось удалить')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFFFF7A2D),
        elevation: 0,
        title: const Text(
          'Адреса доставки',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w700),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEdit(null),
        backgroundColor: const Color(0xFFFF7A2D),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF7A2D)))
          : _failed
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Не удалось загрузить адреса', style: TextStyle(color: Colors.black54)),
                      TextButton(onPressed: _load, child: const Text('Повторить')),
                    ],
                  ),
                )
              : RefreshIndicator(
                  color: const Color(0xFFFF7A2D),
                  onRefresh: _load,
                  child: _items.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: const [
                            SizedBox(height: 120),
                            Center(
                              child: Text(
                                'Нет сохранённых адресов',
                                style: TextStyle(fontSize: 16, color: Colors.black54),
                              ),
                            ),
                          ],
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
                          itemCount: _items.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, i) {
                            final a = _items[i];
                            return Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            a.label.isEmpty ? 'Без названия' : a.label,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w800,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                        if (a.isDefault)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFFF2EB),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: const Text(
                                              'По умолчанию',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFFFF7A2D),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(a.line, style: const TextStyle(fontSize: 14, height: 1.35)),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        TextButton(
                                          onPressed: () => _openEdit(a),
                                          child: const Text('Изменить'),
                                        ),
                                        if (!a.isDefault)
                                          TextButton(
                                            onPressed: () => _setDefault(a),
                                            child: const Text('Сделать основным'),
                                          ),
                                        const Spacer(),
                                        IconButton(
                                          onPressed: () => _confirmDelete(a),
                                          icon: const Icon(Icons.delete_outline, color: Colors.black45),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
    );
  }
}
