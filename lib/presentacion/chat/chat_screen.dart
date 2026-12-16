import 'package:flutter/material.dart';

/// Pantalla principal del chat.
/// Es un Widget (StatelessWidget), por eso sí puede ir en `home:` de MaterialApp.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const Padding(
          padding: EdgeInsets.all(6.0),
          child: CircleAvatar(child: Icon(Icons.person)),
        ),
        title: const Text('Mi chat'),
        centerTitle: false,
      ),
      body: const _ChatView(),
    );
  }
}

class _ChatView extends StatelessWidget {
  const _ChatView();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Column(
          children: [
            // Lista de mensajes (por ahora, de ejemplo)
            Expanded(
              child: ListView.builder(
                itemCount: 10,
                itemBuilder: (context, index) {
                  final esMio = index.isEven;
                  return _Burbuja(
                    texto: esMio ? 'Hola, ¿cómo estás?' : '¡Muy bien!',
                    esMio: esMio,
                  );
                },
              ),
            ),
            // Caja para escribir
            const TextField(
              decoration: InputDecoration(
                hintText: 'Escribe un mensaje...',
                suffixIcon: Icon(Icons.send_outlined),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}

class _Burbuja extends StatelessWidget {
  final String texto;
  final bool esMio;

  const _Burbuja({required this.texto, required this.esMio});

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Align(
      alignment: esMio ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: esMio ? colores.primary : colores.secondary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(texto, style: const TextStyle(color: Colors.white)),
      ),
    );
  }
}
