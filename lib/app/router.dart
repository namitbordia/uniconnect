import 'package:go_router/go_router.dart';

import '../features/chat/screens/chat_details_screen.dart';
import '../features/chat/screens/chats_screen.dart';
import '../features/events/screens/events_screen.dart';
import '../features/groups/screens/groups_screen.dart';
import '../features/home/screens/home_screen.dart';
import '../features/profile/screens/achievements_screen.dart';
import '../features/profile/screens/edit_profile_screen.dart';
import '../features/profile/screens/profile_screen.dart';
import '../shared/widgets/main_navigation.dart';

GoRouter createAppRouter() => GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          MainNavigation(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/groups',
              builder: (context, state) => const GroupsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/events',
              builder: (context, state) => const EventsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/chats',
              builder: (context, state) => const ChatsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: '/chat/:chatId',
      builder: (context, state) =>
          ChatDetailsScreen(chatId: state.pathParameters['chatId']!),
    ),
    GoRoute(
      path: '/profile/edit',
      builder: (context, state) {
        final extra = state.extra;
        return EditProfileScreen(
          initialName: extra is Map<String, String> ? extra['name'] : null,
          initialCourse: extra is Map<String, String> ? extra['course'] : null,
          initialBio: extra is Map<String, String> ? extra['bio'] : null,
        );
      },
    ),
    GoRoute(
      path: '/profile/achievements',
      builder: (context, state) => const AchievementsScreen(),
    ),
  ],
);
