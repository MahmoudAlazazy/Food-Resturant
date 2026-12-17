import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The address the shopper typed in this session, on the way to a code.
///
/// A verification or reset screen opened by URL has no shopper behind it: the
/// address on it would be one the app made up. The flow records the address the
/// shopper actually entered, and a screen with nothing recorded sends them back
/// to the start instead of rendering.
final pendingEmailProvider = NotifierProvider<PendingEmail, String>(
  PendingEmail.new,
);

class PendingEmail extends Notifier<String> {
  @override
  String build() => '';

  void set(String email) => state = email.trim();

  void clear() => state = '';
}
