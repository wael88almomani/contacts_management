import 'package:flutter/material.dart';
import '../models/contact.dart';

class ContactTypeSegmentedControl extends StatelessWidget {
  final ContactType selected;
  final ValueChanged<ContactType> onChanged;

  const ContactTypeSegmentedControl({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final segments = [ContactType.personal, ContactType.work]
        .map(
          (type) => ButtonSegment<ContactType>(
            value: type,
            label: Text(type.label),
            icon: Icon(type.icon),
          ),
        )
        .toList();

    return SegmentedButton<ContactType>(
      segments: segments,
      selected: {selected},
      showSelectedIcon: false,
      onSelectionChanged: (values) {
        if (values.isNotEmpty) {
          onChanged(values.first);
        }
      },
    );
  }
}
