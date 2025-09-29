import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/contacts_provider.dart';
import '../../../core/models/contacto_model.dart';

class ContactSelector extends StatelessWidget {
  final ContactoModel? selectedContact;
  final Function(ContactoModel) onContactSelected;

  const ContactSelector({
    super.key,
    required this.selectedContact,
    required this.onContactSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<ContactsProvider>(
      builder: (context, contactsProvider, child) {
        if (contactsProvider.isLoading) {
          return Container(
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: const Center(child: CircularProgressIndicator()),
          );
        }

        if (contactsProvider.contactosGuardados.isEmpty) {
          return Container(
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: const Center(
              child: Text(
                'No tienes contactos guardados',
                style: TextStyle(color: Color(0xFF6B7280), fontSize: 16),
              ),
            ),
          );
        }

        return GestureDetector(
          onTap: () =>
              _showContactPicker(context, contactsProvider.contactosGuardados),
          child: Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selectedContact != null
                    ? const Color(0xFF1E3A8A)
                    : const Color(0xFFE5E7EB),
                width: selectedContact != null ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                // Avatar del contacto seleccionado
                if (selectedContact != null) ...[
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFF1E3A8A),
                    backgroundImage:
                        selectedContact!.avatarUrl != null &&
                            selectedContact!.avatarUrl!.isNotEmpty
                        ? NetworkImage(selectedContact!.avatarUrl!)
                        : null,
                    child:
                        selectedContact!.avatarUrl == null ||
                            selectedContact!.avatarUrl!.isEmpty
                        ? Text(
                            selectedContact!.nombres.isNotEmpty
                                ? selectedContact!.nombres[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            '${selectedContact!.nombres} ${selectedContact!.apellidos}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            selectedContact!.email,
                            style: const TextStyle(
                              fontSize: 14,
                              color: Color(0xFF6B7280),
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  const Icon(
                    Icons.person_add,
                    color: Color(0xFF6B7280),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Selecciona un contacto',
                    style: TextStyle(fontSize: 16, color: Color(0xFF6B7280)),
                  ),
                ],
                const Spacer(),
                const Icon(
                  Icons.arrow_drop_down,
                  color: Color(0xFF6B7280),
                  size: 24,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showContactPicker(BuildContext context, List<ContactoModel> contacts) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  const Text(
                    'Seleccionar Contacto',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1F2937),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            // Lista de contactos
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: contacts.length,
                itemBuilder: (context, index) {
                  final contact = contacts[index];
                  final isSelected = selectedContact?.id == contact.id;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: isSelected
                              ? const Color(0xFF1E3A8A)
                              : const Color(0xFFE5E7EB),
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      tileColor: isSelected
                          ? const Color(0xFF1E3A8A).withOpacity(0.1)
                          : Colors.white,
                      leading: CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFF1E3A8A),
                        backgroundImage:
                            contact.avatarUrl != null &&
                                contact.avatarUrl!.isNotEmpty
                            ? NetworkImage(contact.avatarUrl!)
                            : null,
                        child:
                            contact.avatarUrl == null ||
                                contact.avatarUrl!.isEmpty
                            ? Text(
                                contact.nombres.isNotEmpty
                                    ? contact.nombres[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      title: Text(
                        '${contact.nombres} ${contact.apellidos}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? const Color(0xFF1E3A8A)
                              : const Color(0xFF1F2937),
                        ),
                      ),
                      subtitle: Text(
                        contact.email,
                        style: TextStyle(
                          fontSize: 14,
                          color: isSelected
                              ? const Color(0xFF1E3A8A).withOpacity(0.7)
                              : const Color(0xFF6B7280),
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_circle,
                              color: Color(0xFF1E3A8A),
                            )
                          : null,
                      onTap: () {
                        onContactSelected(contact);
                        Navigator.of(context).pop();
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
