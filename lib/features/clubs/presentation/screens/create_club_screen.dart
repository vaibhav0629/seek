import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:seek/features/clubs/data/club_location_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:seek/app/router/app_routes.dart';
import 'package:seek/core/config/app_options.dart';
import 'package:seek/features/auth/data/auth_providers.dart';
import 'package:seek/features/clubs/data/club_providers.dart';
import 'package:seek/features/clubs/domain/entities/club.dart';
import 'package:seek/features/profile/data/profile_providers.dart';

class CreateClubScreen extends ConsumerStatefulWidget {
  const CreateClubScreen({super.key});

  @override
  ConsumerState<CreateClubScreen> createState() => _CreateClubScreenState();
}

class _CreateClubScreenState extends ConsumerState<CreateClubScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String? _sport;
  String? _city;
  bool _isPrivate = false;
  bool _saving = false;
  bool _locating = false;
  Position? _location;

  Future<void> _captureLocation() async {
    setState(() => _locating = true);
    try {
      final location = await ClubLocationService().locate();
      if (mounted) setState(() => _location = location);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error is ClubLocationException
                  ? error.message
                  : 'Failed to get location. Try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    // 1. Validasi semua field
    if (!_formKey.currentState!.validate()) return;

    final userId = ref.read(currentUserIdProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    if (userId == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('You must log in first')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      // 2. Bentuk objek Club (id dikosongin, repository yang bikin)
      final club = Club(
        id: '',
        name: _nameCtrl.text.trim(),
        sport: _sport!,
        city: _city!,
        description: _descCtrl.text.trim(),
        ownerId: userId,
        isPrivate: _isPrivate,
        createdAt: DateTime.now(),
        latitude: _location?.latitude,
        longitude: _location?.longitude,
      );

      final profile = await ref.read(currentUserProvider.future);
      final ownerName = profile?.displayName ?? 'Pengguna';

      // 3. Simpan lewat repository
      final newId = await ref
          .read(clubRepositoryProvider)
          .createClub(
            club,
            ownerName: ownerName, // ganti dengan nama user dari auth provider
          );

      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Club "${club.name}" was created successfully')),
      );

      // 4. Pindah ke halaman detail club yang baru dibuat
      router.pushReplacement(AppRoutes.club(newId));
    } catch (error) {
      if (!mounted) return;
      final message = error is StateError
          ? error.message
          : 'Failed to create club. Try again.';
      messenger.showSnackBar(SnackBar(content: Text(message.toString())));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Club')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                maxLength: 40,
                decoration: const InputDecoration(
                  labelText: 'Nama club',
                  prefixIcon: Icon(Icons.groups_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final text = v?.trim() ?? '';
                  if (text.isEmpty) return 'Club name is required';
                  if (text.length < 3) return 'At least 3 characters';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue:
                    _sport, // kalau merah (Flutter lama), ganti 'value'
                decoration: const InputDecoration(
                  labelText: 'Sport',
                  prefixIcon: Icon(Icons.sports_outlined),
                  border: OutlineInputBorder(),
                ),
                items: AppOptions.sports
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _sport = v),
                validator: (v) => v == null ? 'Pilih olahraga' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _city,
                decoration: const InputDecoration(
                  labelText: 'Kota',
                  prefixIcon: Icon(Icons.place_outlined),
                  border: OutlineInputBorder(),
                ),
                items: AppOptions.cities
                    .map(
                      (city) =>
                          DropdownMenuItem(value: city, child: Text(city)),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _city = value),
                validator: (value) => value == null ? 'Select a city' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                maxLength: 200,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Club location for Near Me'),
                subtitle: Text(
                  _location == null
                      ? 'Optional. Enable this while at the club location. These coordinates will be used for public searches.'
                      : 'Saved location: ${_location!.latitude.toStringAsFixed(5)}, ${_location!.longitude.toStringAsFixed(5)}',
                ),
                value: _location != null,
                onChanged: _locating || _saving
                    ? null
                    : (enabled) {
                        if (enabled) {
                          _captureLocation();
                        } else {
                          setState(() => _location = null);
                        }
                      },
              ),
              if (_locating) const LinearProgressIndicator(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Private club'),
                subtitle: const Text(
                  'Private clubs do not appear on the Discover page',
                ),
                value: _isPrivate,
                onChanged: (v) => setState(() => _isPrivate = v),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving || _locating ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create Club'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
