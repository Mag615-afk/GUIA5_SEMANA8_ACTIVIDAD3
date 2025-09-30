// Importa Flutter y widgets principales
import 'package:flutter/material.dart';

// Importa helper de base de datos
import 'database_helper.dart';

// Importa la clase Libro (modelo de datos)
import 'libros.dart';

// Importa el formulario en pantalla nueva
import 'Formulario_libros.dart';


// Función principal que arranca la app
void main() {
  runApp(const MyApp());
}

// Widget raíz de la app (sin estado)
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter SQLite Libros',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color.fromARGB(202, 212, 93, 248)),
        useMaterial3: true,
      ),
      home: const MyHomePage(), // pantalla inicial
    );
  }
}


// Pantalla principal 
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}


// Estado de la pantalla principal
class _MyHomePageState extends State<MyHomePage> {
  // Helper para manejar SQLite
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Lista de libros en memoria
  List<Libro> _items = [];

  @override
  void initState() {
    super.initState();
    _cargarListaLibros(); // carga los libros al iniciar
  }

  // Método que obtiene todos los libros desde la base
  Future<void> _cargarListaLibros() async {
    final items = await _dbHelper.getItems();
    setState(() {
      _items = items; // refresca la lista
    });
  }

  // Método que elimina un libro según su id
  void _eliminarLibro(int id) async {
    await _dbHelper.eliminar('libros', where: 'id = ?', whereArgs: [id]);
    _cargarListaLibros(); // recarga la lista después de borrar
  }

  // Muestra un diálogo de confirmación antes de eliminar
  void _mostrarMensajeModificar(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Confirmar eliminación"),
          content: Text("¿Eliminar este libro?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // cerrar
              child: Text("Cancelar"),
            ),
            TextButton(
              onPressed: () {
                _eliminarLibro(id); // borra libro
                Navigator.of(context).pop(); // cierra el diálogo
              },
              child: Text("Eliminar"),
            ),
          ],
        );
      },
    );
  }

  // Actualiza el título de un libro
  void _actualizarLibro(int id, String nuevoTitulo) async {
    await _dbHelper.actualizar('libros', {'tituloLibro': nuevoTitulo},
        where: 'id = ?', whereArgs: [id]);
    _cargarListaLibros(); // refresca lista
  }

  // Ventana emergente para editar el título de un libro
  void _ventanaEditar(int id, String tituloActual) {
    TextEditingController _tituloController =
        TextEditingController(text: tituloActual);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Editar Libro"),
          content: TextField(
            controller: _tituloController,
            decoration: InputDecoration(hintText: "Escribe el nuevo título"),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // cancelar
              child: Text("Cancelar"),
            ),
            TextButton(
              onPressed: () {
                if (_tituloController.text.isNotEmpty) {
                  _actualizarLibro(id, _tituloController.text);
                  Navigator.of(context).pop(); // guardar y cerrar
                }
              },
              child: Text("Guardar"),
            ),
          ],
        );
      },
    );
  }

  // Método para abrir el formulario en pantalla nueva
  void _abrirFormulario() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FormularioLibro()),
    );
    if (resultado == true) {
      _cargarListaLibros(); // si guardó, refrescar lista
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barra superior de la app
      appBar: AppBar(
        title: Text("Biblioteca Flutter"),
        backgroundColor: const Color.fromARGB(255, 208, 134, 221), 
      ),

      // Lista de libros
      body: ListView.separated(
        itemCount: _items.length,
        separatorBuilder: (context, index) => Divider(),
        itemBuilder: (context, index) {
          final libro = _items[index];
          return Card(
            color: Colors.purple.shade50, 
            child: ListTile(
              title: Text(libro.tituloLibro,
                  style: TextStyle(color: Colors.deepPurple)), // título
              subtitle: Text('ID: ${libro.id}'), // id
              trailing: IconButton(
                icon: Icon(Icons.delete, color: Colors.deepPurpleAccent),
                onPressed: () => _mostrarMensajeModificar(libro.id!),
              ),
              onTap: () => _ventanaEditar(libro.id!, libro.tituloLibro),
            ),
          );
        },
      ),

      // Botón flotante para agregar libro
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormulario, // abre formulario
        backgroundColor: Colors.deepPurpleAccent, 
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
