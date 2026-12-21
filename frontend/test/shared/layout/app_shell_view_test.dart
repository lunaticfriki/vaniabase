import 'package:firebase_auth/firebase_auth.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/shared/layout/app_shell_view.dart';
import 'package:frontend/shared/session/session_state_service.dart';
import 'package:frontend/shared/theme/accent_color_state_service.dart';
import 'package:frontend/shared/theme/theme_state_service.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

void main() {
  late SessionStateService session;
  late ThemeStateService theme;
  late AccentColorStateService accentColor;

  setUp(() async {
    final firebaseAuth = MockFirebaseAuth();
    when(
      () => firebaseAuth.authStateChanges(),
    ).thenAnswer((_) => const Stream.empty());
    session = SessionStateService(firebaseAuth);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    theme = ThemeStateService(preferences);
    accentColor = AccentColorStateService(preferences);
  });

  Widget buildApp(String initialLocation) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        ShellRoute(
          builder: (context, state, child) =>
              AppShellView(state: state, child: child),
          routes: [
            GoRoute(path: '/', builder: (context, state) => const SizedBox()),
            GoRoute(
              path: '/items',
              builder: (context, state) => const SizedBox(),
            ),
            GoRoute(
              path: '/items/new',
              builder: (context, state) => const Text('/items/new'),
            ),
            GoRoute(
              path: '/items/:id',
              builder: (context, state) => const SizedBox(),
            ),
            for (final path in [
              '/notes/new',
              '/tasks/new',
              '/kakebo/movements/new',
            ])
              GoRoute(path: path, builder: (context, state) => Text(path)),
            for (final path in [
              '/notes',
              '/tasks',
              '/tasks/:id',
              '/kakebo',
              '/kakebo/accounts',
              '/kakebo/movements/:id',
              '/notes/:id/edit',
              '/notes/:id',
              '/notes/folders/:folderId/delete',
            ])
              GoRoute(
                path: path,
                builder: (context, state) => const SizedBox(),
              ),
          ],
        ),
      ],
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: session),
        BlocProvider.value(value: theme),
        BlocProvider.value(value: accentColor),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  Finder fab(String id) => find.byKey(ValueKey('add-menu-$id'));

  testWidgets('home has one add button, a plus, with its options hidden', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp('/'));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(
      find.descendant(of: fab('fab'), matching: find.byIcon(Pixel.plus)),
      findsOneWidget,
    );
    expect(fab('note'), findsNothing);
  });

  testWidgets('tapping the add button lists note, task, movement and item', (
    tester,
  ) async {
    await tester.pumpWidget(buildApp('/'));
    await tester.pumpAndSettle();

    await tester.tap(fab('fab'));
    await tester.pumpAndSettle();

    expect(find.text('New note'), findsOneWidget);
    expect(find.text('New task'), findsOneWidget);
    expect(find.text('New movement'), findsOneWidget);
    expect(find.text('Add item'), findsOneWidget);
    final note = tester.getCenter(fab('note')).dy;
    final task = tester.getCenter(fab('task')).dy;
    final movement = tester.getCenter(fab('movement')).dy;
    final item = tester.getCenter(fab('item')).dy;
    expect(note, lessThan(task));
    expect(task, lessThan(movement));
    expect(movement, lessThan(item));
    expect(item, lessThan(tester.getCenter(fab('fab')).dy));
  });

  testWidgets('the options open bottom-right, lined up with the button', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildApp('/'));
    await tester.pumpAndSettle();

    await tester.tap(fab('fab'));
    await tester.pumpAndSettle();

    final button = tester.getRect(fab('fab'));
    expect(button.right, greaterThan(1100));
    for (final id in ['note', 'task', 'movement', 'item']) {
      expect(tester.getRect(fab(id)).right, closeTo(button.right - 8, 1));
    }
    expect(tester.getTopLeft(find.text('New note')).dx, greaterThan(900));
  });

  testWidgets('tapping the add button again closes it', (tester) async {
    await tester.pumpWidget(buildApp('/'));
    await tester.pumpAndSettle();

    await tester.tap(fab('fab'));
    await tester.pumpAndSettle();
    await tester.tap(fab('fab'));
    await tester.pumpAndSettle();

    expect(fab('note'), findsNothing);
  });

  for (final (id, page) in [
    ('note', '/notes/new'),
    ('task', '/tasks/new'),
    ('movement', '/kakebo/movements/new'),
    ('item', '/items/new'),
  ]) {
    testWidgets('the $id option opens $page', (tester) async {
      await tester.pumpWidget(buildApp('/'));
      await tester.pumpAndSettle();

      await tester.tap(fab('fab'));
      await tester.pumpAndSettle();
      await tester.tap(fab(id));
      await tester.pumpAndSettle();

      expect(find.text(page), findsOneWidget);
      expect(find.byType(FloatingActionButton), findsNothing);
    });
  }

  testWidgets('shows the add button on the items list page', (tester) async {
    await tester.pumpWidget(buildApp('/items'));
    await tester.pumpAndSettle();

    expect(fab('fab'), findsOneWidget);
  });

  testWidgets('hides the add-item FAB on an item detail page', (tester) async {
    await tester.pumpWidget(buildApp('/items/abc123'));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsNothing);
  });

  for (final location in [
    '/notes',
    '/notes/new',
    '/notes/n1',
    '/notes/n1/edit',
    '/notes/folders/f1/delete',
    '/tasks',
    '/tasks/new',
    '/tasks/completed',
    '/tasks/t1',
    '/kakebo',
    '/kakebo/accounts',
    '/kakebo/movements/new',
    '/kakebo/movements/m1',
  ]) {
    testWidgets('hides the add button on $location (it has its own)', (
      tester,
    ) async {
      await tester.pumpWidget(buildApp(location));
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsNothing);
    });
  }
}
