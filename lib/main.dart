import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'game_screen.dart';

const adminPassword = '01100536612';
const cashNumber = '01100536612';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'قنبلة القط',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepOrange),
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
  final nameCtrl = TextEditingController();
  final codeCtrl = TextEditingController();
  String? uid;
  bool busy = false;

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user != null && !user.isAnonymous) {
        uid = user.uid;
        await ensureUserDoc(user);
        if (nameCtrl.text.isEmpty && user.displayName != null) {
          nameCtrl.text = user.displayName!;
        }
      } else {
        uid = null;
      }
      if (mounted) setState(() {});
    });
  }

  Future<void> ensureUserDoc(User user) async {
    final ref = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final snap = await ref.get();
    if (!snap.exists) {
      await ref.set({'name': user.displayName ?? 'لاعب', 'email': user.email ?? '',
        'coins': 100, 'gifts': {}, 'createdAt': FieldValue.serverTimestamp()});
    }
  }

  Future<String?> signInGoogle() async {
    try {
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final cred = await FirebaseAuth.instance.signInWithCredential(credential);
      uid = cred.user!.uid;
      await ensureUserDoc(cred.user!);
      if (nameCtrl.text.isEmpty && cred.user!.displayName != null) {
        nameCtrl.text = cred.user!.displayName!;
      }
      if (mounted) setState(() {});
      showMsg('دخلت بحساب جوجل ✅');
      return uid;
    } catch (e) {
      showMsg('حصلت مشكلة في دخول جوجل: $e');
      return null;
    }
  }

  Future<String?> requireLogin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && !user.isAnonymous) {
      uid = user.uid;
      await ensureUserDoc(user);
      return uid;
    }
    showMsg('سجل دخول بجوجل الأول');
    return signInGoogle();
  }

  String get name => nameCtrl.text.trim();
  String get playerCode => uid == null ? '' : uid!.substring(0, 6).toUpperCase();

  bool checkName() {
    if (name.isEmpty) { showMsg('اكتب اسمك الأول'); return false; }
    return true;
  }

  Future<Map<String, dynamic>> myGifts(String id) async {
    final snap = await FirebaseFirestore.instance.collection('users').doc(id).get();
    return Map<String, dynamic>.from(snap.data()?['gifts'] ?? {});
  }

  Future<void> saveName(String id) async {
    await FirebaseFirestore.instance.collection('users').doc(id).update({'name': name});
  }

  Future<void> createRoom() async {
    if (!checkName()) return;
    setState(() => busy = true);
    try {
      final id = await requireLogin();
      if (id == null) return;
      await saveName(id);
      final gifts = await myGifts(id);
      String code;
      while (true) {
        code = (1000 + Random().nextInt(9000)).toString();
        final exists = await FirebaseFirestore.instance
            .collection('rooms').doc(code).get();
        if (!exists.exists) break;
      }
      await FirebaseFirestore.instance.collection('rooms').doc(code).set({
        'host': id,
        'status': 'waiting',
        'createdAt': FieldValue.serverTimestamp(),
        'players': {id: {'name': name, 'alive': true, 'hand': <String>[], 'gifts': gifts}},
        'order': [id],
        'deck': <String>[],
        'discard': <String>[],
        'turn': id,
        'turnsLeft': 1,
        'log': 'الغرفة اتعملت، ابعت الرمز لصحابك',
        'winner': '',
      });
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => LobbyScreen(roomId: code, uid: id, name: name)));
    } catch (e) {
      showMsg('حصلت مشكلة: $e');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> joinRoom() async {
    if (!checkName()) return;
    final code = codeCtrl.text.trim();
    if (code.length != 4) { showMsg('اكتب رمز الغرفة 4 أرقام'); return; }
    setState(() => busy = true);
    try {
      final id = await requireLogin();
      if (id == null) return;
      await saveName(id);
      final gifts = await myGifts(id);
      final ref = FirebaseFirestore.instance.collection('rooms').doc(code);
      final snap = await ref.get();
      if (!snap.exists) { showMsg('الغرفة دي مش موجودة'); }
      else {
        final data = snap.data()!;
        final players = Map<String, dynamic>.from(data['players'] ?? {});
        if (players.length >= 6 && !players.containsKey(id)) {
          showMsg('الغرفة مليانة، آخرها 6 لاعبين');
        } else {
          players[id] = {'name': name, 'alive': true, 'hand': <String>[], 'gifts': gifts};
          final order = List<String>.from(data['order'] ?? []);
          if (!order.contains(id)) order.add(id);
          await ref.update({'players': players, 'order': order});
          if (!mounted) return;
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => LobbyScreen(roomId: code, uid: id, name: name)));
        }
      }
    } catch (e) { showMsg('حصلت مشكلة: $e'); }
    finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void showMsg(String m) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  void buyCoins() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('🪙 شراء كوينز'),
        content: Text(
          'حوّل على رقم الكاش ده:\n\n$cashNumber\n\n'
          '100 كوين = 10 جنيه\n'
          '550 كوين = 50 جنيه\n'
          '1200 كوين = 100 جنيه\n\n'
          'بعد التحويل ابعت سكرين شوت للأدمن مع كودك: $playerCode'),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: cashNumber));
              showMsg('الرقم اتنسخ');
            },
            child: const Text('انسخ الرقم')),
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('تمام')),
        ],
      ),
    );
  }

  Future<void> openAdmin() async {
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('دخول الأدمن'),
        content: TextField(controller: ctrl, obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'كلمة السر')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(context, ctrl.text.trim() == adminPassword),
            child: const Text('دخول')),
        ],
      ),
    );
    if (ok == false) { showMsg('كلمة السر غلط'); return; }
    if (ok != true || !mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminScreen()));
  }

  String giftsText(Map<String, dynamic> gifts) {
    const icons = {'rose': '🌹', 'heart': '❤️', 'fish': '🐟',
      'crown': '👑', 'goldbomb': '💣'};
    return gifts.entries
        .where((e) => (e.value as num) > 0)
        .map((e) => '${icons[e.key] ?? '🎁'}x${e.value}')
        .join('  ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF7ED6DF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const SizedBox(height: 20),
            Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
              FilledButton(onPressed: buyCoins, child: const Text('اشتري كوينز')),
              if (uid != null)
                FilledButton(
                  onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => GiftShopScreen(uid: uid!))),
                  child: const Text('🎁 الهدايا')),
              FilledButton(
                onPressed: uid == null ? signInGoogle : null,
                child: Text(uid == null ? '👤 دخول بجوجل' : '✅ داخل بجوجل')),
            ]),
            if (uid != null)
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
                builder: (context, snap) {
                  final data = snap.data?.data() as Map<String, dynamic>? ?? {};
                  final coins = data['coins'] ?? 0;
                  final gifts = Map<String, dynamic>.from(data['gifts'] ?? {});
                  return Column(children: [
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Text('🪙 $coins', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: playerCode));
                        showMsg('كودك اتنسخ');
                      },
                      child: Text('كودك: $playerCode',
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    if (giftsText(gifts).isNotEmpty)
                      Text(giftsText(gifts), style: const TextStyle(fontSize: 20)),
                  ]);
                },
              ),
            const SizedBox(height: 10),
            const Text('💣🐱', style: TextStyle(fontSize: 80)),
            const Text('قنبلة القط', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
            const SizedBox(height: 30),
            TextField(controller: nameCtrl, textAlign: TextAlign.center,
              decoration: const InputDecoration(hintText: 'اسمك', filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))))),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity, height: 55,
              child: FilledButton(onPressed: busy ? null : createRoom,
                child: const Text('إنشاء غرفة', style: TextStyle(fontSize: 20)))),
            const SizedBox(height: 24),
            TextField(controller: codeCtrl, textAlign: TextAlign.center,
              keyboardType: TextInputType.number, maxLength: 4,
              decoration: const InputDecoration(hintText: 'رمز الغرفة', counterText: '',
                filled: true, fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(16))))),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, height: 55,
              child: OutlinedButton(onPressed: busy ? null : joinRoom,
                style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
                child: const Text('دخول غرفة', style: TextStyle(fontSize: 20)))),
            const SizedBox(height: 16),
            TextButton(onPressed: openAdmin, child: const Text('👑 الأدمن')),
            const SizedBox(height: 30),
            const Text('Designed & Programmed by Ahmed Osman',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black54)),
            GestureDetector(
              onTap: () {
                Clipboard.setData(const ClipboardData(text: '01200144859'));
                showMsg('الرقم اتنسخ');
              },
              child: const Text('01200144859',
                style: TextStyle(fontSize: 14, color: Colors.black54)),
            ),
          ]),
        ),
      ),
    );
  }
}

class GiftShopScreen extends StatelessWidget {
  final String uid;
  const GiftShopScreen({super.key, required this.uid});

  static const gifts = [
    ('🌹', 'وردة', 'rose', 10),
    ('❤️', 'قلب', 'heart', 25),
    ('🐟', 'سمكة', 'fish', 50),
    ('👑', 'تاج', 'crown', 100),
    ('💣', 'قنبلة دهب', 'goldbomb', 500),
  ];

  Future<void> buy(BuildContext context, String key, String label, int price) async {
    final ref = FirebaseFirestore.instance.collection('users').doc(uid);
    try {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(ref);
        final data = snap.data() ?? {};
        final coins = (data['coins'] ?? 0) as int;
        if (coins < price) throw 'كوينزك مش مكفية';
        final myGifts = Map<String, dynamic>.from(data['gifts'] ?? {});
        myGifts[key] = (myGifts[key] ?? 0) + 1;
        tx.update(ref, {'coins': coins - price, 'gifts': myGifts});
      });
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('اشتريت $label 🎉')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('🎁 محل الهدايا')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
        builder: (context, snap) {
          final data = snap.data?.data() as Map<String, dynamic>? ?? {};
          final coins = data['coins'] ?? 0;
          final myGifts = Map<String, dynamic>.from(data['gifts'] ?? {});
          return Column(children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('🪙 رصيدك: $coins',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                padding: const EdgeInsets.all(16),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: gifts.map((g) {
                  final owned = myGifts[g.$3] ?? 0;
                  return Card(
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(g.$1, style: const TextStyle(fontSize: 50)),
                      Text(g.$2, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      if (owned > 0) Text('عندك: $owned'),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: () => buy(context, g.$3, g.$2, g.$4),
                        child: Text('🪙 ${g.$4}')),
                    ]),
                  );
                }).toList(),
              ),
            ),
          ]);
        },
      ),
    );
  }
}

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  Future<void> changeCoins(String id, int amount) async {
    await FirebaseFirestore.instance.collection('users').doc(id)
        .update({'coins': FieldValue.increment(amount)});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('👑 لوحة الأدمن')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snap) {
          if (snap.hasError) return Center(child: Text('حصلت مشكلة: ${snap.error}'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snap.data!.docs;
          if (docs.isEmpty) return const Center(child: Text('مفيش لاعبين لسه'));
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final d = docs[i].data() as Map<String, dynamic>;
              final gifts = Map<String, dynamic>.from(d['gifts'] ?? {});
              final code = docs[i].id.substring(0, 6).toUpperCase();
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  leading: const Text('🐱', style: TextStyle(fontSize: 28)),
                  title: Text('${d['name'] ?? 'لاعب'}  ($code)'),
                  subtitle: Text('🪙 ${d['coins'] ?? 0}   🎁 $gifts'),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    IconButton(onPressed: () => changeCoins(docs[i].id, -10),
                      icon: const Icon(Icons.remove_circle, color: Colors.red)),
                    IconButton(onPressed: () => changeCoins(docs[i].id, 10),
                      icon: const Icon(Icons.add_circle, color: Colors.green)),
                    TextButton(onPressed: () => changeCoins(docs[i].id, 100),
                      child: const Text('+100')),
                  ]),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class LobbyScreen extends StatelessWidget {
  final String roomId, uid, name;
  const LobbyScreen({super.key, required this.roomId, required this.uid, required this.name});

  Future<void> startGame(Map<String, dynamic> data) async {
    final order = List<String>.from(data['order']);
    final players = Map<String, dynamic>.from(data['players']);
    final deck = <String>[
      ...List.filled(4, 'skip'), ...List.filled(4, 'attack'),
      ...List.filled(4, 'shuffle'), ...List.filled(5, 'future'),
      ...List.filled(4, 'favor'), ...List.filled(5, 'nope'),
      ...List.filled(4, 'cat1'), ...List.filled(4, 'cat2'),
      ...List.filled(4, 'cat3'), ...List.filled(4, 'cat4'),
      ...List.filled(4, 'cat5'),
      ...List.filled(max(0, 6 - order.length), 'defuse'),
    ]..shuffle();
    for (final id in order) {
      final hand = <String>['defuse'];
      for (int i = 0; i < 4; i++) hand.add(deck.removeLast());
      players[id] = {...Map<String, dynamic>.from(players[id]), 'hand': hand, 'alive': true};
    }
    deck.addAll(List.filled(order.length - 1, 'bomb'));
    deck.shuffle();
    await FirebaseFirestore.instance.collection('rooms').doc(roomId).update({
      'status': 'playing', 'players': players, 'deck': deck,
      'discard': <String>[], 'turn': order.first, 'turnsLeft': 1,
      'log': 'اللعبة بدأت! دور أول لاعب', 'winner': '',
    });
  }

  String giftsText(dynamic gifts) {
    const icons = {'rose': '🌹', 'heart': '❤️', 'fish': '🐟',
      'crown': '👑', 'goldbomb': '💣'};
    final map = Map<String, dynamic>.from(gifts ?? {});
    return map.entries
        .where((e) => (e.value as num) > 0)
        .map((e) => '${icons[e.key] ?? '🎁'}x${e.value}')
        .join('  ');
  }

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance.collection('rooms').doc(roomId);
    return Scaffold(
      appBar: AppBar(title: Text('غرفة $roomId')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: ref.snapshots(),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final data = snap.data!.data() as Map<String, dynamic>;
          if (data['status'] == 'playing') {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              Navigator.pushReplacement(context, MaterialPageRoute(
                builder: (_) => GameScreen(roomId: roomId, uid: uid, name: name)));
            });
          }
          final players = Map<String, dynamic>.from(data['players'] ?? {});
          final isHost = data['host'] == uid;
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              Text('رمز الغرفة: $roomId', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const Text('ابعت الرمز لصحابك عشان يدخلوا'),
              const SizedBox(height: 24),
              ...players.values.map((p) {
                final player = Map<String, dynamic>.from(p as Map);
                final gifts = giftsText(player['gifts']);
                return ListTile(
                  leading: const Text('🐱', style: TextStyle(fontSize: 28)),
                  title: Text(player['name'].toString()),
                  subtitle: gifts.isEmpty ? null : Text(gifts),
                );
              }),
              const Spacer(),
              if (isHost)
                SizedBox(width: double.infinity, height: 55,
                  child: FilledButton(
                    onPressed: players.length < 2 ? null : () => startGame(data),
                    child: Text(players.length < 2 ? 'استنى لاعب كمان' : 'ابدأ اللعبة',
                      style: const TextStyle(fontSize: 20))))
              else
                const Text('استنى صاحب الغرفة يبدأ اللعبة'),
            ]),
          );
        },
      ),
    );
  }
}