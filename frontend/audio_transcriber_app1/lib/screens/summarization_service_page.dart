import 'package:flutter/material.dart';
import '/text_summarizer.dart'; // غيّر المسار إذا لازم

class SummarizationServicePage extends StatefulWidget {
  const SummarizationServicePage({super.key});

  @override
  State<SummarizationServicePage> createState() =>
      _SummarizationServicePageState();
}

class _SummarizationServicePageState extends State<SummarizationServicePage> {
  final TextEditingController _inputController = TextEditingController();
  final TextEditingController _summaryController = TextEditingController();

  bool _isSummarizing = false;
  bool _isExtSummarizing = false;
  bool _isBlocking = false;
  bool _summaryVisible = false;

  Future<void> _summarizeText() async {
    final inputText = _inputController.text.trim();
    if (!_isBlocking) {
      if (inputText.length < 100) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('النص قصير جدًا للتلخيص')),
        );
        return;
      }

      setState(() {
        _isSummarizing = true;
        _isBlocking = true;
      });

      final summary = await TextSummarizer.summarize(inputText);

      setState(() {
        _isSummarizing = false;
        _isBlocking = false;
        if (summary != null && summary.isNotEmpty) {
          _summaryController.text = summary;
          _summaryVisible = true;
        }
      });
    }
    return;
  }

  Future<void> _extSummarizeText() async {
    final inputText = _inputController.text.trim();
    if (!_isBlocking) {
      if (inputText.length < 100) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('النص قصير جدًا للتلخيص')),
        );
        return;
      }

      setState(() {
        _isExtSummarizing = true;
        _isBlocking = true;
      });

      final summary = await TextSummarizer.exSummarize(inputText);

      setState(() {
        _isExtSummarizing = false;
        _isBlocking = false;
        if (summary != null && summary.isNotEmpty) {
          _summaryController.text = summary;
          _summaryVisible = true;
        }
      });
    }
    return;
  }

  @override
  void initState() {
    super.initState();
    _summaryController.addListener(() {
      if (_summaryController.text.trim().isEmpty) {
        setState(() {
          _summaryVisible = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'خدمة التلخيص',
        ),
        centerTitle: true,
        backgroundColor:
            const Color.fromARGB(197, 212, 212, 212), // رمادي متوسط فاتح
        // elevation: 2,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _inputController,
              textAlign: TextAlign.right, // المؤشر على اليمين دائمًا
              maxLines: 7,
              textDirection: TextDirection
                  .rtl, // يضبط اتجاه النص داخل الحقل (للمحتوى والمساعدة)
              decoration: const InputDecoration(
                hintText: "... أدخل النص هنا",
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                border: OutlineInputBorder(),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.black, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                SizedBox(
                  height: 50,
                  width: 150,
                  child: ElevatedButton.icon(
                    onPressed: _isSummarizing ? null : _summarizeText,
                    icon: const Icon(
                      Icons.summarize,
                      color: Colors.black,
                    ),
                    label: _isSummarizing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'تلخيص ذكي',
                            style: TextStyle(color: Colors.black),
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white, // لون الخلفية
                    ),
                  ),
                ),
                SizedBox(
                  height: 50,
                  width: 150,
                  child: ElevatedButton.icon(
                    onPressed: _isExtSummarizing ? null : _extSummarizeText,
                    icon: const Icon(
                      Icons.summarize,
                      color: Colors.black,
                    ),
                    label: _isExtSummarizing
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text(
                            'تلخيص سريع',
                            style: TextStyle(color: Colors.black),
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white, // لون الخلفية
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_summaryVisible)
              TextField(
                controller: _summaryController,
                textAlign: _calcAlignDirection(_summaryController.text).$1,
                maxLines: 7,
                decoration: const InputDecoration(
                  labelText: 'النص الملخص',
                  border: OutlineInputBorder(),
                ),
              ),
          ],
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
}
