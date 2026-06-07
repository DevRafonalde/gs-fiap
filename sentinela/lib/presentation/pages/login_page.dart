import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../providers/auth_provider.dart';

/// Login e cadastro (i18n). O cadastro publico cria apenas cidadaos; contas
/// de Defesa Civil sao provisionadas internamente e usadas apenas no login.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isRegister = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final ok = _isRegister
        ? await auth.register(
            name: _name.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
          )
        : await auth.login(_email.text.trim(), _password.text);
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).maybePop();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error ?? 'Erro')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(
          title: Text(_isRegister ? s.t('create_account') : s.t('sign_in'))),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [AppColors.primary, AppColors.primary2]),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(LucideIcons.flame,
                        color: Colors.white, size: 32),
                  ),
                ),
                const SizedBox(height: 12),
                const Center(
                  child: Text('Sentinela',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 28),
                if (_isRegister) ...[
                  TextFormField(
                    controller: _name,
                    decoration: InputDecoration(
                      labelText: s.t('name'),
                      prefixIcon: const Icon(LucideIcons.user),
                      border: const OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? '—' : null,
                  ),
                  const SizedBox(height: 14),
                ],
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: s.t('email'),
                    prefixIcon: const Icon(LucideIcons.mail),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || !v.contains('@')) ? '—' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: s.t('password'),
                    prefixIcon: const Icon(LucideIcons.lock),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) =>
                      (v == null || v.length < 6) ? '— (min. 6)' : null,
                ),
                if (_isRegister) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(LucideIcons.info,
                          size: 14, color: Theme.of(context).hintColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.t('register_citizen_note'),
                          style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context).hintColor),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: auth.busy ? null : _submit,
                  child: auth.busy
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isRegister ? s.t('create_account') : s.t('sign_in')),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () => setState(() => _isRegister = !_isRegister),
                  child: Text(
                      _isRegister ? s.t('have_account') : s.t('create_account')),
                ),
                const SizedBox(height: 8),
                Text(
                  'Demo: cidadao@sentinela.app · defesa@sentinela.app · sentinela123',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 11, color: Theme.of(context).hintColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
