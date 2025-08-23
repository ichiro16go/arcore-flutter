import 'package:arcore_flutter_plugin/arcore_flutter_plugin.dart';
import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vector64;

class ArScreen extends StatefulWidget {
  const ArScreen({super.key});

  @override
  State<ArScreen> createState() => _ArScreenState();
}

class _ArScreenState extends State<ArScreen> {
  ArCoreController? coreController;
  ArCoreNode? cubeNode;
  ArCoreNode? cylinderNode;

  augumentedRealityViewCreated(ArCoreController controller) {
    coreController = controller;
    displayCube(coreController!);
    displayCylinder(coreController!);
    _displayLocalGltfModel(coreController!);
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
      // rotation: vector64.Vector4(0, 0, 0, 1),
    );

    coreController!.addArCoreNode(node);
  }

  void _displayLocalGltfModel(ArCoreController controller) {
    final node = ArCoreReferenceNode(
      object3DFileName: "shiroko.glb",
      position: vector64.Vector3(0, 0, -1.5),
      rotation: vector64.Vector4(0, 0, 0, 1),
    );

    controller.addArCoreNode(node);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          ArCoreView(
            onArCoreViewCreated: augumentedRealityViewCreated,
            // enableTapRecognizer: true,
          ),
        ],
      ),
    );
  }
}
