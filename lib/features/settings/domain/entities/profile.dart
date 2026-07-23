class Profile {
  final String? id;
  final String? avatarPath;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final String? dateOfBirth;
  final int? age;
  final String? gender;
  final String? occupation;
  final String? company;
  final String? homeAddress;
  final String? city;
  final String? state;
  final String? country;
  final String? postalCode;
  final String? currency;
  final String? language;
  final String? timezone;
  final String? bio;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Profile({
    this.id,
    this.avatarPath,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    this.dateOfBirth,
    this.age,
    this.gender,
    this.occupation,
    this.company,
    this.homeAddress,
    this.city,
    this.state,
    this.country,
    this.postalCode,
    this.currency,
    this.language,
    this.timezone,
    this.bio,
    required this.createdAt,
    required this.updatedAt,
  });

  Profile copyWith({
    String? id,
    String? avatarPath,
    String? fullName,
    String? email,
    String? phoneNumber,
    String? dateOfBirth,
    int? age,
    String? gender,
    String? occupation,
    String? company,
    String? homeAddress,
    String? city,
    String? state,
    String? country,
    String? postalCode,
    String? currency,
    String? language,
    String? timezone,
    String? bio,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Profile(
      id: id ?? this.id,
      avatarPath: avatarPath ?? this.avatarPath,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      occupation: occupation ?? this.occupation,
      company: company ?? this.company,
      homeAddress: homeAddress ?? this.homeAddress,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      currency: currency ?? this.currency,
      language: language ?? this.language,
      timezone: timezone ?? this.timezone,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
