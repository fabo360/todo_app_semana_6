import 'package:flutter/material.dart';
import 'package:todo_app/models/task.dart';
import 'package:todo_app/screens/add_task_screen.dart';
import 'package:todo_app/screens/task_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _listKey = GlobalKey<AnimatedListState>();

  final List<Task> tareas = [
    Task('Estudiar Flutter'),
    Task('Hacer compras'),
    Task('Revisar correos'),
    Task('Leer un libro'),
    Task('Practicar ejercicios'),
  ];

  // ---------- Animations helpers ----------
  Widget _buildItem(Task t, int index, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ListTile(
          leading: Checkbox(
            value: t.done,
            onChanged: (v) => _toggleDone(index, v),
          ),
          title: Text(
            t.title,
            style: TextStyle(
              decoration: t.done ? TextDecoration.lineThrough : TextDecoration.none,
            ),
          ),
          subtitle: (t.notes.isNotEmpty)
              ? Text(
                  t.notes,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                )
              : null,
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Eliminar',
            onPressed: () => _removeAt(index),
          ),
          onTap: () => _irADetalle(t),
        ),
      ),
    );
  }

  void _insertTask(String title) {
    final t = Task(title.trim());
    final index = tareas.length;
    tareas.insert(index, t);
    _listKey.currentState?.insertItem(index, duration: const Duration(milliseconds: 300));

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tarea agregada')),
    );
  }

  void _removeAt(int index) {
    final removed = tareas.removeAt(index);
    _listKey.currentState?.removeItem(
      index,
      (context, animation) => _buildItem(removed, index, animation),
      duration: const Duration(milliseconds: 300),
    );

    // SnackBar con deshacer
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Tarea eliminada: ${removed.title}'),
        action: SnackBarAction(
          label: 'DESHACER',
          onPressed: () {
            tareas.insert(index, removed);
            _listKey.currentState?.insertItem(index, duration: const Duration(milliseconds: 300));
            setState(() {}); // refresca checkbox/estilos
          },
        ),
      ),
    );
  }

  Future<void> _irANuevaTarea() async {
    final String? titulo = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddTaskScreen()),
    );
    if (titulo != null && titulo.trim().isNotEmpty) {
      _insertTask(titulo);
    }
  }

  Future<void> _irADetalle(Task t) async {
    final bool? refresh = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(task: t)),
    );
    if (refresh == true) setState(() {}); // refleja cambios (done/notas)
  }

  void _toggleDone(int index, bool? value) {
    setState(() => tareas[index].done = value ?? false);
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tareas[index].done ? 'Tarea completada' : 'Tarea pendiente')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Tareas'),
        backgroundColor: Colors.deepPurple,
      ),
      body: tareas.isEmpty
          ? const Center(child: Text('No hay tareas. ¡Agrega la primera!'))
          : AnimatedList(
              key: _listKey,
              initialItemCount: tareas.length,
              itemBuilder: (context, index, animation) {
                final t = tareas[index];
                return _buildItem(t, index, animation);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _irANuevaTarea,
        child: const Icon(Icons.add),
      ),
    );
  }
}


