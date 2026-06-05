import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../domain/models/question.dart';
import '../view_models/selection_view_model.dart';

/// Selection wizard page — one question at a time with themed choice cards,
/// optional custom input, and a slide-up transition between steps.
class SelectionView extends StatefulWidget {
  const SelectionView({super.key});

  @override
  State<SelectionView> createState() => _SelectionViewState();
}

class _SelectionViewState extends State<SelectionView>
    with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late AnimationController _staggerController;
  late AnimationController _questionController;
  final TextEditingController _customController = TextEditingController();
  bool _isExiting = false;
  int _lastStep = -1; // tracks step changes for re-triggering stagger

  // Maps icon string names from JSON to Flutter IconData
  static final _iconMap = <String, IconData>{
    'sports_esports': Icons.sports_esports_rounded,
    'school': Icons.school_rounded,
    'groups': Icons.groups_rounded,
    'devices': Icons.devices_rounded,
    'account_balance_wallet': Icons.account_balance_wallet_rounded,
    'task_alt': Icons.task_alt_rounded,
    'palette': Icons.palette_rounded,
    'schedule': Icons.schedule_rounded,
    'auto_stories': Icons.auto_stories_rounded,
    'gps_fixed': Icons.gps_fixed_rounded,
    'flash_on': Icons.flash_on_rounded,
    'swap_calls': Icons.swap_calls_rounded,
    'terrain': Icons.terrain_rounded,
    'extension': Icons.extension_rounded,
    'child_care': Icons.child_care_rounded,
    'engineering': Icons.engineering_rounded,
    'handyman': Icons.handyman_rounded,
    'person': Icons.person_rounded,
    'group': Icons.group_rounded,
    'people': Icons.people_rounded,
    'business': Icons.business_rounded,
    'phone_android': Icons.phone_android_rounded,
    'computer': Icons.computer_rounded,
    'videogame_asset': Icons.videogame_asset_rounded,
    'language': Icons.language_rounded,
    'money_off': Icons.money_off_rounded,
    'savings': Icons.savings_rounded,
    'paid': Icons.paid_rounded,
    'volunteer_activism': Icons.volunteer_activism_rounded,
    'check_circle': Icons.check_circle_rounded,
    'help_outline': Icons.help_outline_rounded,
    'pending': Icons.pending_rounded,
    'quiz': Icons.quiz_rounded,
    'grid_on': Icons.grid_on_rounded,
    'brush': Icons.brush_rounded,
    'view_in_ar': Icons.view_in_ar_rounded,
    'camera': Icons.camera_rounded,
    'timer': Icons.timer_rounded,
    'date_range': Icons.date_range_rounded,
    'event_note': Icons.event_note_rounded,
    'all_inclusive': Icons.all_inclusive_rounded,
  };

  static const _cardGradients = [
    [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
    [Color(0xFFEF4444), Color(0xFFDC2626)],
    [Color(0xFFF59E0B), Color(0xFFD97706)],
    [Color(0xFF10B981), Color(0xFF059669)],
    [Color(0xFF3B82F6), Color(0xFF2563EB)],
    [Color(0xFFEC4899), Color(0xFFDB2777)],
  ];

  static const _stepColors = [
    Color(0xFF7C3AED),
    Color(0xFF2563EB),
    Color(0xFF059669),
    Color(0xFFDC2626),
    Color(0xFFF59E0B),
    Color(0xFFEC4899),
    Color(0xFF8B5CF6),
    Color(0xFF0891B2),
  ];

  IconData _getIcon(String? iconName) {
    if (iconName == null) return Icons.help_outline_rounded;
    return _iconMap[iconName] ?? Icons.help_outline_rounded;
  }

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _questionController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, -1),
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInCubic,
    ));
    _fadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _slideController.dispose();
    _staggerController.dispose();
    _questionController.dispose();
    _customController.dispose();
    super.dispose();
  }

  /// Triggers the stagger animation when the step changes.
  void _maybeRestartStagger(int currentStep) {
    if (_lastStep != currentStep) {
      _lastStep = currentStep;
      _questionController.reset();
      _staggerController.reset();
      _questionController.forward();
      _staggerController.forward();
    }
  }

  /// Play exit animation (slide up), advance step, then entrance (slide in from below).
  void _animateAndSubmit(SelectionViewModel vm) {
    if (_isExiting) return; // prevent double-tap

    // If nothing selected and no custom text, let the VM show the error
    final answer = vm.selectedChoiceId ?? vm.customText.trim();
    if (answer.isEmpty) {
      vm.submitCurrentStep(); // triggers hasError
      return;
    }

    setState(() => _isExiting = true);

    // Play slide-up + fade-out exit
    _slideController.forward().then((_) {
      final done = vm.submitCurrentStep();
      _customController.clear();

      if (done) {
        if (mounted) context.push('/loading', extra: vm.buildFacts());
        return;
      }

      if (!mounted) return;

      // Reset to normal position — entrance handled by question side-slide + card stagger
      _slideController.reset();
      setState(() => _isExiting = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<SelectionViewModel>(
      builder: (context, vm, _) {
        if (vm.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final question = vm.currentQuestion;
        if (question == null) {
          return const Scaffold(
            body: Center(child: Text('No questions available')),
          );
        }

        // Sync custom text controller when navigating back
        if (_customController.text != vm.customText) {
          _customController.text = vm.customText;
        }

        final stepColor = _stepColors[vm.currentStep % _stepColors.length];
        final colorScheme = theme.colorScheme;

        // Kick off stagger animation when the step changes
        _maybeRestartStagger(vm.currentStep);

        return Scaffold(
          backgroundColor: theme.scaffoldBackgroundColor,
          body: Column(
            children: [
              _buildAppBar(context, theme, vm, stepColor),

              // Animated content area
              Expanded(
                child: SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildStepIndicator(vm, stepColor, theme),
                          const SizedBox(height: 24),
                          SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(-0.3, 0),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: _questionController,
                              curve: Curves.easeOutCubic,
                            )),
                            child: FadeTransition(
                              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                                CurvedAnimation(parent: _questionController, curve: Curves.easeOut),
                              ),
                              child: _buildQuestionHeader(question, theme, colorScheme, stepColor),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildChoiceGrid(context, vm, question, colorScheme, theme, stepColor),
                          const SizedBox(height: 20),

                          // "or type your own" divider + text box
                          _buildCustomInput(vm, theme, colorScheme, stepColor),
                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              _buildSubmitButton(context, vm, stepColor),
            ],
          ),
        );
      },
    );
  }

  // ──────────────────────── App bar ────────────────────────

  Widget _buildAppBar(
    BuildContext context,
    ThemeData theme,
    SelectionViewModel vm,
    Color stepColor,
  ) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 4,
        right: 16,
        bottom: 12,
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.08),
          ),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (vm.currentStep > 0) {
                vm.goBack();
                _customController.text = vm.customText;
              } else {
                context.go('/');
              }
            },
          ),
          const SizedBox(width: 4),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: stepColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.sports_esports_rounded, color: stepColor, size: 16),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Game Setup',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Question ${vm.currentStep + 1} of ${vm.totalSteps}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: stepColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: stepColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${vm.currentStep + 1}/${vm.totalSteps}',
              style: TextStyle(
                color: stepColor,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ──────────────────────── Progress indicator ────────────────────────

  Widget _buildStepIndicator(
    SelectionViewModel vm,
    Color stepColor,
    ThemeData theme,
  ) {
    return Row(
      children: List.generate(vm.totalSteps, (i) {
        final isCompleted = i < vm.currentStep;
        final isCurrent = i == vm.currentStep;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: i < vm.totalSteps - 1 ? 4 : 0),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: isCompleted
                    ? stepColor
                    : isCurrent
                        ? stepColor.withValues(alpha: 0.5)
                        : theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
        );
      }),
    );
  }

  // ──────────────────────── Question header ────────────────────────

  Widget _buildQuestionHeader(
    Question question,
    ThemeData theme,
    ColorScheme colorScheme,
    Color stepColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: stepColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            question.category.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: stepColor,
              letterSpacing: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          question.question,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Select the option that best describes your situation.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }

  // ──────────────────────── Choice grid (4 per row, staggered entrance) ────

  Widget _buildChoiceGrid(
    BuildContext context,
    SelectionViewModel vm,
    Question question,
    ColorScheme colorScheme,
    ThemeData theme,
    Color stepColor,
  ) {
    final count = question.choices.length;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.72,
      ),
      itemCount: count,
      itemBuilder: (context, index) {
        final choice = question.choices[index];
        final isSelected = vm.selectedChoiceId == choice.id;
        final gradient = _cardGradients[index % _cardGradients.length];

        // Each card has its own interval within the stagger controller.
        // e.g. 6 cards → intervals: [0.0–0.55], [0.08–0.63], ... [0.45–1.0]
        final start = index / (count + 2); // stagger offset per card
        final end = (start + 0.55).clamp(0.0, 1.0);

        final cardSlide = Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: _staggerController,
          curve: Interval(start, end, curve: Curves.easeOutCubic),
        ));
        final cardFade = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _staggerController,
            curve: Interval(start, end, curve: Curves.easeOut),
          ),
        );

        return _HoverLiftCard(child: SlideTransition(
          position: cardSlide,
          child: FadeTransition(
            opacity: cardFade,
            child: GestureDetector(
              onTap: () {
                vm.selectChoice(choice.id);
                if (vm.selectedChoiceId != null) {
                  _customController.clear();
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? stepColor
                        : colorScheme.outline.withValues(alpha: 0.1),
                    width: isSelected ? 2.5 : 1.5,
                  ),
                  color: isSelected
                      ? stepColor.withValues(alpha: 0.06)
                      : theme.cardTheme.color,
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: stepColor.withValues(alpha: 0.15),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: _buildIconCard(choice, isSelected, stepColor, gradient, colorScheme),
              ),
            ),
          ),
        ));
      },
    );
  }

  // ──────────────────────── Card content ────────────────────────

  Widget _buildIconCard(
    dynamic choice,
    bool isSelected,
    Color stepColor,
    List<Color> gradient,
    ColorScheme colorScheme,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title + check
        Row(
          children: [
            Expanded(
              child: Text(
                choice.label,
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: isSelected ? stepColor : colorScheme.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isSelected)
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: stepColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 12,
                ),
              ),
          ],
        ),
        // Centered icon
        Expanded(
          child: Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: isSelected
                    ? LinearGradient(
                        colors: [stepColor, stepColor.withValues(alpha: 0.8)])
                    : LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: gradient,
                      ),
                boxShadow: [
                  BoxShadow(
                    color: (isSelected ? stepColor : gradient[0])
                        .withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                _getIcon(choice.icon),
                color: Colors.white,
                size: 38,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        // Description at bottom
        Text(
          choice.desc,
          style: TextStyle(
            fontSize: 11,
            color: colorScheme.onSurface.withValues(alpha: 0.55),
            height: 1.3,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ──────────────────────── Optional custom input ────────────────────────

  Widget _buildCustomInput(
    SelectionViewModel vm,
    ThemeData theme,
    ColorScheme colorScheme,
    Color stepColor,
  ) {
    return Column(
      children: [
        // Divider with "or" label
        Row(
          children: [
            Expanded(
              child: Divider(color: colorScheme.outline.withValues(alpha: 0.12)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'or type your own',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.35),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              child: Divider(color: colorScheme.outline.withValues(alpha: 0.12)),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Text field
        TextField(
          controller: _customController,
          onChanged: vm.updateCustomText,
          maxLines: 2,
          style: theme.textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: 'Describe your own answer (optional)...',
            hintStyle: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.3),
              fontSize: 14,
            ),
            prefixIcon: Icon(
              Icons.edit_note_rounded,
              color: colorScheme.onSurface.withValues(alpha: 0.3),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: stepColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  // ──────────────────────── Submit button ────────────────────────

  Widget _buildSubmitButton(
    BuildContext context,
    SelectionViewModel vm,
    Color stepColor,
  ) {
    final hasSelection = vm.selectedChoiceId != null || vm.customText.trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border(
          top: BorderSide(
            color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.06),
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Error message
          if (vm.hasError)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.2),
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.error_outline_rounded,
                        color: Color(0xFFEF4444), size: 16),
                    SizedBox(width: 8),
                    Text(
                      'Please select an option or type your own.',
                      style: TextStyle(
                        color: Color(0xFFEF4444),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: hasSelection
                      ? [stepColor, stepColor.withValues(alpha: 0.85)]
                      : [
                          stepColor.withValues(alpha: 0.4),
                          stepColor.withValues(alpha: 0.3),
                        ],
                ),
                boxShadow: hasSelection
                    ? [
                        BoxShadow(
                          color: stepColor.withValues(alpha: 0.3),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              child: ElevatedButton(
                onPressed: () => _animateAndSubmit(vm),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      vm.isLastStep ? 'Analyze My Game' : 'Continue',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      vm.isLastStep
                          ? Icons.auto_awesome_rounded
                          : Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Adds a subtle lift-on-hover effect for web mouse interaction.
class _HoverLiftCard extends StatefulWidget {
  final Widget child;
  const _HoverLiftCard({required this.child});

  @override
  State<_HoverLiftCard> createState() => _HoverLiftCardState();
}

class _HoverLiftCardState extends State<_HoverLiftCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hovered ? -8 : 0, 0),
        child: widget.child,
      ),
    );
  }
}
