import 'dart:io';

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/contact.dart';
import 'add_edit_contact_page.dart';
import 'contact_info_page.dart';
import 'favorites_page.dart'; 
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart'; // for logout

class ContactsPage extends StatefulWidget {
  final int userId;
  const ContactsPage({super.key, required this.userId});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  List<Contact> contacts = [];
  List<int> favoriteIds = [];

  @override
  void initState() {
    super.initState();
    fetchContacts();
  }

  // Fetch contacts
  void fetchContacts() async {
    final response = await ApiService.getContacts(widget.userId);
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      setState(() {
        contacts = data.map((c) => Contact.fromJson(c)).toList();
        // Sort alphabetically by name
        contacts.sort(
          (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
        );
      });
      fetchFavorites(); 
    } else {
      Fluttertoast.showToast(msg: 'Error fetching contacts');
    }
  }

  // Fetch favorites
  void fetchFavorites() async {
    final response = await ApiService.getFavorites(widget.userId);
    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      setState(() {
        favoriteIds = data.cast<int>();
      });
    }
  }

  // Delete contact
  void deleteContact(int id) async {
    final response = await ApiService.deleteContact(id);
    final data = json.decode(response.body);
    Fluttertoast.showToast(msg: data['message']);
    fetchContacts();
  }

  // Toggle favorite
  Future<void> toggleFavorite(Contact contact) async {
    if (favoriteIds.contains(contact.id)) {
      await ApiService.removeFavorite(widget.userId, contact.id!);
      setState(() {
        favoriteIds.remove(contact.id);
      });
    } else {
      await ApiService.addFavorite(widget.userId, contact.id!);
      setState(() {
        favoriteIds.add(contact.id!);
      });
    }
  }

  // Logout
  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.star),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FavoritesPage(userId: widget.userId),
                ),
              ).then((_) {
                // Refresh favorites when coming back
                fetchFavorites();
              });
            },
          ),
          IconButton(icon: const Icon(Icons.logout), onPressed: _logout),
        ],
      ),
      body: contacts.isEmpty
          ? const Center(
              child: Text('No contacts found', style: TextStyle(fontSize: 16)),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final contact = contacts[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    shadowColor: Colors.black12,
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ContactInfoPage(
                              contact: contact,
                              isFavorite: favoriteIds.contains(contact.id),
                              onFavoriteToggle: () => toggleFavorite(contact),
                            ),
                          ),
                        );
                      },
                      leading: CircleAvatar(
                        radius: 25,
                        backgroundImage:
                            contact.profilePic != null &&
                                contact.profilePic!.isNotEmpty
                            ? (contact.profilePic!.startsWith('http')
                                  ? NetworkImage(contact.profilePic!)
                                  : FileImage(File(contact.profilePic!))
                                        as ImageProvider)
                            : null,
                        child:
                            contact.profilePic == null ||
                                contact.profilePic!.isEmpty
                            ? Text(
                                contact.name[0].toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            : null,
                      ),
                      title: Text(
                        contact.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      subtitle: Text(
                        contact.relation != null
                            ? contact.relation!.type[0].toUpperCase() +
                                  contact.relation!.type.substring(1)
                            : "Other",
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(
                              favoriteIds.contains(contact.id)
                                  ? Icons.star
                                  : Icons.star_border,
                              color: Colors.yellow[700],
                            ),
                            onPressed: () => toggleFavorite(contact),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.blueAccent,
                            ),
                            onPressed: () async {
                              final response = await ApiService.getContactById(
                                contact.id!,
                              );
                              if (response.statusCode == 200) {
                                final updatedContact = json.decode(
                                  response.body,
                                );
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AddEditContactPage(
                                      userId: widget.userId,
                                      contact: updatedContact,
                                    ),
                                  ),
                                ).then((_) => fetchContacts());
                              } else {
                                Fluttertoast.showToast(
                                  msg: 'Failed to fetch contact details',
                                );
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.redAccent,
                            ),
                            onPressed: () => deleteContact(contact.id!),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddEditContactPage(userId: widget.userId),
            ),
          ).then((_) => fetchContacts());
        },
      ),
    );
  }
}
