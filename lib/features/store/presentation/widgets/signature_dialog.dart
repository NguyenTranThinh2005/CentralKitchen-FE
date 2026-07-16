import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:signature/signature.dart';

class SignatureDialog extends StatefulWidget {
  const SignatureDialog({super.key});

  @override
  State<SignatureDialog> createState() => _SignatureDialogState();
}

class _SignatureDialogState extends State<SignatureDialog> {
  final SignatureController _controller = SignatureController(
    penStrokeWidth: 4,
    penColor: Colors.black,
    exportBackgroundColor: Colors.transparent,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Ký xác nhận nhận hàng',
        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Vui lòng ký vào khung bên dưới để xác nhận:',
            style: TextStyle(color: Colors.black54, fontSize: 13),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              border: Border.all(color: Colors.black.withOpacity(0.1)),
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Signature(
                controller: _controller,
                height: 200,
                backgroundColor: const Color(0xFFF1F5F9),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                _controller.clear();
              },
              icon: const Icon(Icons.clear_rounded, size: 16, color: Colors.redAccent),
              label: const Text('Xoá chữ ký', style: TextStyle(color: Colors.redAccent)),
            ),
          )
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(null),
          child: const Text('Hủy', style: TextStyle(color: Colors.black54)),
        ),
        ElevatedButton(
          onPressed: () async {
            if (_controller.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Vui lòng ký trước khi hoàn tất!'),
                  backgroundColor: Colors.orangeAccent,
                ),
              );
              return;
            }
            final signatureData = await _controller.toPngBytes();
            if (context.mounted) {
              Navigator.of(context).pop(signatureData); // return signature bytes
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          child: const Text('HOÀN TẤT', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
