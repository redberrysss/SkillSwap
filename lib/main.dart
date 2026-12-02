import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

const firebaseOptions = FirebaseOptions(
  apiKey: 'AIzaSyDIvOR5e168qG7YJBs6oKY2DShtOr7c06s',
  authDomain: 'khairul-portfolio-apps.firebaseapp.com',
  projectId: 'khairul-portfolio-apps',
  storageBucket: 'khairul-portfolio-apps.firebasestorage.app',
  messagingSenderId: '1051465148349',
  appId: '1:1051465148349:web:9b3c39dd3b78b59a5014d4',
);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  runApp(const SkillSwapApp());
}

class SkillSwapApp extends StatelessWidget {
  const SkillSwapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SkillSwap Campus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xff6d28d9),
        scaffoldBackgroundColor: const Color(0xfff8f6ff),
      ),
      home: const Shell(),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [const BrowsePage(), const PostPage()];
    return Scaffold(
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            label: 'Jelajah',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            label: 'Iklan',
          ),
        ],
      ),
    );
  }
}

class BrowsePage extends StatefulWidget {
  const BrowsePage({super.key});

  @override
  State<BrowsePage> createState() => _BrowsePageState();
}

class _BrowsePageState extends State<BrowsePage> {
  String query = '';
  String kind = 'all';

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('skill_listings')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snap) {
        final docs = snap.data?.docs ?? [];
        final filtered = docs.where((d) {
          final data = d.data();
          final matchesKind = kind == 'all' || data['kind'] == kind;
          final q = query.toLowerCase();
          final matchesQuery = q.isEmpty ||
              '${data['title']}'.toLowerCase().contains(q) ||
              '${data['skill']}'.toLowerCase().contains(q) ||
              '${data['owner']}'.toLowerCase().contains(q);
          return matchesKind && matchesQuery;
        }).toList();
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'SkillSwap',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tukar kemahiran dalam kampus — ajar sesuatu, belajar sesuatu.',
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 16),
            TextField(
              onChanged: (v) => setState(() => query = v),
              decoration: InputDecoration(
                hintText: 'Cari kemahiran atau nama',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final entry in const [
                  ['all', 'Semua'],
                  ['offer', 'Tawar'],
                  ['request', 'Cari'],
                ])
                  ChoiceChip(
                    label: Text(entry[1]),
                    selected: kind == entry[0],
                    onSelected: (_) => setState(() => kind = entry[0]),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: Text('Tiada iklan sepadan.')),
              ),
            ...filtered.map((d) {
              final data = d.data();
              final isOffer = data['kind'] == 'offer';
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Chip(
                            label: Text(isOffer ? 'Tawar' : 'Cari'),
                            backgroundColor: isOffer
                                ? Colors.green.shade50
                                : Colors.orange.shade50,
                            side: BorderSide.none,
                          ),
                          const Spacer(),
                          Text(
                            data['createdAt'] is Timestamp
                                ? DateFormat('d MMM').format(
                                    (data['createdAt'] as Timestamp).toDate(),
                                  )
                                : '',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.black45,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data['title'] ?? '',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('${data['skill']}'),
                      const SizedBox(height: 8),
                      Text(
                        data['note'] ?? '',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const Divider(height: 24),
                      Row(
                        children: [
                          const Icon(Icons.person_outline, size: 18),
                          const SizedBox(width: 6),
                          Text(data['owner'] ?? ''),
                          const Spacer(),
                          TextButton.icon(
                            onPressed: () => showDialog<void>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(data['title'] ?? ''),
                                content: Text(
                                  'Hubungi ${data['owner']}\n\n${data['contact']}',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Tutup'),
                                  ),
                                ],
                              ),
                            ),
                            icon: const Icon(Icons.chat_bubble_outline, size: 16),
                            label: const Text('Hubungi'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }
}

class PostPage extends StatefulWidget {
  const PostPage({super.key});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  final title = TextEditingController();
  final skill = TextEditingController();
  final owner = TextEditingController();
  final contact = TextEditingController();
  final note = TextEditingController();
  String kind = 'offer';
  bool saving = false;

  Future<void> submit() async {
    if (title.text.trim().isEmpty ||
        skill.text.trim().isEmpty ||
        owner.text.trim().isEmpty) {
      return;
    }
    setState(() => saving = true);
    await FirebaseFirestore.instance.collection('skill_listings').add({
      'title': title.text.trim(),
      'skill': skill.text.trim(),
      'kind': kind,
      'owner': owner.text.trim(),
      'contact': contact.text.trim(),
      'note': note.text.trim(),
      'createdAt': FieldValue.serverTimestamp(),
    });
    if (!mounted) return;
    setState(() {
      saving = false;
      title.clear();
      skill.clear();
      note.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Iklan diterbitkan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Iklan baharu',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        const Text(
          'Kongsi kemahiran yang anda boleh ajar, atau minta bantuan.',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 18),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'offer', label: Text('Saya tawar')),
            ButtonSegment(value: 'request', label: Text('Saya cari')),
          ],
          selected: {kind},
          onSelectionChanged: (v) => setState(() => kind = v.first),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: title,
          decoration: const InputDecoration(
            labelText: 'Tajuk',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: skill,
          decoration: const InputDecoration(
            labelText: 'Kemahiran (contoh: Flutter, Calculus)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: owner,
          decoration: const InputDecoration(
            labelText: 'Nama anda',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: contact,
          decoration: const InputDecoration(
            labelText: 'WhatsApp / e-mel',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: note,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Nota ringkas',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: saving ? null : submit,
          icon: saving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.publish_outlined),
          label: const Text('Terbitkan iklan'),
        ),
      ],
    );
  }
}
