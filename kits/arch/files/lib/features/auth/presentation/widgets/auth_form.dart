import 'package:flutter/material.dart';

import '../../../../core/network/api_config.dart';

/// Tela de login sem gerência de estado: recebe o estado e avisa o envio.
/// A página da gerência escolhida liga isto ao controller/store.
class AuthForm extends StatefulWidget {
  const AuthForm({
    super.key,
    required this.loading,
    required this.error,
    required this.onSubmit,
  });

  final bool loading;
  final String? error;
  final void Function(String email, String password) onSubmit;

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.loading) return;
    widget.onSubmit(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Entrar', style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 24),
                  TextField(
                    key: const Key('auth.email'),
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'E-mail'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('auth.password'),
                    controller: _password,
                    obscureText: true,
                    onSubmitted: (_) => _submit(),
                    decoration: const InputDecoration(labelText: 'Senha'),
                  ),
                  if (widget.error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      widget.error!,
                      key: const Key('auth.error'),
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('auth.submit'),
                    onPressed: widget.loading ? null : _submit,
                    child: widget.loading
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Entrar'),
                  ),
                  if (ApiConfig.useFake) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Sem API_URL: qualquer e-mail com senha de 4 ou mais '
                      'caracteres entra.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
