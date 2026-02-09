import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/contact.dart';
import '../services/contact_service.dart';
import '../utils/constants.dart';
import '../widgets/contact_card.dart';
import '../widgets/empty_state.dart';
import 'contact_form_screen.dart';

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key});

  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  final ContactService _service = ContactService();

  double _horizontalPadding(double width) {
    if (width >= AppConstants.desktopBreakpoint) {
      return 64;
    }
    if (width >= AppConstants.tabletBreakpoint) {
      return 32;
    }
    return 16;
  }

  Future<void> _openForm({Contact? contact}) async {
    HapticFeedback.selectionClick();
    await Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) {
          return FadeTransition(
            opacity: animation,
            child: ContactFormScreen(contact: contact),
          );
        },
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final offsetAnimation = Tween<Offset>(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    );
  }

  Future<bool> _confirmDelete(Contact contact) async {
    return (await showGeneralDialog<bool>(
          context: context,
          barrierDismissible: true,
          barrierLabel: 'Delete contact',
          transitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (context, animation, secondaryAnimation) {
            return const SizedBox.shrink();
          },
          transitionBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            );
            return ScaleTransition(
              scale: curved,
              child: Opacity(
                opacity: animation.value,
                child: AlertDialog(
                  title: const Text('Delete contact?'),
                  content: Text(
                    'Remove ${contact.name} from your contacts. This action cannot be undone.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              ),
            );
          },
        )) ??
        false;
  }

  void _showSnackBar({required String message, required IconData icon}) {
    final scheme = Theme.of(context).colorScheme;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: scheme.surface),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final horizontalPadding = _horizontalPadding(size.width);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: Text(
          'Contacts',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: RefreshIndicator(
            onRefresh: _service.refresh,
            child: StreamBuilder<List<Contact>>(
              stream: _service.watchContacts(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 240),
                      Center(child: CircularProgressIndicator()),
                    ],
                  );
                }

                if (snapshot.hasError) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      EmptyState(
                        title: 'Something went wrong',
                        message: 'Please check your connection and try again.',
                      ),
                    ],
                  );
                }

                final contacts = snapshot.data ?? [];
                if (contacts.isEmpty) {
                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 120),
                      EmptyState(
                        title: 'No contacts yet',
                        message:
                            'Add your first contact to keep everything organized.',
                      ),
                    ],
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: contacts.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    return Dismissible(
                      key: ValueKey(contact.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.error,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.delete_outline,
                          color: Colors.white,
                        ),
                      ),
                      confirmDismiss: (_) async {
                        final shouldDelete = await _confirmDelete(contact);
                        if (shouldDelete) {
                          HapticFeedback.lightImpact();
                        }
                        return shouldDelete;
                      },
                      onDismissed: (_) async {
                        await _service.deleteContact(contact.id);
                        _showSnackBar(
                          message: 'Contact deleted',
                          icon: Icons.check_circle,
                        );
                      },
                      child: ContactCard(
                        contact: contact,
                        onTap: () => _openForm(contact: contact),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            12,
            horizontalPadding,
            16,
          ),
          child: FilledButton.icon(
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add),
            label: const Text('Add Contact'),
          ),
        ),
      ),
    );
  }
}
