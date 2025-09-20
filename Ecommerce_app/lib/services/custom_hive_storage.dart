import 'package:hive/hive.dart';

import '../models/user_model.dart';

class CustomHiveStorage {
  static const String userBoxName = 'userBox';
  static const String currentUserKey = 'currentUser';

  static Future<void> saveUser(UserModel user) async {
    final box = Hive.box<UserModel>(userBoxName);
    await box.put(currentUserKey, user);
  }

  static UserModel? getUser() {
    final box = Hive.box<UserModel>(userBoxName);
    return box.get(currentUserKey);
  }

  static Future<void> removeUser() async {
    final box = Hive.box<UserModel>(userBoxName);
    await box.delete(currentUserKey);
  }
}
