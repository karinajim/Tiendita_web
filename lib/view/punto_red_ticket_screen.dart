import 'package:flutter/material.dart';
import '../model/punto_red_transaccion.dart';

class PuntoRedTicketScreen extends StatelessWidget {
  final PuntoRedTransaccion tx;
  final String servicio;
  final String producto;
  final String telefono;
  final String? legend; // <-- Recibe la leyenda

  const PuntoRedTicketScreen({
    super.key,
    required this.tx,
    required this.servicio,
    required this.producto,
    required this.telefono,
    this.legend,
  });

  @override
  Widget build(BuildContext context) {
    final Color rosaFuerte = Colors.pink.shade600;
    final Color rosaClaro = Colors.pink.shade50;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        title: const Text('Comprobante de pago'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.pink.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF66BB6A), size: 70),
                const SizedBox(height: 12),
                const Text('¡Pago exitoso!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
                const SizedBox(height: 6),
                Text('Folio: ${tx.idTx}', style: const TextStyle(fontSize: 14, color: Colors.black54)),
                const SizedBox(height: 24),
                const Divider(thickness: 2, color: Color(0xFFF0F0F0)),
                const SizedBox(height: 16),
                
                _fila('Servicio', servicio),
                _fila('Producto', producto),
                _fila('Teléfono/Ref', telefono),
                _fila('Fecha', tx.fecha),
                _fila('Autorización', tx.numAutorizacion),
                
                const SizedBox(height: 16),
                const Divider(thickness: 2, color: Color(0xFFF0F0F0)),
                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: rosaClaro,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total pagado', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.black87)),
                      Text(tx.montoFormateado, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: rosaFuerte)),
                    ],
                  ),
                ),

                // LEYENDA DEL PRODUCTO
                if (legend != null && legend!.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Leyenda del producto',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          legend!,
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade700, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 30),
                
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: rosaFuerte,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                    child: const Text('VOLVER AL CATÁLOGO', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _fila(String label, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14, color: Colors.black54)),
          Flexible(
            child: Text(valor, textAlign: TextAlign.right, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black87)),
          ),
        ],
      ),
    );
  }
}