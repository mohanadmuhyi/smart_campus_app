import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/profile_service.dart';

class ProfileScreen extends StatefulWidget {
  final User user;
  final bool dark;
  final ValueChanged<bool> onTheme;

  const ProfileScreen({
    super.key,
    required this.user,
    required this.dark,
    required this.onTheme,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final name = TextEditingController();
  final photo = TextEditingController();

  bool busy = false;

  Future<void> edit(
    String currentName,
    String currentPhoto,
  ) async {
    name.text = currentName;
    photo.text = currentPhoto;

    final save = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: photo,
                decoration: const InputDecoration(
                  labelText: 'Photo URL',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (save != true || !mounted) return;

    final url = Uri.tryParse(photo.text.trim());

    if (name.text.trim().isEmpty ||
        (photo.text.trim().isNotEmpty &&
            (url == null ||
                url.scheme != 'https' ||
                url.host.isEmpty))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Enter a name and a valid HTTPS image URL '
            '(or leave it empty).',
          ),
        ),
      );
      return;
    }

    setState(() => busy = true);

    try {
      await ProfileService.createIfMissing(
        widget.user,
        name.text.trim(),
      );

      await ProfileService.document(widget.user.uid).update({
        'name': name.text.trim(),
        'photoUrl': photo.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile saved.'),
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not save profile. Check your connection.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => busy = false);
      }
    }
  }

  @override
  void dispose() {
    name.dispose();
    photo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StreamBuilder(
          stream: ProfileService.document(
            widget.user.uid,
          ).snapshots(),
          builder: (context, snapshot) {
            final data = snapshot.data?.data();

            final n = (data?['name'] ?? 'Student').toString();
            final p = (data?['photoUrl'] ?? '').toString();

            final initials = n.trim().isEmpty
                ? 'S'
                : n
                    .trim()
                    .split(RegExp(r'\s+'))
                    .take(2)
                    .map((s) => s[0].toUpperCase())
                    .join();

            Widget fallback() {
              return CircleAvatar(
                radius: 44,
                child: Text(
                  initials,
                  style: const TextStyle(fontSize: 28),
                ),
              );
            }

            return Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    if (snapshot.hasError)
                      const Text('Could not load profile.'),

                    if (p.isEmpty)
                      fallback()
                    else
                      ClipOval(
                        child: Image.network(
                          p,
                          key: ValueKey(p),
                          width: 88,
                          height: 88,
                          fit: BoxFit.cover,
                          webHtmlElementStrategy:
                              WebHtmlElementStrategy.fallback,
                          errorBuilder: (context, error, stack) {
                            return fallback();
                          },
                        ),
                      ),

                    const SizedBox(height: 12),

                    Text(
                      n,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),

                    Text(widget.user.email ?? ''),

                    const SizedBox(height: 16),

                    OutlinedButton.icon(
                      onPressed: busy
                          ? null
                          : () => edit(n, p),
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(
                        busy ? 'Saving...' : 'Edit profile',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 16),

        Text(
          'Preferences',
          style: Theme.of(context).textTheme.titleMedium,
        ),

        Card(
          child: SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Dark mode'),
            value: widget.dark,
            onChanged: widget.onTheme,
          ),
        ),

        const SizedBox(height: 20),

        OutlinedButton.icon(
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
          },
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    );
  }
}