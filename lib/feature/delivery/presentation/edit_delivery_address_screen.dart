import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/config/input_limits.dart';
import 'package:flutter_application_1/feature/delivery/api/delivery_addresses_service.dart';
import 'package:flutter_application_1/feature/delivery/data/models/delivery_address_response.dart';

class EditDeliveryAddressScreen extends StatefulWidget {
  const EditDeliveryAddressScreen({super.key, this.existing});

  /// `null` — создание нового адреса.
  final DeliveryAddressResponse? existing;

  @override
  State<EditDeliveryAddressScreen> createState() => _EditDeliveryAddressScreenState();
}

class _EditDeliveryAddressScreenState extends State<EditDeliveryAddressScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final _lineController = TextEditingController();
  final _service = DeliveryAddressesService();
  bool _isDefault = false;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _labelController.text = e.label;
      _lineController.text = e.line;
      _isDefault = e.isDefault;
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
    _lineController.dispose();
    super.dispose();
  }

  String? _lineValidator(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return 'Укажите адрес';
    return null;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final label = _labelController.text.trim();
    final line = _lineController.text.trim();

    late final ({bool ok, String? error}) result;
    if (_isEdit) {
      final id = widget.existing!.id;
      result = await _service.update(
        id: id,
        label: label,
        line: line,
        isDefault: _isDefault,
      );
    } else {
      result = await _service.create(
        label: label,
        line: line,
        isDefault: _isDefault,
      );
    }

    if (!mounted) return;
    setState(() => _saving = false);
    if (result.ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.error ?? 'Ошибка')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFFFF7A2D),
        elevation: 0,
        title: Text(
          _isEdit ? 'Адрес' : 'Новый адрес',
          style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                controller: _labelController,
                maxLength: InputLimits.deliveryLabel,
                decoration: _decoration('Подпись (например, Дом)').copyWith(counterText: ''),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _lineController,
                maxLength: InputLimits.deliveryLine,
                decoration: _decoration('Адрес одной строкой').copyWith(counterText: ''),
                maxLines: 3,
                validator: _lineValidator,
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Адрес по умолчанию'),
                value: _isDefault,
                activeTrackColor: const Color(0xFFFFCCBC),
                thumbColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return const Color(0xFFFF7A2D);
                  }
                  return null;
                }),
                onChanged: (v) => setState(() => _isDefault = v),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF7A2D),
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                    elevation: 0,
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Text(_isEdit ? 'Сохранить' : 'Добавить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: const Color(0xFFF2F2F2),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: BorderSide.none,
      ),
    );
  }
}
