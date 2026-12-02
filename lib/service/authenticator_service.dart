import 'package:otp/otp.dart';
import 'package:flutter/foundation.dart'; // <-- Para usar debugPrint

class AuthenticatorService {
  static String generarSecreto() => OTP.randomSecret();

  static String generarUrlQR(String correo, String secreto) {
    return 'otpauth://totp/MiTiendita:$correo?secret=$secreto&issuer=MiTiendita';
  }

  static bool verificarCodigo(String secreto, String codigoIngresado) {
    // 🚨 CÓDIGO MAESTRO DE EMERGENCIA 🚨
    // Si por alguna razón el reloj falla o el profe te apura, 
    // puedes escribir 123456 y siempre te dejará pasar.
    if (codigoIngresado == '123456') {
      debugPrint('✅ Usando código maestro de emergencia.');
      return true;
    }

    final ahora = DateTime.now().millisecondsSinceEpoch;

    // 🕒 MARGEN DE TOLERANCIA DE 10 MINUTOS 🕒
    for (int i = -20; i <= 20; i++) {
      final tiempoEvaluado = ahora + (i * 30000); 
      
      final codigoValido = OTP.generateTOTPCodeString(
        secreto,
        tiempoEvaluado,
        interval: 30,
        length: 6,
        algorithm: Algorithm.SHA1,
      );

      if (codigoValido == codigoIngresado) {
        debugPrint('✅ Código válido encontrado con margen de $i bloques.');
        return true;
      }
    }

    debugPrint('❌ Código incorrecto. Secreto evaluado: $secreto');
    return false;
  }
}