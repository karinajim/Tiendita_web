import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../model/producto_xml.dart';
import '../service/send_tx_service.dart';
import '../service/saldo_service.dart';
import 'comprobante_pago_screen.dart';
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
  ResultadoTx? _resultado;

  Future<void> _pagar() async {
    final p = widget.producto;
    final ref = _refCtrl.text.trim();
    double monto = p.precio; 
    
    if (ref.length != 10) {
      setState(() => _errorRef = 'Debe tener exactamente 10 dígitos');
      return;
    }

    if (_saldoService.saldo < monto) {
      setState(() {
        _errorRef = null;
        _resultado = ResultadoTx(
          exito: false,
          saldoInsuficiente: true,
          detalle: 'No tienes saldo suficiente en PayPal (\$${_saldoService.saldo.toStringAsFixed(2)}).',
        );
      });
      return;
    }

    setState(() {
      _errorRef = null;
      _enviando = true;
      _resultado = null;
    });

    try {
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

      if (!mounted) return;

      if (pagoPaypalExitoso != true) {
        setState(() => _enviando = false);
        return;
      }

      final r = await SendTxService.enviar(
        producto: p,
        refTel: ref,
        monto: monto,
      );

      if (!mounted) return;

      if (r.exito) {
        await _saldoService.descontarSaldo(monto);
        if (!mounted) return;

        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Column(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 70),
                SizedBox(height: 16),
                Text('¡Pago Exitoso!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Tu pago se ha procesado correctamente.', textAlign: TextAlign.center),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.pink.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.pink.shade200),
                  ),
                  child: Column(
                    children: [
                      const Text('Número de Autorización', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      const SizedBox(height: 4),
                      Text(
                        r.numAutorizacion ?? 'N/A',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.pink.shade700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ComprobantePagoScreen(
                          servicio: p.servicio,
                          producto: p.producto,
                          referencia: ref,
                          monto: monto,
                          autorizacion: r.numAutorizacion ?? 'N/A',
                          fecha: DateTime.now().toString().substring(0, 16),
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.pink.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Ver comprobante'),
                ),
              )
            ],
          ),
        );
      } else {
        setState(() => _resultado = r);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _resultado = ResultadoTx(exito: false, detalle: 'Error: $e'));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.producto;
    final r = _resultado;
    
    final colorRosa = Colors.pink.shade600;
    final colorFondoRosa = Colors.pink.shade50;

    Color colorCaja = Colors.red;
    Color fondoCaja = Colors.red.shade50;
    IconData iconoCaja = Icons.error_outline;
    String tituloCaja = 'No se pudo pagar';

    if (r != null) {
      if (r.saldoInsuficiente) {
        colorCaja = Colors.red.shade900;
        fondoCaja = Colors.red.shade100;
        iconoCaja = Icons.account_balance_wallet_outlined;
        tituloCaja = 'Saldo Insuficiente';
      } else if (r.pendiente) {
        colorCaja = Colors.orange;
        fondoCaja = Colors.orange.shade50;
        iconoCaja = Icons.hourglass_top;
        tituloCaja = 'Pago pendiente de confirmar';
      }
    }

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
          const SizedBox(height: 16),
          if (r != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: fondoCaja,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: colorCaja),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(iconoCaja, color: colorCaja),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tituloCaja,
                          style: TextStyle(fontWeight: FontWeight.bold, color: colorCaja),
                        ),
                        const SizedBox(height: 4),
                        Text(r.detalle, style: const TextStyle(fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}