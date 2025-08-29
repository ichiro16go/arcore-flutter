import 'package:arcore_flutter_plugin/arcore_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vector64;
import 'package:logger/logger.dart';
import 'package:flutter/services.dart';

final log = Logger();

class ArScreen extends StatefulWidget {
  const ArScreen({super.key});

  @override
  State<ArScreen> createState() => _ArScreenState();
}

class _ArScreenState extends State<ArScreen> {
  ArCoreController? coreController;
  final Map<String, ArCoreNode> _augmentedImageNodes = {};

  @override
  void dispose() {
    log.i("ArScreen disposed.");
    coreController?.dispose();
    super.dispose();
  }

  void augumentedRealityViewCreated(ArCoreController controller) {
    log.i("AR View Created!");
    coreController = controller;
    // displayCube(coreController!);
    // displayCylinder(coreController!);
    // displayLocalGltfModel(coreController!);
    loadArgumentedImagesDatabase();
    coreController!.onTrackingImage = _onTrackingImage;
  }

  void loadArgumentedImagesDatabase() async {
    final ByteData data = await rootBundle.load('assets/my_cards.imgdb');
    coreController?.loadAugmentedImagesDatabase(
      bytes: data.buffer.asUint8List(),
    );
    log.i("Augmented Images Database loaded.");
  }

  void _onTrackingImage(ArCoreAugmentedImage image) {
    if (image.trackingMethod != TrackingMethod.FULL_TRACKING) {
      // 認識が安定していない場合は何もしない
      log.i("Image '${image.name}' is not fully tracked yet.");
      return;
    }
    if (_augmentedImageNodes.containsKey(image.name)) {
      log.i("Augmented Image '${image.name}' is already placed.");
      // もし配置済みなら、何もしない（更新処理を追加することも可能）
    } else {
      log.i("Augmented Image '${image.name}' detected.");

      ArCoreNode? newNode;

      if (image.name == "学生証.jpg") {
        log.i("It's my student ID card!");
        newNode = ArCoreNode(
          shape: ArCoreSphere(
            radius: 0.1,
            materials: [ArCoreMaterial(color: Colors.blue)],
          ),
          name: image.name,
        );
      }
      if (newNode != null) {
        coreController?.addArCoreNodeToAugmentedImage(newNode, image.index);
        _augmentedImageNodes[image.name] = newNode;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ArCoreView(
        onArCoreViewCreated: augumentedRealityViewCreated,
        // enablePlaneRenderer: true,
        // enableTapRecognizer: true,
        enablePlaneRenderer: false,
        enableTapRecognizer: false,
      ),
    );
  }
}
