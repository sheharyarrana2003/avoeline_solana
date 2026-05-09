import 'package:flutter/material.dart';
import 'screens/mint_screen.dart';
import 'screens/verify_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AVOELINE Solana Certificates',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AVOELINE – Blockchain Certificates')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Card(
              margin: const EdgeInsets.all(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: const [
                    Text('👨‍💻 Sheharyar Shahzad', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('F2022266484'),
                    Text('UMT – Mam Rabia'),
                    SizedBox(height: 8),
                    Text('Solana Certificate Demo', style: TextStyle(fontSize: 16, color: Colors.green)),
                  ],
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MintScreen())),
              icon: const Icon(Icons.add),
              label: const Text('Mint Certificate (Organizer)'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const VerifyScreen())),
              icon: const Icon(Icons.verified),
              label: const Text('Verify Certificate'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            ),
          ],
        ),
      ),
    );
  }
}