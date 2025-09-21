import 'package:flutter_test/flutter_test.dart';
import 'package:v4_career_app/models/career.dart';
import 'package:v4_career_app/repositories/career_repository.dart';

void main() {
  group('MockCareerRepository', () {
    test('getCareers returns a list of careers', () async {
      final repository = MockCareerRepository();
      final careers = await repository.getCareers();

      expect(careers, isA<List<Career>>());
      expect(careers, isNotEmpty);
      expect(careers.first.title, 'Software Engineer');
    });
  });
}