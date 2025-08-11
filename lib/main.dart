import 'dart:math';

import 'package:flutter/material.dart';

import 'models/hanja.dart';
import 'services/hanja_loader.dart';

void main() {
  runApp(const HanjaApp());
}

class HanjaApp extends StatelessWidget {
  const HanjaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '한자 7급 학습',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<HanjaEntry>> _future;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _future = HanjaLoader.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<HanjaEntry>>(
      future: _future,
      builder: (context, snapshot) {
        const title = '한자 7급 학습';
        if (snapshot.connectionState != ConnectionState.done) {
          return _Scaffold(
            title: title,
            body: const Center(child: CircularProgressIndicator()),
            tabIndex: _tabIndex,
            onTabChanged: (i) => setState(() => _tabIndex = i),
          );
        }
        if (snapshot.hasError) {
          return _Scaffold(
            title: title,
            body: Center(
              child: Text('데이터 로드 실패: ${snapshot.error}'),
            ),
            tabIndex: _tabIndex,
            onTabChanged: (i) => setState(() => _tabIndex = i),
          );
        }
        final data = snapshot.data ?? const <HanjaEntry>[];
        final body = _tabIndex == 0
            ? LearnScreen(entries: data)
            : QuizScreen(entries: data);
        return _Scaffold(
          title: title,
          body: body,
          tabIndex: _tabIndex,
          onTabChanged: (i) => setState(() => _tabIndex = i),
        );
      },
    );
  }
}

class _Scaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final int tabIndex;
  final ValueChanged<int> onTabChanged;

  const _Scaffold({
    required this.title,
    required this.body,
    required this.tabIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: SafeArea(child: body),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: tabIndex,
        onTap: onTabChanged,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: '학습'),
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: '퀴즈'),
        ],
      ),
    );
  }
}

class LearnScreen extends StatefulWidget {
  final List<HanjaEntry> entries;
  const LearnScreen({super.key, required this.entries});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen> {
  String _query = '';
  String _group = '전체';

  @override
  Widget build(BuildContext context) {
    final groups = <String>{'전체'}
      ..addAll(widget.entries.map((e) => e.group));
    final filtered = widget.entries.where((e) {
      final matchesGroup = _group == '전체' || e.group == _group;
      if (!matchesGroup) return false;
      if (_query.isEmpty) return true;
      final q = _query.trim();
      return e.char.contains(q) || e.reading.contains(q) || e.meaning.contains(q);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: '검색: 한자/음/훈',
              border: OutlineInputBorder(),
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: groups.map((g) {
              final selected = g == _group;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(g),
                  selected: selected,
                  onSelected: (_) => setState(() => _group = g),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.2,
            ),
            itemCount: filtered.length,
            itemBuilder: (context, i) => _HanjaCard(e: filtered[i]),
          ),
        ),
      ],
    );
  }
}

class _HanjaCard extends StatelessWidget {
  final HanjaEntry e;
  const _HanjaCard({required this.e});

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(e.char, style: const TextStyle(fontSize: 48)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _kv('음', e.reading),
                _kv('훈', e.meaning),
                _kv('분류', e.group),
              ],
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Text(
                    e.char,
                    style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                e.reading,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 16, color: Colors.indigo),
              ),
              const SizedBox(height: 2),
              Text(
                e.meaning,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('$k: ', style: const TextStyle(fontWeight: FontWeight.bold)),
            Flexible(child: Text(v)),
          ],
        ),
      );
}

class QuizScreen extends StatefulWidget {
  final List<HanjaEntry> entries;
  const QuizScreen({super.key, required this.entries});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const int totalQuestions = 10;
  late List<HanjaEntry> _pool;
  int _index = 0;
  int _score = 0;
  int? _selected;
  late List<String> _options;

  @override
  void initState() {
    super.initState();
    _pool = [...widget.entries]..shuffle();
    _pool = _pool.take(min(totalQuestions, _pool.length)).toList();
    _generateOptions();
  }

  void _generateOptions() {
    final rng = Random();
    final correct = _pool[_index];
    final meanings = <String>{correct.meaning};
    while (meanings.length < 4 && meanings.length < widget.entries.length) {
      meanings.add(widget.entries[rng.nextInt(widget.entries.length)].meaning);
    }
    _options = meanings.toList()..shuffle();
    _selected = null;
  }

  @override
  Widget build(BuildContext context) {
    if (_index >= _pool.length) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('점수: $_score / ${_pool.length}', style: const TextStyle(fontSize: 22)),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () {
                setState(() {
                  _index = 0;
                  _score = 0;
                  _pool = [...widget.entries]..shuffle();
                  _pool = _pool.take(min(totalQuestions, _pool.length)).toList();
                  _generateOptions();
                });
              },
              child: const Text('다시 풀기'),
            ),
          ],
        ),
      );
    }

    final current = _pool[_index];
    final correctIdx = _options.indexOf(current.meaning);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('문제 ${_index + 1} / ${_pool.length}'),
              Text('점수 $_score'),
            ],
          ),
          const SizedBox(height: 24),
          Text(current.char, style: const TextStyle(fontSize: 84, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('음: ${current.reading}', style: const TextStyle(color: Colors.indigo)),
          const SizedBox(height: 24),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: List.generate(_options.length, (i) {
                final selected = _selected == i;
                final isCorrect = i == correctIdx;
                Color? color;
                if (_selected != null) {
                  if (isCorrect) color = Colors.green.shade50;
                  if (selected && !isCorrect) color = Colors.red.shade50;
                }
                return Card(
                  color: color,
                  child: ListTile(
                    title: Text(_options[i]),
                    onTap: _selected == null
                        ? () {
                            setState(() {
                              _selected = i;
                              if (i == correctIdx) _score++;
                            });
                          }
                        : null,
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          SafeArea(
            top: false,
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: _selected == null
                        ? null
                        : () {
                            setState(() {
                              _index++;
                              if (_index < _pool.length) {
                                _generateOptions();
                              }
                            });
                          },
                    child: Text(_index + 1 >= _pool.length ? '결과 보기' : '다음'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
