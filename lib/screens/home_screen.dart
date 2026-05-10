import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/diary.dart';
import '../providers/theme_provider.dart';
import '../services/hive_service.dart';
import 'add_screen.dart';
import 'calendar_screen.dart';
import 'detail_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Diary> diaries = [];
  String query = '';

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void load() {
    diaries = HiveService.getAll();
    if (mounted) {
      setState(() {});
    }
  }

  List<Diary> get _filteredDiaries {
    final normalizedQuery = query.trim().toLowerCase();
    final filtered = diaries.where((diary) {
      if (normalizedQuery.isEmpty) {
        return true;
      }

      return diary.title.toLowerCase().contains(normalizedQuery) ||
          diary.text.toLowerCase().contains(normalizedQuery);
    }).toList();

    filtered.sort((a, b) {
      final firstDate =
          DateTime.tryParse(a.date) ?? DateTime.fromMillisecondsSinceEpoch(0);
      final secondDate =
          DateTime.tryParse(b.date) ?? DateTime.fromMillisecondsSinceEpoch(0);
      return secondDate.compareTo(firstDate);
    });

    return filtered;
  }

  Future<void> _openAddScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddScreen()),
    );
    if (mounted) {
      load();
    }
  }

  Future<void> _openCalendarScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CalendarScreen()),
    );
    if (mounted) {
      load();
    }
  }

  Future<void> _openStatsScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => StatsScreen()),
    );
    if (mounted) {
      load();
    }
  }

  Future<void> _openDiaryDetail(Diary diary) async {
    final originalIndex = diaries.indexOf(diary);
    if (originalIndex < 0) {
      return;
    }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(index: originalIndex, diary: diary),
      ),
    );
    if (mounted) {
      load();
    }
  }

  void _showThemePicker(_HomePalette palette) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final themeProvider = Provider.of<ThemeProvider>(
          context,
          listen: false,
        );

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          child: Container(
            decoration: BoxDecoration(
              color: palette.cardStrong,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: palette.border),
              boxShadow: [
                BoxShadow(
                  color: palette.shadow,
                  blurRadius: 30,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 46,
                        height: 4,
                        decoration: BoxDecoration(
                          color: palette.border,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Custom themes',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: palette.ink,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pilih suasana halaman yang paling cocok buat sesi nulis kamu.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: palette.muted,
                            height: 1.4,
                          ),
                    ),
                    const SizedBox(height: 18),
                    _ThemeOptionTile(
                      title: 'Classic Cream',
                      subtitle: 'Hangat, lembut, dan mirip lembar jurnal kertas.',
                      icon: Icons.auto_awesome_rounded,
                      color: const Color(0xFFB5893B),
                      onTap: () {
                        themeProvider.setLight();
                        Navigator.pop(sheetContext);
                      },
                    ),
                    const SizedBox(height: 10),
                    _ThemeOptionTile(
                      title: 'Midnight Calm',
                      subtitle: 'Kontras tinggi untuk membaca dan menulis di malam hari.',
                      icon: Icons.nights_stay_rounded,
                      color: const Color(0xFF3E8190),
                      onTap: () {
                        themeProvider.setDark();
                        Navigator.pop(sheetContext);
                      },
                    ),
                    const SizedBox(height: 10),
                    _ThemeOptionTile(
                      title: 'Soft Blush',
                      subtitle: 'Pastel cerah dengan nuansa playful seperti mood tracker.',
                      icon: Icons.favorite_rounded,
                      color: const Color(0xFFE57A9D),
                      onTap: () {
                        themeProvider.setCute();
                        Navigator.pop(sheetContext);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  int _entriesThisMonth() {
    final now = DateTime.now();
    return diaries.where((diary) {
      final date = DateTime.tryParse(diary.date);
      return date != null && date.year == now.year && date.month == now.month;
    }).length;
  }

  int _activeDays() {
    return diaries
        .map((diary) {
          final date = DateTime.tryParse(diary.date);
          return date == null ? '' : DateFormat('yyyy-MM-dd').format(date);
        })
        .where((value) => value.isNotEmpty)
        .toSet()
        .length;
  }

  int _photoEntries() {
    return diaries.where((diary) => (diary.image ?? '').isNotEmpty).length;
  }

  String _dominantMood() {
    if (diaries.isEmpty) {
      return 'Calm';
    }

    final moodCount = <String, int>{};

    for (final diary in diaries) {
      final mood = diary.mood.trim();
      if (mood.isEmpty) {
        continue;
      }
      moodCount[mood] = (moodCount[mood] ?? 0) + 1;
    }

    if (moodCount.isEmpty) {
      return 'Calm';
    }

    return moodCount.entries
        .reduce((first, second) => first.value >= second.value ? first : second)
        .key;
  }

  String _featuredHeadline(Diary? featuredDiary) {
    if (featuredDiary == null || featuredDiary.title.trim().isEmpty) {
      return 'Keep your story close, one gentle page at a time.';
    }

    return featuredDiary.title.trim();
  }

  String _featuredCopy(Diary? featuredDiary) {
    if (featuredDiary == null) {
      return 'A calm place to collect thoughts, memories, little wins, and the moments you do not want to forget.';
    }

    final text = featuredDiary.text.trim().isEmpty
        ? 'Open your latest page and keep writing from where you left off.'
        : featuredDiary.text;

    return _truncate(text, 150);
  }

  String _truncate(String text, int maxLength) {
    final normalized = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (normalized.length <= maxLength) {
      return normalized;
    }

    return '${normalized.substring(0, maxLength).trimRight()}...';
  }

  String _formatHeroDate(DateTime? date) {
    if (date == null) {
      return DateFormat('EEEE, d MMMM').format(DateTime.now());
    }
    return DateFormat('EEEE, d MMMM yyyy').format(date);
  }

  String _formatEntryDate(DateTime? date) {
    if (date == null) {
      return 'Unknown day';
    }
    return DateFormat('dd MMM yyyy').format(date);
  }

  String _formatEntryTime(DateTime? date) {
    if (date == null) {
      return 'Any time';
    }

    final hasExplicitTime = date.hour != 0 || date.minute != 0;
    return hasExplicitTime ? DateFormat('HH:mm').format(date) : 'All day';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = _HomePalette.fromTheme(theme);
    final filtered = _filteredDiaries;
    final featuredDiary = filtered.isNotEmpty ? filtered.first : null;
    final featuredDate =
        featuredDiary == null ? null : DateTime.tryParse(featuredDiary.date);

    return Scaffold(
      backgroundColor: palette.background,
      extendBody: true,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: SizedBox(
        width: 74,
        height: 74,
        child: FloatingActionButton(
          elevation: 0,
          backgroundColor: palette.accent,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          onPressed: _openAddScreen,
          child: const Icon(Icons.add_rounded, size: 36),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
          child: Container(
            height: 82,
            decoration: BoxDecoration(
              color: palette.cardStrong,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: palette.border),
              boxShadow: [
                BoxShadow(
                  color: palette.shadow,
                  blurRadius: 26,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: _BottomBarItem(
                    label: 'Diary',
                    icon: Icons.menu_book_rounded,
                    selected: true,
                    color: palette.accent,
                    onTap: () {},
                  ),
                ),
                Expanded(
                  child: _BottomBarItem(
                    label: 'Calendar',
                    icon: Icons.calendar_month_rounded,
                    color: palette.muted,
                    onTap: _openCalendarScreen,
                  ),
                ),
                const SizedBox(width: 74),
                Expanded(
                  child: _BottomBarItem(
                    label: 'Insights',
                    icon: Icons.insights_rounded,
                    color: palette.muted,
                    onTap: _openStatsScreen,
                  ),
                ),
                Expanded(
                  child: _BottomBarItem(
                    label: 'Themes',
                    icon: Icons.palette_outlined,
                    color: palette.muted,
                    onTap: () => _showThemePicker(palette),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: Stack(
        children: [
          _DecoratedBackdrop(palette: palette),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final contentWidth =
                    constraints.maxWidth > 820 ? 760.0 : constraints.maxWidth;
                final horizontalPadding =
                    constraints.maxWidth >= 720 ? 28.0 : 20.0;
                final availableWidth =
                    contentWidth - (horizontalPadding * 2);

                final statCardWidth = constraints.maxWidth < 420
                    ? availableWidth
                    : constraints.maxWidth < 720
                        ? (availableWidth - 12) / 2
                        : (availableWidth - 24) / 3;

                return Align(
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: contentWidth,
                    child: CustomScrollView(
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            horizontalPadding,
                            12,
                            horizontalPadding,
                            120,
                          ),
                          sliver: SliverList(
                            delegate: SliverChildListDelegate(
                              [
                                Container(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        palette.highlight,
                                        palette.cardStrong,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(34),
                                    border: Border.all(color: palette.border),
                                    boxShadow: [
                                      BoxShadow(
                                        color: palette.shadow,
                                        blurRadius: 30,
                                        offset: const Offset(0, 16),
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: LayoutBuilder(
                                      builder: (context, heroConstraints) {
                                        final showPreview =
                                            heroConstraints.maxWidth > 560 &&
                                                featuredDiary != null &&
                                                (featuredDiary.image ?? '')
                                                    .isNotEmpty;

                                        final heroText = Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        'Diary',
                                                        style: TextStyle(
                                                          fontSize: 38,
                                                          height: 1,
                                                          color: palette.ink,
                                                          fontFamily: 'serif',
                                                          fontStyle:
                                                              FontStyle.italic,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Text(
                                                        _formatHeroDate(
                                                          featuredDate,
                                                        ),
                                                        style: theme.textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                          color: palette.muted,
                                                          letterSpacing: 0.2,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 10,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: palette.glass,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      18,
                                                    ),
                                                    border: Border.all(
                                                      color: palette.border,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        Icons.auto_awesome,
                                                        size: 18,
                                                        color: palette.accent,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        'Custom mood',
                                                        style: theme.textTheme
                                                            .labelLarge
                                                            ?.copyWith(
                                                          color: palette.ink,
                                                          fontWeight:
                                                              FontWeight.w600,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 22),
                                            Text(
                                              _featuredHeadline(featuredDiary),
                                              style: theme
                                                      .textTheme.headlineSmall
                                                      ?.copyWith(
                                                    color: palette.ink,
                                                    fontWeight: FontWeight.w800,
                                                    height: 1.2,
                                                  ) ??
                                                  TextStyle(
                                                    fontSize: 28,
                                                    color: palette.ink,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              _featuredCopy(featuredDiary),
                                              style: theme.textTheme.bodyLarge
                                                      ?.copyWith(
                                                    color: palette.muted,
                                                    height: 1.65,
                                                  ) ??
                                                  TextStyle(
                                                    fontSize: 16,
                                                    color: palette.muted,
                                                  ),
                                            ),
                                            const SizedBox(height: 18),
                                            Wrap(
                                              spacing: 10,
                                              runSpacing: 10,
                                              children: [
                                                _InfoPill(
                                                  icon: Icons.menu_book_rounded,
                                                  label:
                                                      '${diaries.length} pages',
                                                  palette: palette,
                                                ),
                                                _InfoPill(
                                                  icon: Icons.event_note_rounded,
                                                  label:
                                                      '${_entriesThisMonth()} this month',
                                                  palette: palette,
                                                ),
                                                _InfoPill(
                                                  icon: Icons
                                                      .sentiment_satisfied_alt_rounded,
                                                  label:
                                                      'Top mood: ${_dominantMood()}',
                                                  palette: palette,
                                                ),
                                              ],
                                            ),
                                          ],
                                        );

                                        if (!showPreview) {
                                          return heroText;
                                        }

                                        return Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(child: heroText),
                                            const SizedBox(width: 18),
                                            SizedBox(
                                              width: 150,
                                              height: 220,
                                              child: _ImagePreview(
                                                imagePath:
                                                    featuredDiary!.image!,
                                                palette: palette,
                                                compact: true,
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    18,
                                    18,
                                    18,
                                    12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.card,
                                    borderRadius: BorderRadius.circular(28),
                                    border: Border.all(color: palette.border),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Find your pages',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          color: palette.ink,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Cari judul atau isi diary dengan cepat.',
                                        style:
                                            theme.textTheme.bodyMedium?.copyWith(
                                          color: palette.muted,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Container(
                                        decoration: BoxDecoration(
                                          color: palette.highlight,
                                          borderRadius:
                                              BorderRadius.circular(22),
                                          border:
                                              Border.all(color: palette.border),
                                        ),
                                        child: TextField(
                                          controller: _searchController,
                                          onChanged: (value) {
                                            setState(() => query = value);
                                          },
                                          decoration: InputDecoration(
                                            hintText: 'Search diary...',
                                            prefixIcon: Icon(
                                              Icons.search_rounded,
                                              color: palette.accent,
                                            ),
                                            suffixIcon: query.isEmpty
                                                ? Icon(
                                                    Icons.tune_rounded,
                                                    color: palette.muted,
                                                  )
                                                : IconButton(
                                                    onPressed: () {
                                                      _searchController.clear();
                                                      setState(() {
                                                        query = '';
                                                      });
                                                    },
                                                    icon: Icon(
                                                      Icons.close_rounded,
                                                      color: palette.muted,
                                                    ),
                                                  ),
                                            border: InputBorder.none,
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                              horizontal: 18,
                                              vertical: 18,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        '${filtered.length} note${filtered.length == 1 ? '' : 's'} shown',
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                          color: palette.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 12,
                                  children: [
                                    SizedBox(
                                      width: statCardWidth,
                                      child: _StatCard(
                                        icon: Icons.edit_note_rounded,
                                        title: 'This month',
                                        value: '${_entriesThisMonth()}',
                                        caption: 'Halaman baru yang kamu tulis.',
                                        palette: palette,
                                      ),
                                    ),
                                    SizedBox(
                                      width: statCardWidth,
                                      child: _StatCard(
                                        icon: Icons.local_fire_department_rounded,
                                        title: 'Active days',
                                        value: '${_activeDays()}',
                                        caption:
                                            'Hari yang sudah punya jejak cerita.',
                                        palette: palette,
                                      ),
                                    ),
                                    SizedBox(
                                      width: statCardWidth,
                                      child: _StatCard(
                                        icon: Icons.photo_library_rounded,
                                        title: 'Photo notes',
                                        value: '${_photoEntries()}',
                                        caption:
                                            'Entry dengan gambar tersimpan.',
                                        palette: palette,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Recent entries',
                                            style: theme.textTheme.titleLarge
                                                ?.copyWith(
                                              color: palette.ink,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            query.isEmpty
                                                ? 'Semua momen terbaru tersusun rapi di sini.'
                                                : 'Hasil pencarian untuk "${query.trim()}".',
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                              color: palette.muted,
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.glass,
                                        borderRadius:
                                            BorderRadius.circular(18),
                                        border:
                                            Border.all(color: palette.border),
                                      ),
                                      child: Text(
                                        '${filtered.length}',
                                        style: theme.textTheme.titleMedium
                                            ?.copyWith(
                                          color: palette.ink,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                if (filtered.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(24),
                                    decoration: BoxDecoration(
                                      color: palette.card,
                                      borderRadius: BorderRadius.circular(30),
                                      border:
                                          Border.all(color: palette.border),
                                    ),
                                    child: Column(
                                      children: [
                                        Container(
                                          width: 68,
                                          height: 68,
                                          decoration: BoxDecoration(
                                            color: palette.highlight,
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: palette.border,
                                            ),
                                          ),
                                          child: Icon(
                                            query.isEmpty
                                                ? Icons.auto_stories_rounded
                                                : Icons.search_off_rounded,
                                            size: 32,
                                            color: palette.accent,
                                          ),
                                        ),
                                        const SizedBox(height: 16),
                                        Text(
                                          query.isEmpty
                                              ? 'Belum ada diary yang tersimpan'
                                              : 'Entry tidak ditemukan',
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.titleMedium
                                              ?.copyWith(
                                            color: palette.ink,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          query.isEmpty
                                              ? 'Mulai tulis halaman pertamamu dan bangun arsip kenangan yang cantik.'
                                              : 'Coba kata kunci lain atau hapus pencarian untuk melihat semua entry.',
                                          textAlign: TextAlign.center,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                            color: palette.muted,
                                            height: 1.55,
                                          ),
                                        ),
                                        const SizedBox(height: 18),
                                        Wrap(
                                          spacing: 12,
                                          runSpacing: 12,
                                          alignment: WrapAlignment.center,
                                          children: [
                                            if (query.isNotEmpty)
                                              OutlinedButton.icon(
                                                onPressed: () {
                                                  _searchController.clear();
                                                  setState(() {
                                                    query = '';
                                                  });
                                                },
                                                icon: const Icon(
                                                  Icons.restart_alt_rounded,
                                                ),
                                                label:
                                                    const Text('Reset search'),
                                              ),
                                            ElevatedButton.icon(
                                              onPressed: _openAddScreen,
                                              icon: const Icon(
                                                Icons.edit_note_rounded,
                                              ),
                                              label:
                                                  const Text('Write a page'),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  )
                                else
                                  ..._buildDiarySectionWidgets(
                                    filtered,
                                    palette,
                                    theme,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildDiarySectionWidgets(
    List<Diary> filtered,
    _HomePalette palette,
    ThemeData theme,
  ) {
    final widgets = <Widget>[];
    String? currentYear;

    for (var i = 0; i < filtered.length; i++) {
      final diary = filtered[i];
      final date = DateTime.tryParse(diary.date);
      final year = date == null ? 'Unknown year' : DateFormat('yyyy').format(date);

      if (year != currentYear) {
        currentYear = year;
        widgets.add(
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 10, bottom: 12),
            child: Text(
              year,
              style: theme.textTheme.titleMedium?.copyWith(
                color: palette.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        );
      }

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: TweenAnimationBuilder<double>(
            duration: Duration(milliseconds: 260 + (i * 45)),
            tween: Tween(begin: 0, end: 1),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 24 * (1 - value)),
                  child: child,
                ),
              );
            },
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: () => _openDiaryDetail(diary),
                child: Ink(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: palette.card,
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: palette.border),
                    boxShadow: [
                      BoxShadow(
                        color: palette.shadow.withOpacity(0.55),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 76,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: palette.highlight,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: palette.border),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  date == null
                                      ? '--'
                                      : DateFormat('dd').format(date),
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: palette.ink,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  date == null
                                      ? 'Date'
                                      : DateFormat('MMM').format(date),
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: palette.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _formatEntryDate(date),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: palette.muted,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  diary.title.trim().isEmpty
                                      ? 'Untitled page'
                                      : diary.title.trim(),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    color: palette.ink,
                                    fontWeight: FontWeight.w800,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (diary.mood.trim().isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: palette.glass,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: palette.border),
                              ),
                              child: Text(
                                diary.mood,
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        diary.text.trim().isEmpty
                            ? 'Open this page to keep writing and turn it into a fuller memory.'
                            : _truncate(diary.text, 180),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: palette.muted,
                          height: 1.6,
                        ),
                      ),
                      if ((diary.image ?? '').isNotEmpty) ...[
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 164,
                          width: double.infinity,
                          child: _ImagePreview(
                            imagePath: diary.image!,
                            palette: palette,
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _MetaChip(
                            icon: Icons.schedule_rounded,
                            label: _formatEntryTime(date),
                            palette: palette,
                          ),
                          _MetaChip(
                            icon: Icons.open_in_new_rounded,
                            label: 'Open page',
                            palette: palette,
                          ),
                          if ((diary.image ?? '').isNotEmpty)
                            _MetaChip(
                              icon: Icons.photo_rounded,
                              label: 'Photo attached',
                              palette: palette,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return widgets;
  }
}

class _DecoratedBackdrop extends StatelessWidget {
  const _DecoratedBackdrop({required this.palette});

  final _HomePalette palette;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  palette.backgroundSoft,
                  palette.background,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: const SizedBox.expand(),
          ),
          Positioned(
            top: -70,
            right: -50,
            child: _GlowOrb(color: palette.glowTop, size: 220),
          ),
          Positioned(
            left: -70,
            bottom: 120,
            child: _GlowOrb(color: palette.glowBottom, size: 250),
          ),
          Positioned(
            top: 240,
            right: 18,
            child: _GlowOrb(color: palette.glowAccent, size: 110),
          ),
        ],
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withOpacity(0),
          ],
        ),
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  const _BottomBarItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.selected = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.label,
    required this.palette,
  });

  final IconData icon;
  final String label;
  final _HomePalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: palette.glass,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: palette.accent),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.caption,
    required this.palette,
  });

  final IconData icon;
  final String title;
  final String value;
  final String caption;
  final _HomePalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: palette.highlight,
              shape: BoxShape.circle,
              border: Border.all(color: palette.border),
            ),
            child: Icon(icon, color: palette.accent),
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            caption,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: palette.muted,
                  height: 1.45,
                ),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.palette,
  });

  final IconData icon;
  final String label;
  final _HomePalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: palette.highlight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: palette.accent),
          const SizedBox(width: 8),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: palette.ink,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({
    required this.imagePath,
    required this.palette,
    this.compact = false,
  });

  final String imagePath;
  final _HomePalette palette;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(compact ? 24 : 22),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: palette.border),
          borderRadius: BorderRadius.circular(compact ? 24 : 22),
        ),
        child: Image.file(
          File(imagePath),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: palette.highlight,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.broken_image_outlined,
                    color: palette.accent,
                    size: compact ? 28 : 34,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Image unavailable',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: palette.muted,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface.withOpacity(0.55),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: Theme.of(context).dividerColor.withOpacity(0.35),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.16),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.color
                              ?.withOpacity(0.72),
                          height: 1.45,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              Icons.arrow_forward_ios_rounded,
              size: 18,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}

class _HomePalette {
  const _HomePalette({
    required this.background,
    required this.backgroundSoft,
    required this.card,
    required this.cardStrong,
    required this.highlight,
    required this.glass,
    required this.accent,
    required this.ink,
    required this.muted,
    required this.border,
    required this.shadow,
    required this.glowTop,
    required this.glowBottom,
    required this.glowAccent,
  });

  final Color background;
  final Color backgroundSoft;
  final Color card;
  final Color cardStrong;
  final Color highlight;
  final Color glass;
  final Color accent;
  final Color ink;
  final Color muted;
  final Color border;
  final Color shadow;
  final Color glowTop;
  final Color glowBottom;
  final Color glowAccent;

  factory _HomePalette.fromTheme(ThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;

    if (isDark) {
      return _HomePalette(
        background: const Color(0xFF10232C),
        backgroundSoft: const Color(0xFF173540),
        card: const Color(0xE6223943),
        cardStrong: const Color(0xF1263F49),
        highlight: const Color(0xFF1A313A),
        glass: const Color(0xCC31525F),
        accent: const Color(0xFF58C7E8),
        ink: const Color(0xFFF2F7F8),
        muted: const Color(0xFFB5CCD4),
        border: const Color(0xFF2F5664),
        shadow: const Color(0x6610222C),
        glowTop: const Color(0x3358C7E8),
        glowBottom: const Color(0x3343E0A7),
        glowAccent: const Color(0x2258C7E8),
      );
    }

    final primary = theme.colorScheme.primary;

    return _HomePalette(
      background: const Color(0xFFF7EFD8),
      backgroundSoft: const Color(0xFFFDF7EA),
      card: Colors.white.withOpacity(0.82),
      cardStrong: const Color(0xFFFDF8ED),
      highlight: const Color(0xFFFFFBF3),
      glass: const Color(0xE8FFF7E0),
      accent: primary,
      ink: const Color(0xFF2E2516),
      muted: const Color(0xFF71664C),
      border: const Color(0xFFF0E2BC),
      shadow: const Color(0x332E2516),
      glowTop: primary.withOpacity(0.16),
      glowBottom: const Color(0x26E9C46A),
      glowAccent: const Color(0x22DDB36A),
    );
  }
}
