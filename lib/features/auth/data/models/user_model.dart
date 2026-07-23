import '../../domain/entities/app_user.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;

class UserModel extends AppUser {
  const UserModel({
    required super.uid,
    required super.email,
    super.displayName,
  });

  factory UserModel.fromFirebase(firebase.User user) {
    return UserModel(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
    );
  }
}
