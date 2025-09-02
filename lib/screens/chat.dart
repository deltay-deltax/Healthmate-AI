import 'package:flutter/material.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'home.dart';

class ChatMessage {
  final String sender;
  final String text;
  ChatMessage({required this.sender, required this.text});

  Map<String, dynamic> toMap() => {'sender': sender, 'text': text};
  factory ChatMessage.fromMap(Map map) =>
      ChatMessage(sender: map['sender'], text: map['text']);
}

class ChatScreen extends StatefulWidget {
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  late Box chatBox;
  List<ChatMessage> messages = [];
  TextEditingController controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    openHiveBox();
  }

  Future<void> openHiveBox() async {
    chatBox = await Hive.openBox('chatHistory');
    loadMessages();
  }

  void loadMessages() {
    messages = chatBox.values
        .map((msg) => ChatMessage.fromMap(Map<String, dynamic>.from(msg)))
        .toList();
    setState(() {});
  }

  Future<void> sendMessage(String text) async {
    final userMsg = ChatMessage(sender: 'user', text: text);
    messages.add(userMsg);
    chatBox.add(userMsg.toMap());
    setState(() {});

    // Send to Gemini API for chat
    try {
      final geminiResponse = await Gemini.instance.prompt(
        parts: [Part.text(text)],
      );
      final aiMsg = ChatMessage(
        sender: 'ai',
        text: geminiResponse?.output ?? 'No response from Gemini.',
      );
      messages.add(aiMsg);
      chatBox.add(aiMsg.toMap());
      setState(() {});
    } catch (e) {
      final errorMsg = ChatMessage(
        sender: 'ai',
        text: 'Sorry, something went wrong with Gemini API: $e',
      );
      messages.add(errorMsg);
      chatBox.add(errorMsg.toMap());
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color userBubble = Colors.teal.shade300;
    final Color aiBubble = Color(0xFFdeeef6);
    final Color bgGradientStart = Color(0xFFF8F9FB);
    final Color bgGradientEnd = Color(0xFFE9EBEF);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'HealthMate Chat',
          style: TextStyle(color: Colors.teal.shade800),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.teal.shade700),
      ),
      backgroundColor: Colors.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [bgGradientStart, bgGradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: messages.length,
                itemBuilder: (context, idx) {
                  bool isUser = messages[idx].sender == "user";
                  return Align(
                    alignment: isUser
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 6),
                      padding: EdgeInsets.symmetric(
                        vertical: 13,
                        horizontal: 18,
                      ),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.8,
                      ),
                      decoration: BoxDecoration(
                        color: isUser ? userBubble : aiBubble,
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                          bottomLeft: Radius.circular(isUser ? 16 : 0),
                          bottomRight: Radius.circular(isUser ? 0 : 16),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isUser
                                ? Colors.teal.withOpacity(0.09)
                                : Colors.blueGrey.withOpacity(0.07),
                            blurRadius: 10,
                            offset: Offset(0, 5),
                          ),
                        ],
                      ),
                      child: Text(
                        messages[idx].text,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.black, // All messages use black text
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.85),
                border: Border(
                  top: BorderSide(color: Colors.teal.shade100, width: 1),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.teal.shade100.withOpacity(0.15),
                    blurRadius: 14,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      style: TextStyle(fontSize: 16, color: Colors.black),
                      decoration: InputDecoration(
                        hintText: 'Type your message...',
                        hintStyle: TextStyle(color: Colors.teal.shade400),
                        filled: true,
                        fillColor: Color(0xFFF3F8FB),
                        contentPadding: EdgeInsets.symmetric(
                          vertical: 13,
                          horizontal: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Colors.teal.shade50,
                            width: 0.7,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Colors.teal,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.teal.shade600,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.tealAccent.withOpacity(0.15),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: Icon(Icons.send, color: Colors.white, size: 26),
                      onPressed: () {
                        if (controller.text.trim().isNotEmpty) {
                          sendMessage(controller.text.trim());
                          controller.clear();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: CustomNavBar(selectedIndex: 1),
    );
  }
}
