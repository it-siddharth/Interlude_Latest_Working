# Particle Burst Feature Documentation

## Overview
Particle burst effects appear at the exact moment when two users' trails collide, creating a beautiful visual celebration of connection.

**Implementation Date:** November 12, 2025

---

## ✨ Feature Description

### Visual Effect
- **Trigger:** Appears when trails from two users intersect
- **Appearance:** 12-20 small white dots that explode outward from collision point
- **Physics:** Radial burst with gravity pulling particles downward
- **Duration:** 1.5 seconds with smooth fade-out
- **Style:** Sharp, clean circles (no blur for crisp appearance)

### User Experience
When your drawing trail touches another person's trail:
1. **Haptic feedback** - Strong 300ms vibration
2. **Particle burst** - Visual explosion at contact point
3. **Synchronized** - Both users see the effect at the same moment

---

## 🏗️ Architecture

### Local-Only Particle Generation
**Design Decision:** Particles are generated locally on each device rather than synced via Firebase.

**Why This Approach?**
- ✅ **No stale particles** - Eliminates old bursts appearing at past collision locations
- ✅ **Reduced Firebase load** - No unnecessary data for short-lived visual effects
- ✅ **Lower latency** - Instant particle generation without network round-trip
- ✅ **Simpler code** - No sync logic, observers, or cleanup needed
- ✅ **Both users see effects** - Each device detects the same collision independently

### How It Works
1. **Collision Detection** - Runs on both devices simultaneously
2. **Local Generation** - Each device creates its own particle burst
3. **Physics Simulation** - Particles animate independently on each device
4. **Automatic Cleanup** - Dead particles removed after 1.5 seconds

---

## 📝 Implementation Details

### 1. Data Models (`Models/TrailPoint.swift`)

#### Particle Struct
```swift
struct Particle: Identifiable, Codable {
    let id: String
    var x: Double           // Normalized position (0.0-1.0)
    var y: Double           // Normalized position (0.0-1.0)
    var vx: Double          // Velocity X (normalized units/sec)
    var vy: Double          // Velocity Y (normalized units/sec)
    let createdAt: TimeInterval
    var lifetime: Double    // Total lifetime (1.5 seconds)
    var opacity: Double     // Current opacity (0.0-1.0)
}
```

**Physics:**
- Position updates based on velocity each frame
- Gravity acceleration: 0.0002 units/frame² (downward)
- Opacity fades linearly from 1.0 → 0.0 over lifetime

#### ParticleBurst Struct
```swift
struct ParticleBurst: Identifiable, Codable {
    let id: String
    let x: Double           // Collision position
    let y: Double           // Collision position
    let createdAt: TimeInterval
    var particles: [Particle]
}
```

**Particle Generation:**
- Count: 15 particles per burst (in the 12-20 range)
- Direction: Random radial angles (0° to 360°)
- Speed: Random 0.05-0.15 normalized units/sec
- All particles spawn at exact collision point

### 2. Collision Detection (`Managers/CollisionDetector.swift`)

**Updated Return Type:**
```swift
struct CollisionEvent {
    let userId: String
    let position: CGPoint  // Screen coordinates of collision
}

func checkCollisions(...) -> [CollisionEvent]
```

**Collision Position:**
- Calculated as midpoint between local and remote trail points
- Provides precise location for particle burst spawn
- Returns array to handle multiple simultaneous collisions

### 3. Particle Management (`Managers/TrailSyncManager.swift`)

**Properties:**
```swift
var particleBursts: [ParticleBurst] = []  // Local only (no remote)
private var particleUpdateTimer: Timer?
private let particleUpdateInterval: TimeInterval = 1.0 / 60.0  // 60 FPS
```

**Burst Creation:**
```swift
func createParticleBurst(at point: CGPoint, screenSize: CGSize) {
    let x = Double(point.x / screenSize.width)
    let y = Double(point.y / screenSize.height)
    let burst = ParticleBurst(x: x, y: y, particleCount: 15)
    particleBursts.append(burst)
}
```

**Physics Update Loop:**
- Runs at 60 FPS via Timer
- Updates all particle positions and velocities
- Applies gravity to vertical velocity
- Fades opacity based on age
- Removes dead particles and bursts automatically

### 4. Rendering (`Views/DrawingCanvasView.swift`)

**Canvas Integration:**
```swift
TimelineView(.animation) { context in
    Canvas { ctx, size in
        // Draw trails...
        
        // Draw particle bursts
        for burst in trailSync.particleBursts {
            drawParticleBurst(context: ctx, burst: burst, size: size)
        }
    }
}
```

**Particle Rendering:**
- Size: 6pt diameter circles
- Color: White (for visibility on gradient background)
- Opacity: Respects particle's current opacity value
- No blur: Sharp, clean appearance
- Coordinates converted from normalized (0-1) to screen space

### 5. Touch Handler Integration

**Collision → Particle Creation:**
```swift
let collisionEvents = collisionDetector.checkCollisions(...)

for event in collisionEvents {
    trailSync.createParticleBurst(at: event.position, screenSize: screenSize)
}
```

---

## 🎯 Technical Specifications

### Particle Parameters
- **Count:** 15 per burst
- **Size:** 6pt diameter
- **Color:** White (#FFFFFF)
- **Blur:** None (sharp edges)
- **Lifetime:** 1.5 seconds
- **Initial Speed:** 0.05-0.15 normalized units/sec
- **Gravity:** 0.0002 normalized units/frame²
- **Fade:** Linear opacity decay

### Performance
- **Update Rate:** 60 FPS
- **Physics:** Simple position/velocity integration
- **Memory:** Automatic cleanup after 1.5s
- **Rendering:** Canvas-based, same as trails
- **Cost:** Negligible (max ~20 active particles at once)

### Coordinate System
- **Normalized Space:** All positions in 0.0-1.0 range
- **Resolution Independence:** Works on any screen size
- **Conversion:** Multiply by screen dimensions for rendering

---

## 🔧 Configuration

### Adjustable Parameters

To modify particle behavior, edit these values in `Models/TrailPoint.swift`:

**Particle Count:**
```swift
ParticleBurst(x: x, y: y, particleCount: 15)  // Change count here
```

**Lifetime:**
```swift
Particle(x: x, y: y, vx: vx, vy: vy, lifetime: 1.5)  // Seconds
```

**Speed Range:**
```swift
let speed = Double.random(in: 0.05...0.15)  // Adjust min/max
```

**Gravity Strength:**
```swift
mutating func update(deltaTime: TimeInterval, gravity: Double = 0.0002)
```

**Particle Size** (in `DrawingCanvasView.swift`):
```swift
let particleSize: CGFloat = 6.0  // Diameter in points
```

---

## 🐛 Troubleshooting

### Particles Don't Appear
1. Check collision detection is working (haptic should still trigger)
2. Verify `particleBursts` array is being populated
3. Check Canvas rendering loop includes particle drawing

### Particles Appear at Wrong Locations
- Collision position is calculated as midpoint between trails
- Coordinates are normalized (0-1) before burst creation
- Ensure screen size is passed correctly to `createParticleBurst()`

### Performance Issues
- Check particle update timer interval (should be 1/60)
- Verify dead particles are being removed
- Monitor active burst count (should be low)

---

## 📊 Files Modified

### New Code
- `Models/TrailPoint.swift` - Particle and ParticleBurst structs (+90 lines)
- `Managers/TrailSyncManager.swift` - Particle management (+50 lines)
- `Managers/CollisionDetector.swift` - CollisionEvent struct (+10 lines)
- `Views/DrawingCanvasView.swift` - Particle rendering (+30 lines)

### Total Changes
- **Lines Added:** ~180 lines
- **Files Modified:** 4 files
- **New Structs:** 2 (Particle, ParticleBurst)
- **New Methods:** 3 (createParticleBurst, updateParticlePhysics, drawParticleBurst)

---

## 🎨 Design Rationale

### Why No Blur?
- **User Request:** Clear preference for sharp particles
- **Visual Clarity:** More defined, precise appearance
- **Performance:** Slightly more efficient without blur filter

### Why Local-Only (No Firebase Sync)?
- **Problem:** Firebase sync caused stale particles at old collision locations
- **Solution:** Generate particles locally on collision detection
- **Result:** Clean, instant particles with no persistence issues
- **Tradeoff:** None - both users detect collisions independently anyway

### Why 15 Particles?
- **User Request:** 12-20 particle range
- **Choice:** Middle value (15) for balanced visual impact
- **Result:** Noticeable without being overwhelming

### Why 1.5 Second Lifetime?
- **Trail Lifetime:** 3 seconds
- **Particle Lifetime:** 1.5 seconds (half of trail)
- **Rationale:** Particles disappear before trails, keeping focus on drawing
- **Experience:** Quick pop of celebration, then back to drawing

---

## 🚀 Future Enhancements (Optional)

### Possible Improvements
1. **Color Variation** - Match trail colors instead of always white
2. **Size Variation** - Random particle sizes for more organic look
3. **Rotation** - Add angular velocity for spinning particles
4. **Sparkle Effect** - Occasional brighter particles
5. **Sound Effect** - Subtle audio cue on collision
6. **Particle Trails** - Mini trails behind each particle

### Not Recommended
- ❌ Firebase sync (causes stale particle issues)
- ❌ Heavy blur effects (reduces clarity)
- ❌ Too many particles (visual clutter)
- ❌ Long lifetimes (distracting from drawing)

---

## 📈 Testing Checklist

- [x] Particles appear on collision
- [x] Correct position (midpoint of collision)
- [x] Radial explosion pattern
- [x] Gravity pulls particles down
- [x] Particles fade smoothly
- [x] Auto-cleanup after 1.5s
- [x] No stale particles from old collisions
- [x] Both users see particles
- [x] No performance impact
- [x] Sharp circles (no blur)

---

**Last Updated:** November 12, 2025  
**Status:** ✅ Complete and tested  
**Implementation Time:** ~2 hours  
**Token Usage:** ~20,000 tokens








