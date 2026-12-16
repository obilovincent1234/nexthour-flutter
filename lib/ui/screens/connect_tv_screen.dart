import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:nexthour/common/apipath.dart';
import 'package:nexthour/common/global.dart';
import 'package:nexthour/ui/shared/appbar.dart';

class ConnectTVScreen extends StatefulWidget {
  @override
  _ConnectTVScreenState createState() => _ConnectTVScreenState();
}

class _ConnectTVScreenState extends State<ConnectTVScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isSubmitting = false;
  bool _scanned = false;
  MobileScannerController? _scannerController;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController();
  }

  @override
  void dispose() {
    _codeController.dispose();
    _scannerController?.dispose();
    super.dispose();
  }

  Future<void> _verifyCode(String code, {bool fromScanner = false}) async {
    final trimmed = code.trim();
    if (trimmed.isEmpty) {
      _showSnack('Please enter the code shown on your TV.');
      return;
    }
    if (_isSubmitting) return;

    setState(() {
      _isSubmitting = true;
      if (fromScanner) _scanned = true;
    });

    try {
      final token = await storage.read(key: 'authToken');
      final response = await http.post(
        Uri.parse(APIData.tvVerifyCode),
        headers: {
          'Content-Type': 'application/json',
          HttpHeaders.authorizationHeader: 'Bearer $token',
        },
        body: jsonEncode({'pairing_code': trimmed}),
      );

      if (!mounted) return;

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        _showSnack('TV connected successfully!', isSuccess: true);
        await Future.delayed(const Duration(milliseconds: 800));
        if (mounted) Navigator.of(context).pop();
      } else {
        final msg =
            data['message'] ?? 'Invalid or expired code. Please try again.';
        _showSnack(msg);
        if (fromScanner) setState(() => _scanned = false);
      }
    } catch (_) {
      if (mounted) {
        _showSnack('Connection failed. Check your network and try again.');
        if (fromScanner) setState(() => _scanned = false);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void _showSnack(String msg, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: isSuccess ? Colors.green.shade700 : Colors.black87,
      content: Text(msg, style: const TextStyle(color: Colors.white)),
      duration: Duration(seconds: isSuccess ? 2 : 3),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: customAppBar(context, 'Connect TV') as PreferredSizeWidget?,
        body: Column(
          children: [
            TabBar(
              labelColor: Theme.of(context).primaryColor,
              unselectedLabelColor: Colors.grey,
              tabs: const [
                Tab(text: 'Scan QR Code'),
                Tab(text: 'Enter Code'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _scanQRTab(),
                  _enterCodeTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scanQRTab() {
    return Column(
      children: [
        const SizedBox(height: 16),
        const Text(
          'Scan QR Code from your TV',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            'Open the NextHour app on your TV and point your camera at the QR code on screen.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: Stack(
            children: [
              MobileScanner(
                controller: _scannerController,
                onDetect: (capture) {
                  if (_scanned || _isSubmitting) return;
                  final barcode = capture.barcodes.firstOrNull;
                  final raw = barcode?.rawValue;
                  if (raw != null && raw.isNotEmpty) {
                    _verifyCode(raw, fromScanner: true);
                  }
                },
              ),
              // Corner overlay
              Center(
                child: SizedBox(
                  width: 220,
                  height: 220,
                  child: CustomPaint(
                      painter: _ScanFramePainter(
                          color: Theme.of(context).primaryColor)),
                ),
              ),
              if (_isSubmitting)
                Container(
                  color: Colors.black54,
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => setState(() {
            _scanned = false;
            _scannerController?.start();
          }),
          icon: const Icon(Icons.refresh),
          label: const Text('Tap to scan again'),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _enterCodeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Icon(Icons.tv, size: 72, color: Theme.of(context).primaryColor),
          const SizedBox(height: 20),
          const Text(
            'Enter Code from your TV',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Open the NextHour app on your TV. A code will be displayed on screen. Enter it below.',
            style: TextStyle(fontSize: 13, color: Colors.grey),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Container(
            decoration: BoxDecoration(
              border:
                  Border.all(color: Theme.of(context).primaryColor, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: TextField(
              controller: _codeController,
              textAlign: TextAlign.center,
              textCapitalization: TextCapitalization.characters,
              maxLength: 8,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                letterSpacing: 6,
              ),
              decoration: InputDecoration(
                hintText: 'XXXXXX',
                hintStyle: TextStyle(
                  fontSize: 28,
                  letterSpacing: 6,
                  color: Colors.grey.shade400,
                ),
                counterText: '',
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSubmitting
                  ? null
                  : () => _verifyCode(_codeController.text),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Connect',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ScanFramePainter extends CustomPainter {
  final Color color;
  _ScanFramePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.square;
    const double len = 32;
    final w = size.width;
    final h = size.height;
    // top-left
    canvas.drawLine(Offset(0, len), Offset(0, 0), paint);
    canvas.drawLine(Offset(0, 0), Offset(len, 0), paint);
    // top-right
    canvas.drawLine(Offset(w - len, 0), Offset(w, 0), paint);
    canvas.drawLine(Offset(w, 0), Offset(w, len), paint);
    // bottom-left
    canvas.drawLine(Offset(0, h - len), Offset(0, h), paint);
    canvas.drawLine(Offset(0, h), Offset(len, h), paint);
    // bottom-right
    canvas.drawLine(Offset(w - len, h), Offset(w, h), paint);
    canvas.drawLine(Offset(w, h - len), Offset(w, h), paint);
  }

  @override
  bool shouldRepaint(_ScanFramePainter old) => old.color != color;
}
