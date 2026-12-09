import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SearchItemsPage extends StatefulWidget {
  const SearchItemsPage({super.key});

  @override
  State<SearchItemsPage> createState() => _SearchItemsPageState();
}

class _SearchItemsPageState extends State<SearchItemsPage> {
  final itemNameController = TextEditingController();
  final locationController = TextEditingController();

  List<QueryDocumentSnapshot> results = [];

  Future<void> searchItems() async {
    try {
      final itemQuery = itemNameController.text.trim().toLowerCase();
      final locationQuery = locationController.text.trim().toLowerCase();

      // ✅ GET ALL ITEMS FROM ONE COLLECTION
      QuerySnapshot snapshot =
          await FirebaseFirestore.instance.collection("items").get();

      List<QueryDocumentSnapshot> filtered = snapshot.docs.where((doc) {
String itemName =
    (doc.data() as Map<String, dynamic>).containsKey('itemName')
        ? doc['itemName'].toString().toLowerCase()
        : '';
        
String location =
    (doc.data() as Map<String, dynamic>).containsKey('location')
        ? doc['location'].toString().toLowerCase()
        : '';




        bool matchesItem =
            itemQuery.isEmpty || itemName.contains(itemQuery);

        bool matchesLocation =
            locationQuery.isEmpty || location.contains(locationQuery);

        return matchesItem && matchesLocation;
      }).toList();

      setState(() {
        results = filtered;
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
      appBar: AppBar(title: const Text("Search Items")),

      body: Padding(
        padding: const EdgeInsets.all(20),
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
              controller: locationController,
              decoration: const InputDecoration(
                labelText: "Location",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: searchItems,
              child: const Text("Search"),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: results.isEmpty
                  ? const Center(child: Text("No results found"))
                  : ListView.builder(
                      itemCount: results.length,
                      itemBuilder: (context, index) {
                        var data = results[index];

                        return Card(
                          child: ListTile(
                            title: Text(data['itemName'] ?? ""),
                            subtitle: Text(
                              "${data['description'] ?? ""}\n"
                              "Location: ${data['location'] ?? ""}\n"
                              "Type: ${data['type'] ?? ""}",
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}