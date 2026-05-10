import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const key = "pin";

  static Future<void> setPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, pin);
  }

  static Future<String?> getPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  static Future<bool> verify(String input) async {
    final pin = await getPin();
    return pin == input;
  }
}