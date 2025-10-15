import 'package:flutter/material.dart';
import '../models/transcription_record.dart';
import '../db/db_helper.dart';

class RecordDetailsPage extends StatefulWidget {
  final TranscriptionRecord record;

  const RecordDetailsPage({super.key, required this.record});

  @override
  State<RecordDetailsPage> createState() => _RecordDetailsPageState();
}

class _RecordDetailsPageState extends State<RecordDetailsPage> {
  late final TextEditingController transcribeController;
  late final TextEditingController summaryController;
  late String originalTranscript;
  late String originalSummary;

  @override
  void initState() {
    super.initState();
    transcribeController =
        TextEditingController(text: widget.record.transcription);
    summaryController =
        TextEditingController(text: widget.record.summary ?? '');
    originalTranscript = transcribeController.text;
    originalSummary = summaryController.text;
  }

  @override
  void dispose() {
    transcribeController.dispose();
    summaryController.dispose();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    final currentTranscript = transcribeController.text.trim();
    final currentSummary = summaryController.text.trim();
    final originalTranscript = widget.record.transcription.trim();
    final originalSummary = widget.record.summary?.trim() ?? '';

    final hasChanged = currentTranscript != originalTranscript ||
        currentSummary != originalSummary;

    if (!hasChanged) return true; // ما في تغيير => ارجع فورًا

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('هل تريد حفظ التغييرات؟'),
         backgroundColor: const Color.fromARGB(255, 239, 239, 239),
        content: const Text(
            'لقد قمت بتعديل النص. هل ترغب في حفظ التعديلات قبل الخروج؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(
              'لا',
              style: TextStyle(
                color: Colors.black,
                fontSize: 15,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'نعم',
              style: TextStyle(
                color: Colors.black,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldSave == true) {
      final updatedRecord = widget.record.copyWith(
        transcription: currentTranscript,
        summary: currentSummary.isEmpty ? null : currentSummary,
      );
      await DBHelper.updateRecord(updatedRecord);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ تم حفظ التعديلات')),
      );
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          title: const Text('تفاصيل السجل'),
          centerTitle: true,
          backgroundColor: const Color.fromARGB(197, 212, 212, 212),
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'delete') {
                  showdeletedialog();
                } else if (value == 'rename') {
                  _showRenameDialog();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'حذف',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 255, 255, 255),
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'rename',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'إعادة تسمية',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 255, 255, 255),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              icon: const Icon(Icons.list),
              color:
                  const Color.fromARGB(255, 144, 144, 144), // غير شفاف تمامًا
            ),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      ':(قابل للتعديل)التفريغ',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: transcribeController,
                  textAlign: _calcAlignDirection(transcribeController.text).$1,
                  maxLines: null,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      ':(قابل للتعديل) التلخيص',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: summaryController,
                  textAlign: _calcAlignDirection(summaryController.text).$1,
                  maxLines: null,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(color: Colors.black, width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'التاريخ: ${widget.record.date.split('T').first}',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  (TextAlign align, TextDirection direction) _calcAlignDirection(String text) {
    final arabicCount = RegExp(r'[\u0600-\u06FF]').allMatches(text).length;
    final totalCount =
        text.replaceAll(RegExp(r'[^a-zA-Z\u0600-\u06FF]'), '').length;

    if (totalCount == 0) {
      return (TextAlign.left, TextDirection.ltr);
    }
    final ratio = arabicCount / totalCount;
    return (
      ratio > 0.5 ? TextAlign.right : TextAlign.left,
      ratio > 0.5 ? TextDirection.rtl : TextDirection.ltr
    );
  }

  void _showRenameDialog() {
    final renameController = TextEditingController(text: widget.record.name);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إعادة التسمية'),
        content: TextField(
          controller: renameController,
          decoration: const InputDecoration(
            labelText: 'اسم التسجيل',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // إلغاء
            },
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () async {
              final newName = renameController.text.trim();
              if (newName.isNotEmpty && newName != (widget.record.name)) {
                final updatedRecord = widget.record.copyWith(name: newName);
                await DBHelper.updateRecord(updatedRecord);
                setState(() {
                  // لتحديث الواجهة إذا لزم
                });
              }
              Navigator.of(context).pop(); // إغلاق بعد الحفظ
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void showdeletedialog() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذا السجل؟'),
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

    if (confirm == true) {
      await DBHelper.deleteRecord(widget.record.id!);
      Navigator.of(context).pop(); // ارجع لورا بعد الحذف
    }
  }
}
