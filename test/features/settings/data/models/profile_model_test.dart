import 'package:flutter_test/flutter_test.dart';
import 'package:expensio/features/settings/data/models/profile_model.dart';
import 'package:expensio/features/settings/domain/entities/profile.dart';

void main() {
  group('ProfileModel Tests', () {
    final now = DateTime.now();
    final profileMap = {
      'id': '1',
      'avatar_path': 'path/to/avatar.jpg',
      'full_name': 'John Doe',
      'email': 'john.doe@example.com',
      'phone_number': '1234567890',
      'date_of_birth': '1995-05-15',
      'age': 30,
      'gender': 'Male',
      'occupation': 'Developer',
      'company': 'Tech Corp',
      'home_address': '123 Main St',
      'city': 'San Francisco',
      'state': 'CA',
      'country': 'USA',
      'postal_code': '94107',
      'currency': '\$',
      'language': 'English',
      'timezone': 'PST',
      'bio': 'Software developer',
      'created_at': now.toIso8601String(),
      'updated_at': now.toIso8601String(),
    };

    final profileEntity = Profile(
      id: '1',
      avatarPath: 'path/to/avatar.jpg',
      fullName: 'John Doe',
      email: 'john.doe@example.com',
      phoneNumber: '1234567890',
      dateOfBirth: '1995-05-15',
      age: 30,
      gender: 'Male',
      occupation: 'Developer',
      company: 'Tech Corp',
      homeAddress: '123 Main St',
      city: 'San Francisco',
      state: 'CA',
      country: 'USA',
      postalCode: '94107',
      currency: '\$',
      language: 'English',
      timezone: 'PST',
      bio: 'Software developer',
      createdAt: now,
      updatedAt: now,
    );

    test('should parse model from map correctly', () {
      final result = ProfileModel.fromMap(profileMap);
      expect(result.id, equals('1'));
      expect(result.fullName, equals('John Doe'));
      expect(result.email, equals('john.doe@example.com'));
      expect(result.age, equals(30));
    });

    test('should parse model from entity correctly', () {
      final result = ProfileModel.fromEntity(profileEntity);
      expect(result.id, equals(profileEntity.id));
      expect(result.fullName, equals(profileEntity.fullName));
      expect(result.email, equals(profileEntity.email));
      expect(result.createdAt, equals(profileEntity.createdAt));
    });

    test('should output correct map from toMap()', () {
      final model = ProfileModel.fromEntity(profileEntity);
      final result = model.toMap();
      expect(result['id'], equals('1'));
      expect(result['full_name'], equals('John Doe'));
      expect(result['email'], equals('john.doe@example.com'));
      expect(result['created_at'], equals(now.toIso8601String()));
    });
  });
}
