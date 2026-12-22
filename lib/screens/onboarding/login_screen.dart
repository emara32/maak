import 'package:flutter/material.dart';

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
      onLogin: () => showMessage(context, "You're signed in as a driver."),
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
        Text(title, textAlign: TextAlign.center, style: AppText.bold(28)),
        const SizedBox(height: 6),
        Text(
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
            onTap: () => showMessage(
              context,
              "We'll email you a link to reset your password.",
            ),
          ),
        ),
        const SizedBox(height: 6),
        AppButton('Login', onTap: onLogin),
      ],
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
        Text(question, style: AppText.regular(15)),
        TextLink(action, size: 15, onTap: onTap),
      ],
    );
  }
}
