import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/challenge.dart';
import '../models/user_challenge.dart';
import '../repositories/challenge_repository.dart';
import '../core/constants/firebase_constants.dart';
import 'auth_provider.dart';

final challengeRepositoryProvider = Provider<ChallengeRepository>((ref) {
  return ChallengeRepository();
});

final allGlobalChallengesStreamProvider = StreamProvider<List<Challenge>>((ref) {
  if (Firebase.apps.isEmpty) return Stream.value([]);
  final repo = ref.watch(challengeRepositoryProvider);
  return repo.streamAllChallenges();
});

final userChallengesStreamProvider = StreamProvider<List<UserChallenge>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  
  final repo = ref.watch(challengeRepositoryProvider);
  return repo.streamUserChallenges(user.uid);
});

final activeChallengesStreamProvider = Provider<List<Challenge>>((ref) {
  final globalChallenges = ref.watch(allGlobalChallengesStreamProvider).value ?? [];
  final userChallenges = ref.watch(userChallengesStreamProvider).value ?? [];

  return globalChallenges.map((gc) {
    // Check if user has joined this challenge
    final userCh = userChallenges.firstWhere(
      (uc) => uc.challengeId == gc.id,
      orElse: () => UserChallenge(challengeId: gc.id),
    );

    // Merge progress and status
    return gc.copyWith(
      progress: userCh.progress,
      isJoined: userChallenges.any((uc) => uc.challengeId == gc.id),
      isCompleted: userCh.isCompleted,
    );
  }).toList();
});

// ── Challenge progress auto-sync ─────────────────────────────────────────────

/// Syncs all active joined challenges for the current user against today's stats.
/// Called whenever today's step count updates.
Future<void> syncChallengeProgress({
  required String uid,
  required int todaySteps,
  required double todayDistanceKm,
  required int currentStreak,
}) async {
  final db = FirebaseFirestore.instance;

  // Load all global challenges
  final challengeSnap = await db.collection('challenges').get();
  if (challengeSnap.docs.isEmpty) return;

  // Load user's joined challenges
  final userChallengeSnap = await db
      .collection(FirebaseConstants.usersCollection)
      .doc(uid)
      .collection('user_challenges')
      .get();

  if (userChallengeSnap.docs.isEmpty) return;

  final batch = db.batch();
  bool batchHasUpdates = false;
  int totalNewXp = 0;
  int totalNewCoins = 0;

  for (final ucDoc in userChallengeSnap.docs) {
    final uc = UserChallenge.fromJson(ucDoc.data(), ucDoc.id);
    if (uc.isCompleted && uc.isClaimed) continue; // Already fully processed

    // Find the global challenge definition
    final gcDoc = challengeSnap.docs.where((d) => d.id == uc.challengeId).toList();
    if (gcDoc.isEmpty) continue;
    final gc = Challenge.fromJson(gcDoc.first.data(), gcDoc.first.id);

    // Compute current progress value based on challenge type (inferred from title/description)
    double progressValue = uc.progress;
    final title = gc.title.toLowerCase();
    final desc = gc.description.toLowerCase();

    if (title.contains('step') || desc.contains('step')) {
      progressValue = todaySteps.toDouble();
    } else if (title.contains('km') || title.contains('distance') || desc.contains('distance') || desc.contains('km')) {
      progressValue = todayDistanceKm;
    } else if (title.contains('streak') || desc.contains('streak') || desc.contains('consecutive')) {
      progressValue = currentStreak.toDouble();
    } else {
      // Default: assume steps
      progressValue = todaySteps.toDouble();
    }

    // Only update if progress actually changed
    if (progressValue == uc.progress && !(!uc.isCompleted && progressValue >= gc.target)) continue;

    final isNowCompleted = progressValue >= gc.target;
    final clampedProgress = progressValue.clamp(0.0, gc.target);

    final updatedUc = uc.copyWith(
      progress: clampedProgress,
      isCompleted: isNowCompleted,
      completedAt: isNowCompleted && !uc.isCompleted ? DateTime.now() : uc.completedAt,
    );

    final ucRef = db
        .collection(FirebaseConstants.usersCollection)
        .doc(uid)
        .collection('user_challenges')
        .doc(uc.challengeId);
    batch.update(ucRef, updatedUc.toJson());
    batchHasUpdates = true;

    // Grant rewards if just completed (not previously completed)
    if (isNowCompleted && !uc.isCompleted) {
      totalNewXp += gc.rewardXp;
      totalNewCoins += gc.rewardCoins;

      // Add reward history
      final historyRef = db
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .collection('reward_history')
          .doc();
      batch.set(historyRef, {
        'title': 'Challenge Completed: ${gc.title}',
        'type': 'challengeCompleted',
        'coinsEarned': gc.rewardCoins,
        'xpEarned': gc.rewardXp,
        'timestamp': Timestamp.now(),
      });

      // Add notification
      final notifRef = db
          .collection(FirebaseConstants.usersCollection)
          .doc(uid)
          .collection('notifications')
          .doc();
      batch.set(notifRef, {
        'title': '🏆 Challenge Completed!',
        'body': 'You completed "${gc.title}"! +${gc.rewardCoins} Coins, +${gc.rewardXp} XP',
        'type': 'success',
        'createdAt': Timestamp.now(),
        'isRead': false,
      });
    }
  }

  if (batchHasUpdates) {
    // Add XP and coins to profile if any challenges were completed
    if (totalNewXp > 0 || totalNewCoins > 0) {
      final profileRef = db
          .collection(FirebaseConstants.usersCollection)
          .doc(uid);
      batch.update(profileRef, {
        'xp': FieldValue.increment(totalNewXp),
        'coins': FieldValue.increment(totalNewCoins),
      });
    }
    await batch.commit();
  }
}
