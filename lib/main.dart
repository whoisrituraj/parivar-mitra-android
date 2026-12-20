import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/secure_store.dart';
import 'screens/app_shell.dart';
import 'screens/auth_screen.dart';
import 'state/session_controller.dart';
import 'widgets/pm_widgets.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ParivarMitraApp());
}

class ParivarMitraApp extends StatelessWidget {
  const ParivarMitraApp({super.key});

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (_) => SessionController(const SecureStore())..initialize(),
        child: Consumer<SessionController>(
          builder: (context, session, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Parivar Mitra',
            theme: pmTheme(),
            builder: (context, child) {
              if (!session.easyMode) return child ?? const SizedBox.shrink();
              final media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                    textScaler: media.textScaler.clamp(minScaleFactor: 1.15)),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: session.initializing
                ? const _Splash()
                : session.authenticated
                    ? const AppShell()
                    : const AuthScreen(),
          ),
        ),
      );
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: PmColors.forest,
        body: Center(
          child: SizedBox(
            width: 280,
            child: PmCard(
              padding: const EdgeInsets.all(26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const PmLogo(size: 64),
                  const SizedBox(height: 12),
                  Text('Parivar Mitra',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 20),
                  const LinearProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
      );
}
