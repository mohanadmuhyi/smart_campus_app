import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/class_item.dart';

class ScheduleScreen extends StatefulWidget {
  final String uid;
  const ScheduleScreen({super.key, required this.uid});
  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}
class _ScheduleScreenState extends State<ScheduleScreen> {
  late final future = Hive.openBox<ClassItem>('schedule_${widget.uid}');
  final days = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];
  Future<void> edit(Box<ClassItem> box, [dynamic key]) async {
    final old = key == null ? null : box.get(key);
    final course = TextEditingController(text: old?.course);
    final time = TextEditingController(text: old?.time);
    final room = TextEditingController(text: old?.room);
    String day = old?.day ?? days.first;
    final form = GlobalKey<FormState>();
    final result = await showDialog<ClassItem>(context: context, builder: (context) => StatefulBuilder(builder: (context, update) => AlertDialog(
      title: Text(old == null ? 'Add class' : 'Edit class'),
      content: SingleChildScrollView(child: Form(key: form, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextFormField(controller: course, decoration: const InputDecoration(labelText: 'Course name'), validator: requiredField), const SizedBox(height: 12),
        DropdownButtonFormField<String>(value: day, isExpanded: true, decoration: const InputDecoration(labelText: 'Day'), items: days.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(), onChanged: (v) => update(() => day = v!)), const SizedBox(height: 12),
        TextFormField(controller: time, decoration: const InputDecoration(labelText: 'Time', hintText: '09:00 AM'), validator: requiredField), const SizedBox(height: 12),
        TextFormField(controller: room, decoration: const InputDecoration(labelText: 'Room'), validator: requiredField),
      ]))), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')), FilledButton(onPressed: () {
        if (form.currentState!.validate()) Navigator.pop(context, ClassItem(course: course.text.trim(), day: day, time: time.text.trim(), room: room.text.trim()));
      }, child: const Text('Save'))],
    )));
    if (result != null) {
      if (key == null) { await box.add(result); } else { await box.put(key, result); }
    }
    // Dialog controllers are no longer needed after its closing animation.
    Future.delayed(const Duration(milliseconds: 400), () { course.dispose(); time.dispose(); room.dispose(); });
  }
  String? requiredField(String? value) => value == null || value.trim().isEmpty ? 'Required' : null;
  @override
  Widget build(BuildContext context) => FutureBuilder<Box<ClassItem>>(future: future, builder: (context, snapshot) {
    if (snapshot.hasError) return const Center(child: Text('Could not open schedule.'));
    if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
    final box = snapshot.data!;
    return ValueListenableBuilder<Box<ClassItem>>(valueListenable: box.listenable(), builder: (context, box, _) => ListView(padding: const EdgeInsets.all(16), children: [
      const ListTile(leading: Icon(Icons.offline_pin_outlined), title: Text('Available offline'), subtitle: Text('Your classes are saved on this device.')),
      FilledButton.icon(onPressed: () => edit(box), icon: const Icon(Icons.add), label: const Text('Add class')),
      if (box.isEmpty) const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('No classes yet. Add your first class.'))),
      for (final day in days) if (box.values.any((item) => item.day == day)) ...[
        Padding(padding: const EdgeInsets.only(top: 20, bottom: 4), child: Text(day, style: Theme.of(context).textTheme.titleMedium)),
        for (final key in box.keys) if (box.get(key)!.day == day) Card(child: ListTile(
          leading: const Icon(Icons.menu_book_outlined), title: Text(box.get(key)!.course), subtitle: Text('${box.get(key)!.time} · ${box.get(key)!.room}'),
          trailing: PopupMenuButton<String>(onSelected: (value) async {
            if (value == 'edit') { await edit(box, key); } else {
              final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Delete class?'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')), TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete'))]));
              if (confirm == true) await box.delete(key);
            }
          }, itemBuilder: (context) => const [PopupMenuItem(value: 'edit', child: Text('Edit')), PopupMenuItem(value: 'delete', child: Text('Delete'))]),
        )),
      ],
    ]));
  });
}
