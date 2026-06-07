import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ember_button.dart';
import '../../../../core/widgets/toast.dart';
import '../../../../core/widgets/verdore_logo.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_field.dart';
import '../widgets/social_button.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    context.read<AuthCubit>().login(
      email: _email.text,
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.bg,
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state.status == AuthStatus.error && state.errorMessage != null) {
            showVerdoreToast(
              context,
              emoji: '⚠️',
              message: state.errorMessage!,
              error: true,
            );
          }
          if (state.isAuthenticated) {
            context.go('/');
          }
        },
        child: SafeArea(
          child: Stack(
            children: [
              // Decorative wash at the top — switches to a deep-forest gradient
              // in dark mode so the form stays readable.
              IgnorePointer(
                child: Container(
                  height: 320,
                  decoration: BoxDecoration(gradient: context.heroWashGradient),
                ),
              ),
              // Botanical accent circles.
              const _Decor(),
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  32,
                  24,
                  MediaQuery.viewInsetsOf(context).bottom + 32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: VerdoreLogoMark(size: 64))
                        .animate()
                        .scale(
                          begin: const Offset(0.7, 0.7),
                          duration: 380.ms,
                          curve: Curves.easeOutBack,
                        )
                        .fadeIn(),
                    const SizedBox(height: 22),
                    Text(
                      'Welcome back',
                      textAlign: TextAlign.center,
                      style: Theme.of(
                        context,
                      ).textTheme.displayMedium?.copyWith(fontSize: 30),
                    ).animate().fadeIn(delay: 120.ms, duration: 380.ms),
                    const SizedBox(height: 6),
                    Text(
                      'Sign in to your Verdore garden.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.inkSoft, fontSize: 14),
                    ).animate().fadeIn(delay: 200.ms, duration: 380.ms),
                    const SizedBox(height: 36),
                    AuthField(
                          controller: _email,
                          label: 'EMAIL',
                          hint: 'you@example.com',
                          icon: Icons.alternate_email_rounded,
                          keyboard: TextInputType.emailAddress,
                          autofill: const [AutofillHints.email],
                        )
                        .animate()
                        .fadeIn(delay: 280.ms, duration: 360.ms)
                        .slideY(
                          begin: 0.08,
                          end: 0,
                          curve: Curves.easeOutCubic,
                        ),
                    const SizedBox(height: 16),
                    AuthField(
                          controller: _password,
                          label: 'PASSWORD',
                          hint: '••••••••',
                          icon: Icons.lock_outline_rounded,
                          obscure: _obscure,
                          autofill: const [AutofillHints.password],
                          onSubmitted: (_) => _submit(),
                          suffix: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: p.inkMuted,
                              size: 20,
                            ),
                            onPressed: () =>
                                setState(() => _obscure = !_obscure),
                          ),
                        )
                        .animate()
                        .fadeIn(delay: 340.ms, duration: 360.ms)
                        .slideY(
                          begin: 0.08,
                          end: 0,
                          curve: Curves.easeOutCubic,
                        ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => showVerdoreToast(
                          context,
                          emoji: '🌱',
                          message:
                              'Password reset link sent — check your email.',
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: p.terracotta,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        child: const Text(
                          'Forgot password?',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        return EmberButton(
                          label: 'Sign in',
                          icon: Icons.arrow_forward_rounded,
                          loading: state.isBusy,
                          onPressed: state.isBusy ? null : _submit,
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(child: Divider(color: p.border)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'OR CONTINUE WITH',
                            style: TextStyle(
                              color: p.inkMuted,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: p.border)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: SocialButton(
                            label: 'Google',
                            iconBuilder: (_) => const GoogleMark(size: 20),
                            onPressed: () => context
                                .read<AuthCubit>()
                                .loginWithProvider('google'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SocialButton(
                            label: 'Apple',
                            iconBuilder: (ctx) => Icon(
                              Icons.apple,
                              color: ctx.palette.ink,
                              size: 20,
                            ),
                            onPressed: () => context
                                .read<AuthCubit>()
                                .loginWithProvider('apple'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'New to Verdore?  ',
                          style: TextStyle(color: p.inkSoft, fontSize: 14),
                        ),
                        GestureDetector(
                          onTap: () => context.go('/signup'),
                          child: Text(
                            'Create account',
                            style: TextStyle(
                              color: p.terracotta,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Decor extends StatelessWidget {
  const _Decor();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // In dark mode the soft-tinted circles disappear into the bg, so we
    // brighten the alpha and tint them with the fern / honey accents.
    final sageColor = isDark
        ? p.fern.withValues(alpha: 0.22)
        : p.sage.withValues(alpha: 0.5);
    final honeyColor = isDark
        ? p.honey.withValues(alpha: 0.14)
        : p.honey.withValues(alpha: 0.18);
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -30,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: sageColor,
              ),
            ),
          ),
          Positioned(
            top: 110,
            left: -60,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: honeyColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
