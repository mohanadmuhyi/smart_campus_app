import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/profile_service.dart';

class HomeScreen extends StatelessWidget {
  final User user;
  const HomeScreen({super.key, required this.user});
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
    Container(padding: const EdgeInsets.all(24), decoration: BoxDecoration(color: const Color(0xFF17365D), borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('YOUR CAMPUS', style: TextStyle(color: Color(0xFFDCE9F6), letterSpacing: 2)), const SizedBox(height: 12),
      StreamBuilder(stream: ProfileService.document(user.uid).snapshots(), builder: (context, snapshot) => Text('Welcome, ${snapshot.data?.data()?['name'] ?? 'student'}!', style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold))),
      const SizedBox(height: 8), const Text('Stay connected and organized.', style: TextStyle(color: Colors.white70)),
    ])),
    const SizedBox(height: 24), Text('Campus announcements', style: Theme.of(context).textTheme.titleLarge),
    const SizedBox(height: 8),
    StreamBuilder<DatabaseEvent>(stream: FirebaseDatabase.instance.ref('announcements').onValue, builder: (context, snapshot) {
      if (snapshot.hasError) return const Text('Could not load announcements. Check your connection and database rules.');
      if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final items = snapshot.data!.snapshot.children.toList();
      items.sort((a,b) => (int.tryParse('${b.child('timestamp').value}') ?? 0).compareTo(int.tryParse('${a.child('timestamp').value}') ?? 0));
      if (items.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text('No announcements yet.'));
      return Column(children: items.map((item) {
        final stamp = int.tryParse('${item.child('timestamp').value}');
        final date = stamp == null ? '' : DateTime.fromMillisecondsSinceEpoch(stamp).toLocal().toString().split(' ').first;
        return Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Icon(Icons.campaign_outlined, color: Theme.of(context).colorScheme.primary), const SizedBox(width: 8), Expanded(child: Text(date))]),
          const SizedBox(height: 8), Text('${item.child('title').value ?? ''}', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6), Text('${item.child('body').value ?? ''}'),
        ])));
      }).toList());
    }),
  ]);
}
