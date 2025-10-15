// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:audio_transcriber_app/db/db_helper.dart';
import 'package:audio_transcriber_app/extensions/numbers_extensions.dart';
import 'package:audio_transcriber_app/models/transcription_record.dart';
import 'package:audio_transcriber_app/text_summarizer.dart';
import 'package:flutter/material.dart';

import '../models/trascribtion_result.dart';

class ResultPageFromJson extends StatefulWidget {
  final TrascribtionResult result;
  const ResultPageFromJson({
    super.key,
    required this.result,
  });

  @override
  State<ResultPageFromJson> createState() => _ResultPageFromJsonState();
}

class _ResultPageFromJsonState extends State<ResultPageFromJson> {
  late final List<TextEditingController> _segmentControllers;
  bool _isSummarizing = false;
  bool _isExtSummarizing = false;
  String? _summary;
  bool _isBlocking = false;
  //bool _isSaved = false;
  final TextEditingController _summaryController = TextEditingController();

  String getCombinedText() {
    final buffer = StringBuffer();
    for (var controller in _segmentControllers) {
      String text = controller.text.trim();
      if (text.isNotEmpty) {
        // إضافة نقطة إذا النص لا ينتهي بنقطة أو علامة أخرى
        if (!text.endsWith('.') && !text.endsWith('؟') && !text.endsWith('!')) {
          text += '.';
        }
        buffer.writeln(text);
      }
    }
    return buffer.toString();
  }

  @override
  void initState() {
    _segmentControllers = List.generate(
        widget.result.segments.length,
        (index) =>
            TextEditingController()..text = widget.result.segments[index].text);
    super.initState();
  }

  Future<void> _onSummarizePressed() async {
    final textToSummarize = getCombinedText();
    if (!_isBlocking) {
      if (textToSummarize.trim().length < 100) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('النص قصير جدًا للتلخيص')),
        );
        return;
      }

      setState(() {
        _isSummarizing = true;
        _isBlocking = true;
      });
      final result = await TextSummarizer.summarize(textToSummarize);
      if (result != null) {
        _summaryController.text = result;
        setState(() => _summary = result);
      }
      setState(() {
        _isSummarizing = false;
        _isBlocking = false;
      });
    }
    return;
  }

  Future<void> _onExtractiveSummarizePressed() async {
    final textToSummarize = getCombinedText();
    if (!_isBlocking) {
      if (textToSummarize.trim().length < 100) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('النص قصير جدًا للتلخيص')),
        );
        return;
      }

      setState(() {
        _isExtSummarizing = true;
        _isBlocking = true;
      });
      final result = await TextSummarizer.exSummarize(textToSummarize);
      if (result != null) {
        _summaryController.text = result;
        setState(() => _summary = result);
      }
      setState(() {
        _isExtSummarizing = false;
        _isBlocking = false;
      });
    }
    return;
  }

  Future<bool> _onWillPop() async {
    if (getCombinedText().trim().isEmpty) {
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
      // نطلب اسم التفريغ من المستخدم
      final nameController = TextEditingController();
      final name = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color.fromARGB(255, 236, 236, 236),
          title: const Text('اسم التفريغ'),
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
        transcription: getCombinedText(),
        summary:
            _summaryController.text.isEmpty ? null : _summaryController.text,
        date: now.toIso8601String(),
      );
      await DBHelper.insertRecord(record);
      return true; // سكر الصفحة بعد الحفظ
    }

    return true; // سكر الصفحة بدون حفظ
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
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Expanded(
                  child: ListView.builder(
                    itemCount: widget.result.segments.length,
                    itemBuilder: (context, index) {
                      return Directionality(
                        textDirection: _calcAlignDirection(
                                widget.result.segments[index].text)
                            .$2,
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            textSelectionTheme: TextSelectionThemeData(
                              cursorColor: Colors.grey[800],
                              selectionColor: Colors.grey.withOpacity(0.5),
                              selectionHandleColor: Colors.grey[800],
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    '${widget.result.segments[index].start.formatDuration()} -> ${widget.result.segments[index].end.formatDuration()}',
                                    textDirection: TextDirection.ltr,
                                  ),
                                ],
                              ),
                              TextField(
                                controller: _segmentControllers[index],
                                maxLines: null,
                                textAlign: _calcAlignDirection(
                                        widget.result.segments[index].text)
                                    .$1,
                                decoration: const InputDecoration(
                                  border: OutlineInputBorder(),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                        color: Colors.black, width: 2),
                                  ),
                                  fillColor: Colors.white,
                                  filled: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    // 'المدة المستغرقة: ${widget.result.duration.toStringAsFixed(2)} ثانية'),
                    ' ${widget.result.duration.formatDuration()} : المدة المستغرقة  ',
                  ),
                ),
                //! i change here
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: _isSummarizing ? null : _onSummarizePressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white, // لون الخلفية
                      ),
                      child: _isSummarizing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'تلخيص ذكي',
                              style: TextStyle(color: Colors.black),
                            ),
                    ),
                    ElevatedButton(
                      onPressed: _isExtSummarizing
                          ? null
                          : _onExtractiveSummarizePressed,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white, // لون الخلفية
                      ),
                      child: _isExtSummarizing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'تلخيص سريع',
                              style: TextStyle(color: Colors.black),
                            ),
                    ),
                  ],
                ),
                if (_summary != null && _summary!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        ': النص الملخص',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _summaryController,
                    textAlign: _calcAlignDirection(_summaryController.text).$1,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.black, width: 2),
                      ),
                      fillColor: Colors.white,
                      filled: true,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ));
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
}
