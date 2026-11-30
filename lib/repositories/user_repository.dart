import '../models/nexora_models.dart';
import '../services/firestore_service.dart';

abstract class UserRepository {
  Future<UserModel?> getUserProfile(String uid);
  Future<bool> saveUserProfile({
    required String uid,
    required String fullName,
    required String email,
    required String phone,
    required String aiNickname,
    required String language,
    required String themePreference,
    required String lifeMode,
  });
}

class UserRepositoryImpl implements UserRepository {
  @override
  Future<UserModel?> getUserProfile(String uid) async {
    final data = await FirestoreService.getUserProfile(uid);
    if (data == null) return null;
    return UserModel.fromMap(data, uid);
  }

  @override
  Future<bool> saveUserProfile({
    required String uid,
    required String fullName,
    required String email,
    required String phone,
    required String aiNickname,
    required String language,
    required String themePreference,
    required String lifeMode,
  }) async {
    return await FirestoreService.saveUserProfile(
      uid: uid,
      fullName: fullName,
      email: email,
      phone: phone,
      aiNickname: aiNickname,
      language: language,
      themePreference: themePreference,
      lifeMode: lifeMode,
    );
  }
}
