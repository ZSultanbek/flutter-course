import 'package:flutter/material.dart';

import '../models/session.dart';
import '../utils/format.dart';

/// One screen for "new" and "edit". Returns the saved Session through pop.
class SessionFormScreen extends StatefulWidget {
  const SessionFormScreen({super.key, this.session});

  final Session? session;

  @override
  State<SessionFormScreen> createState() => _SessionFormScreenState();
}

class _SessionFormScreenState extends State<SessionFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final Session _initial = widget.session ?? Session.empty();
  bool get _isNew => widget.session == null;

  late final _title = TextEditingController(text: _initial.title);
  late final _location = TextEditingController(text: _initial.location);
  late final _slots = TextEditingController(text: '${_initial.slots}');
  late final _brief = TextEditingController(text: _initial.brief ?? '');
  late final _dateText = TextEditingController(
    text: switch (_date) {
      final d? => formatDate(d),
      null => '',
    },
  );
  late final _timeText = TextEditingController(
    text: switch (_time) {
      final t? => formatTime(t.hour, t.minute),
      null => '',
    },
  );

  final _titleFocus = FocusNode();
  final _locationFocus = FocusNode();
  final _slotsFocus = FocusNode();
  final _briefFocus = FocusNode();

  // A new session starts with no stage, date or time: the user must pick.
  late Stage? _stage = widget.session?.stage;
  late bool _remote = _initial.remote;
  late DateTime? _date = _dateOf(widget.session);
  late TimeOfDay? _time = _timeOf(widget.session);
  bool _saving = false;

  static DateTime? _dateOf(Session? s) =>
      s == null ? null : DateUtils.dateOnly(s.startsAt);
  static TimeOfDay? _timeOf(Session? s) =>
      s == null ? null : TimeOfDay.fromDateTime(s.startsAt);

  /// Date and time combined into one DateTime, once both are picked.
  DateTime? get _startsAt => switch ((_date, _time)) {
    (final d?, final t?) => DateTime(d.year, d.month, d.day, t.hour, t.minute),
    _ => null,
  };

  /// Current values vs. the ones the form opened with.
  bool get _dirty =>
      _title.text != _initial.title ||
      _stage != widget.session?.stage ||
      _remote != _initial.remote ||
      _location.text != _initial.location ||
      _slots.text != '${_initial.slots}' ||
      _date != _dateOf(widget.session) ||
      _time != _timeOf(widget.session) ||
      _brief.text != (_initial.brief ?? '');

  @override
  void dispose() {
    for (final c in [_title, _location, _slots, _brief, _dateText, _timeText]) {
      c.dispose();
    }
    for (final f in [_titleFocus, _locationFocus, _slotsFocus, _briefFocus]) {
      f.dispose();
    }
    super.dispose();
  }

  // ---- validators: null means valid, a String is the message ----

  String? _validateTitle(String? value) {
    final title = value?.trim() ?? '';
    if (title.length < 3) return 'At least 3 characters';
    if (title.length > 60) return 'At most 60 characters';
    return null;
  }

  String? _validateStage(Stage? value) => value == null ? 'Pick a stage' : null;

  String? _validateLocation(String? value) {
    final location = value?.trim() ?? '';
    if (location.isEmpty) {
      return _remote ? 'Add a session link' : 'Add a studio';
    }
    if (_remote && !location.contains('://')) return 'A link must contain ://';
    return null;
  }

  String? _validateSlots(String? value) {
    final slots = int.tryParse(value?.trim() ?? '');
    if (slots == null) return 'Enter a whole number';
    if (slots < 1 || slots > 500) return 'Between 1 and 500';
    if (slots < _initial.count) {
      return '${_initial.count} producers have already joined';
    }
    return null;
  }

  String? _validateDate(String? _) => _date == null ? 'Pick a date' : null;

  String? _validateTime(String? _) {
    if (_time == null) return 'Pick a time';
    final startsAt = _startsAt;
    if (_isNew && startsAt != null && startsAt.isBefore(DateTime.now())) {
      return 'Must be in the future';
    }
    return null;
  }

  // ---- pickers: Cancel returns null and keeps the old value ----

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      _dateText.text = formatDate(picked);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 12, minute: 0),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _time = picked;
      _timeText.text = formatTime(picked.hour, picked.minute);
    });
  }

  Session _result() {
    final brief = _brief.text.trim();
    return _initial.copyWith(
      title: _title.text.trim(),
      stage: _stage,
      startsAt: _startsAt,
      slots: int.tryParse(_slots.text.trim()),
      remote: _remote,
      location: _location.text.trim(),
      brief: () => brief.isEmpty ? null : brief,
    );
  }

  Future<void> _save() async {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(seconds: 1)); // pretend to save
    if (!mounted) return;
    Navigator.of(context).pop(_result());
  }

  void _unfocus(PointerDownEvent _) =>
      FocusManager.instance.primaryFocus?.unfocus();

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return; // clean form: the pop already happened
        final discard = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Discard changes?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('Keep editing'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text('Discard'),
              ),
            ],
          ),
        );
        if (discard == true && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(_isNew ? 'New session' : 'Edit session')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          // The controllers already hold the new text; rebuild so canPop
          // sees the change.
          onChanged: () => setState(() {}),
          // A Column in a SingleChildScrollView builds every field, so
          // validate() reaches all of them (a ListView would skip the
          // ones scrolled out of view).
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _title,
                  focusNode: _titleFocus,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'Track - what happens in this session',
                  ),
                  maxLength: 60,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  onEditingComplete: _locationFocus.requestFocus,
                  onTapOutside: _unfocus,
                  validator: _validateTitle,
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<Stage>(
                  initialValue: _stage,
                  decoration: const InputDecoration(labelText: 'Stage'),
                  items: [
                    for (final stage in Stage.values)
                      DropdownMenuItem(
                        value: stage,
                        child: Row(
                          children: [
                            Icon(stage.icon),
                            const SizedBox(width: 12),
                            Text(stage.label),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (value) => setState(() => _stage = value),
                  validator: _validateStage,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Remote session'),
                  subtitle: const Text('The location becomes a link'),
                  value: _remote,
                  onChanged: (value) => setState(() => _remote = value),
                ),
                TextFormField(
                  controller: _location,
                  focusNode: _locationFocus,
                  decoration: InputDecoration(
                    labelText: _remote ? 'Session link' : 'Studio',
                    prefixIcon: Icon(
                      _remote ? Icons.link : Icons.place_outlined,
                    ),
                  ),
                  keyboardType: _remote
                      ? TextInputType.url
                      : TextInputType.text,
                  textInputAction: TextInputAction.next,
                  onEditingComplete: _slotsFocus.requestFocus,
                  onTapOutside: _unfocus,
                  validator: _validateLocation,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _slots,
                  focusNode: _slotsFocus,
                  decoration: const InputDecoration(
                    labelText: 'Producer slots',
                    prefixIcon: Icon(Icons.group_outlined),
                  ),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  onEditingComplete: _briefFocus.requestFocus,
                  onTapOutside: _unfocus,
                  validator: _validateSlots,
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _dateText,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Date',
                          prefixIcon: Icon(Icons.event),
                        ),
                        onTap: _pickDate,
                        validator: _validateDate,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _timeText,
                        readOnly: true,
                        decoration: const InputDecoration(
                          labelText: 'Time',
                          prefixIcon: Icon(Icons.schedule),
                        ),
                        onTap: _pickTime,
                        validator: _validateTime,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _brief,
                  focusNode: _briefFocus,
                  decoration: const InputDecoration(
                    labelText: 'Brief (optional)',
                    prefixIcon: Icon(Icons.notes),
                  ),
                  minLines: 1,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.done,
                  onTapOutside: _unfocus,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
