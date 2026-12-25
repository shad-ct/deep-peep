import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import '../models/question.dart';
import '../providers/game_provider.dart';
import '../providers/language_provider.dart';
import '../widgets/follow_me_button.dart';
import 'game_screen.dart';
import 'favorites_screen.dart';

class StartScreen extends ConsumerStatefulWidget {
  const StartScreen({super.key});

  @override
  ConsumerState<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends ConsumerState<StartScreen> {
  Set<Category> _selected = {};
  bool _showMoodSetup = false;

  @override
  Widget build(BuildContext context) {
    final ref = this.ref;
    final language = ref.watch(languageProvider);
    final isMl = language == AppLanguage.malayalam;
    final categories = Category.visibleCategories
        .where(
          (category) =>
              _selected.isEmpty ||
              category.sourceCategories.any(_selected.contains),
        )
        .toList();
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  // Left: logo
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Image.asset('lib/assets/deep.png', height: 40),
                  ),
                  // Center: Follow me button
                  const Center(child: FollowMeButton()),
                  // Right: icons
                  Align(
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.translate,
                            color: Colors.white70,
                            size: 20,
                          ),
                          onPressed: () =>
                              ref.read(languageProvider.notifier).toggle(),
                          tooltip: language == AppLanguage.malayalam
                              ? 'English'
                              : 'മലയാളം',
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.favorite,
                            color: Colors.white70,
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => const FavoritesScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const Gap(10),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      isMl
                          ? 'ഗ്രൂപ്പിന്റെ മൂഡ് തിരഞ്ഞെടുക്കൂ'
                          : 'Pick your group vibe',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        setState(() => _showMoodSetup = !_showMoodSetup),
                    icon: Icon(
                      _showMoodSetup ? Icons.tune : Icons.quiz_outlined,
                      size: 18,
                    ),
                    label: Text(
                      _showMoodSetup
                          ? (isMl ? 'മൂടുക' : 'Done')
                          : (isMl ? '5 ചോദ്യങ്ങൾ' : 'Quick setup'),
                    ),
                  ),
                ],
              ),
              if (_showMoodSetup)
                _MoodSetup(
                  language: language,
                  selected: _selected,
                  onChanged: (value) => setState(() => _selected = value),
                ),

              Expanded(
                child: ListView(
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: categories.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.2,
                          ),
                      itemBuilder: (context, index) {
                        final category = categories[index];
                        return Padding(
                          padding: EdgeInsets.zero,
                          child: _CategoryButton(
                            category: category,
                            language: language,
                            onTap: () async {
                              ref
                                  .read(currentCategoryProvider.notifier)
                                  .set(category);
                              await ref
                                  .read(gameSessionProvider.notifier)
                                  .init(category);
                              if (context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const GameScreen(),
                                  ),
                                );
                              }
                            },
                          ),
                        );
                      },
                    ),
                    Center(
                      child: TextButton(
                        onPressed: () => showDialog<void>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Privacy policy'),
                            content: const SingleChildScrollView(
                              child: Text(
                                'Deep Peep is an offline conversation game. '
                                'It does not require an account and does not run ads or analytics.\n\n'
                                'Favorites, hidden questions, and language choices are saved on your device. '
                                'The developer does not receive this information. '
                                'You can remove it by clearing app storage or uninstalling the app.\n\n'
                                'If you choose Share, your device sends the selected question to the app you choose. '
                                'That app handles the shared content under its own privacy policy. '
                                'The Follow me link opens GitHub in your browser.\n\n'
                                'Questions? Contact adeldevs87@gmail.com.',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Close'),
                              ),
                            ],
                          ),
                        ),
                        child: const Text('Privacy policy'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryButton extends StatelessWidget {
  final Category category;
  final VoidCallback onTap;
  final AppLanguage language;

  const _CategoryButton({
    required this.category,
    required this.onTap,
    required this.language,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF18181B), // Zinc 900
          border: Border.all(color: const Color(0xFF27272A)), // Zinc 800
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(category.emoji, style: const TextStyle(fontSize: 25)),
            const SizedBox(height: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'category_${category.name}',
                  child: Text(
                    category.getDisplayName(language),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontFamily: language == AppLanguage.malayalam
                          ? 'NotoSansMalayalam'
                          : 'Inter',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              category.getDescription(language),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[500],
                fontFamily: language == AppLanguage.malayalam
                    ? 'NotoSansMalayalam'
                    : 'Inter',
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn().slideX(begin: 0.1, end: 0);
  }
}

class _MoodSetup extends StatefulWidget {
  final AppLanguage language;
  final Set<Category> selected;
  final ValueChanged<Set<Category>> onChanged;
  const _MoodSetup({
    required this.language,
    required this.selected,
    required this.onChanged,
  });
  @override
  State<_MoodSetup> createState() => _MoodSetupState();
}

class _MoodSetupState extends State<_MoodSetup> {
  final Set<String> _answers = {};
  static const _prompts = [
    (
      '😄',
      'Light & funny',
      [
        Category.chaos,
        Category.imagination,
        Category.nostalgia,
        Category.frequency,
      ],
    ),
    (
      '🫶',
      'Warm & friendly',
      [Category.crew, Category.gratitude, Category.roots],
    ),
    (
      '🪞',
      'Deep & reflective',
      [Category.mirror, Category.blueprint, Category.voidVibe, Category.oracle],
    ),
    (
      '🤫',
      'Honest & personal',
      [Category.confession, Category.shadow, Category.taboo],
    ),
    (
      '⚡',
      'Debate & dilemmas',
      [Category.courtroom, Category.rift, Category.heist],
    ),
    (
      '💬',
      'Crushes & social life',
      [Category.spark, Category.algorithm, Category.glitch],
    ),
  ];
  @override
  Widget build(BuildContext context) {
    final ml = widget.language == AppLanguage.malayalam;
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF111113),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF27272A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ml
                ? 'ഏത് തരത്തിലുള്ള ചോദ്യങ്ങളാണ് വേണ്ടത്?'
                : 'What kind of questions feel right?',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _prompts.map((p) {
              final active = _answers.contains(p.$2);
              return FilterChip(
                avatar: Text(p.$1),
                label: Text(p.$2),
                selected: active,
                onSelected: (on) {
                  setState(() {
                    on ? _answers.add(p.$2) : _answers.remove(p.$2);
                  });
                  final categories = <Category>{};
                  for (final chosen in _prompts.where(
                    (e) => _answers.contains(e.$2),
                  )) {
                    categories.addAll(chosen.$3);
                  }
                  widget.onChanged(categories);
                },
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
