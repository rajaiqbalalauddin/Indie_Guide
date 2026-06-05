import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../data/repositories/knowledge_repository.dart';
import '../../../../domain/models/recommendation.dart';
import '../../../../domain/use_cases/inference_engine.dart';

/// Animated loading screen — runs the inference engine while showing progress.
class LoadingView extends StatefulWidget {
  final Map<String, String> facts;

  const LoadingView({super.key, required this.facts});

  @override
  State<LoadingView> createState() => _LoadingViewState();
}

class _LoadingViewState extends State<LoadingView>
    with TickerProviderStateMixin {
  int _progress = 0;
  Timer? _timer;
  List<Recommendation>? _results;
  late AnimationController _spinController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final _steps = [
    _LoadingStep('Loading knowledge base', Icons.storage_rounded),
    _LoadingStep('Matching your profile', Icons.person_search_rounded),
    _LoadingStep('Running inference engine', Icons.psychology_rounded),
    _LoadingStep('Resolving rule conflicts', Icons.compare_arrows_rounded),
    _LoadingStep('Crafting recommendations', Icons.auto_awesome_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _runInference();
    _startProgressAnimation();
  }

  Future<void> _runInference() async {
    final repo = context.read<KnowledgeRepository>();
    final rules = await repo.getRules();
    final engine = InferenceEngine(rules: rules);
    _results = engine.evaluate(widget.facts);
  }

  void _startProgressAnimation() {
    final random = Random();
    _timer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _progress = min(_progress + random.nextInt(8) + 3, 100);
        if (_progress >= 100) {
          timer.cancel();
          Future.delayed(const Duration(milliseconds: 600), () {
            if (mounted) {
              context.go('/result', extra: _results ?? []);
            }
          });
        }
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _spinController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // Background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colorScheme.primary.withValues(alpha: 0.03),
                  theme.scaffoldBackgroundColor,
                  colorScheme.primary.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),

          // Animated background blobs
          AnimatedBuilder(
            animation: _pulseAnimation,
            builder: (context, _) {
              final scale = _pulseAnimation.value;
              return Stack(
                children: [
                  Positioned(
                    top: MediaQuery.of(context).size.height * 0.15,
                    left: -60,
                    child: Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colorScheme.primary.withValues(alpha: 0.06),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: MediaQuery.of(context).size.height * 0.2,
                    right: -50,
                    child: Transform.scale(
                      scale: 2 - scale,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF2563EB).withValues(alpha: 0.05),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Main content
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Spinning icon with glow
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          color: colorScheme.primary.withValues(
                            alpha: 0.05 * _pulseAnimation.value,
                          ),
                        ),
                        child: child,
                      );
                    },
                    child: Container(
                      width: 72,
                      height: 72,
                      margin: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            colorScheme.primary,
                            const Color(0xFF6D28D9),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: RotationTransition(
                        turns: _spinController,
                        child: const Icon(
                          Icons.settings_rounded,
                          size: 32,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Title
                  Text(
                    'Analyzing Your Game',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      text: 'Our expert system is building your\n',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.6),
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(
                          text: 'personalized game plan',
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Progress bar (smooth interpolation)
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: _progress / 100),
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    builder: (context, value, _) {
                      return Column(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: SizedBox(
                              height: 8,
                              child: Stack(
                                children: [
                                  // Background track
                                  Container(
                                    decoration: BoxDecoration(
                                      color: colorScheme
                                          .surfaceContainerHighest
                                          .withValues(alpha: 0.5),
                                      borderRadius:
                                          BorderRadius.circular(6),
                                    ),
                                  ),
                                  // Gradient fill
                                  FractionallySizedBox(
                                    widthFactor: value,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        borderRadius:
                                            BorderRadius.circular(6),
                                        gradient: const LinearGradient(
                                          colors: [
                                            Color(0xFF8B5CF6),
                                            Color(0xFF7C3AED),
                                            Color(0xFF2563EB),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _currentStepLabel,
                                style:
                                    theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.primary,
                                ),
                              ),
                              Text(
                                '${(value * 100).round()}%',
                                style:
                                    theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface
                                      .withValues(alpha: 0.5),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),

                  // Step checklist
                  ..._steps.asMap().entries.map((entry) {
                    final threshold = [15, 35, 55, 75, 90][entry.key];
                    final done = _progress > threshold;
                    final active = !done &&
                        (entry.key == 0 || _progress > [0, 15, 35, 55, 75][entry.key]);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(9),
                              color: done
                                  ? colorScheme.primary
                                  : active
                                      ? colorScheme.primary.withValues(alpha: 0.1)
                                      : colorScheme.surfaceContainerHighest,
                              border: active && !done
                                  ? Border.all(
                                      color: colorScheme.primary.withValues(alpha: 0.3),
                                      width: 1.5,
                                    )
                                  : null,
                            ),
                            child: Icon(
                              done
                                  ? Icons.check_rounded
                                  : entry.value.icon,
                              color: done
                                  ? Colors.white
                                  : active
                                      ? colorScheme.primary
                                      : colorScheme.onSurface.withValues(alpha: 0.3),
                              size: 14,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 300),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight:
                                    done || active ? FontWeight.w600 : FontWeight.w400,
                                color: done
                                    ? colorScheme.onSurface
                                    : active
                                        ? colorScheme.primary
                                        : colorScheme.onSurface.withValues(alpha: 0.35),
                              ),
                              child: Text(entry.value.label),
                            ),
                          ),
                          if (done)
                            Icon(
                              Icons.done_rounded,
                              size: 16,
                              color: const Color(0xFF10B981),
                            ),
                        ],
                      ),
                    );
                  }),

                  const SizedBox(height: 20),

                  // Facts summary
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colorScheme.outline.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.data_object_rounded,
                          size: 16,
                          color: colorScheme.onSurface.withValues(alpha: 0.4),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${widget.facts.length} facts loaded into working memory',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurface.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _currentStepLabel {
    for (int i = _steps.length - 1; i >= 0; i--) {
      final threshold = [15, 35, 55, 75, 90][i];
      if (_progress > threshold) continue;
      if (i == 0 || _progress > [0, 15, 35, 55, 75][i]) {
        return _steps[i].label;
      }
    }
    return 'Finalizing...';
  }
}

class _LoadingStep {
  final String label;
  final IconData icon;
  const _LoadingStep(this.label, this.icon);
}
