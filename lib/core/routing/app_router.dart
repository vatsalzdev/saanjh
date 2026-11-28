import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/features/caregiver_ai/application/chat_service.dart';
import 'package:dementia_care/features/caregiver_ai/presentation/caregiver_chat_screen.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/presentation/game_loader_screen.dart';
import 'package:dementia_care/features/games/presentation/games_screen.dart';
import 'package:dementia_care/features/patient/presentation/patient_home_screen.dart';
import 'package:dementia_care/features/profile/presentation/family_edit_screen.dart';
import 'package:dementia_care/features/profile/presentation/onboarding_screen.dart';
import 'package:dementia_care/features/profile/presentation/profile_screen.dart';
import 'package:dementia_care/features/reminiscence/presentation/reminiscence_edit_screen.dart';
import 'package:dementia_care/features/reminiscence/presentation/reminiscence_gallery_screen.dart';
import 'package:dementia_care/shared/widgets/not_found_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

const String onboardingPath = '/onboarding';
const String profilePath = '/profile';

final routerProvider = Provider<GoRouter>((Ref ref) {
  final GoRouter router = GoRouter(
    initialLocation: '/',
    refreshListenable: ref.watch(routerRefreshProvider),
    redirect: (BuildContext context, GoRouterState state) {
      final String? patientId = ref.read(sessionControllerProvider).patientId;
      final bool atOnboarding = state.matchedLocation == onboardingPath;
      if (state.matchedLocation == caregiverAiPath &&
          !ref.read(assistantUnlockedProvider.notifier).isUnlocked) {
        return profilePath;
      }
      if (patientId == null) {
        return atOnboarding ? null : onboardingPath;
      }
      return atOnboarding ? '/' : null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const PatientHomeScreen()),
      ),
      GoRoute(
        path: '/patient',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const PatientHomeScreen()),
      ),
      GoRoute(
        path: '/games',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const GamesScreen()),
      ),
      GoRoute(
        path: '/patient/game/:gameType',
        pageBuilder: (BuildContext context, GoRouterState state) {
          final GameType? gameType =
              GameType.tryFromId(state.pathParameters['gameType']);
          if (gameType == null) {
            return _fadePage(const NotFoundScreen());
          }
          return _fadePage(GameLoaderScreen(gameType: gameType));
        },
      ),
      GoRoute(
        path: onboardingPath,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const OnboardingScreen()),
      ),
      GoRoute(
        path: profilePath,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const ProfileScreen()),
      ),
      GoRoute(
        path: '/family/edit/:patientId',
        pageBuilder: (BuildContext context, GoRouterState state) => _fadePage(
          FamilyEditScreen(
            patientId: state.pathParameters['patientId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: caregiverAiPath,
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const CaregiverChatScreen()),
      ),
      GoRoute(
        path: '/reminiscence',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const ReminiscenceGalleryScreen()),
      ),
      GoRoute(
        path: '/reminiscence/edit/:patientId',
        pageBuilder: (BuildContext context, GoRouterState state) => _fadePage(
          ReminiscenceEditScreen(
            patientId: state.pathParameters['patientId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: '/not-found',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const NotFoundScreen()),
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) =>
        const NotFoundScreen(),
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Routes change in place: the fade overlay intercepted taps on the next
/// screen, and the design asks for one calm step at a time, not an animation.
NoTransitionPage<void> _fadePage(Widget child) =>
    NoTransitionPage<void>(child: child);
