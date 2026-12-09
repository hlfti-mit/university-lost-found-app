import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactAdminPage extends StatelessWidget {
  const ContactAdminPage({super.key});

  Future<void> callAdmin(String phone) async {

    final Uri uri = Uri.parse("tel:$phone");

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else {
      throw "Could not call $phone";
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Contact Admin"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .where("role", isEqualTo: "admin")
            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text("No admin available"),
            );
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,

            itemBuilder: (context, index) {

              var doc = snapshot.data!.docs[index];
              var data = doc.data() as Map<String, dynamic>;

              String name = data["name"] ?? "Admin";
              String phone = data["phone"] ?? "";

              return Card(
                margin: const EdgeInsets.all(10),

                child: ListTile(
                  leading: const Icon(Icons.admin_panel_settings),

                  title: Text(name),

                  subtitle: Text(phone.isEmpty ? "No phone" : phone),

                  trailing: IconButton(
                    icon: const Icon(Icons.phone, color: Colors.green),

                    onPressed: phone.isEmpty
                        ? null
                        : () {
                            callAdmin(phone);
                          },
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