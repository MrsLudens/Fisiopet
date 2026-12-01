import 'package:material_ui/material_ui.dart';

import '../widgets/page_background.dart';

class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageBackground(
      child: Semantics(
        button: true,
        label: 'Começar',
        child: InkWell(
          onTap: () {
            Navigator.pushNamed(context, '/login-select');
          },
          child: const Center(
            child: Brand(size: 352, wordmark: true),
          ),
        ),
      ),
    );
  }
}