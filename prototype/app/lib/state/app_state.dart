import 'package:flutter/material.dart';

enum AttemptResult { wrong, almost, correct }

class TeachAttempt {
  const TeachAttempt({required this.result, required this.text});
  final AttemptResult result;
  final String text;
}

class MissionStep {
  MissionStep({required this.title, required this.subtitle, this.done = false});
  final String title;
  final String subtitle;
  bool done;
}

/// Single source of truth for the M1 prototype's demo state.
/// Deliberately in-memory only — this is a UI prototype, not a client for
/// the real Content Service / Learning Engine API.
class AppState extends ChangeNotifier {
  // --- Onboarding (5.1) ---
  String? buddyName;
  String voiceLabel = 'Robotic nhẹ, trong trẻo như bạn nhỏ 8 tuổi bản xứ';
  bool get isOnboarded => buddyName != null;

  void completeOnboarding({required String name, required String voice}) {
    buddyName = name.trim().isEmpty ? 'IvyBuddy' : name.trim();
    voiceLabel = voice;
    notifyListeners();
  }

  // --- Leveling (R18) ---
  int level = 2;
  int xp = 840;
  int xpToNextLevel = 1000;
  String rank = 'Học viên';

  static const List<String> rankLadder = ['Tập sự', 'Học viên', 'Chuyên gia', 'Bạn đồng hành'];

  double get levelProgress => (xp / xpToNextLevel).clamp(0, 1);

  // --- Today's mission (R12/R13/R11) ---
  final String missionTitle = 'Logic Lab: quy luật dãy số';
  final String missionBrief = 'Xem 4 phút, rồi dạy lại cho Buddy để mở khoá bí mật của dãy số.';
  final String videoDuration = '04:20';

  late List<MissionStep> checklist = [
    MissionStep(title: 'Xem bài giảng', subtitle: 'Hoàn thành video ngắn'),
    MissionStep(title: 'Mini check', subtitle: 'Chọn quy luật đúng'),
    MissionStep(title: 'Dạy Buddy', subtitle: 'Giải thích bằng giọng nói'),
  ];

  bool get videoDone => checklist[0].done;
  bool get mcqDone => checklist[1].done;
  bool get teachDone => checklist[2].done;

  void markVideoDone() {
    checklist[0].done = true;
    notifyListeners();
  }

  void markMcqDone() {
    checklist[1].done = true;
    notifyListeners();
  }

  // MCQ content — R13
  final String mcqQuestion = 'Dãy số: 3, 6, 10, 15, ? — Quy luật đúng là gì?';
  final List<String> mcqOptions = const [
    'Cộng thêm 3 mỗi lần',
    'Cộng thêm số tăng dần: +3, +4, +5, +6…',
    'Nhân đôi mỗi lần',
    'Trừ đi 1 mỗi lần',
  ];
  final int mcqCorrectIndex = 1;

  // --- Teach-back + correction loop (R11/R15/R16) ---
  final String teachPrompt = 'Giải thích: vì sao số tiếp theo là 21?';
  final String buddyWrongQuote = 'Số tiếp theo là 18 vì mỗi lần cộng 3.';
  final String buddyWrongExplanation =
      'Dãy này tăng +3, +4, +5… mỗi lần một đơn vị nhiều hơn, không phải cộng đều +3.';
  static const int maxTrials = 3;

  final List<TeachAttempt> attempts = [];
  bool missionJustCompleted = false;

  /// True once the child has held-to-talk in Teach Mode (5.4) — the moment
  /// Buddy attempts the problem and gets it wrong, handing off to the
  /// correction loop (5.5). Separate from [attempts] because Buddy's own
  /// wrong answer isn't a child correction attempt.
  bool teachStarted = false;

  void startTeach() {
    teachStarted = true;
    notifyListeners();
  }

  int get trialNumber => attempts.length + 1;
  bool get isLocked => attempts.length >= maxTrials &&
      (attempts.isEmpty || attempts.last.result != AttemptResult.correct);

  /// Scripted evaluator standing in for the Learning Engine API (open item
  /// #4: rule/keyword matching for M1, not open-ended NLU). Walks the
  /// "Buddy wrong → child 'almost' → resolved" ladder the spec calls out
  /// in design.md §5.5, filling exactly the 3 trials it describes.
  AttemptResult submitTeachAttempt() {
    if (isLocked) return AttemptResult.wrong;

    final AttemptResult result;
    final String text;
    switch (attempts.length) {
      case 0:
        result = AttemptResult.almost;
        text = 'Gần đúng rồi! Con nhớ là số cộng thêm cũng tăng dần, nhưng '
            'hãy kiểm tra lại từng bước cộng nhé.';
        break;
      default:
        result = AttemptResult.correct;
        text = 'Chính xác! Mỗi lần số cộng thêm tăng dần 1 đơn vị: +3, +4, +5, '
            'rồi +6 — nên 15 + 6 = 21.';
    }

    attempts.add(TeachAttempt(result: result, text: text));

    if (result == AttemptResult.correct) {
      checklist[2].done = true;
      _awardMissionRewards();
    }
    notifyListeners();
    return result;
  }

  int lastXpAwarded = 0;
  final String lastUnlockedItem = 'Ống nghe bác sĩ';

  void _awardMissionRewards() {
    lastXpAwarded = 120;
    xp += lastXpAwarded;
    if (xp >= xpToNextLevel) {
      xp -= xpToNextLevel;
      level += 1;
      final nextRankIndex = (level - 1).clamp(0, rankLadder.length - 1);
      rank = rankLadder[nextRankIndex];
    }
    missionJustCompleted = true;
  }

  /// Resets the mission loop so the prototype can be replayed end-to-end,
  /// keeping XP/level earned (mirrors returning to a fresh idle Home state).
  void resetMissionLoop() {
    for (final step in checklist) {
      step.done = false;
    }
    attempts.clear();
    missionJustCompleted = false;
    teachStarted = false;
    notifyListeners();
  }

  // --- Weekly parent report (R19 must-ship 4 metrics; R20 session log) ---
  final String studyTime = '42 phút';
  final String loginFrequency = '5 lần / tuần';
  final String lessonProgress = '3/4 bài';
  final String missionResults = '9/10 đúng';

  final List<Map<String, String>> sessionLog = const [
    {'date': 'Hôm nay', 'summary': 'Logic Lab — 1 sửa lỗi, hoàn thành đúng'},
    {'date': 'Hôm qua', 'summary': 'Tiếng Anh — 0 sửa lỗi, hoàn thành đúng'},
    {'date': '2 ngày trước', 'summary': 'Tài chính — 2 sửa lỗi, hoàn thành đúng'},
  ];
}
