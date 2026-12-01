import 'package:material_ui/material_ui.dart';

import '../data/app_scope.dart';
import '../models/models.dart';
import '../widgets/app_ui.dart';
import '../widgets/page_background.dart';

class PetsPage extends StatelessWidget {
  const PetsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);

    return AppPage(
      title: 'Meus pets',
      selected: 1,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/cadastrar-pet');
        },
        icon: const Icon(Icons.add),
        label: const Text('Adicionar pet'),
      ),
      child: store.pets.isEmpty
          ? const EmptyState(
              title: 'Seu primeiro pet',
              description: 'Toque em Adicionar pet para começar.',
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              children: store.pets.map((pet) {
                return InfoCard(
                  icon: Icons.pets,
                  title: pet.name,
                  subtitle: '${pet.species} • ${pet.age} anos',
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/detalhes-pet',
                      arguments: pet.id,
                    );
                  },
                );
              }).toList(),
            ),
    );
  }
}

class PetDetailsPage extends StatelessWidget {
  final String id;

  const PetDetailsPage({
    super.key,
    required this.id,
  });

  @override
  Widget build(BuildContext context) {
    final store = AppScope.of(context);
    final pet =
        store.pets.where((item) => item.id == id).firstOrNull;

    if (pet == null) {
      return const AppPage(
        title: 'Pet',
        selected: 1,
        child: EmptyState(
          title: 'Pet não encontrado',
          description: 'Volte à lista de pets.',
        ),
      );
    }

    return AppPage(
      title: pet.name,
      selected: 1,
      actions: [
        IconButton(
          tooltip: 'Editar pet',
          icon: const Icon(Icons.edit_outlined),
          onPressed: () {
            Navigator.pushNamed(
              context,
              '/editar-pet',
              arguments: id,
            );
          },
        ),
      ],
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 121,
            decoration: BoxDecoration(
              gradient: petGradient,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: purple,
                child: Text(
                  pet.name.isEmpty
                      ? 'P'
                      : pet.name[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 44,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '${pet.species} • ${pet.age} anos • '
            '${pet.weight.toStringAsFixed(1)} kg',
            textAlign: TextAlign.center,
          ),
          const SectionTitle('Informações do acompanhamento'),
          InfoCard(
            icon: Icons.description_outlined,
            title: 'Condição informada pelo tutor',
            subtitle: pet.condition.isEmpty
                ? 'Não informada'
                : pet.condition,
          ),
          InfoCard(
            icon: Icons.flag_outlined,
            title: 'Objetivo informado',
            subtitle:
                pet.goal.isEmpty ? 'Não informado' : pet.goal,
          ),
          InfoCard(
            icon: Icons.medical_services_outlined,
            title: 'Profissional responsável',
            subtitle: pet.professional.isEmpty
                ? 'Não informado'
                : pet.professional,
          ),
          InfoCard(
            icon: Icons.assignment_outlined,
            title: 'Plano e orientações recebidas',
            subtitle: pet.plan.isEmpty
                ? 'Adicione as orientações recebidas ao editar o pet.'
                : pet.plan,
          ),
          FilledButton.tonal(
            onPressed: () async {
              try {
                await store.selectPet(id);

                if (context.mounted) {
                  Navigator.pushNamed(context, '/progresso');
                }
              } catch (error) {
                if (context.mounted) {
                  notice(context, errorMessage(error));
                }
              }
            },
            child: const Text('Ver progresso deste pet'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () async {
              final accepted = await confirm(
                context,
                'Remover ${pet.name}?',
                'Os compromissos e registros deste pet '
                    'também serão removidos.',
              );

              if (!accepted || !context.mounted) return;

              try {
                await store.deletePet(id);

                if (context.mounted) {
                  Navigator.pop(context);
                }
              } catch (error) {
                if (context.mounted) {
                  notice(context, errorMessage(error));
                }
              }
            },
            child: const Text('Remover pet'),
          ),
        ],
      ),
    );
  }
}

class PetFormPage extends StatefulWidget {
  final String? id;

  const PetFormPage({
    super.key,
    this.id,
  });

  @override
  State<PetFormPage> createState() => _PetFormPageState();
}

class _PetFormPageState extends State<PetFormPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _weight = TextEditingController();
  final _condition = TextEditingController();
  final _goal = TextEditingController();
  final _professional = TextEditingController();
  final _plan = TextEditingController();

  String _species = 'Cão';
  bool _loaded = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;

    final pet = AppScope.of(context)
        .pets
        .where((item) => item.id == widget.id)
        .firstOrNull;

    if (pet != null) {
      _name.text = pet.name;
      _age.text = '${pet.age}';
      _weight.text = '${pet.weight}';
      _species = pet.species;
      _condition.text = pet.condition;
      _goal.text = pet.goal;
      _professional.text = pet.professional;
      _plan.text = pet.plan;
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _age,
      _weight,
      _condition,
      _goal,
      _professional,
      _plan,
    ]) {
      controller.dispose();
    }

    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;

    final store = AppScope.of(context);
    setState(() => _busy = true);

    try {
      await store.savePet(
        Pet(
          id: widget.id ?? store.newId(),
          name: _name.text.trim(),
          species: _species,
          age: int.parse(_age.text),
          weight: double.parse(
            _weight.text.replaceAll(',', '.'),
          ),
          condition: _condition.text.trim(),
          goal: _goal.text.trim(),
          professional: _professional.text.trim(),
          plan: _plan.text.trim(),
        ),
      );

      if (mounted) {
        Navigator.pop(context);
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
    return PageBackground(
      login: true,
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 56),
          children: [
            const SizedBox(height: 87),
            const Center(child: Brand(size: 167)),
            const SizedBox(height: 28),
            const Center(
              child: CircleAvatar(
                radius: 48,
                backgroundColor: Color(0xFFE1CEF8),
                child: Icon(
                  Icons.pets,
                  size: 42,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const BackButton(),
                Expanded(
                  child: Text(
                    widget.id == null
                        ? 'Cadastrar pet'
                        : 'Editar pet',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Nome do pet',
              ),
              validator: requiredText,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _species,
              decoration: const InputDecoration(
                labelText: 'Espécie',
              ),
              items: ['Cão', 'Gato'].map((species) {
                return DropdownMenuItem(
                  value: species,
                  child: Text(species),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _species = value!);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _age,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Idade em anos completos',
              ),
              validator: (value) {
                final number = int.tryParse(value ?? '');

                if (number == null || number < 0 || number > 40) {
                  return 'Informe uma idade entre 0 e 40.';
                }

                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _weight,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Peso (kg)',
              ),
              validator: (value) {
                final number = double.tryParse(
                  (value ?? '').replaceAll(',', '.'),
                );

                if (number == null ||
                    !number.isFinite ||
                    number <= 0 ||
                    number > 150) {
                  return 'Informe um peso válido.';
                }

                return null;
              },
            ),
            const SectionTitle(
              'Questionário de acompanhamento',
            ),
            const Text(
              'Copie as informações recebidas do profissional. '
              'Estes dados não geram um diagnóstico '
              'nem uma prescrição.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _condition,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText:
                    'Condição ou diagnóstico informado (opcional)',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _goal,
              decoration: const InputDecoration(
                labelText:
                    'Objetivo do acompanhamento (opcional)',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _professional,
              decoration: const InputDecoration(
                labelText:
                    'Profissional responsável (opcional)',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _plan,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText:
                    'Plano e orientações recebidas (opcional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _busy ? null : _save,
              child: Text(
                _busy ? 'Salvando…' : 'Salvar pet',
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}