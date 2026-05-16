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

    final trip = TripEntity(
      id: _uuid.v4(),
      userId: user.id,
      title: _titleCtrl.text.trim(),
      destination: _selectedDestination ?? _destinationCtrl.text.trim().nullIfEmpty,
      description: _descCtrl.text.trim().nullIfEmpty,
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

extension _StringExt on String {
  String? get nullIfEmpty => trim().isEmpty ? null : trim();
}
