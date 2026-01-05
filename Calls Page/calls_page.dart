import 'package:flutter/material.dart';
import '../Model/model.dart';

class CallsPage extends StatelessWidget {
  const CallsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Calls"),
        backgroundColor: const Color(0xFF9D0DA2),
        foregroundColor: Colors.white,
        elevation: 1,
      ),
      body: callHistory.isEmpty
          ? const Center(child: Text("لا توجد مكالمات بعد"))
          : ListView.builder(
              itemCount: callHistory.length,
              itemBuilder: (context, index) {
                final call = callHistory[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: AssetImage(call.userImage),
                  ),
                  title: Text(call.userName),
                  subtitle: Text(
                    "${call.callType.toUpperCase()} • ${call.time.hour.toString().padLeft(2,'0')}:${call.time.minute.toString().padLeft(2,'0')}",
                  ),
                  trailing: Icon(
                    call.callType == "audio" ? Icons.call : Icons.videocam,
                    color: call.callType == "audio" ? Colors.green : Colors.blue,
                  ),
                );
              },
            ),
    );
  }
}
