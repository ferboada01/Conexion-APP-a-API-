// ===========================================================================
// login.dart
// Pantalla de inicio de sesión (Login) del proyecto "conexion".
//
// Tiene:
//   1. Un campo para el USUARIO.
//   2. Un campo para la CLAVE (contraseña), con un botón para verla u ocultarla.
//   3. Un enlace "¿Olvidaste tu contraseña?" para RECUPERAR la contraseña.
//   4. Un botón ACEPTAR, que revisa los datos y, si están bien, LLAMA A LA
//      API de login: POST http://209.126.106.199:8086/api/Acceso/Login
//      (el código que habla con el servidor está en lib/apicall/).
//   5. Un botón CANCELAR, que cierra la pantalla.
//
// TODOS los mensajes al usuario se muestran como ventanas MODALES con los
// colores del tema (ver lib/presentacion/widgets/mensaje_modal.dart).
// ===========================================================================

// Importamos los widgets de Material (botones, campos de texto, Scaffold...).
// Es el mismo import que usan main.dart y chat_screen.dart en este proyecto.
import 'package:flutter/material.dart';

// Importamos "services" para poder usar SystemNavigator,
// que sirve para cerrar la app cuando no hay otra pantalla a donde volver.
import 'package:flutter/services.dart';

// Importamos nuestra función de mensajes modales (la escribimos nosotros).
import 'package:primer_proyecto_movile_apps/presentacion/widgets/mensaje_modal.dart';

// NUEVO: importamos el SERVICIO que llama a la API (carpeta lib/apicall/).
// La pantalla NO sabe cómo se habla con el servidor: solo le pide al
// servicio "inicia sesión con este usuario y esta clave".
import 'package:primer_proyecto_movile_apps/apicall/login_service.dart';

/// LoginScreen es la pantalla completa del login.
///
/// Es un StatefulWidget (widget CON estado) porque la pantalla cambia
/// mientras el usuario la usa: por ejemplo, la clave se muestra u oculta
/// al tocar el ojito. Un StatelessWidget no podría recordar ese cambio.
class LoginScreen extends StatefulWidget {
  // Constructor. "super.key" es una etiqueta opcional que Flutter usa
  // internamente para identificar el widget.
  const LoginScreen({super.key});

  // createState crea el "cerebro" de la pantalla: la clase _LoginScreenState.
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

/// Aquí vive el ESTADO (los datos que cambian) y el dibujo de la pantalla.
/// El guion bajo "_" al inicio del nombre significa que la clase es privada:
/// solo se puede usar dentro de este archivo.
class _LoginScreenState extends State<LoginScreen> {
  // -------------------------------------------------------------------------
  // 1) VARIABLES DEL ESTADO
  // -------------------------------------------------------------------------

  // La "llave" del formulario. Con ella le pedimos al formulario que
  // revise (valide) todos sus campos de una sola vez.
  final _formKey = GlobalKey<FormState>();

  // Los controladores guardan lo que el usuario escribe en cada campo.
  // Son como una "libreta" pegada a cada caja de texto.
  final _usuarioController = TextEditingController();
  final _claveController = TextEditingController();

  // true = la clave se ve como puntitos ••••  /  false = la clave se ve normal.
  bool _ocultarClave = true;

  // NUEVO: true mientras esperamos la respuesta del servidor.
  // Lo usamos para (1) mostrar una ruedita de "cargando" en el botón
  // Aceptar y (2) desactivar los botones, así el usuario no envía
  // el mismo pedido dos o tres veces por tocar varias veces.
  bool _cargando = false;

  // NUEVO: el "mesero" que lleva el pedido de login al servidor.
  // Lo creamos una sola vez y lo reutilizamos en cada intento.
  final _loginService = LoginService();

  // -------------------------------------------------------------------------
  // 2) LIMPIEZA
  // -------------------------------------------------------------------------

  // dispose() se ejecuta cuando la pantalla se cierra para siempre.
  // Aquí "botamos" los controladores para no gastar memoria de más.
  @override
  void dispose() {
    _usuarioController.dispose();
    _claveController.dispose();
    super.dispose(); // Siempre se llama al final.
  }

  // -------------------------------------------------------------------------
  // 3) REGLAS DE VALIDACIÓN
  // Las escribimos UNA sola vez y las usamos en dos lugares:
  //   - en el "validator" de cada campo (texto rojo debajo de la caja), y
  //   - en el botón Aceptar (para armar el mensaje modal de error).
  // Devuelven un texto de error, o null si todo está bien.
  // -------------------------------------------------------------------------

  String? _validarUsuario(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Escribe tu correo electrónico.';
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(valor.trim())) {
      return 'Escribe un correo electrónico válido.';
    }
    return null; // null = sin error
  }

  String? _validarClave(String? valor) {
    if (valor == null || valor.isEmpty) {
      return 'Escribe tu clave.';
    }
    if (valor.length < 4) {
      return 'La clave debe tener al menos 4 caracteres.';
    }
    return null;
  }

  // -------------------------------------------------------------------------
  // 4) ACCIONES (lo que pasa al tocar cada botón)
  // -------------------------------------------------------------------------

  /// Botón ACEPTAR: revisa los campos y, si están bien, llama a la API.
  ///
  /// Ahora es "async" y devuelve `Future<void>` porque ESPERA la respuesta
  /// del servidor (eso tarda unos segundos) sin congelar la pantalla.
  Future<void> _aceptar() async {
    // Si ya estamos esperando una respuesta, no hacemos nada (evita
    // enviar el mismo pedido dos veces).
    if (_cargando) return;

    // validate() ejecuta el "validator" de cada campo y pinta en rojo
    // los que estén mal. Devuelve true solo si TODOS están correctos.
    final todoBien = _formKey.currentState!.validate();

    if (!todoBien) {
      // Juntamos en una lista los errores que haya.
      // whereType<String>() deja solo los textos y quita los null.
      final errores = [
        _validarUsuario(_usuarioController.text),
        _validarClave(_claveController.text),
      ].whereType<String>();

      // Mostramos el modal de ERROR con todos los problemas, uno por línea.
      mostrarMensajeModal(
        context,
        titulo: 'Revisa tus datos',
        mensaje: errores.join('\n'), // '\n' = salto de línea
        tipo: TipoMensaje.error,
      );
      return; // No seguimos.
    }

    // Leemos lo que escribió el usuario. trim() quita espacios sobrantes.
    // (A la clave NO le hacemos trim: un espacio podría ser parte de ella.)
    final usuario = _usuarioController.text.trim();
    final clave = _claveController.text;

    // Escondemos el teclado para que se vea bien la ruedita y el modal.
    FocusScope.of(context).unfocus();

    // Encendemos el modo "cargando": setState redibuja la pantalla y el
    // botón Aceptar muestra la ruedita.
    setState(() => _cargando = true);

    // -----------------------------------------------------------------
    // LLAMADA A LA API.
    // "await" = esperamos aquí hasta que el servicio traiga la respuesta.
    // El servicio NUNCA lanza errores: siempre devuelve un LoginResultado
    // con exito (true/false) y un mensaje listo para mostrar.
    // -----------------------------------------------------------------
    final resultado = await _loginService.iniciarSesion(
      usuario: usuario,
      clave: clave,
    );

    // IMPORTANTE: mientras esperábamos, el usuario pudo cerrar la
    // pantalla. "mounted" dice si la pantalla sigue viva. Si ya no está,
    // no podemos usar context ni setState: salimos sin hacer nada.
    if (!mounted) return;

    // Apagamos el modo "cargando" (vuelve el texto "Aceptar").
    setState(() => _cargando = false);

    if (resultado.exito) {
      // El servidor aceptó el usuario y la clave.
      // Si la API devolvió un nombre, lo usamos para saludar.
      final nombre = resultado.datos?.nombre ?? usuario;
      // Modal de ÉXITO con el título "Acceso Exitoso" (pedido del docente).
      // Se muestra SOLO cuando la API respondió isSuccess: true.
      await mostrarMensajeModal(
        context,
        titulo: 'Acceso Exitoso',
        mensaje: 'Hola, $nombre. ${resultado.mensaje}',
        tipo: TipoMensaje.exito,
      );
      // Más adelante, aquí se podrá abrir la siguiente pantalla
      // (por ejemplo ChatScreen) con Navigator. Por ahora solo avisamos.
    } else {
      // El servidor rechazó los datos o hubo un problema de conexión.
      await mostrarMensajeModal(
        context,
        titulo: 'No se pudo iniciar sesión',
        mensaje: resultado.mensaje,
        tipo: TipoMensaje.error,
      );
    }
  }

  /// Botón CANCELAR: cierra esta pantalla.
  void _cancelar() {
    // Navigator es como una pila de cartas: cada pantalla es una carta.
    // canPop() pregunta: "¿hay otra carta debajo de esta?"
    if (Navigator.of(context).canPop()) {
      // Sí hay: quitamos esta carta y volvemos a la pantalla anterior.
      Navigator.of(context).pop();
    } else {
      // No hay otra pantalla (el login es la primera):
      // cerramos la aplicación. En Android esto la manda al fondo.
      SystemNavigator.pop();
    }
  }

  /// Enlace RECUPERAR CONTRASEÑA: abre una ventanita (diálogo)
  /// donde el usuario escribe su correo.
  void _recuperarClave() {
    // Controlador para el correo que se escribe en la ventanita.
    final correoController = TextEditingController();

    // Colores del tema, para que esta ventana combine con los demás modales.
    final colores = Theme.of(context).colorScheme;

    // showDialog muestra una ventana encima de la pantalla.
    showDialog(
      context: context,
      builder: (contextoDialogo) {
        return AlertDialog(
          // Mismo fondo suave y mismas esquinas que mostrarMensajeModal.
          backgroundColor: colores.primaryContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: CircleAvatar(
            radius: 30,
            backgroundColor: colores.primary,
            child: Icon(Icons.lock_reset, size: 34, color: colores.onPrimary),
          ),
          title: Text(
            'Recuperar contraseña',
            style: TextStyle(
              color: colores.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: correoController,
            keyboardType: TextInputType.emailAddress, // Teclado con "@".
            decoration: const InputDecoration(
              labelText: 'Correo electrónico',
              prefixIcon: Icon(Icons.email_outlined),
            ),
          ),
          actions: [
            // Botón para cerrar la ventanita sin hacer nada.
            TextButton(
              onPressed: () => Navigator.of(contextoDialogo).pop(),
              child: const Text('Cerrar'),
            ),
            // Botón para "enviar" el correo de recuperación.
            FilledButton(
              onPressed: () {
                final correo = correoController.text.trim();
                Navigator.of(contextoDialogo).pop(); // Cerramos la ventanita.

                // Avisamos con un mensaje MODAL. (Aún no se envía nada de verdad.)
                if (correo.isEmpty) {
                  mostrarMensajeModal(
                    context,
                    titulo: 'Falta el correo',
                    mensaje: 'Escribe tu correo para recuperar la contraseña.',
                    tipo: TipoMensaje.error,
                  );
                } else {
                  mostrarMensajeModal(
                    context,
                    titulo: 'Revisa tu correo',
                    mensaje: 'Te enviamos las instrucciones a $correo.',
                    tipo: TipoMensaje.exito,
                  );
                }
              },
              child: const Text('Enviar'),
            ),
          ],
        );
      },
    );
  }

  // -------------------------------------------------------------------------
  // 5) DIBUJO DE LA PANTALLA
  // -------------------------------------------------------------------------

  // build() dibuja la pantalla. Flutter lo vuelve a llamar cada vez
  // que usamos setState().
  @override
  Widget build(BuildContext context) {
    // Scaffold es el "esqueleto" de una pantalla: barra de arriba + cuerpo.
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar sesión')),

      // SafeArea evita que el contenido quede debajo de la cámara o la barra
      // de estado del teléfono.
      body: SafeArea(
        // Center pone todo en el medio de la pantalla.
        child: Center(
          // SingleChildScrollView permite deslizar hacia arriba cuando
          // aparece el teclado y no cabe todo.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24), // Espacio en los bordes.
            // Form agrupa los campos para poder validarlos juntos.
            child: Form(
              key: _formKey, // Le damos su "llave".
              // Column pone los widgets uno debajo del otro.
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch, // Todo ancho.
                children: [
                  // ---------- Ícono grande de arriba ----------
                  const Icon(Icons.account_circle, size: 96),
                  const SizedBox(height: 24), // Espacio vacío.
                  // ---------- Campo USUARIO ----------
                  TextFormField(
                    controller: _usuarioController,
                    textInputAction: TextInputAction.next, // Tecla "siguiente".
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    // validator revisa el texto. Usamos la regla de arriba:
                    // devuelve un mensaje de error, o null si todo está bien.
                    validator: _validarUsuario,
                  ),
                  const SizedBox(height: 16),

                  // ---------- Campo CLAVE ----------
                  TextFormField(
                    controller: _claveController,
                    obscureText: _ocultarClave, // true = muestra puntitos.
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _aceptar(), // Enter = Aceptar.
                    decoration: InputDecoration(
                      labelText: 'Clave',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      // Botón del "ojito" para ver u ocultar la clave.
                      suffixIcon: IconButton(
                        icon: Icon(
                          _ocultarClave
                              ? Icons.visibility
                              : Icons.visibility_off,
                        ),
                        onPressed: () {
                          // setState avisa a Flutter: "cambió un dato,
                          // vuelve a dibujar la pantalla".
                          setState(() => _ocultarClave = !_ocultarClave);
                        },
                      ),
                    ),
                    // Usamos la regla de la clave escrita arriba.
                    validator: _validarClave,
                  ),

                  // ---------- Enlace RECUPERAR CONTRASEÑA ----------
                  // Align lo pega al lado derecho.
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _recuperarClave,
                      child: const Text('¿Olvidaste tu contraseña?'),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ---------- Botones ACEPTAR y CANCELAR ----------
                  // Row pone los widgets uno al lado del otro.
                  Row(
                    children: [
                      // Expanded hace que cada botón ocupe la mitad.
                      Expanded(
                        child: OutlinedButton(
                          // Si está cargando, onPressed es null y el botón
                          // se ve gris (desactivado).
                          onPressed: _cargando ? null : _cancelar,
                          child: const Text('Cancelar'),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: FilledButton(
                          onPressed: _cargando ? null : _aceptar,
                          // Mientras esperamos al servidor mostramos una
                          // ruedita (CircularProgressIndicator) en lugar
                          // del texto "Aceptar".
                          child: _cargando
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Aceptar'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
