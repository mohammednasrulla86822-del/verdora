import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/ember_button.dart';
import '../../../../core/widgets/toast.dart';
import '../../../../core/widgets/verdore_logo.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/auth_field.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _agreed = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_agreed) {
      showVerdoreToast(context,
          emoji: '📜',
          message: 'Please accept the terms to continue',
          error: true);
      return;
    }
    context.read<AuthCubit>().signup(
          name: _name.text,
          email: _email.text,
          phone: _phone.text,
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
            showVerdoreToast(context,
                emoji: '⚠️', message: state.errorMessage!, error: true);
          }
          if (state.isAuthenticated) {
            context.go('/');
          }
        },
        child: SafeArea(
          child: Stack(
            children: [
              IgnorePointer(
                child: Container(
                  height: 280,
                  decoration:
                      BoxDecoration(gradient: context.heroWashGradient),
                ),
              ),
              Positioned(
                top: 12,
                left: 8,
                child: IconButton(
                  icon: Icon(Icons.arrow_back_rounded, color: p.ink),
                  onPressed: () => context.go('/login'),
                ),
              ),
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                    24, 56, 24, MediaQuery.viewInsetsOf(context).bottom + 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: VerdoreLogoMark(size: 56))
                        .animate()
                        .scale(
                          begin: const Offset(0.7, 0.7),
                          duration: 360.ms,
                          curve: Curves.easeOutBack,
                        )
                        .fadeIn(),
                    const SizedBox(height: 18),
                    Text(
                      'Plant your roots',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .displayMedium
                          ?.copyWith(fontSize: 26),
                    ).animate().fadeIn(delay: 100.ms),
                    const SizedBox(height: 6),
                    Text(
                      'Join 12,000 households growing with Verdore.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: p.inkSoft, fontSize: 13.5),
                    ).animate().fadeIn(delay: 160.ms),
                    const SizedBox(height: 28),
                    AuthField(
                      controller: _name,
                      label: 'FULL NAME',
                      hint: 'Ajmal Mohamed',
                      icon: Icons.person_outline_rounded,
                      autofill: const [AutofillHints.name],
                    ).animate().fadeIn(delay: 220.ms).slideY(
                        begin: 0.06, end: 0, curve: Curves.easeOutCubic),
                    const SizedBox(height: 14),
                    AuthField(
                      controller: _email,
                      label: 'EMAIL',
                      hint: 'you@example.com',
                      icon: Icons.alternate_email_rounded,
                      keyboard: TextInputType.emailAddress,
                      autofill: const [AutofillHints.email],
                    ).animate().fadeIn(delay: 260.ms).slideY(
                        begin: 0.06, end: 0, curve: Curves.easeOutCubic),
                    const SizedBox(height: 14),
                    AuthField(
                      controller: _phone,
                      label: 'PHONE (optional)',
                      hint: '+91 98xxx xxxxx',
                      icon: Icons.phone_iphone_rounded,
                      keyboard: TextInputType.phone,
                      autofill: const [AutofillHints.telephoneNumber],
                    ).animate().fadeIn(delay: 300.ms).slideY(
                        begin: 0.06, end: 0, curve: Curves.easeOutCubic),
                    const SizedBox(height: 14),
                    AuthField(
                      controller: _password,
                      label: 'PASSWORD',
                      hint: 'At least 6 characters',
                      icon: Icons.lock_outline_rounded,
                      obscure: _obscure,
                      autofill: const [AutofillHints.newPassword],
                      onSubmitted: (_) => _submit(),
                      suffix: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          color: p.inkMuted,
                          size: 20,
                        ),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ).animate().fadeIn(delay: 340.ms).slideY(
                        begin: 0.06, end: 0, curve: Curves.easeOutCubic),
                    const SizedBox(height: 18),
                    _TermsCheckbox(
                      value: _agreed,
                      onChanged: (v) {
                        HapticFeedback.selectionClick();
                        setState(() => _agreed = v);
                      },
                    ),
                    const SizedBox(height: 16),
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        return EmberButton(
                          label: 'Create account',
                          icon: Icons.eco_rounded,
                          loading: state.isBusy,
                          onPressed: state.isBusy ? null : _submit,
                        );
                      },
                    ),
                    const SizedBox(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already a member?  ',
                          style: TextStyle(color: p.inkSoft, fontSize: 14),
                        ),
                        GestureDetector(
                          onTap: () => context.go('/login'),
                          child: Text(
                            'Sign in',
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

class _TermsCheckbox extends StatelessWidget {
  const _TermsCheckbox({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: () => onChanged(!value),
      behavior: HitTestBehavior.opaque,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22,
            height: 22,
            margin: const EdgeInsets.only(top: 1),
            decoration: BoxDecoration(
              color: value ? p.evergreen : p.surface,
              border: Border.all(
                color: value ? p.evergreen : p.border,
                width: 1.5,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: value
                ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(color: p.inkSoft, fontSize: 12.5, height: 1.4),
                children: [
                  const TextSpan(text: 'I agree to the '),
                  TextSpan(
                    text: 'Terms',
                    style: TextStyle(
                        color: p.terracotta, fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: ' and '),
                  TextSpan(
                    text: 'Privacy Policy',
                    style: TextStyle(
                        color: p.terracotta, fontWeight: FontWeight.w700),
                  ),
                  const TextSpan(text: '. Verdore may send order updates.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
