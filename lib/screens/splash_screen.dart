import 'package:flutter/material.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF5F3FF), // ขาวอมม่วง
              Color(0xFFD9C9F5), // ม่วงอ่อน
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 🔹 โลโก้
            Image.asset(
              'assets/logo.png', // 👉 เปลี่ยน path เป็นโลโก้จริงของคุณ
              height: 100,
            ),
            const SizedBox(height: 25),

            // 🔹 ชื่อแอป
            const Text(
              'LynkFlow',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF9B72CF), // ม่วงอ่อนชัดเจน
                shadows: [
                  Shadow(
                    color: Colors.black26,
                    offset: Offset(2, 2),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 45),

            // 🔹 ปุ่ม Login / Signup
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildButton(
                  context,
                  "Login",
                  const LoginScreen(),
                  Colors.deepPurpleAccent.withOpacity(0.8),
                ),
                const SizedBox(width: 20),
                _buildButton(
                  context,
                  "Signup",
                  const RegisterScreen(),
                  Colors.purpleAccent.withOpacity(0.8),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 🎨 ฟังก์ชันสร้างปุ่ม
  Widget _buildButton(
      BuildContext context, String text, Widget screen, Color color) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 3,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
      ),
      onPressed: () =>
          Navigator.push(context, MaterialPageRoute(builder: (_) => screen)),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
