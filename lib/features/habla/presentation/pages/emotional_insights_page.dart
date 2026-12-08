import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../notifiers/habla_notifier.dart';
import '../../domain/entities/emotional_insight.dart';
import '../../data/services/emotional_insights_service.dart';

/// Vista de Insights Emocionales de H.A.B.L.A.
///
/// Solo se activa con consentimiento explícito del usuario.
/// Muestra tendencias de humor, frecuencia de emociones e insights descriptivos.
///
/// PRINCIPIOS:
/// - Describe patrones, nunca diagnostica.
/// - El usuario puede borrar su historial en cualquier momento.
/// - La información no sale del dispositivo.
class EmotionalInsightsPage extends StatefulWidget {
  const EmotionalInsightsPage({super.key});

  @override
  State<EmotionalInsightsPage> createState() => _EmotionalInsightsPageState();
}

class _EmotionalInsightsPageState extends State<EmotionalInsightsPage>
    with SingleTickerProviderStateMixin {
  bool _consentGiven = false;
  int _selectedDays = 30;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  void _giveConsent() {
    setState(() => _consentGiven = true);
    _fadeController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded,
              color: colorScheme.onSurface),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Mis tendencias',
          style: TextStyle(
            color: colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (_consentGiven)
            PopupMenuButton<int>(
              icon: Icon(Icons.tune_rounded,
                  color: colorScheme.onSurface.withValues(alpha: 0.7)),
              onSelected: (days) => setState(() => _selectedDays = days),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 7, child: Text('Últimos 7 días')),
                PopupMenuItem(value: 14, child: Text('Últimas 2 semanas')),
                PopupMenuItem(value: 30, child: Text('Últimos 30 días')),
                PopupMenuItem(value: 90, child: Text('Últimos 3 meses')),
              ],
            ),
        ],
      ),
      body: _consentGiven
          ? FadeTransition(
              opacity: _fadeAnimation,
              child: _InsightsContent(days: _selectedDays),
            )
          : _ConsentGate(onConsent: _giveConsent),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Pantalla de consentimiento (consent gate)
// ─────────────────────────────────────────────────────────────────────────────

class _ConsentGate extends StatelessWidget {
  final VoidCallback onConsent;

  const _ConsentGate({required this.onConsent});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFF6B4FA0).withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('📊', style: TextStyle(fontSize: 36)),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Tus tendencias emocionales',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Ana puede mostrarte patrones observados en tus conversaciones '
              'de las últimas semanas: cómo has expresado sentirte, qué '
              'emociones has mencionado y cómo has usado H.A.B.L.A.',
              style: TextStyle(
                fontSize: 15,
                color: colorScheme.onSurface.withValues(alpha: 0.65),
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Privacy notes
            _ConsentPoint(
              emoji: '🔒',
              text: 'Tu historial no sale de tu dispositivo ni de tu cuenta.',
              colorScheme: colorScheme,
            ),
            _ConsentPoint(
              emoji: '🧠',
              text: 'Solo se describen patrones. Nunca se hacen diagnósticos.',
              colorScheme: colorScheme,
            ),
            _ConsentPoint(
              emoji: '🗑️',
              text: 'Puedes borrar todo tu historial de H.A.B.L.A. cuando quieras.',
              colorScheme: colorScheme,
            ),
            const SizedBox(height: 36),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onConsent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B4FA0),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'Ver mis tendencias',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Ahora no',
                style: TextStyle(
                  color: colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConsentPoint extends StatelessWidget {
  final String emoji;
  final String text;
  final ColorScheme colorScheme;

  const _ConsentPoint({
    required this.emoji,
    required this.text,
    required this.colorScheme,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 18)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13.5,
                color: colorScheme.onSurface.withValues(alpha: 0.75),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Contenido de insights
// ─────────────────────────────────────────────────────────────────────────────

class _InsightsContent extends StatelessWidget {
  final int days;

  const _InsightsContent({required this.days});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final notifier = context.watch<HablaNotifier>();
    final sessions = notifier.sessions;

    final summary = EmotionalInsightsService.buildSummary(sessions, days: days);
    final trends = EmotionalInsightsService.buildMoodTrends(sessions, days: days);
    final frequencies = EmotionalInsightsService.buildEmotionFrequencies(sessions, days: days);
    final insights = EmotionalInsightsService.generateInsights(
      sessions,
      notifier.currentUserId,
      days: days,
    );

    if (sessions.isEmpty) {
      return _EmptyState(colorScheme: colorScheme);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        _PeriodBanner(days: days, colorScheme: colorScheme),
        const SizedBox(height: 16),
        _SummaryCard(summary: summary, colorScheme: colorScheme),
        const SizedBox(height: 20),
        if (trends.isNotEmpty) ...[
          _SectionTitle(title: '📅 Estado de ánimo por sesión', colorScheme: colorScheme),
          const SizedBox(height: 12),
          _MoodTimeline(trends: trends, colorScheme: colorScheme),
          const SizedBox(height: 20),
        ],
        if (frequencies.isNotEmpty) ...[
          _SectionTitle(
              title: '💬 Emociones más mencionadas', colorScheme: colorScheme),
          const SizedBox(height: 12),
          _EmotionBars(frequencies: frequencies, colorScheme: colorScheme),
          const SizedBox(height: 20),
        ],
        if (insights.isNotEmpty) ...[
          _SectionTitle(title: '🔍 Qué he observado', colorScheme: colorScheme),
          const SizedBox(height: 4),
          Text(
            'Solo patrones descriptivos, no diagnósticos.',
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurface.withValues(alpha: 0.45),
            ),
          ),
          const SizedBox(height: 12),
          ...insights.map((i) => _InsightCard(insight: i, colorScheme: colorScheme)),
        ],
        if (sessions.length < 3) ...[
          const SizedBox(height: 12),
          _InsufficientDataCard(colorScheme: colorScheme),
        ],
      ],
    );
  }
}

class _PeriodBanner extends StatelessWidget {
  final int days;
  final ColorScheme colorScheme;

  const _PeriodBanner({required this.days, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF6B4FA0).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_today_rounded,
              size: 14, color: const Color(0xFF6B4FA0)),
          const SizedBox(width: 8),
          Text(
            'Últimos $days días',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF6B4FA0),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final InsightsSummary summary;
  final ColorScheme colorScheme;

  const _SummaryCard({required this.summary, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6B4FA0), Color(0xFF9C6DD8)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6B4FA0).withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Resumen del período',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${summary.sessionCount} sesión${summary.sessionCount != 1 ? 'es' : ''}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (summary.avgMoodLabel != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Ánimo más frecuente: ${summary.avgMoodLabel}',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 16),
          if (summary.avgMoodScore != null)
            _MoodGauge(score: summary.avgMoodScore!),
        ],
      ),
    );
  }
}

class _MoodGauge extends StatelessWidget {
  final double score;

  const _MoodGauge({required this.score});

  String get _emoji {
    if (score >= 0.85) return '😄';
    if (score >= 0.65) return '🙂';
    if (score >= 0.45) return '😐';
    if (score >= 0.25) return '😕';
    if (score >= 0.1) return '😞';
    return '😣';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(_emoji, style: const TextStyle(fontSize: 42)),
        const SizedBox(height: 4),
        Container(
          width: 60,
          height: 6,
          decoration: BoxDecoration(
            color: Colors.white24,
            borderRadius: BorderRadius.circular(3),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: score,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final ColorScheme colorScheme;

  const _SectionTitle({required this.title, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: colorScheme.onSurface,
      ),
    );
  }
}

class _MoodTimeline extends StatelessWidget {
  final List<MoodTrend> trends;
  final ColorScheme colorScheme;

  const _MoodTimeline({required this.trends, required this.colorScheme});

  Color _colorForScore(double score) {
    if (score >= 0.75) return const Color(0xFF388E3C);
    if (score >= 0.45) return const Color(0xFFFFA000);
    return const Color(0xFFD32F2F);
  }

  @override
  Widget build(BuildContext context) {
    final recent = trends.length > 14 ? trends.sublist(trends.length - 14) : trends;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Mini chart
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: recent.map((t) {
                final height = (t.score * 60 + 8).clamp(8.0, 68.0);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Tooltip(
                          message: '${t.mood} ${_formatDate(t.date)}',
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 400),
                            height: height,
                            decoration: BoxDecoration(
                              color: _colorForScore(t.score).withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 12),
          // Legend
          Row(
            children: [
              _LegendDot(color: const Color(0xFF388E3C), label: 'Bien'),
              const SizedBox(width: 12),
              _LegendDot(color: const Color(0xFFFFA000), label: 'Regular'),
              const SizedBox(width: 12),
              _LegendDot(color: const Color(0xFFD32F2F), label: 'Difícil'),
            ],
          ),
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              '${recent.length} sesiones mostradas',
              style: TextStyle(
                fontSize: 11,
                color: colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day}/${d.month}/${d.year}';
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }
}

class _EmotionBars extends StatelessWidget {
  final List<EmotionFrequency> frequencies;
  final ColorScheme colorScheme;

  const _EmotionBars({required this.frequencies, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    final top = frequencies.take(6).toList();
    final colors = [
      const Color(0xFF6B4FA0),
      const Color(0xFF2E7D9A),
      const Color(0xFF388E3C),
      const Color(0xFFFFA000),
      const Color(0xFFD32F2F),
      const Color(0xFF1565C0),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: top.asMap().entries.map((entry) {
          final i = entry.key;
          final ef = entry.value;
          final color = colors[i % colors.length];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        ef.emotion,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      '${(ef.percentage * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '(${ef.count})',
                      style: TextStyle(
                        fontSize: 11,
                        color: colorScheme.onSurface.withValues(alpha: 0.4),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: ef.percentage,
                    backgroundColor: color.withValues(alpha: 0.1),
                    valueColor: AlwaysStoppedAnimation(color),
                    minHeight: 7,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  final EmotionalInsight insight;
  final ColorScheme colorScheme;

  const _InsightCard({required this.insight, required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            insight.pattern,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF6B4FA0),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            insight.observation,
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurface.withValues(alpha: 0.82),
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _InsufficientDataCard extends StatelessWidget {
  final ColorScheme colorScheme;

  const _InsufficientDataCard({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Text('💡', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Con más de 3 sesiones en el período seleccionado '
              'podrás ver patrones e insights más completos.',
              style: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurface.withValues(alpha: 0.65),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final ColorScheme colorScheme;

  const _EmptyState({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('🌱', style: TextStyle(fontSize: 52)),
            const SizedBox(height: 20),
            Text(
              'Aún no hay sesiones',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Comienza a usar H.A.B.L.A. y aquí podrás '
              'explorar los patrones de tus conversaciones.',
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurface.withValues(alpha: 0.6),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
