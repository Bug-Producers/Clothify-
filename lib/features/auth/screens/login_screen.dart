import 'package:clothify/core/config/app_mode.dart';
import 'package:clothify/core/providers/repository_providers.dart';
import 'package:clothify/core/theme/app_spacing.dart';
import 'package:clothify/data/in_memory/seed_data.dart';
import 'package:clothify/features/auth/viewmodels/auth_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/**
 * Customer and administrator sign-in View bound to [AuthViewModel] (Use Case F1).
 */
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref.read(authViewModelProvider.notifier).login(
          email: _emailController.text,
          password: _passwordController.text,
        );
  }

  void _fillCustomerDemo() {
    _emailController.text = SeedData.demoEmail;
    _passwordController.text = SeedData.demoPassword;
  }

  void _fillAdminDemo() {
    _emailController.text = SeedData.adminEmail;
    _passwordController.text = SeedData.adminPassword;
  }

  Future<void> _openResetPasswordDialog() async {
    final resetEmailController =
        TextEditingController(text: _emailController.text.trim());
    final submitted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset Password'),
        content: TextField(
          key: const ValueKey('reset-password-email'),
          controller: resetEmailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Account Email',
            hintText: 'you@example.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const ValueKey('reset-password-submit'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Send Link'),
          ),
        ],
      ),
    );

    if (submitted != true || !mounted) {
      resetEmailController.dispose();
      return;
    }

    final email = resetEmailController.text.trim();
    resetEmailController.dispose();
    final ok =
        await ref.read(authViewModelProvider.notifier).resetPassword(email);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Password reset instructions sent if the account exists.'
              : AuthViewModel.readableError(
                  ref.read(authViewModelProvider).error ?? 'Reset failed',
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authViewModelProvider);
    final isSupabaseMode = ref.watch(isSupabaseModeProvider);
    final isAdminWeb = ref.watch(appModeProvider) == AppMode.adminWeb;
    final isLoading = authState.isLoading;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isAdminWeb ? 440 : 420),
              child: _buildLoginFormCard(
                context: context,
                theme: theme,
                authState: authState,
                isSupabaseMode: isSupabaseMode,
                isAdminWeb: isAdminWeb,
                isLoading: isLoading,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginFormCard({
    required BuildContext context,
    required ThemeData theme,
    required AsyncValue<void> authState,
    required bool isSupabaseMode,
    required bool isAdminWeb,
    required bool isLoading,
  }) {
    final form = Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
                    Icon(
                      Icons.checkroom_rounded,
                      size: 48,
                      color: theme.colorScheme.secondary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'CLOTHIFY',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: 3,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      isAdminWeb ? 'Admin Dashboard' : 'Smart Clothing Store',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    if (authState.hasError) ...[
                      _AuthErrorBanner(
                        message: AuthViewModel.readableError(authState.error!),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    TextFormField(
                      key: const ValueKey('login-email'),
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty || !text.contains('@')) {
                          return 'Enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextFormField(
                      key: const ValueKey('login-password'),
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if ((value ?? '').length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        key: const ValueKey('forgot-password-button'),
                        onPressed: isLoading ? null : _openResetPasswordDialog,
                        child: const Text('Forgot password?'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    FilledButton(
                      key: const ValueKey('login-submit'),
                      onPressed: isLoading ? null : _submit,
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Sign In'),
                    ),
                    if (!isAdminWeb) ...[
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        key: const ValueKey('go-to-register'),
                        onPressed:
                            isLoading ? null : () => context.go('/register'),
                        child: const Text("Don't have an account? Create one"),
                      ),
                    ],
                    if (!isSupabaseMode) ...[
                      const SizedBox(height: AppSpacing.md),
                      _DemoHintCard(
                        onFillCustomer: _fillCustomerDemo,
                        onFillAdmin: _fillAdminDemo,
                      ),
                    ],
                  ],
                ),
              );
    if (!isAdminWeb) return form;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: form,
      ),
    );
  }
}

class _AuthErrorBanner extends StatelessWidget {
  const _AuthErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppSpacing.chipRadius),
        border: Border.all(
          color: theme.colorScheme.error.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: theme.colorScheme.error),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoHintCard extends StatelessWidget {
  const _DemoHintCard({
    required this.onFillCustomer,
    required this.onFillAdmin,
  });

  final VoidCallback onFillCustomer;
  final VoidCallback onFillAdmin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Local Preview Accounts',
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              'Customer: ${SeedData.demoEmail} / ${SeedData.demoPassword}\n'
              'Admin: ${SeedData.adminEmail} / ${SeedData.adminPassword}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                TextButton(
                  key: const ValueKey('fill-demo-credentials'),
                  onPressed: onFillCustomer,
                  child: const Text('Use Demo Credentials'),
                ),
                TextButton(
                  key: const ValueKey('fill-admin-credentials'),
                  onPressed: onFillAdmin,
                  child: const Text('Use Admin Credentials'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
