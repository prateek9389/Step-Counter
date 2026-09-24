import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../core/constants/firebase_constants.dart';
import '../models/user_profile.dart';
import '../models/leaderboard_user.dart';
import 'auth_provider.dart';

// ── Rank-change helpers ──────────────────────────────────────────────────────

/// Loads the saved leaderboard snapshot for [scope] (e.g. 'global').
Future<Map<String, int>> _loadSavedRanks(String scope) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString('leaderboard_ranks_$scope');
  if (raw == null) return {};
  try {
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((k, v) => MapEntry(k, v as int));
  } catch (_) {
    return {};
  }
}

/// Saves the current ranks to SharedPreferences.
Future<void> _saveRanks(String scope, Map<String, int> ranks) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('leaderboard_ranks_$scope', jsonEncode(ranks));
}

/// Converts a Firestore snapshot into a ranked LeaderboardUser list,
/// computing rank changes based on the previous snapshot persisted locally.
Future<List<LeaderboardUser>> _mapToLeaderboardWithChange(
    QuerySnapshot snapshot, String currentUid, String scope, {List<UserProfile>? extra}) async {
  var users = snapshot.docs
      .map((doc) => UserProfile.fromJson(doc.data() as Map<String, dynamic>, doc.id))
      .toList();

  // Merge any extra users (e.g. self for friends/city boards)
  if (extra != null) {
    for (final e in extra) {
      if (!users.any((u) => u.uid == e.uid)) {
        users.add(e);
      }
    }
  }

  users.sort((a, b) => b.xp.compareTo(a.xp));

  final savedRanks = await _loadSavedRanks(scope);
  final newRanks = <String, int>{};
  final result = <LeaderboardUser>[];

  for (int i = 0; i < users.length; i++) {
    final user = users[i];
    final rank = i + 1;
    newRanks[user.uid] = rank;
    final prevRank = savedRanks[user.uid];
    final rankChange = prevRank == null ? 0 : prevRank - rank; // positive = moved up

    result.add(LeaderboardUser(
      rank: rank,
      name: user.name.isEmpty ? 'Anonymous User' : user.name,
      xp: user.xp,
      avatarUrl: user.photoUrl,
      isCurrentUser: user.uid == currentUid,
      rankChange: rankChange,
    ));
  }

  // Persist the new ranks so we can compute changes on next load
  await _saveRanks(scope, newRanks);

  return result;
}

// ── Global leaderboard ───────────────────────────────────────────────────────

final leaderboardProvider = StreamProvider<List<LeaderboardUser>>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection(FirebaseConstants.usersCollection)
      .orderBy('xp', descending: true)
      .limit(50)
      .snapshots()
      .asyncMap((snap) => _mapToLeaderboardWithChange(snap, currentUser.uid, 'global'));
});

// ── Friends leaderboard ──────────────────────────────────────────────────────

final friendsLeaderboardProvider = StreamProvider<List<LeaderboardUser>>((ref) {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser == null) return Stream.value([]);

  return FirebaseFirestore.instance
      .collection(FirebaseConstants.usersCollection)
      .where('friends', arrayContains: currentUser.uid)
      .orderBy('xp', descending: true)
      .limit(50)
      .snapshots()
      .asyncMap((snap) async {
    // Always include the current user's own profile
    final selfDoc = await FirebaseFirestore.instance
        .collection(FirebaseConstants.usersCollection)
        .doc(currentUser.uid)
        .get();

    List<UserProfile> extra = [];
    if (selfDoc.exists && selfDoc.data() != null) {
      extra.add(UserProfile.fromJson(selfDoc.data()!, selfDoc.id));
    }

    return _mapToLeaderboardWithChange(snap, currentUser.uid, 'friends', extra: extra);
  });
});

// ── City leaderboard ─────────────────────────────────────────────────────────

final cityLeaderboardProvider = StreamProvider<List<LeaderboardUser>>((ref) async* {
  final currentUser = ref.watch(currentUserProvider);
  if (currentUser == null) {
    yield [];
    return;
  }

  final selfDoc = await FirebaseFirestore.instance
      .collection(FirebaseConstants.usersCollection)
      .doc(currentUser.uid)
      .get();

  final city = (selfDoc.data()?['city'] as String?) ?? '';

  if (city.isEmpty) {
    // No city set — show just the current user
    final profile = selfDoc.exists
        ? UserProfile.fromJson(selfDoc.data() as Map<String, dynamic>, selfDoc.id)
        : null;
    if (profile != null) {
      yield [
        LeaderboardUser(
          rank: 1,
          name: profile.name.isEmpty ? 'You' : profile.name,
          xp: profile.xp,
          avatarUrl: profile.photoUrl,
          isCurrentUser: true,
          rankChange: 0,
        ),
      ];
    } else {
      yield [];
    }
    return;
  }

  yield* FirebaseFirestore.instance
      .collection(FirebaseConstants.usersCollection)
      .where('city', isEqualTo: city)
      .orderBy('xp', descending: true)
      .limit(50)
      .snapshots()
      .asyncMap((snap) => _mapToLeaderboardWithChange(snap, currentUser.uid, 'city'));
});
