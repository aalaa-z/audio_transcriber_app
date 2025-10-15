// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

class TranscriptionRecord {
  final int? id;
  final String name;
  final String transcription;
  final String? summary;
  final String date;

  TranscriptionRecord({
    this.id,
    required this.name,
    required this.transcription,
    this.summary,
    required this.date,
  });

  TranscriptionRecord copyWith({
    int? id,
    String? name,
    String? transcription,
    String? summary,
    String? date,
  }) {
    return TranscriptionRecord(
      id: id ?? this.id,
      name: name ?? this.name,
      transcription: transcription ?? this.transcription,
      summary: summary ?? this.summary,
      date: date ?? this.date,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'transcription': transcription,
      'summary': summary,
      'date': date,
    };
  }

  factory TranscriptionRecord.fromMap(Map<String, dynamic> map) {
    return TranscriptionRecord(
      id: map['id'] != null ? map['id'] as int : null,
      name: map['name'] as String,
      transcription: map['transcription'] as String,
      summary: map['summary'] != null ? map['summary'] as String : null,
      date: map['date'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory TranscriptionRecord.fromJson(String source) => TranscriptionRecord.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'TranscriptionRecord(id: $id, name: $name, transcription: $transcription, summary: $summary, date: $date)';
  }

  @override
  bool operator ==(covariant TranscriptionRecord other) {
    if (identical(this, other)) return true;
  
    return 
      other.id == id &&
      other.name == name &&
      other.transcription == transcription &&
      other.summary == summary &&
      other.date == date;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      name.hashCode ^
      transcription.hashCode ^
      summary.hashCode ^
      date.hashCode;
  }
}
