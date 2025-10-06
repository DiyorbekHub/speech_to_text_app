import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

void main() => runApp(const SpeechSampleApp());

class SpeechSampleApp extends StatefulWidget {
  const SpeechSampleApp({super.key});

  @override
  State<SpeechSampleApp> createState() => _SpeechSampleAppState();
}

class _SpeechSampleAppState extends State<SpeechSampleApp> {
  double level = 0.0;
  double minSoundLevel = 50000;
  double maxSoundLevel = -50000;
  String lastWords = '';
  String lastError = '';
  String lastStatus = '';
  final SpeechToText speech = SpeechToText();

  @override
  void initState() {
    initSpeechState();
    super.initState();
  }

  Future<void> initSpeechState() async {
    try {
      await speech.initialize(
        onStatus: statusListener,
      );
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Column(children: [
          const SizedBox(height: 60),
          const SizedBox(height: 10),
          Row(
            children: [
              const Spacer(),
              Text(
                speech.isListening ? "I'm listening..." : "Not listening",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              if(speech.isListening) ...[
                IconButton(
                  onPressed: stopListening,
                  icon: const Icon(Icons.stop, color: Colors.red),
                ),
                const SizedBox(width: 20)
              ]
            ],
          ),
          Center(
            child: InkWell(
              onTap: () => Clipboard.setData(ClipboardData(text: lastWords)),
              child: Text(
                lastWords,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: (){
              if(speech.isListening) return;
              startListening();
            },
            splashColor: Colors.transparent,
            highlightColor: Colors.transparent,
            child: Container(
              width: 100,
              height: 100,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    blurRadius: .26,
                    spreadRadius: level * 1.5,
                    color: Colors.green.withOpacity(.15)
                  )
                ],
                color: Colors.white,
                border: Border.all(color: Colors.black.withOpacity(.1)),
                borderRadius: const BorderRadius.all(Radius.circular(50)),
              ),
              child: const Icon(Icons.mic, size: 50),
            ),
          ),
          const SizedBox(height: 40),
        ]),
      ),
    );
  }

  void startListening() {
    lastWords = '';
    lastError = '';
    final options = SpeechListenOptions(
        listenMode: ListenMode.confirmation,
        cancelOnError: true,
        partialResults: true,
        autoPunctuation: true,
        enableHapticFeedback: true
    );

    speech.listen(
      onResult: resultListener,
      listenFor: const Duration(hours: 1),
      pauseFor: const Duration(hours: 1),
      localeId: "uz_UZ",
      onSoundLevelChange: soundLevelListener,
      listenOptions: options,
    );

    setState(() {});
  }

  void stopListening() {
    speech.stop();
    setState(() {
      level = 0.0;
    });
  }

  void cancelListening() {
    speech.cancel();
    setState(() {
      level = 0.0;
    });
  }

  void resultListener(SpeechRecognitionResult result) {
    setState(() {
      lastWords = '${result.recognizedWords} - ${result.finalResult}';
    });
  }

  void soundLevelListener(double level) {
    minSoundLevel = min(minSoundLevel, level);
    maxSoundLevel = max(maxSoundLevel, level);
    // _logEvent('sound level $level: $minSoundLevel - $maxSoundLevel ');
    setState(() {
      this.level = level;
    });
  }

  void statusListener(String status) {
    setState(() {
      lastStatus = status;
    });
  }
}

/// Controls to start and stop speech recognition
class SpeechControlWidget extends StatelessWidget {
  const SpeechControlWidget(this.hasSpeech, this.isListening,
      this.startListening, this.stopListening, this.cancelListening,
      {super.key});

  final bool hasSpeech;
  final bool isListening;
  final void Function() startListening;
  final void Function() stopListening;
  final void Function() cancelListening;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: <Widget>[
        TextButton(
          onPressed: !hasSpeech || isListening ? null : startListening,
          child: const Text('Start'),
        ),
        TextButton(
          onPressed: isListening ? stopListening : null,
          child: const Text('Stop'),
        ),
        TextButton(
          onPressed: isListening ? cancelListening : null,
          child: const Text('Cancel'),
        )
      ],
    );
  }
}

class SessionOptionsWidget extends StatelessWidget {
  const SessionOptionsWidget({
    super.key,
    required this.onDevice,
    required this.switchOnDevice,
  });

  final void Function(bool?) switchOnDevice;
  final bool onDevice;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          const Text('On device: '),
          Checkbox(
            value: onDevice,
            onChanged: switchOnDevice,
          ),
        ],
      ),
    );
  }
}
