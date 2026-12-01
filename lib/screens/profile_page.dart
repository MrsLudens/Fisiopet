import 'package:material_ui/material_ui.dart';

import '../data/app_scope.dart';
import '../widgets/app_ui.dart';
import '../widgets/page_background.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();

  bool _loaded = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;

    final store = AppScope.of(context);
    _name.text = store.name;
    _phone.text = store.phone;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;

    final store = AppScope.of(context);
    setState(() => _busy = true);

    try {
      await store.saveProfile(
        _name.text.trim(),
        _phone.text.trim(),
      );

      if (mounted) {
        notice(context, 'Perfil atualizado.');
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

  Future<void> _logout() async {
    final store = AppScope.of(context);

    try {
      await store.logout();

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login-select',
          (_) => false,
        );
      }
    } catch (error) {
      if (mounted) {
        notice(context, errorMessage(error));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);

    return AppPage(
      title: 'Perfil do tutor',
      selected: 3,
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          children: [
            Container(
              height: 121,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                gradient: petGradient,
                borderRadius: BorderRadius.circular(28),
              ),
              child: CircleAvatar(
                radius: 48,
                backgroundColor: const Color(0xFF7162FF),
                child: Text(
                  store.name.isEmpty
                      ? 'T'
                      : store.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 88),
            ProfileField(
              child: TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                ),
                validator: requiredText,
              ),
            ),
            const SizedBox(height: 16),
            ProfileField(
              child: TextFormField(
                initialValue: store.email,
                readOnly: true,
                decoration: const InputDecoration(
                  labelText: 'E-mail',
                ),
              ),
            ),
            const SizedBox(height: 16),
            ProfileField(
              child: TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Telefone (opcional)',
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: Text(
                _busy ? 'Salvando…' : 'Salvar perfil',
              ),
            ),
            const SectionTitle('Sobre seus dados'),
            Text(
              store.demo
                  ? 'Você está usando um perfil de demonstração. '
                      'Os dados ficam neste navegador ou dispositivo '
                      'e podem ser apagados ao limpar os dados '
                      'do aplicativo.'
                  : 'Seus dados estão vinculados à sua conta Firebase. '
                      'As gravações requerem conexão. Evite editar '
                      'o mesmo perfil simultaneamente em '
                      'dispositivos diferentes.',
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              icon: const Icon(Icons.logout),
              label: const Text('Sair'),
              onPressed:
                  store.writing || _busy ? null : _logout,
            ),
          ],
        ),
      ),
    );
  }
}