import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? userId;
  try {
    // Load platform-specific Firebase configuration from firebase_options.dart.
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // A temporary anonymous account identifies each app user and its UID.
    final credential = await FirebaseAuth.instance.signInAnonymously();
    userId = credential.user?.uid;
  } catch (error, stackTrace) {
    debugPrint('Firebase startup failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  runApp(MyApp(userId: userId));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    const teal = Color(0xFF176B82);
    final currentUserId = userId;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F9FB),
        colorScheme: ColorScheme.fromSeed(seedColor: teal),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F9FB),
          foregroundColor: Color(0xFF20272B),
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      home: currentUserId == null
          ? const FirebaseSetupPage()
          : TodoPage(userId: currentUserId),
    );
  }
}

class FirebaseSetupPage extends StatelessWidget {
  const FirebaseSetupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Labexam2_Masaway')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 48,
                color: Colors.blueGrey,
              ),
              const SizedBox(height: 16),
              const Text(
                'Connect your Firebase project',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text(
                'Enable Anonymous sign-in in Firebase Authentication and deploy '
                'the Firestore rules for this app.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.blueGrey, height: 1.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TodoPage extends StatefulWidget {
  const TodoPage({super.key, required this.userId});

  final String userId;

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String? _editingId;
  bool _isSaving = false;

  CollectionReference<Map<String, dynamic>> get _tasks =>
      FirebaseFirestore.instance.collection('tasks');

  Future<void> _saveTask() async {
    final title = _controller.text.trim();
    if (_isSaving) return;
    if (title.isEmpty) {
      _focusNode.requestFocus();
      _showMessage('Enter a task before adding it.');
      return;
    }

    final wasEditing = _editingId != null;
    setState(() => _isSaving = true);
    try {
      if (_editingId == null) {
        // CREATE: add a task and let Firestore generate a document ID.
        await _tasks.add({
          'title': title,
          'createdAt': FieldValue.serverTimestamp(),
          'ownerId': widget.userId,
        });
      } else {
        // UPDATE: change only the title while preserving the document ID.
        await _tasks.doc(_editingId).update({'title': title});
      }

      if (!mounted) return;
      _clearEditor();
      _showMessage(wasEditing ? 'Task updated' : 'Task added');
    } catch (error) {
      debugPrint('Task save failed: $error');
      _showMessage('Could not save task.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _editTask(String id, String title) {
    // Load the selected task into the editor and switch it to update mode.
    setState(() {
      _editingId = id;
      _controller.text = title;
      _controller.selection = TextSelection.collapsed(offset: title.length);
    });
    _focusNode.requestFocus();
  }

  Future<void> _deleteTask(String id) async {
    try {
      // DELETE: remove the selected document from the tasks collection.
      await _tasks.doc(id).delete();
      if (!mounted) return;
      if (_editingId == id) _clearEditor();
      _showMessage('Task deleted');
    } catch (error) {
      debugPrint('Task delete failed: $error');
      _showMessage('Could not delete task.');
    }
  }

  Future<void> _confirmDelete(String id) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete task?'),
        content: const Text('This task will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB3261E),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) await _deleteTask(id);
  }

  void _clearEditor() {
    _controller.clear();
    setState(() => _editingId = null);
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = _editingId != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Labexam2_Masaway',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'To Do List',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF333B40),
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _saveTask(),
                      decoration: InputDecoration(
                        hintText: isEditing
                            ? 'Edit task...'
                            : 'Add a new task...',
                        filled: true,
                        fillColor: const Color(0xFFF0F3F5),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(13),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: FilledButton(
                      onPressed: _isSaving ? null : _saveTask,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF176B82),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(isEditing ? Icons.check : Icons.add, size: 26),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  // READ: listen for real-time changes owned by this anonymous UID.
                  stream: _tasks
                      .where('ownerId', isEqualTo: widget.userId)
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Could not load tasks.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Color(0xFFB3261E)),
                        ),
                      );
                    }

                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final documents = snapshot.data?.docs ?? [];
                    if (documents.isEmpty) {
                      return const Center(
                        child: Text(
                          'No tasks yet. Add one above.',
                          style: TextStyle(color: Colors.blueGrey),
                        ),
                      );
                    }

                    return ListView.separated(
                      itemCount: documents.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final document = documents[index];
                        final title =
                            (document.data()['title'] as String?) ?? '';

                        return Container(
                          constraints: const BoxConstraints(minHeight: 58),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5FAFC),
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x0A263238),
                                blurRadius: 12,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  child: Text(
                                    title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Color(0xFF333B40),
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: 'Edit task',
                                onPressed: () => _editTask(document.id, title),
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  size: 19,
                                  color: Colors.blueGrey,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Delete task',
                                onPressed: () => _confirmDelete(document.id),
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                  color: Color(0xFFE44848),
                                ),
                              ),
                              const SizedBox(width: 4),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
