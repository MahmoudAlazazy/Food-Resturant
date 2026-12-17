import 'package:material_ui/material_ui.dart';

import '../domain/catalog.dart';
import 'catalog_model.dart';
import 'pos_style.dart';
import 'settings_cards.dart' show FieldLabel, fieldBorder, hintInk, settingsField;

/// The merchant sign-in, in the register the owner approved for the admin
/// panel: a full-bleed split, the form on one side and a food photograph on
/// the other, no sidebar and no top bar. The words are the POS's own: a
/// restaurant signing in to run its menu, not a platform owner.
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
  bool busy = false, hidden = true, remember = true;
  String? error;
  bool offline = false;

  /// A rejected or expired session explains itself here rather than in a toast
  /// that is gone before it is read.
  String? get shownError => error ?? widget.model.sessionNotice;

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
      offline = false;
    });
    try {
      if (signUp) {
        await widget.model.signUp(restaurant.text, email.text, password.text);
      } else {
        await widget.model.signIn(
          email.text,
          password.text,
          remember: remember,
        );
      }
      if (mounted) widget.onDone();
    } on CatalogFailure catch (e) {
      if (mounted) {
        setState(() {
          // A server that cannot be reached is not a wrong password.
          offline = !e.unauthorized && e.fields.isEmpty;
          error = e.fields.isEmpty ? e.message : e.fields.values.first;
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          offline = true;
          error = 'That did not work. Try again.';
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  /// Moving between signing in and registering starts from empty fields, so a
  /// login typed on one screen can never be submitted on the other.
  void switchForm() => setState(() {
    signUp = !signUp;
    email.clear();
    password.clear();
    restaurant.clear();
    hidden = true;
    error = null;
    offline = false;
  });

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
      FieldLabel(label),
      TextFormField(
        controller: controller,
        obscureText: secret && hidden,
        enabled: !busy,
        autofillHints: secret ? null : const [AutofillHints.email],
        decoration: settingsField(
          hint: hint,
          suffix: suffix,
        ).copyWith(
          prefixIcon: prefix,
          prefixIconColor: hintInk,
          prefixIconConstraints: const BoxConstraints(minWidth: 44),
        ),
        onChanged: (_) {
          if (error != null || widget.model.sessionNotice != null) {
            widget.model.sessionNotice = null;
            setState(() => error = null);
          }
        },
        onFieldSubmitted: (_) => submit(),
        validator: validator,
      ),
      const SizedBox(height: 14),
    ],
  );

  Widget keepSignedIn() => InkWell(
    onTap: busy ? null : () => setState(() => remember = !remember),
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Checkbox(
            value: remember,
            onChanged: busy ? null : (value) => setState(() => remember = value ?? true),
            activeColor: green,
            side: const BorderSide(color: fieldBorder, width: 1.6),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          const SizedBox(width: 4),
          const Text(
            'Keep me signed in',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );

  Widget errorBox() => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: const Color(0xFFFDECEC),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: const Color(0xFFF6D2D2)),
    ),
    child: Row(
      children: [
        Icon(
          offline ? Icons.wifi_off_rounded : Icons.error_outline,
          size: 17,
          color: const Color(0xFFB3261E),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            shownError!,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF8C1D18)),
          ),
        ),
        if (offline)
          TextButton(
            onPressed: busy ? null : submit,
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFF8C1D18),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
            ),
            child: const Text(
              'Try again',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5),
            ),
          ),
      ],
    ),
  );

  Widget brand() => Row(
    children: [
      const PosMark(size: 34, wheel: true),
      const SizedBox(width: 9),
      Text(
        signUp ? 'Madar POS' : 'Madar POS',
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: green,
          letterSpacing: -.3,
        ),
      ),
    ],
  );

  Widget formColumn({required bool wide, bool withBrand = true}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      if (withBrand) ...[brand(), SizedBox(height: wide ? 54 : 30)],
      Text(
        signUp ? 'OPEN A RESTAURANT ACCOUNT' : 'RESTAURANT OWNER',
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.6,
          color: green,
        ),
      ),
      const SizedBox(height: 10),
      Text(
        signUp ? 'Put your menu online.' : 'Sign in to run your menu.',
        style: TextStyle(
          fontSize: wide ? 40 : 31,
          fontWeight: FontWeight.w900,
          height: 1.1,
          letterSpacing: wide ? -1.2 : -.8,
          color: ink,
        ),
      ),
      const SizedBox(height: 12),
      Text(
        signUp
            ? 'Your products, categories and orders in one place.'
            : 'Your products, categories and orders in one place.',
        style: const TextStyle(fontSize: 14.5, color: muted, height: 1.5),
      ),
      SizedBox(height: wide ? 34 : 24),
      Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (signUp)
              field(
                'Restaurant name',
                restaurant,
                'e.g. Trattoria Napoli',
                prefix: const Icon(Icons.storefront_outlined, size: 18),
                validator: (value) => (value?.trim().length ?? 0) < 2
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
                  hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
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
            keepSignedIn(),
            const SizedBox(height: 14),
            if (shownError != null) errorBox(),
            GreenButton(
              busy
                  ? (signUp ? 'Creating…' : 'Signing in…')
                  : (signUp ? 'Create account' : 'Sign in'),
              signUp ? Icons.person_add_alt : Icons.login,
              busy ? () {} : submit,
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: busy ? null : switchForm,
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
            const SizedBox(height: 8),
            Text(
              signUp
                  ? 'A new account starts with an empty menu.'
                  : 'Merchant access only. Customers order from the Madar app.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11.5, color: hintInk),
            ),
          ],
        ),
      ),
      SizedBox(height: wide ? 40 : 22),
      const Text(
        '© 2026 Madar POS',
        style: TextStyle(fontSize: 11.5, color: hintInk),
      ),
    ],
  );

  Widget photograph({required bool tall, bool caption = true}) => ClipRRect(
    borderRadius: BorderRadius.circular(tall ? 26 : 20),
    child: Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          'assets/pos/auth-hero.jpg',
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0x1A000000), Color(0xB3000000)],
              stops: [0.45, 0.68, 1],
            ),
          ),
        ),
        if (caption)
          Align(
          alignment: Alignment.bottomLeft,
          child: Padding(
            padding: EdgeInsets.all(tall ? 34 : 18),
            child: Text(
              'Your menu, your orders,\nyour shop.',
              style: TextStyle(
                color: Colors.white,
                fontSize: tall ? 21 : 15,
                height: 1.3,
                fontWeight: FontWeight.w800,
                letterSpacing: -.2,
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    body: LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        if (!wide) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  brand(),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 140,
                    child: photograph(tall: false, caption: false),
                  ),
                  const SizedBox(height: 24),
                  formColumn(wide: false, withBrand: false),
                ],
              ),
            ),
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 46,
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(56, 46, 46, 40),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 430),
                  child: formColumn(wide: true),
                ),
              ),
            ),
            Expanded(
              flex: 54,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: photograph(tall: true),
              ),
            ),
          ],
        );
      },
    ),
  );
}
