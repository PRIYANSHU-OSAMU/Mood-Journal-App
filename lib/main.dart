import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

void main() {
  runApp(const MoodApp());
}

// ─── Data ─────────────────────────────────────────────────────────────────────

class MoodEntry {
  final int score;
  final String note;
  final DateTime date;
  MoodEntry({required this.score, required this.note, required this.date});
}

final Map<String, MoodEntry> entries = {};
String dateKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

// App-level PIN (mock — stored in memory)
String appPin = '1234';

// ─── Mood Helpers ─────────────────────────────────────────────────────────────

int moodIndex(int score) {
  if (score <= 2) return 0;
  if (score <= 4) return 1;
  if (score <= 6) return 2;
  if (score <= 8) return 3;
  return 4;
}

// score that maps back from moodIndex (use midpoint of each band)
const List<int> _indexToScore = [1, 3, 5, 7, 10];

const List<String> moodNames = ['Angry', 'Sad', 'Meh', 'Good', 'Great'];

String moodLabel(int score) {
  const l = ['Angry', 'Sad', 'Meh', 'Good', 'Great'];
  return l[moodIndex(score)];
}

Color moodCardColor(int score, bool isDark) {
  if (isDark) {
    const c = [Color(0xFF5C1A1A), Color(0xFF5C2E10), Color(0xFF4A3A00), Color(0xFF1A3B1A), Color(0xFF0D3320)];
    return c[moodIndex(score)];
  }
  const c = [Color(0xFFFFDADA), Color(0xFFFFE8D0), Color(0xFFFFF8CC), Color(0xFFDFF5D0), Color(0xFFCCF0DC)];
  return c[moodIndex(score)];
}

Color moodColor(int score) {
  const c = [Color(0xFFE53935), Color(0xFFFF7043), Color(0xFFFFCA28), Color(0xFF66BB6A), Color(0xFF26A65B)];
  return c[moodIndex(score)];
}

Color moodTextColor(int score, bool isDark) {
  if (isDark) return const Color(0xFFFFF0E0);
  const c = [Color(0xFF7B1010), Color(0xFF7B3500), Color(0xFF5A4200), Color(0xFF1B4D1B), Color(0xFF0A3D22)];
  return c[moodIndex(score)];
}

// ─── Pixel-art emoji ──────────────────────────────────────────────────────────

const List<List<List<int>>> _pixelFaces = [
  // 0: Angry
  [[0,0,2,2,2,2,2,2,2,0,0],[0,2,1,1,1,1,1,1,1,2,0],[2,1,1,1,1,1,1,1,1,1,2],
   [2,1,2,2,1,1,1,2,2,1,2],[2,1,2,2,1,1,1,2,2,1,2],[2,1,2,2,1,1,1,2,2,1,2],
   [2,1,1,1,1,1,1,1,1,1,2],[2,1,1,2,2,2,2,2,1,1,2],[2,1,1,1,1,1,1,1,1,1,2],
   [0,2,1,1,1,1,1,1,1,2,0],[0,0,2,2,2,2,2,2,2,0,0]],
  // 1: Sad
  [[0,0,2,2,2,2,2,2,2,0,0],[0,2,1,1,1,1,1,1,1,2,0],[2,1,1,1,1,1,1,1,1,1,2],
   [2,1,1,2,2,1,2,2,1,4,2],[2,1,1,2,2,1,2,2,1,4,2],[2,1,1,1,1,1,1,1,1,1,2],
   [2,1,1,1,1,1,1,1,1,1,2],[2,1,2,2,2,2,2,2,2,1,2],[2,1,1,2,2,2,2,2,1,1,2],
   [0,2,1,1,1,1,1,1,1,2,0],[0,0,2,2,2,2,2,2,2,0,0]],
  // 2: Neutral
  [[0,0,2,2,2,2,2,2,2,0,0],[0,2,1,1,1,1,1,1,1,2,0],[2,1,1,1,1,1,1,1,1,1,2],
   [2,1,1,2,2,1,2,2,1,1,2],[2,1,1,2,2,1,2,2,1,1,2],[2,1,1,1,1,1,1,1,1,1,2],
   [2,1,1,1,1,1,1,1,1,1,2],[2,1,1,2,2,2,2,2,1,1,2],[2,1,1,1,1,1,1,1,1,1,2],
   [0,2,1,1,1,1,1,1,1,2,0],[0,0,2,2,2,2,2,2,2,0,0]],
  // 3: Happy
  [[0,0,2,2,2,2,2,2,2,0,0],[0,2,1,1,1,1,1,1,1,2,0],[2,1,1,3,1,1,1,1,1,1,2],
   [2,1,1,2,2,1,2,2,1,1,2],[2,1,1,2,2,1,2,2,1,1,2],[2,1,1,1,1,1,1,1,1,1,2],
   [2,1,2,1,1,1,1,1,2,1,2],[2,1,1,2,2,2,2,2,1,1,2],[2,1,1,1,1,1,1,1,1,1,2],
   [0,2,1,1,1,1,1,1,1,2,0],[0,0,2,2,2,2,2,2,2,0,0]],
  // 4: Great
  [[0,0,2,2,2,2,2,2,2,0,0],[0,2,1,1,1,1,1,1,1,2,0],[2,1,1,3,1,1,1,1,1,1,2],
   [2,1,1,2,2,1,2,2,1,1,2],[2,1,1,2,2,1,2,2,1,1,2],[2,1,1,1,1,1,1,1,1,1,2],
   [2,1,2,1,1,1,1,1,2,1,2],[2,1,1,2,3,3,3,2,1,1,2],[2,1,1,1,2,2,2,1,1,1,2],
   [0,2,1,1,1,1,1,1,1,2,0],[0,0,2,2,2,2,2,2,2,0,0]],
];

const List<Color> _faceFill    = [Color(0xFFFF6B6B), Color(0xFF74B9FF), Color(0xFFFFD93D), Color(0xFFFFD93D), Color(0xFFFFD93D)];
const List<Color> _faceOutline = [Color(0xFFB71C1C), Color(0xFF1565C0), Color(0xFFF57F17), Color(0xFFF57F17), Color(0xFFF57F17)];
const List<Color> _faceAccent  = [Color(0xFFFF8A80), Color(0xFFB3E5FC), Color(0xFFFFF176), Color(0xFFFFF176), Color(0xFFFFF176)];

class PixelEmoji extends StatelessWidget {
  final int score;
  final double size;
  const PixelEmoji({super.key, required this.score, required this.size});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size), painter: _PixelEmojiPainter(moodIndex(score)));
}

class _PixelEmojiPainter extends CustomPainter {
  final int idx;
  _PixelEmojiPainter(this.idx);

  @override
  void paint(Canvas canvas, Size size) {
    final grid = _pixelFaces[idx];
    final pw = size.width / 11;
    final ph = size.height / 11;
    final paints = [
      Paint()..color = _faceFill[idx],
      Paint()..color = _faceOutline[idx],
      Paint()..color = Colors.white,
      Paint()..color = _faceAccent[idx],
    ];
    for (int r = 0; r < 11; r++) {
      for (int c = 0; c < 11; c++) {
        final v = grid[r][c];
        if (v == 0) continue;
        canvas.drawRect(Rect.fromLTWH(c * pw, r * ph, pw, ph), paints[v - 1]);
      }
    }
  }

  @override
  bool shouldRepaint(_PixelEmojiPainter old) => old.idx != idx;
}

// ─── Palette ──────────────────────────────────────────────────────────────────

const _lightBg     = Color(0xFFFFF8F0);
const _lightCard   = Color(0xFFFFFAF5);
const _lightAccent = Color(0xFFE8845A);
const _lightText   = Color(0xFF2D1A0E);
const _darkBg      = Color(0xFF1A0F0A);
const _darkCard    = Color(0xFF2B1810);
const _darkAccent  = Color(0xFFFFB347);
const _darkText    = Color(0xFFFFF0DC);

// ─── App Root ─────────────────────────────────────────────────────────────────

class MoodApp extends StatefulWidget {
  const MoodApp({super.key});
  @override
  State<MoodApp> createState() => _MoodAppState();
}

class _MoodAppState extends State<MoodApp> {
  bool isDark = false;
  bool _unlocked = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: _unlocked
          ? LogsScreen(
              onToggleTheme: () => setState(() => isDark = !isDark),
              isDark: isDark,
            )
          : PinLockScreen(onUnlock: () => setState(() => _unlocked = true)),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: dark ? _darkBg : _lightBg,
      cardColor: dark ? _darkCard : _lightCard,
      fontFamily: 'Georgia',
      colorScheme: ColorScheme.fromSeed(
        seedColor: dark ? _darkAccent : _lightAccent,
        brightness: brightness,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: dark ? _darkBg : _lightBg,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: dark ? _darkText : _lightText,
          fontSize: 26,
          fontWeight: FontWeight.w800,
          fontFamily: 'Georgia',
          letterSpacing: -0.5,
        ),
        iconTheme: IconThemeData(color: dark ? _darkText : _lightText),
      ),
      sliderTheme: const SliderThemeData(trackHeight: 6),
    );
  }
}

// ─── PIN Lock Screen ──────────────────────────────────────────────────────────

class PinLockScreen extends StatefulWidget {
  final VoidCallback onUnlock;
  const PinLockScreen({super.key, required this.onUnlock});

  @override
  State<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends State<PinLockScreen> {
  String _entered = '';
  bool _error = false;

  void _tap(String digit) {
    if (_entered.length >= 4) return;
    setState(() {
      _error = false;
      _entered += digit;
    });
    if (_entered.length == 4) {
      Future.delayed(const Duration(milliseconds: 120), () {
        if (_entered == appPin) {
          widget.onUnlock();
        } else {
          setState(() { _error = true; _entered = ''; });
        }
      });
    }
  }

  void _del() => setState(() { if (_entered.isNotEmpty) _entered = _entered.substring(0, _entered.length - 1); _error = false; });

  @override
  Widget build(BuildContext context) {
    // Always use dark warm theme for lock screen for a dramatic feel
    const bg     = _darkBg;
    const card   = _darkCard;
    const accent = _darkAccent;
    const text   = _darkText;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PixelEmoji(score: 7, size: 64),
              const SizedBox(height: 20),
              const Text('Mood Journal',
                style: TextStyle(color: text, fontSize: 24, fontWeight: FontWeight.w800, fontFamily: 'Georgia')),
              const SizedBox(height: 6),
              Text(_error ? 'Wrong PIN — try again' : 'Enter your PIN',
                style: TextStyle(
                  color: _error ? Colors.redAccent : Colors.white38,
                  fontSize: 13,
                )),
              const SizedBox(height: 28),
              // PIN dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(4, (i) {
                  final filled = i < _entered.length;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 18, height: 18,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _error
                          ? Colors.redAccent
                          : filled ? accent : Colors.transparent,
                      border: Border.all(
                        color: _error ? Colors.redAccent : accent,
                        width: 2,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 40),
              // Number pad
              ..._buildPad(accent, text),
              const SizedBox(height: 16),
              Text('Default PIN: 1234',
                style: const TextStyle(color: Colors.white24, fontSize: 11)),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPad(Color accent, Color text) {
    final rows = [['1','2','3'],['4','5','6'],['7','8','9'],['','0','⌫']];
    return rows.map((row) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: row.map((k) {
            if (k.isEmpty) return const SizedBox(width: 72, height: 56);
            final isDel = k == '⌫';
            return GestureDetector(
              onTap: isDel ? _del : () => _tap(k),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                width: 72, height: 56,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: isDel ? Colors.transparent : _darkCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: accent.withOpacity(isDel ? 0 : 0.3), width: 1),
                ),
                child: Center(
                  child: Text(k,
                    style: TextStyle(
                      color: isDel ? accent : text,
                      fontSize: isDel ? 20 : 22,
                      fontWeight: FontWeight.w700,
                    )),
                ),
              ),
            );
          }).toList(),
        ),
      );
    }).toList();
  }
}

// ─── Logs Screen ──────────────────────────────────────────────────────────────

class LogsScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final bool isDark;
  const LogsScreen({super.key, required this.onToggleTheme, required this.isDark});

  @override
  State<LogsScreen> createState() => _LogsScreenState();
}

class _LogsScreenState extends State<LogsScreen> {
  int _tab = 0;
  void _refresh() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg     = isDark ? _darkBg : _lightBg;
    final accent = isDark ? _darkAccent : _lightAccent;
    final tabBg  = isDark ? _darkCard : _lightCard;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Mood Journal'),
        actions: [
          IconButton(
            icon: Icon(widget.isDark ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined),
            onPressed: widget.onToggleTheme,
          ),
        ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
          child: Container(
            decoration: BoxDecoration(
              color: tabBg,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.07),
                blurRadius: 10, offset: const Offset(0, 2))],
            ),
            child: Row(children: [
              _tabBtn('Logs',     0, accent, isDark),
              _tabBtn('Calendar', 1, accent, isDark),
              _tabBtn('Stats',    2, accent, isDark),
            ]),
          ),
        ),
        Expanded(
          child: _tab == 0
              ? _LogsTab(onRefresh: _refresh)
              : _tab == 1
                  ? _CalendarTab(key: const ValueKey('cal'))
                  : const _StatsTab(),
        ),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context,
            MaterialPageRoute(builder: (_) => AddEntryScreen(initialDate: DateTime.now())));
          _refresh();
        },
        backgroundColor: accent,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Entry', style: TextStyle(fontWeight: FontWeight.w700)),
        elevation: 6,
      ),
    );
  }

  Widget _tabBtn(String label, int index, Color accent, bool isDark) {
    final sel = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: sel ? accent : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(label,
              style: TextStyle(
                color: sel ? Colors.white : (isDark ? Colors.white38 : Colors.black38),
                fontWeight: sel ? FontWeight.w800 : FontWeight.w500,
                fontSize: 13,
              )),
          ),
        ),
      ),
    );
  }
}

// ─── Logs Tab ─────────────────────────────────────────────────────────────────

class _LogsTab extends StatelessWidget {
  final VoidCallback onRefresh;
  const _LogsTab({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final isDark   = Theme.of(context).brightness == Brightness.dark;
    final subColor = isDark ? Colors.white38 : const Color(0xFF9E8070);
    final sorted   = entries.values.toList()..sort((a, b) => b.date.compareTo(a.date));

    if (sorted.isEmpty) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          PixelEmoji(score: 5, size: 72),
          const SizedBox(height: 16),
          Text('No entries yet.',
            style: TextStyle(color: subColor, fontSize: 16, fontStyle: FontStyle.italic)),
          const SizedBox(height: 6),
          Text('Tap + Add Entry to start.', style: TextStyle(color: subColor, fontSize: 13)),
        ]),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
      itemCount: sorted.length,
      itemBuilder: (ctx, i) {
        final e        = sorted[i];
        final cardBg   = moodCardColor(e.score, isDark);
        final strip    = moodColor(e.score);
        final txtColor = moodTextColor(e.score, isDark);

        return GestureDetector(
          onTap: () async {
            await Navigator.push(ctx,
              MaterialPageRoute(builder: (_) => AddEntryScreen(initialDate: e.date, existing: e)));
            onRefresh();
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: strip.withOpacity(0.35), width: 1),
              boxShadow: [BoxShadow(color: strip.withOpacity(0.15),
                blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: Row(children: [
              Container(
                width: 6, height: 80,
                decoration: BoxDecoration(
                  color: strip,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(18), bottomLeft: Radius.circular(18)),
                ),
              ),
              const SizedBox(width: 12),
              PixelEmoji(score: e.score, size: 38),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      e.note.isEmpty ? '(no note)' : e.note,
                      style: TextStyle(
                        color: e.note.isEmpty ? txtColor.withOpacity(0.45) : txtColor,
                        fontStyle: e.note.isEmpty ? FontStyle.italic : FontStyle.normal,
                        fontSize: 14.5, height: 1.4,
                      ),
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(_fmtDate(e.date),
                      style: TextStyle(color: txtColor.withOpacity(0.55), fontSize: 11.5)),
                  ]),
                ),
              ),
              Container(
                margin: const EdgeInsets.only(right: 14),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: strip.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('${e.score}/10',
                  style: TextStyle(color: strip, fontWeight: FontWeight.w800, fontSize: 12)),
              ),
            ]),
          ),
        ).animate().fadeIn(duration: 250.ms, delay: (i * 40).ms).slideY(begin: 0.04, end: 0);
      },
    );
  }

  String _fmtDate(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const w = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return '${w[d.weekday - 1]}, ${d.day} ${m[d.month - 1]} ${d.year}';
  }
}

// ─── Stats Tab ────────────────────────────────────────────────────────────────

class _StatsTab extends StatelessWidget {
  const _StatsTab();

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final cardBg    = isDark ? _darkCard : _lightCard;
    final accent    = isDark ? _darkAccent : _lightAccent;
    final textColor = isDark ? _darkText : _lightText;
    final subColor  = isDark ? Colors.white38 : const Color(0xFF9E8070);

    // This week's entries (Mon–Sun of current week)
    final now   = DateTime.now();
    final wStart = now.subtract(Duration(days: now.weekday - 1));
    final wEnd   = wStart.add(const Duration(days: 6));

    final weekEntries = entries.values.where((e) {
      final d = e.date;
      return !d.isBefore(DateTime(wStart.year, wStart.month, wStart.day)) &&
             !d.isAfter(DateTime(wEnd.year, wEnd.month, wEnd.day, 23, 59));
    }).toList();

    // Count per moodIndex
    final counts = List.filled(5, 0);
    for (final e in weekEntries) counts[moodIndex(e.score)]++;

    // Most frequent mood
    int maxCount = 0, maxIdx = 2;
    for (int i = 0; i < 5; i++) {
      if (counts[i] > maxCount) { maxCount = counts[i]; maxIdx = i; }
    }

    // Average score this week
    final avg = weekEntries.isEmpty
        ? 0.0
        : weekEntries.map((e) => e.score).reduce((a, b) => a + b) / weekEntries.length;

    // All-time total
    final total = entries.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // ── This week header ──────────────────────────────────
        Text('This Week', style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('${_fmtShort(wStart)} – ${_fmtShort(wEnd)}',
          style: TextStyle(color: subColor, fontSize: 12)),
        const SizedBox(height: 14),

        // ── Most frequent mood card ───────────────────────────
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: weekEntries.isEmpty ? cardBg : moodCardColor(_indexToScore[maxIdx], isDark),
            borderRadius: BorderRadius.circular(18),
            border: weekEntries.isEmpty
                ? null
                : Border.all(color: moodColor(_indexToScore[maxIdx]).withOpacity(0.4), width: 1),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
              blurRadius: 10, offset: const Offset(0, 3))],
          ),
          child: Row(children: [
            PixelEmoji(score: weekEntries.isEmpty ? 5 : _indexToScore[maxIdx], size: 56),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Most Frequent Mood',
                style: TextStyle(color: subColor, fontSize: 11, fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(
                weekEntries.isEmpty ? 'No entries yet' : moodNames[maxIdx],
                style: TextStyle(
                  color: weekEntries.isEmpty
                      ? subColor
                      : moodTextColor(_indexToScore[maxIdx], isDark),
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (weekEntries.isNotEmpty)
                Text('$maxCount day${maxCount == 1 ? '' : 's'} this week',
                  style: TextStyle(
                    color: moodTextColor(_indexToScore[maxIdx], isDark).withOpacity(0.6),
                    fontSize: 12)),
            ]),
          ]),
        ),

        const SizedBox(height: 14),

        // ── Quick stats row ───────────────────────────────────
        Row(children: [
          _statCard('Avg Score', weekEntries.isEmpty ? '–' : avg.toStringAsFixed(1),
            accent, cardBg, textColor, subColor),
          const SizedBox(width: 12),
          _statCard('Entries', '$total total', accent, cardBg, textColor, subColor),
          const SizedBox(width: 12),
          _statCard('This Week', '${weekEntries.length} days', accent, cardBg, textColor, subColor),
        ]),

        const SizedBox(height: 22),

        // ── Mood breakdown bar ────────────────────────────────
        Text('Mood Breakdown', style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),

        ...List.generate(5, (i) {
          final score = _indexToScore[i];
          final count = counts[i];
          final frac  = weekEntries.isEmpty ? 0.0 : count / weekEntries.length;
          final color = moodColor(score);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              PixelEmoji(score: score, size: 26),
              const SizedBox(width: 10),
              SizedBox(
                width: 44,
                child: Text(moodNames[i],
                  style: TextStyle(color: textColor, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Stack(children: [
                    Container(height: 14,
                      color: isDark ? const Color(0xFF3D2318) : const Color(0xFFEED9C8)),
                    FractionallySizedBox(
                      widthFactor: frac,
                      child: Container(height: 14, color: color),
                    ),
                  ]),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 20,
                child: Text('$count',
                  style: TextStyle(color: subColor, fontSize: 12, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.right),
              ),
            ]),
          );
        }),

        const SizedBox(height: 22),

        // ── Week day dots ─────────────────────────────────────
        Text('Daily Log', style: TextStyle(color: textColor, fontSize: 15, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
              blurRadius: 8, offset: const Offset(0, 2))],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(7, (i) {
              final day  = wStart.add(Duration(days: i));
              final key  = dateKey(day);
              final e    = entries[key];
              final isToday = day.day == now.day && day.month == now.month && day.year == now.year;
              const wdLabels = ['M','T','W','T','F','S','S'];
              return Column(children: [
                Text(wdLabels[i],
                  style: TextStyle(color: subColor, fontSize: 10, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                e != null
                    ? PixelEmoji(score: e.score, size: 28)
                    : Container(
                        width: 28, height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isToday ? accent : subColor.withOpacity(0.4),
                            width: isToday ? 2 : 1,
                          ),
                        ),
                      ),
              ]);
            }),
          ),
        ),
      ]),
    );
  }

  Widget _statCard(String label, String val, Color accent, Color bg, Color text, Color sub) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
            blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(color: sub, fontSize: 10, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(val, style: TextStyle(color: text, fontSize: 18, fontWeight: FontWeight.w900)),
        ]),
      ),
    );
  }

  String _fmtShort(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${d.day} ${m[d.month - 1]}';
  }
}

// ─── Calendar Tab ─────────────────────────────────────────────────────────────

class _CalendarTab extends StatefulWidget {
  const _CalendarTab({super.key});
  @override
  State<_CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<_CalendarTab> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  static const _wd = ['M','T','W','T','F','S','S'];
  static const _mn = ['January','February','March','April','May','June',
                       'July','August','September','October','November','December'];

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final cardBg    = isDark ? _darkCard : _lightCard;
    final accent    = isDark ? _darkAccent : _lightAccent;
    final textColor = isDark ? _darkText : _lightText;
    final subColor  = isDark ? Colors.white38 : const Color(0xFF9E8070);

    final firstOfMonth = DateTime(_month.year, _month.month, 1);
    final startOffset  = firstOfMonth.weekday - 1;
    final daysInMonth  = DateTime(_month.year, _month.month + 1, 0).day;
    final rows         = ((startOffset + daysInMonth) / 7).ceil();

    final today      = DateTime.now();
    final isCurMonth = _month.year == today.year && _month.month == today.month;

    return LayoutBuilder(builder: (ctx, constraints) {
      const reservedHeight = 56.0 + 12 + 20 + 6 + 68 + 10 + 28;
      final gridHeight = constraints.maxHeight - reservedHeight;
      final cellH = (gridHeight / rows).clamp(0.0, 62.0);
      final cellW = (constraints.maxWidth - 28 - 6.0 * 6) / 7;
      final emojiSize = (cellH * 0.42).clamp(0.0, 22.0);

      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: Column(children: [
          // Month navigator
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06),
                blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Row(children: [
              IconButton(
                icon: Icon(Icons.chevron_left, color: accent),
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
              ),
              Expanded(
                child: Center(
                  child: Text('${_mn[_month.month - 1]} ${_month.year}',
                    style: TextStyle(color: textColor, fontSize: 16, fontWeight: FontWeight.w800)),
                ),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right, color: accent),
                onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
              ),
            ]),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 20,
            child: Row(
              children: _wd.map((d) => SizedBox(
                width: cellW,
                child: Center(
                  child: Text(d, style: TextStyle(color: subColor, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              )).toList(),
            ),
          ),

          const SizedBox(height: 6),

          SizedBox(
            height: cellH * rows + 5.0 * (rows - 1),
            child: Wrap(
              spacing: 6,
              runSpacing: 5,
              children: List.generate(rows * 7, (idx) {
                final dayNum = idx - startOffset + 1;
                if (dayNum < 1 || dayNum > daysInMonth) {
                  return SizedBox(width: cellW, height: cellH);
                }
                final key    = '${_month.year}-${_month.month}-$dayNum';
                final entry  = entries[key];
                final isToday = isCurMonth && dayNum == today.day;
                final color   = entry != null ? moodColor(entry.score) : null;
                final cellBg  = entry != null
                    ? moodCardColor(entry.score, isDark)
                    : (isDark ? const Color(0xFF2B1810) : const Color(0xFFFFF3EA));

                return GestureDetector(
                  onTap: () async {
                    final date = DateTime(_month.year, _month.month, dayNum);
                    await Navigator.push(context,
                      MaterialPageRoute(builder: (_) =>
                        AddEntryScreen(initialDate: date, existing: entry)));
                    setState(() {});
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: cellW, height: cellH,
                    decoration: BoxDecoration(
                      color: cellBg,
                      borderRadius: BorderRadius.circular(8),
                      border: isToday
                          ? Border.all(color: accent, width: 2)
                          : color != null
                              ? Border.all(color: color.withOpacity(0.55), width: 1)
                              : null,
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      if (entry != null) ...[
                        PixelEmoji(score: entry.score, size: emojiSize),
                        const SizedBox(height: 2),
                      ] else
                        SizedBox(height: emojiSize + 2),
                      Text('$dayNum',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
                          color: isToday ? accent : (color ?? subColor),
                        )),
                    ]),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 10),

          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
                  blurRadius: 6, offset: const Offset(0, 2))],
              ),
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(daysInMonth, (i) {
                  final key   = '${_month.year}-${_month.month}-${i + 1}';
                  final e     = entries[key];
                  final score = e?.score ?? 0;
                  final frac  = score == 0 ? 0.08 : score / 10.0;
                  final color = score == 0
                      ? (isDark ? const Color(0xFF3D2318) : const Color(0xFFEED9C8))
                      : moodColor(score);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1),
                      child: FractionallySizedBox(
                        alignment: Alignment.bottomCenter,
                        heightFactor: frac,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ]),
      );
    });
  }
}

// ─── Add / Edit Entry Screen ──────────────────────────────────────────────────

class AddEntryScreen extends StatefulWidget {
  final DateTime initialDate;
  final MoodEntry? existing;
  const AddEntryScreen({super.key, required this.initialDate, this.existing});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  late DateTime _date;
  late double   _score;
  late TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _date  = widget.initialDate;
    _score = (widget.existing?.score ?? 5).toDouble();
    _ctrl  = TextEditingController(text: widget.existing?.note ?? '');
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  Future<void> _pickDate() async {
    final p = await showDatePicker(
      context: context, initialDate: _date,
      firstDate: DateTime(2020), lastDate: DateTime(2100),
    );
    if (p != null) {
      setState(() {
        _date = p;
        final ex = entries[dateKey(p)];
        if (ex != null) { _score = ex.score.toDouble(); _ctrl.text = ex.note; }
      });
    }
  }

  void _save() {
    entries[dateKey(_date)] = MoodEntry(score: _score.toInt(), note: _ctrl.text.trim(), date: _date);
    Navigator.pop(context);
  }

  void _delete() {
    entries.remove(dateKey(_date));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isDark    = Theme.of(context).brightness == Brightness.dark;
    final bg        = isDark ? _darkBg : _lightBg;
    final cardBg    = isDark ? _darkCard : _lightCard;
    final textColor = isDark ? _darkText : _lightText;
    final subColor  = isDark ? Colors.white38 : const Color(0xFF9E8070);
    final accent    = isDark ? _darkAccent : _lightAccent;

    final score     = _score.toInt();
    final color     = moodColor(score);
    final cardColor = moodCardColor(score, isDark);
    final txtColor  = moodTextColor(score, isDark);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.existing != null ? 'Edit Entry' : 'New Entry',
          style: TextStyle(color: textColor, fontSize: 20, fontWeight: FontWeight.w800)),
        actions: [
          if (widget.existing != null)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: _delete,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Date picker
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
                  blurRadius: 8, offset: const Offset(0, 2))],
              ),
              child: Row(children: [
                Icon(Icons.calendar_today_outlined, color: accent, size: 20),
                const SizedBox(width: 12),
                Text(_fmtDate(_date),
                  style: TextStyle(color: textColor, fontWeight: FontWeight.w700, fontSize: 15)),
                const Spacer(),
                Icon(Icons.chevron_right, color: subColor),
              ]),
            ),
          ),

          const SizedBox(height: 24),

          // ── Emoji button row (primary selection) ──────────────
          Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: PixelEmoji(key: ValueKey(score), score: score, size: 80),
            ),
          ),
          const SizedBox(height: 14),

          // 5 emoji tap buttons
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05),
                blurRadius: 8, offset: const Offset(0, 2))],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(5, (i) {
                final btnScore = _indexToScore[i];
                final selected = moodIndex(score) == i;
                final btnColor = moodColor(btnScore);
                return GestureDetector(
                  onTap: () => setState(() => _score = btnScore.toDouble()),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: selected ? btnColor.withOpacity(0.2) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: selected
                          ? Border.all(color: btnColor, width: 2)
                          : Border.all(color: Colors.transparent, width: 2),
                    ),
                    child: Column(children: [
                      PixelEmoji(score: btnScore, size: 34),
                      const SizedBox(height: 4),
                      Text(moodNames[i],
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                          color: selected ? btnColor : subColor,
                        )),
                    ]),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 12),

          // Fine-tune slider (optional, kept for precise 1–10 range)
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: color,
              inactiveTrackColor: color.withOpacity(0.2),
              thumbColor: color,
              overlayColor: color.withOpacity(0.15),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: _score, min: 1, max: 10, divisions: 9,
              onChanged: (v) => setState(() => _score = v),
            ),
          ),
          Center(
            child: Text('Fine-tune: ${score}/10',
              style: TextStyle(color: subColor, fontSize: 11)),
          ),

          const SizedBox(height: 24),

          Text('Journal Note',
            style: TextStyle(color: textColor, fontWeight: FontWeight.w800, fontSize: 15)),
          const SizedBox(height: 10),

          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: color.withOpacity(0.4), width: 1.5),
              boxShadow: [BoxShadow(color: color.withOpacity(0.12),
                blurRadius: 10, offset: const Offset(0, 3))],
            ),
            child: TextField(
              controller: _ctrl,
              maxLines: 5,
              style: TextStyle(color: txtColor, fontSize: 14, height: 1.6),
              decoration: InputDecoration(
                hintText: 'How was your day?',
                hintStyle: TextStyle(color: txtColor.withOpacity(0.45), fontSize: 13),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ),

          const SizedBox(height: 32),

          SizedBox(
            width: double.infinity, height: 54,
            child: ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: Text(
                widget.existing != null ? 'Update Entry' : 'Save Entry',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.3),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  String _fmtDate(DateTime d) {
    const m = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    const w = ['Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'];
    return '${w[d.weekday - 1]}, ${d.day} ${m[d.month - 1]} ${d.year}';
  }
}