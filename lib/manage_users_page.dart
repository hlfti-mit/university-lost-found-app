import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManageUsersPage extends StatelessWidget {
  const ManageUsersPage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Manage Users")),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .snapshots(),

        builder: (context, snapshot) {

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final users = snapshot.data!.docs;

          return ListView.builder(
            itemCount: users.length,

            itemBuilder: (context, index) {

              var user = users[index];

              return ListTile(
                title: Text(user['email'] ?? "No Email"),
                subtitle: Text(user['role'] ?? "user"),

                trailing: Row(
                  mainAxisSize: MainAxisSize.min,

                  children: [

                    IconButton(
                      icon: const Icon(Icons.admin_panel_settings),
                      onPressed: () {

                        FirebaseFirestore.instance
                            .collection("users")
                            .doc(user.id)
                            .update({
                          "role": "admin"
                        });

                      },
                    ),

                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () {

                        FirebaseFirestore.instance
                            .collection("users")
                            .doc(user.id)
                            .delete();

                      },
                    ),

                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}