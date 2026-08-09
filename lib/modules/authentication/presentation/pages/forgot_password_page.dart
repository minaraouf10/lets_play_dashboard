import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/theme/app_typography.dart';
import '../cubit/auth_cubit.dart';

/// Password-reset request.
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();

  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final AuthCubit cubit = context.read<AuthCubit>();
    await cubit.sendPasswordReset(_email.text.trim());

    if (!mounted) return;
    // Only claim success when the cubit reported no failure.
    if (cubit.state.failure == null) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlocConsumer<AuthCubit, AuthState>(
                listenWhen: (AuthState prev, AuthState next) =>
                    prev.failure != next.failure && next.failure != null,
                listener: (BuildContext context, AuthState state) {
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text(state.failure!.message),
                        backgroundColor: AppColors.coral,
                      ),
                    );
                },
                builder: (BuildContext context, AuthState state) {
                  return Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius:
                          BorderRadius.circular(AppDimens.cardRadius),
                      border: Border.all(color: AppColors.line),
                      boxShadow: AppColors.shadow,
                    ),
                    child: _sent
                        ? _SentConfirmation(email: _email.text.trim())
                        : Form(
                            key: _formKey,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                const Text(
                                  'Reset your password',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.brandTitle,
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  "We'll email you a link to choose a new one.",
                                  textAlign: TextAlign.center,
                                  style: AppTypography.sectionCaption,
                                ),
                                const SizedBox(height: 24),
                                TextFormField(
                                  controller: _email,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon:
                                        Icon(Icons.mail_outline_rounded),
                                  ),
                                  validator: (String? value) =>
                                      (value == null || value.trim().isEmpty)
                                          ? 'Enter your email address'
                                          : null,
                                ),
                                const SizedBox(height: 20),
                                FilledButton(
                                  onPressed:
                                      state.isSubmitting ? null : _submit,
                                  child: state.isSubmitting
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text('Send reset link'),
                                ),
                              ],
                            ),
                          ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SentConfirmation extends StatelessWidget {
  const _SentConfirmation({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Icon(
          Icons.mark_email_read_outlined,
          size: 40,
          color: AppColors.green,
        ),
        const SizedBox(height: 12),
        const Text('Check your inbox', style: AppTypography.brandTitle),
        const SizedBox(height: 6),
        Text(
          'We sent a reset link to $email.',
          textAlign: TextAlign.center,
          style: AppTypography.sectionCaption,
        ),
      ],
    );
  }
}
