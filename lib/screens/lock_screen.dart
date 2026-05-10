import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class LockScreen extends StatefulWidget {
  @override
  _LockScreenState createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  TextEditingController pinController = TextEditingController();
  TextEditingController confirmController = TextEditingController();

  bool isSetup = false;
  String error = "";

  @override
  void initState() {
    super.initState();
    checkPin();
  }

  void checkPin() async {
    final saved = await AuthService.getPin();

    setState(() {
      isSetup = saved == null;
    });
  }

  void handleSubmit() async {
    if (isSetup) {
      // 👉 BUAT PIN
      if (pinController.text.length < 4) {
        setState(() => error = "PIN minimal 4 digit");
        return;
      }

      if (pinController.text != confirmController.text) {
        setState(() => error = "PIN tidak sama");
        return;
      }

      await AuthService.setPin(pinController.text);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );
    } else {
      // 👉 LOGIN
      bool valid = await AuthService.verify(pinController.text);

      if (valid) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
        );
      } else {
        setState(() => error = "PIN salah");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isSetup ? "Buat PIN 🔐" : "Masukkan PIN 🔑",
                style: TextStyle(fontSize: 20),
              ),

              SizedBox(height: 20),

              TextField(
                controller: pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "PIN",
                  border: OutlineInputBorder(),
                ),
              ),

              if (isSetup) ...[
                SizedBox(height: 10),
                TextField(
                  controller: confirmController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Konfirmasi PIN",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],

              SizedBox(height: 20),

              ElevatedButton(
                onPressed: handleSubmit,
                child: Text(isSetup ? "Simpan PIN" : "Masuk"),
              ),

              SizedBox(height: 10),

              Text(
                error,
                style: TextStyle(color: Colors.red),
              )
            ],
          ),
        ),
      ),
    );
  }
}