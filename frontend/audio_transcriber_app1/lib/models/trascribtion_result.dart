// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'dart:convert';

import 'package:flutter/foundation.dart';

class TrascribtionResult {
  final num duration;
  final List<Segment> segments;
  TrascribtionResult({
    required this.duration,
    required this.segments,
  });

  TrascribtionResult copyWith({
    num? duration,
    List<Segment>? segments,
  }) {
    return TrascribtionResult(
      duration: duration ?? this.duration,
      segments: segments ?? this.segments,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'duration': duration,
      'segments': segments.map((x) => x.toMap()).toList(),
    };
  }

  factory TrascribtionResult.fromMap(Map<String, dynamic> map) {
    return TrascribtionResult(
      duration: map['duration'] as num,
      segments: List<Segment>.from(
        (map['segments'] as List).map<Segment>(
          (x) => Segment.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory TrascribtionResult.fromJson(String source) =>
      TrascribtionResult.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() =>
      'TrascribtionResult(duration: $duration, segments: $segments)';

  @override
  bool operator ==(covariant TrascribtionResult other) {
    if (identical(this, other)) return true;

    return other.duration == duration && listEquals(other.segments, segments);
  }

  @override
  int get hashCode => duration.hashCode ^ segments.hashCode;
}

class Segment {
  final num start;
  final num end;
  final String text;
  Segment({
    required this.start,
    required this.end,
    required this.text,
  });

  Segment copyWith({
    num? start,
    num? end,
    String? text,
  }) {
    return Segment(
      start: start ?? this.start,
      end: end ?? this.end,
      text: text ?? this.text,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'start': start,
      'end': end,
      'text': text,
    };
  }

  factory Segment.fromMap(Map<String, dynamic> map) {
    return Segment(
      start: map['start'] as num,
      end: map['end'] as num,
      text: map['text'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory Segment.fromJson(String source) =>
      Segment.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'Segment(start: $start, end: $end, text: $text)';

  @override
  bool operator ==(covariant Segment other) {
    if (identical(this, other)) return true;

    return other.start == start && other.end == end && other.text == text;
  }

  @override
  int get hashCode => start.hashCode ^ end.hashCode ^ text.hashCode;
}
