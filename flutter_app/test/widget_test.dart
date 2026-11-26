import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inklu/main.dart';
import 'package:inklu/create_offer_page.dart';
import 'package:inklu/delete_account_page.dart';
import 'package:inklu/notifications_page.dart';
import 'package:inklu/services/accessibility_page.dart';
import 'package:inklu/services/api_service.dart';

void main() {

  testWidgets('Los controles personalizados exponen una acción táctil accesible', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    var primaryPressed = false;
    var secondaryPressed = false;
    var rolePressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              Btn('Continuar prueba', () => primaryPressed = true),
              Out('Volver prueba', () => secondaryPressed = true),
              CardRole('Cuenta candidata', 'Buscar empleo', Icons.person, () => rolePressed = true),
            ],
          ),
        ),
      ),
    );

    // Read the semantic nodes attached to the actual interactive widgets.
    // Each custom control now exposes its own explicit semantic name and tap action.
    final primaryNode = tester.getSemantics(find.widgetWithText(FilledButton, 'Continuar prueba'));
    final secondaryNode = tester.getSemantics(find.widgetWithText(OutlinedButton, 'Volver prueba'));
    final roleNode = tester.getSemantics(find.widgetWithText(InkWell, 'Cuenta candidata'));

    expect(primaryNode.label, contains('Continuar prueba'));
    expect(secondaryNode.label, contains('Volver prueba'));
    expect(roleNode.label, contains('Cuenta candidata'));
    expect(roleNode.hint, contains('Buscar empleo'));
    expect(primaryNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(secondaryNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(roleNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

    await tester.tap(find.text('Continuar prueba'));
    await tester.tap(find.text('Volver prueba'));
    await tester.tap(find.text('Cuenta candidata'));
    expect(primaryPressed, isTrue);
    expect(secondaryPressed, isTrue);
    expect(rolePressed, isTrue);
    semantics.dispose();
  });


  testWidgets('Voice Access puede identificar y activar las acciones alternativas del swipe', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    var interested = false;
    var passed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SwipeJobCard(
            semanticLabel: 'Oferta de prueba: Desarrolladora Flutter',
            child: const Text('Desarrolladora Flutter'),
            onInterested: () => interested = true,
            onPass: () => passed = true,
          ),
        ),
      ),
    );

    final passFinder = find.byWidgetPredicate((widget) => widget is OutlinedButton);
    final interestedFinder = find.byWidgetPredicate((widget) => widget is FilledButton);
    expect(passFinder, findsOneWidget);
    expect(interestedFinder, findsOneWidget);

    final passNode = tester.getSemantics(passFinder);
    final interestedNode = tester.getSemantics(interestedFinder);
    expect(passNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    expect(interestedNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

    await tester.tap(passFinder);
    await tester.pump(const Duration(milliseconds: 250));
    expect(passed, isTrue);
    expect(interested, isFalse);

    semantics.dispose();
  });

  testWidgets('La navegación principal expone destinos con nombres y acciones táctiles', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    var selectedTab = -1;
    await tester.pumpWidget(
      MaterialApp(
        home: Dash(
          title: 'Inicio',
          tab: 0,
          onTab: (index) => selectedTab = index,
          children: const [Text('Contenido de prueba')],
        ),
      ),
    );
    const destinations = ['Inicio', 'Ofertas', 'Postulaciones', 'Perfil'];
    for (var index = 0; index < destinations.length; index++) {
      final destination = find.bySemanticsLabel(RegExp('^' + destinations[index] + r'\\b'));
      expect(destination, findsWidgets);
      await tester.tap(destination.first);
      expect(selectedTab, index, reason: 'La pestaña ' + destinations[index] + ' debe activar su destino.');
    }
    semantics.dispose();
  });

  testWidgets('El botón de guardar una oferta tiene nombre y acción accesibles', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    var saved = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JobCard(
            {'title': 'Analista de datos', 'companyId': {'name': 'Empresa de prueba'}},
            onSave: () => saved = true,
          ),
        ),
      ),
    );

    final saveFinder = find.byWidgetPredicate((widget) => widget is IconButton);
    expect(saveFinder, findsOneWidget);
    final saveNode = tester.getSemantics(saveFinder);
    expect(saveNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    await tester.tap(saveFinder);
    expect(saved, isTrue);
    semantics.dispose();
  });

  testWidgets('Formulario de publicación expone campos y selectores con nombres accesibles', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(home: CreateOfferPage(token: 'test', api: ApiService())));
    expect(find.bySemanticsLabel('Título del puesto'), findsOneWidget);
    expect(find.bySemanticsLabel('Descripción del puesto'), findsOneWidget);
    // Text fields expose a native tap action; text entry is handled by the
    // platform input method after Voice Access/TalkBack activates the field.
    final title = tester.getSemantics(find.bySemanticsLabel('Título del puesto'));
    expect(title.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    final categoryLabel = find.text('Área profesional');
    await tester.scrollUntilVisible(categoryLabel, 500, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    final dropdownFields = find.byType(DropdownButtonFormField<String>);
    expect(dropdownFields, findsNWidgets(3));
    final categoryField = dropdownFields.at(0);
    final category = tester.getSemantics(categoryField).getSemanticsData();
    expect(category.label, contains('Área profesional'));
    expect(category.hasAction(SemanticsAction.tap), isTrue);
    final modalityLabel = find.text('Modalidad');
    await tester.scrollUntilVisible(modalityLabel, 500, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    final modalityField = dropdownFields.at(1);
    final modality = tester.getSemantics(modalityField).getSemanticsData();
    expect(modality.label, contains('Modalidad'));
    expect(modality.hasAction(SemanticsAction.tap), isTrue);
    expect(find.text('Publicar oferta'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Eliminar cuenta expone campos, mostrar contraseña y acciones con nombres', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(home: DeleteAccountPage(token: 'test', api: ApiService())));
    expect(find.bySemanticsLabel('Contraseña actual'), findsOneWidget);
    expect(find.bySemanticsLabel('Escribe ELIMINAR para confirmar'), findsOneWidget);
    expect(find.byTooltip('Mostrar contraseña'), findsOneWidget);
    expect(find.text('Eliminar mi cuenta'), findsWidgets);
    expect(find.text('Cancelar'), findsOneWidget);
    final reveal = tester.getSemantics(find.byTooltip('Mostrar contraseña'));
    expect(reveal.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();
    expect(find.byTooltip('Ocultar contraseña'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Notificaciones exponen selección y el diálogo de eliminación tiene acciones identificables', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(home: NotificationsPage(
      token: 'test',
      api: ApiService(),
      initialItems: [
        {'id': 'n-1', 'title': 'Nueva postulación', 'message': 'Tienes una actualización', 'read': false, 'type': 'application'},
      ],
    )));
    expect(find.byTooltip('Seleccionar Nueva postulación'), findsOneWidget);
    expect(find.byTooltip('Actualizar'), findsOneWidget);
    await tester.tap(find.byTooltip('Eliminar notificación Nueva postulación'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar notificación?'), findsOneWidget);
    final cancelDelete = tester.getSemantics(find.widgetWithText(TextButton, 'Cancelar'));
    expect(cancelDelete.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Seleccionar Nueva postulación'));
    await tester.pump();
    expect(find.byTooltip('Quitar selección de Nueva postulación'), findsOneWidget);
    final selection = tester.getSemantics(find.byTooltip('Quitar selección de Nueva postulación'));
    expect(selection.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });

  testWidgets('El diálogo de reporte de oferta expone motivo, descripción y botones accesibles', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const MaterialApp(home: JobReportPage(token: 'test', jobId: 'job-1')));
    await tester.pumpAndSettle();
    expect(find.text('Motivo del reporte'), findsOneWidget);
    expect(find.text('Descripción (opcional)'), findsOneWidget);
    expect(find.text('Enviar reporte'), findsOneWidget);
    final cancelFinder = find.widgetWithText(OutlinedButton, 'Cancelar');
    await tester.scrollUntilVisible(cancelFinder, 500, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(cancelFinder, findsOneWidget);
    final cancel = tester.getSemantics(cancelFinder);
    expect(cancel.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });

  testWidgets('Preferencias de accesibilidad muestran controles nativos y nombres legibles', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: AccessibilityPreferencesPage(token: 'test', initialProfile: const {'accessibility': {'share': false, 'needType': 'Movilidad', 'preferences': ['Acceso sin escaleras']}}))));
    await tester.pumpAndSettle();
    expect(find.text('Tamaño del texto'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.byType(SwitchListTile), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Alto contraste')), findsOneWidget);
    semantics.dispose();
  });

  test('el filtro Retirada reconoce el estado completo de la postulación', () {
    expect(
      applicationStatusMatchesFilter('Retirada por candidato', 'Retirada'),
      isTrue,
    );
    expect(
      applicationStatusMatchesFilter('Postulado', 'Retirada'),
      isFalse,
    );
    expect(
      applicationStatusMatchesFilter('Postulada', 'Postulado'),
      isTrue,
    );
  });


  testWidgets('La pantalla de bienvenida presenta las opciones principales', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Welcome()));

    expect(find.text('INKLU'), findsOneWidget);
    expect(find.text('Comenzar'), findsOneWidget);
    expect(find.text('Ya tengo una cuenta'), findsOneWidget);
    expect(find.text('Privacidad y uso de datos'), findsOneWidget);
  });

  testWidgets('El inicio de sesión muestra mantener sesión y recuperar contraseña', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Login()));

    // El título y el botón principal comparten el mismo texto.
    expect(find.text('Iniciar sesión'), findsNWidgets(2));
    expect(find.text('Mantener sesión iniciada'), findsOneWidget);
    expect(find.text('¿Olvidaste tu contraseña?'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsOneWidget);
  });

  testWidgets('La pantalla de privacidad explica el uso de los datos', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrivacyPolicyPage()));

    expect(find.text('Privacidad y datos'), findsOneWidget);
    expect(find.text('Cómo utiliza INKLU tu información'), findsOneWidget);
    expect(find.text('Datos que puedes proporcionar'), findsOneWidget);
  });
  testWidgets('Las recomendaciones explican los criterios de coincidencia', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: JobRecommendationCard(
              job: {
                '_id': 'job-tech',
                'title': 'Desarrolladora Flutter',
                'companyId': {'name': 'Empresa inclusiva'},
                'matchScore': 82,
                'matchReasons': ['Área profesional relacionada con tu carrera o CV', 'Habilidades relacionadas: Flutter, Dart'],
                'matchedSkills': ['Flutter', 'Dart'],
                'matchedPreferredSkills': ['Git'],
                'experienceRequired': 1,
                'experienceFit': true,
              },
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Coincidencia estimada: 82%'), findsOneWidget);
    await tester.ensureVisible(find.text('Ver por qué se recomienda'));
    await tester.tap(find.text('Ver por qué se recomienda'));
    await tester.pumpAndSettle();

    expect(find.text('¿Por qué te recomendamos esta oferta?'), findsOneWidget);
    expect(find.text('Habilidades de tu perfil que coinciden'), findsOneWidget);
    expect(find.textContaining('No garantiza una entrevista'), findsOneWidget);
  });

  testWidgets('Las etiquetas de oferta muestran nombres legibles y no IDs numéricos', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: JobMetadataChips(
            job: {
              'professionalArea': '',
              'category': '5',
              'modality': '0',
              'contractType': '0',
              'experienceRequired': 0,
              'requiredSkills': ['10', '99'],
            },
          ),
        ),
      ),
    );

    expect(find.text('Área profesional: Salud'), findsOneWidget);
    expect(find.text('Modalidad: Remoto'), findsOneWidget);
    expect(find.text('Tipo de contrato: Tiempo completo'), findsOneWidget);
    expect(find.text('Habilidad requerida: Python'), findsOneWidget);
    expect(find.text('Área profesional: 5'), findsNothing);
    expect(find.text('Habilidad requerida: 10'), findsNothing);
    expect(find.text('Habilidad requerida: 99'), findsNothing);
  });

  testWidgets('La empresa puede expandir la información profesional de un postulante', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CompanyApplicationCard(
              token: 'test-token',
              onStatusChanged: (_) {},
              application: {
                '_id': 'application-1',
                'status': 'Postulado',
                'candidateId': {
                  'name': 'Candidata Demo',
                  'profile': {
                    'education': 'Ingeniería de Sistemas',
                    'professionalSummary': 'Desarrolladora con experiencia en aplicaciones móviles.',
                    'experience': 2,
                    'skills': ['Flutter', 'Dart'],
                    'projects': ['Aplicación móvil inclusiva'],
                    'certifications': ['Curso de accesibilidad digital'],
                  },
                  'cvAnalysis': {'skills': ['Flutter']},
                  'cv': {'fileName': 'cv-demo.pdf', 'size': 1024},
                },
                'jobId': {'title': 'Desarrolladora Flutter'},
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Candidata Demo'), findsOneWidget);
    await tester.ensureVisible(find.text('Ver perfil profesional'));
    await tester.tap(find.text('Ver perfil profesional'));
    await tester.pumpAndSettle();

    expect(find.text('Ingeniería de Sistemas'), findsOneWidget);
    expect(find.text('Desarrolladora con experiencia en aplicaciones móviles.'), findsOneWidget);
    expect(find.text('Aplicación móvil inclusiva'), findsOneWidget);
    expect(find.text('Curso de accesibilidad digital'), findsOneWidget);
  });

  testWidgets('Las pantallas esenciales no desbordan con texto ampliado al 200%', (WidgetTester tester) async {
    for (final page in <Widget>[
      const Welcome(),
      const Login(),
      const PrivacyPolicyPage(),
      JobRecommendationCard(
        job: {
          '_id': 'accessibility-job',
          'title': 'Especialista en accesibilidad digital',
          'companyId': {'name': 'Empresa inclusiva'},
          'matchScore': 84,
          'matchReasons': [
            'Área profesional relacionada con tu carrera o CV',
            'Habilidades relacionadas: accesibilidad digital, Flutter, documentación',
          ],
          'matchedSkills': ['Accesibilidad digital', 'Flutter'],
          'matchedPreferredSkills': ['Pruebas de usabilidad'],
          'experienceRequired': 1,
          'experienceFit': true,
        },
        onTap: () {},
      ),
      CompanyApplicationCard(
        token: 'test-token',
        onStatusChanged: (_) {},
        application: {
          '_id': 'accessibility-application',
          'status': 'Postulado',
          'candidateId': {
            'name': 'Persona candidata de prueba',
            'profile': {
              'education': 'Ingeniería de Sistemas',
              'professionalSummary': 'Perfil de prueba con resumen profesional largo para comprobar el flujo accesible.',
              'experience': 2,
              'skills': ['Flutter', 'SQL', 'Accesibilidad digital'],
              'projects': ['Aplicación móvil inclusiva'],
              'certifications': ['Curso de accesibilidad digital'],
            },
            'cvAnalysis': {'skills': ['Flutter']},
          },
          'jobId': {'title': 'Desarrolladora Flutter'},
        },
      ),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(2.0),
              ),
              child: page,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });


  testWidgets('La tarjeta de recomendación explica las coincidencias y sus límites', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: JobRecommendationCard(
                job: {
                  '_id': 'job-test',
                  'title': 'Analista de datos',
                  'companyId': {'name': 'Empresa de prueba'},
                  'matchScore': 82,
                  'matchReasons': ['Área profesional relacionada con tu carrera o CV', 'Habilidades relacionadas: SQL, Python'],
                  'matchedSkills': ['SQL', 'Python'],
                  'matchedPreferredSkills': ['Power BI'],
                  'experienceRequired': 1,
                  'experienceFit': true,
                },
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final explanationButton = find.text('Ver por qué se recomienda');
    expect(explanationButton, findsOneWidget);
    await tester.ensureVisible(explanationButton);
    await tester.tap(explanationButton);
    await tester.pumpAndSettle();

    expect(find.text('¿Por qué te recomendamos esta oferta?'), findsOneWidget);
    expect(find.text('82% de coincidencia orientativa'), findsOneWidget);
    expect(find.text('Habilidades de tu perfil que coinciden'), findsOneWidget);
    expect(find.textContaining('No garantiza una entrevista ni una contratación'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

}
));
      expect(destination, findsWidgets);
      await tester.tap(destination.first);
      expect(selectedTab, index, reason: 'La pestaña ' + destinations[index] + ' debe activar su destino.');
    }
    semantics.dispose();
  });

  testWidgets('El botón de guardar una oferta tiene nombre y acción accesibles', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    var saved = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: JobCard(
            {'title': 'Analista de datos', 'companyId': {'name': 'Empresa de prueba'}},
            onSave: () => saved = true,
          ),
        ),
      ),
    );

    final saveFinder = find.byWidgetPredicate((widget) => widget is IconButton);
    expect(saveFinder, findsOneWidget);
    final saveNode = tester.getSemantics(saveFinder);
    expect(saveNode.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    await tester.tap(saveFinder);
    expect(saved, isTrue);
    semantics.dispose();
  });

  testWidgets('Formulario de publicación expone campos y selectores con nombres accesibles', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(home: CreateOfferPage(token: 'test', api: ApiService())));
    expect(find.bySemanticsLabel('Título del puesto'), findsOneWidget);
    expect(find.bySemanticsLabel('Descripción del puesto'), findsOneWidget);
    // Text fields expose a native tap action; text entry is handled by the
    // platform input method after Voice Access/TalkBack activates the field.
    final title = tester.getSemantics(find.bySemanticsLabel('Título del puesto'));
    expect(title.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    final categoryLabel = find.text('Área profesional');
    await tester.scrollUntilVisible(categoryLabel, 500, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    final dropdownFields = find.byType(DropdownButtonFormField<String>);
    expect(dropdownFields, findsNWidgets(3));
    final categoryField = dropdownFields.at(0);
    final category = tester.getSemantics(categoryField).getSemanticsData();
    expect(category.label, contains('Área profesional'));
    expect(category.hasAction(SemanticsAction.tap), isTrue);
    final modalityLabel = find.text('Modalidad');
    await tester.scrollUntilVisible(modalityLabel, 500, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    final modalityField = dropdownFields.at(1);
    final modality = tester.getSemantics(modalityField).getSemanticsData();
    expect(modality.label, contains('Modalidad'));
    expect(modality.hasAction(SemanticsAction.tap), isTrue);
    expect(find.text('Publicar oferta'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Eliminar cuenta expone campos, mostrar contraseña y acciones con nombres', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(home: DeleteAccountPage(token: 'test', api: ApiService())));
    expect(find.bySemanticsLabel('Contraseña actual'), findsOneWidget);
    expect(find.bySemanticsLabel('Escribe ELIMINAR para confirmar'), findsOneWidget);
    expect(find.byTooltip('Mostrar contraseña'), findsOneWidget);
    expect(find.text('Eliminar mi cuenta'), findsWidgets);
    expect(find.text('Cancelar'), findsOneWidget);
    final reveal = tester.getSemantics(find.byTooltip('Mostrar contraseña'));
    expect(reveal.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();
    expect(find.byTooltip('Ocultar contraseña'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('Notificaciones exponen selección y el diálogo de eliminación tiene acciones identificables', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(home: NotificationsPage(
      token: 'test',
      api: ApiService(),
      initialItems: [
        {'id': 'n-1', 'title': 'Nueva postulación', 'message': 'Tienes una actualización', 'read': false, 'type': 'application'},
      ],
    )));
    expect(find.byTooltip('Seleccionar Nueva postulación'), findsOneWidget);
    expect(find.byTooltip('Actualizar'), findsOneWidget);
    await tester.tap(find.byTooltip('Eliminar notificación Nueva postulación'));
    await tester.pumpAndSettle();
    expect(find.text('¿Eliminar notificación?'), findsOneWidget);
    final cancelDelete = tester.getSemantics(find.widgetWithText(TextButton, 'Cancelar'));
    expect(cancelDelete.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    await tester.tap(find.widgetWithText(TextButton, 'Cancelar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Seleccionar Nueva postulación'));
    await tester.pump();
    expect(find.byTooltip('Quitar selección de Nueva postulación'), findsOneWidget);
    final selection = tester.getSemantics(find.byTooltip('Quitar selección de Nueva postulación'));
    expect(selection.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });

  testWidgets('El diálogo de reporte de oferta expone motivo, descripción y botones accesibles', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const MaterialApp(home: JobReportPage(token: 'test', jobId: 'job-1')));
    await tester.pumpAndSettle();
    expect(find.text('Motivo del reporte'), findsOneWidget);
    expect(find.text('Descripción (opcional)'), findsOneWidget);
    expect(find.text('Enviar reporte'), findsOneWidget);
    final cancelFinder = find.widgetWithText(OutlinedButton, 'Cancelar');
    await tester.scrollUntilVisible(cancelFinder, 500, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(cancelFinder, findsOneWidget);
    final cancel = tester.getSemantics(cancelFinder);
    expect(cancel.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    semantics.dispose();
  });

  testWidgets('Preferencias de accesibilidad muestran controles nativos y nombres legibles', (WidgetTester tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: AccessibilityPreferencesPage(token: 'test', initialProfile: const {'accessibility': {'share': false, 'needType': 'Movilidad', 'preferences': ['Acceso sin escaleras']}}))));
    await tester.pumpAndSettle();
    expect(find.text('Tamaño del texto'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.byType(SwitchListTile), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Alto contraste')), findsOneWidget);
    semantics.dispose();
  });

  test('el filtro Retirada reconoce el estado completo de la postulación', () {
    expect(
      applicationStatusMatchesFilter('Retirada por candidato', 'Retirada'),
      isTrue,
    );
    expect(
      applicationStatusMatchesFilter('Postulado', 'Retirada'),
      isFalse,
    );
    expect(
      applicationStatusMatchesFilter('Postulada', 'Postulado'),
      isTrue,
    );
  });


  testWidgets('La pantalla de bienvenida presenta las opciones principales', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Welcome()));

    expect(find.text('INKLU'), findsOneWidget);
    expect(find.text('Comenzar'), findsOneWidget);
    expect(find.text('Ya tengo una cuenta'), findsOneWidget);
    expect(find.text('Privacidad y uso de datos'), findsOneWidget);
  });

  testWidgets('El inicio de sesión muestra mantener sesión y recuperar contraseña', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: Login()));

    // El título y el botón principal comparten el mismo texto.
    expect(find.text('Iniciar sesión'), findsNWidgets(2));
    expect(find.text('Mantener sesión iniciada'), findsOneWidget);
    expect(find.text('¿Olvidaste tu contraseña?'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsOneWidget);
  });

  testWidgets('La pantalla de privacidad explica el uso de los datos', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: PrivacyPolicyPage()));

    expect(find.text('Privacidad y datos'), findsOneWidget);
    expect(find.text('Cómo utiliza INKLU tu información'), findsOneWidget);
    expect(find.text('Datos que puedes proporcionar'), findsOneWidget);
  });
  testWidgets('Las recomendaciones explican los criterios de coincidencia', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: JobRecommendationCard(
              job: {
                '_id': 'job-tech',
                'title': 'Desarrolladora Flutter',
                'companyId': {'name': 'Empresa inclusiva'},
                'matchScore': 82,
                'matchReasons': ['Área profesional relacionada con tu carrera o CV', 'Habilidades relacionadas: Flutter, Dart'],
                'matchedSkills': ['Flutter', 'Dart'],
                'matchedPreferredSkills': ['Git'],
                'experienceRequired': 1,
                'experienceFit': true,
              },
              onTap: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Coincidencia estimada: 82%'), findsOneWidget);
    await tester.ensureVisible(find.text('Ver por qué se recomienda'));
    await tester.tap(find.text('Ver por qué se recomienda'));
    await tester.pumpAndSettle();

    expect(find.text('¿Por qué te recomendamos esta oferta?'), findsOneWidget);
    expect(find.text('Habilidades de tu perfil que coinciden'), findsOneWidget);
    expect(find.textContaining('No garantiza una entrevista'), findsOneWidget);
  });

  testWidgets('Las etiquetas de oferta muestran nombres legibles y no IDs numéricos', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: JobMetadataChips(
            job: {
              'professionalArea': '',
              'category': '5',
              'modality': '0',
              'contractType': '0',
              'experienceRequired': 0,
              'requiredSkills': ['10', '99'],
            },
          ),
        ),
      ),
    );

    expect(find.text('Área profesional: Salud'), findsOneWidget);
    expect(find.text('Modalidad: Remoto'), findsOneWidget);
    expect(find.text('Tipo de contrato: Tiempo completo'), findsOneWidget);
    expect(find.text('Habilidad requerida: Python'), findsOneWidget);
    expect(find.text('Área profesional: 5'), findsNothing);
    expect(find.text('Habilidad requerida: 10'), findsNothing);
    expect(find.text('Habilidad requerida: 99'), findsNothing);
  });

  testWidgets('La empresa puede expandir la información profesional de un postulante', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CompanyApplicationCard(
              token: 'test-token',
              onStatusChanged: (_) {},
              application: {
                '_id': 'application-1',
                'status': 'Postulado',
                'candidateId': {
                  'name': 'Candidata Demo',
                  'profile': {
                    'education': 'Ingeniería de Sistemas',
                    'professionalSummary': 'Desarrolladora con experiencia en aplicaciones móviles.',
                    'experience': 2,
                    'skills': ['Flutter', 'Dart'],
                    'projects': ['Aplicación móvil inclusiva'],
                    'certifications': ['Curso de accesibilidad digital'],
                  },
                  'cvAnalysis': {'skills': ['Flutter']},
                  'cv': {'fileName': 'cv-demo.pdf', 'size': 1024},
                },
                'jobId': {'title': 'Desarrolladora Flutter'},
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Candidata Demo'), findsOneWidget);
    await tester.ensureVisible(find.text('Ver perfil profesional'));
    await tester.tap(find.text('Ver perfil profesional'));
    await tester.pumpAndSettle();

    expect(find.text('Ingeniería de Sistemas'), findsOneWidget);
    expect(find.text('Desarrolladora con experiencia en aplicaciones móviles.'), findsOneWidget);
    expect(find.text('Aplicación móvil inclusiva'), findsOneWidget);
    expect(find.text('Curso de accesibilidad digital'), findsOneWidget);
  });

  testWidgets('Las pantallas esenciales no desbordan con texto ampliado al 200%', (WidgetTester tester) async {
    for (final page in <Widget>[
      const Welcome(),
      const Login(),
      const PrivacyPolicyPage(),
      JobRecommendationCard(
        job: {
          '_id': 'accessibility-job',
          'title': 'Especialista en accesibilidad digital',
          'companyId': {'name': 'Empresa inclusiva'},
          'matchScore': 84,
          'matchReasons': [
            'Área profesional relacionada con tu carrera o CV',
            'Habilidades relacionadas: accesibilidad digital, Flutter, documentación',
          ],
          'matchedSkills': ['Accesibilidad digital', 'Flutter'],
          'matchedPreferredSkills': ['Pruebas de usabilidad'],
          'experienceRequired': 1,
          'experienceFit': true,
        },
        onTap: () {},
      ),
      CompanyApplicationCard(
        token: 'test-token',
        onStatusChanged: (_) {},
        application: {
          '_id': 'accessibility-application',
          'status': 'Postulado',
          'candidateId': {
            'name': 'Persona candidata de prueba',
            'profile': {
              'education': 'Ingeniería de Sistemas',
              'professionalSummary': 'Perfil de prueba con resumen profesional largo para comprobar el flujo accesible.',
              'experience': 2,
              'skills': ['Flutter', 'SQL', 'Accesibilidad digital'],
              'projects': ['Aplicación móvil inclusiva'],
              'certifications': ['Curso de accesibilidad digital'],
            },
            'cvAnalysis': {'skills': ['Flutter']},
          },
          'jobId': {'title': 'Desarrolladora Flutter'},
        },
      ),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(2.0),
              ),
              child: page,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });


  testWidgets('La tarjeta de recomendación explica las coincidencias y sus límites', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: JobRecommendationCard(
                job: {
                  '_id': 'job-test',
                  'title': 'Analista de datos',
                  'companyId': {'name': 'Empresa de prueba'},
                  'matchScore': 82,
                  'matchReasons': ['Área profesional relacionada con tu carrera o CV', 'Habilidades relacionadas: SQL, Python'],
                  'matchedSkills': ['SQL', 'Python'],
                  'matchedPreferredSkills': ['Power BI'],
                  'experienceRequired': 1,
                  'experienceFit': true,
                },
                onTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final explanationButton = find.text('Ver por qué se recomienda');
    expect(explanationButton, findsOneWidget);
    await tester.ensureVisible(explanationButton);
    await tester.tap(explanationButton);
    await tester.pumpAndSettle();

    expect(find.text('¿Por qué te recomendamos esta oferta?'), findsOneWidget);
    expect(find.text('82% de coincidencia orientativa'), findsOneWidget);
    expect(find.text('Habilidades de tu perfil que coinciden'), findsOneWidget);
    expect(find.textContaining('No garantiza una entrevista ni una contratación'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

}
