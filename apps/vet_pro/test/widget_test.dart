import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vet_pro/main.dart';
import 'package:vet_pro/state/vet_store.dart';

void main() {
  testWidgets('VetProApp inicia com Dr. Lélio Ribas e navega entre módulos',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const VetProApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Painel Clínico'), findsOneWidget);
    expect(find.textContaining('Dr. Lélio Ribas'), findsWidgets);
    expect(find.textContaining('CRMV-SP 9999'), findsWidgets);

    await tester.tap(find.text('Tutores').first);
    await tester.pumpAndSettle();
    expect(find.text('Carlos Eduardo Almeida'), findsOneWidget);

    await tester.tap(find.text('Pacientes').first);
    await tester.pumpAndSettle();
    expect(find.text('Thor'), findsOneWidget);

    await tester.tap(find.text('Thor').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Linha do Tempo'), findsOneWidget);

    await tester.tap(find.text('Prontuários').first);
    await tester.pumpAndSettle();
    expect(find.text('Prontuários Eletrônicos'), findsOneWidget);

    await tester.tap(find.text('Anexos e Exames').first);
    await tester.pumpAndSettle();
    expect(find.text('Anexos, Fotografias e Exames'), findsOneWidget);
  });

  testWidgets('Edição de CRMV e perfil do Dr. Lélio persiste após recarregar',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const VetProApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Configurações').first);
    await tester.pumpAndSettle();

    final crmvField = find.widgetWithText(TextField, '9999');
    expect(crmvField, findsOneWidget);
    await tester.enterText(crmvField, '54321');
    await tester.tap(find.text('Salvar Perfil Profissional'));
    await tester.pumpAndSettle();

    // Simula recarregar a página com um novo ProviderScope lendo o mesmo SharedPreferences
    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const VetProApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('CRMV-SP 54321'), findsWidgets);
  });

  testWidgets('VetProApp renderiza sem overflow em tela Mobile (390x844)',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
        child: const VetProApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Painel Clínico'), findsOneWidget);
  });
}
