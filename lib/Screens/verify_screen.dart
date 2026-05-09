import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../services/api_service.dart';

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  final _eventIdController = TextEditingController();
  final _attendeeKeyController = TextEditingController();
  Map<String, dynamic>? _certificate;
  bool _loading = false;
  String _error = '';

  Future<void> _verify() async {
    final eventId = _eventIdController.text.trim();
    final attendee = _attendeeKeyController.text.trim();
    if (eventId.isEmpty || attendee.isEmpty) {
      setState(() => _error = 'Both fields required');
      return;
    }
    setState(() {
      _loading = true;
      _error = '';
      _certificate = null;
    });
    try {
      final api = ApiService();
      final result = await api.verifyCertificate(eventId, attendee);
      if (result['verified'] == true) {
        setState(() => _certificate = result);
      } else {
        setState(() => _error = 'Certificate not found or revoked');
      }
    } catch (e) {
      setState(() => _error = 'Error: $e');
    } finally {
      setState(() => _loading = false);
    }
  }

  void _onQRDetected(DateTime timestamp, Object? arguments) {
    final capture = arguments as BarcodeCapture?;
    final code = capture?.barcodes.first.rawValue;
    if (code != null && code.contains('|')) {
      final parts = code.split('|');
      if (parts.length == 2) {
        _eventIdController.text = parts[0];
        _attendeeKeyController.text = parts[1];
        _verify();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Verify Certificate')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: MobileScanner(
                onDetect: (capture) {
                  final code = capture.barcodes.first.rawValue;
                  if (code != null && code.contains('|')) {
                    final parts = code.split('|');
                    if (parts.length == 2) {
                      _eventIdController.text = parts[0];
                      _attendeeKeyController.text = parts[1];
                      _verify();
                    }
                  }
                },
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _eventIdController,
              decoration: const InputDecoration(labelText: 'Event ID', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _attendeeKeyController,
              decoration: const InputDecoration(labelText: 'Attendee Solana Address', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _verify,
              style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
              child: _loading ? const CircularProgressIndicator() : const Text('Verify'),
            ),
            if (_error.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Text(_error, style: const TextStyle(color: Colors.red)),
              ),
            if (_certificate != null)
              Card(
                margin: const EdgeInsets.only(top: 20),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.verified, color: Colors.green),
                          const SizedBox(width: 8),
                          const Text('Verified on Solana', style: TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const Divider(),
                      Text('Event: ${_certificate!['eventName']}'),
                      const SizedBox(height: 4),
                      Text('Attendee: ${_certificate!['attendeeName']}'),
                      const SizedBox(height: 4),
                      Text('Issued: ${DateTime.fromMillisecondsSinceEpoch((_certificate!['issuedAt'] as int) * 1000)}'),
                      const SizedBox(height: 4),
                      Text('Status: ${_certificate!['isRevoked'] == true ? 'Revoked ❌' : 'Active ✅'}'),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}