import 'package:v4_career_app/models/career.dart';
import 'package:v4_career_app/models/scholarship.dart';
import 'package:v4_career_app/models/university.dart';

/// Abstract repository for fetching career-related data.
abstract class CareerRepository {
  Future<List<Career>> getCareers();
  Future<Career> getCareerById(String id);
  Future<List<University>> getUniversities();
  Future<List<Scholarship>> getScholarships();
}

/// A mock implementation of the [CareerRepository] that returns static data.
class MockCareerRepository implements CareerRepository {
  final _careers = [
    Career(id: '1', title: 'Software Engineer'),
    Career(id: '2', title: 'UX/UI Designer'),
    Career(id: '3', title: 'Data Scientist'),
  ];

  @override
  Future<List<Career>> getCareers() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _careers;
  }

  @override
  Future<Career> getCareerById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final career = _careers.firstWhere((c) => c.id == id, orElse: () => throw Exception('Career not found'));
    return career;
  }

  @override
  Future<List<University>> getUniversities() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      University(id: 'u1', name: 'Global Tech University'),
      University(id: 'u2', name: 'Creative Arts Institute'),
      University(id: 'u3', name: 'Data Science College'),
    ];
  }

  @override
  Future<List<Scholarship>> getScholarships() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return [
      Scholarship(id: 's1', title: 'Future Innovators Scholarship'),
      Scholarship(id: 's2', title: 'Design for Good Grant'),
      Scholarship(id: 's3', title: 'AI for Tomorrow Award'),
    ];
  }
}