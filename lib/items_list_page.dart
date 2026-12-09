import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ItemsListPage extends StatelessWidget {
  final String type;

  const ItemsListPage({super.key, required this.type});

  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: Text("${type[0].toUpperCase()}${type.substring(1)} Items"),
      ),

      body: StreamBuilder<QuerySnapshot>(

        stream: FirebaseFirestore.instance
            .collection("items")
            .where("type", isEqualTo: type)
            .where("status", isEqualTo: "active")
            .orderBy("createdAt", descending: true)
            .snapshots(),

        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No items found"));
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {

              final data = docs[index].data() as Map<String, dynamic>;

              return Card(
                margin: const EdgeInsets.all(10),

                child: ListTile(

                  leading: (data["imageUrl"] ?? "").toString().isNotEmpty
                      ? Image.network(data["imageUrl"], width: 60, fit: BoxFit.cover)
                      : const Icon(Icons.image),

                  title: Text(data["itemName"] ?? "No name"),

                  subtitle: Text(
                    "Description: ${data["description"] ?? ""}\n"
                    "Location: ${data["location"] ?? ""}",
                  ),

                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),

                    onPressed: () async {

                      await FirebaseFirestore.instance
                          .collection("items")
                          .doc(docs[index].id)
                          .delete();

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