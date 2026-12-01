import 'package:material_ui/material_ui.dart';

import '../data/app_scope.dart';
import '../widgets/app_ui.dart';

class ProgressPage extends StatefulWidget {
  const ProgressPage({super.key});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final pet = store.selectedPet;

    final list = store.sessions
        .where((session) => session.petId == pet?.id)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final visible = list.where((session) {
      return _selectedDay == null ||
          DateUtils.isSameDay(session.date, _selectedDay);
    }).toList();

    final today = DateUtils.dateOnly(DateTime.now());

    final days = List.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );

    final counts = days.map((day) {
      return list.where((session) {
        return DateUtils.isSameDay(session.date, day);
      }).length;
    }).toList();

    final maxCount = counts.fold<int>(
      1,
      (maximum, value) => value > maximum ? value : maximum,
    );

    return AppPage(
      title: 'Monitoramento dos exercícios',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const PetPicker(),
          const SizedBox(height: 32),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 32,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            child: CalendarDatePicker(
              initialDate: _selectedDay ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime.now(),
              onDateChanged: (date) {
                setState(() => _selectedDay = date);
              },
            ),
          ),
          if (_selectedDay != null)
            TextButton(
              onPressed: () {
                setState(() => _selectedDay = null);
              },
              child: const Text('Mostrar todo o histórico'),
            ),
          const SectionTitle('Últimos 7 dias'),
          if (pet != null) ...[
            const Text(
              'Registros por dia • frequência não indica '
              'recuperação clínica.',
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 160,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(7, (index) {
                  return Expanded(
                    child: Semantics(
                      label:
                          '${dateLabel(days[index])}: '
                          '${counts[index]} registros',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text('${counts[index]}'),
                            const SizedBox(height: 4),
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: .08 +
                                      .92 *
                                          counts[index] /
                                          maxCount,
                                  child: Container(
                                    width: 24,
                                    decoration: BoxDecoration(
                                      color: counts[index] == 0
                                          ? const Color(0xFFE3E7ED)
                                          : accent,
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            FittedBox(
                              child: Text(
                                '${days[index].day}/'
                                '${days[index].month}',
                                style: const TextStyle(
                                  fontSize: 11,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/registrar-sessao',
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Registrar atividade'),
            ),
          ],
          const SectionTitle('Histórico'),
          if (visible.isEmpty)
            EmptyState(
              title: 'Nenhum registro ainda',
              description: pet == null
                  ? 'Cadastre um pet para acompanhar o histórico.'
                  : 'Registre uma atividade orientada '
                      'para começar seu histórico.',
            ),
          ...visible.map((session) {
            return Card(
              child: ListTile(
                leading: const Icon(
                  Icons.task_alt,
                  color: accent,
                ),
                title: Text(session.activity),
                subtitle: Text(
                  '${dateLabel(session.date)} • '
                  'percepção do tutor: ${session.comfort}/5'
                  '${session.notes.isEmpty ? '' : '\n${session.notes}'}',
                ),
                trailing: IconButton(
                  tooltip: 'Excluir registro',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final accepted = await confirm(
                      context,
                      'Excluir registro?',
                      session.activity,
                    );

                    if (accepted && context.mounted) {
                      await mutate(
                        context,
                        () => store.deleteSession(session.id),
                      );
                    }
                  },
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}