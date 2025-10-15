import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:audio_transcriber_app/screens/result_page_from_json.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/trascribtion_result.dart';
import 'result_page_live.dart';
import '../utils/snackbar_util.dart';
// import 'package:sqflite/sqflite.dart';
// import 'dart:io'; //! i can use those three library to delete the whole database ...
// import 'package:path_provider/path_provider.dart';
// import 'package:path/path.dart';

class HomePage extends StatefulWidget {
  final void Function(bool)? onUploadingChanged;
  const HomePage({super.key, this.onUploadingChanged});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Uint8List? _audioBytes;
  String? _fileName;
  XFile? file;
  bool _isUploading = false;

//! i change here down and up
  Future<void> _pickFile() async {
    const typeGroup = XTypeGroup(
        label: 'audio',
        extensions: ['mp3', 'wav', 'aac', 'flac', 'ogg', 'aiff', 'm4a', 'amr']);

    file = await openFile(acceptedTypeGroups: [typeGroup]);

    if (file != null) {
      final bytes = await file!.readAsBytes();
      setState(() {
        _audioBytes = bytes;
        _fileName = file!.name;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ تم تحميل الملف بنجاح!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❗ لم يتم اختيار أي ملف!')),
      );
    }
  }
  //! this function to delete the whole database
// Future<void> deleteDatabaseFile() async {
//   final dir = await getApplicationDocumentsDirectory();
//   final path = join(dir.path, 'transcriptions.db');

//   if (await File(path).exists()) {
//     await deleteDatabase(path);
//     print("✅ تم حذف قاعدة البيانات بنجاح");
//   } else {
//     print("⚠️ قاعدة البيانات غير موجودة");
//   }
// }
  Future<void> _transcribe() async {
    if (_audioBytes == null || _fileName == null) {
      SnackbarUtil.show(context, '❗ الرجاء اختيار ملف صوتي أولاً!');
      return;
    }

    setState(() {
      _isUploading = true;
      widget.onUploadingChanged?.call(true);
    });

    final uri = Uri.parse('http://192.168.139.39:8000/api/transcribe/');
    final request = http.MultipartRequest('POST', uri)
      ..files.add(http.MultipartFile.fromBytes(
        'audio',
        _audioBytes!,
        filename: _fileName,
      ));

    final response = await request.send();

    if (response.statusCode != 200) {
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('❌ حدث خطأ أثناء الاتصال بالخادم!')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('✅ تم التفريغ بنجاح!')),
    );
    var res = await http.Response.fromStream(response);
    print(res.body);

    var parsedData = TrascribtionResult.fromMap(
        jsonDecode(res.body) as Map<String, dynamic>);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultPageFromJson(result: parsedData),
      ),
    );
    //! i add this
    setState(() {
      file = null;
      _isUploading = false;
      _fileName = null;
      widget.onUploadingChanged?.call(false);
      // _transcriptText = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(' تفريغ التسجيلات الصوتية'),
        centerTitle: true,
        backgroundColor:
            const Color.fromARGB(197, 212, 212, 212), // رمادي متوسط فاتح
        // elevation: 2,
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
                'assets/images/photo_2025-07-01_15-22-19.jpg'), // مسار الصورة
            fit: BoxFit.cover, // تغطي كامل الشاشة
          ),
        ),
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 100),
                          child: ElevatedButton.icon(
                            onPressed: _pickFile,
                            icon: const Icon(
                              Icons.upload_file,
                              color: Color.fromARGB(255, 243, 246, 255),
                              size: 30,
                            ),
                            label: const Text(
                              'اختر ملف صوتي',
                              style: TextStyle(
                                  color: Color.fromARGB(255, 243, 246, 255),
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(
                                  255, 169, 169, 169), // رمادي فاتح للخلفية
                              // padding: const EdgeInsets.symmetric(
                              //     horizontal: 24, vertical: 16),
                              textStyle: const TextStyle(fontSize: 16),
                              minimumSize: const Size(200, 80),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (_fileName != null)
                          Text(
                            '📂 الملف المحدد: $_fileName',
                            style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF374151)), // رمادي غامق
                          ),
                        const SizedBox(height: 24),
                        if (_fileName != null && !_isUploading)
                          ElevatedButton.icon(
                            onPressed: _transcribe,
                            icon: const Icon(Icons.play_circle_fill,
                                color: Colors.black87),
                            label: const Text(
                              'بدء التفريغ',
                              style: TextStyle(color: Colors.black87),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFFD1D5DB), // رمادي فاتح
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 16),
                              textStyle: const TextStyle(fontSize: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                          ),
                        if (_isUploading) ...[
                          const SizedBox(height: 24),
                          const CircularProgressIndicator(
                              color: Color(0xFF374151)), // رمادي غامق
                          const SizedBox(height: 12),
                          const Text(
                            'جاري التفريغ...',
                            style: TextStyle(
                                fontSize: 16, color: Color(0xFF475569)),
                          ),
                        ],
                        const SizedBox(height: 200), // ترك مساحة للزر الدائري
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // زر التسجيل المباشر - باللون الأحمر مع نص أبيض واضح
            Positioned(
              bottom: 250,
              right: MediaQuery.of(context).size.width / 2 - 37,
              child: SizedBox(
                height: 70,
                width: 70,
                child: FloatingActionButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const ResultPageLive(liveRecording: true),
                      ),
                    );
                  },

                  backgroundColor: const Color(0xFFCE1E1E),
                  tooltip: 'تسجيل مباشر', // أحمر قوي
                  child: const Icon(Icons.mic,
                      size: 35, color: Color.fromARGB(255, 243, 246, 255)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
