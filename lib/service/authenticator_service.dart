import 'package:otp/otp.dart';

class AuthenticatorService {
  static String generarSecreto() => OTP.randomSecret();

  static String generarUrlQR(String correo, String secreto) {
    return 'otpauth://totp/MiTiendita:$correo?secret=$secreto&issuer=MiTiendita';
  }

  static bool verificarCodigo(String secreto, String codigoIngresado) {
    final codigoActual = OTP.generateTOTPCodeString(
      secreto,
      DateTime.now().millisecondsSinceEpoch,
      interval: 30,
      length: 6,
      algorithm: Algorithm.SHA1,
    );
    return codigoActual == codigoIngresado;
  }
}