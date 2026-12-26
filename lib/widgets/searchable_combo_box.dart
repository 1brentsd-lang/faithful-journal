import 'package:flutter/material.dart';

import 'package:faithful_journal/theme.dart';

/// A lightweight, reusable searchable combo box built on Flutter's Autocomplete.
///
/// Design goals:
/// - native-feeling text input (no custom cursor/selection behavior)
/// - type-to-filter
/// - optional custom values (e.g., create new topics)
///
/// Notes:
/// - This does not enforce selection from the list when [allowCustom] is true.
/// - Callers can treat [controller.text] as the source of truth.
class SearchableComboBox extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String labelText;
  final String? hintText;
  final List<String> options;
  final bool allowCustom;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onSelected;
  final VoidCallback? onCleared;

  const SearchableComboBox({
    super.key,
    required this.controller,
    required this.labelText,
    required this.options,
    this.focusNode,
    this.hintText,
    this.allowCustom = false,
    this.validator,
    this.onSelected,
    this.onCleared,
  });

  @override
  State<SearchableComboBox> createState() => _SearchableComboBoxState();
}

class _SearchableComboBoxState extends State<SearchableComboBox> {
  FocusNode? _ownedFocusNode;

  static String _norm(String s) => s.trim().toLowerCase();

  Iterable<String> _buildMatches(String query) {
    final q = _norm(query);
    if (q.isEmpty) return const Iterable<String>.empty();

    // Prefer prefix matches, then contains matches, preserving original order.
    final prefix = <String>[];
    final contains = <String>[];
    for (final o in widget.options) {
      final n = _norm(o);
      if (n.startsWith(q)) {
        prefix.add(o);
      } else if (n.contains(q)) {
        contains.add(o);
      }
    }
    return [...prefix, ...contains].take(30);
  }

  @override
  void dispose() {
    _ownedFocusNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    _ownedFocusNode ??= widget.focusNode == null ? FocusNode() : null;
    final focusNode = widget.focusNode ?? _ownedFocusNode!;

    return RawAutocomplete<String>(
      textEditingController: widget.controller,
      focusNode: focusNode,
      displayStringForOption: (o) => o,
      optionsBuilder: (value) => _buildMatches(value.text),
      onSelected: (selection) {
        // Use the platform-default controller behavior (no manual selection changes).
        widget.controller.text = selection;
        widget.onSelected?.call(selection);
        setState(() {});
      },
      fieldViewBuilder: (context, textController, fieldFocusNode, onFieldSubmitted) {
        return TextFormField(
          controller: textController,
          focusNode: fieldFocusNode,
          decoration: InputDecoration(
            labelText: widget.labelText,
            hintText: widget.hintText,
            suffixIcon: textController.text.trim().isEmpty
                ? const Icon(Icons.expand_more)
                : IconButton(
                    tooltip: 'Clear',
                    icon: Icon(Icons.clear, color: cs.onSurfaceVariant),
                    onPressed: () {
                      textController.clear();
                      widget.onCleared?.call();
                      setState(() {});
                    },
                  ),
          ),
          validator: widget.validator,
          onFieldSubmitted: (_) {
            if (!widget.allowCustom) {
              final t = textController.text.trim();
              final match = widget.options.where((o) => _norm(o) == _norm(t)).toList();
              if (match.isNotEmpty) {
                final canonical = match.first;
                textController.text = canonical;
                widget.onSelected?.call(canonical);
              }
            }
            onFieldSubmitted();
          },
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        final optionsList = options.toList(growable: false);
        return Align(
          alignment: Alignment.topLeft,
          child: Material(
            elevation: 0,
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 280),
              margin: const EdgeInsets.only(top: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: cs.outline.withValues(alpha: 0.18)),
              ),
              child: ListView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                itemCount: optionsList.length,
                itemBuilder: (context, index) {
                  final option = optionsList[index];
                  return InkWell(
                    onTap: () => onSelected(option),
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
                      child: Text(option, style: Theme.of(context).textTheme.bodyMedium),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
