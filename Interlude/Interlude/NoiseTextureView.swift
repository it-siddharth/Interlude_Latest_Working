//
//  NoiseTextureView.swift
//  Interlude
//
//  Static noise texture overlay
//

import SwiftUI

struct NoiseTextureView: View {
    let intensity: CGFloat
    @State private var noiseImage: UIImage?
    
    var body: some View {
        if let image = noiseImage {
            Image(uiImage: image)
                .resizable(resizingMode: .tile)
                .opacity(intensity)
        }
        else {
            Color.clear
                .onAppear {
                    generateNoiseTexture()
                }
        }
    }
    
    private func generateNoiseTexture() {
        let size = CGSize(width: 128, height: 128)
        let renderer = UIGraphicsImageRenderer(size: size)
        
        let image = renderer.image { context in
            let cgContext = context.cgContext
            
            guard let colorSpace = CGColorSpace(name: CGColorSpace.genericGrayGamma2_2) else {
                return
            }
            
            var pixels = [UInt8](repeating: 0, count: Int(size.width * size.height))
            
            for i in 0..<pixels.count {
                pixels[i] = UInt8.random(in: 0...255)
            }
            
            guard let dataProvider = CGDataProvider(data: Data(pixels) as CFData),
                  let cgImage = CGImage(
                    width: Int(size.width),
                    height: Int(size.height),
                    bitsPerComponent: 8,
                    bitsPerPixel: 8,
                    bytesPerRow: Int(size.width),
                    space: colorSpace,
                    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
                    provider: dataProvider,
                    decode: nil,
                    shouldInterpolate: false,
                    intent: .defaultIntent
                  ) else {
                return
            }
            
            cgContext.draw(cgImage, in: CGRect(origin: .zero, size: size))
        }
        
        noiseImage = image
    }
}

#Preview {
    ZStack {
        LinearGradient(
            colors: [.blue, .purple, .pink],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        
        NoiseTextureView(intensity: 0.3)
            .blendMode(.overlay)
    }
    .ignoresSafeArea()
}




