import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:seek/app/router/app_routes.dart';
import 'package:seek/core/widgets/primary_button.dart';

/// The first screen of the app: "Welcome to seek" and a Continue button.
///
/// Continue opens the home screen (Discover). If nobody is logged in, the router
/// sends the person to the login page instead (see the redirect in app_router.dart),
/// so this screen needs no login check of its own.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Text(
                'Welcome to',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              Text(
                'seek',
                textAlign: TextAlign.center,
                style: theme.textTheme.displayLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Find your club, join a meet and play together.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const Spacer(),
              PrimaryButton(
                text: 'Continue',
                onPressed: () => context.go(AppRoutes.discover),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}