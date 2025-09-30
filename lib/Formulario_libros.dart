// Importa Flutter y widgets
import 'package:flutter/material.dart';

// Importa la base de datos
import 'database_helper.dart';

// Importa el modelo de Libro
import 'libros.dart';


// Pantalla de formulario (con estado)
class FormularioLibro extends StatefulWidget {
  @override
  _FormularioLibroState createState() => _FormularioLibroState();
}

// Estado del formulario
class _FormularioLibroState extends State<FormularioLibro> {
  // Controlador del campo de texto
  final TextEditingController _tituloController = TextEditingController();

  // Conexión con la base de datos
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Método que guarda un libro en SQLite
  void _guardarLibro() async {
    if (_tituloController.text.isNotEmpty) {
      final nuevoLibro = Libro(tituloLibro: _tituloController.text); // crea libro
      await _dbHelper.insertLibro(nuevoLibro); // lo guarda en base
      Navigator.pop(context, true); // regresa a la lista y avisa que guardó
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Barra superior
      appBar: AppBar(
        title: Text("Agregar Libro"),
        backgroundColor: const Color.fromARGB(255, 208, 134, 221), 
      ),
      // Fondo lila claro
      body: Container(
        color: Colors.purple.shade50,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Campo de texto
            TextField(
              controller: _tituloController,
              decoration: InputDecoration(
                labelText: "Título del libro", // etiqueta
                filled: true,
                fillColor: Colors.white, 
                border: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.purpleAccent), 
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            SizedBox(height: 20),
            // Botón guardar
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent, 
                foregroundColor: Colors.white, // texto blanco
                padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _guardarLibro, // acción al pulsar
              child: Text("Guardar"),
            ),
          ],
        ),
      ),
    );
  }
}


