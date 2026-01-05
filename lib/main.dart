import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('notesBox');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notes App',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const LoginPage(),
    );
  }
}

// ================= LOGIN PAGE =================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  bool isLogin = true;
  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final usernameController = TextEditingController();

  void submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        title: Row(
          children: const [
            Icon(Icons.note, color: Colors.white),
            SizedBox(width: 8),
            Text("Welcome to Notes Hub"),
          ],
        ),
      ),
      body: Center(
        child: Card(
          elevation: 12,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            width: 380,
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isLogin ? "Login" : "Create Account",
                    style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple),
                  ),
                  const SizedBox(height: 20),

                  if (!isLogin)
                    TextFormField(
                      controller: usernameController,
                      decoration: const InputDecoration(
                        labelText: "Username",
                        prefixIcon: Icon(Icons.person),
                      ),
                      validator: (v) =>
                          v!.isEmpty ? "Required" : null,
                    ),

                  if (!isLogin) const SizedBox(height: 12),

                  TextFormField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: "Gmail",
                      prefixIcon: Icon(Icons.email),
                    ),
                    validator: (v) {
                      if (v!.isEmpty) return "Required";
                      if (!v.endsWith("@gmail.com")) {
                        return "Only @gmail.com allowed";
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 12),

                  TextFormField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: "Password",
                      prefixIcon: Icon(Icons.lock),
                    ),
                    validator: (v) =>
                        v!.length < 6 ? "Min 6 characters" : null,
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        padding:
                            const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        isLogin ? "Login" : "Sign Up",
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed: () {
                      setState(() => isLogin = !isLogin);
                    },
                    child: Text(isLogin
                        ? "Create new account"
                        : "Already have an account? Login"),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ================= DASHBOARD =================
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Box notesBox;
  final noteController = TextEditingController();
  final searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    notesBox = Hive.box('notesBox');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Banner
            Container(
              height: 90,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [Colors.deepPurple, Colors.purpleAccent]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Center(
                child: Text(
                  "Organize Your Thoughts",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Search
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: "Search notes",
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 12),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _box("Today's Reminder", Icons.alarm, Colors.orange),
                        _box("Educational Notes", Icons.school, Colors.green),
                        _box("Sports & Fitness", Icons.sports, Colors.blue),
                        _box("Recent Notes", Icons.note, Colors.purple),
                        _addNoteBox(),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Saved Notes List
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Saved Notes",
                            style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.deepPurple),
                          ),
                          const SizedBox(height: 10),

                          ValueListenableBuilder(
                            valueListenable: notesBox.listenable(),
                            builder: (context, Box box, _) {
                              if (box.isEmpty) {
                                return const Text("No notes yet");
                              }

                              final query =
                                  searchController.text.toLowerCase();

                              final notes = box.values.where((n) =>
                                  n.toString()
                                      .toLowerCase()
                                      .contains(query));

                              return ListView(
                                shrinkWrap: true,
                                physics:
                                    const NeverScrollableScrollPhysics(),
                                children: notes.map((note) {
                                  final match = query.isNotEmpty &&
                                      note
                                          .toString()
                                          .toLowerCase()
                                          .contains(query);

                                  return Container(
                                    margin:
                                        const EdgeInsets.only(bottom: 8),
                                    padding:
                                        const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: match
                                          ? Colors.yellow.shade200
                                          : Colors.white,
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                    child: Text(note.toString()),
                                  );
                                }).toList(),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _box(String title, IconData icon, Color color) {
    return GestureDetector(
      onTap: () => _showAddNoteDialog(title),
      child: Container(
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          color: color.withOpacity(0.8),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Colors.white),
            const SizedBox(height: 10),
            Text(title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _addNoteBox() {
    return GestureDetector(
      onTap: () => _showAddNoteDialog(null),
      child: Container(
        width: 160,
        height: 160,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Colors.deepPurple, Colors.purpleAccent]),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.add, size: 48, color: Colors.white),
            SizedBox(height: 10),
            Text("Add Note",
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  void _showAddNoteDialog(String? category) {
    noteController.clear();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(category ?? "Add Note"),
        content: TextField(
          controller: noteController,
          maxLines: 5,
          decoration:
              const InputDecoration(hintText: "Type note here"),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              notesBox.add(
                  "${category != null ? '[$category] ' : ''}${noteController.text}");
              setState(() {});
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }
}
