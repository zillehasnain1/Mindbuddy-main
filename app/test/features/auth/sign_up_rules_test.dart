import 'package:flutter_test/flutter_test.dart';
import 'package:mindbuddy/features/auth/presentation/sign_up_screen.dart';

void main() {
  group('the age check', () {
    // The check runs on the phone and decides whether an account is created at
    // all. Nothing about the date is ever stored (spec §7.1).
    final now = DateTime(2026, 12, 22);

    test('counts whole years', () {
      expect(ageInYears(DateTime(2006, 12, 22), now), 20);
      expect(ageInYears(DateTime(2008, 12, 22), now), 18);
      expect(ageInYears(DateTime(2009, 1, 1), now), 17);
    });

    test('the day before an 18th birthday is still 17', () {
      expect(ageInYears(DateTime(2008, 12, 23), now), 17);
    });

    test('an 18th birthday today counts as 18', () {
      expect(ageInYears(DateTime(2008, 12, 22), now), 18);
    });

    test('a birthday later this month has not happened yet', () {
      expect(ageInYears(DateTime(2008, 12, 31), now), 17);
    });

    test('a birthday earlier this month has happened', () {
      expect(ageInYears(DateTime(2008, 12, 1), now), 18);
    });

    test('29 February is handled without crashing', () {
      expect(ageInYears(DateTime(2008, 2, 29), now), 18);
      expect(ageInYears(DateTime(2008, 2, 29), DateTime(2026, 2, 28)), 17);
      expect(ageInYears(DateTime(2008, 2, 29), DateTime(2026, 3, 1)), 18);
    });

    test('the minimum age is 18', () {
      expect(minimumAge, 18);
    });
  });

  group('the email check', () {
    test('accepts ordinary addresses', () {
      expect(looksLikeEmail('zara@uni.edu.pk'), isTrue);
      expect(looksLikeEmail('  zara.k+notes@example.com  '), isTrue);
      expect(looksLikeEmail('a@b.co'), isTrue);
    });

    test('rejects what Firebase would reject anyway', () {
      expect(looksLikeEmail(''), isFalse);
      expect(looksLikeEmail('zara'), isFalse);
      expect(looksLikeEmail('zara@'), isFalse);
      expect(looksLikeEmail('@uni.edu.pk'), isFalse);
      expect(looksLikeEmail('zara@@uni.edu.pk'), isFalse);
      expect(looksLikeEmail('zara@unipk'), isFalse);
      expect(looksLikeEmail('zara @uni.edu.pk'), isFalse);
      expect(looksLikeEmail('zara@.pk'), isFalse);
      expect(looksLikeEmail('zara@pk.'), isFalse);
    });
  });

  group('the password strength hint', () {
    test('is a hint, and short passwords are weak', () {
      expect(passwordStrength('abc'), PasswordStrength.weak);
      expect(passwordStrength('password1'), PasswordStrength.weak);
    });

    test('rates a long passphrase strong without demanding symbols', () {
      expect(
        passwordStrength('correct horse battery'),
        PasswordStrength.strong,
      );
    });

    test('rates mixed character types strong', () {
      expect(passwordStrength('Chai1234567'), PasswordStrength.strong);
    });

    test('rates a plain ten-letter word fair', () {
      expect(passwordStrength('aaaaaaaaaa'), PasswordStrength.fair);
    });
  });
}
