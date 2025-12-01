import 'package:flutter/material.dart';
import 'package:usb_serial/usb_serial.dart';
import 'dart:typed_data';

void main() {
  runApp(const CarControlApp());
}

class CarControlApp extends StatefulWidget {
  const CarControlApp({super.key});

  @override
  State<CarControlApp> createState() => _CarControlAppState();
}

class _CarControlAppState extends State<CarControlApp> {
  UsbPort? _port;
  String status = "Disconnected";

  Future<void> connectToArduino() async {
    setState(() => status = "Searching for devices...");
    List<UsbDevice> devices = await UsbSerial.listDevices();

    if (devices.isEmpty) {
      setState(() => status = "No USB Device Found");
      return;
    }

    UsbDevice device = devices.first;
    _port = await device.create();

    if (!await _port!.open()) {
      setState(() => status = "Failed to Open Port");
      return;
    }

    await _port!.setDTR(true);
    await _port!.setRTS(true);

    await _port!.setPortParameters(
      9600,
      UsbPort.DATABITS_8,
      UsbPort.STOPBITS_1,
      UsbPort.PARITY_NONE,
    );

    _port!.inputStream?.listen((Uint8List data) {
      setState(() {
        status = "Arduino: ${String.fromCharCodes(data)}";
      });
    });

    setState(() => status = "Connected to Arduino");
  }

  void sendCommand(String command) {
    if (_port == null) return;

    _port!.write(Uint8List.fromList(command.codeUnits));

    setState(() => status = "Sent: $command");
  }

  Widget _buildControlButton({required Widget child, required VoidCallback? onPressed, Color? color, double size = 72}) {
    return SizedBox(
      width: size,
      height: size,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color ?? Colors.brown,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Arduino Car Controller',
      theme: ThemeData(
        primarySwatch: Colors.brown,
        scaffoldBackgroundColor: const Color(0xFFF3E9D2),
      ),
      home: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Arduino Car Controller'),
            backgroundColor: const Color(0xFF3E2723),
            centerTitle: true,
          ),
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Status panel
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 6)],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _port != null ? Icons.usb : Icons.usb_off,
                          color: _port != null ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 12),
                        Text(status, style: const TextStyle(fontSize: 16)),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Connect button
                  SizedBox(
                    width: 220,
                    child: ElevatedButton.icon(
                      onPressed: connectToArduino,
                      icon: const Icon(Icons.usb),
                      label: const Text('Connect to Arduino'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6D4C41),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Control pad card
                  Card(
                    elevation: 6,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Up
                          _buildControlButton(
                            child: const Icon(Icons.arrow_upward, color: Colors.white, size: 32),
                            onPressed: _port != null ? () => sendCommand('F') : null,
                            color: Colors.green[700],
                            size: 84,
                          ),

                          const SizedBox(height: 18),

                          // Left, Stop, Right
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _buildControlButton(
                                child: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                                onPressed: _port != null ? () => sendCommand('L') : null,
                                color: Colors.blue[700],
                              ),
                              const SizedBox(width: 18),
                              _buildControlButton(
                                child: const Icon(Icons.stop, color: Colors.white, size: 28),
                                onPressed: _port != null ? () => sendCommand('S') : null,
                                color: Colors.red[700],
                              ),
                              const SizedBox(width: 18),
                              _buildControlButton(
                                child: const Icon(Icons.arrow_forward, color: Colors.white, size: 28),
                                onPressed: _port != null ? () => sendCommand('R') : null,
                                color: Colors.blue[700],
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          // Down
                          _buildControlButton(
                            child: const Icon(Icons.arrow_downward, color: Colors.white, size: 32),
                            onPressed: _port != null ? () => sendCommand('B') : null,
                            color: Colors.orange[800],
                            size: 84,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Text(
                    'Classic control layout — large buttons for quick taps',
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
