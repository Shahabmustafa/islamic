import 'dart:async';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' as w show Text;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../core/auth/account.dart';
import '../../core/auth/auth_service.dart';
import '../../core/l10n.dart';
import '../../core/ui/app_theme.dart';
import '../../core/ui/app_widgets.dart';
import '../more/privacy_screen.dart';

/// Lets the user log in when [feature] needs it. Returns true when the feature
/// may be used: logged in, "Not now" where that is allowed, or no login at all.
Future<bool> requireLogin(BuildContext context, LoginFeature feature) async {
  final account = context.read<Account>();
  if (account.unlocked) return true;
  await openLogin(context, feature: feature);
  return account.unlocked;
}

Future<void> openLogin(BuildContext context, {LoginFeature? feature}) =>
    Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(builder: (_) => LoginScreen(feature: feature)),
    );

enum _Step { logIn, signUp, confirmEmail, forgot, newPassword }

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.feature});

  /// What the user wanted to do, or null when it was opened from Settings.
  final LoginFeature? feature;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const _minPassword = 8;

  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();

  _Step _step = _Step.logIn;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;
  String? _notice;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  String get _mail => _email.text.trim();

  void _go(_Step step) {
    if (!mounted) return;
    setState(() {
      _step = step;
      _notice = null;
      _error = null;
      _code.clear();
      if (step == _Step.newPassword) _password.clear();
    });
  }

  /// Runs one request. Closes the screen when it ends with a login.
  Future<void> _run(Future<void> Function(AuthService auth) action) async {
    if (_busy) return;
    final account = context.read<Account>();
    final before = _step;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _notice = null;
    });
    AuthFailure? failure;
    try {
      await action(account.service!);
    } on AuthFailure catch (e) {
      failure = e;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (failure != null && failure != AuthFailure.cancelled) {
        _error = failure.message;
      }
    });
    if (failure == AuthFailure.emailNotConfirmed && before == _Step.logIn) {
      _go(_Step.confirmEmail);
      await _run((auth) => auth.resendCode(_mail));
      return;
    }
    if (failure == null && account.service!.user != null) {
      TextInput.finishAutofillContext();
      Navigator.of(context).pop();
    }
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    unawaited(switch (_step) {
      _Step.logIn => _run((a) => a.logIn(_mail, _password.text)),
      _Step.signUp => _run((a) async {
        if (await a.signUp(_mail, _password.text)) _go(_Step.confirmEmail);
      }),
      _Step.confirmEmail => _run((a) => a.confirmEmail(_mail, _codeText)),
      _Step.forgot => _run((a) async {
        await a.sendResetCode(_mail);
        _go(_Step.newPassword);
      }),
      _Step.newPassword => _run(
        (a) => a.resetPassword(_mail, _codeText, _password.text),
      ),
    });
  }

  String get _codeText => _code.text.trim();

  void _resend() => _run((a) async {
    await (_step == _Step.newPassword
        ? a.sendResetCode(_mail)
        : a.resendCode(_mail));
    if (mounted) setState(() => _notice = 'A new code is on its way.');
  });

  void _back() => _go(_Step.logIn);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final account = context.watch<Account>();
    final first = _step == _Step.logIn || _step == _Step.signUp;
    return PopScope(
      canPop: first,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: ScreenTitle(switch (_step) {
            _Step.logIn => 'Log in',
            _Step.signUp => 'Create an account',
            _Step.confirmEmail => 'Confirm your email',
            _Step.forgot => 'Forgot password',
            _Step.newPassword => 'New password',
          }),
        ),
        body: SafeArea(
          top: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AutofillGroup(
                child: Form(
                  key: _form,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      Gap.page,
                      Gap.sm,
                      Gap.page,
                      Gap.xl,
                    ),
                    children: [
                      if (first) ..._intro(account, text),
                      ..._fields(text),
                      if (_error ?? _notice case final message?)
                        Padding(
                          padding: const EdgeInsets.only(top: Gap.md),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              message,
                              style: text.bodyMedium?.copyWith(
                                color: _error == null
                                    ? null
                                    : Theme.of(context).colorScheme.error,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: Gap.lg),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? SizedBox.square(
                                dimension: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  semanticsLabel: context.tr('Please wait'),
                                ),
                              )
                            : Text(switch (_step) {
                                _Step.logIn => 'Log in',
                                _Step.signUp => 'Create account',
                                _Step.confirmEmail => 'Confirm',
                                _Step.forgot => 'Send code',
                                _Step.newPassword => 'Save and log in',
                              }),
                      ),
                      const SizedBox(height: Gap.sm),
                      ..._links(account, text),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _intro(Account account, TextTheme text) {
    final auth = account.service;
    final feature = widget.feature;
    return [
      if (feature != null) ...[
        Text(feature.reason, style: text.bodyLarge),
        const SizedBox(height: Gap.xs),
      ],
      Text(
        'Your bookmarks, prayer record and tasbih are saved in your account and come back on a new phone.',
        style: text.bodyMedium,
      ),
      const SizedBox(height: Gap.xl),
      if (auth?.hasGoogle ?? false)
        OutlinedButton(
          onPressed: _busy ? null : () => _run((a) => a.logInWithGoogle()),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(
                'assets/brand/google_g.svg',
                width: 20,
                height: 20,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: Gap.md),
              const Flexible(child: Text('Continue with Google')),
            ],
          ),
        ),
      if (auth?.hasApple ?? false) ...[
        const SizedBox(height: Gap.md),
        SignInWithAppleButton(
          text: context.tr('Continue with Apple'),
          height: kTouchTarget,
          borderRadius: BorderRadius.circular(Corner.control),
          style: Theme.of(context).brightness == Brightness.dark
              ? SignInWithAppleButtonStyle.white
              : SignInWithAppleButtonStyle.black,
          onPressed: _busy ? null : () => _run((a) => a.logInWithApple()),
        ),
      ],
      if ((auth?.hasGoogle ?? false) || (auth?.hasApple ?? false)) ...[
        const SizedBox(height: Gap.xl),
        Text('Or use your email', style: text.titleSmall),
        const SizedBox(height: Gap.md),
      ],
    ];
  }

  List<Widget> _fields(TextTheme text) => switch (_step) {
    _Step.logIn || _Step.signUp => [
      _emailField(),
      const SizedBox(height: Gap.lg),
      _passwordField(isNew: _step == _Step.signUp),
    ],
    _Step.confirmEmail => [
      _codeSent(text),
      const SizedBox(height: Gap.lg),
      _codeField(),
    ],
    _Step.forgot => [
      Text(
        'We send a code to your email. With it you can choose a new password.',
        style: text.bodyLarge,
      ),
      const SizedBox(height: Gap.lg),
      _emailField(),
    ],
    _Step.newPassword => [
      _codeSent(text),
      const SizedBox(height: Gap.lg),
      _codeField(),
      const SizedBox(height: Gap.lg),
      _passwordField(isNew: true),
    ],
  };

  Widget _codeSent(TextTheme text) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Enter the code we sent to this email:', style: text.bodyLarge),
      // Not through tr(): it is the user's own text.
      w.Text(_mail, textDirection: TextDirection.ltr, style: text.titleSmall),
      const SizedBox(height: Gap.xs),
      Text('It can take a minute. Look in spam too.', style: text.bodyMedium),
    ],
  );

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String? Function(String) check,
    required List<String> autofill,
    TextInputType? keyboard,
    TextInputAction action = TextInputAction.done,
    bool obscure = false,
    Widget? suffix,
    String? helper,
  }) => TextFormField(
    key: ValueKey(label),
    controller: controller,
    enabled: !_busy,
    keyboardType: keyboard,
    textInputAction: action,
    obscureText: obscure,
    autocorrect: false,
    enableSuggestions: false,
    autofillHints: autofill,
    textDirection: TextDirection.ltr,
    decoration: InputDecoration(
      labelText: context.tr(label),
      helperText: helper == null ? null : context.tr(helper),
      helperMaxLines: 3,
      errorMaxLines: 3,
      suffixIcon: suffix,
    ),
    onFieldSubmitted: action == TextInputAction.done ? (_) => _submit() : null,
    validator: (v) => switch (check(v ?? '')) {
      final problem? => tr(problem),
      null => null,
    },
  );

  Widget _emailField() => _field(
    label: 'Email',
    controller: _email,
    keyboard: TextInputType.emailAddress,
    action: _step == _Step.forgot ? TextInputAction.done : TextInputAction.next,
    autofill: const [AutofillHints.username, AutofillHints.email],
    check: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())
        ? null
        : 'Enter your email, such as name@example.com',
  );

  Widget _passwordField({required bool isNew}) => _field(
    label: isNew ? 'New password' : 'Password',
    controller: _password,
    keyboard: TextInputType.visiblePassword,
    obscure: !_showPassword,
    autofill: [if (isNew) AutofillHints.newPassword else AutofillHints.password],
    helper: isNew ? 'At least 8 characters' : null,
    suffix: Padding(
      padding: const EdgeInsetsDirectional.only(end: Gap.xs),
      child: TextButton(
        onPressed: () => setState(() => _showPassword = !_showPassword),
        child: Text(_showPassword ? 'Hide' : 'Show'),
      ),
    ),
    check: (v) => v.isEmpty
        ? 'Enter your password'
        : isNew && v.length < _minPassword
        ? 'Use at least 8 characters'
        : null,
  );

  Widget _codeField() => _field(
    label: 'Code',
    controller: _code,
    keyboard: TextInputType.number,
    action: _step == _Step.newPassword
        ? TextInputAction.next
        : TextInputAction.done,
    autofill: const [AutofillHints.oneTimeCode],
    // The length of the code is set in Supabase, from 6 to 10 digits.
    check: (v) => RegExp(r'^\d{6,10}$').hasMatch(v.trim())
        ? null
        : 'Enter the numbers from the email',
  );

  List<Widget> _links(Account account, TextTheme text) {
    Widget link(String label, VoidCallback onPressed) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: _busy ? null : onPressed,
        child: Text(label),
      ),
    );
    return switch (_step) {
      _Step.logIn || _Step.signUp => [
        if (_step == _Step.logIn) ...[
          link('Forgot password?', () => _go(_Step.forgot)),
          link('New here? Create an account', () => _go(_Step.signUp)),
        ] else
          link('Already have an account? Log in', _back),
        if (widget.feature != null && account.canSkip)
          link('Not now', () {
            account.skip();
            Navigator.of(context).pop();
          }),
        link(
          'What we save: privacy policy',
          () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const PrivacyScreen()),
          ),
        ),
      ],
      _Step.confirmEmail || _Step.newPassword => [
        link('Send a new code', _resend),
        link('Use another email', _back),
      ],
      _Step.forgot => [link('Back to log in', _back)],
    };
  }
}
