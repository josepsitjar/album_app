import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:keepyourphoto_app/domain/models/app_exception.dart';
import 'package:keepyourphoto_app/l10n/app_localizations.dart';
import 'package:keepyourphoto_app/ui/features/auth/view_models/login_view_model.dart';

/// Responsive authentication screen for Django SimpleJWT login.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.viewModel,
  });

  final LoginViewModel viewModel;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const double _maxFormWidth = 480.0;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formState = _formKey.currentState;
    if (formState == null || !formState.validate()) {
      return;
    }
    await widget.viewModel.login(
      username: _usernameController.text,
      password: _passwordController.text,
    );
  }

  String _resolveErrorMessage(
    AppLocalizations l10n,
    AppException error,
  ) {
    return switch (error) {
      AuthException(:final message) => message ?? l10n.invalidCredentialsError,
      ValidationException(:final message, :final fieldErrors) =>
        message ??
            fieldErrors.values.expand((e) => e).firstOrNull ??
            l10n.invalidCredentialsError,
      NetworkException() => l10n.networkError,
      ServerException() => l10n.serverError,
      StorageQuotaException() => l10n.unexpectedError,
      UnknownAppException(:final message) => kDebugMode && message != null
          ? '${l10n.unexpectedError}\n$message'
          : l10n.unexpectedError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _maxFormWidth),
                  child: ListenableBuilder(
                    listenable: widget.viewModel,
                    builder: (context, _) {
                      final isSubmitting = widget.viewModel.isSubmitting;
                      final error = widget.viewModel.error;

                      return AutofillGroup(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Icon(
                                Icons.photo_camera_outlined,
                                size: 56,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                l10n.appTitle,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                l10n.loginSubtitle,
                                textAlign: TextAlign.center,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                              const SizedBox(height: 32),
                              TextFormField(
                                key: const Key('login_username_field'),
                                controller: _usernameController,
                                enabled: !isSubmitting,
                                autofillHints: const <String>[
                                  AutofillHints.username,
                                ],
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: InputDecoration(
                                  labelText: l10n.usernameLabel,
                                  prefixIcon: const Icon(Icons.person_outline),
                                ),
                                onChanged: (_) => widget.viewModel.clearError(),
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return l10n.usernameRequiredError;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              TextFormField(
                                key: const Key('login_password_field'),
                                controller: _passwordController,
                                enabled: !isSubmitting,
                                obscureText: widget.viewModel.obscurePassword,
                                autofillHints: const <String>[
                                  AutofillHints.password,
                                ],
                                textInputAction: TextInputAction.done,
                                decoration: InputDecoration(
                                  labelText: l10n.passwordLabel,
                                  prefixIcon: const Icon(Icons.lock_outline),
                                  suffixIcon: IconButton(
                                    onPressed: isSubmitting
                                        ? null
                                        : widget
                                            .viewModel
                                            .togglePasswordVisibility,
                                    tooltip: widget.viewModel.obscurePassword
                                        ? l10n.showPasswordTooltip
                                        : l10n.hidePasswordTooltip,
                                    icon: Icon(
                                      widget.viewModel.obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                    ),
                                  ),
                                ),
                                onChanged: (_) => widget.viewModel.clearError(),
                                onFieldSubmitted: (_) => _submit(),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return l10n.passwordRequiredError;
                                  }
                                  return null;
                                },
                              ),
                              if (error != null) ...[
                                const SizedBox(height: 16),
                                Material(
                                  color: theme.colorScheme.errorContainer,
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: Text(
                                      _resolveErrorMessage(l10n, error),
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                        color:
                                            theme.colorScheme.onErrorContainer,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 24),
                              FilledButton(
                                key: const Key('login_submit_button'),
                                onPressed: isSubmitting ? null : _submit,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  child: isSubmitting
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Text(l10n.signInButton),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
