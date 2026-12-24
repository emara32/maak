import 'package:flutter/material.dart';

import '../../routing/driver_routes.dart';
import '../../services/auth_service.dart';
import '../../widgets/widgets.dart';

/// 04 - Customer login
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LoginForm(
      art: 'friends',
      artRatio: 400 / 187,
      artLabel: "The MA'AK friends together beside an accessible van",
      decor: const Decor(
        'login_right',
        width: 190,
        height: 160,
        bottom: -70,
        right: -60,
      ),
      title: 'Welcome Back',
      subtitle: 'Your accessible journey starts here.',
      fieldIcon: AppIcons.user,
      question: "Don't have an account?",
      createLabel: 'Create Account',
      onCreate: () => go(context, Routes.register),
      onLogin: () => restartAt(context, Routes.home),
      onForgot: () => showMessage(
        context,
        "We'll email you a link to reset your password.",
      ),
    );
  }
}

/// 06 - Driver login
class DriverLoginScreen extends StatelessWidget {
  const DriverLoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LoginForm(
      art: 'driver_van',
      artRatio: 336 / 154,
      artLabel: "A smiling MA'AK driver waving beside an accessible van",
      decor: const Decor(
        'driver_right',
        width: 190,
        height: 160,
        bottom: -70,
        right: -60,
      ),
      title: 'Welcome Back, Driver',
      subtitle: "Ready to make someone's journey better today?",
      fieldIcon: AppIcons.mail,
      question: "New to MA'AK?",
      createLabel: 'Create Driver Account',
      onCreate: () => go(context, Routes.driverRegister),
      onLogin: () => restartAt(context, DriverRoutes.homeOffline),
      onForgot: () => go(context, DriverRoutes.forgotPassword),
    );
  }
}

/// Shared by both login screens.
class LoginForm extends StatelessWidget {
  const LoginForm({
    super.key,
    required this.art,
    required this.artRatio,
    required this.artLabel,
    required this.decor,
    required this.title,
    required this.subtitle,
    required this.fieldIcon,
    required this.question,
    required this.createLabel,
    required this.onCreate,
    required this.onLogin,
    required this.onForgot,
  });

  final String art;
  final double artRatio;
  final String artLabel;
  final Decor decor;
  final String title;
  final String subtitle;
  final AppIconData fieldIcon;
  final String question;
  final String createLabel;
  final VoidCallback onCreate;
  final VoidCallback onLogin;
  final VoidCallback onForgot;

  Future<void> _google() async {
    await AuthService.signInWithGoogle();
    onLogin();
  }

  @override
  Widget build(BuildContext context) {
    return OpenScreen(
      decor: [
        decor,
        const Decor(
          'login_left',
          width: 150,
          height: 130,
          bottom: -60,
          left: -50,
        ),
      ],
      footer: AccountPrompt(
        question: question,
        action: createLabel,
        onTap: onCreate,
      ),
      children: [
        AspectRatio(aspectRatio: artRatio, child: Art(art, label: artLabel)),
        const SizedBox(height: 28),
        TrText(title, textAlign: TextAlign.center, style: AppText.bold(28)),
        const SizedBox(height: 6),
        TrText(
          subtitle,
          textAlign: TextAlign.center,
          style: AppText.regular(15),
        ),
        const SizedBox(height: 28),
        AppField(
          label: 'Email or Username',
          hint: 'name@example.com',
          icon: fieldIcon,
          keyboard: TextInputType.emailAddress,
        ),
        const SizedBox(height: 18),
        const AppField(
          label: 'Password',
          hint: 'Enter your password',
          icon: AppIcons.lock,
          password: true,
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextLink(
            'Forgot Password?',
            onTap: onForgot,
          ),
        ),
        const SizedBox(height: 6),
        AppButton('Login', onTap: onLogin),
        const SizedBox(height: 16),
        const _OrLine(),
        const SizedBox(height: 16),
        GoogleButton(onTap: _google),
      ],
    );
  }
}

/// "or" between two thin lines.
class _OrLine extends StatelessWidget {
  const _OrLine();

  @override
  Widget build(BuildContext context) {
    const line = Expanded(child: Divider(height: 1, color: AppColors.border));
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: TrText('or', style: AppText.medium(14)),
        ),
        line,
      ],
    );
  }
}

/// Signs in with a Google account.
///
/// Add Google's own logo as `assets/images/google_logo.png`. Until then the
/// button shows a plain account icon.
class GoogleButton extends StatelessWidget {
  const GoogleButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.borderStrong, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 58),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset(
                    'assets/images/google_logo.png',
                    width: 22,
                    height: 22,
                    excludeFromSemantics: true,
                    errorBuilder: (_, __, ___) => const AppIcon(
                      AppIcons.user,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Flexible(
                    child: TrText(
                      'Continue with Google',
                      style: AppText.semi(17),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Don't have an account? Create Account"
class AccountPrompt extends StatelessWidget {
  const AccountPrompt({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        TrText(question, style: AppText.regular(15)),
        TextLink(action, size: 15, onTap: onTap),
      ],
    );
  }
}
