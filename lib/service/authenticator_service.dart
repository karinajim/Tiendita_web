import 'package:otp/otp.dart';

class AuthenticatorService {
  // 1. Genera una clave secreta para el usuario (ej. JBSWY3DPEHPK3PXP)
  static String generarSecreto() => OTP.randomSecret();

  // 2. Genera la URL que se convertirá en el Código QR
  static String generarUrlQR(String correo, String secreto) {
    // Formato oficial para Google Authenticator
    return 'otpauth://totp/MiTiendita:$correo?secret=$secreto&issuer=MiTiendita';
  }

  // 3. Verifica el código de 6 dígitos que ingresa el usuario
  static bool verificarCodigo(String secreto, String codigoIngresado) {
    // En la versión 3.1.3, el secreto y el tiempo van primero
    final codigoActual = OTP.generateTOTPCodeString(
      secreto,
      DateTime.now().millisecondsSinceEpoch,
      interval: 30, // Cambia cada 30 segundos
      length: 6,
      algorithm: Algorithm.SHA1, // Google Authenticator usa SHA1
    );
    return codigoActual == codigoIngresado;
  }
}