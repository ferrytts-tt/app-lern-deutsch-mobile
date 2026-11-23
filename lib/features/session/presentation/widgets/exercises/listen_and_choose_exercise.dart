import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/widgets/custom_card.dart';
import '../../../../../core/widgets/duo_character_speaker.dart';
import '../../../../../domain/models/phrase.dart';
import '../../../../../domain/models/topic.dart';

/// Exercice de Niveau 1 : « Écouter et choisir » style Duolingo.
/// Audio joué avec personnage 3D, 3 cartes de choix tactiles épaisses avec numérotation,
/// retour haptique et validation fluide sans stress.
class ListenAndChooseExercise extends StatefulWidget {
  final Phrase targetPhrase;
  final List<String> choices;
  final bool isTtsPlaying;
  final VoidCallback onPlayAudio;
  final Function(String selectedChoice) onSelected;

  const ListenAndChooseExercise({
    super.key,
    required this.targetPhrase,
    required this.choices,
    required this.isTtsPlaying,
    required this.onPlayAudio,
    required this.onSelected,
  });

  @override
  State<ListenAndChooseExercise> createState() => _ListenAndChooseExerciseState();
}

class _ListenAndChooseExerciseState extends State<ListenAndChooseExercise> {
  String? _selectedChoice;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topic = TopicInfo.getById(widget.targetPhrase.topic);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Column(
        children: [
          CustomCard(
            padding: const EdgeInsets.all(22),
            borderRadius: 26,
            borderWidth: 1.8,
            child: Column(
              children: [
                // En-tête : Badge Thème & Mode
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: topic.themeColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(topic.icon, size: 16, color: topic.themeColor),
                          const SizedBox(width: 6),
                          Text(
                            topic.title,
                            style: TextStyle(
                              color: topic.themeColor,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF58CC02).withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFF58CC02).withValues(alpha: 0.35),
                          width: 1,
                        ),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.headphones_rounded, size: 14, color: Color(0xFF15803D)),
                          SizedBox(width: 4),
                          Text(
                            'Écoute & Choix',
                            style: TextStyle(
                              color: Color(0xFF15803D),
                              fontWeight: FontWeight.w900,
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Text(
                  'Écoute et choisis la bonne traduction :',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: isDark ? Colors.white70 : const Color(0xFF475569),
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 18),

                // Personnage animé parlant avec onde audio
                DuoCharacterSpeaker(
                  germanText: widget.targetPhrase.de,
                  audioOnly: true,
                  isPlaying: widget.isTtsPlaying,
                  onPlayAudio: widget.onPlayAudio,
                  characterHeight: 115,
                ),

                const SizedBox(height: 24),

                // 3 Cartes de choix tactiles 3D style Duolingo
                ...widget.choices.asMap().entries.map((entry) {
                  final index = entry.key;
                  final choice = entry.value;
                  final isSelected = _selectedChoice == choice;

                  final activeBg = isDark ? const Color(0xFF14301E) : const Color(0xFFD7FFB8);
                  final inactiveBg = isDark ? const Color(0xFF1E293B) : Colors.white;

                  final activeBorder = const Color(0xFF58CC02);
                  final inactiveBorder = isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

                  final activeShadow = const Color(0xFF46A302);
                  final inactiveShadow = isDark ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _selectedChoice = choice);
                        widget.onSelected(choice);
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 140),
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                        decoration: BoxDecoration(
                          color: isSelected ? activeBg : inactiveBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: isSelected ? activeBorder : inactiveBorder,
                            width: isSelected ? 2.2 : 1.6,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isSelected ? activeShadow : inactiveShadow,
                              offset: const Offset(0, 3.5),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Capsule indexée ( 1, 2, 3 )
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? const Color(0xFF58CC02)
                                    : (isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9)),
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: isSelected
                                        ? Colors.white
                                        : (isDark ? Colors.white70 : const Color(0xFF64748B)),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                choice,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w800,
                                  color: isSelected
                                      ? (isDark ? Colors.white : const Color(0xFF1E1B4B))
                                      : (isDark ? Colors.white : const Color(0xFF1F2937)),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
