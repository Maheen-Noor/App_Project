import 'package:flutter/material.dart';

import '../../core/parity.dart';
import '../../data/pakistan_universities.dart';

/// Searchable Pakistan university selector used at signup and in
/// profile editing. Selecting a row stores the university name in
/// [controller]; typing an unlisted institute remains allowed.
class PakistanUniversityField extends StatelessWidget {
  const PakistanUniversityField({
    super.key,
    required this.controller,
    this.label = 'University (optional)',
    this.validator,
    this.helperText,
  });

  final TextEditingController controller;
  final String label;
  final FormFieldValidator<String>? validator;
  final String? helperText;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Autocomplete<PakistanUniversity>(
        initialValue: TextEditingValue(text: controller.text),
        displayStringForOption: (u) => u.name,
        optionsBuilder: (value) => searchPakistanUniversities(value.text),
        onSelected: (u) {
          controller.text = u.name;
          controller.selection = TextSelection.collapsed(
            offset: controller.text.length,
          );
        },
        fieldViewBuilder: (context, textController, focusNode, onSubmit) {
          // Keep the caller's controller as the source of truth for
          // form submission while Autocomplete owns its text field.
          if (textController.text != controller.text) {
            textController.value = TextEditingValue(
              text: controller.text,
              selection: TextSelection.collapsed(
                offset: controller.text.length,
              ),
            );
          }
          return TextFormField(
            controller: textController,
            focusNode: focusNode,
            maxLength: Limits.institute,
            validator: validator,
            onChanged: (value) => controller.text = value,
            onFieldSubmitted: (_) => onSubmit(),
            decoration: InputDecoration(
              labelText: label,
              hintText: 'Search university or city',
              helperText: helperText,
              prefixIcon: const Icon(Icons.account_balance_outlined),
              suffixIcon: const Icon(Icons.arrow_drop_down),
              border: const OutlineInputBorder(),
              isDense: true,
            ),
          );
        },
        optionsViewBuilder: (context, onSelected, options) {
          return Align(
            alignment: Alignment.topLeft,
            child: Material(
              elevation: 6,
              borderRadius: BorderRadius.circular(12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  itemCount: options.length,
                  itemBuilder: (context, index) {
                    final university = options.elementAt(index);
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.school_outlined),
                      title: Text(university.name),
                      subtitle: Text(
                        '${university.city} · @${university.studentEmailDomain}',
                      ),
                      onTap: () => onSelected(university),
                    );
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
