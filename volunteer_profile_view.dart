import 'package:flutter/material.dart';
import 'organizer_store.dart'; // VolunteerProfile здесь

class VolunteerProfileViewPage extends StatelessWidget {
  final VolunteerProfile profile;
  const VolunteerProfileViewPage({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(profile.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                child: Text(profile.name.substring(0, 1), style: const TextStyle(fontSize: 24)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: -8,
                  children: [
                    _StatChip(label: 'Часы', value: '${profile.totalHours}'),
                    _StatChip(label: 'Проекты', value: '${profile.projectsDone}'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Навыки и интересы', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: profile.skills
                .map((s) => Chip(
                      label: Text(s),
                      backgroundColor: Colors.green.withOpacity(0.12),
                      labelStyle: const TextStyle(color: Colors.green),
                    ))
                .toList(),
          ),
          const SizedBox(height: 16),
          if (profile.about.trim().isNotEmpty) ...[
            Text('О себе', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(profile.about),
            const SizedBox(height: 16),
          ],
          Text('Контакты', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          _ContactTile(icon: Icons.mail_outline, label: profile.email),
          _ContactTile(icon: Icons.phone, label: profile.phone),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text('$label: $value'),
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
    );
  }
}

class _ContactTile extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ContactTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
    );
  }
}
