// ===========================================================================
// login_modelos.dart
// Los MODELOS son clases que representan los datos que viajan entre la
// app y la API.
//
// Analogía: un modelo es como un FORMULARIO impreso. Todos saben qué
// casillas tiene y en qué orden van, así nadie se confunde.
//
//   LoginRequest  → lo que la app ENVÍA al servidor (el pedido).
//   LoginResponse → lo que el servidor DEVUELVE a la app (la respuesta).
//
// JSON es el "idioma" en el que viajan los datos por internet.
//
// Formato de la API POST /api/Acceso/Login:
//   Pedido    → { "email": "...", "passwordHash": "..." }   (visto en Swagger)
//   Respuesta → { "isSuccess": true,  "token": "eyJhbGciOi..." }  (entró)
//               { "isSuccess": false, "token": "" }              (no entró)
// Se comprobó con PowerShell y Swagger el 16/12/2026. Con llaves
// equivocadas el servidor igual contesta 200, pero con isSuccess: false.
//
// ¿Por qué el campo se llama "passwordHash" si mandamos la clave normal?
// El servidor guarda en su base de datos solo un HASH BCrypt de la clave
// (algo como $2a$11$KBKm...), nunca la clave real. Es como guardar la
// HUELLA del dedo y no el dedo. Cuando llega nuestro pedido, el servidor
// toma la clave que escribimos y la compara con la huella guardada
// (BCrypt.Verify). Por eso la app envía la clave tal como la escribió
// el usuario y NO calcula ningún hash.
// ===========================================================================

// dart:convert trae jsonDecode (lo usamos en mensajeDesdeTexto).
import 'dart:convert';

/// El PEDIDO de inicio de sesión que enviamos a la API.
class LoginRequest {
  /// Lo que el usuario escribió en el campo "Usuario" (su correo).
  final String email;

  /// Lo que el usuario escribió en el campo "Clave" (la clave normal).
  final String clave;

  /// Constructor: "required" obliga a dar los dos datos.
  const LoginRequest({required this.email, required this.clave});

  /// Convierte este objeto en un Map (llave → valor).
  /// Luego jsonEncode convierte ese Map en texto JSON.
  ///
  /// OJO: los NOMBRES de las llaves deben ser EXACTAMENTE los que la API
  /// espera. Si se escriben mal, la API no lee los datos y responde
  /// isSuccess: false aunque la clave sea correcta.
  Map<String, dynamic> toJson() => {
        'email': email, // la API lo llama "email"
        'passwordHash': clave, // la API lo llama "passwordHash" (ver arriba)
      };
}

/// La RESPUESTA que la API devuelve cuando intentamos iniciar sesión.
class LoginResponse {
  /// true si el servidor dice que el login fue correcto (llave "isSuccess").
  final bool exito;

  /// Token de acceso (llave "token"): una "pulsera de entrada" que el
  /// servidor nos da. Más adelante la mostraremos en otros pedidos para
  /// demostrar que ya iniciamos sesión. Viene vacío ("") si el login falla.
  final String token;

  /// Nombre del usuario. Esta API no lo envía por ahora, así que será null
  /// y la pantalla usará lo que escribió el usuario.
  final String? nombre;

  /// Mensaje del servidor. Esta API no lo envía por ahora (null).
  final String? mensaje;

  /// El JSON completo, por si necesitamos otro dato más adelante.
  final Map<String, dynamic> json;

  const LoginResponse({
    required this.exito,
    required this.token,
    required this.json,
    this.nombre,
    this.mensaje,
  });

  /// "factory" es un constructor especial que FABRICA el objeto a partir
  /// de un Map (el JSON ya decodificado con jsonDecode).
  ///   as bool?   → "trátalo como bool, o null si no vino".
  ///   ?? false   → "si vino null, usa false".
  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      exito: (json['isSuccess'] as bool?) ?? false,
      token: (json['token'] as String?) ?? '',
      nombre: json['nombre'] as String?,
      mensaje: json['mensaje'] as String?,
      json: json,
    );
  }

  /// Intenta sacar un mensaje de error de un texto de respuesta.
  /// Si el texto no es JSON o no trae mensaje, devuelve null.
  static String? mensajeDesdeTexto(String texto) {
    // try/catch: si el texto no es JSON, jsonDecode lanza un error;
    // lo atrapamos y devolvemos null (sin mensaje).
    try {
      final dato = jsonDecode(texto);
      // "is" pregunta el tipo: ¿es un Map (un objeto JSON { })?
      if (dato is Map<String, dynamic>) {
        // ASP.NET suele mandar los errores de validación en "title".
        return (dato['mensaje'] ?? dato['title']) as String?;
      }
    } catch (_) {
      // No era JSON: no hacemos nada.
    }
    return null;
  }
}
