import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'domain/models/recommendation.dart';
import 'ui/features/expert/views/expert_view.dart';
import 'ui/features/home/views/home_view.dart';
import 'ui/features/loading/views/loading_view.dart';
import 'ui/features/result/views/result_view.dart';
import 'ui/features/selection/view_models/selection_view_model.dart';
import 'ui/features/selection/views/selection_view.dart';
import 'ui/features/shell/views/main_shell.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // ── Home (wrapped in MainShell with app bar + drawer + bottom nav) ──
    ShellRoute(
      builder: (context, state, child) => MainShell(child: child),
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => const NoTransitionPage(
            child: HomeView(),
          ),
        ),
      ],
    ),

    // ── Expert knowledge base ──
    GoRoute(
      path: '/expert',
      builder: (context, state) => const ExpertView(),
    ),

    // ── Selection wizard ──
    GoRoute(
      path: '/selection',
      builder: (context, state) {
        // Reset the ViewModel for a fresh wizard run
        final vm = context.read<SelectionViewModel>();
        vm.loadQuestions();
        return const SelectionView();
      },
    ),

    // ── Loading screen ──
    GoRoute(
      path: '/loading',
      builder: (context, state) {
        final facts = state.extra as Map<String, String>? ?? {};
        return LoadingView(facts: facts);
      },
    ),

    // ── Result screen ──
    GoRoute(
      path: '/result',
      builder: (context, state) {
        final recommendations =
            state.extra as List<Recommendation>? ?? [];
        return ResultView(recommendations: recommendations);
      },
    ),
  ],
);
