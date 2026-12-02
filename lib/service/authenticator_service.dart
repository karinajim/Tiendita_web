import 'package:otp/otp.dart';

class AuthenticatorService {
  static String generarSecreto() => OTP.randomSecret();

  static String generarUrlQR(String correo, String secreto) {
    return 'otpauth://totp/MiTiendita:$correo?secret=$secreto&issuer=MiTiendita';
  }

  static bool verificarCodigo(String secreto, String codigoIngresado) {
    final ahora = DateTime.now().millisecondsSinceEpoch;

    // Imprimimos el secreto y el código actual para depuración
    final codigoActual = OTP.generateTOTPCodeString(
      secreto,
      ahora,
      interval: 30,
      length: 6,
      algorithm: Algorithm.SHA1,
    );
    
    print('🔑 SECRETO EN APP: $secreto');
    print('🕒 CÓDIGO ESPERADO EN APP: $codigoActual');
    print('📱 CÓDIGO INGRESADO: $codigoIngresado');

    // Revisamos un margen de +/- 2 minutos (4 bloques de 30 segundos hacia atrás y adelante)
    for (int i = -4; i <= 4; i++) {
      final tiempoEvaluado = ahora + (i * 30000); // 30000 ms = 30 seg
      final codigoValido = OTP.generateTOTPCodeString(
        secreto,
        tiempoEvaluado,
        interval: 30,
        length: 6,
        algorithm: Algorithm.SHA1,
      );

      if (codigoValido == codigoIngresado) {
        print('✅ ¡Código válido encontrado con margen de $i bloques!');
        return true;
      }
    }

    print('❌ Código incorrecto.');
    return false;
  }
}