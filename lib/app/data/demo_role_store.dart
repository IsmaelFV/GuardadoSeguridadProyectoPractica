import 'package:shared_preferences/shared_preferences.dart';
import 'mock_models.dart';

class DemoRoleStore {
  static const String demoRoleKey = 'taskflowia.demo_role';

  Future<DemoRole?> load() async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? value = preferences.getString(demoRoleKey);
    if (value == null) return null;

    try {
      return DemoRole.values.firstWhere((e) => e.name == value);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(DemoRole? role) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    if (role == null) {
      await preferences.remove(demoRoleKey);
    } else {
      await preferences.setString(demoRoleKey, role.name);
    }
  }
}
