import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(const Star7App());
}

class Star7App extends StatelessWidget {
  const Star7App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Star 7',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.amber,
          brightness: Brightness.dark,
        ),
      ),
      home: const Star7ChatScreen(),
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class Star7ChatScreen extends StatefulWidget {
  const Star7ChatScreen({super.key});

  @override
  State<Star7ChatScreen> createState() => _Star7ChatScreenState();
}

class _Star7ChatScreenState extends State<Star7ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [
    ChatMessage(
      text: "Hey! I'm Star 7, your offline AI. Tap the folder icon at the top to load a .gguf model file, or test my voice with the mic!",
      isUser: false,
    ),
  ];

  final stt.SpeechToText _speech = stt.SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _isListening = false;
  String? _loadedModelName;

  Future<void> _pickModel() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null && result.files.single.name.endsWith('.gguf')) {
      setState(() {
        _loadedModelName = result.files.single.name;
        _messages.add(ChatMessage(
          text: "Loaded local model: $_loadedModelName",
          isUser: false,
        ));
      });
    } else if (result != null) {
      setState(() {
        _messages.add(ChatMessage(
          text: "Please select a .gguf quantized model file (1B–3B recommended for 8 GB RAM).",
          isUser: false,
        ));
      });
    }
  }

  Future<void> _toggleListen() async {
    if (!_isListening) {
      final available = await _speech.initialize();
      if (available) {
        setState(() => _isListening = true);
        _speech.listen(onResult: (val) {
          setState(() {
            _controller.text = val.recognizedWords;
          });
        });
      }
    } else {
      setState(() => _isListening = false);
      _speech.stop();
    }
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _controller.clear();
    });

    final reply = _loadedModelName == null
        ? "Load a .gguf model first using the top-right folder icon so I can think offline!"
        : "[$_loadedModelName] Got it: \"$text\" — Star 7 is running completely offline on your phone.";

    setState(() {
      _messages.add(ChatMessage(text: reply, isUser: false));
    });
    await _tts.speak(reply);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Star 7'),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            tooltip: 'Load .gguf Model',
            onPressed: _pickModel,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Align(
                  alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: msg.isUser ? Colors.amber.shade700 : Colors.grey.shade800,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(msg.text),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(_isListening ? Icons.mic : Icons.mic_none),
                  color: _isListening ? Colors.redAccent : Colors.amber,
                  onPressed: _toggleListen,
                ),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Ask Star 7...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  color: Colors.amber,
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
