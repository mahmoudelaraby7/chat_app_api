import 'package:chat_app_api/Calls%20Page/calls_page.dart' show CallsPage;
import 'package:chat_app_api/Calls%20Page/contacts_page.dart' show ContactsPage;
import 'package:chat_app_api/Chat%20Page/chat_page.dart' show ChatPage;
import 'package:chat_app_api/constants.dart';
import 'package:flutter/material.dart';

class ChatHomePage extends StatefulWidget {
  const ChatHomePage({super.key});

  @override
  State<ChatHomePage> createState() => _ChatHomePageState();
}

class _ChatHomePageState extends State<ChatHomePage> {
  int currentIndex = 0;

  late final List<Widget> pages;

  @override
  void initState() {
    super.initState();
    // قائمة الصفحات للـ bottom navigation
    pages = [
      const ChatPage(),
      const CallsPage(),   // تم إزالة أي parameters Required
      const ContactsPage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      // عرض الصفحة الحالية
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),

      // Bottom Navigation
      bottomNavigationBar: Container(
        height: 75,
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            bottomItem(0, "images/chat.png", "Chats"),
            bottomItem(1, "images/call_icon.png", "Calls"),
            bottomItem(2, "images/i.png", "Contacts"),
          ],
        ),
      ),

      // Floating Action Button
      floatingActionButton: FloatingActionButton(
        backgroundColor: primaryColor,
        onPressed: () {
          // إضافة إجراء هنا إذا حبيت
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget bottomItem(int index, String image, String title) {
    final isActive = currentIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          currentIndex = index;
        });
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            image,
            height: 24,
            color: isActive ? primaryColor : secondaryColor,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isActive ? primaryColor : secondaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
