import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'dart:convert';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class AddEditContactPage extends StatefulWidget {
  final int userId;
  final Map? contact;
  const AddEditContactPage({super.key, required this.userId, this.contact});

  @override
  State<AddEditContactPage> createState() => _AddEditContactPageState();
}

class _AddEditContactPageState extends State<AddEditContactPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  final List<String> relations = ['family', 'work', 'friend', 'other'];
  String? selectedRelation;

  @override
  void initState() {
    super.initState();

    if (widget.contact != null) {
      nameController.text = widget.contact!['name'] ?? '';
      emailController.text = widget.contact!['email'] ?? '';
      phoneController.text = widget.contact!['phone'] ?? '';

      String? backendRelation = widget.contact!['relation'];
      if (backendRelation != null &&
          relations.contains(backendRelation.toLowerCase())) {
        selectedRelation = backendRelation.toLowerCase();
      } else {
        selectedRelation = 'other';
      }

      if (widget.contact!['profile_pic'] != null &&
          widget.contact!['profile_pic'] != '') {
        _imageFile = File(widget.contact!['profile_pic']);
      }
    } else {
      selectedRelation = 'other';
    }
  }

  Future<void> pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void saveContact() async {
    if (!_formKey.currentState!.validate()) return;

    final contactData = {
      'user_id': widget.userId,
      'name': nameController.text,
      'email': emailController.text,
      'phone': phoneController.text,
      'relation': selectedRelation ?? 'other',
      'profile_pic': _imageFile?.path ?? '',
    };

    if (widget.contact == null) {
      final response = await ApiService.addContact(contactData);
      final data = json.decode(response.body);
      Fluttertoast.showToast(msg: data['message']);
    } else {
      final response = await ApiService.editContact(
        widget.contact!['id'],
        contactData,
      );
      final data = json.decode(response.body);
      Fluttertoast.showToast(msg: data['message']);
    }

    Navigator.pop(context);
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Email is required';
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) return 'Enter a valid email';
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.isEmpty) return 'Phone number is required';
    final phoneRegex = RegExp(r'^[0-9]{6,15}$');
    if (!phoneRegex.hasMatch(value)) return 'Enter a valid phone number';
    return null;
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(
            labelText: label,
            border: InputBorder.none,
          ),
          keyboardType: keyboardType,
          validator: validator,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.contact == null ? 'Add Contact' : 'Edit Contact'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: pickImage,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.blue[100],
                  backgroundImage: _imageFile != null
                      ? FileImage(_imageFile!)
                      : null,
                  child: _imageFile == null
                      ? const Icon(
                          Icons.add_a_photo,
                          size: 50,
                          color: Colors.blue,
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              buildTextField(
                controller: nameController,
                label: 'Name',
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Name is required';
                  return null;
                },
              ),
              buildTextField(
                controller: emailController,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                validator: validateEmail,
              ),
              buildTextField(
                controller: phoneController,
                label: 'Phone',
                keyboardType: TextInputType.phone,
                validator: validatePhone,
              ),
              const SizedBox(height: 10),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: DropdownButtonFormField<String>(
                    value: selectedRelation,
                    items: relations
                        .map(
                          (rel) => DropdownMenuItem(
                            value: rel,
                            child: Text(
                              rel[0].toUpperCase() + rel.substring(1),
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (val) {
                      setState(() => selectedRelation = val);
                    },
                    decoration: const InputDecoration(
                      labelText: "Relation",
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: saveContact,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    widget.contact == null ? 'Add Contact' : 'Save Changes',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
