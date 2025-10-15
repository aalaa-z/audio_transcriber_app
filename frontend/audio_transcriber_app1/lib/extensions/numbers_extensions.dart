extension DurationFormatter on num {
  String formatDuration() {
    final int totalSeconds = round();

    if (totalSeconds == 0) return "0 sec";

    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;

    List<String> parts = [];

    if (hours > 0) {
      parts.add("$hours hr${hours == 1 ? '' : 's'}");
    }
    if (minutes > 0) {
      parts.add("$minutes min${minutes == 1 ? '' : 's'}");
    }
    if (seconds > 0) {
      parts.add("$seconds sec${seconds == 1 ? '' : 's'}");
    }

    return parts.join(" ");
  }
}
