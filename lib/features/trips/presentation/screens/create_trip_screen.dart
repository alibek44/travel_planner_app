import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:travel_planner_app/features/auth/presentation/providers/auth_providers.dart';
import 'package:travel_planner_app/features/trips/domain/entities/trip_entity.dart';
import 'package:travel_planner_app/features/trips/presentation/providers/trips_providers.dart';

class CreateTripScreen extends ConsumerStatefulWidget {
  const CreateTripScreen({super.key});

  @override
  ConsumerState<CreateTripScreen> createState() => _CreateTripScreenState();
}

class _CreateTripScreenState extends ConsumerState<CreateTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _destinationCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedDestination;
  String _searchQuery = '';
  bool _showSuggestions = false;
  Timer? _debounce;

  static const _uuid = Uuid();

  @override
  void dispose() {
    _titleCtrl.dispose();
    _destinationCtrl.dispose();
    _descCtrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onDestinationChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) {
        setState(() {
          _searchQuery = value.trim();
          _showSuggestions = _searchQuery.length >= 3;
          _selectedDestination = null; // reset until user picks
        });
      }
    });
  }

  Future<void> _pickDate({required bool isStart}) async {
    final now = DateTime.now();
    final initial = isStart
        ? (_startDate ?? now)
        : (_endDate ?? _startDate?.add(const Duration(days: 7)) ?? now);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked == null) return;

    setState(() {
      if (isStart) {
        _startDate = picked;
        if (_endDate != null && _endDate!.isBefore(picked)) {
          _endDate = picked.add(const Duration(days: 1));
        }
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select start and end dates.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final user = ref.read(currentUserProvider);
    if (user == null) return;

    final dest = _selectedDestination ?? _destinationCtrl.text.trim().nullIfEmpty;

    final trip = TripEntity(
      id: _uuid.v4(),
      userId: user.id,
      title: _titleCtrl.text.trim(),
      destination: dest,
      description: _descCtrl.text.trim().nullIfEmpty,
      coverImageUrl: tripCoverImageFor(dest ?? _titleCtrl.text.trim()),
      startDate: _startDate!,
      endDate: _endDate!,
      createdAt: DateTime.now(),
    );

    await ref.read(tripsNotifierProvider.notifier).createTrip(trip);

    if (mounted && !ref.read(tripsNotifierProvider).hasError) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<void>>(tripsNotifierProvider, (_, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context)
          ..clearSnackBars()
          ..showSnackBar(SnackBar(
            content: Text(next.error.toString()),
            backgroundColor: Theme.of(context).colorScheme.error,
            behavior: SnackBarBehavior.floating,
          ));
      }
    });

    final isLoading = ref.watch(tripsNotifierProvider).isLoading;
    final fmt = DateFormat('MMM d, y');
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('New Trip')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Title ────────────────────────────────────────────
                    TextFormField(
                      controller: _titleCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Trip title *',
                        prefixIcon: Icon(Icons.edit_outlined),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Title is required.'
                          : null,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                    ),
                    const SizedBox(height: 16),

                    // ── Destination with live search ──────────────────────
                    TextFormField(
                      controller: _destinationCtrl,
                      textInputAction: TextInputAction.next,
                      onChanged: _onDestinationChanged,
                      decoration: InputDecoration(
                        labelText: 'Destination',
                        prefixIcon: const Icon(Icons.place_outlined),
                        suffixIcon: _destinationCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () => setState(() {
                                  _destinationCtrl.clear();
                                  _selectedDestination = null;
                                  _showSuggestions = false;
                                  _searchQuery = '';
                                }),
                              )
                            : null,
                      ),
                    ),

                    // ── Destination suggestions ───────────────────────────
                    if (_showSuggestions)
                      _DestinationSuggestions(
                        query: _searchQuery,
                        onSelect: (result) => setState(() {
                          _selectedDestination = result.shortLabel;
                          _destinationCtrl.text = result.shortLabel;
                          _showSuggestions = false;
                        }),
                      ),
                    const SizedBox(height: 16),

                    // ── Dates ─────────────────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: _DatePickerTile(
                            label: 'Start date *',
                            date: _startDate,
                            format: fmt,
                            onTap: () => _pickDate(isStart: true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DatePickerTile(
                            label: 'End date *',
                            date: _endDate,
                            format: fmt,
                            onTap: () => _pickDate(isStart: false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Description ──────────────────────────────────────
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 3,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 48),
                          child: Icon(Icons.notes_outlined),
                        ),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ── Submit ────────────────────────────────────────────
                    FilledButton(
                      onPressed: isLoading ? null : _submit,
                      child: isLoading
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: cs.onPrimary,
                              ),
                            )
                          : const Text('Create trip'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Suggestion list widget ─────────────────────────────────────────────────

class _DestinationSuggestions extends ConsumerWidget {
  const _DestinationSuggestions(
      {required this.query, required this.onSelect});

  final String query;
  final void Function(dynamic result) onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchAsync = ref.watch(destinationSearchProvider(query));
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: searchAsync.when(
        data: (results) {
          if (results.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Text('No results found',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: cs.onSurfaceVariant)),
            );
          }
          return ListView.separated(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: results.length,
            separatorBuilder: (context, index) => Divider(
                height: 1, color: cs.outlineVariant),
            itemBuilder: (context, i) {
              final r = results[i];
              return ListTile(
                leading:
                    const Icon(Icons.place_outlined, size: 20),
                title: Text(r.shortLabel,
                    style: Theme.of(context).textTheme.bodyMedium),
                subtitle: Text(
                  r.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: cs.onSurfaceVariant),
                ),
                onTap: () => onSelect(r),
              );
            },
          );
        },
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: Center(
              child: SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2))),
        ),
        error: (error, stack) => Padding(
          padding: const EdgeInsets.all(12),
          child: Text('Search unavailable',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: cs.error)),
        ),
      ),
    );
  }
}

// ── Date picker tile ───────────────────────────────────────────────────────

class _DatePickerTile extends StatelessWidget {
  const _DatePickerTile({
    required this.label,
    required this.date,
    required this.format,
    required this.onTap,
  });

  final String label;
  final DateTime? date;
  final DateFormat format;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
        ),
        child: Text(
          date != null ? format.format(date!) : 'Select',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: date != null ? null : cs.onSurfaceVariant),
        ),
      ),
    );
  }
}

// ── Cover image resolver ───────────────────────────────────────────────────
// Public so TripsListScreen can call it to back-fill images for existing trips.
//
// Returns a curated Unsplash photo for well-known cities; falls back to a
// deterministic Picsum image (seed = destination text) so every trip always
// has a real cover photo — no API key required.
String tripCoverImageFor(String text) {
  final lower = text.toLowerCase();

  const curated = <String, String>{
    'paris':       'photo-1502602898657-3e91760cbb34',
    'london':      'photo-1513635269975-59663e0ac1ad',
    'tokyo':       'photo-1540959733332-eab4deabeeaf',
    'new york':    'photo-1496442226666-8d4d0e62e6e9',
    'bali':        'photo-1537996194471-e657df975ab4',
    'barcelona':   'photo-1583422409516-2895a77efded',
    'rome':        'photo-1552832230-c0197dd311b5',
    'dubai':       'photo-1512453979798-5ea266f8880c',
    'singapore':   'photo-1525625293386-3f8f99389edd',
    'istanbul':    'photo-1524231757912-21f4fe3a7200',
    'amsterdam':   'photo-1534351590666-13e3e96b5702',
    'prague':      'photo-1541849546-216549ae216d',
    'vienna':      'photo-1516550893923-42d28e5677af',
    'athens':      'photo-1603565816030-6b389eeb23cb',
    'madrid':      'photo-1543783207-ec64e4d95325',
    'berlin':      'photo-1560969184-10fe8719e047',
    'sydney':      'photo-1506973035872-a4ec16b8e8d9',
    'maldives':    'photo-1573843981267-be1999ff37cd',
    'santorini':   'photo-1533105079780-92b9be482077',
    'new zealand': 'photo-1507699622108-4be3abd695ad',
    'kyoto':       'photo-1493976040374-85c8e12f0c0e',
    'seoul':       'photo-1534274988757-a28bf1a57c17',
    'bangkok':     'photo-1508009603885-50cf7c579365',
    'miami':       'photo-1506905925346-21bda4d32df4',
    'los angeles': 'photo-1534190760961-74e8c1c5c3da',
    'chicago':     'photo-1494522855154-9297ac14b55f',
    'toronto':     'photo-1523978591478-c753949ff840',
    'mexico city': 'photo-1518105779142-d975f22f1b0a',
    'rio':         'photo-1483729558449-99ef09a8c325',
    'cairo':       'photo-1572252009286-268acec5ca0a',
    'almaty':      'photo-1590924151034-d4ed57d47f01',
    'kazakhstan':  'photo-1590924151034-d4ed57d47f01',
    'алматы':      'photo-1590924151034-d4ed57d47f01',
  };

  for (final entry in curated.entries) {
    if (lower.contains(entry.key)) {
      return 'https://images.unsplash.com/${entry.value}'
          '?w=600&auto=format&fit=crop';
    }
  }

  // Deterministic fallback — consistent beautiful photo keyed on destination
  final seed = Uri.encodeComponent(text.split(',').first.trim());
  return 'https://picsum.photos/seed/$seed/600/400';
}

extension _StringExt on String {
  String? get nullIfEmpty => trim().isEmpty ? null : trim();
}
