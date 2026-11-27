import 'package:dementia_care/core/auth/app_session.dart';
import 'package:dementia_care/core/auth/session_controller.dart';
import 'package:dementia_care/features/caregiver/presentation/caregiver_home_screen.dart';
import 'package:dementia_care/features/caregiver/presentation/caregiver_patient_screen.dart';
import 'package:dementia_care/features/doctor/presentation/doctor_home_screen.dart';
import 'package:dementia_care/features/doctor/presentation/doctor_patient_screen.dart';
import 'package:dementia_care/features/games/domain/game_type.dart';
import 'package:dementia_care/features/games/presentation/game_loader_screen.dart';
import 'package:dementia_care/features/patient/presentation/patient_home_screen.dart';
import 'package:dementia_care/features/welcome/presentation/welcome_screen.dart';
import 'package:dementia_care/shared/widgets/not_found_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

final routerProvider = Provider<GoRouter>((Ref ref) {
  final ChangeNotifier refresh = ref.watch(routerRefreshProvider);
  final GoRouter router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (BuildContext context, GoRouterState state) {
      final AppSession session = ref.read(sessionControllerProvider);
      final String location = state.matchedLocation;
      if (location == '/') {
        return null;
      }
      if (location == '/patient' || location.startsWith('/patient/game/')) {
        if (location.startsWith('/patient/game/')) {
          final GameType? gameType =
              GameType.tryFromId(state.pathParameters['gameType']);
          if (gameType == null) {
            return '/not-found';
          }
        }
        return session.isPatient ? null : '/';
      }
      if (location == '/caregiver' || location.startsWith('/caregiver/patient/')) {
        return session.isCaregiver ? null : '/';
      }
      if (location == '/doctor' || location.startsWith('/doctor/patient/')) {
        return session.isDoctor ? null : '/';
      }
      return null;
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const WelcomeScreen()),
      ),
      GoRoute(
        path: '/patient',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const PatientHomeScreen()),
      ),
      GoRoute(
        path: '/patient/game/:gameType',
        pageBuilder: (BuildContext context, GoRouterState state) => _fadePage(
          GameLoaderScreen(
            gameType: GameType.tryFromId(state.pathParameters['gameType'])!,
          ),
        ),
      ),
      GoRoute(
        path: '/caregiver',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const CaregiverHomeScreen()),
      ),
      GoRoute(
        path: '/caregiver/patient/:patientId',
        pageBuilder: (BuildContext context, GoRouterState state) => _fadePage(
          CaregiverPatientScreen(
            patientId: state.pathParameters['patientId'] ?? '',
          ),
        ),
      ),
      GoRoute(
        path: '/doctor',
        pageBuilder: (BuildContext context, GoRouterState state) =>
            _fadePage(const DoctorHomeScreen()),
      ),
      GoRoute(
        path: '/doctor/patient/:patientId',
        pageBuilder: (BuildContext context, GoRouterState state) => _fadePage(
          DoctorPatientScreen(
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

/// A gentle fade with no slide or sudden motion.
CustomTransitionPage<void> _fadePage(Widget child) {
  return CustomTransitionPage<void>(
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder:
        (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          final Animation<double> curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );
          return FadeTransition(opacity: curved, child: child);
        },
  );
}
