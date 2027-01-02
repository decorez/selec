import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/workout.dart';
import '../providers/profile_provider.dart';
import '../providers/workout_provider.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    //TODO: 1. ambil data profil dan riwayat workout dari provider
    final profile = context.watch<ProfileProvider>();
    final history = context.watch<WorkoutProvider>().history;

    //TODO: 2. hitung statistik total dari semua workout yang udah selesai
    final totalVolumeKg = history.fold(0.0, (sum, w) => sum + w.totalVolume);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          //TODO: 3. tombol buat buka dialog edit profil
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit profile',
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (_) => _EditProfileDialog(profile: profile),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Center(
            child: CircleAvatar(radius: 48, child: Icon(Icons.person, size: 48)),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              profile.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _InfoCard(label: 'Workouts', value: '${history.length}'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _InfoCard(
                  label: 'Total volume',
                  value: profile.weightText(totalVolumeKg),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          //TODO: 4. data tubuh, kalau belum diisi tampil "-"
          ListTile(
            leading: const Icon(Icons.monitor_weight_outlined),
            title: const Text('Body weight'),
            trailing: Text(
              profile.weightKg == null ? '-' : profile.weightText(profile.weightKg!),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.height),
            title: const Text('Height'),
            trailing: Text(
              profile.heightCm == null ? '-' : '${formatWeight(profile.heightCm!)} cm',
            ),
          ),
          //TODO: 5. switch satuan beban, satuan lb belum dipake di Home & workout, nanti disamain
          SwitchListTile(
            secondary: const Icon(Icons.scale_outlined),
            title: const Text('Weight unit'),
            subtitle: Text(profile.useKg ? 'Kilograms (kg)' : 'Pounds (lb)'),
            value: profile.useKg,
            onChanged: (value) =>
                context.read<ProfileProvider>().setUseKg(value),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String label;
  final String value;

  const _InfoCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.card,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(value, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

//TODO: 6. dialog edit profil, isi awalnya dari data yang sekarang
class _EditProfileDialog extends StatefulWidget {
  final ProfileProvider profile;

  const _EditProfileDialog({required this.profile});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _name =
      TextEditingController(text: widget.profile.name);
  late final TextEditingController _weight = TextEditingController(
    text: widget.profile.weightKg == null
        ? ''
        : formatWeight(
            double.parse(
              widget.profile.toDisplay(widget.profile.weightKg!).toStringAsFixed(1),
            ),
          ),
  );
  late final TextEditingController _height = TextEditingController(
    text: widget.profile.heightCm == null
        ? ''
        : formatWeight(widget.profile.heightCm!),
  );

  @override
  void dispose() {
    _name.dispose();
    _weight.dispose();
    _height.dispose();
    super.dispose();
  }

  double? _parse(String text) => double.tryParse(text.trim().replaceAll(',', '.'));

  //TODO: 7. pas disimpen, berat diubah balik ke kg dulu
  void _save() {
    final weightInput = _parse(_weight.text);
    widget.profile.updateProfile(
      name: _name.text.trim(),
      weightKg: weightInput == null ? null : widget.profile.fromDisplay(weightInput),
      heightCm: _parse(_height.text),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit profile'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _weight,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Body weight (${widget.profile.unitLabel})',
              ),
            ),
            TextField(
              controller: _height,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Height (cm)'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}