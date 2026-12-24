import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/tr.dart';
import '../routing/routes.dart';
import '../settings/access.dart';
import '../settings/app_settings.dart';
import '../settings/voice.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import 'app_icon.dart';
import 'app_icons.dart';
import 'buttons.dart';
import 'tr_text.dart';

/// Dark teal header that runs under the status bar.
class HeaderBand extends StatelessWidget {
  const HeaderBand({super.key, required this.child, this.bottom = 20});

  final Widget child;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
        child: ColoredBox(
          color: AppColors.darkTeal,
          child: Stack(
            children: [
              const Decor(
                'header_arcs',
                width: 230,
                height: 150,
                top: 0,
                right: 0,
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppTheme.margin,
                  top + 8,
                  AppTheme.margin,
                  bottom,
                ),
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Back button, title, subtitle and actions for [HeaderBand].
class HeaderRow extends StatelessWidget {
  const HeaderRow({
    super.key,
    required this.title,
    this.subtitle,
    this.showBack = true,
    this.backIcon = AppIcons.arrowBack,
    this.leading,
    this.actions = const [],
    this.onBack,
  });

  final String title;
  final String? subtitle;
  final bool showBack;

  /// Replaces the normal way back.
  final VoidCallback? onBack;
  final AppIconData backIcon;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          if (showBack) ...[
            CircleButton.onBand(
              backIcon,
              label: 'Back',
              onTap: onBack ?? () => goBack(context),
            ),
            const SizedBox(width: 12),
          ],
          if (leading != null) ...[leading!, const SizedBox(width: 10)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: _titleText(),
                ),
                if (subtitle != null)
                  TrText(
                    subtitle!,
                    style: AppText.regular(13, color: AppColors.onBand),
                  ),
              ],
            ),
          ),
          for (final action in actions) ...[const SizedBox(width: 10), action],
        ],
      ),
    );
  }

  Widget _titleText() {
    final text = TrText(title, style: AppText.bold(21, color: AppColors.onDark));
    if (title.contains(' ')) return text;
    // A single long word shrinks on narrow phones and never breaks.
    return FittedBox(fit: BoxFit.scaleDown, child: text);
  }
}

/// Standard page: header band, scrolling body, optional footer or tab bar.
class AppScreen extends StatelessWidget {
  const AppScreen({
    super.key,
    required this.children,
    this.title,
    this.subtitle,
    this.showBack = true,
    this.backIcon = AppIcons.arrowBack,
    this.leading,
    this.actions = const [],
    this.footer,
    this.whiteFooter = false,
    this.tab,
    this.center = false,
    this.decor,
  });

  final List<Widget> children;
  final String? title;
  final String? subtitle;
  final bool showBack;
  final AppIconData backIcon;
  final Widget? leading;
  final List<Widget> actions;

  /// Stays at the bottom while the body scrolls.
  final Widget? footer;

  /// Footer on a raised white panel.
  final bool whiteFooter;

  /// Index of the active tab. Leave it out to hide the tab bar.
  final int? tab;

  /// Centres the children when they are shorter than the page.
  final bool center;
  final Decor? decor;

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final hasBottom = footer != null || tab != null;
    return Scaffold(
      body: Stack(
        children: [
          if (decor != null) decor!,
          Column(
            children: [
              HeaderBand(
                child: HeaderRow(
                  title: title ?? '',
                  subtitle: subtitle,
                  showBack: showBack,
                  backIcon: backIcon,
                  leading: leading,
                  actions: actions,
                ),
              ),
              Expanded(
                child: ScrollBody(
                  center: center,
                  padding: EdgeInsets.fromLTRB(
                    AppTheme.margin,
                    20,
                    AppTheme.margin,
                    hasBottom ? 24 : safeBottom + 24,
                  ),
                  children: children,
                ),
              ),
              if (footer != null)
                FooterPanel(raised: whiteFooter, child: footer!),
              if (tab != null) AppTabBar(index: tab!),
            ],
          ),
        ],
      ),
    );
  }
}

/// Scrolls when needed and fills the page when not.
class ScrollBody extends StatelessWidget {
  const ScrollBody({
    super.key,
    required this.children,
    required this.padding,
    this.center = false,
  });

  final List<Widget> children;
  final EdgeInsets padding;
  final bool center;

  @override
  Widget build(BuildContext context) {
    if (!center) {
      return SingleChildScrollView(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final room = box.maxHeight - padding.vertical;
        return SingleChildScrollView(
          padding: padding,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: room > 0 ? room : 0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: children,
            ),
          ),
        );
      },
    );
  }
}

class FooterPanel extends StatelessWidget {
  const FooterPanel({super.key, required this.child, this.raised = false});

  final Widget child;
  final bool raised;

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppTheme.margin,
        raised ? 14 : 8,
        AppTheme.margin,
        safeBottom + 10,
      ),
      decoration: raised
          ? const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: AppShadows.sheet,
            )
          : null,
      child: child,
    );
  }
}

/// Home, My Trips, Notifications and Profile.
class AppTabBar extends StatelessWidget {
  const AppTabBar({super.key, required this.index});

  final int index;

  static const _tabs = [
    ('Home', AppIcons.home, AppIcons.homeFilled, Routes.home),
    ('My Trips', AppIcons.route, AppIcons.route, Routes.trips),
    (
      'Notifications',
      AppIcons.bell,
      AppIcons.bellFilled,
      Routes.notifications
    ),
    ('Profile', AppIcons.user, AppIcons.userFilled, Routes.profile),
  ];

  @override
  Widget build(BuildContext context) {
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return Container(
      padding: EdgeInsets.fromLTRB(14, 10, 14, safeBottom > 0 ? safeBottom : 10),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: AppShadows.sheet,
      ),
      child: Row(
        children: [
          for (var i = 0; i < _tabs.length; i++)
            Expanded(child: _tab(context, i)),
        ],
      ),
    );
  }

  Widget _tab(BuildContext context, int i) {
    final (label, icon, activeIcon, route) = _tabs[i];
    final on = i == index;
    return Semantics(
      button: true,
      selected: on,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: on ? null : () => goToTab(context, route),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 56,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: on ? AppColors.emerald : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: AppIcon(
                      on ? activeIcon : icon,
                      size: 23,
                      stroke: 1.9,
                      color: on ? AppColors.deepTeal : AppColors.textSoft,
                    ),
                  ),
                  if (route == Routes.notifications)
                    const Positioned(
                      top: 3,
                      right: 14,
                      child: NotificationDot(),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              // Large text shrinks to the tab instead of being cut.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: TrText(
                  label,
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

/// Page without a header band, such as login and registration.
class OpenScreen extends StatelessWidget {
  const OpenScreen({
    super.key,
    required this.children,
    this.footer,
    this.decor = const [],
    this.top = 20,
  });

  final List<Widget> children;
  final Widget? footer;
  final List<Decor> decor;
  final double top;

  @override
  Widget build(BuildContext context) {
    final safe = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.pageOverlay,
      child: Scaffold(
        body: Stack(
          children: [
            ...decor,
            Padding(
              padding: EdgeInsets.only(top: safe.top),
              child: Column(
                children: [
                  Expanded(
                    child: ScrollBody(
                      padding: EdgeInsets.fromLTRB(
                        AppTheme.margin,
                        top,
                        AppTheme.margin,
                        footer == null ? safe.bottom + 24 : 24,
                      ),
                      children: children,
                    ),
                  ),
                  if (footer != null) FooterPanel(child: footer!),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Short message at the bottom of the screen.
void showMessage(BuildContext context, String text) {
  final access = AppSettings.instance.access;
  if (access.has(Access.spokenNotifications)) Voice.speak(tr(text));
  if (access.has(Access.visualNotifications)) _flash(context);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.deepTeal,
        duration: Duration(
          milliseconds: access.has(Access.moreTime) ? 10000 : 3200,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        content: Row(
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppColors.gold,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TrText(
                text,
                style: AppText.medium(14, color: AppColors.onDark),
              ),
            ),
          ],
        ),
      ),
    );
}

/// One soft gold frame around the screen, for people who do not hear alerts.
/// It fades once and never blinks.
void _flash(BuildContext context) {
  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;
  HapticFeedback.mediumImpact();
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (context) => IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 1, end: 0),
        duration: const Duration(milliseconds: 1800),
        onEnd: entry.remove,
        builder: (context, strength, _) => DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.gold.withAlpha((255 * strength).round()),
              width: 12,
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    ),
  );
  overlay.insert(entry);
}
