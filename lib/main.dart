import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// ✅ Import หน้าทั้งหมดที่ใช้
import 'screens/splash_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/edit_profile_screen.dart';
import 'screens/register_screen.dart';
import 'screens/create_post_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/notification_screen.dart';
import 'screens/other_profile_screen.dart';
import 'screens/post_detail_screen.dart'; // ✅ เพิ่มตรงนี้

import 'models/user_model.dart'; // 🆕 ใช้แปลงข้อมูล user จาก Firestore

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LynkFlow',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        colorScheme: ColorScheme.fromSwatch().copyWith(
          secondary: Colors.purpleAccent,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.purple,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),

      // ✅ Routes หลักทั้งหมด
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/feed': (context) => const FeedScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/edit_profile': (context) => const EditProfileScreen(),
        '/create_post': (context) => const CreatePostScreen(),
        '/chat': (context) => const ChatScreen(),
        '/notifications': (context) => const NotificationScreen(),
        '/other_profile': (context) => const OtherProfileScreenPlaceholder(),

        // ✅ เพิ่มเส้นทางของหน้าโพสต์
        '/post_detail': (context) {
          final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
          final postId = args?['postId'];
          final isGroup = args?['isGroup'] ?? false;

          if (postId == null) {
            return const Scaffold(
              body: Center(child: Text('❌ ไม่พบโพสต์ที่ต้องการแสดง')),
            );
          }

          return PostDetailScreen(postId: postId, isGroup: isGroup);
        },
      },

      // ✅ หน้าเริ่มต้น
      home: const SplashScreen(),

      // ✅ กัน route error
      onUnknownRoute: (settings) {
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(child: Text('❌ ไม่พบเส้นทางที่เรียก')),
          ),
        );
      },
    );
  }
}

/// 🧭 Placeholder สำหรับเปิดหน้าโปรไฟล์ของผู้อื่นผ่าน userId
class OtherProfileScreenPlaceholder extends StatelessWidget {
  const OtherProfileScreenPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    final userId = args?['userId'];

    if (userId == null) {
      return const Scaffold(
        body: Center(
          child: Text('❌ ไม่พบข้อมูลผู้ใช้'),
        ),
      );
    }

    return Scaffold(
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('users').doc(userId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text('ไม่พบผู้ใช้ ❌'));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final user = UserModel.fromMap(data);

          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => OtherProfileScreen(user: user),
              ),
            );
          });

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
