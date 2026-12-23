import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../l10n/locale_controller.dart';

/// App bar action that switches English ⇄ Malayalam. It shows the other
/// language's name in its own script, so a pilgrim who cannot read the
/// current language still finds it.
class LanguageButton extends ConsumerWidget {
  const LanguageButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      excludeSemantics: true,
      label: l10n.switchLanguage,
      onTap: () => _toggle(context, ref),
      child: TextButton.icon(
        key: const Key('language-button'),
        onPressed: () => _toggle(context, ref),
        icon: const Icon(Icons.translate),
        label: Text(l10n.otherLanguageName),
      ),
    );
  }

  void _toggle(BuildContext context, WidgetRef ref) =>
      ref.read(localeProvider.notifier).toggle(Localizations.localeOf(context));
}
