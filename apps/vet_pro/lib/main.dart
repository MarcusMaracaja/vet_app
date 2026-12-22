import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vet_core/vet_core.dart';

import 'features/shell/app_shell.dart';
import 'state/vet_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const VetProApp(),
    ),
  );
}

class VetProApp extends ConsumerWidget {
  const VetProApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(
      vetStoreProvider.select((s) => s.themeMode),
    );

    return MaterialApp(
      title: 'Dr. Lélio Ribas — Gestão Veterinária',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: VetTheme.light(),
      darkTheme: VetTheme.dark(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const VetAppShell(),
    );
  }
}
