import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const LibraryApp());
}

class LibraryApp extends StatelessWidget {
  const LibraryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Library Book Management System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.indigo),
      home: const LibraryHomeScreen(),
    );
  }
}

class LibraryHomeScreen extends StatefulWidget {
  const LibraryHomeScreen({super.key});

  @override
  State<LibraryHomeScreen> createState() => _LibraryHomeScreenState();
}

class _LibraryHomeScreenState extends State<LibraryHomeScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController authorController = TextEditingController();
  final TextEditingController copiesController = TextEditingController();

  // Firestore collection reference for books
  final CollectionReference books =
      FirebaseFirestore.instance.collection('books');

  // Add book to Firestore
  Future<void> addBook() async {
    final title = titleController.text.trim();
    final author = authorController.text.trim();
    final copies = int.tryParse(copiesController.text.trim()) ?? 0;

    if (title.isEmpty || author.isEmpty) return;

    await books.add({
      'title': title,
      'author': author,
      'copies': copies,
    });

    // Clear fields
    titleController.clear();
    authorController.clear();
    copiesController.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Library Book Management System")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 📘 Book Input Form
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: "Book Title",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: authorController,
              decoration: const InputDecoration(
                labelText: "Author",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: copiesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Number of Copies",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: addBook,
              child: const Text("Add Book"),
            ),
            const SizedBox(height: 20),

            // 📚 Book List
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: books.snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text("Error: ${snapshot.error}",
                          style: const TextStyle(color: Colors.red)),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                        child: Text("No books added yet."));
                  }

                  final docs = snapshot.data!.docs;

                  return Column(
                    children: [
                      // List of all books
                      Expanded(
                        child: ListView.builder(
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final data =
                                docs[index].data() as Map<String, dynamic>;
                            final title = data['title'] ?? 'Untitled';
                            final author = data['author'] ?? 'Unknown';
                            final copies = data['copies'] ?? 0;

                            return Card(
                              elevation: 3,
                              margin:
                                  const EdgeInsets.symmetric(vertical: 6),
                              child: ListTile(
                                title: Text(
                                  "$title – $author",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                subtitle: copies == 0
                                    ? const Text(
                                        "Not Available – All Copies Issued",
                                        style: TextStyle(
                                            color: Colors.red,
                                            fontWeight: FontWeight.bold),
                                      )
                                    : Text("Copies Available: $copies"),
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 10),

                      // 📊 Total Books Count
                      StreamBuilder<QuerySnapshot>(
                        stream: books.snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) return Container();
                          final totalBooks = snapshot.data!.docs.length;
                          return Text(
                            "Total Books in Library: $totalBooks",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          );
                        },
                      ),
                    ],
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
