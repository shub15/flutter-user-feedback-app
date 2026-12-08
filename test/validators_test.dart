import 'package:flutter_test/flutter_test.dart';
import 'package:user_feedback/core/validators.dart';

void main() {
  group('name', () {
    test('rejects empty and very short values', () {
      expect(Validators.name(null), isNotNull);
      expect(Validators.name('  '), isNotNull);
      expect(Validators.name('A'), isNotNull);
    });

    test('accepts a normal name', () {
      expect(Validators.name('Aarav Mehta'), isNull);
    });
  });

  group('email', () {
    test('rejects malformed addresses', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('missing@domain'), isNotNull);
    });

    test('accepts valid addresses', () {
      expect(Validators.email('aarav@company.com'), isNull);
      expect(Validators.email('  aarav@company.co.in  '), isNull);
    });
  });

  group('contact', () {
    test('requires a plausible number of digits', () {
      expect(Validators.contact('12345'), isNotNull);
      expect(Validators.contact('1234567890123456'), isNotNull);
    });

    test('accepts formatted numbers', () {
      expect(Validators.contact('+91 98765 43210'), isNull);
      expect(Validators.contact('(022) 1234-5678'), isNull);
    });
  });

  group('issue title and description', () {
    test('rejects empty/short values', () {
      expect(Validators.issueTitle(''), isNotNull);
      expect(Validators.issueTitle('Hi'), isNotNull);
      expect(Validators.description(''), isNotNull);
      expect(Validators.description('Too short'), isNotNull);
    });

    test('accepts complete values', () {
      expect(Validators.issueTitle('App crashes on launch'), isNull);
      expect(
        Validators.description(
          'The app closes immediately after tapping the start button.',
        ),
        isNull,
      );
    });
  });
}
