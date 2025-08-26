import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Text to Speech App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const TextToSpeechPage(),
    );
  }
}

class TextToSpeechPage extends StatefulWidget {
  const TextToSpeechPage({super.key});

  @override
  State<TextToSpeechPage> createState() => _TextToSpeechPageState();
}

class _TextToSpeechPageState extends State<TextToSpeechPage> {
  final FlutterTts flutterTts = FlutterTts();
  final TextEditingController _textController = TextEditingController();

  bool isSpeaking = false;
  double speechRate = 0.5;
  double speechVolume = 1.0;
  double speechPitch = 1.0;
  String selectedLanguage = 'en-US';

  @override
  void initState() {
    super.initState();
    _initTts();
  }

  void _initTts() async {
    await flutterTts.setLanguage(selectedLanguage);
    await flutterTts.setSpeechRate(speechRate);
    await flutterTts.setVolume(speechVolume);
    await flutterTts.setPitch(speechPitch);

    flutterTts.setStartHandler(() {
      setState(() {
        isSpeaking = true;
      });
    });

    flutterTts.setCompletionHandler(() {
      setState(() {
        isSpeaking = false;
      });
    });

    flutterTts.setErrorHandler((msg) {
      setState(() {
        isSpeaking = false;
      });
    });
  }

  Future<void> _speak() async {
    if (_textController.text.isNotEmpty) {
      await flutterTts.speak(_textController.text);
    }
  }

  Future<void> _stop() async {
    await flutterTts.stop();
    setState(() {
      isSpeaking = false;
    });
  }

  @override
  void dispose() {
    flutterTts.stop();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Text to Speech'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _textController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    hintText: 'Enter text to speak...',
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: isSpeaking ? null : _speak,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Speak'),
                ),
                ElevatedButton.icon(
                  onPressed: isSpeaking ? _stop : null,
                  icon: const Icon(Icons.stop),
                  label: const Text('Stop'),
                ),
              ],
            ),
            const SizedBox(height: 30),
            const Text(
              'Settings',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Text('Speech Rate: '),
                        Expanded(
                          child: Slider(
                            value: speechRate,
                            min: 0.1,
                            max: 1.0,
                            divisions: 9,
                            label: speechRate.toStringAsFixed(1),
                            onChanged: (value) {
                              setState(() {
                                speechRate = value;
                              });
                              flutterTts.setSpeechRate(speechRate);
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Volume: '),
                        Expanded(
                          child: Slider(
                            value: speechVolume,
                            min: 0.0,
                            max: 1.0,
                            divisions: 10,
                            label: speechVolume.toStringAsFixed(1),
                            onChanged: (value) {
                              setState(() {
                                speechVolume = value;
                              });
                              flutterTts.setVolume(speechVolume);
                            },
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Pitch: '),
                        Expanded(
                          child: Slider(
                            value: speechPitch,
                            min: 0.5,
                            max: 2.0,
                            divisions: 15,
                            label: speechPitch.toStringAsFixed(1),
                            onChanged: (value) {
                              setState(() {
                                speechPitch = value;
                              });
                              flutterTts.setPitch(speechPitch);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
