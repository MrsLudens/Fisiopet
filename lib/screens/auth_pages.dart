import 'package:material_ui/material_ui.dart';

import '../data/app_scope.dart';
import '../widgets/app_ui.dart';
import '../widgets/page_background.dart';

class AuthPage extends StatefulWidget {
  final bool register;
  final bool reset;

  const AuthPage({
    super.key,
    this.register = false,
    this.reset = false,
  });

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _hide = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;

    final store = AppScope.of(context);
    setState(() => _busy = true);

    try {
      if (widget.reset) {
        await store.resetPassword(_email.text.trim());

        if (mounted) {
          notice(
            context,
            'Se houver uma conta, você receberá '
            'as instruções por e-mail.',
          );
        }
      } else {
        if (widget.register) {
          await store.register(
            _name.text.trim(),
            _email.text.trim(),
            _password.text,
          );
        } else {
          await store.login(
            _email.text.trim(),
            _password.text,
          );
        }

        if (mounted) {
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/home',
            (_) => false,
          );
        }
      }
    } catch (error) {
      if (mounted) {
        notice(context, errorMessage(error));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _demo() async {
    final store = AppScope.of(context);
    setState(() => _busy = true);

    try {
      await store.enterDemo();

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/home',
          (_) => false,
        );
      }
    } catch (error) {
      if (mounted) {
        notice(context, errorMessage(error));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final demoRegister =
        widget.register && !store.cloudEnabled;

    final title = widget.reset
        ? 'Recuperar senha'
        : widget.register
            ? demoRegister
                ? 'Criar perfil de teste'
                : 'Criar cadastro tutor'
            : 'Login';

    return PageBackground(
      login: true,
      register: widget.register,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 56),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 138),
              const Center(child: Brand(size: 225)),
              SizedBox(height: widget.register ? 28 : 76),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              if (!store.cloudEnabled)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Firebase ainda não configurado. Explore a '
                    'demonstração com dados locais; ela não '
                    'cria uma conta real.',
                    textAlign: TextAlign.center,
                  ),
                ),
              const SizedBox(height: 20),
              if (widget.register) ...[
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Nome do tutor',
                  ),
                  validator: requiredText,
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                ),
                validator: emailValidator,
              ),
              if (!widget.reset && !demoRegister) ...[
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password,
                  obscureText: _hide,
                  autofillHints: [
                    widget.register
                        ? AutofillHints.newPassword
                        : AutofillHints.password,
                  ],
                  decoration: InputDecoration(
                    labelText: 'Senha',
                    suffixIcon: IconButton(
                      tooltip: _hide
                          ? 'Mostrar senha'
                          : 'Ocultar senha',
                      onPressed: () {
                        setState(() => _hide = !_hide);
                      },
                      icon: Icon(
                        _hide
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                  onFieldSubmitted: (_) => _submit(),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Informe a senha.';
                    }

                    if (widget.register && value.length < 6) {
                      return 'Use pelo menos 6 caracteres.';
                    }

                    return null;
                  },
                ),
                if (widget.register) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirmar senha',
                    ),
                    validator: (value) {
                      return value != _password.text
                          ? 'As senhas não conferem.'
                          : null;
                    },
                  ),
                ],
              ],
              if (!widget.register && !widget.reset)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/recuperar-senha',
                      );
                    },
                    child: const Text('Esqueceu a senha?'),
                  ),
                ),
              SizedBox(height: widget.register ? 24 : 15),
              FilledButton(
                onPressed: _busy ? null : _submit,
                style: FilledButton.styleFrom(
                  backgroundColor:
                      widget.register ? blue : purple,
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  _busy
                      ? 'Aguarde…'
                      : widget.register
                          ? 'Registrar-se'
                          : title,
                ),
              ),
              if (!widget.register && !widget.reset) ...[
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/cadastro');
                  },
                  child: const Text(
                    'Não tem conta? Registre-se agora',
                  ),
                ),
              ],
              const SizedBox(height: 70),
            ],
          ),
        ),
      ),
    );
  }
}