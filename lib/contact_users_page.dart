import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsersPage extends StatelessWidget {
  const ContactUsersPage({super.key});

  Future<void> callUser(String phone) async {
    final Uri uri = Uri.parse("tel:$phone");
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Contact Users")),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .where("role", isEqualTo: "user")
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            itemCount: snapshot.data!.docs.length,

            itemBuilder: (context, index) {

              var doc = snapshot.data!.docs[index];
              var data = doc.data() as Map<String, dynamic>;

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.person),

                  title: Text(data["name"] ?? "User"),

                  subtitle: Text(data["phone"] ?? "No phone"),

                  trailing: IconButton(
                    icon: const Icon(Icons.phone),
                    onPressed: () {
                      callUser(data["phone"]);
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