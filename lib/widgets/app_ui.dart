import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/app_scope.dart';
import 'page_background.dart';

const ink = Color(0xFF344359);
const accent = Color(0xFF7653AD);


String dateLabel(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/'
    '${date.month.toString().padLeft(2, '0')}/${date.year}';

String timeLabel(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:'
    '${date.minute.toString().padLeft(2, '0')}';

String? requiredText(String? value) {
  return value == null || value.trim().isEmpty
      ? 'Preencha este campo.'
      : null;
}

String? emailValidator(String? value) {
  if (value == null ||
      !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$')
          .hasMatch(value.trim())) {
    return 'Informe um e-mail válido.';
  }

  return null;
}

String errorMessage(Object error) {
  if (error is FirebaseAuthException) {
    return switch (error.code) {
      'email-already-in-use' =>
        'Este e-mail já tem uma conta. Tente entrar.',
      'weak-password' =>
        'Escolha uma senha com pelo menos 6 caracteres.',
      'invalid-email' => 'Informe um e-mail válido.',
      'network-request-failed' =>
        'Confira sua conexão e tente novamente.',
      'too-many-requests' =>
        'Muitas tentativas. Aguarde e tente novamente.',
      'operation-not-allowed' =>
        'Ative o acesso por e-mail e senha no Firebase.',
      _ =>
        'Não foi possível entrar. Confira os dados '
            'e a configuração do Firebase.',
    };
  }

  if (error is StateError) {
    return error.message.toString();
  }

  return 'Não foi possível salvar ou carregar. '
      'Confira a conexão e tente novamente.';
}

void notice(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(text)),
  );
}

Future<void> mutate(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } catch (error) {
    if (context.mounted) {
      notice(context, errorMessage(error));
    }
  }
}

Future<bool> confirm(
  BuildContext context,
  String title,
  String text,
) async {
  return await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirmar'),
            ),
          ],
        ),
      ) ??
      false;
}

class AppPage extends StatelessWidget {
  final String title;
  final Widget child;
  final int selected;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const AppPage({
    super.key,
    required this.title,
    required this.child,
    this.selected = 0,
    this.actions,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final route = ModalRoute.of(context)?.settings.name ?? '/home';

    const routes = [
      '/home',
      '/dicas',
      '/exercicios',
      '/pets',
      '/progresso',
      '/perfil',
    ];

    const assets = [
      'home',
      'tips',
      'exercise',
      'heart',
      'calendar',
      'users',
    ];

    const labels = [
      'Início',
      'Dicas',
      'Exercícios',
      'Pets',
      'Progresso',
      'Perfil',
    ];

    final navIndex = route.contains('dica')
        ? 1
        : route.contains('exercicio') || route.contains('sessao')
            ? 2
            : route.contains('pet')
                ? 3
                : route.contains('agenda') ||
                        route.contains('compromisso') ||
                        route.contains('progresso')
                    ? 4
                    : route.contains('perfil')
                        ? 5
                        : 0;

    final home = route == '/home';
    final profile = route == '/perfil';

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                SizedBox(
                  height:
                      MediaQuery.sizeOf(context).width.clamp(0, 440) *
                          145 /
                          440,
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: 440,
                      height: 145,
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: DesignWaves(
                              compact: true,
                              purpleHeader:
                                  !home && route != '/progresso',
                            ),
                          ),
                          Positioned(
                            top: 28,
                            left: 4,
                            child: IconButton(
                              tooltip: 'Perfil do tutor',
                              onPressed: () {
                                Navigator.pushNamed(
                                  context,
                                  '/perfil',
                                );
                              },
                              icon: const DesignAsset(
                                'user',
                                width: 24,
                                height: 24,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 42,
                            left: 52,
                            width: 125,
                            child: Text(
                              'Olá, ${store.name.isEmpty ? 'Tutor' : store.name.split(' ').first}!\n'
                              'Como está seu pet hoje?',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const Positioned(
                            top: 58,
                            left: 171,
                            child: Brand(size: 97),
                          ),
                          Positioned(
                            top: 28,
                            right: 4,
                            child: TextButton.icon(
                              onPressed: store.writing
                                  ? null
                                  : () async {
                                      try {
                                        await store.logout();

                                        if (context.mounted) {
                                          Navigator
                                              .pushNamedAndRemoveUntil(
                                            context,
                                            '/login-select',
                                            (_) => false,
                                          );
                                        }
                                      } catch (error) {
                                        if (context.mounted) {
                                          notice(
                                            context,
                                            errorMessage(error),
                                          );
                                        }
                                      }
                                    },
                              icon: const DesignAsset(
                                'logout',
                                width: 20,
                                height: 21,
                              ),
                              label: const Text(
                                'Sair',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (store.demo)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 4),
                    child: Text(
                      'Demonstração • dados neste dispositivo',
                      style: TextStyle(
                        fontSize: 10,
                        color: accent,
                      ),
                    ),
                  ),
                if (store.writing)
                  const LinearProgressIndicator(minHeight: 2),
                if (!home && !profile)
                  Padding(
                    padding:
                        const EdgeInsets.fromLTRB(24, 0, 24, 12),
                    child: Container(
                      constraints:
                          const BoxConstraints(minHeight: 67),
                      decoration: BoxDecoration(
                        gradient: route == '/progresso'
                            ? null
                            : petGradient,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          if (Navigator.canPop(context))
                            const BackButton(color: accent),
                          Expanded(
                            child: Text(
                              title,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Nunito Sans',
                                fontSize:
                                    route == '/progresso' ? 32 : 24,
                                fontWeight: FontWeight.bold,
                                color: ink,
                              ),
                            ),
                          ),
                          ...?actions,
                        ],
                      ),
                    ),
                  ),
                Expanded(
                  child: Material(
                    color: Colors.white,
                    child: child,
                  ),
                ),
                if (floatingActionButton != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: floatingActionButton,
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                  child: Container(
                    height: 80,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFDCD0ED),
                          Color(0xFFD2E8F4),
                        ],
                      ),
                      border: Border.all(
                        color: const Color(0xFFAC83F5),
                      ),
                      borderRadius: BorderRadius.circular(45),
                    ),
                    child: Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceEvenly,
                      children: List.generate(
                        routes.length,
                        (index) => IconButton(
                          tooltip: labels[index],
                          style: IconButton.styleFrom(
                            backgroundColor: index == navIndex
                                ? const Color(0xFFA77ED7)
                                : Colors.transparent,
                          ),
                          onPressed: () {
                            Navigator.pushNamedAndRemoveUntil(
                              context,
                              routes[index],
                              (_) => false,
                            );
                          },
                          icon: DesignAsset(
                            assets[index],
                            width: 24,
                            height: 24,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;

  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: ink,
        ),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final String title;
  final String description;
  final String? button;
  final VoidCallback? onPressed;

  const EmptyState({
    super.key,
    required this.title,
    required this.description,
    this.button,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.pets, size: 48, color: accent),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(description, textAlign: TextAlign.center),
          if (button != null)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: FilledButton(
                onPressed: onPressed,
                child: Text(button!),
              ),
            ),
        ],
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEDE6FA),
          child: Icon(icon, color: accent),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(subtitle),
        onTap: onTap,
        trailing: trailing ??
            (onTap == null
                ? null
                : const Icon(Icons.chevron_right)),
      ),
    );
  }
}

class PetPicker extends StatelessWidget {
  const PetPicker({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);

    if (store.pets.isEmpty) {
      return const SizedBox.shrink();
    }

    return DropdownButtonFormField<String>(
      key: ValueKey(store.selectedPet?.id),
      initialValue: store.selectedPet?.id,
      decoration: const InputDecoration(
        labelText: 'Pet selecionado',
        prefixIcon: Icon(Icons.pets),
      ),
      items: store.pets.map((pet) {
        return DropdownMenuItem(
          value: pet.id,
          child: Text(pet.name),
        );
      }).toList(),
      onChanged: store.writing
          ? null
          : (id) {
              if (id != null) {
                mutate(context, () => store.selectPet(id));
              }
            },
    );
  }
}

class DesignCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget leading;
  final Widget? trailing;
  final Color color;
  final VoidCallback? onTap;

  const DesignCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.leading,
    this.trailing,
    this.color = blue,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 121),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Nunito Sans',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            subtitle!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontFamily: 'Nunito Sans',
                              fontSize: 15,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  trailing ??
                      const DesignAsset(
                        'plus',
                        width: 18,
                        height: 18,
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

class ProfileField extends StatelessWidget {
  final Widget child;

  const ProfileField({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 32,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          inputDecorationTheme: const InputDecorationTheme(
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 12,
            ),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: child,
        ),
      ),
    );
  }
}