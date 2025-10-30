//Importaciones
import 'package:flutter/material.dart';
import 'Models/note.dart';
import 'Data/notes_db.dart';

//Metodo Principal
void main(){
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

//Clase Principal MyApp

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Database Demo'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final _input = TextEditingController();
  final _categoryInput = TextEditingController();
  List<Note> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final data = await NotesDb.instance.readAll();
    setState(() {
      _notes = data;
      _loading = false;
    });
  }

  Future<void> _create() async {
    final txt = _input.text.trim();
    final cat = _categoryInput.text.trim();
    if (txt.isEmpty) return;
    await NotesDb.instance.create(Note(text: txt, categoria: cat, fecha: DateTime.now()));
    _input.clear();
    _categoryInput.clear();
    await _reload();
  }

  Future<void> _edit(Note n) async {
    final textCtrl = TextEditingController(text: n.text);
    final catCtrl = TextEditingController(text: n.categoria);
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Editar nota'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: textCtrl, autofocus: true, decoration: const InputDecoration(labelText: 'Nota')),
            const SizedBox(height: 8),
            TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Categoria')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(onPressed: () => Navigator.pop(context, {'text': textCtrl.text.trim(), 'categoria': catCtrl.text.trim()}), child: const Text('Guardar')),
        ],
      ),
    );
    if (result == null || result['text'] == null || result['text']!.isEmpty) return;
    await NotesDb.instance.update(Note(id: n.id, text: result['text']!, categoria: result['categoria'] ?? n.categoria, fecha: n.fecha));
    await _reload();
  }

  Future<void> _delete(Note n) async {
    await NotesDb.instance.delete(n.id!);
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    decoration: const InputDecoration(
                      hintText: 'Escribe una nota...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _create(),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 140,
                  child: TextField(
                    controller: _categoryInput,
                    decoration: const InputDecoration(
                      hintText: 'Categoria',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _create(),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _create, child: const Text('Agregar')),
              ],
            ),
          ),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: _notes.isEmpty
                  ? const Center(child: Text('Sin notas'))
                  : ListView.builder(
                      itemCount: _notes.length,
                      itemBuilder: (_, i) {
                        final note = _notes[i];
                        return ListTile(
                          title: Text(note.text),
                          subtitle: Text('categoria: ${note.categoria}${note.fecha != null ? ' • ' + note.fecha!.toLocal().toString() : ''}'),
                          onTap: () => _edit(note),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _delete(note),
                          ),
                        );
                      },
                    ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final textCtrl = TextEditingController();
          final catCtrl = TextEditingController();

          final result = await showDialog<Map<String, String>>(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Nueva nota'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: textCtrl, autofocus: true, decoration: const InputDecoration(labelText: 'Nota')),
                  const SizedBox(height: 8),
                  TextField(controller: catCtrl, decoration: const InputDecoration(labelText: 'Categoria')),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
                ElevatedButton(onPressed: () => Navigator.pop(context, {'text': textCtrl.text.trim(), 'categoria': catCtrl.text.trim()}), child: const Text('Guardar')),
              ],
            ),
          );

          if (result == null || result['text'] == null || result['text']!.isEmpty) return;
          await NotesDb.instance.create(Note(text: result['text']!, categoria: result['categoria'] ?? '', fecha: DateTime.now()));
          await _reload();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}