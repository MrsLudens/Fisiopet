import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/app_scope.dart';
import 'data/app_store.dart';
import 'data/firebase_config.dart';

import 'screens/start_page.dart';
import 'screens/login_select_page.dart';
import 'screens/login_page.dart';
import 'screens/auth_pages.dart';
import 'screens/home_page.dart';
import 'screens/pet_pages.dart';
import 'screens/agenda_page.dart';
import 'screens/activity_pages.dart';
import 'screens/progress_page.dart';
import 'screens/tips_page.dart';
import 'screens/profile_page.dart';

import 'widgets/app_ui.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    final cloud = await initializeFirebase();
    final preferences = await SharedPreferences.getInstance();

    runApp(
      FisioPetApp(
        store: AppStore(
          preferences,
          cloudEnabled: cloud,
        ),
      ),
    );
  } catch (_) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Não foi possível iniciar o FisioPet. '
                'Confira a configuração Firebase e o armazenamento.',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FisioPetApp extends StatelessWidget {
  final AppStore store;

  const FisioPetApp({
    super.key,
    required this.store,
  });

  @override
  Widget build(BuildContext context) {
    return AppScope(
      store: store,
      child: MaterialApp(
        title: 'FisioPet',
        debugShowCheckedModeBanner: false,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates:
            GlobalMaterialLocalizations.delegates,
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: 'Inter',
          textTheme: const TextTheme(
            bodyLarge: TextStyle(fontSize: 14),
          ),
          colorScheme: ColorScheme.fromSeed(
            seedColor: accent,
          ),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFFFAFAFD),
            foregroundColor: ink,
            centerTitle: false,
          ),
          inputDecorationTheme: InputDecorationTheme(
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFC5C6CC),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFFC5C6CC),
              ),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
          ),
        ),
        initialRoute: '/',
        onGenerateRoute: (settings) {
          final argument = settings.arguments;
          final id = argument is String ? argument : '';

          const publicRoutes = [
            '/',
            '/login-select',
            '/login',
            '/cadastro',
            '/recuperar-senha',
          ];

          final Widget page;

          if (!publicRoutes.contains(settings.name) &&
              !store.signedIn) {
            page = const LoginPage();
          } else {
            page = switch (settings.name) {
              '/' => const StartPage(),
              '/login-select' => const LoginSelectPage(),
              '/login' => const LoginPage(),
              '/cadastro' => const AuthPage(register: true),
              '/recuperar-senha' => const AuthPage(reset: true),
              '/home' => const HomePage(),
              '/pets' => const PetsPage(),
              '/cadastrar-pet' => const PetFormPage(),
              '/editar-pet' => PetFormPage(id: id),
              '/detalhes-pet' => PetDetailsPage(id: id),
              '/exercicios' => const ActivitiesPage(),
              '/detalhes-exercicio' =>
                ActivityDetailsPage(id: id),
              '/registrar-sessao' =>
                SessionFormPage(activityId: id),
              '/agenda' => const AgendaPage(),
              '/novo-compromisso' =>
                const AppointmentFormPage(),
              '/editar-compromisso' =>
                AppointmentFormPage(id: id),
              '/progresso' => const ProgressPage(),
              '/dicas' => const TipsPage(),
              '/perfil' => const ProfilePage(),
              _ => const AppPage(
                  title: 'Página não encontrada',
                  child: EmptyState(
                    title: 'Esta página não existe',
                    description:
                        'Use a navegação para voltar ao início.',
                  ),
                ),
            };
          }

          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => page,
          );
        },
      ),
    );
  }
}