//
//  ContentView.swift
//  mj3dLineTest
//
//  Created by andy Hazlett on 3/4/26.
//
// 1. The Interactive Scene Logic
import SwiftUI
import SceneKit
import Combine

// 4. Main UI
struct ContentView: View {
  //  @Binding var document: scenkit3D_editorDocument
    @State private var showStatistics: Bool = true
    @State private var showWireframe: Bool = false
    @State private var isCameraLocked: Bool = false // New State

    var body: some View {
        // Pass the binding to SceneKitView
        SceneKitView(
            showStatistics: $showStatistics,
            showWireframe: $showWireframe,
            isCameraLocked: $isCameraLocked
        )
        .ignoresSafeArea()
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button("Reset") {
                    NotificationCenter.default.post(name: .resetCamera, object: nil)
                }
                
                // New Toggle Button
                Button(action: { isCameraLocked.toggle() }) {
                    Label("Lock Camera", systemImage: isCameraLocked ? "lock.fill" : "lock.open.fill")
                }
                
                Toggle(isOn: $showStatistics) { Text("Stats") }
                Toggle(isOn: $showWireframe) { Text("Wireframe") }
            }
        }
    }
}
/*
struct ContentView: View {
    @Binding var document: mj3dLineTestDocument

    var body: some View {
        TextEditor(text: $document.text)
    }
}

#Preview {
    ContentView(document: .constant(mj3dLineTestDocument()))
}
*/
