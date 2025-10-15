import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audio_transcriber_app/db/db_helper.dart';
import 'package:audio_transcriber_app/models/transcription_record.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:path_provider/path_provider.dart';

import 'package:permission_handler/permission_handler.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class ResultPageLive extends StatefulWidget {
  final bool liveRecording;
  final double? timeTaken;
  final List<String>? segments;

  const ResultPageLive({
    super.key,
    this.liveRecording = false,
    this.timeTaken,
    this.segments,
  });

  @override
  State<ResultPageLive> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPageLive> {
  late WebSocketChannel _channel;
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();

  bool _isRecording = false;
  bool _isPaused = false;
  bool _recordingFinished = false;

  final TextEditingController _liveController = TextEditingController();

  final List<TextEditingController> _segmentControllers = [];

  Timer? _recordingTimer;

  @override
  void initState() {
    super.initState();

    if (widget.liveRecording && !kIsWeb) {
      _channel = WebSocketChannel.connect(
        Uri.parse('ws://192.168.139.39:8000/ws/transcribe/'),
      );

      _channel.stream.listen((data) {
        try {
          final decoded = jsonDecode(data);
          print('<< البيانات المستلمة:\n$data\n>>');
          String newText = decoded['transcription'] ?? "";
          if (newText.isNotEmpty) {
            setState(() {
              if (_liveController.text.isEmpty) {
                _liveController.text = newText.trim();
              } else {
                _liveController.text += " " + newText.trim();
              }
            });
          }
        } catch (_) {}
      });

      _initRecorderAndStart();
    }
  }

  Future<void> _initRecorderAndStart() async {
    await _recorder.openRecorder();

    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      _showError("لم يتم منح صلاحية التسجيل");
      return;
    }

    _startRecording();
  }

  Future<void> _startRecording() async {
    final dir = await getTemporaryDirectory();
    final filePath = '${dir.path}/record.aac';

    await _recorder.startRecorder(
      toFile: filePath,
      codec: Codec.aacADTS,
      bitRate: 128000,
      sampleRate: 16000,
    );

    _isRecording = true;
    _isPaused = false;

    _recordingTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      if (_isRecording && !_isPaused) {
        final path = await _recorder.stopRecorder();
        if (path != null) {
          final bytes = await File(path).readAsBytes();
          final encoded = base64Encode(bytes);
          _channel.sink.add(encoded);

          await _recorder.startRecorder(
            toFile: filePath,
            codec: Codec.aacADTS,
            bitRate: 128000,
            sampleRate: 16000,
          );
        }
      }
    });

    setState(() {});
  }

  void _pauseRecording() {
    if (_isPaused) {
      _recorder.resumeRecorder();
    } else {
      _recorder.pauseRecorder();
    }
    setState(() => _isPaused = !_isPaused);
  }

  Future<void> _stopRecording() async {
    _recordingTimer?.cancel();
    await _recorder.stopRecorder();
    await _channel.sink.close();
    setState(() {
      _isRecording = false;
      _isPaused = false;
      _recordingFinished = true; // يخفي الأزرار نهائيًا
    });
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<bool> _onWillPop() async {
    if (_liveController.text.trim().isEmpty) {
      return true; // ما في شي لنحفظه
    }

    // إظهار مربع حوار يسأل إذا بدك تحفظ
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حفظ التفريغ؟'),
        content: const Text('هل تريد حفظ التفريغ قبل الخروج؟'),
        backgroundColor: const Color.fromARGB(255, 239, 239, 239),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('لا'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('نعم'),
          ),
        ],
      ),
    );

    if (shouldSave == true) {
      // نطلب اسم التفريغ من المستخدم
      final nameController = TextEditingController();
      final name = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('اسم التفريغ'),
          backgroundColor: const Color.fromARGB(255, 239, 239, 239),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(hintText: 'أدخل اسمًا للتفريغ'),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pop(nameController.text.trim()),
              child: const Text('موافق'),
            ),
          ],
        ),
      );

      final now = DateTime.now();
      final formattedNow = //مثلاً 2025-06-29 22:45
          "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')} "
          "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}";

      final record = TranscriptionRecord(
        name: (name?.isEmpty ?? true) ? formattedNow : name!,
        transcription: _liveController.text,
        summary: null,
        date: now.toIso8601String(),
      );
      await DBHelper.insertRecord(record);
      return true; // سكر الصفحة بعد الحفظ
    }

    return true; // سكر الصفحة بدون حفظ
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    if (widget.liveRecording) {
      _channel.sink.close();
      _liveController.dispose();
    }
    for (var controller in _segmentControllers) {
      controller.dispose();
    }
    _recorder.closeRecorder();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('نتيجة التفريغ'),
          centerTitle: true,
          backgroundColor: const Color.fromARGB(197, 212, 212, 212),
        ),
        backgroundColor: const Color(0xFFF8FAFC), // خلفية رمادي فاتح
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  if (!_recordingFinished) // فقط إذا ما خلص التسجيل النهائي
                    ElevatedButton(
                      onPressed:
                          _isRecording ? _stopRecording : _initRecorderAndStart,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color.fromARGB(255, 187, 186, 186),
                        foregroundColor: const Color.fromARGB(255, 38, 2, 2),
                      ),
                      child:
                          const Text( 'إيقاف التسجيل' ),
                    ),
                  const SizedBox(width: 8),
                  if (_isRecording &&
                      !_recordingFinished) // يظهر فقط أثناء التسجيل
                    ElevatedButton(
                      onPressed: _pauseRecording,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[400],
                        foregroundColor: Colors.black87,
                      ),
                      child: Text(_isPaused ? 'استئناف' : 'إيقاف مؤقت'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                  child: Theme(
                data: Theme.of(context).copyWith(
                  textSelectionTheme: TextSelectionThemeData(
                    cursorColor: Colors.grey[800],
                    selectionColor: Colors.grey.withOpacity(0.5),
                    selectionHandleColor: Colors.grey[800],
                  ),
                ),
                child: TextField(
                  controller: _liveController,
                  maxLines: null,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black, width: 2),
                    ),
                    fillColor: Colors.white,
                    filled: true,
                  ),
                ),
              )),
            ],
          ),
        ),
      ),
    );
  }
}
