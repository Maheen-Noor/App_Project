import 'package:flutter_test/flutter_test.dart';
import 'package:talaash_app/data/pakistan_universities.dart';

void main() {
  group('Pakistan universities', () {
    test('contains at least 50 universities with city and domain', () {
      expect(pakistanUniversities.length, greaterThanOrEqualTo(50));
      for (final university in pakistanUniversities) {
        expect(university.name, isNotEmpty);
        expect(university.city, isNotEmpty);
        expect(university.studentEmailDomain, endsWith('.edu.pk'));
      }
    });

    test('search matches name, city and email domain', () {
      expect(
        searchPakistanUniversities('Sahiwal').map((u) => u.name),
        contains('COMSATS University Sahiwal Campus'),
      );
      expect(
        searchPakistanUniversities('nust.edu.pk').single.city,
        'Islamabad',
      );
    });

    test('student email domain resolves to its university', () {
      expect(
        pakistanUniversityForEmail('fa24-bse-105@cuisahiwal.edu.pk')?.city,
        'Sahiwal',
      );
      expect(
        pakistanUniversityForEmail('student@student.nust.edu.pk')?.name,
        contains('National University'),
      );
      expect(pakistanUniversityForEmail('someone@gmail.com'), isNull);
    });
  });
}
