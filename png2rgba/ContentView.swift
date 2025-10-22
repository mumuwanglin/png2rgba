//
//  ContentView.swift
//  png2rgba
//
//  Created by mumu on 2024/3/28.
//

import Cocoa
import SwiftUI

struct ContentView: View {
    @State private var imageTxt: String = ""
    
    var body: some View {
        VStack {
            TextEditor(text: $imageTxt)
                            .frame(minWidth: 0, maxWidth: .infinity, minHeight: 200, maxHeight: 200)
                            .padding()
                            .border(Color.gray, width: 1)
                            .padding()
            
            Button("选择文件夹", action: chooseFolder)
                .padding()
                .foregroundColor(.white)
                .cornerRadius(5)
                .padding()
        }
    }
    
    private func chooseFolder() {
        imageTxt = ""
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.prompt = "选择"
        panel.begin { response in
            if response == .OK {
                guard let selectedURL = panel.urls.first else { return }
                _ = selectedURL.startAccessingSecurityScopedResource()
                // 在此处可以进行文件读取操作
                dealPNG(at: selectedURL)
                selectedURL.stopAccessingSecurityScopedResource()
            }
        }
    }
    
    func dealPNG(at root: URL) {
        let fileManager = FileManager.default
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        
        do {
            let contents = try fileManager.contentsOfDirectory(at: root, includingPropertiesForKeys: nil)
            for item in contents {
                if item.pathExtension.lowercased() == "png" {
                    if let image = NSImage(contentsOf: item) {
                        if let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) {
                            let newContext = CGContext(data: nil, width: cgImage.width, height: cgImage.height, bitsPerComponent: 8, bytesPerRow: cgImage.width * 4, space: colorSpace, bitmapInfo: bitmapInfo.rawValue)!
                            newContext.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
                            
                            if let newCGImage = newContext.makeImage() {
                                if let pngData = NSBitmapImageRep(cgImage: newCGImage).representation(using: .png, properties: [:]) {
                                    try pngData.write(to: item)
                                    imageTxt += "转换: \(item.lastPathComponent) \n"
                                    print("转换: \(item.lastPathComponent)")
                                }
                            }
                        }
                    }
                }
            }
        } catch {
            print("Error: \(error.localizedDescription)")
        }
    }
    
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
