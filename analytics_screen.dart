import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app/theme.dart';
import '../../core/app_controller.dart';
import '../../core/progression_engine.dart';

class AnalyticsScreen extends StatelessWidget {
  final InroutineController controller;

  const AnalyticsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final levelInfo = controller.levelInfo;
    final streaks = controller.streaks;

    final weeklyCounts = <int>[];
    final weeklyLabels = <String>[];
    final weeklyExp = <int>[];
    const dayNames = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    for (var i = 6; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      final key = ProgressionEngine.toDateKey(d);
      final dayLogs = controller.completions.where((c) => c.dateKey == key).toList();
      weeklyCounts.add(dayLogs.length);
      weeklyExp.add(dayLogs.fold<int>(0, (s, c) => s + c.expAwarded));
      weeklyLabels.add(dayNames[d.weekday - 1]);
    }

    // 30-day cumulative EXP curve
    final cumulative = <int>[];
    var running = 0;
    for (var i = 29; i >= 0; i--) {
      final key = ProgressionEngine.toDateKey(today.subtract(Duration(days: i)));
      running += controller.completions
          .where((c) => c.dateKey == key)
          .fold<int>(0, (s, c) => s + c.expAwarded);
      cumulative.add(running);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        const Text('Personal Analytics', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 6),
        const Text(
          'Computed directly from your stored completion history.',
          style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.9,
          children: [
            _StatTile(context: context, label: 'Completed Tasks', value: '${controller.completions.length}'),
            _StatTile(context: context, label: 'Total EXP', value: '${levelInfo.totalExp}'),
            _StatTile(context: context, label: 'Current Level', value: 'Lv. ${levelInfo.level}'),
            _StatTile(context: context, label: 'Best Streak', value: '${streaks.longest} days'),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: inroutineCardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Last 7 Days Completions', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              SizedBox(
                height: 160,
                child: CustomPaint(
                  painter: _BarChartPainter(values: weeklyCounts, labels: weeklyLabels),
                  size: Size.infinite,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: inroutineCardDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('30-Day Cumulative EXP', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              SizedBox(
                height: 160,
                child: CustomPaint(
                  painter: _LineChartPainter(values: cumulative),
                  size: Size.infinite,
                ),
              ),
            ],
          ),
        ),
        if (controller.completions.isEmpty) ...[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: inroutineCardDecoration(context),
            child: const Text(
              'Complete any task on the Dashboard to populate live analytics.',
              style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
            ),
          ),
        ],
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final BuildContext context;
  final String label;
  final String value;

  const _StatTile({required this.context, required this.label, required this.value});

  @override
  Widget build(BuildContext _) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: inroutineCardDecoration(context, radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  final List<int> values;
  final List<String> labels;

  _BarChartPainter({required this.values, required this.labels});

  @override
  void paint(Canvas canvas, Size size) {
    final maxVal = math.max(1, values.fold<int>(0, math.max));
    final slotW = size.width / values.length;
    final barW = math.min(28.0, slotW * 0.56);
    final chartH = size.height - 24;

    final trackPaint = Paint()..color = const Color(0x1E94A3B8);
    final barPaint = Paint()..color = InroutineColors.blue;

    for (var i = 0; i < values.length; i++) {
      final left = i * slotW + (slotW - barW) / 2;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(left, 0, barW, chartH), const Radius.circular(6)),
        trackPaint,
      );
      final h = (values[i] / maxVal) * chartH;
      if (h > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(left, chartH - h, barW, h),
            const Radius.circular(6),
          ),
          barPaint,
        );
      }
      final tp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(left + (barW - tp.width) / 2, chartH + 6));
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) => oldDelegate.values != values;
}

class _LineChartPainter extends CustomPainter {
  final List<int> values;

  _LineChartPainter({required this.values});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    final maxVal = math.max(1, values.fold<int>(0, math.max));
    final path = Path();
    final stepX = values.length > 1 ? size.width / (values.length - 1) : size.width;

    for (var i = 0; i < values.length; i++) {
      final x = i * stepX;
      final y = size.height - 8 - ((values[i] / maxVal) * (size.height - 18));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final stroke = Paint()
      ..color = InroutineColors.violet
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(covariant _LineChartPainter oldDelegate) => oldDelegate.values != values;
}
