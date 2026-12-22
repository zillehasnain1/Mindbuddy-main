/// What kind of help a contact offers. Drives the ordering and the wording,
/// never the colour alone.
enum SupportKind {
  /// Ambulance, rescue, police — the number to ring if someone may be in
  /// immediate danger. Always shown beside the helpline (spec §13).
  emergency,

  /// A mental-health helpline.
  helpline,

  /// The university's own counsellor.
  campus;

  static SupportKind fromKey(String? key) => switch (key) {
    'emergency' => SupportKind.emergency,
    'campus' => SupportKind.campus,
    _ => SupportKind.helpline,
  };
}

/// One row on the Support screen.
///
/// A contact with no [phone] is not shown at all — the spec forbids leaving the
/// bracketed placeholder text from the designs on screen (spec §4, change 4).
class SupportContact {
  const SupportContact({
    required this.id,
    required this.name,
    required this.phone,
    required this.kind,
    required this.hours,
    required this.source,
    required this.lastVerified,
  });

  final String id;
  final String name;
  final String phone;
  final SupportKind kind;

  /// Null until the owner has confirmed the opening hours with the service
  /// itself. While it is null the app shows nothing about hours rather than a
  /// guess — in particular it never claims "24/7" (spec §13).
  final String? hours;

  /// Where the number came from, shown in the "where these came from" sheet so
  /// a user can check it themselves.
  final String source;

  /// The date the owner last confirmed this number answers. Null means
  /// unverified; the release check fails while any contact is unverified.
  final DateTime? lastVerified;

  bool get isVerified => lastVerified != null;

  /// A `tel:` URI. Dash and space separators are stripped, because some diallers
  /// reject them.
  Uri get dialUri =>
      Uri(scheme: 'tel', path: phone.replaceAll(RegExp(r'[\s-]'), ''));
}

/// The contacts for one country, in the order they should be offered.
class SupportDirectory {
  const SupportDirectory({
    required this.countryName,
    required this.emergency,
    required this.contacts,
    required this.hoursConfirmed,
  });

  final String countryName;

  /// The emergency number, shown beside the helpline at all times.
  final SupportContact? emergency;

  /// Helplines and the campus counsellor, with incomplete entries removed.
  final List<SupportContact> contacts;

  /// False until the owner has confirmed the published opening hours. While it
  /// is false no hours are displayed anywhere on the screen.
  final bool hoursConfirmed;

  /// True when there is at least one number to offer. A directory can be empty
  /// if the content file is missing, and the screen says so honestly rather
  /// than showing nothing.
  bool get hasAnything => emergency != null || contacts.isNotEmpty;
}
