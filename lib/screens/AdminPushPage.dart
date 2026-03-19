import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AdminPushPage extends StatefulWidget {
  const AdminPushPage({super.key});

  @override
  State<AdminPushPage> createState() => _AdminPushPageState();
}

class _AdminPushPageState extends State<AdminPushPage> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  bool _isSending = false;

  Future<void> sendPushToTopic() async {
    setState(() => _isSending = true);

    const serverKey = "AAAAUktvKog:APA91bEhk5fdZR9vcBOahn4hLhn5V0oIcdWXCoqJJO5_FuI3LztiMrPcIATaEWWT7dzc3nS5wML5KWL1zFqSqVQWR6myVagdeLElpJfQi-v3QCg2XyW1oVlYc65pG6RRv7PB50InZQ1mE7UhIG-GbdvsM7WEMK3t7w"; // ⚠️ protect

    final response = await http.post(
      Uri.parse("https://fcm.googleapis.com/fcm/send"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "key=$serverKey",
      },
      body: jsonEncode({
        "to": "/topics/radio_users",
        "notification": {
          "title": _titleController.text,
          "body": _bodyController.text,
        },
        "data": {
          "action": "play"
        }
      }),
    );

    setState(() => _isSending = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          response.statusCode == 200
              ? "✅ Sent to ALL users"
              : "❌ Failed: ${response.body}",
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Admin Broadcast")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            TextField(
              controller: _bodyController,
              decoration: const InputDecoration(labelText: "Message"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isSending ? null : sendPushToTopic,
              child: _isSending
                  ? const CircularProgressIndicator()
                  : const Text("Send to All Users"),
            ),
          ],
        ),
      ),
    );
  }
}