import 'package:material_ui/material_ui.dart';

/// A form field with its label above it instead of inside the border.
///
/// A floating label is one line and is cut off for long labels at large
/// font sizes (Malayalam at 200 % especially); this one wraps. The label is
/// merged into the field's semantics node, so TalkBack still reads
/// the label followed by "edit box".
class LabeledField extends StatelessWidget {
  const LabeledField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// An app bar whose title may take two lines and whose height grows with
/// the font size, so long titles are not cut off at large sizes.
PreferredSizeWidget titleBar(BuildContext context, String title) {
  final scale = (MediaQuery.textScalerOf(context).scale(20) / 20).clamp(1, 2);
  return AppBar(
    toolbarHeight: kToolbarHeight * scale,
    title: Text(title, maxLines: 2, softWrap: true),
  );
}

/// A page title in the body, where it can wrap to any number of lines at
/// large font sizes (an app bar title cannot). Marked as a heading.
class PageHeading extends StatelessWidget {
  const PageHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      // Names the screen for TalkBack, as an app bar title would.
      namesRoute: true,
      child: Text(title, style: Theme.of(context).textTheme.headlineSmall),
    );
  }
}
