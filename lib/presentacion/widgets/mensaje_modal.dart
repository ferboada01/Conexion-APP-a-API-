// ===========================================================================
// mensaje_modal.dart
// Una función REUTILIZABLE para mostrar cualquier mensaje de la app como una
// ventana MODAL (un AlertDialog), pintada con los colores del TEMA elegido
// en AppTheme (lib/config/theme/app_theme.dart).
//
// ¿Qué es "modal"? Una ventana que aparece ENCIMA de la pantalla y no deja
// tocar nada de atrás hasta que el usuario la cierra con su botón.
//
// Se usa así, desde cualquier pantalla:
//   mostrarMensajeModal(
//     context,
//     titulo: '¡Bienvenido!',
//     mensaje: 'Iniciaste sesión correctamente.',
//     tipo: TipoMensaje.exito,
//   );
// ===========================================================================

// Importamos los widgets de Material (AlertDialog, Text, Icon, botones...).
import 'package:flutter/material.dart';

/// Los tres tipos de mensaje que puede mostrar la app.
/// Un "enum" (enumeración) es una lista cerrada de opciones con nombre.
/// Así no nos equivocamos escribiendo textos sueltos como "exito" o "eror".
enum TipoMensaje {
  exito, //       Algo salió bien         → ícono de visto ✓
  error, //       Algo falta o está mal   → ícono de advertencia
  informacion, // Solo un aviso           → ícono de información
}

/// Muestra un mensaje modal con los colores del tema.
///
/// Parámetros:
///   context  → "dónde estamos" en la app; showDialog lo necesita.
///   titulo   → el texto grande de arriba (obligatorio).
///   mensaje  → el texto explicativo (obligatorio).
///   tipo     → éxito, error o información. Si no se indica, es información.
///
/// Devuelve un `Future<void>`: una "promesa" que se cumple cuando el usuario
/// cierra la ventana. Así, quien la llama puede esperar con "await" si quiere.
Future<void> mostrarMensajeModal(
  BuildContext context, {
  required String titulo,
  required String mensaje,
  TipoMensaje tipo = TipoMensaje.informacion,
}) {
  // 1) TOMAMOS LOS COLORES DEL TEMA.
  // Theme.of(context) busca el ThemeData que pusimos en main.dart
  // (theme: AppTheme(selectedColor: 0).theme()).
  // .colorScheme es la "paleta" completa que Flutter calculó a partir del
  // color elegido. Si cambias selectedColor, TODOS los modales cambian solos.
  final colores = Theme.of(context).colorScheme;

  // 2) ELEGIMOS EL ÍCONO SEGÚN EL TIPO DE MENSAJE.
  // "late" significa: "le daré valor un poco más abajo, antes de usarla".
  late final IconData icono;
  switch (tipo) {
    case TipoMensaje.exito:
      icono = Icons.check_circle_outline; // ✓
    case TipoMensaje.error:
      icono = Icons.warning_amber_rounded; // ⚠
    case TipoMensaje.informacion:
      icono = Icons.info_outline; // ℹ
  }

  // 3) MOSTRAMOS LA VENTANA MODAL.
  // showDialog pone la ventana encima de la pantalla actual.
  return showDialog<void>(
    context: context,
    // false = tocar FUERA de la ventana NO la cierra.
    // El usuario debe pulsar el botón "Aceptar": así seguro lee el mensaje.
    barrierDismissible: false,
    // builder es la "receta" que dibuja la ventana.
    // contextoDialogo es el context PROPIO de la ventana (lo usamos para cerrarla).
    builder: (contextoDialogo) {
      return AlertDialog(
        // Fondo de la ventana: un tono SUAVE del color del tema.
        backgroundColor: colores.primaryContainer,

        // Esquinas redondeadas de la ventana.
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),

        // Ícono de arriba: un círculo con el color FUERTE del tema
        // y el ícono dibujado con el color que contrasta encima (onPrimary).
        icon: CircleAvatar(
          radius: 30,
          backgroundColor: colores.primary,
          child: Icon(icono, size: 34, color: colores.onPrimary),
        ),

        // Título: en negrita y con el color pensado para leerse
        // sobre primaryContainer (onPrimaryContainer).
        title: Text(
          titulo,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colores.onPrimaryContainer,
            fontWeight: FontWeight.bold,
          ),
        ),

        // Texto del mensaje, centrado y con el mismo color de lectura.
        content: Text(
          mensaje,
          textAlign: TextAlign.center,
          style: TextStyle(color: colores.onPrimaryContainer, fontSize: 16),
        ),

        // El botón va centrado debajo del texto.
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          // FilledButton usa por defecto el color primary del tema.
          FilledButton(
            // Navigator.pop cierra SOLO la ventana modal, no la pantalla.
            onPressed: () => Navigator.of(contextoDialogo).pop(),
            child: const Text('Aceptar'),
          ),
        ],
      );
    },
  );
}
