import 'package:flutter/material.dart';
import 'package:frontend/modules/catalog/presentation/add_item/add_item_container.dart';
import 'package:frontend/modules/catalog/presentation/authors/authors_container.dart';
import 'package:frontend/modules/catalog/presentation/bulk_import/bulk_import_container.dart';
import 'package:frontend/modules/catalog/presentation/category_list/category_list_container.dart';
import 'package:frontend/modules/catalog/presentation/edit_item/edit_item_container.dart';
import 'package:frontend/modules/catalog/presentation/format_list/format_list_container.dart';
import 'package:frontend/modules/catalog/presentation/home/home_container.dart';
import 'package:frontend/modules/catalog/presentation/item_detail/item_detail_container.dart';
import 'package:frontend/modules/catalog/presentation/item_list/item_list_container.dart';
import 'package:frontend/modules/catalog/presentation/languages/languages_container.dart';
import 'package:frontend/modules/catalog/presentation/publishers/publishers_container.dart';
import 'package:frontend/modules/catalog/presentation/search/search_container.dart';
import 'package:frontend/modules/catalog/presentation/tags/tags_container.dart';
import 'package:frontend/modules/catalog/presentation/topics/topics_container.dart';
import 'package:frontend/modules/identity/presentation/login/login_container.dart';
import 'package:frontend/modules/identity/presentation/signup/signup_container.dart';
import 'package:frontend/modules/kakebo/presentation/accounts/accounts_container.dart';
import 'package:frontend/modules/kakebo/presentation/calendar/kakebo_calendar_container.dart';
import 'package:frontend/modules/kakebo/presentation/categories/categories_container.dart';
import 'package:frontend/modules/kakebo/presentation/movement_form/movement_form_container.dart';
import 'package:frontend/modules/kakebo/presentation/summary/kakebo_summary_container.dart';
import 'package:frontend/modules/notes/presentation/all_notes/all_notes_container.dart';
import 'package:frontend/modules/notes/presentation/add_note/add_note_container.dart';
import 'package:frontend/modules/notes/presentation/delete_note_folder/delete_note_folder_container.dart';
import 'package:frontend/modules/notes/presentation/edit_note/edit_note_container.dart';
import 'package:frontend/modules/notes/presentation/note_card_grid_view.dart';
import 'package:frontend/modules/notes/presentation/latest_notes/latest_notes_container.dart';
import 'package:frontend/modules/notes/presentation/notes_browser/notes_browser_container.dart';
import 'package:frontend/modules/notes/presentation/notes_shell/notes_shell_container.dart';
import 'package:frontend/modules/notes/presentation/pinned_notes/pinned_notes_container.dart';
import 'package:frontend/modules/tasks/presentation/add_task/add_task_container.dart';
import 'package:frontend/modules/tasks/presentation/completed_tasks/completed_tasks_container.dart';
import 'package:frontend/modules/tasks/presentation/edit_task/edit_task_container.dart';
import 'package:frontend/modules/tasks/presentation/pending_tasks/pending_tasks_container.dart';
import 'package:frontend/modules/tasks/presentation/task_list/task_list_container.dart';
import 'package:frontend/shared/layout/app_shell_view.dart';
import 'package:frontend/shared/routing/go_router_refresh_stream.dart';
import 'package:frontend/shared/session/session_state_service.dart';
import 'package:go_router/go_router.dart';

const _publicRoutes = {'/login', '/signup'};

CustomTransitionPage<void> _fastPage(
  GoRouterState state,
  Widget child, {
  bool keepAcrossQuery = false,
}) {
  return CustomTransitionPage<void>(
    key: keepAcrossQuery
        ? state.pageKey
        : ValueKey('${state.pageKey.value}|${state.uri}'),
    child: child,
    transitionDuration: const Duration(milliseconds: 120),
    reverseTransitionDuration: const Duration(milliseconds: 120),
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

GoRouter buildAppRouter(SessionStateService sessionStateService) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: GoRouterRefreshStream(sessionStateService.stream),
    redirect: (context, state) {
      final isPublicRoute = _publicRoutes.contains(state.matchedLocation);
      if (!sessionStateService.isAuthenticated && !isPublicRoute) {
        return '/login';
      }
      if (sessionStateService.isAuthenticated && isPublicRoute) return '/';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        pageBuilder: (context, state) =>
            _fastPage(state, const LoginContainer()),
      ),
      GoRoute(
        path: '/signup',
        pageBuilder: (context, state) =>
            _fastPage(state, const SignupContainer()),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AppShellView(state: state, child: child),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => _fastPage(
              state,
              const HomeContainer(
                extraSections: [
                  PendingTasksContainer(),
                  KakeboSummaryContainer(),
                  LatestNotesContainer(),
                ],
              ),
            ),
          ),
          ShellRoute(
            builder: (context, state, child) => NotesShellContainer(
              path: state.uri.path,
              folderId:
                  state.uri.queryParameters['folder'] ??
                  state.pathParameters['folderId'],
              noteId: state.pathParameters['id'],
              child: child,
            ),
            routes: [
              GoRoute(
                path: '/notes',
                pageBuilder: (context, state) => _fastPage(
                  state,
                  const NotesBrowserContainer(),
                  keepAcrossQuery: true,
                ),
              ),
              GoRoute(
                path: '/notes/all',
                pageBuilder: (context, state) =>
                    _fastPage(state, const AllNotesContainer()),
              ),
              GoRoute(
                path: '/notes/pinned',
                pageBuilder: (context, state) =>
                    _fastPage(state, const PinnedNotesContainer()),
              ),
              GoRoute(
                path: '/notes/new',
                pageBuilder: (context, state) => _fastPage(
                  state,
                  AddNoteContainer(
                    folderId:
                        state.uri.queryParameters['folder'] ??
                        state.pathParameters['folderId'],
                  ),
                ),
              ),
              GoRoute(
                path: '/notes/:id',
                pageBuilder: (context, state) => _fastPage(
                  state,
                  EditNoteContainer(noteId: state.pathParameters['id']!),
                ),
              ),
              GoRoute(
                path: '/notes/folders/:folderId/delete',
                pageBuilder: (context, state) => _fastPage(
                  state,
                  DeleteNoteFolderContainer(
                    folderId: state.pathParameters['folderId']!,
                  ),
                ),
              ),
              GoRoute(
                path: '/notes/:id/edit',
                redirect: (context, state) =>
                    '/notes/${state.pathParameters['id']}',
              ),
            ],
          ),
          GoRoute(
            path: '/tasks',
            pageBuilder: (context, state) =>
                _fastPage(state, const TaskListContainer()),
          ),
          GoRoute(
            path: '/tasks/completed',
            pageBuilder: (context, state) =>
                _fastPage(state, const CompletedTasksContainer()),
          ),
          GoRoute(
            path: '/tasks/new',
            pageBuilder: (context, state) =>
                _fastPage(state, const AddTaskContainer()),
          ),
          GoRoute(
            path: '/tasks/:id',
            pageBuilder: (context, state) => _fastPage(
              state,
              EditTaskContainer(taskId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/kakebo',
            pageBuilder: (context, state) =>
                _fastPage(state, const KakeboCalendarContainer()),
          ),
          GoRoute(
            path: '/kakebo/accounts',
            pageBuilder: (context, state) =>
                _fastPage(state, const AccountsContainer()),
          ),
          GoRoute(
            path: '/kakebo/categories',
            pageBuilder: (context, state) =>
                _fastPage(state, const CategoriesContainer()),
          ),
          GoRoute(
            path: '/kakebo/movements/new',
            pageBuilder: (context, state) => _fastPage(
              state,
              MovementFormContainer(
                initialDate: state.uri.queryParameters['date'],
              ),
            ),
          ),
          GoRoute(
            path: '/kakebo/movements/:id',
            pageBuilder: (context, state) => _fastPage(
              state,
              MovementFormContainer(movementId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/items',
            pageBuilder: (context, state) =>
                _fastPage(state, const ItemListContainer(enableSort: true)),
          ),
          GoRoute(
            path: '/completed',
            pageBuilder: (context, state) =>
                _fastPage(state, const ItemListContainer(completed: true)),
          ),
          GoRoute(
            path: '/items/new',
            pageBuilder: (context, state) =>
                _fastPage(state, const AddItemContainer()),
          ),
          GoRoute(
            path: '/items/import',
            pageBuilder: (context, state) =>
                _fastPage(state, const BulkImportContainer()),
          ),
          GoRoute(
            path: '/items/:id',
            pageBuilder: (context, state) => _fastPage(
              state,
              ItemDetailContainer(itemId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/items/:id/edit',
            pageBuilder: (context, state) => _fastPage(
              state,
              EditItemContainer(itemId: state.pathParameters['id']!),
            ),
          ),
          GoRoute(
            path: '/search',
            pageBuilder: (context, state) => _fastPage(
              state,
              SearchContainer(
                initialQuery: state.uri.queryParameters['q'],
                noteResultsBuilder: (notes, onNoteTap) =>
                    NoteCardGridView(notes: notes, onNoteTap: onNoteTap),
              ),
            ),
          ),
          GoRoute(
            path: '/tags',
            pageBuilder: (context, state) => _fastPage(
              state,
              TagsContainer(initialTag: state.uri.queryParameters['tag']),
            ),
          ),
          GoRoute(
            path: '/topics',
            pageBuilder: (context, state) => _fastPage(
              state,
              TopicsContainer(initialTopic: state.uri.queryParameters['topic']),
            ),
          ),
          GoRoute(
            path: '/authors',
            pageBuilder: (context, state) => _fastPage(
              state,
              AuthorsContainer(
                initialAuthor: state.uri.queryParameters['author'],
              ),
            ),
          ),
          GoRoute(
            path: '/languages',
            pageBuilder: (context, state) => _fastPage(
              state,
              LanguagesContainer(
                initialLanguage: state.uri.queryParameters['language'],
              ),
            ),
          ),
          GoRoute(
            path: '/publishers',
            pageBuilder: (context, state) => _fastPage(
              state,
              PublishersContainer(
                initialPublisher: state.uri.queryParameters['publisher'],
              ),
            ),
          ),
          GoRoute(
            path: '/categories',
            pageBuilder: (context, state) =>
                _fastPage(state, const CategoryListContainer()),
          ),
          GoRoute(
            path: '/categories/:category',
            pageBuilder: (context, state) => _fastPage(
              state,
              ItemListContainer(category: state.pathParameters['category']),
            ),
          ),
          GoRoute(
            path: '/formats',
            pageBuilder: (context, state) =>
                _fastPage(state, const FormatListContainer()),
          ),
          GoRoute(
            path: '/formats/:format',
            pageBuilder: (context, state) => _fastPage(
              state,
              ItemListContainer(format: state.pathParameters['format']),
            ),
          ),
        ],
      ),
    ],
  );
}
