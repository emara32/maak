import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../l10n/tr.dart';
import '../../maps/places.dart';
import '../../settings/app_settings.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../app_icons.dart';
import '../app_screen.dart';
import '../buttons.dart';
import '../live_map.dart';
import '../motion.dart';
import '../tr_text.dart';
import 'driver_nav.dart';
import 'driver_values.dart';
import '../app_icon.dart';
import '../../routing/driver_routes.dart';
import 'driver_page.dart';

enum MarkKind { place, end, busy, van }

/// Something drawn on a [DriverMap], in map units.
class MapMark {
  const MapMark(this.x, this.y, this.label, [this.kind = MarkKind.place]);

  /// The driver's own vehicle.
  const MapMark.van(this.x, this.y)
      : label = '',
        kind = MarkKind.van;

  final double x;
  final double y;
  final String label;
  final MarkKind kind;
}

/// The map of a driver screen: the live map of [scene], or a drawn street map
/// in the colours of the current appearance.
class DriverMap extends StatelessWidget {
  const DriverMap({
    super.key,
    required this.scene,
    required this.label,
    this.width,
    this.height,
    this.area = const Size(440, 480),
    this.marks = const [],
    this.route = const [],
    this.routeColor = AppColors.turquoise,
    this.busy = const [],
    this.names = true,
    this.shift = 0,
  });

  final MapScene scene;

  /// Read by screen readers.
  final String label;
  final double? width;
  final double? height;

  /// The part of the map to show. It always fills the widget.
  final Size area;
  final List<MapMark> marks;
  final List<Offset> route;
  final Color routeColor;

  /// Busy areas: x, y, radius and strength.
  final List<(double, double, double, double)> busy;

  /// Shows the small street names.
  final bool names;

  /// Moves the map down, in map units.
  final double shift;

  @override
  Widget build(BuildContext context) {
    if (LiveMap.enabled) {
      return SizedBox(
        width: width,
        height: height,
        child: LiveMap(
          scene,
          label: label,
          routeColor: routeColor,
          page:
              context.findAncestorWidgetOfExactType<DriverMapPage>() != null,
        ),
      );
    }
    return Semantics(
      image: true,
      label: tr(label),
      child: ClipRect(
        child: CustomPaint(
          painter: _MapPainter(this),
          child: SizedBox(width: width, height: height),
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.map);

  final DriverMap map;

  static const _columns = <double>[-20, 86, 196, 300, 398];
  static const _rows = <double>[-206, -106, -10, 92, 196, 292, 390, 490, 590];

  @override
  void paint(Canvas canvas, Size size) {
    final area = map.area;
    final scale = math.max(size.width / area.width, size.height / area.height);
    canvas.drawRect(Offset.zero & size, _fill(AppColors.mapLand));
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(
      (size.width - area.width * scale) / 2,
      (size.height - area.height * scale) / 2,
    );
    canvas.scale(scale);
    canvas.translate(0, map.shift);
    _blocks(canvas);
    _streets(canvas, area);
    if (map.route.length > 1) _route(canvas);
    for (final (x, y, radius, strength) in map.busy) {
      canvas.drawCircle(
        Offset(x, y),
        radius,
        _fill(AppColors.gold.withAlpha((255 * strength).round())),
      );
    }
    for (final mark in map.marks) {
      mark.kind == MarkKind.van ? _van(canvas, mark) : _label(canvas, mark);
    }
    canvas.restore();
  }

  Paint _fill(Color color) => Paint()..color = color;

  Paint _line(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _blocks(Canvas canvas) {
    void block(double x, double y, double width, double height, Color color) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, width, height),
          const Radius.circular(6),
        ),
        _fill(color),
      );
    }

    for (var a = 0; a < _columns.length; a++) {
      for (var c = 0; c < _rows.length; c++) {
        final x = _columns[a] + 16;
        final y = _rows[c] + 16;
        if (a == 2 && c == 4) {
          block(x, y, 78, 66, AppColors.mapPark);
          continue;
        }
        switch ((a * 7 + (c - 2) * 5) % 4) {
          case 1:
            block(x, y, 34, 66, AppColors.mapBlock);
            block(x + 42, y, 36, 66, AppColors.mapBlock);
          case 2:
            block(x, y, 78, 28, AppColors.mapBlock);
            block(x, y + 36, 78, 30, AppColors.mapBlock);
          default:
            block(x, y, 78, 66, AppColors.mapBlock);
        }
      }
    }
  }

  void _streets(Canvas canvas, Size area) {
    canvas.drawLine(
      const Offset(-20, 470),
      const Offset(460, 110),
      _line(AppColors.mapRoad, 16),
    );
    for (var i = 1; i < _columns.length; i++) {
      final x = _columns[i] - 2;
      canvas.drawLine(
        Offset(x, -220),
        Offset(x, area.height + 220),
        _line(AppColors.mapRoad, i.isEven ? 12 : 8),
      );
    }
    for (var i = 1; i < _rows.length; i++) {
      final y = _rows[i] - 2;
      canvas.drawLine(
        Offset(-20, y),
        Offset(area.width + 20, y),
        _line(AppColors.mapRoad, i.isEven ? 12 : 8),
      );
    }
    _text(canvas, 'El Nasr St', const Offset(222, 194));
    _text(canvas, 'Family Park', const Offset(222, 250));
    if (map.names) {
      _text(canvas, 'Makram Ebeid St', const Offset(14, 88));
      _text(canvas, 'Mostafa El Nahas St', const Offset(58, 386));
    }
  }

  TextPainter _write(String text, double size, FontWeight weight, Color color) {
    final arabic = AppSettings.instance.isArabic;
    return TextPainter(
      text: TextSpan(
        text: tr(text),
        style: TextStyle(
          fontFamily: AppText.family,
          fontFamilyFallback: AppText.fallback,
          fontSize: size,
          fontWeight: weight,
          color: color,
        ),
      ),
      textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
    )..layout();
  }

  /// A street name that stands on [baseline].
  void _text(Canvas canvas, String text, Offset baseline) {
    final painter = _write(text, 10.5, FontWeight.w500, AppColors.mapText);
    painter.paint(canvas, baseline.translate(0, -painter.height + 3));
  }

  void _route(Canvas canvas) {
    final path = Path()..moveTo(map.route.first.dx, map.route.first.dy);
    for (final point in map.route.skip(1)) {
      path.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(path, _line(AppColors.onDark, 11));
    canvas.drawPath(path, _line(map.routeColor, 6.5));
  }

  void _label(Canvas canvas, MapMark mark) {
    final (Color back, Color ink) = switch (mark.kind) {
      MarkKind.end => (const Color(0xFF07585A), AppColors.onDark),
      MarkKind.busy => (AppColors.gold, AppColors.deepTeal),
      _ => (AppColors.emerald, AppColors.deepTeal),
    };
    final text = _write(mark.label, 12.5, FontWeight.w600, ink);
    final at = Offset(mark.x, mark.y);
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - 7, at.dy + 13)
        ..lineTo(at.dx, at.dy + 23)
        ..lineTo(at.dx + 7, at.dy + 13)
        ..close(),
      _fill(back),
    );
    final box = RRect.fromRectAndRadius(
      Rect.fromCenter(center: at, width: text.width + 22, height: 28),
      const Radius.circular(14),
    );
    canvas.drawRRect(box, _fill(back));
    canvas.drawRRect(box, _line(AppColors.onDark, 2));
    text.paint(canvas, at.translate(-text.width / 2, -text.height / 2));
  }

  void _van(Canvas canvas, MapMark mark) {
    final at = Offset(mark.x, mark.y);
    canvas.drawCircle(at, 34, _fill(AppColors.turquoise.withAlpha(46)));
    final box = RRect.fromRectAndRadius(
      Rect.fromCenter(center: at, width: 40, height: 40),
      const Radius.circular(13),
    );
    canvas.drawRRect(box, _fill(const Color(0xFF07585A)));
    canvas.drawRRect(box, _line(AppColors.onDark, 3));
    canvas.drawPath(
      Path()
        ..moveTo(at.dx - 11, at.dy + 5)
        ..lineTo(at.dx - 11, at.dy - 7)
        ..lineTo(at.dx + 4, at.dy - 7)
        ..lineTo(at.dx + 11, at.dy)
        ..lineTo(at.dx + 11, at.dy + 5)
        ..close()
        ..moveTo(at.dx + 2, at.dy - 7)
        ..lineTo(at.dx + 2, at.dy)
        ..lineTo(at.dx + 11, at.dy),
      _line(AppColors.onDark, 2),
    );
    for (final x in const [-6.0, 6.0]) {
      canvas.drawCircle(at.translate(x, 6), 2.8, _fill(AppColors.gold));
    }
  }

  // The app is built again when the language or the appearance changes.
  @override
  bool shouldRepaint(_MapPainter oldDelegate) => oldDelegate.map != map;
}

/// Full-screen map with a bar on top and a sheet at the bottom.
class DriverMapPage extends StatelessWidget {
  const DriverMapPage({
    super.key,
    required this.map,
    required this.bar,
    required this.children,
    this.sos = false,
    this.values = const {},
  });

  final Widget map;
  final Widget bar;

  /// The contents of the sheet.
  final List<Widget> children;

  /// Shows the SOS and Recenter buttons over the map.
  final bool sos;
  final Map<String, Object> values;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);
    return DriverForm(
      values: values,
      child: Scaffold(
        backgroundColor: AppColors.mapLand,
        body: Stack(
          children: [
            Positioned.fill(child: map),
            Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppTheme.margin,
                    safe.top + 6,
                    AppTheme.margin,
                    0,
                  ),
                  child: bar,
                ),
                Expanded(
                  child: Stack(
                    children: [
                      const PositionedDirectional(
                        bottom: 1,
                        start: 6,
                        child: MapCredit(),
                      ),
                      if (sos) ...const [
                        PositionedDirectional(
                          bottom: 18,
                          start: AppTheme.margin,
                          child: SosButton(),
                        ),
                        PositionedDirectional(
                          bottom: 18,
                          end: AppTheme.margin,
                          child: LocateButton(),
                        ),
                      ],
                    ],
                  ),
                ),
                Container(
                  constraints: BoxConstraints(maxHeight: size.height * 0.62),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: AppShadows.sheet,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Material(
                    type: MaterialType.transparency,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        AppTheme.margin,
                        10,
                        AppTheme.margin,
                        safe.bottom + 10,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: spaced(
                          [
                            Center(
                              child: Container(
                                width: 44,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: AppColors.fieldLine,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                            ...children,
                          ],
                          12,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SosButton extends StatelessWidget {
  const SosButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: tr('Emergency SOS'),
      excludeSemantics: true,
      child: Material(
        color: AppColors.emergency,
        elevation: 4,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => openDriver(context, DriverRoutes.sos),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppIcon(
                  AppIcons.shieldAlert,
                  size: 20,
                  color: AppColors.onDark,
                ),
                const SizedBox(width: 8),
                Text(
                  'SOS',
                  style: AppText.bold(16, color: AppColors.onDark),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LocateButton extends StatelessWidget {
  const LocateButton({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CircleButton(
      AppIcons.locate,
      label: 'Recenter map',
      size: size,
      color: AppColors.turquoiseText,
      shadow: true,
      onTap: () {
        MapRemote.instance.recenter();
        showMessage(context, 'Map centred on your vehicle.');
      },
    );
  }
}

/// White bar with a live dot, shown over a map.
class LiveBar extends StatelessWidget {
  const LiveBar(this.title, {super.key, this.subtitle, this.color});

  final String title;
  final String? subtitle;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.floating,
      ),
      child: Row(
        children: [
          LiveDot(size: 24, color: color ?? AppColors.emerald),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TrText(title, style: AppText.semi(16.5)),
                if (subtitle != null)
                  TrText(subtitle!, style: AppText.regular(13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The next turn, on dark teal so it can be read at a glance.
class TurnCard extends StatelessWidget {
  const TurnCard(
    this.distance,
    this.instruction, {
    super.key,
    required this.start,
    required this.end,
    this.icon = AppIcons.turnRight,
  });

  final String distance;
  final String instruction;

  /// Small text at the start and end of the lower line.
  final String start;
  final String end;
  final AppIconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.darkTeal,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppShadows.floating,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                IconTile(icon, filled: true, size: 54, radius: 16),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TrText(
                        distance,
                        style: AppText.bold(25, color: AppColors.onDark),
                      ),
                      TrText(
                        instruction,
                        style: AppText.medium(14.5, color: AppColors.onBand),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            color: AppColors.deepTeal,
            child: Row(
              children: [
                Expanded(
                  child: TrText(
                    start,
                    style: AppText.medium(13.5, color: AppColors.onBand),
                  ),
                ),
                const SizedBox(width: 10),
                TrText(
                  end,
                  style: AppText.semi(13.5, color: AppColors.onDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
