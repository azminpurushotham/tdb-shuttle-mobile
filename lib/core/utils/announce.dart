import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// Has TalkBack / VoiceOver read [message] now, wherever focus is, so a
/// result never has to be searched for.
void announce(BuildContext context, String message, {bool assertive = false}) {
  SemanticsService.sendAnnouncement(
    View.of(context),
    message,
    Directionality.of(context),
    assertiveness: assertive ? Assertiveness.assertive : Assertiveness.polite,
  );
}
