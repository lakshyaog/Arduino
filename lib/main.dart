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
  double speed = 68.0;
  double throttle = 0.0;
  String gear = "D";
  int battery = 85;
  String direction = "FWD";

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

    setState(() => status = "Connected");
  }

  void sendCommand(String command) {
    if (_port == null) return;

    _port!.write(Uint8List.fromList(command.codeUnits));

    // Update direction based on command
    setState(() {
      if (command == "F") direction = "FWD";
      if (command == "B") direction = "REV";
      if (command == "L") direction = "LEFT";
      if (command == "R") direction = "RIGHT";
      if (command == "S") direction = "STOP";
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Arduino Remote Controller',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0E1A),
        primaryColor: const Color(0xFF5B9FFF),
      ),
      home: Scaffold(
        backgroundColor: const Color(0xFF0A0E1A),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Header: Connection status and settings
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: _port != null ? Colors.green : Colors.grey,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _port != null ? 'Connected' : 'Not Connected',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.settings, size: 28),
                      onPressed: connectToArduino,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Battery and Direction indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Battery
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151B2E),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'BATTERY',
                            style: TextStyle(color: Colors.white54, fontSize: 11),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '$battery%',
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Direction
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151B2E),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'DIRECTION',
                            style: TextStyle(color: Colors.white54, fontSize: 11),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            direction,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const Spacer(),

                // Controls section
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // Left steering button
                    GestureDetector(
                      onTap: _port != null ? () => sendCommand('L') : null,
                      child: Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF0F1629),
                          border: Border.all(color: const Color(0xFF1E2842), width: 2),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF2A3757), width: 2),
                              ),
                            ),
                            const Icon(Icons.arrow_forward, color: Color(0xFF5B9FFF), size: 32),
                          ],
                        ),
                      ),
                    ),

                    // Center joystick/direction control
                    GestureDetector(
                      onTap: _port != null ? () => sendCommand('F') : null,
                      child: Container(
                        width: 140,
                        height: 140,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF0F1629),
                          border: Border.all(color: const Color(0xFF1E2842), width: 3),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF2A3757), width: 2),
                              ),
                            ),
                            CustomPaint(
                              size: const Size(70, 70),
                              painter: TrianglePainter(),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Throttle slider
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 80,
                          height: 300,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F1629),
                            borderRadius: BorderRadius.circular(40),
                            border: Border.all(color: const Color(0xFF1E2842), width: 3),
                          ),
                          child: Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              Positioned(
                                top: 20,
                                child: Text(
                                  '${throttle.toInt()}%',
                                  style: const TextStyle(
                                    color: Color(0xFF5B9FFF),
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                child: Container(
                                  width: 74,
                                  height: (throttle / 100) * 250,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.bottomCenter,
                                      end: Alignment.topCenter,
                                      colors: [Color(0xFF4A9FFF), Color(0xFF6BB5FF)],
                                    ),
                                    borderRadius: BorderRadius.circular(37),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '${throttle.toInt()}%',
                          style: const TextStyle(color: Colors.white54, fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Bottom controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Speed indicator
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF151B2E),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'SPEED',
                            style: TextStyle(color: Colors.white54, fontSize: 11),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 120,
                            height: 6,
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E2842),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: speed / 100,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: const Color(0xFF5B9FFF),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${speed.toInt()}%',
                            style: const TextStyle(
                              color: Color(0xFF5B9FFF),
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Gear selector
                    Row(
                      children: [
                        _buildGearButton('R', () => setState(() => gear = 'R')),
                        const SizedBox(width: 8),
                        _buildGearButton('N', () => setState(() => gear = 'N')),
                        const SizedBox(width: 8),
                        _buildGearButton('D', () => setState(() => gear = 'D')),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGearButton(String label, VoidCallback onTap) {
    bool isSelected = gear == label;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF5B9FFF) : const Color(0xFF151B2E),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.white54,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}

// Custom painter for the triangle
class TrianglePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF5B9FFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();
    path.moveTo(size.width * 0.5, size.height * 0.2);
    path.lineTo(size.width * 0.8, size.height * 0.7);
    path.lineTo(size.width * 0.2, size.height * 0.7);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
