import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/detection.dart';
import '../widgets/detection_painter.dart';

class DetectionViewer extends StatefulWidget {
  final String cameraIp;

  const DetectionViewer({super.key, required this.cameraIp});

  @override
  State<DetectionViewer> createState() => _DetectionViewerState();
}

class _DetectionViewerState extends State<DetectionViewer> {
  WebSocketChannel? channel;
  Uint8List? frameBytes;
  List<Detection> detections = [];
  int? frameWidth;
  int? frameHeight;

  @override
  void initState() {
    super.initState();
    initializeWS();
  }

  void initializeWS() {

    final url =
        "ws://192.168.0.4:8000/ws/detect?camera_ip=${widget.cameraIp}";


    channel = WebSocketChannel.connect(Uri.parse(url));

    channel!.stream.listen((event) {
      final data = jsonDecode(event);

      final frameBase64 = data["frame"];
      final decoded = base64Decode(frameBase64);

      final detList = (data["detections"] as List<dynamic>)
          .map((d) => Detection.fromJson(d))
          .toList();

      setState(() {
        frameBytes = decoded;
        detections = detList;

      });
    }, onError: (e) {
      print("ERROR WS: $e");
    }, onDone: () {
      print("WS Closed");
    });
  }

  @override
  void dispose() {
    channel?.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Detección — ${widget.cameraIp}"),
      ),
      body: Center(
        child: frameBytes == null
            ? const CircularProgressIndicator(color: Colors.redAccent)
            : LayoutBuilder(
          builder: (context, constraints) {
            return FutureBuilder<Size>(
              future: _getImageSize(frameBytes!),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const CircularProgressIndicator();
                }

                final imageSize = snapshot.data!;
                final scaleX = constraints.maxWidth / imageSize.width;
                final scaleY = constraints.maxHeight / imageSize.height;

                return CustomPaint(
                  foregroundPainter: DetectionPainter(
                    detections: detections,
                    scaleX: scaleX,
                    scaleY: scaleY,
                  ),
                  child: Image.memory(
                    frameBytes!,
                    fit: BoxFit.contain,
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  /// Obtiene dimensiones reales de la imagen decodificada
  Future<Size> _getImageSize(Uint8List bytes) async {
    final image = await decodeImageFromList(bytes);
    return Size(image.width.toDouble(), image.height.toDouble());
  }
}
