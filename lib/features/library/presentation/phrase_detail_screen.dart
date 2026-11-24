import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/services/audio_recording_service.dart';
import '../../../core/services/tts_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_progress_bar.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../core/widgets/spoken_phrase_card.dart';
import '../../../data/database/app_database.dart';
import '../../../domain/engine/srs_engine.dart';
import '../../../domain/models/phrase.dart';
import '../../../domain/models/topic.dart';
import '../../../domain/models/user_phrase.dart';

/// Écran complet de détail d'une phrase allemande au design 3D Duolingo.
class PhraseDetailScreen extends StatefulWidget {
  final String phraseId;

  const PhraseDetailScreen({
    super.key,
    required this.phraseId,
  });

  @override
  State<PhraseDetailScreen> createState() => _PhraseDetailScreenState();
}

class _PhraseDetailScreenState extends State<PhraseDetailScreen> {
  final AppDatabase _database = AppDatabase.instance;
  final TtsService _tts = TtsService.instance;
  final AudioRecordingService _audio = AudioRecordingService.instance;

  bool _isLoading = true;
  Phrase? _phrase;
  UserPhrase? _userPhrase;
  List<Map<String, dynamic>> _attempts = [];
  List<Map<String, dynamic>> _examples = [];

  bool _isRecording = false;
  bool _isPlayingUserVoice = false;

  @override
  void initState() {
    super.initState();
    _loadPhraseData();
    _listenAudio();
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  void _listenAudio() {
    _audio.isRecordingNotifier.addListener(() {
      if (mounted) setState(() => _isRecording = _audio.isRecording);
    });
    _audio.isPlayingRecordingNotifier.addListener(() {
      if (mounted) setState(() => _isPlayingUserVoice = _audio.isPlayingRecording);
    });
  }

  Future<void> _loadPhraseData() async {
    setState(() => _isLoading = true);
    final phrase = await _database.getPhraseById(widget.phraseId);
    final allProgress = await _database.getAllUserPhrases();
    final attempts = await _database.getAttemptsForPhrase(widget.phraseId);
    final examples = await _database.getExamplesForPhrase(widget.phraseId);

    if (mounted) {
      setState(() {
        _phrase = phrase;
        _userPhrase = allProgress[widget.phraseId];
        _attempts = attempts;
        _examples = examples;
        _isLoading = false;
      });
    }
  }

  Future<void> _speak({bool slow = false, double? rate}) async {
    if (_phrase == null) return;
    await _tts.speak(_phrase!.de, phraseId: _phrase!.id, slow: slow, customRate: rate);
  }

  Future<void> _toggleShadowing() async {
    if (_phrase == null) return;
    HapticFeedback.mediumImpact();
    if (_isRecording) {
      final path = await _audio.stopRecording();
      if (path != null) {
        await _audio.playRecording(
          path: path,
          onDone: () async {
            await Future.delayed(const Duration(milliseconds: 300));
            await _speak(slow: false);
          },
        );
      }
    } else {
      await _tts.stop();
      await _audio.startRecording();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return Scaffold(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        body: const Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    if (_phrase == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Phrase introuvable.')),
      );
    }

    final phrase = _phrase!;
    final topic = TopicInfo.getById(phrase.topic);
    final userPhrase = _userPhrase;
    final level = userPhrase?.level ?? 0;

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
        appBar: AppBar(
          backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: topic.themeColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  topic.title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: topic.themeColor,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Détail',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1.0),
            child: Container(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
              height: 1.0,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          child: Column(
            children: [
              // 1. Grande carte principale de la phrase parlée
              SpokenPhraseCard(
                phrase: phrase,
                preferredTranslationLanguage: 'ar',
                initialShowTranslation: true,
                initialShowStandard: true,
                onPlayNormal: () => _speak(slow: false),
                onPlaySlow: () => _speak(slow: true),
                onTooEasy: () async {
                  HapticFeedback.lightImpact();
                  final messenger = ScaffoldMessenger.of(context);
                  final current = _userPhrase ?? UserPhrase(phraseId: phrase.id, dueAt: DateTime.now());
                  final updated = const SrsEngine().markAsTooEasy(current);
                  await _database.saveProgression(updated);
                  if (mounted) {
                    setState(() => _userPhrase = updated);
                    messenger.showSnackBar(
                      const SnackBar(
                        content: Text('Phrase marquée comme connue (Niveau 4, révision dans 7 jours) !'),
                        backgroundColor: AppColors.primary,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                },
              ),

              const SizedBox(height: 18),

              // 2. Studio de Shadowing 3D à la demande
              _buildShadowingStudio(isDark: isDark),

              const SizedBox(height: 18),

              // 3. Carte Niveau SRS & Maîtrise 3D
              _buildSrsMasteryCard(userPhrase: userPhrase, level: level, isDark: isDark),

              // 4. Exemples créés par le candidat
              if (_examples.isNotEmpty) ...[
                const SizedBox(height: 18),
                _buildExamplesCard(isDark: isDark),
              ],

              // 5. Historique des passages
              if (_attempts.isNotEmpty) ...[
                const SizedBox(height: 18),
                _buildAttemptsHistoryCard(isDark: isDark),
              ],

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  /// Studio 3D de Shadowing vocal interactif
  Widget _buildShadowingStudio({required bool isDark}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.35 : 0.25),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: isDark ? 0.2 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.record_voice_over_rounded, color: Color(0xFFF59E0B), size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shadowing à la demande',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      'Répète après Conrad & Katja et écoute ton rythme',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: isDark ? Colors.white60 : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          MicButton(
            isRecording: _isRecording,
            onPressed: _toggleShadowing,
            label: _isRecording
                ? 'Enregistrement en cours...'
                : (_isPlayingUserVoice ? 'Réécoute de ta voix...' : 'Appuie pour t’enregistrer'),
          ),
        ],
      ),
    );
  }

  /// Carte 3D de Maîtrise SRS
  Widget _buildSrsMasteryCard({
    required UserPhrase? userPhrase,
    required int level,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Maîtrise SRS',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  level >= 6 ? 'Maîtrisée ⭐' : 'Niveau $level / 6',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w900,
                    fontSize: 12.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AppProgressBar(
            value: (level / 6).clamp(0.05, 1.0),
            height: 10,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Icon(Icons.event_repeat_rounded, size: 18, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                _formatNextReview(userPhrase?.dueAt),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.check_circle_outline_rounded, size: 18, color: Color(0xFF10B981)),
              const SizedBox(width: 8),
              Text(
                '${userPhrase?.reps ?? 0} répétitions réussies · ${userPhrase?.lapses ?? 0} erreurs douces',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white60 : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Exemples créés
  Widget _buildExamplesCard({required bool isDark}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.edit_note_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: 8),
              Text(
                'Mes exemples créés (${_examples.length})',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w900,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._examples.map((ex) {
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1B2F22) : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '• ${ex['example_de'] ?? ''}',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  /// Historique des passages
  Widget _buildAttemptsHistoryCard({required bool isDark}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Historique des révisions',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w900,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          ..._attempts.map((att) {
            final success = (att['success'] as int) == 1;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 6.0),
              child: Row(
                children: [
                  Icon(
                    success ? Icons.check_circle_rounded : Icons.replay_rounded,
                    color: success ? AppColors.primary : AppColors.gentleError,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      att['exercise_type'] ?? 'Exercice',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white70 : const Color(0xFF334155),
                      ),
                    ),
                  ),
                  Text(
                    success ? 'Réussi' : 'À revoir',
                    style: TextStyle(
                      color: success ? AppColors.primary : AppColors.gentleError,
                      fontWeight: FontWeight.w900,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatNextReview(DateTime? dueAt) {
    if (dueAt == null) return 'Prochaine révision : non planifiée';
    final now = DateTime.now();
    if (dueAt.isBefore(now)) {
      return 'Disponible maintenant !';
    }
    final diffDays = dueAt.difference(now).inDays;
    if (diffDays == 0) {
      return 'Aujourd’hui';
    } else if (diffDays == 1) {
      return 'Demain';
    }
    return 'Dans $diffDays jours';
  }
}
