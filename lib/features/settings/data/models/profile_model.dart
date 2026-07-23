import '../../domain/entities/profile.dart';

class ProfileModel extends Profile {
  const ProfileModel({
    super.id,
    super.avatarPath,
    required super.fullName,
    required super.email,
    super.phoneNumber,
    super.dateOfBirth,
    super.age,
    super.gender,
    super.occupation,
    super.company,
    super.homeAddress,
    super.city,
    super.state,
    super.country,
    super.postalCode,
    super.currency,
    super.language,
    super.timezone,
    super.bio,
    required super.createdAt,
    required super.updatedAt,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'] as String?,
      avatarPath: map['avatar_path'] as String?,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      phoneNumber: map['phone_number'] as String?,
      dateOfBirth: map['date_of_birth'] as String?,
      age: map['age'] as int?,
      gender: map['gender'] as String?,
      occupation: map['occupation'] as String?,
      company: map['company'] as String?,
      homeAddress: map['home_address'] as String?,
      city: map['city'] as String?,
      state: map['state'] as String?,
      country: map['country'] as String?,
      postalCode: map['postal_code'] as String?,
      currency: map['currency'] as String?,
      language: map['language'] as String?,
      timezone: map['timezone'] as String?,
      bio: map['bio'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  factory ProfileModel.fromEntity(Profile profile) {
    return ProfileModel(
      id: profile.id,
      avatarPath: profile.avatarPath,
      fullName: profile.fullName,
      email: profile.email,
      phoneNumber: profile.phoneNumber,
      dateOfBirth: profile.dateOfBirth,
      age: profile.age,
      gender: profile.gender,
      occupation: profile.occupation,
      company: profile.company,
      homeAddress: profile.homeAddress,
      city: profile.city,
      state: profile.state,
      country: profile.country,
      postalCode: profile.postalCode,
      currency: profile.currency,
      language: profile.language,
      timezone: profile.timezone,
      bio: profile.bio,
      createdAt: profile.createdAt,
      updatedAt: profile.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'avatar_path': avatarPath,
      'full_name': fullName,
      'email': email,
      'phone_number': phoneNumber,
      'date_of_birth': dateOfBirth,
      'age': age,
      'gender': gender,
      'occupation': occupation,
      'company': company,
      'home_address': homeAddress,
      'city': city,
      'state': state,
      'country': country,
      'postal_code': postalCode,
      'currency': currency,
      'language': language,
      'timezone': timezone,
      'bio': bio,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
