import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../../data/repositories/knowledge_repository.dart';
import '../../../../domain/models/rule.dart';

/// Expert view — browse the knowledge base and add new rules.
class ExpertView extends StatefulWidget {
  const ExpertView({super.key});

  @override
  State<ExpertView> createState() => _ExpertViewState();
}

class _ExpertViewState extends State<ExpertView> {
  List<Rule> _rules = [];
  Map<String, List<String>> _factsSchema = {};
  String? _selectedModule;
  final Set<String> _expandedRules = {};
  bool _isLoading = true;

  static final _modules = <String, _ModuleData>{
    'scope_planning': _ModuleData(
        'Scope & Planning', Icons.flag_rounded, const Color(0xFF7C3AED)),
    'engine_setup': _ModuleData(
        'Engine & Setup', Icons.build_rounded, const Color(0xFF2563EB)),
    'performance_troubleshooting': _ModuleData(
        'Performance', Icons.speed_rounded, const Color(0xFFF59E0B)),
    'mechanics_narrative': _ModuleData('Mechanics & Narrative',
        Icons.sports_esports_rounded, const Color(0xFF0891B2)),
    'asset_visual': _ModuleData(
        'Assets & Visuals', Icons.palette_rounded, const Color(0xFFEC4899)),
    'timeline_planning': _ModuleData(
        'Timeline', Icons.schedule_rounded, const Color(0xFF6366F1)),
    'budget_resources': _ModuleData('Budget & Resources',
        Icons.account_balance_wallet_rounded, const Color(0xFF059669)),
  };

  static const _zoneColors = <String, Color>{
    'green': Color(0xFF10B981),
    'yellow': Color(0xFFF59E0B),
    'red': Color(0xFFEF4444),
  };

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final repo = context.read<KnowledgeRepository>();
    final rules = await repo.getRules();
    final schema = await repo.getFactsSchema();
    if (mounted) {
      setState(() {
        _rules = List.from(rules);
        _factsSchema = schema;
        _isLoading = false;
      });
    }
  }

  List<Rule> get _filteredRules {
    if (_selectedModule == null) return _rules;
    return _rules.where((r) => r.module == _selectedModule).toList();
  }

  String _zoneOf(Rule rule) => rule.actions['zone'] ?? 'green';

  String _formatKey(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) =>
            w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                _buildSliverAppBar(cs),
                SliverToBoxAdapter(child: _buildStats(theme, cs)),
                SliverToBoxAdapter(child: _buildFilter(theme, cs)),
                SliverToBoxAdapter(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 900),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
                        child: Column(
                          children: _filteredRules
                              .map((r) => Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: _ruleCard(r, theme, cs),
                                  ))
                              .toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: _isLoading
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _showAddDialog(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Rule',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              backgroundColor: cs.primary,
              foregroundColor: Colors.white,
            ),
    );
  }

  // ──────────────────────── App bar ────────────────────────

  SliverAppBar _buildSliverAppBar(ColorScheme cs) {
    return SliverAppBar(
      expandedHeight: 140,
      pinned: true,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        onPressed: () => context.go('/'),
      ),
      backgroundColor: const Color(0xFF7C3AED),
      flexibleSpace: FlexibleSpaceBar(
        title: const Text(
          'Knowledge Base',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF8B5CF6),
                Color(0xFF7C3AED),
                Color(0xFF6D28D9),
              ],
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -30,
                top: 20,
                child: Icon(Icons.psychology_rounded,
                    size: 120,
                    color: Colors.white.withValues(alpha: 0.08)),
              ),
              Positioned(
                left: 20,
                bottom: 50,
                child: Icon(Icons.rule_rounded,
                    size: 60,
                    color: Colors.white.withValues(alpha: 0.1)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ──────────────────────── Stats row ────────────────────────

  Widget _buildStats(ThemeData theme, ColorScheme cs) {
    final g = _rules.where((r) => _zoneOf(r) == 'green').length;
    final y = _rules.where((r) => _zoneOf(r) == 'yellow').length;
    final rd = _rules.where((r) => _zoneOf(r) == 'red').length;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Row(
            children: [
              Expanded(
                  child: _statCard('Total', '${_rules.length}',
                      Icons.rule_rounded, cs.primary, theme)),
              const SizedBox(width: 10),
              Expanded(
                  child: _statCard('Safe', '$g',
                      Icons.check_circle_rounded, const Color(0xFF10B981), theme)),
              const SizedBox(width: 10),
              Expanded(
                  child: _statCard('Caution', '$y', Icons.warning_rounded,
                      const Color(0xFFF59E0B), theme)),
              const SizedBox(width: 10),
              Expanded(
                  child: _statCard('Warning', '$rd', Icons.error_rounded,
                      const Color(0xFFEF4444), theme)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statCard(
      String label, String value, IconData icon, Color color, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 6),
          Text(value,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800, color: color)),
          Text(label,
              style: theme.textTheme.labelSmall?.copyWith(
                  color: color.withValues(alpha: 0.7),
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // ──────────────────────── Module filter ────────────────────────

  Widget _buildFilter(ThemeData theme, ColorScheme cs) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _filterChip(
                    null, 'All', Icons.apps_rounded, cs.primary, cs),
                ..._modules.entries.map((e) => _filterChip(
                    e.key, e.value.label, e.value.icon, e.value.color, cs)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterChip(String? module, String label, IconData icon, Color color,
      ColorScheme cs) {
    final selected = _selectedModule == module;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: selected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: selected ? Colors.white : color),
            const SizedBox(width: 6),
            Text(label),
          ],
        ),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: selected
              ? Colors.white
              : cs.onSurface.withValues(alpha: 0.7),
        ),
        selectedColor: color,
        showCheckmark: false,
        backgroundColor: color.withValues(alpha: 0.06),
        side: BorderSide(
            color: selected ? color : color.withValues(alpha: 0.15)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        onSelected: (_) =>
            setState(() => _selectedModule = selected ? null : module),
      ),
    );
  }

  // ──────────────────────── Rule card ────────────────────────

  Widget _ruleCard(Rule rule, ThemeData theme, ColorScheme cs) {
    final zone = _zoneOf(rule);
    final zoneColor = _zoneColors[zone] ?? cs.primary;
    final mod = _modules[rule.module];
    final isExpanded = _expandedRules.contains(rule.id);
    final actions = Map.fromEntries(
        rule.actions.entries.where((e) => e.key != 'zone'));

    return GestureDetector(
      onTap: () => setState(() {
        if (isExpanded) {
          _expandedRules.remove(rule.id);
        } else {
          _expandedRules.add(rule.id);
        }
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: theme.cardTheme.color ?? theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outline.withValues(alpha: 0.08)),
          boxShadow: [
            BoxShadow(
              color: zoneColor.withValues(alpha: isExpanded ? 0.1 : 0.04),
              blurRadius: isExpanded ? 16 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              // Zone color bar
              Container(
                width: 5,
                decoration: BoxDecoration(
                  color: zoneColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                  ),
                ),
              ),
              // Content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Header ──
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          // Zone dot
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: zoneColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          // Rule ID
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: cs.surfaceContainerHighest
                                  .withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              rule.id,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'monospace',
                                color: cs.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                          // Module chip
                          if (mod != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: mod.color.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(mod.icon,
                                      size: 12, color: mod.color),
                                  const SizedBox(width: 4),
                                  Text(
                                    mod.label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: mod.color,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          // Priority
                          Text(
                            'Priority ${rule.priority}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: cs.onSurface.withValues(alpha: 0.4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // ── IF section ──
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B82F6)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'IF',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF3B82F6),
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: rule.conditions.entries.map((e) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: cs.surfaceContainerHighest
                                        .withValues(alpha: 0.6),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: cs.outline
                                            .withValues(alpha: 0.1)),
                                  ),
                                  child: RichText(
                                    text: TextSpan(
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: cs.onSurface
                                              .withValues(alpha: 0.7)),
                                      children: [
                                        TextSpan(
                                            text: e.key,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700)),
                                        const TextSpan(text: ' = '),
                                        TextSpan(
                                          text: e.value,
                                          style: TextStyle(
                                              color: cs.primary,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),

                      // Arrow
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            Icon(Icons.arrow_downward_rounded,
                                size: 16,
                                color:
                                    cs.onSurface.withValues(alpha: 0.2)),
                          ],
                        ),
                      ),

                      // ── THEN section ──
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981)
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'THEN',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF10B981),
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: actions.entries.map((e) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: RichText(
                                    text: TextSpan(
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: cs.onSurface
                                              .withValues(alpha: 0.8),
                                          height: 1.4),
                                      children: [
                                        TextSpan(
                                          text: '${_formatKey(e.key)}: ',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700),
                                        ),
                                        TextSpan(text: e.value),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),

                      // ── Why (expandable) ──
                      AnimatedSize(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                        child: isExpanded
                            ? Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF59E0B)
                                        .withValues(alpha: 0.06),
                                    borderRadius:
                                        BorderRadius.circular(10),
                                    border: Border.all(
                                        color: const Color(0xFFF59E0B)
                                            .withValues(alpha: 0.12)),
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.lightbulb_rounded,
                                          size: 16,
                                          color: const Color(0xFFF59E0B)
                                              .withValues(alpha: 0.7)),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          rule.why,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: cs.onSurface
                                                .withValues(alpha: 0.65),
                                            height: 1.5,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),

                      // Expand hint
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Icon(
                              isExpanded
                                  ? Icons.expand_less_rounded
                                  : Icons.expand_more_rounded,
                              size: 16,
                              color: cs.onSurface.withValues(alpha: 0.3),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isExpanded ? 'Show less' : 'Why this rule?',
                              style: TextStyle(
                                fontSize: 11,
                                color:
                                    cs.onSurface.withValues(alpha: 0.35),
                                fontWeight: FontWeight.w500,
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
        ),
      ),
    );
  }

  // ──────────────────────── Add rule dialog ────────────────────────

  void _showAddDialog(BuildContext outerContext) {
    final theme = Theme.of(outerContext);
    final cs = theme.colorScheme;

    String? module;
    int priority = 2;
    String zone = 'green';
    final conditions = <String, String>{};
    final actions = <String, String>{};
    String? condKey;
    String? condVal;
    final actionKeyCtrl = TextEditingController();
    final actionValCtrl = TextEditingController();
    final whyCtrl = TextEditingController();

    showDialog(
      context: outerContext,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setD) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.add_circle_rounded,
                      color: cs.primary, size: 24),
                  const SizedBox(width: 10),
                  const Text('Add New Rule',
                      style: TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
              content: SizedBox(
                width: 500,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Module
                      _label('Module'),
                      DropdownButtonFormField<String>(
                        value: module,
                        decoration: _inputDeco(cs, 'Select module'),
                        items: _modules.entries
                            .map((e) => DropdownMenuItem(
                                  value: e.key,
                                  child: Row(
                                    children: [
                                      Icon(e.value.icon,
                                          size: 16,
                                          color: e.value.color),
                                      const SizedBox(width: 8),
                                      Text(e.value.label),
                                    ],
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) => setD(() => module = v),
                      ),
                      const SizedBox(height: 16),

                      // Priority
                      _label('Priority'),
                      DropdownButtonFormField<int>(
                        value: priority,
                        decoration: _inputDeco(cs, 'Select priority'),
                        items: [1, 2, 3, 4, 5]
                            .map((p) => DropdownMenuItem(
                                value: p, child: Text('Priority $p')))
                            .toList(),
                        onChanged: (v) => setD(() => priority = v ?? 2),
                      ),
                      const SizedBox(height: 16),

                      // Conditions
                      _label('Conditions (IF)'),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: condKey,
                              decoration: _inputDeco(cs, 'Fact'),
                              isExpanded: true,
                              items: _factsSchema.keys
                                  .map((k) => DropdownMenuItem(
                                      value: k,
                                      child: Text(k,
                                          overflow:
                                              TextOverflow.ellipsis)))
                                  .toList(),
                              onChanged: (v) => setD(() {
                                condKey = v;
                                condVal = null;
                              }),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: condVal,
                              decoration: _inputDeco(cs, 'Value'),
                              isExpanded: true,
                              items: (condKey != null
                                      ? _factsSchema[condKey!] ?? <String>[]
                                      : <String>[])
                                  .map((v) => DropdownMenuItem(
                                      value: v,
                                      child: Text(v,
                                          overflow:
                                              TextOverflow.ellipsis)))
                                  .toList(),
                              onChanged: (v) => setD(() => condVal = v),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.add_circle_rounded),
                            color: cs.primary,
                            onPressed: condKey != null && condVal != null
                                ? () => setD(() {
                                      conditions[condKey!] = condVal!;
                                      condKey = null;
                                      condVal = null;
                                    })
                                : null,
                          ),
                        ],
                      ),
                      if (conditions.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: conditions.entries
                              .map((e) => Chip(
                                    label: Text('${e.key} = ${e.value}',
                                        style: const TextStyle(
                                            fontSize: 12)),
                                    deleteIcon: const Icon(Icons.close,
                                        size: 14),
                                    onDeleted: () => setD(
                                        () => conditions.remove(e.key)),
                                    backgroundColor: cs
                                        .surfaceContainerHighest
                                        .withValues(alpha: 0.5),
                                    side: BorderSide(
                                        color: cs.outline
                                            .withValues(alpha: 0.1)),
                                  ))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Actions
                      _label('Actions (THEN)'),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: actionKeyCtrl,
                              decoration: _inputDeco(cs, 'Action key'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: actionValCtrl,
                              decoration:
                                  _inputDeco(cs, 'Action value'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.add_circle_rounded),
                            color: cs.primary,
                            onPressed: () {
                              final k = actionKeyCtrl.text.trim();
                              final v = actionValCtrl.text.trim();
                              if (k.isNotEmpty && v.isNotEmpty) {
                                setD(() {
                                  actions[k] = v;
                                  actionKeyCtrl.clear();
                                  actionValCtrl.clear();
                                });
                              }
                            },
                          ),
                        ],
                      ),
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: actions.entries
                              .map((e) => Chip(
                                    label: Text(
                                        '${e.key}: ${e.value}',
                                        style: const TextStyle(
                                            fontSize: 12)),
                                    deleteIcon: const Icon(Icons.close,
                                        size: 14),
                                    onDeleted: () =>
                                        setD(() => actions.remove(e.key)),
                                    backgroundColor: cs
                                        .surfaceContainerHighest
                                        .withValues(alpha: 0.5),
                                    side: BorderSide(
                                        color: cs.outline
                                            .withValues(alpha: 0.1)),
                                  ))
                              .toList(),
                        ),
                      ],
                      const SizedBox(height: 16),

                      // Zone
                      _label('Zone'),
                      Row(
                        children: ['green', 'yellow', 'red'].map((z) {
                          final sel = zone == z;
                          final color = _zoneColors[z]!;
                          const labels = {
                            'green': 'Safe',
                            'yellow': 'Caution',
                            'red': 'Warning'
                          };
                          return Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                  right: z != 'red' ? 8 : 0),
                              child: ChoiceChip(
                                selected: sel,
                                label: SizedBox(
                                  width: double.infinity,
                                  child: Text(labels[z]!,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: sel
                                            ? Colors.white
                                            : color,
                                        fontSize: 12,
                                      )),
                                ),
                                selectedColor: color,
                                backgroundColor:
                                    color.withValues(alpha: 0.08),
                                side: BorderSide(
                                    color: sel
                                        ? color
                                        : color.withValues(alpha: 0.2)),
                                showCheckmark: false,
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(10)),
                                onSelected: (_) =>
                                    setD(() => zone = z),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Why
                      _label('Reasoning'),
                      TextField(
                        controller: whyCtrl,
                        maxLines: 3,
                        decoration: _inputDeco(
                            cs, 'Explain why this rule exists...'),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton.icon(
                  onPressed: () {
                    if (module == null ||
                        conditions.isEmpty ||
                        actions.isEmpty ||
                        whyCtrl.text.trim().isEmpty) {
                      ScaffoldMessenger.of(outerContext).showSnackBar(
                        const SnackBar(
                            content: Text(
                                'Please fill in all required fields')),
                      );
                      return;
                    }
                    final newRule = Rule(
                      id: 'R-USR-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                      module: module!,
                      priority: priority,
                      conditions: Map.from(conditions),
                      actions: {...actions, 'zone': zone},
                      why: whyCtrl.text.trim(),
                    );
                    final repo =
                        outerContext.read<KnowledgeRepository>();
                    repo.addRule(newRule);
                    setState(() => _rules.add(newRule));
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(outerContext).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Rule ${newRule.id} added successfully!'),
                        backgroundColor: const Color(0xFF10B981),
                      ),
                    );
                  },
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Rule'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _label(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text,
          style:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
    );
  }

  InputDecoration _inputDeco(ColorScheme cs, String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
          fontSize: 13, color: cs.onSurface.withValues(alpha: 0.3)),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide:
            BorderSide(color: cs.outline.withValues(alpha: 0.15)),
      ),
    );
  }
}

class _ModuleData {
  final String label;
  final IconData icon;
  final Color color;
  const _ModuleData(this.label, this.icon, this.color);
}
