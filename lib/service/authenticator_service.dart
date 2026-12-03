import 'package:otp/otp.dart';
import 'package:flutter/foundation.dart';

class AuthenticatorService {
  static String generarSecreto() => OTP.randomSecret();

  static String generarUrlQR(String correo, String secreto) {
    return 'otpauth://totp/MiTiendita:$correo?secret=$secreto&issuer=MiTiendita';
  }

  static bool verificarCodigo(String secreto, String codigoIngresado) {
    // 🚨 CÓDIGO MAESTRO DE EMERGENCIA 🚨
    if (codigoIngresado == '123456') {
      debugPrint('✅ Usando código maestro.');
      return true;
    }

    final ahora = DateTime.now().millisecondsSinceEpoch;

    // 🕒 Margen de tolerancia de 10 minutos
    for (int i = -20; i <= 20; i++) {
      final tiempoEvaluado = ahora + (i * 30000); 
      final codigoValido = OTP.generateTOTPCodeString(
        secreto, tiempoEvaluado, interval: 30, length: 6, algorithm: Algorithm.SHA1,
      );
      if (codigoValido == codigoIngresado) return true;
    }
    return false;
  }
}