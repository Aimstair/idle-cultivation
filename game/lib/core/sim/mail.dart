// Mail (board F68, 14-UI-Tutorial §2.5): local system letters with gifts and an expiry. Welcome letter
// on the first run, quest leftovers at the daily / weekly reset, compensation and event gifts (sent by
// the app or, later, the server). "Unclaimed letters vanish with their gifts": an expired letter is
// dropped with its gifts; claimed letters stay greyed out for a while, then go.
part of '../sim.dart';

extension SimMail on Sim {
  /// Sends a letter from template [tpl] (content/quests.dart mailTemplates). [days] overrides the expiry.
  Letter sendMail(String tpl, {Map<String, double> gifts = const {}, String? title, String? body, int? days, int? sentMs}) {
    final now = sentMs ?? clock();
    final l = Letter(++q.mailSeq, tpl, Map.of(gifts),
        sentMs: now, expiresMs: now + (days ?? mailExpiryDays) * 86400000, title: title, body: body);
    q.mail.add(l);
    emit('mailReceived', {'id': l.id, 'tpl': tpl});
    return l;
  }

  /// Letters still in the box: open ones newest first, then the claimed ones (expired unclaimed letters vanish;
  /// claimed ones fade out after [mailKeepClaimedDays]).
  List<Letter> get inbox {
    _mailExpire();
    bool closed(Letter m) => m.claimed || (!m.hasGifts && m.read);
    final l = List.of(q.mail)
      ..sort((a, b) => closed(a) != closed(b) ? (closed(a) ? 1 : -1) : b.sentMs.compareTo(a.sentMs));
    return l;
  }

  void _mailExpire() {
    final now = clock();
    q.mail.removeWhere((m) => (!m.claimed && m.hasGifts && now >= m.expiresMs) ||
        (m.claimed && now - m.claimedMs >= mailKeepClaimedDays * 86400000) ||
        (!m.hasGifts && m.read && now >= m.expiresMs));
  }

  int get mailUnread => inbox.where((m) => !m.read).length;
  int get mailToClaim => inbox.where((m) => m.hasGifts && !m.claimed).length;

  void readMail(int id) {
    final m = q.mail.where((x) => x.id == id).firstOrNull;
    if (m != null && !m.read) {
      m.read = true;
      emit('mailRead', {'id': id});
    }
  }

  /// Claims a letter's gifts (false when expired, already claimed or giftless).
  QuestGrant claimMail(int id) {
    _mailExpire();
    final m = q.mail.where((x) => x.id == id).firstOrNull;
    if (m == null || m.claimed || !m.hasGifts) return QuestGrant.none;
    m.claimed = true;
    m.read = true;
    m.claimedMs = clock();
    final g = _grant(m.gifts, 'mail_${m.tpl}');
    emit('mailClaimed', {'id': id});
    return g;
  }

  QuestGrant claimAllMail() {
    final all = <String, double>{};
    final gear = <int>[];
    for (final m in inbox) {
      if (!m.hasGifts || m.claimed) continue;
      final g = claimMail(m.id);
      g.items.forEach((k, v) => all[k] = (all[k] ?? 0) + v);
      gear.addAll(g.gear);
    }
    return QuestGrant(all, gear);
  }
}
