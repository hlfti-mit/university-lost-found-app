import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'login_page.dart';
import 'items_list_page.dart';
import 'search_items_page.dart';
import 'notifications_page.dart';
import 'manage_users_page.dart';
import 'contact_users_page.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  // 🔐 LOGOUT
  void logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  // 📦 OPEN ITEMS PAGE
  void openItemsPage(BuildContext context, String type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ItemsListPage(type: type),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: ListView(
          children: [

            // LOST ITEMS
            Card(
              child: ListTile(
                leading: const Icon(Icons.report, color: Colors.red),
                title: const Text("Lost Items"),
                onTap: () => openItemsPage(context, "lost"),
              ),
            ),

            // FOUND ITEMS
            Card(
              child: ListTile(
                leading: const Icon(Icons.search, color: Colors.green),
                title: const Text("Found Items"),
                onTap: () => openItemsPage(context, "found"),
              ),
            ),

            // ALL ITEMS
            Card(
              child: ListTile(
                leading: const Icon(Icons.all_inbox, color: Colors.blue),
                title: const Text("All Items"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SearchItemsPage(),
                    ),
                  );
                },
              ),
            ),

            // NOTIFICATIONS
            Card(
              child: ListTile(
                leading: const Icon(Icons.notifications, color: Colors.orange),
                title: const Text("Notifications"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsPage(),
                    ),
                  );
                },
              ),
            ),

            // MANAGE USERS
            Card(
              child: ListTile(
                leading: const Icon(Icons.people, color: Colors.purple),
                title: const Text("Manage Users"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ManageUsersPage(),
                    ),
                  );
                },
              ),
            ),

            // CONTACT USERS
            Card(
              child: ListTile(
                leading: const Icon(Icons.phone, color: Colors.teal),
                title: const Text("Contact Users"),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ContactUsersPage(),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // LOGOUT
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                padding: const EdgeInsets.all(14),
              ),
              icon: const Icon(Icons.logout),
              label: const Text("Logout"),
              onPressed: () => logout(context),
            ),

          ],
        ),
      ),
    );
  }
}