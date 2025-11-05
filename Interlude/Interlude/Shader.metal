//
//  Shader.metal
//  Interlude
//

#include <metal_stdlib>
using namespace metal;

// Animated mesh gradient with full controls
[[ stitchable ]] half4 meshGradient(
    float2 position,
    half4 currentColor,
    float2 size,
    float time,
    float speed,
    float intensity,
    float scale,
    float softness,
    half4 colorA,
    half4 colorB,
    half4 colorC,
    half4 bgColor
) {
    // Normalize position to 0-1 based on actual size
    float2 uv = position / size;
    
    // Apply speed
    float t = time * speed;
    
    // Apply scale to movement range
    float moveRange = 0.35 * scale;
    
    // Start with background color
    float3 finalColor = float3(bgColor.r, bgColor.g, bgColor.b);
    float totalAlpha = 0.0;
    
    half4 colors[3] = {colorA, colorB, colorC};
    
    for (int i = 0; i < 6; i++) {
        float fi = float(i);
        
        // Multi-wave motion for organic movement
        float2 center = float2(
            0.5 + moveRange * sin(t * 0.5 + fi * 1.0) + moveRange * 0.4 * cos(t * 0.3 + fi * 0.5),
            0.5 + moveRange * cos(t * 0.6 + fi * 1.2) + moveRange * 0.4 * sin(t * 0.4 + fi * 0.7)
        );
        
        float dist = length(uv - center);
        
        // Base radius with scale and pulsing
        float baseRadius = 0.25 * scale;
        float radius = baseRadius + 0.05 * sin(t * 0.8 + fi) * scale;
        
        // Softness controls edge smoothness (higher values = softer edges)
        float edgeSoftness = max(0.01, softness * 0.5);
        float blobStrength = smoothstep(radius + edgeSoftness, radius - edgeSoftness, dist);
        
        if (blobStrength > 0.01) {
            // Get pure color from palette
            int colorIndex = i % 3;
            half4 col = colors[colorIndex];
            float3 blobColor = float3(col.r, col.g, col.b);
            
            // Use intensity as transparency/opacity control
            float alpha = blobStrength * intensity;
            finalColor = mix(finalColor, blobColor, alpha);
            totalAlpha = min(1.0, totalAlpha + alpha * 0.5);
        }
    }
    
    return half4(half3(finalColor), 1.0);
}
