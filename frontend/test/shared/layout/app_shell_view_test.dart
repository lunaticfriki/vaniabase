import 'package:firebase_auth/firebase_auth.dart';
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
              builder: (context, state) => const SizedBox(),
            ),
            GoRoute(
              path: '/items/:id',
              builder: (context, state) => const SizedBox(),
            ),
            for (final path in [
              '/notes',
              '/notes/new',
              '/notes/:id',
              '/notes/:id/edit',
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

  testWidgets('home has a new-note FAB above the add-item one', (tester) async {
    await tester.pumpWidget(buildApp('/'));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsNWidgets(2));
    final note = tester.getCenter(find.byKey(const ValueKey('add-note-fab')));
    final item = tester.getCenter(find.byKey(const ValueKey('add-item-fab')));
    expect(note.dy, lessThan(item.dy));
    expect(note.dx, closeTo(item.dx, 1));
  });

  testWidgets('the home new-note FAB opens a new note', (tester) async {
    await tester.pumpWidget(buildApp('/'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('add-note-fab')));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('shows the add-item FAB on the items list page', (tester) async {
    await tester.pumpWidget(buildApp('/items'));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsOneWidget);
  });

  testWidgets('hides the add-item FAB on an item detail page', (tester) async {
    await tester.pumpWidget(buildApp('/items/abc123'));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsNothing);
  });

  testWidgets('tapping the FAB navigates to the add-item form', (tester) async {
    await tester.pumpWidget(buildApp('/items'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsNothing);
  });

  for (final location in [
    '/notes',
    '/notes/new',
    '/notes/n1',
    '/notes/n1/edit',
    '/notes/folders/f1/delete',
  ]) {
    testWidgets('hides the add-item FAB on $location (notes has its own)', (
      tester,
    ) async {
      await tester.pumpWidget(buildApp(location));
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsNothing);
    });
  }
}
