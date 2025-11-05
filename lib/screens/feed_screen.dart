import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ionicons/ionicons.dart';

import '../../models/post_model.dart';
import '../../providers/post_provider.dart';
import '../../widgets/post_widget.dart';
import 'create_post_screen.dart';
import 'group_list_screen.dart';
import 'notification_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final posts = ref.watch(postProvider);

    // 🔹 แต่ละหน้า
    final List<Widget> pages = [
      RefreshIndicator(
        onRefresh: () async {
          await ref.read(postProvider.notifier).fetchPosts();
        },
        child: posts.isEmpty
            ? const Center(
                child: Text(
                  'ยังไม่มีโพสต์',
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              )
            : ListView.builder(
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  PostModel post = posts[index];
                  return PostWidget(post: post);
                },
              ),
      ),
      const GroupListScreen(),
      Container(), // ใช้ตอนเปิด CreatePost
      const NotificationScreen(),
      const ProfileScreen(),
    ];

    return WillPopScope(
      onWillPop: () async {
        if (_currentIndex != 0) {
          setState(() => _currentIndex = 0);
          return false;
        }
        return true;
      },
      child: Scaffold(
        // 🌈 AppBar ธีมขาว-ม่วง
        appBar: AppBar(
          backgroundColor: const Color(0xFFF5F3FF),
          elevation: 0,
          title: const Text(
            'LynkFlow',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 22,
              color: Color(0xFF9B72CF),
              shadows: [
                Shadow(
                  color: Colors.black26,
                  offset: Offset(1, 1),
                  blurRadius: 4,
                ),
              ],
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Ionicons.search_outline, color: Color(0xFF9B72CF)),
              tooltip: 'Search',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.logout, color: Color(0xFF9B72CF)),
              tooltip: 'Logout',
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
                if (context.mounted) {
                  Navigator.of(context)
                      .pushNamedAndRemoveUntil('/login', (route) => false);
                }
              },
            ),
          ],
        ),

        // 🪶 พื้นหลัง + Animation ตอนสลับหน้า
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF5F3FF), Color(0xFFE3D7F7)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          // 🔥 Animation Fade + Slide
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            switchInCurve: Curves.easeInOut,
            switchOutCurve: Curves.easeInOut,
            transitionBuilder: (Widget child, Animation<double> animation) {
              // รวม Fade และ Slide effect
              final fade = FadeTransition(opacity: animation, child: child);
              final slide = SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0.1, 0), // เลื่อนมาจากขวาเล็กน้อย
                  end: Offset.zero,
                ).animate(animation),
                child: fade,
              );
              return slide;
            },
            child: IndexedStack(
              key: ValueKey<int>(_currentIndex),
              index: _currentIndex,
              children: pages,
            ),
          ),
        ),

        // 🔘 BottomNavigationBar ธีมม่วง
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: const Color(0xFF9B72CF),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          onTap: (index) async {
            if (index == 2) {
              final result = await Navigator.push<bool>(
                context,
                MaterialPageRoute(builder: (_) => const CreatePostScreen()),
              );

              if (result == true) {
                await ref.read(postProvider.notifier).fetchPosts();
                setState(() => _currentIndex = 0);
              }
            } else {
              setState(() => _currentIndex = index);
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Ionicons.home_outline),
              activeIcon: Icon(Ionicons.home),
              label: 'Feed',
            ),
            BottomNavigationBarItem(
              icon: Icon(Ionicons.people_outline),
              activeIcon: Icon(Ionicons.people),
              label: 'Groups',
            ),
            BottomNavigationBarItem(
              icon: Icon(Ionicons.add_circle_outline),
              activeIcon: Icon(Ionicons.add_circle),
              label: 'Post',
            ),
            BottomNavigationBarItem(
              icon: Icon(Ionicons.notifications_outline),
              activeIcon: Icon(Ionicons.notifications),
              label: 'Alerts',
            ),
            BottomNavigationBarItem(
              icon: Icon(Ionicons.person_outline),
              activeIcon: Icon(Ionicons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
