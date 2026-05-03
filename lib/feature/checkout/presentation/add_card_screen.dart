import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/core/config/input_limits.dart';
import 'package:flutter_application_1/core/utils/card_validators.dart';

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _holderController = TextEditingController();
  final _cvcController = TextEditingController();

  @override
  void dispose() {
    _numberController.dispose();
    _expiryController.dispose();
    _holderController.dispose();
    _cvcController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // API сохранения карты не указан — данные проверены по требованиям 4.1.15.
    Navigator.of(context).pop(true);
  }

  InputDecoration _field(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF757575)),
      errorStyle: const TextStyle(color: Color(0xFFB00020)),
      filled: true,
      fillColor: const Color(0xFFD9D9D9),
      alignLabelWithHint: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFFFF7A2D),
        elevation: 0,
        title: const Text(
          'Добавление карты',
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            children: [
              TextFormField(
                controller: _numberController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(InputLimits.cardNumberDigits),
                  _CardNumberInputFormatter(),
                ],
                decoration: _field('Номер карты').copyWith(counterText: ''),
                style: const TextStyle(color: Color(0xFF212121)),
                validator: CardValidators.cardNumber,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _expiryController,
                keyboardType: TextInputType.number,
                maxLength: InputLimits.cardExpiryMmYy,
                inputFormatters: [
                  LengthLimitingTextInputFormatter(InputLimits.cardExpiryMmYy),
                  _MmYyInputFormatter(),
                ],
                decoration: _field('MM/YY').copyWith(counterText: ''),
                style: const TextStyle(color: Color(0xFF212121)),
                validator: CardValidators.expiryMmYy,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _holderController,
                textCapitalization: TextCapitalization.characters,
                maxLength: InputLimits.cardHolder,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Zа-яА-ЯёЁ\s]')),
                  LengthLimitingTextInputFormatter(InputLimits.cardHolder),
                ],
                decoration: _field('Имя на карте').copyWith(counterText: ''),
                style: const TextStyle(color: Color(0xFF212121)),
                validator: CardValidators.cardHolder,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _cvcController,
                keyboardType: TextInputType.number,
                obscureText: false,
                maxLength: InputLimits.cardCvc,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(InputLimits.cardCvc),
                ],
                decoration: _field('CVC/CVV').copyWith(counterText: ''),
                style: const TextStyle(color: Color(0xFF212121)),
                validator: CardValidators.cvc,
              ),
              const SizedBox(height: 28),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD9D9D9),
                    foregroundColor: const Color(0xFF424242),
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: const Text('Добавить карту', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MmYyInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final d = newValue.text.replaceAll(RegExp(r'\D'), '');
    var t = d;
    if (t.length > 4) t = t.substring(0, 4);
    final buf = StringBuffer();
    for (var i = 0; i < t.length; i++) {
      if (i == 2) buf.write('/');
      buf.write(t[i]);
    }
    final s = buf.toString();
    return TextEditingValue(
      text: s,
      selection: TextSelection.collapsed(offset: s.length),
    );
  }
}

class _CardNumberInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    var clipped = digits;
    if (clipped.length > InputLimits.cardNumberDigits) {
      clipped = clipped.substring(0, InputLimits.cardNumberDigits);
    }

    final parts = <String>[];
    for (var i = 0; i < clipped.length; i += 4) {
      final end = (i + 4 < clipped.length) ? i + 4 : clipped.length;
      parts.add(clipped.substring(i, end));
    }
    final formatted = parts.join(' ');
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
