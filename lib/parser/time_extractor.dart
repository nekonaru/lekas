/// Extracts a date and time from normalized text in either language.
///
/// Returns the parsed moment plus the text that is left over, and a flag that
/// tells the caller the guess needs a human check (design section 6.1).
///
/// The dictionaries carry both languages at once (design section 8.5); the
/// [englishActive] flag only settles the words that mean two things, such as
/// "minggu" (Sunday or a week).
library;

class TimeExtractionResult {
  const TimeExtractionResult({
    this.dateTime,
    required this.remainingText,
    this.needsConfirmation = false,
  });

  final DateTime? dateTime;
  final String remainingText;
  final bool needsConfirmation;
}

/// Default clock time when a date is known but no time was written: 23:59.
const int kDefaultHour = 23;
const int kDefaultMinute = 59;

/// A parsed date plus whether the caller should ask the user to confirm it.
class _DateGuess {
  const _DateGuess(this.date, [this.needsConfirmation = false]);

  final DateTime date;
  final bool needsConfirmation;
}

class TimeExtractor {
  TimeExtractor({
    required this.days,
    required this.months,
    required this.abbreviations,
    this.englishActive = false,
  });

  /// Word-boundary patterns, built once per distinct word. The dictionaries
  /// are fixed, so this stays small; the cap only guards a caller that feeds
  /// unbounded words.
  static final Map<String, RegExp> _wordPatterns = {};

  static RegExp _wordPattern(String word) {
    final cached = _wordPatterns[word];
    if (cached != null) return cached;
    if (_wordPatterns.length > 512) _wordPatterns.clear();
    return _wordPatterns[word] =
        RegExp('\\b${RegExp.escape(word)}\\b');
  }

  static final RegExp _before = RegExp(
      r'\b(?:sebelum|before)\s+(?:jam|pukul|at)?\s*(\d{1,2})(?:[:.](\d{2}))?\b',
      caseSensitive: false);
  static final RegExp _clock = RegExp(
      r'\b(?:pukul|jam|at)?\s*(\d{1,2})[:.](\d{2})\s*(a\.m\.|p\.m\.|am|pm)?',
      caseSensitive: false);
  static final RegExp _morningWord =
      RegExp(r'\b(?:am|a\.m\.|pagi|morning)\b');
  static final RegExp _nightWord = RegExp(r'\b(?:pm|p\.m\.|malam)\b');
  static final RegExp _meridiem = RegExp(
      r'\b(?:jam|pukul|at)?\s*(\d{1,2})\s*(a\.m\.|p\.m\.|am|pm)\b',
      caseSensitive: false);
  static final RegExp _jam = RegExp(
    r'\b(?:jam|pukul|at)\s+(\d{1,2})(?:[:.](\d{2}))?\s*'
    r'(pagi|siang|sore|malam|morning|afternoon|evening|night|am|pm)?\b',
    caseSensitive: false,
  );
  static final RegExp _barePeriod = RegExp(
    r'\b(\d{1,2})(?:[:.](\d{2}))?\s+(pagi|siang|sore|malam|'
    r'morning|afternoon|evening|night)\b',
    caseSensitive: false,
  );
  static final RegExp _relativeId =
      RegExp(r'\b(\d+)\s*(jam|hari|menit)\s+lagi\b');
  static final RegExp _relativeEn = RegExp(
      r'\bin\s+(\d+)\s*(hours?|hrs?|minutes?|mins?|days?)\b',
      caseSensitive: false);
  static final RegExp _nextWeekId = RegExp(r'\bminggu\s+depan\b');
  static final RegExp _nextWeekEn = RegExp(r'\bnext\s+week\b');
  static final RegExp _endNextMonthId = RegExp(r'\bakhir\s+bulan\s+depan\b');
  static final RegExp _endNextMonthEn = RegExp(r'\bend\s+of\s+next\s+month\b');
  static final RegExp _endMonthId = RegExp(r'\bakhir\s+bulan\b');
  static final RegExp _endMonthEn = RegExp(r'\bend\s+of\s+month\b');
  static final RegExp _nextMonthId = RegExp(r'\bbulan\s+depan\b');
  static final RegExp _nextMonthEn = RegExp(r'\bnext\s+month\b');
  static final RegExp _nextYearId = RegExp(r'\btahun\s+depan\b');
  static final RegExp _nextYearEn = RegExp(r'\bnext\s+year\b');
  static final RegExp _dayOfMonth = RegExp(
      r'\b(?:tanggal|tgl)\s+(\d{1,2})\b|\b(?:the\s+)?(\d{1,2})(?:st|nd|rd|th)\b',
      caseSensitive: false);
  static final RegExp _trailingDay =
      RegExp(r'\b(?:tanggal\s+)?\d{1,2}\b\s*$');

  /// The month-name patterns per month, built once.
  static final Map<String, (RegExp, RegExp)> _monthPatterns = {};

  static (RegExp, RegExp) _monthPattern(String month) {
    return _monthPatterns.putIfAbsent(
      month,
      () => (
        RegExp(r'\b(?:tanggal\s+)?(\d{1,2})\s+' + RegExp.escape(month)),
        RegExp(r'\b' +
            RegExp.escape(month) +
            r'\s+(?:the\s+)?(\d{1,2})\b'),
      ),
    );
  }

  final Map<String, int> days;
  final Map<String, int> months;
  final Map<String, String> abbreviations;

  /// True when the language the user typed in is English, which decides the
  /// words that are ambiguous between the two languages (design 8.5).
  final bool englishActive;

  static final RegExp _space = RegExp(r'\s+');

  TimeExtractionResult extract(String text, DateTime now) {
    var working =
        ' ${_expandNumberWords(text.toLowerCase().trim())} ';
    var needsConfirmation = false;
    DateTime? result;
    int? hour;
    int minute = 0;
    var ambiguousHour = false;

    for (final entry in abbreviations.entries) {
      working = working.replaceAll(_wordPattern(entry.key), entry.value);
    }

    // "sebelum jam 12" and "before 12" mean 12:00 on the mentioned day.
    final before = _before.firstMatch(working);
    if (before != null) {
      hour = _clampHour(int.parse(before.group(1)!));
      minute = before.group(2) != null ? int.parse(before.group(2)!) : 0;
      working = _remove(working, before.group(0)!);
    }

    // Clock time: "23.59", "08:00", "pukul 7.30", "7:00 PM", "11:59pm".
    if (hour == null) {
      final clock = _clock.firstMatch(working);
      if (clock != null) {
        hour = _clampHour(int.parse(clock.group(1)!));
        minute = int.parse(clock.group(2)!) % 60;
        final suffix = clock.group(3)?.toLowerCase();
        if (suffix == 'pm' || suffix == 'p.m.') {
          if (hour < 12) hour += 12;
        } else if (suffix == 'am' || suffix == 'a.m.') {
          if (hour == 12) hour = 0;
        } else if (_morningWord.hasMatch(working) && hour == 12) {
          hour = 0;
        } else if (_nightWord.hasMatch(working) && hour < 12) {
          hour += 12;
        }
        working = _remove(working, clock.group(0)!);
      }
    }

    // "7pm", "11 pm", "8:00 a.m." written without a colon for the hour.
    if (hour == null) {
      final meridiem = _meridiem.firstMatch(working);
      final value = meridiem != null ? int.parse(meridiem.group(1)!) : 0;
      if (meridiem != null && value < 24) {
        hour = _clampHour(value);
        minute = 0;
        final suffix = meridiem.group(2)!.toLowerCase();
        if (suffix == 'pm' || suffix == 'p.m.') {
          if (hour < 12) hour += 12;
        } else if (hour == 12) {
          hour = 0;
        }
        working = _remove(working, meridiem.group(0)!);
      }
    }

    // "jam 7 malam", "jam 8 pagi", "at 7", plain "jam 7".
    if (hour == null) {
      final jam = _jam.firstMatch(working);
      if (jam != null) {
        hour = _clampHour(int.parse(jam.group(1)!));
        minute = jam.group(2) != null ? int.parse(jam.group(2)!) : 0;
        final period = (jam.group(3) ?? '').toLowerCase();
        if (period == 'sore' ||
            period == 'malam' ||
            period == 'pm' ||
            period == 'evening' ||
            period == 'night') {
          if (hour < 12) hour += 12;
        } else if ((period == 'pagi' || period == 'morning') && hour == 12) {
          hour = 0;
        } else if (period.isEmpty) {
          // Design 6.1: "jam 7" without a period picks the next future
          // occurrence and is flagged for correction.
          ambiguousHour = true;
        }
        working = _remove(working, jam.group(0)!);
      }
    }

    // "7 pagi", "9 malam", "7 in the morning" without the word "jam".
    if (hour == null) {
      final bare = _barePeriod.firstMatch(working);
      if (bare != null) {
        hour = _clampHour(int.parse(bare.group(1)!));
        minute = bare.group(2) != null ? int.parse(bare.group(2)!) : 0;
        final period = bare.group(3)!.toLowerCase();
        if (period == 'sore' ||
            period == 'malam' ||
            period == 'evening' ||
            period == 'night') {
          if (hour < 12) hour += 12;
        } else if ((period == 'pagi' || period == 'morning') && hour == 12) {
          hour = 0;
        }
        working = _remove(working, bare.group(0)!);
      }
    }

    // Relative moments: "3 jam lagi", "2 hari lagi", "in 3 hours".
    var keepComputedTime = false;
    var relative = _relativeId.firstMatch(working);
    var englishRelative = false;
    if (relative == null) {
      relative = _relativeEn.firstMatch(working);
      englishRelative = relative != null;
    }
    if (relative != null) {
      final value = int.parse(relative.group(1)!);
      final unit = relative.group(2)!.toLowerCase();
      final bool isHours;
      var isDays = false;
      if (englishRelative) {
        isDays = unit.startsWith('day');
        isHours = !isDays && !unit.startsWith('m');
      } else {
        isDays = unit == 'hari';
        isHours = unit == 'jam';
      }
      if (isDays) {
        final day = DateTime(now.year, now.month, now.day + value);
        result = DateTime(day.year, day.month, day.day,
            hour ?? kDefaultHour, hour != null ? minute : kDefaultMinute);
      } else {
        result = now.add(isHours
            ? Duration(hours: value)
            : Duration(minutes: value));
        keepComputedTime = true;
      }
      working = _remove(working, relative.group(0)!);
    }

    // "hari ini"/"today", "besok"/"tomorrow", "lusa"/"day after tomorrow".
    if (result == null) {
      final lower = working;
      if (lower.contains('hari ini') || _hasWord(lower, 'today')) {
        result = DateTime(now.year, now.month, now.day);
        working = _remove(working, 'hari ini');
        working = _removeWord(working, 'today');
      } else if (_hasWord(lower, 'day after tomorrow') ||
          lower.contains('lusa')) {
        result = DateTime(now.year, now.month, now.day + 2);
        working = _removeWord(working, 'day after tomorrow');
        working = _remove(working, 'lusa');
      } else if (lower.contains('besok') || _hasWord(lower, 'tomorrow')) {
        result = DateTime(now.year, now.month, now.day + 1);
        working = _remove(working, 'besok');
        working = _removeWord(working, 'tomorrow');
      }
    }

    // "minggu depan" and "next week" without a day name mean one week from now.
    if (result == null &&
        (_nextWeekId.hasMatch(working) || _nextWeekEn.hasMatch(working))) {
      result = DateTime(now.year, now.month, now.day + 7);
      working = _remove(working, 'minggu depan');
      working = _removeWord(working, 'next week');
    }

    // "akhir bulan depan" / "end of next month": the last day of next month.
    if (result == null &&
        (_endNextMonthId.hasMatch(working) ||
            _endNextMonthEn.hasMatch(working))) {
      result = DateTime(now.year, now.month + 2, 0);
      working = _remove(working, 'akhir bulan depan');
      working = _removeWord(working, 'end of next month');
    }

    // "akhir bulan" / "end of month": the last day of the current month.
    if (result == null &&
        (_endMonthId.hasMatch(working) || _endMonthEn.hasMatch(working))) {
      result = DateTime(now.year, now.month + 1, 0);
      working = _remove(working, 'akhir bulan');
      working = _removeWord(working, 'end of month');
    }

    // "bulan depan" / "next month": the same day-of-month next month,
    // clamped to the last day when it does not exist (e.g. the 31st).
    if (result == null &&
        (_nextMonthId.hasMatch(working) || _nextMonthEn.hasMatch(working))) {
      result = _sameDayInMonthHint(now, 1);
      needsConfirmation = true;
      working = _remove(working, 'bulan depan');
      working = _removeWord(working, 'next month');
    }

    // "tahun depan" / "next year": the same date next year.
    if (result == null &&
        (_nextYearId.hasMatch(working) || _nextYearEn.hasMatch(working))) {
      result = _sameDayInMonthHint(now, 12);
      needsConfirmation = true;
      working = _remove(working, 'tahun depan');
      working = _removeWord(working, 'next year');
    }

    // Weekday names from both languages. "jumat"/"friday" on a Friday means
    // next Friday (design 6.1).
    if (result == null) {
      for (final entry in days.entries) {
        if (!_hasWord(working, entry.key)) continue;
        // "minggu" alone means week, not Sunday; only "hari minggu" is a
        // date. With English active the word is taken as Sunday but still
        // flagged, because it can also mean a week (design 8.5).
        if (entry.key == 'minggu' &&
            !englishActive &&
            !_hasPhrase(working, 'hari minggu')) {
          needsConfirmation = true;
          continue;
        }
        final hasNext = _hasWord(working, 'depan') || _hasWord(working, 'next');
        final int daysToAdd;
        if (hasNext) {
          // "jumat depan"/"next friday": that weekday in the next calendar
          // week, where a week starts on Monday.
          daysToAdd = 7 - now.weekday + entry.value;
        } else {
          daysToAdd = entry.value - now.weekday > 0
              ? entry.value - now.weekday
              : entry.value - now.weekday + 7;
        }
        final date = DateTime(now.year, now.month, now.day + daysToAdd);
        result = date;
        needsConfirmation = true;
        if (entry.key == 'minggu' && englishActive) needsConfirmation = true;
        if (entry.key == 'minggu') {
          working = _remove(working, 'hari minggu');
          working = _removeWord(working, 'minggu');
        } else {
          working = _remove(working, entry.key);
        }
        working = _removeWord(working, 'depan');
        working = _removeWord(working, 'next');
        break;
      }
    }

    if (result == null) {
      final monthGuess = _extractMonth(working, now);
      if (monthGuess != null) {
        result = monthGuess.date;
        if (monthGuess.needsConfirmation) needsConfirmation = true;
        working = _removeMonthText(working);
      }
    }

    // Day of month without a month name: "tanggal 25", "tgl 25", "the 25th".
    if (result == null) {
      final dayOfMonth = _dayOfMonth.firstMatch(working);
      if (dayOfMonth != null) {
        final wanted =
            int.parse(dayOfMonth.group(1) ?? dayOfMonth.group(2)!);
        var candidate = _dayInMonth(now.year, now.month, wanted);
        if (candidate.day != wanted) needsConfirmation = true;
        if (candidate.isBefore(DateTime(now.year, now.month, now.day))) {
          candidate = _dayInMonth(now.year, now.month + 1, wanted);
          if (candidate.day != wanted) needsConfirmation = true;
        }
        result = candidate;
        working = _remove(working, dayOfMonth.group(0)!);
      }
    }

    if (result != null) {
      final int hourPart;
      final int minutePart;
      if (hour != null) {
        hourPart = hour;
        minutePart = minute;
      } else if (keepComputedTime) {
        hourPart = result.hour;
        minutePart = result.minute;
      } else {
        hourPart = kDefaultHour;
        minutePart = kDefaultMinute;
      }
      result = DateTime(result.year, result.month, result.day, hourPart, minutePart);
      if (hour != null && ambiguousHour) needsConfirmation = true;
    } else if (hour != null) {
      // A clock time on its own: pick the next future occurrence.
      var candidate = DateTime(now.year, now.month, now.day, hour, minute);
      if (!candidate.isAfter(now)) {
        candidate = DateTime(now.year, now.month, now.day + 1, hour, minute);
      }
      result = candidate;
      needsConfirmation = true;
    }

    working = _removeAll(working, const ['jam', 'pukul', 'tanggal', 'tgl', 'sebelum', 'lagi', 'depan']);
    // "before" only belongs to a date phrase, so it is dropped only when one
    // was found and never from an ordinary title.
    if (result != null) working = _removeWord(working, 'before');

    return TimeExtractionResult(
      dateTime: result,
      remainingText: working.replaceAll(_space, ' ').trim(),
      needsConfirmation: needsConfirmation,
    );
  }

  /// Number words the way speech recognition writes them (design section
  /// 7.1): "jam tujuh", "dua puluh lima oktober", "seven pm". Only a word
  /// standing next to a time hint is rewritten, so a title such as "beli
  /// tiga buku" keeps its own words.
  static final Map<String, int> _numberWords = _buildNumberWords();

  static Map<String, int> _buildNumberWords() {
    const indonesian = <String, int>{
      'nol': 0,
      'satu': 1,
      'dua': 2,
      'tiga': 3,
      'empat': 4,
      'lima': 5,
      'enam': 6,
      'tujuh': 7,
      'delapan': 8,
      'sembilan': 9,
      'sepuluh': 10,
      'sebelas': 11,
    };
    const english = <String, int>{
      'zero': 0,
      'one': 1,
      'two': 2,
      'three': 3,
      'four': 4,
      'five': 5,
      'six': 6,
      'seven': 7,
      'eight': 8,
      'nine': 9,
      'ten': 10,
      'eleven': 11,
      'twelve': 12,
    };
    const teens = <String, int>{
      'tiga belas': 13,
      'empat belas': 14,
      'lima belas': 15,
      'enam belas': 16,
      'tujuh belas': 17,
      'delapan belas': 18,
      'sembilan belas': 19,
      'thirteen': 13,
      'fourteen': 14,
      'fifteen': 15,
      'sixteen': 16,
      'seventeen': 17,
      'eighteen': 18,
      'nineteen': 19,
    };
    const tens = <String, int>{
      'dua puluh': 20,
      'tiga puluh': 30,
      'empat puluh': 40,
      'lima puluh': 50,
      'twenty': 20,
      'thirty': 30,
      'forty': 40,
      'fifty': 50,
    };

    final words = <String, int>{...indonesian, ...english, ...teens};
    for (final entry in tens.entries) {
      words[entry.key] = entry.value;
      // "dua puluh lima" and "twenty five" read as 25 and 25.
      for (final unit in <String, int>{...indonesian, ...english}.entries) {
        words['${entry.key} ${unit.key}'] = entry.value + unit.value;
      }
    }
    return words;
  }

  /// The number words as one alternation, longest phrase first, so the
  /// regular expression never reads "dua puluh" out of "dua puluh lima".
  static final String _numberAlternation = (_numberWords.keys.toList()
        ..sort((a, b) => b.length.compareTo(a.length)))
      .map((phrase) => phrase.split(' ').map(RegExp.escape).join(r'\s+'))
      .join('|');

  static String _valueOf(String phrase) =>
      (_numberWords[phrase.toLowerCase()] ?? phrase).toString();

  static final RegExp _numberWithHint = RegExp(
    '\\b(jam|pukul|at|tanggal|tgl)\\s+((?:$_numberAlternation))\\b',
    caseSensitive: false,
  );
  static final RegExp _numberWithPeriod = RegExp(
    '\\b((?:$_numberAlternation))\\s+'
    r'(pagi|siang|sore|malam|morning|afternoon|evening|night|am|pm)\b',
    caseSensitive: false,
  );

  /// Built once per extractor from this instance's month names.
  late final RegExp? _numberWithMonth = () {
    final monthRun = months.keys.map(RegExp.escape).join('|');
    if (monthRun.isEmpty) return null;
    return RegExp(
      '\\b((?:$_numberAlternation))\\s+($monthRun)\\b',
      caseSensitive: false,
    );
  }();

  /// Rewrites spoken numbers that sit next to a time hint, leaving every
  /// other word alone (design section 7.1).
  String _expandNumberWords(String text) {
    // "jam tujuh", "pukul tiga belas", "tanggal dua puluh lima".
    var out = text.replaceAllMapped(
      _numberWithHint,
      (match) => '${match.group(1)} ${_valueOf(match.group(2)!)}',
    );

    // "dua puluh lima oktober".
    final monthPattern = _numberWithMonth;
    if (monthPattern != null) {
      out = out.replaceAllMapped(
        monthPattern,
        (match) => '${_valueOf(match.group(1)!)} ${match.group(2)}',
      );
    }

    // "delapan pagi", "seven pm".
    out = out.replaceAllMapped(
      _numberWithPeriod,
      (match) => '${_valueOf(match.group(1)!)} ${match.group(2)}',
    );

    return out;
  }

  _DateGuess? _extractMonth(String working, DateTime now) {
    for (final entry in months.entries) {
      if (!_hasWord(working, entry.key)) continue;
      var day = now.day;
      var guessed = false;
      // Both orders count: "25 oktober" and "october 25" (design 8.5).
      final (dayFirst, daySecond) = _monthPattern(entry.key);
      final withDay =
          dayFirst.firstMatch(working) ?? daySecond.firstMatch(working);
      if (withDay != null) {
        day = int.parse(withDay.group(1)!);
      } else {
        // A month on its own means the end of that month, and the chip asks
        // the user to confirm the day.
        day = DateTime(now.year, entry.value + 1, 0).day;
        guessed = true;
      }
      var year = now.year;
      if (entry.value < now.month || (entry.value == now.month && day < now.day)) {
        year += 1;
      }
      final resolved = _dayInMonth(year, entry.value, day);
      return _DateGuess(resolved, guessed || resolved.day != day);
    }
    return null;
  }

  String _removeMonthText(String working) {
    var text = working;
    for (final name in months.keys) {
      text = _remove(text, name);
    }
    return text.replaceAll(_trailingDay, '').trim();
  }

  static int _clampHour(int hour) => hour >= 24 ? 0 : hour;

  /// The requested day of a month, clamped to that month's last day, so
  /// "31 februari" resolves to Feb 28/29 instead of rolling into March.
  static DateTime _dayInMonth(int year, int month, int wanted) {
    final day = wanted.clamp(1, 31);
    final lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day < lastDay ? day : lastDay);
  }

  /// The same day-of-month [monthsAhead] months from [now], clamped to the
  /// last day of that month (e.g. January 31 + 1 month is February 28/29).
  static DateTime _sameDayInMonthHint(DateTime now, int monthsAhead) {
    final target = DateTime(now.year, now.month + monthsAhead, 1);
    final lastDay = DateTime(target.year, target.month + 1, 0).day;
    final day = now.day < lastDay ? now.day : lastDay;
    return DateTime(target.year, target.month, day);
  }

  static bool _hasWord(String text, String word) =>
      _wordPattern(word).hasMatch(text);

  static bool _hasPhrase(String text, String phrase) =>
      text.contains(phrase);

  static String _remove(String text, String token) =>
      text.replaceAll(token, ' ');

  /// Removes a whole word only, so "today" never damages "yesterday".
  static String _removeWord(String text, String word) =>
      text.replaceAll(_wordPattern(word), ' ');

  static String _removeAll(String text, List<String> tokens) {
    var out = text;
    for (final token in tokens) {
      out = _remove(out, token);
    }
    return out;
  }
}
