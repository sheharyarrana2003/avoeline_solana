import 'package:flutter/material.dart';
import '../services/api_service.dart';

class MintScreen extends StatefulWidget {
  const MintScreen({super.key});

  @override
  State<MintScreen> createState() => _MintScreenState();
}

class _MintScreenState extends State<MintScreen> {
  final _formKey = GlobalKey<FormState>();
  final _eventIdController = TextEditingController();
  final _eventNameController = TextEditingController();
  final _attendeeNameController = TextEditingController();
  final _attendeePubkeyController = TextEditingController();
  final _metadataUriController = TextEditingController(text: 'https://avoeline.example/cert');

  bool _isLoading = false;
  String _result = '';

  Future<void> _mint() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _result = '';
    });

    try {
      final api = ApiService();
      final response = await api.mintCertificate(
        eventId: _eventIdController.text.trim(),
        eventName: _eventNameController.text.trim(),
        attendeeName: _attendeeNameController.text.trim(),
        attendeePublicKey: _attendeePubkeyController.text.trim(),
        metadataUri: _metadataUriController.text.trim(),
      );
      if (response['success'] == true) {
        setState(() {
          _result = '✅ Certificate minted!\nTransaction: ${response['signature']}\nPDA: ${response['certificatePda']}';
        });
      } else {
        setState(() => _result = '❌ Error: ${response['error']}');
      }
    } catch (e) {
      setState(() => _result = '❌ Exception: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mint Certificate')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _eventIdController,
                decoration: const InputDecoration(labelText: 'Event ID', border: OutlineInputBorder()),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _eventNameController,
                decoration: const InputDecoration(labelText: 'Event Name', border: OutlineInputBorder()),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _attendeeNameController,
                decoration: const InputDecoration(labelText: 'Attendee Name', border: OutlineInputBorder()),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _attendeePubkeyController,
                decoration: const InputDecoration(labelText: 'Attendee Solana Address', border: OutlineInputBorder()),
                validator: (v) => v == null || v.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _metadataUriController,
                decoration: const InputDecoration(labelText: 'Metadata URI (optional)', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _mint,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: _isLoading ? const CircularProgressIndicator() : const Text('Mint on Solana'),
              ),
              if (_result.isNotEmpty) ...[
                const SizedBox(height: 20),
                SelectableText(_result, style: const TextStyle(fontFamily: 'monospace')),
              ],
            ],
          ),
        ),
      ),
    );
  }
}