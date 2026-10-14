import 'models/profile.dart';
import 'models/session.dart';

abstract final class Routes {
  static const home = '/';
  static const detail = '/session';
  static const form = '/session/form';
}

/// What the detail screen needs: the session to show, who "You" is, and
/// callbacks to send changes back up to the shell.
class DetailArgs {
  const DetailArgs({
    required this.session,
    required this.profile,
    required this.onChanged,
    required this.onDeleted,
    required this.onShowProfile,
  });

  final Session session;
  final Profile profile;
  final void Function(Session) onChanged;
  final void Function(Session) onDeleted;
  final void Function() onShowProfile;
}

/// The form edits [session], or creates a new one when it is null.
class FormArgs {
  const FormArgs({this.session});

  final Session? session;
}
