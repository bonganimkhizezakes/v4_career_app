import 'package:equatable/equatable.dart';

class User extends Equatable {
  final String id;
  final String name;
  final String email;
  final int points;

  const User({ // Added 'const'
    required this.id,
    required this.name,
    required this.email,
    this.points = 0,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    int? points,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      points: points ?? this.points,
    );
  }

  @override
  List<Object?> get props => [id, name, email, points];
}