//
//  SceneKitView.swift
//  mj3dLineTest
//
//  Created by andy Hazlett on 3/5/26.
//
import SwiftUI
import SceneKit

struct SceneKitView: NSViewRepresentable {
    @Binding var showStatistics: Bool
    @Binding var showWireframe: Bool
    @Binding var isCameraLocked: Bool

    @StateObject private var lineManager = LineSceneManager()

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeNSView(context: Context) -> SCNView {
        let scnView = InteractingSCNView()
        scnView.scene = lineManager.scene
        scnView.manager = lineManager
        scnView.backgroundColor = .black
        
        // Setup the SINGLE camera for the scene
        setupCamera(in: lineManager.scene)
        
        // allowsCameraControl: Hold Option + Click-Drag to rotate on macOS
        scnView.allowsCameraControl = !isCameraLocked
        
        context.coordinator.setup(scnView)
        return scnView
    }

    func updateNSView(_ nsView: SCNView, context: Context) {
        nsView.showsStatistics = showStatistics
        nsView.debugOptions = showWireframe ? [.showWireframe] : []
        nsView.allowsCameraControl = !isCameraLocked
    }
    
    private func setupCamera(in scene: SCNScene) {
        // Clean up any existing cameras first
        scene.rootNode.childNodes.filter({ $0.camera != nil }).forEach({ $0.removeFromParentNode() })

        let cameraNode = SCNNode()
        cameraNode.name = "camera"
        cameraNode.camera = SCNCamera()
        cameraNode.camera?.usesOrthographicProjection = false // Make sure this is FALSE for 3D rotation
        cameraNode.position = SCNVector3(0, 0, 10)
        scene.rootNode.addChildNode(cameraNode)
    }

    class Coordinator: NSObject {
        var parent: SceneKitView
        weak var scnView: SCNView?

        init(_ parent: SceneKitView) { self.parent = parent }

        func setup(_ view: SCNView) {
            self.scnView = view
            NotificationCenter.default.addObserver(forName: .resetCamera, object: nil, queue: .main) { [weak self] _ in
                self?.resetCamera()
            }
        }

        func resetCamera() {
            guard let view = scnView,
                  let cameraNode = view.scene?.rootNode.childNode(withName: "camera", recursively: true) else { return }
            
            SCNTransaction.begin()
            SCNTransaction.animationDuration = 0.5
            cameraNode.position = SCNVector3(0, 0, 10)
            cameraNode.eulerAngles = SCNVector3Zero
            SCNTransaction.commit()
        }
    }
}
extension Notification.Name {
    static let resetCamera = Notification.Name("ResetCameraNotification")
}
