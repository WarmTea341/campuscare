import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

/// Talks only to AuthController (never to services). Navigation after a successful
/// sign-in is done by AuthController itself.
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  static const _bgColor = Color(0xFF0D1612);
  static const _cardColor = Color(0xFF14201A);
  static const _cardBorder = Color(0xFF1F2F27);
  static const _fieldFill = Color(0xFF17241E);
  static const _fieldBorder = Color(0xFF283A31);
  static const _segmentBg = Color(0xFF111B16);
  static const _segmentActive = Color(0xFF2A3E34);
  static const _accentGreen = Color(0xFF238B57);
  static const _mintText = Color(0xFF7EC89E);
  static const _mutedText = Color(0xFF9AA6A0);
  static const _labelText = Color(0xFFD5DDD9);

  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _hidePassword = true;
  bool _isRegisterTab = false;
  bool _isAdminRole = false;

  AuthController get _auth => Get.find<AuthController>();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await _auth.signIn(_email.text, _password.text);
  }

  InputDecoration _inputDecoration({
    required String hintText,
    Widget? suffixIcon,
  }) {
    const radius = BorderRadius.all(Radius.circular(10));
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: _mutedText, fontSize: 14),
      filled: true,
      fillColor: _fieldFill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: const OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: _fieldBorder),
      ),
      enabledBorder: const OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: _fieldBorder),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: _accentGreen, width: 1.5),
      ),
      suffixIcon: suffixIcon,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Brand Title: Campus (white) + Care (emerald green)
                  RichText(
                    textAlign: TextAlign.center,
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                      children: [
                        TextSpan(
                          text: 'Campus',
                          style: TextStyle(color: Colors.white),
                        ),
                        TextSpan(
                          text: 'Care',
                          style: TextStyle(color: _accentGreen),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Report It. Track It. Improve Your Campus',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _mutedText, fontSize: 13),
                  ),
                  const SizedBox(height: 36),

                  // Auth Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _cardBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Segmented Control: Sign In | Register
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: _segmentBg,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: _fieldBorder),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _SegmentItem(
                                  label: 'Sign In',
                                  selected: !_isRegisterTab,
                                  activeBg: _segmentActive,
                                  activeText: _mintText,
                                  inactiveText: _labelText,
                                  onTap: () =>
                                      setState(() => _isRegisterTab = false),
                                ),
                              ),
                              Expanded(
                                child: _SegmentItem(
                                  label: 'Register',
                                  selected: _isRegisterTab,
                                  activeBg: _segmentActive,
                                  activeText: _mintText,
                                  inactiveText: _labelText,
                                  onTap: () =>
                                      setState(() => _isRegisterTab = true),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),

                        if (_isRegisterTab) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: _fieldFill,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: _fieldBorder),
                            ),
                            child: const Text(
                              'Self-registration is disabled. Please sign in using the campus account credentials provided by your administrator.',
                              style: TextStyle(
                                color: _labelText,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          FilledButton(
                            onPressed: () =>
                                setState(() => _isRegisterTab = false),
                            style: FilledButton.styleFrom(
                              backgroundColor: _accentGreen,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(vertical: 14),
                              child: Text(
                                'Back to Sign In',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          // Email
                          const Text(
                            'Email',
                            style: TextStyle(
                              color: _labelText,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            decoration: _inputDecoration(
                              hintText: _isAdminRole
                                  ? 'admin@campus.edu'
                                  : 'student@campus.edu',
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Password
                          const Text(
                            'Password',
                            style: TextStyle(
                              color: _labelText,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _password,
                            obscureText: _hidePassword,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submit(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                            decoration: _inputDecoration(
                              hintText: 'Enter your password',
                              suffixIcon: IconButton(
                                tooltip: _hidePassword
                                    ? 'Show password'
                                    : 'Hide password',
                                icon: Icon(
                                  _hidePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: _mutedText,
                                  size: 20,
                                ),
                                onPressed: () => setState(
                                  () => _hidePassword = !_hidePassword,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // Role Row: Role   [ Student | Admin ]
                          Row(
                            children: [
                              const Text(
                                'Role',
                                style: TextStyle(
                                  color: _labelText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 24),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    color: _segmentBg,
                                    borderRadius: BorderRadius.circular(9),
                                    border: Border.all(color: _fieldBorder),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _SegmentItem(
                                          label: 'Student',
                                          selected: !_isAdminRole,
                                          activeBg: _segmentActive,
                                          activeText: _mintText,
                                          inactiveText: _labelText,
                                          verticalPadding: 8,
                                          onTap: () => setState(
                                            () => _isAdminRole = false,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: _SegmentItem(
                                          label: 'Admin',
                                          selected: _isAdminRole,
                                          activeBg: _segmentActive,
                                          activeText: _mintText,
                                          inactiveText: _labelText,
                                          verticalPadding: 8,
                                          onTap: () => setState(
                                            () => _isAdminRole = true,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          // Controller error message
                          Obx(() {
                            final error = _auth.errorMessage.value;
                            if (error.isEmpty) {
                              return const SizedBox(height: 22);
                            }
                            return Padding(
                              padding: const EdgeInsets.only(
                                top: 14,
                                bottom: 14,
                              ),
                              child: Text(
                                error,
                                style: const TextStyle(
                                  color: Color(0xFFFF6B6B),
                                  fontSize: 13,
                                ),
                              ),
                            );
                          }),

                          // Log in button
                          Obx(() {
                            final loading = _auth.isLoading.value;
                            return FilledButton(
                              onPressed: loading ? null : _submit,
                              style: FilledButton.styleFrom(
                                backgroundColor: _accentGreen,
                                disabledBackgroundColor: _accentGreen
                                    .withValues(alpha: 0.6),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                child: loading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Log in',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 15,
                                        ),
                                      ),
                              ),
                            );
                          }),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Text(
                    'Your campus, better together.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _mutedText, fontSize: 12),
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

class _SegmentItem extends StatelessWidget {
  const _SegmentItem({
    required this.label,
    required this.selected,
    required this.activeBg,
    required this.activeText,
    required this.inactiveText,
    required this.onTap,
    this.verticalPadding = 10,
  });

  final String label;
  final bool selected;
  final Color activeBg;
  final Color activeText;
  final Color inactiveText;
  final VoidCallback onTap;
  final double verticalPadding;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: EdgeInsets.symmetric(vertical: verticalPadding),
        decoration: BoxDecoration(
          color: selected ? activeBg : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? activeText : inactiveText,
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
