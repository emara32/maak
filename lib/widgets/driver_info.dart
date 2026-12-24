import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/tr.dart';
import '../maps/places.dart';
import '../routing/routes.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'app_icons.dart';
import 'app_screen.dart';
import 'buttons.dart';
import 'cards.dart';
import 'live_map.dart';
import 'tr_text.dart';

/// Shown until the app is connected to a phone or calling service.
void callDriver(BuildContext context) =>
    showMessage(context, 'Calling Ahmed Mohamed…');

/// Driver portrait, name and vehicle, with call and message buttons.
class DriverContactRow extends StatelessWidget {
  const DriverContactRow({super.key, required this.detail, this.rating});

  final String detail;
  final String? rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Avatar('avatar_driver', size: 44, label: 'Ahmed Mohamed'),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrText('Ahmed Mohamed', style: AppText.semi(15)),
              Row(
                children: [
                  if (rating != null) ...[
                    const AppIcon(
                      AppIcons.starSolid,
                      size: 12,
                      color: AppColors.gold,
                    ),
                    const SizedBox(width: 4),
                    Text('$rating · ', style: AppText.semi(12.5)),
                  ],
                  Flexible(child: TrText(detail, style: AppText.regular(12.5))),
                ],
              ),
            ],
          ),
        ),
        CircleButton(
          AppIcons.phone,
          label: 'Call Ahmed',
          background: AppColors.emerald,
          color: AppColors.deepTeal,
          onTap: () => callDriver(context),
        ),
        const SizedBox(width: 12),
        CircleButton(
          AppIcons.chat,
          label: 'Message Ahmed',
          background: AppColors.turquoiseTint,
          color: AppColors.turquoiseText,
          onTap: () => go(context, Routes.comms),
        ),
      ],
    );
  }
}

/// Full-screen map with a white bar on top and a sheet at the bottom.
class MapPage extends StatelessWidget {
  const MapPage({
    super.key,
    required this.map,
    required this.bar,
    required this.sheet,
    this.controls = const [],
  });

  final Widget map;
  final Widget bar;
  final Widget sheet;

  /// Positioned buttons between the bar and the sheet.
  final List<Widget> controls;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.pageOverlay,
      child: Scaffold(
        backgroundColor: AppColors.mapLand,
        body: Stack(
          children: [
            Positioned.fill(child: map),
            Column(
              children: [
                Container(
                  margin: EdgeInsets.fromLTRB(24, top + 6, 24, 0),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppShadows.floating,
                  ),
                  child: bar,
                ),
                Expanded(
                  child: Stack(
                    children: [
                      const PositionedDirectional(
                        bottom: 2,
                        start: 6,
                        child: MapCredit(),
                      ),
                      ...controls,
                    ],
                  ),
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: size.height * 0.62),
                  child: sheet,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// White sheet over a map, with a small handle that can be tapped.
class MapSheet extends StatelessWidget {
  const MapSheet({
    super.key,
    required this.children,
    this.onHandleTap,
    this.handleLabel,
  });

  final List<Widget> children;
  final VoidCallback? onHandleTap;
  final String? handleLabel;

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final handle = SizedBox(
      height: 26,
      child: Center(
        child: Container(
          width: 44,
          height: 5,
          decoration: BoxDecoration(
            color: AppColors.fieldLine,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
    return Container(
      padding: EdgeInsets.fromLTRB(24, 2, 24, safeBottom + 10),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: AppShadows.sheet,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onHandleTap == null)
            handle
          else
            Semantics(
              button: true,
              label: tr(handleLabel ?? ''),
              child: InkWell(onTap: onHandleTap, child: handle),
            ),
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A street map across the top of the page. [scale] zooms it.
class MapBackground extends StatelessWidget {
  const MapBackground(
    this.name, {
    super.key,
    required this.aspectRatio,
    required this.label,
    this.scale = 1,
  });

  final String name;
  final double aspectRatio;
  final String label;

  /// Size of the drawn map. The live map is zoomed with [MapRemote].
  final double scale;

  @override
  Widget build(BuildContext context) {
    final scene = MapScene.byName[name];
    if (LiveMap.enabled && scene != null) {
      return LiveMap(
        scene,
        label: label,
        routeColor: AppColors.emerald,
        page: true,
      );
    }
    return ClipRect(
      child: ColoredBox(
        color: AppColors.mapLand,
        child: LayoutBuilder(
          builder: (context, box) {
            final width = box.maxWidth;
            final height = width / aspectRatio;
            return OverflowBox(
              alignment: Alignment.topCenter,
              minHeight: height,
              maxHeight: height,
              child: AnimatedScale(
                scale: scale,
                duration: const Duration(milliseconds: 250),
                child: Art(
                  name,
                  width: width,
                  height: height,
                  fit: BoxFit.cover,
                  label: label,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Rounded map picture inside a page.
class MapPreview extends StatelessWidget {
  const MapPreview(
    this.name, {
    super.key,
    required this.label,
    this.height = 130,
    this.badge,
  });

  final String name;
  final String label;
  final double height;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final scene = MapScene.byName[name];
    return Container(
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (LiveMap.enabled && scene != null)
            LiveMap(scene, label: label, routeColor: AppColors.emerald)
          else
            Art(name, fit: BoxFit.cover, label: label),
          if (badge != null)
            PositionedDirectional(top: 10, start: 10, child: badge!),
        ],
      ),
    );
  }
}

/// Plus and minus buttons on maps.
class ZoomControls extends StatelessWidget {
  const ZoomControls({super.key, required this.onIn, required this.onOut});

  final VoidCallback onIn;
  final VoidCallback onOut;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.floating,
      ),
      child: Column(
        children: [
          CircleButton(
            AppIcons.plus,
            label: 'Zoom in',
            size: 52,
            radius: 16,
            onTap: onIn,
          ),
          Container(width: 32, height: 1, color: AppColors.border),
          CircleButton(
            AppIcons.minus,
            label: 'Zoom out',
            size: 52,
            radius: 16,
            onTap: onOut,
          ),
        ],
      ),
    );
  }
}

/// Card with the facts of the trip that is running.
class TripFacts extends StatelessWidget {
  const TripFacts({super.key, required this.title, required this.facts});

  final String title;
  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: TrText(title, style: AppText.semi(15.5))),
              const Pill('Trip in Progress', dot: true, size: 13),
            ],
          ),
          const SizedBox(height: 8),
          TwoColumns(
            children: [
              for (final (label, value) in facts) LabelValue(label, value),
            ],
          ),
        ],
      ),
    );
  }
}
