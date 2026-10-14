import 'package:flutter/material.dart';

import '../models/profile.dart';
import '../models/session.dart';

/// Tab 3. The profile and the theme mode live above this widget; it gets
/// them as parameters and sends changes up through the callbacks.
class ProfileTab extends StatefulWidget {
  const ProfileTab({
    super.key,
    required this.profile,
    required this.sessions,
    required this.themeMode,
    required this.onProfileChanged,
    required this.onThemeModeChanged,
  });

  final Profile profile;
  final List<Session> sessions;
  final ThemeMode themeMode;
  final ValueChanged<Profile> onProfileChanged;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  @override
  State<ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<ProfileTab> {
  static final _groupPattern = RegExp(r'^[A-Z]{2,4}-\d{4}$');

  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _group = TextEditingController(text: widget.profile.group);

  @override
  void didUpdateWidget(ProfileTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The profile changed from outside (e.g. "Reset data"): show it.
    if (widget.profile.name != oldWidget.profile.name) {
      _name.text = widget.profile.name;
    }
    if (widget.profile.group != oldWidget.profile.group) {
      _group.text = widget.profile.group;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _group.dispose();
    super.dispose();
  }

  String? _validateGroup(String? value) {
    final group = value?.trim() ?? '';
    if (group.isEmpty || _groupPattern.hasMatch(group)) return null;
    return 'Format: IT-2302';
  }

  void _save() {
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;
    widget.onProfileChanged(
      Profile(name: _name.text.trim(), group: _group.text.trim()),
    );
  }

  static String _label(ThemeMode mode) => switch (mode) {
    ThemeMode.system => 'System',
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final me = widget.profile.name.trim();
    // Computed on every build from the shell's list, never stored.
    final lists = me.isEmpty
        ? 0
        : widget.sessions.fold<int>(0, (n, s) => s.contains(me) ? n + 1 : n);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  prefixIcon: Icon(Icons.person_outline),
                  helperText: 'Press enter to save',
                ),
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _save(),
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _group,
                decoration: const InputDecoration(
                  labelText: 'Group',
                  hintText: 'IT-2302',
                  prefixIcon: Icon(Icons.school_outlined),
                ),
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _save(),
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                validator: _validateGroup,
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          me.isEmpty
              ? 'Add your name to join sessions'
              : 'You are on $lists ${lists == 1 ? 'list' : 'lists'}',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 24),
        Text('Theme', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final mode in ThemeMode.values)
              ChoiceChip(
                label: Text(_label(mode)),
                selected: widget.themeMode == mode,
                onSelected: (_) => widget.onThemeModeChanged(mode),
              ),
          ],
        ),
      ],
    );
  }
}
