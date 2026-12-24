import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/tr.dart';
import '../../routing/driver_routes.dart';
import '../../routing/routes.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_theme.dart';
import '../app_icon.dart';
import '../app_icons.dart';
import '../app_screen.dart';
import '../buttons.dart';
import '../tr_text.dart';
import 'driver_nav.dart';
import 'driver_values.dart';

/// Page of the driver app: teal header, scrolling body, and a footer or the
/// tab bar.
class DriverPage extends StatelessWidget {
  const DriverPage({
    super.key,
    required this.children,
    this.title,
    this.subtitle,
    this.parent,
    this.actions = const [],
    this.header,
    this.footer = const [],
    this.tab,
    this.unread = true,
    this.values = const {},
    this.top = 20,
    this.bodyPadding,
  });

  final List<Widget> children;

  /// Leave it out for pages without a header.
  final String? title;
  final String? subtitle;

  /// Where Back goes when no page is behind this one. Without it, no Back
  /// button is shown.
  final String? parent;
  final List<Widget> actions;

  /// Replaces the normal header.
  final Widget? header;
  final List<Widget> footer;
  final DriverTab? tab;

  /// Shows the dot on the Notifications tab.
  final bool unread;

  /// Starting choices of the page.
  final Map<String, Object> values;

  /// Space above the first child.
  final double top;
  final EdgeInsets? bodyPadding;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final hasHeader = header != null || title != null;
    final hasBottom = footer.isNotEmpty || tab != null;
    final page = Scaffold(
      body: Column(
        children: [
          if (header != null)
            header!
          else if (title != null)
            HeaderBand(
              child: HeaderRow(
                title: title!,
                subtitle: subtitle,
                showBack: parent != null,
                onBack: parent == null
                    ? null
                    : () => driverBack(context, parent!),
                actions: actions,
              ),
            ),
          Expanded(
            child: ScrollBody(
              padding: bodyPadding ??
                  EdgeInsets.fromLTRB(
                    AppTheme.margin,
                    hasHeader ? top : safe.top + top,
                    AppTheme.margin,
                    hasBottom ? 24 : safe.bottom + 24,
                  ),
              children: children,
            ),
          ),
          if (footer.isNotEmpty) DriverFooter(children: footer),
          if (tab != null) DriverTabBar(active: tab!, unread: unread),
        ],
      ),
    );
    return DriverForm(
      values: values,
      child: hasHeader
          ? page
          : AnnotatedRegion<SystemUiOverlayStyle>(
              value: AppTheme.pageOverlay,
              child: page,
            ),
    );
  }
}

/// Buttons on a raised panel at the bottom of the page.
class DriverFooter extends StatelessWidget {
  const DriverFooter({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return FooterPanel(
      raised: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: spaced(children, 10),
      ),
    );
  }
}

/// Puts [gap] between the widgets of a column.
List<Widget> spaced(List<Widget> children, double gap) => [
      for (var i = 0; i < children.length; i++) ...[
        if (i > 0 && gap > 0) SizedBox(height: gap),
        children[i],
      ],
    ];

/// A round button on the teal header.
class HeaderAction extends StatelessWidget {
  const HeaderAction(
    this.icon,
    this.label, {
    super.key,
    this.to,
    this.say,
    this.badge = false,
  });

  final AppIconData icon;
  final String label;
  final String? to;
  final String? say;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return CircleButton.onBand(
      icon,
      label: label,
      badge: badge,
      onTap: driverTap(context, to: to, say: say) ?? () {},
    );
  }
}

enum DriverTab {
  home('Home', AppIcons.home, DriverRoutes.home),
  trips('Trips', AppIcons.route, DriverRoutes.tripsActive),
  earnings('Earnings', AppIcons.cash, DriverRoutes.earnings),
  notifications('Notifications', AppIcons.bell, DriverRoutes.notifications),
  profile('Profile', AppIcons.user, DriverRoutes.profile);

  const DriverTab(this.label, this.icon, this.route);

  final String label;
  final AppIconData icon;
  final String route;
}

/// Home, Trips, Earnings, Notifications and Profile.
class DriverTabBar extends StatelessWidget {
  const DriverTabBar({super.key, required this.active, this.unread = true});

  final DriverTab active;
  final bool unread;

  void _open(BuildContext context, DriverTab tab) {
    if (tab == DriverTab.home) {
      restartAt(context, tab.route);
      return;
    }
    // Home stays at the bottom of the stack.
    Navigator.of(context).pushNamedAndRemoveUntil(
      tab.route,
      (page) =>
          page.settings.name == DriverRoutes.home ||
          page.settings.name == DriverRoutes.homeOffline,
    );
  }

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(8, 10, 8, safeBottom > 0 ? safeBottom : 10),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: AppShadows.sheet,
      ),
      child: Row(
        children: [
          for (final tab in DriverTab.values)
            Expanded(child: _tab(context, tab)),
        ],
      ),
    );
  }

  Widget _tab(BuildContext context, DriverTab tab) {
    final on = tab == active;
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: on ? null : () => _open(context, tab),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 52,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: on ? AppColors.emerald : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: AppIcon(
                      tab.icon,
                      size: 23,
                      stroke: 1.9,
                      color: on ? AppColors.deepTeal : AppColors.textSoft,
                    ),
                  ),
                  if (tab == DriverTab.notifications && unread)
                    const Positioned(
                      top: 3,
                      right: 12,
                      child: NotificationDot(),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: TrText(
                  tab.label,
                  maxLines: 1,
                  style: on
                      ? AppText.semi(12, color: AppColors.tealInk)
                      : AppText.medium(12, color: AppColors.textSoft),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A question or a result on a sheet, over the page it belongs to.
class DriverDialogPage extends StatelessWidget {
  const DriverDialogPage({
    super.key,
    required this.under,
    required this.title,
    required this.text,
    required this.children,
    this.icon,
    this.tone = Tone.emerald,
    this.values = const {},
  });

  /// The page behind the sheet. It cannot be used while the sheet is open.
  final Widget under;
  final AppIconData? icon;
  final Tone tone;
  final String title;
  final String text;
  final List<Widget> children;
  final Map<String, Object> values;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    final size = MediaQuery.sizeOf(context);
    return DriverForm(
      values: values,
      child: Material(
        color: AppColors.cream,
        child: Stack(
          children: [
            Positioned.fill(
              child: ExcludeSemantics(child: IgnorePointer(child: under)),
            ),
            const Positioned.fill(
              child: ColoredBox(color: Color(0x9E072829)),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                label: tr(title),
                child: Container(
                  constraints: BoxConstraints(
                    maxHeight: size.height - safe.top - 24,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(30)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Material(
                    type: MaterialType.transparency,
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(
                        AppTheme.margin,
                        26,
                        AppTheme.margin,
                        safe.bottom + MediaQuery.viewInsetsOf(context).bottom + 12,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: spaced(
                          [
                            if (icon != null)
                              Center(
                                child: IconTile(
                                  icon!,
                                  tone: tone,
                                  size: 68,
                                  radius: 24,
                                ),
                              ),
                            TrText(
                              title,
                              textAlign: TextAlign.center,
                              style: AppText.bold(22),
                            ),
                            TrText(
                              text,
                              textAlign: TextAlign.center,
                              style: AppText.regular(15, height: 1.5),
                            ),
                            ...children,
                          ],
                          12,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
