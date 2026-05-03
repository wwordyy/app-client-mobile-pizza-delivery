import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/config/input_limits.dart';
import 'package:flutter_application_1/core/storage/review_purchase_storage.dart';
import 'package:flutter_application_1/core/widgets/app_drawer.dart';
import 'package:flutter_application_1/core/widgets/pizzeria_logo.dart';
import 'package:flutter_application_1/feature/cart/cart_store.dart';
import 'package:flutter_application_1/feature/home/presentation/homeScreen.dart';
import 'package:flutter_application_1/feature/checkout/presentation/add_card_screen.dart';
import 'package:flutter_application_1/feature/delivery/api/delivery_addresses_service.dart';
import 'package:flutter_application_1/feature/delivery/data/models/delivery_address_response.dart';
import 'package:flutter_application_1/feature/orders/api/orders_service.dart';

const int kPaymentMethodCardId = 1;
const int kPaymentMethodCashId = 2;

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  static const routeName = '/checkout';

  @override
  
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _addressController = TextEditingController();
  final _commentController = TextEditingController();
  final _dateDisplayController = TextEditingController();
  final _ordersService = OrdersService();
  final _addressesService = DeliveryAddressesService();

  DateTime? _deliveryDate;
  int _paymentMethodId = kPaymentMethodCashId;
  bool _submitting = false;

  static const _greyFill = Color(0xFFD9D9D9);
  static const _fieldTextStyle = TextStyle(
    color: Colors.black,
    fontSize: 16,
    height: 1.25,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (CartStore.instance.items.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Корзина пуста')),
        );
        Navigator.of(context).pop();
        return;
      }
      _prefillAddress();
    });
  }

  Future<void> _prefillAddress() async {
    final list = await _addressesService.getAll();
    if (!mounted || list == null || list.isEmpty) return;
    final defaults = list.where((a) => a.isDefault);
    final DeliveryAddressResponse pick =
        defaults.isNotEmpty ? defaults.first : list.first;
    if (pick.line.trim().isNotEmpty && _addressController.text.trim().isEmpty) {
      setState(() => _addressController.text = pick.line);
    }
  }

  @override
  void dispose() {
    _addressController.dispose();
    _commentController.dispose();
    _dateDisplayController.dispose();
    super.dispose();
  }

  String _formatSum(double v) => v.round().toString();

  String _deliveryDateLabel() {
    if (_deliveryDate == null) return '';
    final d = _deliveryDate!;
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
  }

  String _deliveryDateApi() {
    if (_deliveryDate == null) return '';
    final d = _deliveryDate!;
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _deliveryDate ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _deliveryDate = DateTime(picked.year, picked.month, picked.day);
        _dateDisplayController.text = _deliveryDateLabel();
      });
    }
  }

  String? _dateValidator(_) {
    if (_deliveryDate == null) return 'Выберите дату доставки';
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final d = DateTime(_deliveryDate!.year, _deliveryDate!.month, _deliveryDate!.day);
    if (d.isBefore(today)) return 'Дата не раньше сегодня';
    return null;
  }

  String? _addressValidator(String? v) {
    if ((v ?? '').trim().isEmpty) return 'Укажите адрес доставки';
    return null;
  }

  Future<void> _onPaymentChanged(int? v) async {
    if (v == null) return;
    setState(() => _paymentMethodId = v);
    if (v == kPaymentMethodCardId) {
      final ok = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const AddCardScreen()),
      );
      if (!mounted || ok == true) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Для оплаты картой заполните все поля карты')),
      );
    }
  }

  InputDecoration _greyField(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF424242), fontSize: 16),
      filled: true,
      fillColor: _greyFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
      errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_paymentMethodId == kPaymentMethodCardId) {
      final ok = await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const AddCardScreen()),
      );
      if (!mounted) return;
      if (ok != true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Заполните данные карты для оплаты')),
        );
        return;
      }
    }
    setState(() => _submitting = true);
    final result = await _ordersService.create(
      deliveryDate: _deliveryDateApi(),
      addresses: _addressController.text.trim(),
      paymentMethodId: _paymentMethodId,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (result.ok) {
      final purchasedIds =
          CartStore.instance.items.map((e) => e.productId).toSet();
      await ReviewPurchaseStorage.instance.addPurchasedProductIds(purchasedIds);
      await CartStore.instance.refresh();
      // Комментарий не входит в CreateOrderInput на бэке — только локально в форме.
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заказ оформлен')),
      );
      Navigator.of(context).pushNamedAndRemoveUntil(
        HomeScreen.routeName,
        (route) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Не удалось оформить заказ')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = CartStore.instance.totalRub;

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: const AppDrawer(),
      body: SafeArea(
        child: Builder(
          builder: (scaffoldContext) => Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const PizzeriaLogo(fontSize: 22),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Scaffold.of(scaffoldContext).openDrawer(),
                        icon: const Icon(Icons.menu, color: Color(0xFFFF7A2D), size: 28),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Заказ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Сумма заказа:',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_formatSum(total)} Р',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 28),
                  TextFormField(
                    readOnly: true,
                    onTap: _pickDate,
                    controller: _dateDisplayController,
                    maxLength: InputLimits.deliveryDateDisplay,
                    decoration: _greyField('Дата доставки').copyWith(counterText: ''),
                    style: _fieldTextStyle,
                    cursorColor: Colors.black,
                    validator: _dateValidator,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _addressController,
                    maxLines: 2,
                    maxLength: InputLimits.orderAddress,
                    decoration: _greyField('Адрес доставки').copyWith(counterText: ''),
                    style: _fieldTextStyle,
                    cursorColor: Colors.black,
                    validator: _addressValidator,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _paymentMethodId,
                    isExpanded: true,
                    decoration: _greyField('Способ оплаты'),
                    dropdownColor: const Color(0xFFEEEEEE),
                    style: _fieldTextStyle,
                    iconEnabledColor: Colors.black87,
                    selectedItemBuilder: (context) => [
                      Text('Наличные', style: _fieldTextStyle),
                      Text('Банковская карта', style: _fieldTextStyle),
                    ],
                    items: [
                      DropdownMenuItem(
                        value: kPaymentMethodCashId,
                        child: Text('Наличные', style: _fieldTextStyle),
                      ),
                      DropdownMenuItem(
                        value: kPaymentMethodCardId,
                        child: Text('Банковская карта', style: _fieldTextStyle),
                      ),
                    ],
                    onChanged: _submitting ? null : _onPaymentChanged,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _commentController,
                    maxLines: 3,
                    maxLength: InputLimits.orderComment,
                    decoration: _greyField('Комментарий к заказу (необязательно)').copyWith(counterText: ''),
                    style: _fieldTextStyle,
                    cursorColor: Colors.black,
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _submitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD9D9D9),
                        foregroundColor: const Color(0xFF424242),
                        disabledBackgroundColor: const Color(0xFFE0E0E0),
                        shape: const StadiumBorder(),
                        elevation: 0,
                      ),
                      child: _submitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Заказать', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
