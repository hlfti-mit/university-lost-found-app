import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'pages/add_item_page.dart';
import 'search_items_page.dart';
import 'items_list_page.dart';
import 'contact_admin_page.dart';
import 'admin_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<bool> isAdmin() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return false;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .get();

    final data = doc.data();

    if (data == null) return false;

    return data["role"] == "admin";
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Lost & Found System"),
        actions: [

          // 🔐 LOGOUT
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),

        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          // 👤 USER EMAIL
          Text(
            "Welcome: ${user?.email ?? ''}",
            style: const TextStyle(fontSize: 16),
          ),

          const SizedBox(height: 20),

          // 🟥 ADD LOST ITEM
          ElevatedButton.icon(
            icon: const Icon(Icons.report),
            label: const Text("Add Lost Item"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddItemPage(
                    collectionName: "items",
                    type: "lost",
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // 🟩 ADD FOUND ITEM
          ElevatedButton.icon(
            icon: const Icon(Icons.search),
            label: const Text("Add Found Item"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const AddItemPage(             
                  collectionName: "items",
                    type: "found",
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // 📄 VIEW LOST ITEMS
          ElevatedButton.icon(
            icon: const Icon(Icons.list),
            label: const Text("View Lost Items"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ItemsListPage(
                    type: "lost",
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // 📄 VIEW FOUND ITEMS
          ElevatedButton.icon(
            icon: const Icon(Icons.list_alt),
            label: const Text("View Found Items"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ItemsListPage(
                    type: "found",
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // 🔍 SEARCH ITEMS
          ElevatedButton.icon(
            icon: const Icon(Icons.search),
            label: const Text("Search Items"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const SearchItemsPage(),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // 📞 CONTACT ADMIN
          ElevatedButton.icon(
            icon: const Icon(Icons.phone),
            label: const Text("Contact Admin"),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ContactAdminPage(),
                ),
              );
            },
          ),

          const SizedBox(height: 20),

          // 🔐 ADMIN PANEL (VISIBLE ONLY FOR ADMIN)
          FutureBuilder<bool>(
            future: isAdmin(),
            builder: (context, snapshot) {

              if (!snapshot.hasData) {
                return const SizedBox();
              }

              if (snapshot.data == true) {
                return ElevatedButton.icon(
                  icon: const Icon(Icons.admin_panel_settings),
                  label: const Text("Admin Panel"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminPage(),
                      ),
                    );
                  },
                );
              }

              return const SizedBox();
            },
          ),

        ],
      ),
    );
  }
}