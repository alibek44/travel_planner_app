import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'package:travel_planner_app/features/planning/domain/entities/plan_item_entity.dart';
import 'package:travel_planner_app/features/planning/presentation/providers/planning_providers.dart';

class ItineraryItemScreen extends ConsumerStatefulWidget {
  const ItineraryItemScreen({
    super.key,
    required this.tripId,
    this.item,
  });

  final String tripId;
  final PlanItemEntity? item;

  @override
  ConsumerState<ItineraryItemScreen> createState() =>
      _ItineraryItemScreenState();
}

class _ItineraryItemScreenState
    extends ConsumerState<ItineraryItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _costCtrl = TextEditingController();

  PlanItemType _type = PlanItemType.other;
  DateTime _date = DateTime.now();
  TimeOfDay _time = TimeOfDay.now();
  String _currency = 'USD';

  static const _uuid = Uuid();
  static const _currencies = ['USD', 'EUR', 'GBP', 'JPY', 'AUD'];

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    if (item != null) {
      _titleCtrl.text = item.title;
      _locationCtrl.text = item.location ?? '';
      _notesCtrl.text = item.notes ?? '';
      _durationCtrl.text = item.durationMinutes?.toString() ?? '';
      _costCtrl.text = item.cost?.toString() ?? '';
      _type = item.type;
      _date = item.date;
      _time = TimeOfDay(hour: item.date.hour, minute: item.date.minute);
      _currency = item.currency;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _locationCtrl.dispose();
    _notesCtrl.dispose();
    _durationCtrl.dispose();
    _costCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 5)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final dateTime = DateTime(
      _date.year,
      _date.month,
      _date.day,
      _time.hour,
      _time.minute,
    );

    final item = PlanItemEntity(
      id: widget.item?.id ?? _uuid.v4(),
      tripId: widget.tripId,
      title: _titleCtrl.text.trim(),
      date: dateTime,
      location: _locationCtrl.text.trim().isEmpty
          ? null
          : _locationCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty
          ? null
          : _notesCtrl.text.trim(),
      type: _type,
      durationMinutes: int.tryParse(_durationCtrl.text.trim()),
      cost: double.tryParse(_costCtrl.text.trim()),
      currency: _currency,
    );

    final notifier = ref.read(planningNotifierProvider.notifier);
    if (_isEditing) {
      await notifier.updateItem(item);
    } else {
      await notifier.createItem(item);
    }

    if (mounted && !ref.read(planningNotifierProvider).hasError) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<void>>(planningNotifierProvider, (_, next) {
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

    final isLoading =
        ref.watch(planningNotifierProvider).isLoading;
    final cs = Theme.of(context).colorScheme;
    final dateFmt = DateFormat('MMM d, y');
    final timeFmt = DateFormat('HH:mm');
    final combinedDateTime = DateTime(
        _date.year, _date.month, _date.day, _time.hour, _time.minute);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit item' : 'New item'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
                horizontal: 24, vertical: 16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Title ───────────────────────────────────────
                    TextFormField(
                      controller: _titleCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Title *',
                        prefixIcon: Icon(Icons.edit_outlined),
                      ),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'Title is required.'
                              : null,
                      autovalidateMode:
                          AutovalidateMode.onUserInteraction,
                    ),
                    const SizedBox(height: 16),

                    // ── Type ─────────────────────────────────────────
                    DropdownButtonFormField<PlanItemType>(
                      initialValue: _type,
                      decoration: const InputDecoration(
                        labelText: 'Type',
                        prefixIcon:
                            Icon(Icons.category_outlined),
                      ),
                      items: PlanItemType.values
                          .map((t) => DropdownMenuItem(
                                value: t,
                                child: Text(_labelForType(t)),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _type = v);
                      },
                    ),
                    const SizedBox(height: 16),

                    // ── Date + Time ──────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: _pickDate,
                            borderRadius:
                                BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Date *',
                                prefixIcon: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18),
                              ),
                              child: Text(
                                dateFmt.format(_date),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: InkWell(
                            onTap: _pickTime,
                            borderRadius:
                                BorderRadius.circular(12),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Time *',
                                prefixIcon: Icon(
                                    Icons.access_time_outlined,
                                    size: 18),
                              ),
                              child: Text(
                                timeFmt.format(combinedDateTime),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Location ─────────────────────────────────────
                    TextFormField(
                      controller: _locationCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Location',
                        prefixIcon:
                            Icon(Icons.place_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ── Duration + Cost ──────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _durationCtrl,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Duration (min)',
                              prefixIcon: Icon(
                                  Icons.timer_outlined),
                            ),
                            validator: (v) {
                              if (v != null &&
                                  v.isNotEmpty &&
                                  int.tryParse(v) == null) {
                                return 'Enter a number.';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _costCtrl,
                            keyboardType:
                                const TextInputType.numberWithOptions(
                                    decimal: true),
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Cost',
                              prefixIcon: Icon(
                                  Icons.attach_money_outlined),
                            ),
                            validator: (v) {
                              if (v != null &&
                                  v.isNotEmpty &&
                                  double.tryParse(v) == null) {
                                return 'Enter a number.';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Currency ─────────────────────────────────────
                    DropdownButtonFormField<String>(
                      initialValue: _currency,
                      decoration: const InputDecoration(
                        labelText: 'Currency',
                        prefixIcon:
                            Icon(Icons.currency_exchange_outlined),
                      ),
                      items: _currencies
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(c),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _currency = v);
                      },
                    ),
                    const SizedBox(height: 16),

                    // ── Notes ────────────────────────────────────────
                    TextFormField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        labelText: 'Notes',
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 48),
                          child: Icon(Icons.notes_outlined),
                        ),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 32),

                    // ── Submit ───────────────────────────────────────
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
                          : Text(_isEditing
                              ? 'Save changes'
                              : 'Add item'),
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

  String _labelForType(PlanItemType type) => switch (type) {
        PlanItemType.activity => 'Activity',
        PlanItemType.accommodation => 'Accommodation',
        PlanItemType.transport => 'Transport',
        PlanItemType.meal => 'Meal',
        PlanItemType.other => 'Other',
      };
}
