import 'package:arcore_flutter_plugin/arcore_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vector64;
import 'package:logger/logger.dart';

final log = Logger();

class ResettingScreen extends StatefulWidget {
  const ResettingScreen({super.key});

  @override
  State<ResettingScreen> createState() => _ResettingScreenState();
}

class _ResettingScreenState extends State<ResettingScreen> {
  @override
  void initState() {
    super.initState();
    // この画面が表示された直後に、新しいARスクリーンに遷移する
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const ArScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // 遷移が完了するまでの一瞬だけ表示される画面
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

class ArScreen extends StatefulWidget {
  const ArScreen({super.key});

  @override
  State<ArScreen> createState() => _ArScreenState();
}

class _ArScreenState extends State<ArScreen> {
  ArCoreController? coreController;

  @override
  void dispose() {
    log.i("ArScreen disposed.");
    coreController?.dispose();
    super.dispose();
  }

  void augumentedRealityViewCreated(ArCoreController controller) {
    log.i("AR View Created!");
    coreController = controller;
    displayCube(coreController!);
    displayCylinder(coreController!);
    displayLocalGltfModel(coreController!);
  }

  displayCube(ArCoreController controller) {
    final materials = ArCoreMaterial(color: Colors.red, metallic: 2);
    final cube = ArCoreCube(
      size: vector64.Vector3(0.3, 0.3, 0.3),
      materials: [materials],
    );

    final node = ArCoreNode(
      shape: cube,
      position: vector64.Vector3(-0.5, 0.5, -3.5),
      rotation: vector64.Vector4(0, 0, 0, 1),
      name: "cube",
    );

    coreController!.addArCoreNode(node);
  }

  displayCylinder(ArCoreController controller) {
    final materials = ArCoreMaterial(color: Colors.blue, reflectance: 2);
    final cylinder = ArCoreCylinder(
      radius: 0.3,
      height: 0.5,
      materials: [materials],
    );

    final node = ArCoreNode(
      shape: cylinder,
      position: vector64.Vector3(0.0, -0.5, -2.5),
      name: "cylinder",
      // rotation: vector64.Vector4(0, 0, 0, 1),
    );

    coreController!.addArCoreNode(node);
  }

  void displayLocalGltfModel(ArCoreController controller) {
    final node = ArCoreReferenceNode(
      object3DFileName: "shiroko.glb",
      position: vector64.Vector3(0, 0, -1.5),
      rotation: vector64.Vector4(0, 0, 0, 1),
    );

    controller.addArCoreNode(node);
  }

  void resetArSession() {
    log.i("Navigating to ResettingScreen to perform a clean reset...");
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (context) => const ResettingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: resetArSession,
        child: const Icon(Icons.refresh),
      ),
      body: ArCoreView(onArCoreViewCreated: augumentedRealityViewCreated),
    );
  }
}
