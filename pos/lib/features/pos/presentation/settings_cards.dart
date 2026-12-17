import 'package:material_ui/material_ui.dart';

import 'pos_style.dart';

const fieldBorder = Color(0xFFE3E8EF);
const hintInk = Color(0xFF9AA4B2);

/// The input style every Settings field shares.
InputDecoration settingsField({
  String? hint,
  Widget? suffix,
  String? errorText,
}) => InputDecoration(
  isDense: true,
  hintText: hint,
  hintStyle: const TextStyle(color: hintInk, fontSize: 13.5),
  errorText: errorText,
  suffixIcon: suffix,
  suffixIconColor: hintInk,
  suffixIconConstraints: const BoxConstraints(minWidth: 48),
  filled: true,
  fillColor: Colors.white,
  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: fieldBorder),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: fieldBorder),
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

/// A field label, with the red mark the design uses for required fields.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.required = false});
  final String text;
  final bool required;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(
      children: [
        Flexible(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
        ),
        if (required)
          const Text(
            ' *',
            style: TextStyle(
              color: Color(0xFFE0453B),
              fontWeight: FontWeight.w800,
              fontSize: 13.5,
            ),
          ),
      ],
    ),
  );
}

/// A titled card, the shape every block on this page takes.
class SettingsCard extends StatelessWidget {
  const SettingsCard({
    super.key,
    required this.title,
    required this.icon,
    required this.children,
  });
  final String title;
  final IconData icon;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
    decoration: surface(radius: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                color: mint,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 15, color: green),
            ),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...children,
      ],
    ),
  );
}

/// The cover: a thumbnail of what is stored, and the picker beside it.
class CoverImageField extends StatelessWidget {
  const CoverImageField({
    super.key,
    required this.preview,
    required this.uploading,
    required this.enabled,
    required this.onPick,
    required this.onClear,
  });
  final ImageProvider? preview;
  final bool uploading, enabled;
  final VoidCallback onPick, onClear;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = constraints.maxWidth >= 360;
      final thumb = Container(
        width: 132,
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xFFF7F8FA),
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: fieldBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: preview == null
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'No cover\nphoto yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 11.5, color: hintInk),
                  ),
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  Image(image: preview!, fit: BoxFit.cover),
                  if (enabled)
                    Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: InkWell(
                          onTap: onClear,
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              color: Color(0xCCFFFFFF),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 13, color: ink),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      );
      final picker = InkWell(
        onTap: enabled ? onPick : null,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFFCFDFF),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: fieldBorder),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                uploading ? Icons.hourglass_top : Icons.cloud_upload_outlined,
                size: 19,
                color: hintInk,
              ),
              const SizedBox(height: 3),
              Text(
                uploading ? 'Uploading…' : 'Choose image',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: green,
                ),
              ),
              const Text(
                'JPG, PNG up to 5 MB',
                style: TextStyle(fontSize: 11, color: hintInk),
              ),
            ],
          ),
        ),
      );
      return side
          ? Row(children: [thumb, const SizedBox(width: 12), Expanded(child: picker)])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [thumb, const SizedBox(height: 10), picker],
            );
    },
  );
}

/// The open-for-orders switch, with the line that says what it means.
class OpenForOrdersField extends StatelessWidget {
  const OpenForOrdersField({
    super.key,
    required this.value,
    required this.onChanged,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: fieldBorder),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Open for orders',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 2),
              Text(
                value
                    ? 'Customers can place orders now'
                    : 'New orders are paused',
                style: const TextStyle(fontSize: 11.5, color: muted),
              ),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.white,
          activeTrackColor: green,
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: const Color(0xFFD7DEE7),
        ),
      ],
    ),
  );
}

/// The signed-in account, and the way out of it.
class AccountCard extends StatelessWidget {
  const AccountCard({
    super.key,
    required this.email,
    required this.onSignOut,
    this.enabled = true,
  });
  final String email;
  final VoidCallback onSignOut;
  final bool enabled;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
    decoration: surface(radius: 18),
    child: Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: const BoxDecoration(color: mint, shape: BoxShape.circle),
          child: const Icon(Icons.person_outline, size: 15, color: green),
        ),
        const SizedBox(width: 10),
        const Text(
          'Account',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            'Signed in as $email',
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: muted),
          ),
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: enabled ? onSignOut : null,
          icon: const Icon(Icons.logout, size: 17),
          label: const Text('Sign out'),
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            side: const BorderSide(color: fieldBorder),
            minimumSize: const Size(0, 40),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    ),
  );
}

/// What went wrong, in one line above the buttons.
class SettingsErrorBanner extends StatelessWidget {
  const SettingsErrorBanner(this.message, {super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 12),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    decoration: BoxDecoration(
      color: const Color(0xFFFDECEC),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: const Color(0xFFF6D2D2)),
    ),
    child: Row(
      children: [
        const Icon(Icons.error_outline, size: 18, color: Color(0xFFB3261E)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            message,
            style: const TextStyle(fontSize: 12.5, color: Color(0xFF8C1D18)),
          ),
        ),
      ],
    ),
  );
}
