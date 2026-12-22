/// Someone the user chose to be able to reach quickly (spec §7.12).
///
/// Spec §11's table puts this on **this phone only**: it is another person's
/// name and number, that person never agreed to be in anyone's app, and it is
/// never uploaded, never synced and never sent to the Worker.
class TrustedContact {
  const TrustedContact({required this.name, required this.phone});

  final String name;

  /// As the user typed it. Normalised only when a link is built from it.
  final String phone;

  bool get isUsable => name.trim().isNotEmpty && phone.trim().isNotEmpty;

  /// Digits only, with a leading `+` kept. Composers and `wa.me` both dislike
  /// spaces, dashes and brackets.
  String get dialDigits {
    final trimmed = phone.trim();
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    return trimmed.startsWith('+') ? '+$digits' : digits;
  }

  /// Opens the SMS composer with the draft filled in.
  ///
  /// The app never sends it: the user reads the draft, changes whatever they
  /// want and presses send themselves (spec §7.12).
  Uri smsUri(String draft) =>
      Uri(scheme: 'sms', path: dialDigits, queryParameters: {'body': draft});

  /// The same thing through WhatsApp, which many students use instead of SMS.
  ///
  /// `wa.me` needs the number without a `+` and without spaces.
  Uri whatsAppUri(String draft) =>
      Uri.https('wa.me', '/${dialDigits.replaceAll('+', '')}', {'text': draft});

  Uri get callUri => Uri(scheme: 'tel', path: dialDigits);

  Map<String, Object?> toJson() => {'name': name, 'phone': phone};

  static TrustedContact? tryFromJson(Map<String, Object?> json) {
    final name = json['name'];
    final phone = json['phone'];
    if (name is! String || phone is! String) return null;
    final contact = TrustedContact(name: name, phone: phone);
    return contact.isUsable ? contact : null;
  }

  /// Never includes the name or the number, so it is safe anywhere near a log.
  @override
  String toString() => 'TrustedContact(set)';
}
