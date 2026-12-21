import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/shared/layout/app_header_view.dart';
import 'package:frontend/shared/session/session_state_service.dart';
import 'package:frontend/shared/theme/accent_color_state_service.dart';
import 'package:frontend/shared/theme/theme_state_service.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pixelarticons/pixel.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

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

  Widget buildApp({
    VoidCallback? onNavigateTags,
    VoidCallback? onNavigateItems,
    VoidCallback? onNavigateNotes,
    VoidCallback? onNavigateNoteFolders,
    VoidCallback? onNavigatePinnedNotes,
    VoidCallback? onNavigateKakeboAccounts,
    VoidCallback? onDownloadDatabase,
    VoidCallback? onDownloadNotes,
    VoidCallback? onDownloadTasks,
    VoidCallback? onDownloadKakebo,
    VoidCallback? onDownloadAll,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: session),
        BlocProvider.value(value: theme),
        BlocProvider.value(value: accentColor),
      ],
      child: MaterialApp(
        home: Scaffold(
          appBar: AppHeaderView(
            onNavigateHome: () {},
            onNavigateItems: onNavigateItems ?? () {},
            onNavigateCompleted: () {},
            onNavigateCategories: () {},
            onNavigateFormats: () {},
            onNavigateTags: onNavigateTags ?? () {},
            onNavigateTopics: () {},
            onNavigateAuthors: () {},
            onNavigateLanguages: () {},
            onNavigatePublishers: () {},
            onNavigateSearch: () {},
            onNavigateAddItem: () {},
            onNavigateImport: () {},
            onNavigateNotes: onNavigateNotes ?? () {},
            onNavigateNoteFolders: onNavigateNoteFolders ?? () {},
            onNavigatePinnedNotes: onNavigatePinnedNotes ?? () {},
            onNavigateTasks: () {},
            onNavigateNewTask: () {},
            onNavigateCompletedTasks: () {},
            onNavigateKakebo: () {},
            onNavigateKakeboAccounts: onNavigateKakeboAccounts ?? () {},
            onNavigateKakeboCategories: () {},
            onNavigateNewMovement: () {},
            onDownloadDatabase: onDownloadDatabase ?? () {},
            onDownloadNotes: onDownloadNotes ?? () {},
            onDownloadTasks: onDownloadTasks ?? () {},
            onDownloadKakebo: onDownloadKakebo ?? () {},
            onDownloadAll: onDownloadAll ?? () {},
            onLogout: () {},
          ),
        ),
      ),
    );
  }

  testWidgets(
    'wide screen: catalog pages are grouped under a Database dropdown, '
    'followed by a Notes dropdown, no hamburger',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      expect(find.text('Database'), findsOneWidget);
      expect(find.text('Notes'), findsOneWidget);
      expect(find.widgetWithIcon(IconButton, Pixel.notes), findsNothing);
      expect(find.widgetWithIcon(IconButton, Pixel.search), findsOneWidget);
      expect(find.widgetWithIcon(IconButton, Pixel.grid), findsNothing);
      expect(find.widgetWithIcon(IconButton, Pixel.fileplus), findsNothing);
      expect(find.byIcon(Pixel.menu), findsNothing);

      expect(
        tester.getTopLeft(find.text('Notes')).dx,
        greaterThan(tester.getTopLeft(find.text('Database')).dx),
      );

      await tester.tap(find.text('Database'));
      await tester.pumpAndSettle();

      for (final label in [
        'Complete collection',
        'Completed',
        'Categories',
        'Formats',
        'Tags',
        'Topics',
        'Authors',
        'Languages',
        'Publishers',
        'Add item',
        'Import',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
      expect(
        find.text('Pinned'),
        findsNothing,
        reason: 'Notes pages are in their own dropdown',
      );
    },
  );

  testWidgets('wide screen: the Notes dropdown lists its pages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var navigatedToPinned = false;

    await tester.pumpWidget(
      buildApp(onNavigatePinnedNotes: () => navigatedToPinned = true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();

    expect(find.text('All notes'), findsOneWidget);
    expect(find.text('Complete collection'), findsNothing);
    expect(find.text('Folders'), findsOneWidget);
    await tester.tap(find.text('Pinned'));
    await tester.pumpAndSettle();

    expect(navigatedToPinned, isTrue);
  });

  testWidgets('wide screen: the Kakebo dropdown lists its pages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var navigatedToAccounts = false;

    await tester.pumpWidget(
      buildApp(onNavigateKakeboAccounts: () => navigatedToAccounts = true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kakebo'));
    await tester.pumpAndSettle();

    for (final label in [
      'Calendar',
      'Accounts',
      'Categories',
      'New movement',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.tap(find.text('Accounts'));
    await tester.pumpAndSettle();

    expect(navigatedToAccounts, isTrue);
  });

  testWidgets('wide screen: every module dropdown offers Download data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final downloaded = <String>[];

    await tester.pumpWidget(
      buildApp(
        onDownloadDatabase: () => downloaded.add('Database'),
        onDownloadNotes: () => downloaded.add('Notes'),
        onDownloadTasks: () => downloaded.add('Tasks'),
        onDownloadKakebo: () => downloaded.add('Kakebo'),
      ),
    );
    await tester.pumpAndSettle();

    for (final module in ['Database', 'Notes', 'Tasks', 'Kakebo']) {
      await tester.tap(find.text(module));
      await tester.pumpAndSettle();
      await tester.tap(find.text(downloadDataLabel));
      await tester.pumpAndSettle();
    }

    expect(downloaded, ['Database', 'Notes', 'Tasks', 'Kakebo']);
  });

  testWidgets('wide screen: a header button downloads all data', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var downloaded = false;

    await tester.pumpWidget(buildApp(onDownloadAll: () => downloaded = true));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(downloadAllDataLabel));
    await tester.pumpAndSettle();

    expect(downloaded, isTrue);
  });

  testWidgets('wide screen: Folders opens the folder browser', (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var navigatedToFolders = false;

    await tester.pumpWidget(
      buildApp(onNavigateNoteFolders: () => navigatedToFolders = true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Folders'));
    await tester.pumpAndSettle();

    expect(navigatedToFolders, isTrue);
  });

  testWidgets('wide screen: picking a Database entry navigates there', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var navigatedToTags = false;

    await tester.pumpWidget(
      buildApp(onNavigateTags: () => navigatedToTags = true),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Database'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tags'));
    await tester.pumpAndSettle();

    expect(navigatedToTags, isTrue);
  });

  testWidgets('narrow screen: nav options collapse into a hamburger menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.widgetWithIcon(IconButton, Pixel.search), findsOneWidget);
    expect(find.byIcon(Pixel.menu), findsOneWidget);
    expect(find.text('Complete collection'), findsNothing);
    expect(find.text('Add item'), findsNothing);

    await tester.tap(find.byIcon(Pixel.menu));
    await tester.pumpAndSettle();

    expect(find.text('Database'), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Complete collection'), findsNothing);
    expect(find.text('All notes'), findsNothing);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Log out'), findsNothing);
  });

  group('narrow screen menu', () {
    Future<void> openMenu(WidgetTester tester, Widget app) async {
      tester.view.physicalSize = const Size(375, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Pixel.menu));
      await tester.pumpAndSettle();
    }

    testWidgets('Database is a button that shows its links, not a link', (
      tester,
    ) async {
      var navigatedToItems = false;
      await openMenu(
        tester,
        buildApp(onNavigateItems: () => navigatedToItems = true),
      );

      await tester.tap(find.text('Database'));
      await tester.pumpAndSettle();

      expect(navigatedToItems, isFalse);
      expect(find.text('Complete collection'), findsOneWidget);
      expect(find.text('Add item'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Notes')).dy,
        greaterThan(tester.getTopLeft(find.text('Import')).dy),
      );

      await tester.tap(find.text('Complete collection'));
      await tester.pumpAndSettle();

      expect(navigatedToItems, isTrue);
    });

    testWidgets('tapping an open section again hides its links', (
      tester,
    ) async {
      await openMenu(tester, buildApp());

      await tester.tap(find.text('Database'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Database'));
      await tester.pumpAndSettle();

      expect(find.text('Complete collection'), findsNothing);
    });

    testWidgets('opening Notes closes Database', (tester) async {
      await openMenu(tester, buildApp());

      await tester.tap(find.text('Database'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();

      expect(find.text('Complete collection'), findsNothing);
      expect(find.text('All notes'), findsOneWidget);
    });

    testWidgets('Download data, inside Kakebo, downloads the kakebo data', (
      tester,
    ) async {
      var downloaded = false;
      await openMenu(
        tester,
        buildApp(onDownloadKakebo: () => downloaded = true),
      );

      await tester.tap(find.text('Kakebo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(downloadDataLabel));
      await tester.pumpAndSettle();

      expect(downloaded, isTrue);
    });

    testWidgets('Download all data sits outside the modules', (tester) async {
      var downloaded = false;
      await openMenu(tester, buildApp(onDownloadAll: () => downloaded = true));

      expect(find.text(downloadAllDataLabel), findsOneWidget);
      await tester.tap(find.text(downloadAllDataLabel));
      await tester.pumpAndSettle();

      expect(downloaded, isTrue);
    });

    testWidgets('Pinned, inside Notes, opens the pinned notes', (tester) async {
      var navigatedToPinned = false;
      await openMenu(
        tester,
        buildApp(onNavigatePinnedNotes: () => navigatedToPinned = true),
      );

      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pinned'));
      await tester.pumpAndSettle();

      expect(navigatedToPinned, isTrue);
    });

    testWidgets('Notes is a button; All notes, inside it, opens the notes', (
      tester,
    ) async {
      var navigatedToNotes = false;
      await openMenu(
        tester,
        buildApp(onNavigateNotes: () => navigatedToNotes = true),
      );

      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();
      expect(navigatedToNotes, isFalse);

      await tester.tap(find.text('All notes'));
      await tester.pumpAndSettle();

      expect(navigatedToNotes, isTrue);
    });

    testWidgets('Database and Notes are aligned, Database links indented', (
      tester,
    ) async {
      await openMenu(tester, buildApp());

      final databaseX = tester.getTopLeft(find.text('Database')).dx;
      expect(tester.getTopLeft(find.text('Notes')).dx, databaseX);
      void expectIndented(List<String> links) {
        for (final link in links) {
          expect(
            tester.getTopLeft(find.text(link)).dx,
            databaseX + navSubItemIndent,
            reason: '$link sits inside its module',
          );
        }
      }

      await tester.tap(find.text('Database'));
      await tester.pumpAndSettle();
      expectIndented(['Complete collection', 'Tags', 'Import']);

      await tester.tap(find.text('Notes'));
      await tester.pumpAndSettle();
      expectIndented(['All notes', 'Pinned']);
    });
  });

  testWidgets('title navigates home when tapped', (tester) async {
    var homeTapped = false;
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: session),
          BlocProvider.value(value: theme),
          BlocProvider.value(value: accentColor),
        ],
        child: MaterialApp(
          home: Scaffold(
            appBar: AppHeaderView(
              onNavigateHome: () => homeTapped = true,
              onNavigateItems: () {},
              onNavigateCompleted: () {},
              onNavigateCategories: () {},
              onNavigateFormats: () {},
              onNavigateTags: () {},
              onNavigateTopics: () {},
              onNavigateAuthors: () {},
              onNavigateLanguages: () {},
              onNavigatePublishers: () {},
              onNavigateSearch: () {},
              onNavigateAddItem: () {},
              onNavigateImport: () {},
              onNavigateNotes: () {},
              onNavigateNoteFolders: () {},
              onNavigatePinnedNotes: () {},
              onNavigateTasks: () {},
              onNavigateNewTask: () {},
              onNavigateCompletedTasks: () {},
              onNavigateKakebo: () {},
              onNavigateKakeboAccounts: () {},
              onNavigateKakeboCategories: () {},
              onNavigateNewMovement: () {},
              onDownloadDatabase: () {},
              onDownloadNotes: () {},
              onDownloadTasks: () {},
              onDownloadKakebo: () {},
              onDownloadAll: () {},
              onLogout: () {},
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('VANIABASE'));
    expect(homeTapped, isTrue);
  });

  SessionStateService authenticatedSession({
    String? displayName,
    String? email,
  }) {
    final firebaseAuth = MockFirebaseAuth();
    final user = MockUser();
    when(() => user.uid).thenReturn('user-1');
    when(() => user.email).thenReturn(email ?? 'jane@example.com');
    when(() => user.displayName).thenReturn(displayName ?? 'Jane');
    when(
      () => firebaseAuth.authStateChanges(),
    ).thenAnswer((_) => Stream.value(user));
    return SessionStateService(firebaseAuth);
  }

  Widget buildAuthenticatedApp(SessionStateService authenticatedSession) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: authenticatedSession),
        BlocProvider.value(value: theme),
        BlocProvider.value(value: accentColor),
      ],
      child: MaterialApp(
        home: Scaffold(
          appBar: AppHeaderView(
            onNavigateHome: () {},
            onNavigateItems: () {},
            onNavigateCompleted: () {},
            onNavigateCategories: () {},
            onNavigateFormats: () {},
            onNavigateTags: () {},
            onNavigateTopics: () {},
            onNavigateAuthors: () {},
            onNavigateLanguages: () {},
            onNavigatePublishers: () {},
            onNavigateSearch: () {},
            onNavigateAddItem: () {},
            onNavigateImport: () {},
            onNavigateNotes: () {},
            onNavigateNoteFolders: () {},
            onNavigatePinnedNotes: () {},
            onNavigateTasks: () {},
            onNavigateNewTask: () {},
            onNavigateCompletedTasks: () {},
            onNavigateKakebo: () {},
            onNavigateKakeboAccounts: () {},
            onNavigateKakeboCategories: () {},
            onNavigateNewMovement: () {},
            onDownloadDatabase: () {},
            onDownloadNotes: () {},
            onDownloadTasks: () {},
            onDownloadKakebo: () {},
            onDownloadAll: () {},
            onLogout: () {},
          ),
        ),
      ),
    );
  }

  for (final width in [navWideBreakpoint, 1440.0]) {
    testWidgets(
      'wide screen ($width px): signed in, the title fits next to every action',
      (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final session = authenticatedSession(
          displayName: 'Maximiliana Bartholomew',
        );
        addTearDown(session.close);

        await tester.pumpWidget(buildAuthenticatedApp(session));
        await tester.pumpAndSettle();

        final title = tester.renderObject<RenderParagraph>(
          find.text('VANIABASE'),
        );
        expect(
          tester.getSize(find.text('VANIABASE')).width,
          greaterThanOrEqualTo(title.getMaxIntrinsicWidth(double.infinity)),
        );
        expect(find.byTooltip('Log out'), findsOneWidget);
        expect(find.byIcon(Pixel.menu), findsNothing);
      },
    );
  }

  testWidgets(
    'shows a salutation with the signed-in user\'s name before the menu',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final session = authenticatedSession();
      addTearDown(session.close);

      await tester.pumpWidget(buildAuthenticatedApp(session));
      await tester.pumpAndSettle();

      expect(find.text('Hi, Jane!'), findsOneWidget);
    },
  );

  testWidgets(
    'narrow screen: salutation appears in full inside the hamburger menu',
    (tester) async {
      tester.view.physicalSize = const Size(375, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final session = authenticatedSession(displayName: 'Alexandra');
      addTearDown(session.close);

      await tester.pumpWidget(buildAuthenticatedApp(session));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Hi, Alexandra!'), findsNothing);

      await tester.tap(find.byIcon(Pixel.menu));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Hi, Alexandra!'), findsOneWidget);
    },
  );

  testWidgets(
    'narrow screen: authenticated users see logout inside the hamburger menu',
    (tester) async {
      tester.view.physicalSize = const Size(375, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final session = authenticatedSession();
      addTearDown(session.close);

      await tester.pumpWidget(buildAuthenticatedApp(session));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Pixel.menu));
      await tester.pumpAndSettle();

      expect(find.text('Log out'), findsOneWidget);
    },
  );
}
