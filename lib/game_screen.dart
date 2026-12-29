import 'dart:math';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const cardInfo = {
  'bomb': ('💣', 'قنبلة القط'),
  'defuse': ('🛡️', 'فك قنبلة'),
  'nope': ('🚫', 'لأ'),
  'attack': ('⚔️', 'هجوم'),
  'skip': ('⏩', 'تخطي'),
  'shuffle': ('🔀', 'خلط'),
  'future': ('🔮', 'شوف المستقبل'),
  'favor': ('🙏', 'طلب'),
  'cat1': ('😺', 'قط برتقالي'),
  'cat2': ('😸', 'قط بطيخي'),
  'cat3': ('😹', 'قط قوس قزح'),
  'cat4': ('😻', 'قط بطاطس'),
  'cat5': ('🙀', 'قط ملتحي'),
};

class GameScreen extends StatelessWidget {
  final String roomId, uid, name;
  const GameScreen({super.key, required this.roomId, required this.uid, required this.name});

  DocumentReference get ref =>
      FirebaseFirestore.instance.collection('rooms').doc(roomId);

  List<String> aliveOrder(Map<String, dynamic> d) {
    final players = Map<String, dynamic>.from(d['players']);
    return List<String>.from(d['order'])
        .where((id) => (players[id] as Map)['alive'] == true).toList();
  }

  void advance(Map<String, dynamic> d, {int extraTurns = 1, bool forceNext = false}) {
    final alive = aliveOrder(d);
    if (alive.length == 1) {
      d['winner'] = alive.first;
      d['status'] = 'finished';
      d['log'] = '🏆 الفائز هو ${(d['players'][alive.first] as Map)['name']}';
      return;
    }
    int left = (d['turnsLeft'] ?? 1) as int;
    if (!forceNext && left > 1) {
      d['turnsLeft'] = left - 1;
      return;
    }
    final order = List<String>.from(d['order']);
    int i = order.indexOf(d['turn']);
    do { i = (i + 1) % order.length; }
    while ((d['players'][order[i]] as Map)['alive'] != true);
    d['turn'] = order[i];
    d['turnsLeft'] = extraTurns;
  }

  Future<void> transact(void Function(Map<String, dynamic>) fn) async {
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(ref);
      final d = Map<String, dynamic>.from(snap.data() as Map);
      d['players'] = Map<String, dynamic>.from(d['players']).map(
          (k, v) => MapEntry(k, Map<String, dynamic>.from(v as Map)));
      fn(d);
      tx.update(ref, d);
    });
  }

  List<String> handOf(Map<String, dynamic> d, String id) =>
      List<String>.from((d['players'][id] as Map)['hand'] ?? []);

  void setHand(Map<String, dynamic> d, String id, List<String> hand) {
    (d['players'][id] as Map)['hand'] = hand;
  }

  Future<String?> pickTarget(BuildContext context, Map<String, dynamic> d) async {
    final players = Map<String, dynamic>.from(d['players']);
    final targets = aliveOrder(d).where((id) => id != uid).toList();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('اختار لاعب'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final id in targets)
            ListTile(
              leading: const Text('🐱'),
              title: Text((players[id] as Map)['name'].toString()),
              subtitle: Text('${handOf(d, id).length} كارت'),
              onTap: () => Navigator.pop(context, id),
            ),
        ]),
      ),
    );
  }

  Future<void> playCard(BuildContext context, Map<String, dynamic> data, String card) async {
    if (data['turn'] != uid) return;
    if (card == 'defuse' || card == 'bomb') {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الكارت ده بيتلعب لوحده وقت القنبلة')));
      return;
    }
    if (card == 'nope') {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('كارت لأ بيتلعب لما حد يلعب كارت ضدك')));
      return;
    }

    String? target;
    if (card == 'favor' || card.startsWith('cat')) {
      if (card.startsWith('cat') &&
          handOf(data, uid).where((c) => c == card).length < 2) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('محتاج قطين زي بعض عشان تسرق كارت')));
        return;
      }
      target = await pickTarget(context, data);
      if (target == null) return;
    }

    if (card == 'future') {
      final deck = List<String>.from(data['deck']);
      final top = deck.reversed.take(3).toList();
      await transact((d) {
        final hand = handOf(d, uid)..remove(card);
        setHand(d, uid, hand);
        d['discard'] = [...List<String>.from(d['discard']), card];
        d['log'] = '$name شاف المستقبل 🔮';
      });
      if (!context.mounted) return;
      showDialog(context: context, builder: (_) => AlertDialog(
        title: const Text('أول 3 كروت جايين'),
        content: Text(top.map((c) => '${cardInfo[c]!.$1} ${cardInfo[c]!.$2}').join('\n')),
        actions: [TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('تمام'))],
      ));
      return;
    }

    await transact((d) {
      if (d['turn'] != uid) return;
      final hand = handOf(d, uid);
      if (card.startsWith('cat')) {
        hand.remove(card); hand.remove(card);
        d['discard'] = [...List<String>.from(d['discard']), card, card];
      } else {
        hand.remove(card);
        d['discard'] = [...List<String>.from(d['discard']), card];
      }
      setHand(d, uid, hand);

      switch (card) {
        case 'skip':
          d['log'] = '$name لعب تخطي ⏩';
          advance(d);
          break;
        case 'attack':
          d['log'] = '$name لعب هجوم ⚔️ اللي بعده هيلعب دورين';
          advance(d, extraTurns: 2, forceNext: true);
          break;
        case 'shuffle':
          final deck = List<String>.from(d['deck'])..shuffle();
          d['deck'] = deck;
          d['log'] = '$name خلط الكومة 🔀';
          break;
        case 'favor':
        default: // cat pair
          if (target != null) {
            final tHand = handOf(d, target);
            if (tHand.isNotEmpty) {
              final stolen = tHand.removeAt(Random().nextInt(tHand.length));
              setHand(d, target, tHand);
              setHand(d, uid, [...handOf(d, uid), stolen]);
            }
            final tName = (d['players'][target] as Map)['name'];
            d['log'] = card == 'favor'
                ? '$name طلب كارت من $tName 🙏'
                : '$name سرق كارت من $tName بجوز قطط 🐱';
          }
      }
    });
  }

  Future<void> drawCard(BuildContext context, Map<String, dynamic> data) async {
    if (data['turn'] != uid) return;
    final deck = List<String>.from(data['deck']);
    if (deck.isEmpty) return;

    if (deck.last == 'bomb' && handOf(data, uid).contains('defuse')) {
      final pos = await showDialog<int>(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text('💣 سحبت قنبلة القط!'),
          content: const Text('معاك فك قنبلة. هترجع القنبلة فين في الكومة؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, 0),
                child: const Text('على الوش')),
            TextButton(onPressed: () => Navigator.pop(context, 1),
                child: const Text('تاني كارت')),
            TextButton(onPressed: () => Navigator.pop(context, 2),
                child: const Text('في النص')),
            TextButton(onPressed: () => Navigator.pop(context, 3),
                child: const Text('في الآخر')),
            TextButton(onPressed: () => Navigator.pop(context, 4),
                child: const Text('عشوائي')),
          ],
        ),
      );
      await transact((d) {
        if (d['turn'] != uid) return;
        final dk = List<String>.from(d['deck']);
        dk.removeLast();
        final hand = handOf(d, uid)..remove('defuse');
        setHand(d, uid, hand);
        d['discard'] = [...List<String>.from(d['discard']), 'defuse'];
        int index;
        switch (pos) {
          case 0: index = dk.length; break;
          case 1: index = max(0, dk.length - 1); break;
          case 2: index = dk.length ~/ 2; break;
          case 3: index = 0; break;
          default: index = Random().nextInt(dk.length + 1);
        }
        dk.insert(index, 'bomb');
        d['deck'] = dk;
        d['log'] = '💣 $name سحب قنبلة القط وفكها ورجعها سراً!';
        advance(d);
      });
      return;
    }

    await transact((d) {
      if (d['turn'] != uid) return;
      final dk = List<String>.from(d['deck']);
      final card = dk.removeLast();
      d['deck'] = dk;
      if (card == 'bomb') {
        (d['players'][uid] as Map)['alive'] = false;
        setHand(d, uid, []);
        d['discard'] = [...List<String>.from(d['discard']), 'bomb'];
        d['log'] = '💥 $name انفجر وخرج من اللعبة!';
        advance(d, forceNext: true);
      } else {
        setHand(d, uid, [...handOf(d, uid), card]);
        d['log'] = '$name سحب كارت';
        advance(d);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7ED6DF),
      appBar: AppBar(title: Text('قنبلة القط - غرفة $roomId')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: ref.snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final d = snap.data!.data() as Map<String, dynamic>;
          final players = Map<String, dynamic>.from(d['players']);
          final order = List<String>.from(d['order']);
          final myHand = handOf(d, uid);
          final myTurn = d['turn'] == uid && d['status'] == 'playing';
          final deck = List<String>.from(d['deck'] ?? []);
          final discard = List<String>.from(d['discard'] ?? []);

          return Column(children: [
            SizedBox(
              height: 105,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final id in order)
                  Container(
                    width: 82, margin: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: d['turn'] == id ? Colors.orange : Colors.transparent,
                        width: 4),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text((players[id] as Map)['alive'] == true ? '🐱' : '💥',
                          style: const TextStyle(fontSize: 30)),
                      Text((players[id] as Map)['name'].toString(),
                          overflow: TextOverflow.ellipsis),
                      Text('🂠 ${handOf(d, id).length}'),
                    ]),
                  ),
              ]),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white,
                  borderRadius: BorderRadius.circular(16)),
              child: Text(d['log']?.toString() ?? '', textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            ),
            const Spacer(),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              GestureDetector(
                onTap: myTurn ? () => drawCard(context, d) : null,
                child: Container(
                  width: 105, height: 145,
                  decoration: BoxDecoration(color: const Color(0xFF2D3436),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: myTurn ? Colors.orange : Colors.white, width: 4)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('🐱💣', style: TextStyle(fontSize: 34)),
                    Text('${deck.length} كارت',
                        style: const TextStyle(color: Colors.white)),
                    if (myTurn) const Text('دوس اسحب',
                        style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
                  ]),
                ),
              ),
              const SizedBox(width: 20),
              Container(
                width: 105, height: 145,
                decoration: BoxDecoration(color: Colors.white70,
                    borderRadius: BorderRadius.circular(16)),
                child: Center(child: Text(
                  discard.isEmpty ? 'فاضي'
                      : '${cardInfo[discard.last]!.$1}\n${cardInfo[discard.last]!.$2}',
                  textAlign: TextAlign.center)),
              ),
            ]),
            const Spacer(),
            Text(myTurn ? 'دورك! العب كارت أو اسحب' : 'استنى دورك',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(
              height: 150,
              child: ListView(scrollDirection: Axis.horizontal, children: [
                for (final card in myHand)
                  GestureDetector(
                    onTap: myTurn ? () => playCard(context, d, card) : null,
                    child: Container(
                      width: 92, margin: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.black26)),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(cardInfo[card]!.$1, style: const TextStyle(fontSize: 42)),
                        Text(cardInfo[card]!.$2, textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ]),
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 12),
          ]);
        },
      ),
    );
  }
}