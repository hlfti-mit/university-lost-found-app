import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddItemPage extends StatefulWidget {
  final String collectionName; // e.g., "lost_items" or "found_items"
  final String type;           // "lost" or "found"

  const AddItemPage({
    super.key,
    required this.collectionName,
    required this.type,
  });

  @override
  State<AddItemPage> createState() => _AddItemPageState();
}

class _AddItemPageState extends State<AddItemPage> {
  File? imageFile;
  final TextEditingController itemNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();

  final ImagePicker picker = ImagePicker();

  // PICK IMAGE
  Future<void> pickImage() async {
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);

    if (pickedImage != null) {
      setState(() {
        imageFile = File(pickedImage.path);
      });
    }
  }

  // UPLOAD IMAGE TO FIREBASE STORAGE
  Future<String?> uploadImage() async {
    if (imageFile == null) return null;

    String fileName = DateTime.now().millisecondsSinceEpoch.toString();

    Reference ref = FirebaseStorage.instance.ref().child("items/$fileName.jpg");
    UploadTask uploadTask = ref.putFile(imageFile!);
    TaskSnapshot snapshot = await uploadTask;

    return await snapshot.ref.getDownloadURL();
  }

  // SAVE ITEM TO FIRESTORE
  Future<void> submitItem() async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User not logged in")),
      );
      return;
    }

    if (itemNameController.text.isEmpty || locationController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter item name and location")),
      );
      return;
    }

    try {
      String? imageUrl = await uploadImage();

      // ✅ FIRESTORE SAVE (CORRECT STRUCTURE
await FirebaseFirestore.instance.collection("items").add({
  "itemName": itemNameController.text.trim(),
  "description": descriptionController.text.trim(),
  "location": locationController.text.trim(),
  "imageUrl": imageUrl ?? "",
  "userId": user.uid,
  "userEmail": user.email,
  "type": widget.type, // "lost" or "found"
  "status": "active",   // ⭐ FIX #1 (IMPORTANT)
  "createdAt": FieldValue.serverTimestamp(),
});

/// 🔔 CREATE NOTIFICATION
await FirebaseFirestore.instance.collection("notifications").add({
  "title": "${widget.type.capitalize()} Item Added",
  "message": "${itemNameController.text} was reported ${widget.type}",
  "createdAt": FieldValue.serverTimestamp(),
});
      ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(content: Text("Item added successfully")),
);

Navigator.pop(context); // 👈 IMPORTANT: return to previous page

      // Clear form
      itemNameController.clear();
      descriptionController.clear();
      locationController.clear();

      setState(() {
        imageFile = null;
      });

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Add ${widget.type.capitalize()} Item"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: itemNameController,
                decoration: const InputDecoration(
                  labelText: "Item Name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: locationController,
                decoration: const InputDecoration(
                  labelText: "Location",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              imageFile != null
                  ? Image.file(imageFile!, height: 150)
                  : const Text("No image selected"),

              const SizedBox(height: 10),

              ElevatedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.image),
                label: const Text("Pick Image"),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: submitItem,
                  child: const Text("Submit Item"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Extension to capitalize first letter
extension StringCasingExtension on String {
  String capitalize() => '${this[0].toUpperCase()}${substring(1)}';
}