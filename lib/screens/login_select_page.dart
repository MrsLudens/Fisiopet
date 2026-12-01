import 'package:material_ui/material_ui.dart';

import '../widgets/page_background.dart';

class LoginSelectPage extends StatelessWidget {
  const LoginSelectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageBackground(
      selected: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / 440;

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
              ),
              child: Column(
                children: [
                  SizedBox(height: 302 * scale),
                  Brand(
                    size: 352 * scale,
                    wordmark: true,
                  ),
                  SizedBox(height: 42 * scale),
                  SizedBox(
                    width: 159,
                    child: ActionButton(
                      label: 'Login',
                      color: purple,
                      onPressed: () {
                        Navigator.pushNamed(context, '/login');
                      },
                    ),
                  ),
                  const SizedBox(height: 19),
                  SizedBox(
                    width: 159,
                    child: ActionButton(
                      label: 'Criar Conta',
                      color: blue,
                      onPressed: () {
                        Navigator.pushNamed(context, '/cadastro');
                      },
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}