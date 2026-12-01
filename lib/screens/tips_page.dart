import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../widgets/app_ui.dart';
import '../widgets/page_background.dart';

class TipsPage extends StatefulWidget {
  const TipsPage({super.key});

  @override
  State<TipsPage> createState() => _TipsPageState();
}

class _TipsPageState extends State<TipsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final filtered = tips.where((tip) {
      final content =
          '${tip.title} ${tip.category} ${tip.text}';

      return content.toLowerCase().contains(
            _query.toLowerCase(),
          );
    }).toList();

    return AppPage(
      title: 'Dicas',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            decoration: const InputDecoration(
              labelText: 'Buscar dica',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: (value) {
              setState(() => _query = value);
            },
          ),
          const SizedBox(height: 16),
          if (filtered.isEmpty)
            const EmptyState(
              title: 'Nenhuma dica encontrada',
              description: 'Tente outra palavra.',
            ),
          ...filtered.map((tip) {
            return DesignCard(
              title: tip.title,
              subtitle: tip.category,
              leading: const DesignAsset(
                'bulb',
                width: 37.125,
                height: 28.3333,
              ),
              color:
                  filtered.indexOf(tip).isOdd ? purple : blue,
              onTap: () {
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (context) {
                    return SafeArea(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              tip.title,
                              style: const TextStyle(
                                fontFamily: 'Nunito Sans',
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(tip.text),
                            const SizedBox(height: 24),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                child: const Text('Fechar'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          }),
        ],
      ),
    );
  }
}