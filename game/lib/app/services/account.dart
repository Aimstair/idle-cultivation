// Account + cloud save (M1-PLAN §4): Supabase anonymous auth on first launch, optional Google link,
// one `saves` row per player (tool/supabase/001_cloud_save.sql, RLS = own row only), in-app account
// deletion (Play policy). Uploads go through `submit_save` (002_leaderboards.sql), which stores the save
// and checks its summary for the leaderboards (services/leaderboard.dart). Keys arrive through
// --dart-define-from-file=env/<flavor>.json (git-ignored); without them (web captures, tests, a build made without the file) everything here is a no-op and the
// game plays local-only exactly as before.
//
// Sync rules:
// - Local is the truth while playing. [queueUpload] after every local save, sent at most once a minute,
//   and right away when the app goes to the background ([flush]).
// - A cloud save only replaces local when the player chooses it: after signing in with a Google account
//   that already has a save ([linkGoogle] returns [LinkResult.existingSave] with its summary).

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'leaderboard.dart';
import 'telemetry.dart';

const _url = String.fromEnvironment('SUPABASE_URL');
const _key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
const _webClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');

enum LinkResult { linked, existingSave, cancelled, failed }

/// The cloud row's summary, for "load this save?" prompts.
class CloudSave {
  final String data;
  final int version, realm, level, rebirths;
  final double playSeconds;
  final DateTime updatedAt;
  const CloudSave(this.data, this.version, this.realm, this.level, this.rebirths, this.playSeconds, this.updatedAt);
  factory CloudSave.fromRow(Map<String, dynamic> r) => CloudSave(r['data'] as String, r['version'] as int, r['realm'] as int,
      r['level'] as int, r['rebirths'] as int, (r['play_seconds'] as num).toDouble(), DateTime.parse(r['updated_at'] as String));
}

/// What [queueUpload] sends with the save text (columns next to `data`).
class SaveMeta {
  final int version, realm, level, rebirths;
  final double playSeconds;
  /// The leaderboard summary ([lbSummary]): checked by the server before it reaches a board.
  final Map<String, Object?> summary;
  const SaveMeta({required this.version, required this.realm, required this.level, required this.rebirths, required this.playSeconds,
      this.summary = const {}});
}

class Account extends ChangeNotifier {
  static final Account i = Account._();
  Account._();

  bool _on = false;
  /// Supabase is configured and initialised (not on web / tests / builds without env keys).
  bool get enabled => _on;
  SupabaseClient get _db => Supabase.instance.client;
  User? get user => _on ? _db.auth.currentUser : null;
  bool get signedIn => user != null;
  bool get googleLinked => user?.identities?.any((x) => x.provider == 'google') ?? false;
  String? get email => googleLinked ? user?.email : null;

  /// Last successful upload (ms since epoch), 0 = never this session.
  int lastSyncMs = 0;
  bool syncError = false;

  static bool get configured => _url != '' && _key != '';

  Future<void> init() async {
    if (!configured || kIsWeb) return;
    try {
      await Supabase.initialize(url: _url, publishableKey: _key);
      _on = true;
      Leaderboards.i.backend = SupabaseLbBackend();
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'supabase init');
      return;
    }
    _db.auth.onAuthStateChange.listen((_) => notifyListeners());
    unawaited(ensureSignedIn());
  }

  /// A guest account on first launch; retried before each upload while offline.
  Future<bool> ensureSignedIn() async {
    if (!_on) return false;
    if (signedIn) return true;
    try {
      await _db.auth.signInAnonymously();
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('anonymous sign-in failed (offline?): $e');
      return false;
    }
  }

  // ---------------------------------------------------------------- upload
  String? _pending;
  SaveMeta? _pendingMeta;
  Timer? _timer;
  bool _sending = false;
  static const _every = Duration(seconds: 60);

  void queueUpload(String data, SaveMeta meta) {
    if (!_on) return;
    _pending = data;
    _pendingMeta = meta;
    _timer ??= Timer(_every, () {
      _timer = null;
      unawaited(flush());
    });
  }

  /// Sends the pending save now (app paused, before Google linking, before deletion).
  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    final data = _pending, m = _pendingMeta;
    if (!_on || data == null || m == null || _sending) return;
    if (!await ensureSignedIn()) return;
    _sending = true;
    try {
      await _upload(data, m);
      if (identical(_pending, data)) _pending = null;
      lastSyncMs = DateTime.now().millisecondsSinceEpoch;
      syncError = false;
    } catch (e, st) {
      syncError = true;
      Telemetry.nonFatal(e, st, 'cloud save upload');
    } finally {
      _sending = false;
      notifyListeners();
    }
  }

  /// `submit_save` stores the save and checks the summary for the boards; before 002_leaderboards.sql is
  /// applied (no such function: PGRST202) the save goes straight into the table as in M1.
  Future<void> _upload(String data, SaveMeta m) async {
    final summary = {
      'realm': m.realm, 'level': m.level, 'rebirths': m.rebirths, 'play': m.playSeconds, // the save's columns
      ...m.summary,
    };
    try {
      final res = await _db.rpc('submit_save',
          params: {'p_data': data, 'p_version': m.version, 'p_device': defaultTargetPlatform.name, 'p_summary': summary});
      Leaderboards.i.onSubmitted(res);
    } on PostgrestException catch (e) {
      if (e.code != 'PGRST202') rethrow;
      await _db.from('saves').upsert({
        'user_id': user!.id,
        'data': data,
        'version': m.version,
        'play_seconds': m.playSeconds,
        'realm': m.realm,
        'level': m.level,
        'rebirths': m.rebirths,
        'device': defaultTargetPlatform.name,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
      Leaderboards.i.onSubmitted({'status': 'unranked'});
    }
  }

  Future<CloudSave?> fetch() async {
    if (!_on || !signedIn) return null;
    final row = await _db.from('saves').select().eq('user_id', user!.id).maybeSingle();
    return row == null ? null : CloudSave.fromRow(row);
  }

  // ---------------------------------------------------------------- Google
  bool _gInit = false;

  Future<String?> _googleIdToken() async {
    if (_webClientId == '') return null;
    final gs = GoogleSignIn.instance;
    if (!_gInit) {
      await gs.initialize(serverClientId: _webClientId);
      _gInit = true;
    }
    final acc = await gs.authenticate();
    return acc.authentication.idToken;
  }

  /// Links the guest account to Google (progress kept). If that Google account already owns a game, the
  /// player is signed in to it instead and its save is returned for the "load it?" prompt
  /// ([LinkResult.existingSave], [existing]); this device's progress is uploaded nowhere in that case.
  CloudSave? existing;

  Future<LinkResult> linkGoogle() async {
    existing = null;
    if (!_on) return LinkResult.failed;
    String? token;
    try {
      token = await _googleIdToken();
    } on GoogleSignInException catch (e) {
      return e.code == GoogleSignInExceptionCode.canceled ? LinkResult.cancelled : LinkResult.failed;
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'google sign-in');
      return LinkResult.failed;
    }
    if (token == null) return LinkResult.failed;
    try {
      await flush();
      if (signedIn) {
        await _db.auth.linkIdentityWithIdToken(provider: OAuthProvider.google, idToken: token);
      } else {
        await _db.auth.signInWithIdToken(provider: OAuthProvider.google, idToken: token);
      }
      await _db.auth.refreshSession();
      notifyListeners();
      return LinkResult.linked;
    } on AuthException catch (e) {
      // that Google account already belongs to another player: switch to it
      if (e.code == 'identity_already_exists' || e.message.toLowerCase().contains('already')) {
        try {
          await _db.auth.signInWithIdToken(provider: OAuthProvider.google, idToken: token);
          unawaited(Leaderboards.i.clear()); // another player's boards from here on
          existing = await fetch();
          notifyListeners();
          return existing == null ? LinkResult.linked : LinkResult.existingSave;
        } catch (e2, st) {
          Telemetry.nonFatal(e2, st, 'google sign-in to existing account');
          return LinkResult.failed;
        }
      }
      Telemetry.nonFatal(e, StackTrace.current, 'google link');
      return LinkResult.failed;
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'google link');
      return LinkResult.failed;
    }
  }

  // ---------------------------------------------------------------- deletion
  /// Deletes the account and its cloud save (server function `delete_my_account`), then signs out. The
  /// caller wipes the local save. Returns false if the server could not be reached.
  Future<bool> deleteAccount() async {
    if (!_on) return true;
    _timer?.cancel();
    _timer = null;
    _pending = null;
    try {
      if (signedIn) await _db.rpc('delete_my_account');
      await _db.auth.signOut();
      try {
        if (_gInit) await GoogleSignIn.instance.signOut();
      } catch (_) {}
      lastSyncMs = 0;
      unawaited(Leaderboards.i.clear());
      notifyListeners();
      unawaited(ensureSignedIn()); // a fresh guest account for the fresh start
      return true;
    } catch (e, st) {
      Telemetry.nonFatal(e, st, 'delete account');
      return false;
    }
  }
}
