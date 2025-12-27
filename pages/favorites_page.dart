import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/contact.dart';
import '../widgets/contact_tile.dart';
import 'contact_info_page.dart';
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';

class FavoritesPage extends StatefulWidget {
  final int userId;
  const FavoritesPage({super.key, required this.userId});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<Contact> favoriteContacts = [];

  @override
  void initState() {
    super.initState();
    fetchFavorites();
  }

  Future<void> fetchFavorites() async {
    try {
      // Fetch all contacts
      final responseContacts = await ApiService.getContacts(widget.userId);
      final responseFavorites = await ApiService.getFavorites(widget.userId);

      if (responseContacts.statusCode == 200 &&
          responseFavorites.statusCode == 200) {
        final contactsData = json.decode(responseContacts.body) as List;
        final favoritesData = json.decode(responseFavorites.body) as List;

        final allContacts = contactsData
            .map((c) => Contact.fromJson(c))
            .toList();

        setState(() {
          favoriteContacts = allContacts
              .where((contact) => favoritesData.contains(contact.id))
              .toList();
          // Optional: Sort alphabetically by name
          favoriteContacts.sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );
        });
      } else {
        Fluttertoast.showToast(msg: 'Error fetching favorites');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    }
  }

  Future<void> toggleFavorite(Contact contact) async {
    try {
      final isFavorite = favoriteContacts.any((c) => c.id == contact.id);
      if (isFavorite) {
        await ApiService.removeFavorite(widget.userId, contact.id!);
      } else {
        await ApiService.addFavorite(widget.userId, contact.id!);
      }
      fetchFavorites(); // refresh the page
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error updating favorite: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Contacts'),
        backgroundColor: Colors.blueAccent,
      ),
      body: favoriteContacts.isEmpty
          ? const Center(child: Text('No favorite contacts found'))
          : ListView.builder(
              itemCount: favoriteContacts.length,
              itemBuilder: (context, index) {
                final contact = favoriteContacts[index];
                return ContactTile(
                  
                  contact: contact,
                  isFavorite: true,
                  onFavoriteToggle: () => toggleFavorite(contact),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ContactInfoPage(
                          contact: contact,
                          isFavorite: true,
                          onFavoriteToggle: () => toggleFavorite(contact),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
