import 'package:v4_career_app/models/user.dart';

// Abstract class definition remains the same...
abstract class UserRepository {
  Future<User> getProfile();
  Future<Map<String, String>> getSavedItems();
  Future<void> saveItem(String itemId, String itemType);
  Future<void> removeItem(String itemId);
  Future<void> updateProfile(User user);
}


class MockUserRepository implements UserRepository {
  final Map<String, String> _savedItems = {};
  // User object now includes points
  User _user = const User(id: 'uuid-123', name: 'Jane Doe', email: 'jane.doe@example.com', points: 1250);

  @override
  Future<User> getProfile() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _user;
  }

  @override
  Future<void> updateProfile(User user) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _user = user;
  }

  // Other methods remain the same...
  @override
  Future<Map<String, String>> getSavedItems() async {
    await Future.delayed(const Duration(milliseconds: 100));
    return Map.from(_savedItems);
  }

  @override
  Future<void> saveItem(String itemId, String itemType) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _savedItems[itemId] = itemType;
  }

  @override
  Future<void> removeItem(String itemId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _savedItems.remove(itemId);
  }
}