import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_colors.dart';

class StrictPinScreen extends StatefulWidget {
  const StrictPinScreen({super.key});

  @override
  State<StrictPinScreen> createState() => _StrictPinScreenState();
}

class _StrictPinScreenState extends State<StrictPinScreen> {
  final _pinController = TextEditingController();
  final _confirmPinController = TextEditingController();
  bool _hasPin = false;
  bool _showForm = false;

  @override
  void initState() {
    super.initState();
    _loadPin();
  }

  Future<void> _loadPin() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _hasPin = prefs.getString('strict_pin') != null;
    });
  }

  Future<void> _savePin() async {
    if (_pinController.text.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN must be at least 4 digits')));
      return;
    }
    if (_pinController.text != _confirmPinController.text) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PINs do not match')));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('strict_pin', _pinController.text);
    setState(() { _hasPin = true; _showForm = false; });
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN set successfully'), backgroundColor: AppColors.success));
  }

  Future<void> _removePin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('strict_pin');
    setState(() => _hasPin = false);
  }

  @override
  void dispose() { _pinController.dispose(); _confirmPinController.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Strict Mode PIN')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Set a PIN to prevent disabling strict mode during focus sessions.', style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            if (_hasPin && !_showForm) ...[
              const Icon(Icons.lock_rounded, color: AppColors.success, size: 48),
              const SizedBox(height: 12),
              const Text('PIN is set', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.success)),
              const SizedBox(height: 24),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => setState(() => _showForm = true), child: const Text('Change PIN'))),
                const SizedBox(width: 12),
                Expanded(child: OutlinedButton(onPressed: _removePin, style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.error)), child: const Text('Remove PIN', style: TextStyle(color: AppColors.error)))),
              ]),
            ] else ...[
              TextFormField(controller: _pinController, keyboardType: TextInputType.number, obscureText: true, maxLength: 6, decoration: const InputDecoration(labelText: 'Enter PIN', prefixIcon: Icon(Icons.pin_rounded))),
              const SizedBox(height: 12),
              TextFormField(controller: _confirmPinController, keyboardType: TextInputType.number, obscureText: true, maxLength: 6, decoration: const InputDecoration(labelText: 'Confirm PIN', prefixIcon: Icon(Icons.pin_rounded))),
              const SizedBox(height: 24),
              SizedBox(width: double.infinity, height: 48, child: ElevatedButton(onPressed: _savePin, child: const Text('Save PIN'))),
            ],
          ],
        ),
      ),
    );
  }
}
