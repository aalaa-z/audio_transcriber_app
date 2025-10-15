import 'package:audio_transcriber_app/db/db_helper.dart';
import 'package:flutter/material.dart';
import '../models/transcription_record.dart';

import 'record_details_page.dart';

class RecordsPage extends StatefulWidget {
  const RecordsPage({super.key});

  @override
  State<RecordsPage> createState() => _RecordsPageState();
}

class _RecordsPageState extends State<RecordsPage> {
  List<TranscriptionRecord> _records = [];

Future<void> _loadRecords() async {
  final allRecords = await DBHelper.getRecords(); // تحميل السجلات من SQLite
  setState(() {
    _records = allRecords; // تحديث الحالة بالسجلات الجديدة
  });
}

  @override
  void initState() {
    super.initState();
    _loadRecords();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('السجلات'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(197, 212, 212, 212),
      ),
      body: _records.isEmpty
          ? const Center(child: Text('لا توجد سجلات محفوظة بعد'))
          : Padding(
              padding: const EdgeInsets.only(top: 5),
              child: ListView.builder(
                itemCount: _records.length,
                itemBuilder: (context, index) {
                  final record = _records[index];
                  return Card(elevation: 4,
                  color: const Color.fromARGB(255, 237, 237, 237),
                    child: ListTile(
                      leading: const Icon(Icons.keyboard_voice_outlined),
                      title: Text(record.name),
                      onTap: () async{
                       await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RecordDetailsPage(record: record),
                          ),
                        );
                        await _loadRecords();
                      },
                    ),
                  );
                },
              ),

            ),
            
    );
    
  }
  // (TextAlign align, TextDirection direction) _calcAlignDirection(String text) {
  //   final arabicCount = RegExp(r'[\u0600-\u06FF]').allMatches(text).length;
  //   final totalCount =
  //       text.replaceAll(RegExp(r'[^a-zA-Z\u0600-\u06FF]'), '').length;

  //   if (totalCount == 0) {
  //     return (TextAlign.left, TextDirection.ltr);
  //   }
  //   final ratio = arabicCount / totalCount;
  //   return (
  //     ratio > 0.5 ? TextAlign.right : TextAlign.left,
  //     ratio > 0.5 ? TextDirection.rtl : TextDirection.ltr
  //   );
  // }
}
//! here i traied to use gridview instade of listview .. here is the listview script
//  ListView.builder(
//                 itemCount: _records.length,
//                 itemBuilder: (context, index) {
//                   final record = _records[index];
//                   return Card(elevation: 4,
//                     child: ListTile(
//                       title: Text(record.name),
//                       subtitle: Text(record.date.split('T').first), // التاريخ فقط
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => RecordDetailsPage(record: record),
//                           ),
//                         );
//                       },
//                     ),
//                   );
//                 },
//               ),
