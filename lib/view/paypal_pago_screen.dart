import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class PaypalPagoScreen extends StatefulWidget {
  final double total;
  final String correoUsuario;
  final String descripcion;

  const PaypalPagoScreen({
    super.key,
    required this.total,
    required this.correoUsuario,
    required this.descripcion,
  });

  @override
  State<PaypalPagoScreen> createState() => _PaypalPagoScreenState();
}

class _PaypalPagoScreenState extends State<PaypalPagoScreen> {
  // Variables para el WebView (Móvil)
  static const String _clientId = 'BAAAxIK2HCScOHVBaY9II0uxa5U5aIDneUguvRHLpC3fSFV6kQbzESNtkgRv-jUABxY9BgQ3yNGPvYtup8';
  late final WebViewController _controller;
  bool _cargando = true;
  bool _pagoCompletado = false;

  // Variables para la pantalla de Web (Simulación visual idéntica)
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _procesandoWeb = false;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) _configurarWebView();
  }

  void _configurarWebView() {
    final html = '''<!DOCTYPE html><html><head><meta charset="UTF-8"><script src="https://www.sandbox.paypal.com/sdk/js?client-id=$_clientId&currency=MXN"></script></head><body><div id="paypal-button-container"></div><script>paypal.Buttons({createOrder: function(data, actions) { return actions.order.create({purchase_units: [{amount: {value: '${widget.total.toStringAsFixed(2)}'}}]}); },onApprove: function(data, actions) { return actions.order.capture().then(function(details) { window.FlutterPayPal.postMessage('pagoExitoso:' + data.orderID); }); }}).render('#paypal-button-container');</script></body></html>''';

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(onPageFinished: (url) { if (mounted) setState(() => _cargando = false); }))
      ..addJavaScriptChannel('FlutterPayPal', onMessageReceived: (message) { if (message.message.startsWith('pagoExitoso')) _mostrarExito(); })
      ..loadHtmlString(html);
  }

  // Función que simula el login de PayPal en la Web y finaliza automáticamente
  void _simularLoginWeb() async {
    if (_emailCtrl.text.isEmpty || _passCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa correo y contraseña'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() => _procesandoWeb = true);
    
    // Simulamos que tarda en conectar con PayPal (2 segundos)
    await Future.delayed(const Duration(seconds: 2));
    
    if (mounted) {
      setState(() => _procesandoWeb = false);
      _mostrarExito(); // Al terminar, avanza automáticamente al ticket
    }
  }

  void _mostrarExito() {
    if (_pagoCompletado) return;
    _pagoCompletado = true;
    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 32),
              SizedBox(width: 8),
              Text('¡Pago exitoso!'),
            ],
          ),
          content: Text('Tu pago de \$${widget.total.toStringAsFixed(2)} MXN fue procesado por PayPal.'),
          actions: [
            ElevatedButton(
              onPressed: () { 
                Navigator.pop(ctx); 
                Navigator.pop(context, true); 
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0070BA)),
              child: const Text('Continuar al ticket', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA), // Color de fondo de PayPal
      appBar: AppBar(
        title: const Text('Pagar con PayPal', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF001435), // Azul oscuro de PayPal
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context, false))]
      ),
      body: kIsWeb 
        ? Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                width: 400,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10)],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo de PayPal
                    const Icon(Icons.paypal, size: 60, color: Color(0xFF003087)),
                    const SizedBox(height: 24),
                    Text('Total a pagar: \$${widget.total.toStringAsFixed(2)} MXN', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 32),
                    
                    // Campo de Correo
                    TextField(
                      controller: _emailCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico o número de celular',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Campo de Contraseña
                    TextField(
                      controller: _passCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Contraseña',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Botón de Iniciar Sesión
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _procesandoWeb ? null : _simularLoginWeb,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0070BA),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                        ),
                        child: _procesandoWeb 
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('Iniciar sesión', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        : Stack(children: [WebViewWidget(controller: _controller), if (_cargando) const Center(child: CircularProgressIndicator())]),
    );
  }
}