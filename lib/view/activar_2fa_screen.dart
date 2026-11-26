import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../service/authenticator_service.dart';

class Activar2FAScreen extends StatefulWidget {
  const Activar2FAScreen({super.key});

  @override
  State<Activar2FAScreen> createState() => _Activar2FAScreenState();
}

class _Activar2FAScreenState extends State<Activar2FAScreen> {
  final _codigoCtrl = TextEditingController();
  late String _secreto;
  late String _urlQr;
  bool _verificado = false;

  @override
  void initState() {
    super.initState();
    // Generamos el secreto y la URL del QR al abrir la pantalla
    _secreto = AuthenticatorService.generarSecreto();
    // Puedes cambiar este correo por el del usuario logueado
    _urlQr = AuthenticatorService.generarUrlQR('jkarinacarrillo42@gmail.com', _secreto);
  }

  void _verificarCodigo() {
    final codigo = _codigoCtrl.text.trim();
    if (codigo.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa los 6 dígitos'), backgroundColor: Colors.orange),
      );
      return;
    }

    if (AuthenticatorService.verificarCodigo(_secreto, codigo)) {
      setState(() => _verificado = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('¡Autenticación en 2 Pasos Activada!'), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Código incorrecto. Intenta de nuevo.'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(title: const Text('Configurar Google Authenticator')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.security, size: 80, color: Colors.pink),
            const SizedBox(height: 16),
            const Text(
              'Escanea este código con la app Google Authenticator',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            
            // El código QR
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.pink.withValues(alpha: 0.1), blurRadius: 10)],
              ),
              child: QrImageView(
                data: _urlQr,
                version: QrVersions.auto,
                size: 200.0,
              ),
            ),
            
            const SizedBox(height: 16),
            Text('O ingresa esta clave manualmente:', style: TextStyle(color: Colors.grey.shade600)),
            SelectableText(
              _secreto,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 2),
            ),
            
            const SizedBox(height: 32),
            
            // Campo para el código de 6 dígitos
            TextField(
              controller: _codigoCtrl,
              keyboardType: TextInputType.number,
              maxLength: 6,
              enabled: !_verificado,
              decoration: const InputDecoration(
                labelText: 'Código de verificación de la app',
                prefixIcon: Icon(Icons.lock_clock),
                counterText: '',
              ),
            ),
            
            const SizedBox(height: 24),
            
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _verificado ? null : _verificarCodigo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _verificado ? Colors.green : Colors.pink,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(_verificado ? '¡VERIFICADO CON ÉXITO!' : 'VERIFICAR CÓDIGO'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}