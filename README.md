# Interlude - SwiftUI + Metal Home Screen

A stunning, interactive iOS home screen featuring animated mesh gradients, touch-driven glowing trails, and a comprehensive settings panel.

## Features

### 🎨 Animated Mesh Gradient
- 6 soft, animated blobs with layered sinusoidal motion
- Smooth, flowing gradients using Metal shaders
- Customizable colors, intensity, scale, and softness
- Subtle noise layer for organic movement
- Real-time adjustable parameters

### ✨ Touch-Driven Trail System
- Interactive glowing trails that follow your touch
- Three color modes:
  - **Rainbow**: Dynamic hue-shifting based on position and time
  - **Single**: Solid color trails
  - **Gradient**: Smooth color transitions across the trail
- Velocity-sensitive sizing
- Progressive blur and opacity for natural fadeout
- Smooth cubic ease-out animation

### 🎛️ Comprehensive Settings Panel
- Real-time parameter adjustment with sliders
- Color pickers for gradient colors and background
- Toggle controls for trails and noise layer
- Segmented control for trail color modes
- Material design with blur and transparency
- Smooth animations (0.3s easeInOut)

### ⚡ Performance
- Target: iOS 18+
- Smooth 60fps on iPhone 16 Pro simulator
- Metal shader for GPU-accelerated rendering
- Efficient trail management (max 30 blobs)
- Minimal per-frame allocations

## Architecture

### Files
1. **Shader.metal**
   - Stitchable Metal shader function `meshGradient`
   - 6 animated blobs with soft falloff
   - Noise-based flow distortion
   - Soft additive blending

2. **MeshGradientView.swift**
   - Main view orchestrating all components
   - Trail system with gesture handling
   - Settings panel with parameter controls
   - Noise layer overlay
   - State management

3. **ContentView.swift**
   - Root view presenting `MeshGradientView` full screen

### Default Parameters

#### Mesh Gradient
- Intensity: 1.25
- Scale: 1.06
- Softness: 0.53
- Speed: 1.0
- Style: 1.0
- Noise Amount: 0.08
- Noise Scale: 600
- Colors: Randomized on launch

#### Trail System
- Intensity: 1.0
- Blob Size: 70.07
- Speed Sensitivity: 0.16
- Fade Time: 2.5s
- Blur: 11.12
- Saturation: 0.8
- Brightness: 0.9
- Color Mode: Rainbow (0)

#### Noise Layer
- Enabled: true
- Opacity: 0.15

## Usage

1. Open `Interlude.xcodeproj` in Xcode 16+
2. Select iPhone 16 Pro (or any iOS 18+ device/simulator)
3. Build and run (⌘R)
4. Touch and drag to create trails
5. Tap the gear icon (top-right) to open settings
6. Experiment with parameters in real-time

## Technical Details

### Metal Shader
- Uses `[[ stitchable ]]` attribute for SwiftUI integration
- Normalized device coordinates [0,1]²
- Multi-frequency motion for organic animation
- Safe parameter clamping
- Efficient smoothstep falloff

### Trail System
- Canvas-based rendering for compositing control
- Normalized touch coordinates for resolution independence
- Velocity calculation from touch delta
- Progressive sizing/blur/opacity for visual depth
- Cubic ease-out fade animation (1 - (1 - p)³)
- Screen blend mode for additive appearance

### Settings Panel
- ScrollView for overflow handling
- Material blur background (.ultraThinMaterial)
- Reusable parameter row components
- Color picker integration
- Conditional UI based on toggles
- View identity forcing with `applyCounter` for shader updates

## Requirements

- iOS 18.2+
- Xcode 16.2+
- Metal-capable device
- Swift 5.0

## Build Status

✅ Successfully builds for iOS Simulator (iPhone 16 Pro)
✅ All Metal shaders compile correctly
✅ No linter errors

## License

Built as a demo project for advanced iOS graphics engineering.

---

**Enjoy the mesmerizing gradients! 🌈✨**

