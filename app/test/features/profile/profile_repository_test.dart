import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mindbuddy/core/errors/failures.dart';
import 'package:mindbuddy/features/auth/domain/auth_state.dart';
import 'package:mindbuddy/features/profile/data/profile_repository.dart';
import 'package:mindbuddy/features/profile/domain/user_profile.dart';

const _uid = 'user-1';

ConsentRecord _consent({bool aiChat = false}) => ConsentRecord(
  version: ConsentRecord.currentVersion,
  wellbeingData: true,
  aiChat: aiChat,
  notifications: false,
  at: DateTime.utc(2026, 12, 1),
);

void main() {
  group('the Firestore profile', () {
    late FakeFirebaseFirestore firestore;
    late FirestoreProfileRepository profiles;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      profiles = FirestoreProfileRepository(firestore);
    });

    Future<Map<String, dynamic>?> stored() async =>
        (await firestore.collection('users').doc(_uid).get()).data();

    test(
      'stores that the age was confirmed, and nothing about the date',
      () async {
        await profiles.create(
          _uid,
          UserProfile(ageConfirmed: true, consent: _consent()),
        );

        final data = await stored();
        expect(data, isNotNull);
        expect(data!['ageConfirmed'], isTrue);

        // Spec §7.1 and the project's hard rules: no date of birth, no age.
        // This is written as a check on the whole document rather than on named
        // fields, so a future field cannot smuggle one in.
        final keys = data.keys.map((key) => key.toLowerCase()).toList();
        for (final forbidden in ['dob', 'birth', 'age', 'dateofbirth']) {
          expect(
            keys.where(
              (key) => key.contains(forbidden) && key != 'ageconfirmed',
            ),
            isEmpty,
            reason: 'the profile must not carry anything like "$forbidden"',
          );
        }
      },
    );

    test('round-trips everything it stores', () async {
      final written = UserProfile(
        ageConfirmed: true,
        nickname: 'Zara',
        consent: _consent(aiChat: true),
        locale: 'ur',
        chatLanguage: 'roman-ur',
        theme: 'dark',
        reminder: const ReminderSetting(enabled: true, hour: 21, minute: 30),
        universityId: 'other',
        semesterEnd: DateTime.utc(2027, 1, 15),
        keyCreatedAt: DateTime.utc(2026, 12, 2),
      );
      await profiles.create(_uid, written);

      final read = await profiles.read(_uid);
      expect(read, isNotNull);
      expect(read!.ageConfirmed, isTrue);
      expect(read.nickname, 'Zara');
      expect(read.locale, 'ur');
      expect(read.chatLanguage, 'roman-ur');
      expect(read.theme, 'dark');
      expect(read.reminder?.enabled, isTrue);
      expect(read.reminder?.hour, 21);
      expect(read.reminder?.minute, 30);
      expect(read.universityId, 'other');
      // A Firestore timestamp comes back in the phone's own zone, so the
      // instant is what matters, not the wall clock on it.
      expect(
        read.semesterEnd!.isAtSameMomentAs(DateTime.utc(2027, 1, 15)),
        isTrue,
      );
      expect(
        read.keyCreatedAt!.isAtSameMomentAs(DateTime.utc(2026, 12, 2)),
        isTrue,
      );
      expect(read.consent?.aiChat, isTrue);
      expect(read.consent?.isCurrent, isTrue);
      expect(read.schemaVersion, UserProfile.currentSchemaVersion);
    });

    test(
      'reads a document that is not there as null, not as an error',
      () async {
        expect(await profiles.read('nobody'), isNull);
      },
    );

    test('an update can clear a field the user removed', () async {
      await profiles.create(
        _uid,
        UserProfile(
          ageConfirmed: true,
          consent: _consent(),
          nickname: 'Zara',
          semesterEnd: DateTime.utc(2027, 1, 15),
        ),
      );

      final existing = (await profiles.read(_uid))!;
      await profiles.update(
        _uid,
        existing.copyWith(clearNickname: true, clearSemesterEnd: true),
      );

      final data = await stored();
      // A merge write leaves out what it does not mention, so clearing has to
      // be asked for explicitly — otherwise the old nickname would stay.
      expect(data!.containsKey('nickname'), isFalse);
      expect(data.containsKey('semesterEnd'), isFalse);
      expect(data['consent'], isNotNull);
    });

    test('an update never drops the key timestamp', () async {
      await profiles.create(_uid, const UserProfile(ageConfirmed: true));
      await profiles.markKeyCreated(_uid, DateTime.utc(2026, 12, 3));

      final existing = (await profiles.read(_uid))!;
      await profiles.update(_uid, existing.copyWith(nickname: 'Zara'));

      // Losing this would send the user's other phone down the "make a new
      // key" path and orphan everything written here.
      expect((await profiles.read(_uid))!.keyCreatedAt, isNotNull);
    });

    test('saving consent leaves the rest of the profile alone', () async {
      await profiles.create(
        _uid,
        UserProfile(ageConfirmed: true, nickname: 'Zara', consent: _consent()),
      );

      await profiles.saveConsent(_uid, _consent(aiChat: true));

      final read = (await profiles.read(_uid))!;
      expect(read.consent?.aiChat, isTrue);
      expect(read.nickname, 'Zara');
      expect(read.ageConfirmed, isTrue);
    });

    test('watch emits the profile and then every change', () async {
      final seen = <UserProfile?>[];
      final subscription = profiles.watch(_uid).listen(seen.add);
      addTearDown(subscription.cancel);

      await Future<void>.delayed(Duration.zero);
      await profiles.create(
        _uid,
        UserProfile(ageConfirmed: true, consent: _consent()),
      );
      await Future<void>.delayed(Duration.zero);

      expect(seen.first, isNull);
      expect(seen.last?.ageConfirmed, isTrue);
    });

    test('deleting the document leaves nothing behind', () async {
      await profiles.create(_uid, const UserProfile(ageConfirmed: true));
      await profiles.deleteProfileDocument(_uid);
      expect(await stored(), isNull);
    });
  });

  group('the profile fake', () {
    late FakeProfileRepository profiles;

    setUp(() => profiles = FakeProfileRepository());
    tearDown(() => profiles.dispose());

    test('refuses a profile that has not confirmed an age', () async {
      // The real rules refuse this, so the fake must too — otherwise a test
      // would pass here and fail against Firestore.
      await expectLater(
        profiles.create(_uid, const UserProfile(ageConfirmed: false)),
        throwsA(isA<Failure>()),
      );
      expect(await profiles.read(_uid), isNull);
    });

    test('emits what is there now, then every write', () async {
      await profiles.create(
        _uid,
        UserProfile(ageConfirmed: true, consent: _consent()),
      );

      final seen = <UserProfile?>[];
      final subscription = profiles.watch(_uid).listen(seen.add);
      addTearDown(subscription.cancel);
      await Future<void>.delayed(Duration.zero);

      await profiles.markKeyCreated(_uid, DateTime.utc(2026, 12, 3));
      await Future<void>.delayed(Duration.zero);

      expect(seen.length, 2);
      expect(seen.first?.keyCreatedAt, isNull);
      expect(
        seen.last!.keyCreatedAt!.isAtSameMomentAs(DateTime.utc(2026, 12, 3)),
        isTrue,
      );
    });

    test('does not emit another user\'s changes', () async {
      await profiles.create(_uid, const UserProfile(ageConfirmed: true));
      await profiles.create('user-2', const UserProfile(ageConfirmed: true));

      final seen = <UserProfile?>[];
      final subscription = profiles.watch(_uid).listen(seen.add);
      addTearDown(subscription.cancel);
      await Future<void>.delayed(Duration.zero);

      await profiles.markKeyCreated('user-2', DateTime.utc(2026, 12, 3));
      await Future<void>.delayed(Duration.zero);

      expect(seen.length, 1);
    });

    test('refuses consent for a profile that does not exist', () async {
      await expectLater(
        profiles.saveConsent(_uid, _consent()),
        throwsA(isA<Failure>()),
      );
    });
  });
}
