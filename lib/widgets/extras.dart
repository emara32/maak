import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'tr_text.dart';

/// Numbered heading.
class StepTitle extends StatelessWidget {
  const StepTitle(this.number, this.title, {super.key});

  final int number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.darkTeal,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: AppText.semi(14, color: AppColors.onDark, height: 1.1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            header: true,
            child: TrText(title, style: AppText.semi(18)),
          ),
        ),
      ],
    );
  }
}

/// Box with a dashed outline, used for uploads and "add" actions.
class DashedBox extends StatelessWidget {
  const DashedBox({
    super.key,
    required this.child,
    this.height,
    this.onTap,
    this.color = AppColors.neutralSoft,
    this.padding = const EdgeInsets.all(10),
  });

  final Widget child;
  final double? height;
  final VoidCallback? onTap;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final body = CustomPaint(
      foregroundPainter: _DashPainter(),
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height ?? 0),
            child: Padding(padding: padding, child: Center(child: child)),
          ),
        ),
      ),
    );
    return onTap == null ? body : Semantics(button: true, child: body);
  }
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.borderStrong
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    final outline = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.8),
          const Radius.circular(18),
        ),
      );
    for (final metric in outline.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += 10) {
        canvas.drawPath(metric.extractPath(at, at + 6), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashPainter oldDelegate) => false;
}

/// The MA'AK logo in a rounded square.
class LogoTile extends StatelessWidget {
  const LogoTile({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.27),
      child: Image.asset(
        'assets/images/logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        semanticLabel: "MA'AK",
      ),
    );
  }
}
