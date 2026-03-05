//
//  XYGrid.swift
//  mj3dLineTest
//
//  Created by andy Hazlett on 3/5/26.
//


import SwiftUI
import SceneKit
import Combine

// 1. The Grid Struct
struct XYGrid {
    static func create(size: Int, spacing: CGFloat) -> SCNNode {
        var vertices = [SCNVector3]()
        var indices = [Int32]()
        let halfSize = Float(size) * Float(spacing) / 2
        
        for i in 0...size {
            let x = -halfSize + Float(i) * Float(spacing)
            vertices.append(SCNVector3(x, -halfSize, 0))
            vertices.append(SCNVector3(x, halfSize, 0))
            indices.append(Int32(vertices.count - 2))
            indices.append(Int32(vertices.count - 1))
            
            let y = -halfSize + Float(i) * Float(spacing)
            vertices.append(SCNVector3(-halfSize, y, 0))
            vertices.append(SCNVector3(halfSize, y, 0))
            indices.append(Int32(vertices.count - 2))
            indices.append(Int32(vertices.count - 1))
        }
        
        let source = SCNGeometrySource(vertices: vertices)
        let element = SCNGeometryElement(indices: indices, primitiveType: .line)
        let geometry = SCNGeometry(sources: [source], elements: [element])
        geometry.firstMaterial?.diffuse.contents = NSColor.darkGray
        
        return SCNNode(geometry: geometry)
    }
}

class LineSceneManager: ObservableObject {
    @Published var scene = SCNScene()
    var lineNode: SCNNode?
    
    let startHandle = SCNNode(geometry: SCNSphere(radius: 0.15))
    let endHandle = SCNNode(geometry: SCNSphere(radius: 0.15))
    
    init() {
        setupScene()
    }
    
    func setupScene() {
        // Add Grid
        let gridNode = XYGrid.create(size: 20, spacing: 1.0)
        gridNode.position = SCNVector3(0, 0, -0.01)
        scene.rootNode.addChildNode(gridNode)
        
        // Handles
        startHandle.geometry?.firstMaterial?.diffuse.contents = NSColor.systemRed
        endHandle.geometry?.firstMaterial?.diffuse.contents = NSColor.systemRed
        startHandle.position = SCNVector3(-2, 0, 0)
        endHandle.position = SCNVector3(2, 0, 0)
        
        scene.rootNode.addChildNode(startHandle)
        scene.rootNode.addChildNode(endHandle)
        
        updateLine()
    }
    
    func updateLine() {
        lineNode?.removeFromParentNode()
        let vertices = [startHandle.position, endHandle.position]
        let source = SCNGeometrySource(vertices: vertices)
        let element = SCNGeometryElement(indices: [Int32(0), Int32(1)], primitiveType: .line)
        let geometry = SCNGeometry(sources: [source], elements: [element])
        geometry.firstMaterial?.diffuse.contents = NSColor.systemCyan
        lineNode = SCNNode(geometry: geometry)
        scene.rootNode.addChildNode(lineNode!)
    }
}

// Custom View - ensure we call super for events we don't handle
class InteractingSCNView: SCNView {
    var manager: LineSceneManager?
    var selectedNode: SCNNode?

    override func mouseDown(with event: NSEvent) {
        let location = self.convert(event.locationInWindow, from: nil)
        let hitResults = self.hitTest(location, options: nil)
        
        if let result = hitResults.first, (result.node == manager?.startHandle || result.node == manager?.endHandle) {
            selectedNode = result.node
        } else {
            // If we didn't hit a handle, let SCNView handle it (for camera rotation)
            super.mouseDown(with: event)
        }
    }

    override func mouseDragged(with event: NSEvent) {
        if let node = selectedNode, let mgr = manager {
            let location = self.convert(event.locationInWindow, from: nil)
            let worldPoint = self.unprojectPoint(SCNVector3(location.x, location.y, 0))
            let depthPoint = self.unprojectPoint(SCNVector3(location.x, location.y, 1))
            let t = -worldPoint.z / (depthPoint.z - worldPoint.z)
            let newX = worldPoint.x + t * (depthPoint.x - worldPoint.x)
            let newY = worldPoint.y + t * (depthPoint.y - worldPoint.y)
            node.position = SCNVector3(newX, newY, 0)
            mgr.updateLine()
        } else {
            super.mouseDragged(with: event)
        }
    }

    override func mouseUp(with event: NSEvent) {
        if selectedNode != nil {
            selectedNode = nil
        } else {
            super.mouseUp(with: event)
        }
    }
}
