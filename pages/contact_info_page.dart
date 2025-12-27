import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/contact.dart';

class ContactInfoPage extends StatefulWidget {
  final Contact contact;
  final bool isFavorite;
  final Future<void> Function()? onFavoriteToggle;
  final File? localImageFile;

  const ContactInfoPage({
    super.key,
    required this.contact,
    this.isFavorite = false,
    this.onFavoriteToggle,
    this.localImageFile,
  });

  @override
  State<ContactInfoPage> createState() => _ContactInfoPageState();
}

class _ContactInfoPageState extends State<ContactInfoPage> {
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  void _toggleFavorite() async {
    if (widget.onFavoriteToggle != null) {
      await widget.onFavoriteToggle!();
      setState(() {
        _isFavorite = !_isFavorite;
      });
    }
  }

  Future<void> _launchDialer(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final Uri uri = Uri(scheme: 'tel', path: cleaned);
    if (!await launchUrl(uri)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not launch dialer')));
    }
  }

  Future<void> _launchEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {
        'subject': 'Hello',
        'body': 'Hi ${widget.contact.name},',
      },
    );
    if (!await launchUrl(emailUri)) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open email app')));
    }
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? imageProvider;

    if (widget.localImageFile != null) {
      imageProvider = FileImage(widget.localImageFile!);
    } else {
      final file = File(widget.contact.profilePic!);
      if (file.existsSync()) {
        imageProvider = FileImage(file);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact Info'),
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.star : Icons.star_border,
              color: Colors.yellow,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          children: [
            // Profile picture
            CircleAvatar(
              radius: 75,
              backgroundImage: imageProvider,
              child: imageProvider == null
                  ? Text(
                      widget.contact.name.isNotEmpty
                          ? widget.contact.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        fontSize: 50,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : null,
            ),
            const SizedBox(height: 20),
            // Name
            Text(
              widget.contact.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 30),

            // Contact info cards
            _buildInfoCard(
              icon: Icons.phone,
              label: "Phone",
              value: widget.contact.phone ?? "No phone",
              onTap: widget.contact.phone != null
                  ? () => _launchDialer(widget.contact.phone!)
                  : null,
              color: Colors.green,
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              icon: Icons.email,
              label: "Email",
              value: widget.contact.email ?? "No email",
              onTap: widget.contact.email != null
                  ? () => _launchEmail(widget.contact.email!)
                  : null,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            _buildInfoCard(
              icon: Icons.group,
              label: "Relation",
              value:
                  widget.contact.relation != null &&
                      widget.contact.relation!.type.isNotEmpty
                  ? widget.contact.relation!.type[0].toUpperCase() +
                        widget.contact.relation!.type.substring(1)
                  : "Other",
              color: Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
    Color color = Colors.blueAccent,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        shadowColor: Colors.black12,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(shape: BoxShape.circle),
                padding: const EdgeInsets.all(12),
                child: Icon(icon, size: 28, color: color),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      value,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.arrow_forward_ios,
                  size: 18,
                  color: Colors.grey,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
