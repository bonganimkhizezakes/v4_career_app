import 'package:flutter_test/flutter_test.dart';
import 'package:v4_career_app/models/user.dart';
import 'package:v4_career_app/repositories/user_repository.dart';

void main() {
  group('MockUserRepository', () {
    test('getProfile returns a user object', () async {
      final repository = MockUserRepository();
      final user = await repository.getProfile();

      expect(user, isA<User>());
      expect(user.name, 'Jane Doe');
    });
  });
}