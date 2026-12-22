import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mindbuddy/features/support/data/support_repository.dart';
import 'package:mindbuddy/features/support/domain/support_contact.dart';

void main() {
  group('parseSupportDirectory', () {
    test('drops an entry with no name or phone instead of rendering it', () {
      // The designs show bracketed placeholders for the campus counsellor.
      // Spec §4 change 4 says real contacts replace that text — so an entry the
      // owner has not filled in must disappear, not appear as brackets.
      final directory = parseSupportDirectory({
        'countryName': 'Pakistan',
        'contacts': [
          {
            'id': 'a',
            'name': 'Helpline',
            'phone': '0311-0000000',
            'kind': 'helpline',
          },
          {'id': 'b', 'name': null, 'phone': null, 'kind': 'campus'},
          {'id': 'c', 'name': 'No number', 'phone': '', 'kind': 'helpline'},
          {'id': 'd', 'name': '  ', 'phone': '15', 'kind': 'emergency'},
        ],
      });

      expect(directory.contacts.map((c) => c.id), ['a']);
    });

    test('reads the emergency contact separately from the list', () {
      final directory = parseSupportDirectory({
        'emergency': {
          'id': 'rescue',
          'name': 'Rescue',
          'phone': '1122',
          'kind': 'emergency',
        },
        'contacts': <dynamic>[],
      });

      expect(directory.emergency?.id, 'rescue');
      expect(directory.emergency?.kind, SupportKind.emergency);
      expect(directory.hasAnything, isTrue);
    });

    test('an unverified contact is marked unverified', () {
      final directory = parseSupportDirectory({
        'contacts': [
          {
            'id': 'a',
            'name': 'Helpline',
            'phone': '0311-0000000',
            'lastVerified': null,
          },
          {
            'id': 'b',
            'name': 'Checked',
            'phone': '15',
            'lastVerified': '2026-12-01',
          },
        ],
      });

      expect(directory.contacts[0].isVerified, isFalse);
      expect(directory.contacts[1].isVerified, isTrue);
      expect(directory.contacts[1].lastVerified, DateTime(2026, 12, 1));
    });

    test('hoursConfirmed is false unless the file says true', () {
      expect(
        parseSupportDirectory({'contacts': <dynamic>[]}).hoursConfirmed,
        isFalse,
      );
      expect(
        parseSupportDirectory({'hoursConfirmed': true, 'contacts': <dynamic>[]})
            .hoursConfirmed,
        isTrue,
      );
    });

    test(
      'an empty directory reports that it has nothing, rather than crashing',
      () {
        final directory = parseSupportDirectory({'contacts': <dynamic>[]});
        expect(directory.hasAnything, isFalse);
      },
    );
  });

  group('SupportContact.dialUri', () {
    test('strips dashes and spaces so every dialler accepts the number', () {
      const contact = SupportContact(
        id: 'umang',
        name: 'Umang',
        phone: '0311-778 6264',
        kind: SupportKind.helpline,
        hours: null,
        source: 'test',
        lastVerified: null,
      );

      expect(contact.dialUri.toString(), 'tel:03117786264');
    });
  });

  group('the shipped contact file', () {
    late Map<String, dynamic> json;

    setUpAll(() {
      json = jsonDecode(
        File('assets/content/support_pk.json').readAsStringSync(),
      ) as Map<String, dynamic>;
    });

    test('is valid and parses', () {
      final directory = parseSupportDirectory(json);
      expect(directory.countryName, 'Pakistan');
      expect(directory.hasAnything, isTrue);
    });

    test('never claims opening hours the owner has not confirmed', () {
      // Directories disagree about the Umang helpline's hours, so until the
      // owner confirms them the app shows none at all (spec §13).
      final directory = parseSupportDirectory(json);
      expect(directory.hoursConfirmed, isFalse);
      for (final c in [?directory.emergency, ...directory.contacts]) {
        expect(
          c.hours,
          isNull,
          reason: '${c.name} carries hours that have not been confirmed',
        );
      }
    });

    test('contains no "24/7" claim anywhere in a displayable field', () {
      final directory = parseSupportDirectory(json);
      for (final c in [?directory.emergency, ...directory.contacts]) {
        expect(c.hours ?? '', isNot(contains('24/7')));
        expect(c.name, isNot(contains('24/7')));
      }
    });

    test('the campus counsellor is not shown until the owner supplies it', () {
      final directory = parseSupportDirectory(json);
      expect(
        directory.contacts.map((c) => c.id),
        isNot(contains('campus-counsellor')),
      );
    });

    test('offers the emergency number beside the helpline', () {
      final directory = parseSupportDirectory(json);
      expect(directory.emergency, isNotNull);
      expect(
        directory.contacts.any((c) => c.kind == SupportKind.helpline),
        isTrue,
      );
    });

    test('every entry records where its number came from', () {
      final directory = parseSupportDirectory(json);
      for (final c in [?directory.emergency, ...directory.contacts]) {
        expect(c.source, isNotEmpty);
        expect(c.source, isNot('unknown'));
      }
    });
  });
}
