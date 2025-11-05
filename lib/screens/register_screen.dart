import 'package:flutter/material.dart';
import 'login_screen.dart';
import '../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final addressController = TextEditingController();
  final phoneController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    addressController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void register() async {
    final message = await AuthService().signUp(
      name: nameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
      address: addressController.text.trim(),
      phone: phoneController.text.trim(),
    );

    if (message == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("สมัครสมาชิกสำเร็จ")),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🌈 พื้นหลังขาว-ม่วงอ่อน เหมือนหน้า Login
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFF5F3FF), // ขาวอมม่วง
              Color(0xFFE3D7F7), // ม่วงอ่อน
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
          child: ListView(
            children: [
              const SizedBox(height: 20),

              // 🔹 ชื่อแอป
              const Text(
                "LynkFlow",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF9B72CF),
                  shadows: [
                    Shadow(
                      color: Colors.black26,
                      offset: Offset(2, 2),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // 🔹 หัวข้อ
              const Text(
                "สร้างบัญชีผู้ใช้ใหม่",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 30),

              // 🟣 ช่องกรอกข้อมูล
              _buildTextField(nameController, "ชื่อผู้ใช้"),
              const SizedBox(height: 14),
              _buildTextField(emailController, "อีเมล", hint: "email@domain.com"),
              const SizedBox(height: 14),
              _buildTextField(passwordController, "รหัสผ่าน",
                  hint: "********", obscure: true),
              const SizedBox(height: 14),
              _buildTextField(addressController, "ที่อยู่"),
              const SizedBox(height: 14),
              _buildTextField(phoneController, "เบอร์โทรศัพท์",
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 28),

              // 🔘 ปุ่มสมัครสมาชิก
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF9B72CF),
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: Colors.black26,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    "สมัครสมาชิก",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Divider(color: Colors.black26),

              // 🔗 ปุ่มกลับไปหน้า Login
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                child: const Text(
                  "มีบัญชีผู้ใช้อยู่แล้ว? เข้าสู่ระบบที่นี่",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF7B4FC9),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 📦 ฟังก์ชันช่วยสร้าง TextField ที่มีธีมเดียวกัน
  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    String? hint,
    bool obscure = false,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
