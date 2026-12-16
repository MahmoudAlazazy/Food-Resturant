import 'package:material_ui/material_ui.dart';

import '../domain/catalog.dart';
import 'catalog_model.dart';
import 'pos_style.dart';

/// Restaurant sign in and account creation, in the same card language as the
/// rest of the POS.
class LoginPage extends StatefulWidget {
  const LoginPage(
    this.model, {
    super.key,
    required this.onDone,
    this.startInSignUp = false,
  });
  final CatalogModel model;
  final VoidCallback onDone;
  final bool startInSignUp;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final form = GlobalKey<FormState>();
  late final restaurant = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  late bool signUp = widget.startInSignUp;
  bool busy = false, hidden = true;
  String? error;

  @override
  void dispose() {
    restaurant.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !(form.currentState?.validate() ?? false)) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      if (signUp) {
        await widget.model.signUp(
          restaurant.text,
          email.text,
          password.text,
        );
      } else {
        await widget.model.signIn(email.text, password.text);
      }
      if (mounted) widget.onDone();
    } on CatalogFailure catch (e) {
      if (mounted) {
        setState(() {
          error = e.fields.isEmpty ? e.message : e.fields.values.first;
        });
      }
    } on Object {
      if (mounted) {
        setState(() => error = 'That did not work. Try again.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  InputDecoration deco(String hint, {Widget? prefix, Widget? suffix}) =>
      InputDecoration(
        isDense: true,
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF9AA4B2), fontSize: 13.5),
        prefixIcon: prefix,
        suffixIcon: suffix,
        prefixIconColor: const Color(0xFF9AA4B2),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE3E8EF)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFE3E8EF)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: green, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD64545)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFD64545), width: 1.4),
        ),
      );

  Widget field(
    String label,
    TextEditingController controller,
    String hint, {
    Widget? prefix,
    Widget? suffix,
    bool secret = false,
    String? Function(String?)? validator,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 7),
        child: Text(
          label,
          style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
        ),
      ),
      TextFormField(
        controller: controller,
        obscureText: secret && hidden,
        enabled: !busy,
        autofillHints: secret ? null : const [AutofillHints.email],
        decoration: deco(hint, prefix: prefix, suffix: suffix),
        onChanged: (_) {
          if (error != null) setState(() => error = null);
        },
        onFieldSubmitted: (_) => submit(),
        validator: validator,
      ),
      const SizedBox(height: 14),
    ],
  );

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Container(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 26),
          decoration: surface(radius: 22),
          child: Form(
            key: form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const PosMark(size: 46),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          signUp ? 'Create restaurant account' : 'Restaurant sign in',
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                            letterSpacing: -.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          signUp
                              ? 'The first account can manage the menu'
                              : 'Sign in to manage your menu',
                          style: const TextStyle(color: muted, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                if (signUp)
                  field(
                    'Restaurant name',
                    restaurant,
                    'e.g. Madar Restaurant',
                    prefix: const Icon(Icons.storefront_outlined, size: 18),
                    validator: (value) =>
                        (value?.trim().length ?? 0) < 2
                        ? 'Enter your restaurant name'
                        : null,
                  ),
                field(
                  'Email',
                  email,
                  'you@restaurant.com',
                  prefix: const Icon(Icons.alternate_email, size: 18),
                  validator: (value) {
                    final text = value?.trim() ?? '';
                    if (text.isEmpty) return 'Enter your email';
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text)) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                field(
                  'Password',
                  password,
                  signUp ? 'At least 8 characters' : 'Your password',
                  prefix: const Icon(Icons.lock_outline, size: 18),
                  secret: true,
                  suffix: IconButton(
                    tooltip: hidden ? 'Show password' : 'Hide password',
                    onPressed: () => setState(() => hidden = !hidden),
                    icon: Icon(
                      hidden
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 18,
                    ),
                  ),
                  validator: (value) {
                    final text = value ?? '';
                    if (text.isEmpty) return 'Enter your password';
                    if (signUp && text.length < 8) {
                      return 'Use at least 8 characters';
                    }
                    return null;
                  },
                ),
                if (error != null)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDECEC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFF6D2D2)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 17,
                          color: Color(0xFFB3261E),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            error!,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF8C1D18),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                FilledButton.icon(
                  onPressed: submit,
                  icon: Icon(signUp ? Icons.person_add_alt : Icons.login),
                  label: Text(signUp ? 'Create account' : 'Sign in'),
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: busy
                      ? null
                      : () => setState(() {
                          signUp = !signUp;
                          error = null;
                        }),
                  child: Text(
                    signUp
                        ? 'I already have an account'
                        : 'Create a restaurant account',
                    style: const TextStyle(
                      color: green,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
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
