//
//  mj3dLineTestApp.swift
//  mj3dLineTest
//
//  Created by andy Hazlett on 3/4/26.
//

import SwiftUI

@main
struct mj3dLineTestApp: App {
    var body: some Scene {
        DocumentGroup(newDocument: mj3dLineTestDocument()) { file in
           // ContentView(document: file.$document)
            ContentView()
        }
    }
}
