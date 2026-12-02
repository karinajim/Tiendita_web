import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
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
  static const String _clientId = 'BAAAxIK2HCScOHVBaY9II0uxa5U5aIDneUguvRHLpC3fSFV6kQbzESNtkgRv-jUABxY9BgQ3yNGPvYtup8';
  late final WebViewController _controller;
  bool _cargando = true;
  bool _pagoCompletado = false;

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

  // Abre la página REAL de inicio de sesión de PayPal Sandbox en una pestaña nueva
  Future<void> _abrirPaypalWeb() async {
    final url = Uri.parse('https://www.sandbox.paypal.com/signin');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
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
          title: const Text('¡Pago exitoso!'),
          content: const Text('Tu pago fue procesado. Presiona Continuar para finalizar.'),
          actions: [
            ElevatedButton(
              onPressed: () { 
                Navigator.pop(ctx); 
                Navigator.pop(context, true); 
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003087)),
              child: const Text('Continuar', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        title: const Text('Pagar con PayPal'), 
        actions: [IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context, false))]
      ),
      body: kIsWeb 
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.paypal, size: 80, color: Colors.blue),
                  const SizedBox(height: 20),
                  Text('Total a pagar: \$${widget.total.toStringAsFixed(2)} MXN', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 40),
                  
                  // BOTÓN PARA IR A LA PÁGINA REAL DE PAYPAL SANDBOX
                  ElevatedButton(
                    onPressed: _abrirPaypalWeb,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0070BA), 
                      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15)
                    ),
                    child: const Text('Iniciar Sesión en PayPal Sandbox', style: TextStyle(fontSize: 18, color: Colors.white)),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // BOTÓN PARA CUANDO REGRESES DE PAYPAL
                  TextButton(
                    onPressed: _mostrarExito,
                    child: const Text('Ya realicé el pago (Continuar)', style: TextStyle(color: Colors.pink, fontWeight: FontWeight.bold, fontSize: 16)),
                  )
                ],
              ),
            ),
          )
        : Stack(children: [WebViewWidget(controller: _controller), if (_cargando) const Center(child: CircularProgressIndicator())]),
    );
  }
}