import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../services/auth_service.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  String _aimag = aimags.first;
  bool _register = false;
  bool _busy = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_register) {
        await AuthService.register(
          email: _email.text,
          password: _password.text,
          name: _name.text,
          phone: _phone.text,
          aimag: _aimag,
        );
      } else {
        await AuthService.login(_email.text, _password.text);
      }
    } catch (e) {
      if (mounted) setState(() => _error = AuthService.errorText(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _error = 'Эхлээд имэйл хаягаа оруулна уу.');
      return;
    }
    try {
      await AuthService.resetPassword(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Нууц үг сэргээх имэйл илгээлээ.')),
      );
    } catch (e) {
      if (mounted) setState(() => _error = AuthService.errorText(e));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.pets, size: 56, color: kPrimary),
                    const SizedBox(height: 8),
                    Text(
                      'HurdanVet',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _register ? 'Шинэ бүртгэл үүсгэх' : 'Нэвтрэх',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    if (_register) ...[
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(labelText: 'Нэр'),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Нэрээ оруулна уу' : null,
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(labelText: 'Утас'),
                        validator: (v) => (v == null || v.trim().length < 8)
                            ? 'Утасны дугаараа оруулна уу'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _aimag,
                        decoration: const InputDecoration(labelText: 'Аймаг / хот'),
                        items: [
                          for (final a in aimags)
                            DropdownMenuItem(value: a, child: Text(a)),
                        ],
                        onChanged: (v) => setState(() => _aimag = v ?? _aimag),
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Имэйл'),
                      validator: (v) => (v == null || !v.contains('@'))
                          ? 'Зөв имэйл оруулна уу'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: _hide,
                      decoration: InputDecoration(
                        labelText: 'Нууц үг',
                        suffixIcon: IconButton(
                          icon: Icon(_hide ? Icons.visibility : Icons.visibility_off),
                          onPressed: () => setState(() => _hide = !_hide),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Хамгийн багадаа 6 тэмдэгт'
                          : null,
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_register ? 'Бүртгүүлэх' : 'Нэвтрэх'),
                    ),
                    if (!_register)
                      TextButton(
                        onPressed: _busy ? null : _reset,
                        child: const Text('Нууц үгээ мартсан уу?'),
                      ),
                    TextButton(
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                                _register = !_register;
                                _error = null;
                              }),
                      child: Text(_register
                          ? 'Бүртгэлтэй юу? Нэвтрэх'
                          : 'Шинэ бүртгэл үүсгэх'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
