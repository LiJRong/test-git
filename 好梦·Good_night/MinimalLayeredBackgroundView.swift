//
//  MinimalLayeredBackgroundView.swift
//  好梦·Good_night
//
//  极简分层背景：低饱和质感 + 轻量动态 + 呼吸感氛围
//

import SwiftUI

struct MinimalLayeredBackgroundView: View {
    @State private var breathingOpacity: Double = 0.65 // 初始透明度65%
    @State private var textureScale: CGFloat = 1.0 // 纹理缩放比例
    
    // 色彩体系设计（Mobbin 低饱和风格）
    private let baseColor = Color(red: 0.122, green: 0.161, blue: 0.216) // #1F2937 深灰蓝
    private let gradientStart = Color(red: 0.294, green: 0.333, blue: 0.388) // #4B5563 浅灰蓝
    private let gradientEnd = Color(red: 0.216, green: 0.255, blue: 0.318) // #374151 中灰蓝
    private let textureColor = Color(red: 0.612, green: 0.639, blue: 0.686) // #9CA3AF 淡灰
    
    // 视觉参数
    private let gradientHeightRatio: CGFloat = 0.8 // 渐变过渡距离占屏幕高度80%
    private let centerBlurRadius: CGFloat = 15 // 中心区域高斯模糊15pt
    private let textureSize: CGFloat = 1.5 // 光斑纹理大小1-2pt
    private let textureDensity: CGFloat = 6 // 纹理密度6个/平方英寸
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 背景底层：深灰蓝基础氛围
                baseColor
                    .ignoresSafeArea()
                
                // 主渐变层：轴向渐变 + 中心柔化
                LinearGradient(
                    gradient: Gradient(colors: [
                        gradientStart.opacity(0.8), // 底部80%透明度
                        gradientEnd.opacity(0.6)    // 顶部60%透明度
                    ]),
                    startPoint: .bottom,
                    endPoint: .top
                )
                .opacity(breathingOpacity)
                .frame(height: geometry.size.height * gradientHeightRatio)
                .blur(radius: centerBlurRadius)
                
                // 氛围点缀层：极淡光斑纹理
                ForEach(0..<Int(textureDensity * (geometry.size.width * geometry.size.height) / 10000), id: \.self) { index in
                    Circle()
                        .fill(textureColor.opacity(Double.random(in: 0.05...0.08))) // 5%-8%透明度
                        .frame(width: textureSize, height: textureSize)
                        .scaleEffect(textureScale)
                        .position(
                            x: CGFloat.random(in: 0...geometry.size.width),
                            y: CGFloat.random(in: 0...geometry.size.height * 0.6) // 仅分布在上半部分
                        )
                }
            }
        }
        .onAppear {
            startBreathingAnimation()
        }
    }
    
    // 呼吸式脉冲动效
    private func startBreathingAnimation() {
        // 3秒循环呼吸动效
        let breathingAnimation = Animation
            .easeInOut(duration: 3)
            .repeatForever(autoreverses: true)
        
        // 背景渐变层透明度动效：65% → 70% → 65%
        withAnimation(breathingAnimation) {
            breathingOpacity = 0.70
        }
        
        // 光斑纹理缩放动效：1.0 → 1.02 → 1.0
        withAnimation(breathingAnimation.delay(0.5)) {
            textureScale = 1.02
        }
    }
}

#Preview {
    MinimalLayeredBackgroundView()
}