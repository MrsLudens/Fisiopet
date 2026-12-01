import 'package:material_ui/material_ui.dart';

import '../data/app_scope.dart';
import '../widgets/app_ui.dart';
import '../widgets/page_background.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final pet = store.selectedPet;

    return AppPage(
      title: 'FisioPet',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 121),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: petGradient,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                Text(
                  pet?.name ?? 'Nenhum pet selecionado',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Nunito Sans',
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ink,
                  ),
                ),
                if (pet == null)
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(
                        context,
                        '/cadastrar-pet',
                      );
                    },
                    child: const Text('+ Adicionar pet'),
                  )
                else ...[
                  const SizedBox(height: 8),
                  const PetPicker(),
                ],
              ],
            ),
          ),
          const SizedBox(height: 58),
          const _HomeTile(
            title: 'Exercícios de fisioterapia',
            route: '/exercicios',
          ),
          const SizedBox(height: 36),
          const _HomeTile(
            title: 'Dicas',
            subtitle: 'Dicas de fisioterapia e cuidados',
            route: '/dicas',
          ),
          const SizedBox(height: 36),
          const _HomeTile(
            title: 'Progresso',
            subtitle: 'Histórico e acompanhamento do pet',
            route: '/progresso',
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/agenda');
            },
            icon: const Icon(Icons.calendar_month_outlined),
            label: const Text('Abrir agenda'),
          ),
        ],
      ),
    );
  }
}

class _HomeTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String route;

  const _HomeTile({
    required this.title,
    required this.route,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: blue,
      borderRadius: BorderRadius.circular(28),
      child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () => Navigator.pushNamed(context, route),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 121),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 11,
            ),
            child: Row(
              children: [
                Container(
                  width: 99,
                  height: 99,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF9872E7),
                        Color(0xFF9EC3EA),
                      ],
                    ),
                  ),
                ),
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
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Nunito Sans',
                            fontSize: 13,
                            color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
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
    );
  }
}