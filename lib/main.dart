import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.orange),
      home: const MenuPage(),
    );
  }
}

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  Future<List<dynamic>> fetchMenu() async {
    final response = await http.get(
      Uri.parse('https://karri-unexercised-colorimetrically.ngrok-free.dev/menu'),
      headers: {"ngrok-skip-browser-warning": "true"},
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> fullData = json.decode(response.body);
      return fullData['menu'];
    } else {
      throw Exception('Serverdan xato keldi: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<List<dynamic>>(
        future: fetchMenu(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            log('Xatolik: ${snapshot.error}');
            return Center(child: Text('Xatolik: ${snapshot.error}'));
          } else {
            final menuItems = snapshot.data!;
            return Column(
              children: [
                SizedBox(
                  height: 100,
                  width: double.infinity,
                  child: Material(
                    elevation: 4,
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
                    child: Center(child: const Text('Menu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 42)))),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: menuItems.length,
                    itemBuilder: (context, index) {
                      final item = menuItems[index];
                      return Card(
                        elevation: 4,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: Row(
                            children: [
                              Container(
                                height: 90,
                                width: 120,
                                padding: EdgeInsets.only(left: 2),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.all(Radius.circular(6)),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: item['name'] ? Image.network(
                                    item['name']!.toString(),
                                    fit: BoxFit.fill,
                                    ):Icon(Icons.food_bank),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['name']?.toString() ?? 'Nomsiz',
                                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      item['description']?.toString() ?? 'Tavsif yo\'q',
                                      style: TextStyle(color: Colors.grey.shade600),
                                    ),
                                    Text(
                                      '${item['price'] ?? 0} so\'m',
                                      style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }

}


