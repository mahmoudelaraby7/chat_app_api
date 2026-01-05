import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../Model/model.dart';
import '../Calls Page/calls_page.dart';

class ChatDetailPage extends StatefulWidget {
  final UserDetail chat;
  const ChatDetailPage({super.key, required this.chat});

  @override
  State<ChatDetailPage> createState() => _ChatDetailPageState();
}

class _ChatDetailPageState extends State<ChatDetailPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, String>> messages = [];
  final Color mainColor = const Color(0xFF9D0DA2);
  bool isTyping = false;

  // رابط السيرفر Node.js
  final String serverUrl = "http://10.51.186.84:3000/chat"; // استبدل بالـ IP الصحيح
// استبدل بالـ IP الحقيقي

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({'role': 'user', 'content': text});
      _controller.clear();
      isTyping = true;
    });

    _scrollToBottom();

    final reply = await getServerResponseWithRetry(text);

    setState(() {
      messages.add({'role': 'assistant', 'content': reply});
      isTyping = false;
    });

    _scrollToBottom();
  }

  // Retry عند خطأ من السيرفر أو 429
  Future<String> getServerResponseWithRetry(String prompt, {int retries = 5}) async {
    int attempt = 0;
    while (attempt < retries) {
      final response = await _getServerResponse(prompt);
      if (!response.contains("429") && !response.contains("حدث خطأ")) {
        return response;
      }
      attempt++;
      await Future.delayed(Duration(seconds: 2 * attempt));
    }
    return "خطأ: تجاوز الحد الأقصى من المحاولات بسبب 429 أو مشكلة في السيرفر";
  }

  Future<String> _getServerResponse(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse(serverUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'prompt': prompt}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['response'] ?? "لا يوجد رد من السيرفر";
      } else if (response.statusCode == 429) {
        return "خطأ: معدل الطلبات عالي جدًا (429)";
      } else if (response.statusCode == 401) {
        return "خطأ: مفتاح API غير صالح أو منتهي الصلاحية على السيرفر";
      } else {
        return "خطأ في السيرفر: ${response.statusCode}";
      }
    } catch (e) {
      return "حدث خطأ في الاتصال بالسيرفر: $e";
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: BackButton(color: Colors.black),
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: AssetImage(widget.chat.image),
            ),
            const SizedBox(width: 10),
            Text(
              widget.chat.name,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.call, color: mainColor),
            onPressed: () {
              callHistory.add(CallDetail(
                userName: widget.chat.name,
                userImage: widget.chat.image,
                callType: "audio",
                time: DateTime.now(),
              ));
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CallsPage()),
              );
            },
          ),
          IconButton(
            icon: Icon(Icons.videocam, color: mainColor),
            onPressed: () {
              callHistory.add(CallDetail(
                userName: widget.chat.name,
                userImage: widget.chat.image,
                callType: "video",
                time: DateTime.now(),
              ));
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CallsPage()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isUser ? mainColor.withOpacity(0.2) : Colors.grey[200],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      msg['content']!,
                      style: const TextStyle(fontSize: 14, color: Colors.black),
                    ),
                  ),
                );
              },
            ),
          ),
          if (isTyping)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  CircularProgressIndicator(color: mainColor),
                  const SizedBox(width: 10),
                  const Text("ChatGPT يكتب..."),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: "اكتب رسالة...",
                      filled: true,
                      fillColor: Colors.grey[200],
                      contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: mainColor,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white),
                    onPressed: sendMessage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
