import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../model/producto_xml.dart';
import '../service/punto_red_pago_service.dart';
import '../service/saldo_service.dart';
import 'punto_red_ticket_screen.dart';
import 'paypal_pago_screen.dart';

class PagarServicioScreen extends StatefulWidget {
  final ProductoXML producto;
  final String correoUsuario;

  const PagarServicioScreen({
    super.key,
    required this.producto,
    required this.correoUsuario,
  });

  @override
  State<PagarServicioScreen> createState() => _PagarServicioScreenState();
}

class _PagarServicioScreenState extends State<PagarServicioScreen> {
  final _refCtrl = TextEditingController();
  final _saldoService = SaldoService();
  bool _enviando = false;
  String? _errorRef;

  Future<void> _pagar() async {
    final p = widget.producto;
    final ref = _refCtrl.text.trim();
    double monto = p.precio; 
    
    if (ref.length != 10) {
      setState(() => _errorRef = 'Debe tener exactamente 10 dígitos');
      return;
    }

    setState(() {
      _errorRef = null;
      _enviando = true;
    });

    try {
      final saldo = await _saldoService.obtenerSaldo();
      if (!mounted) return; // <-- CORRECCIÓN: Verifica que la pantalla siga abierta

      if (saldo < monto) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saldo insuficiente en PayPal (\$${saldo.toStringAsFixed(2)})'), backgroundColor: Colors.red),
        );
        setState(() => _enviando = false);
        return;
      }

      final bool? pagoPaypalExitoso = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaypalPagoScreen(
            total: monto,
            correoUsuario: widget.correoUsuario,
            descripcion: '${p.servicio}: ${p.producto}',
          ),
        ),
      );

      if (!mounted) return; // <-- CORRECCIÓN

      if (pagoPaypalExitoso != true) {
        setState(() => _enviando = false);
        return;
      }

      final tx = await PuntoRedPagoService.sendTx(
        producto: p,
        identificador: ref,
        usuarioCorreo: widget.correoUsuario,
      );

      if (!mounted) return; // <-- CORRECCIÓN

      await _saldoService.descontarSaldo(monto);

      if (!mounted) return; // <-- CORRECCIÓN

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PuntoRedTicketScreen(
            tx: tx,
            servicio: p.servicio,
            producto: p.producto,
            telefono: ref,
            legend: p.legend,
          ),
        ),
      );

    } catch (e) {
      if (!mounted) return; // <-- CORRECCIÓN
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
      setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.producto;
    
    final colorRosa = Colors.pink.shade600;
    final colorFondoRosa = Colors.pink.shade50;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        title: const Text(
          'Confirmar pago',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Colors.black),
        elevation: 0,
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ]
              ),
              child: Center(
                child: Icon(Icons.storefront, size: 50, color: colorRosa),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              p.producto,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              p.servicio,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: colorFondoRosa,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colorRosa.withValues(alpha: 0.2)),
            ),
            child: Column(
              children: [
                const Text('Total a pagar', style: TextStyle(color: Colors.grey, fontSize: 14)),
                const SizedBox(height: 8),
                Text(
                  '\$${p.precio.toStringAsFixed(2)}',
                  style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: colorRosa),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          
          const Text(
            'Ingresa la referencia o teléfono',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _refCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 10,
            enabled: !_enviando,
            decoration: InputDecoration(
              hintText: 'Ej. 5512345678',
              hintStyle: TextStyle(color: Colors.grey.shade400),
              prefixIcon: Icon(Icons.pin, color: colorRosa),
              errorText: _errorRef,
              counterText: '',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.pink.shade200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.pink.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: colorRosa, width: 2),
              ),
            ),
          ),
          
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _enviando ? null : _pagar,
              style: ElevatedButton.styleFrom(
                backgroundColor: colorRosa,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 0,
              ),
              child: _enviando
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Text(
                      'PAGAR AHORA',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _refCtrl.dispose();
    super.dispose();
  }
}