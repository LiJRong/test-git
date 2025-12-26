//
//  WarmFocusBackgroundView.swift
//  好梦·Good_night
//
//  暖焦光晕背景：深棕暖焦渐变 + 中心柔和光晕 + 边缘深棕包裹
//

import SwiftUI

struct WarmFocusBackgroundView: View {
    @State private var breathingOpacity: Double = 0.35 // 初始透明度35%
    @State private var breathingScale: CGFloat = 1.0 // 初始缩放比例
    
    // 色彩体系设计
    private let deepBrown = Color(red: 0.227, green: 0.165, blue: 0.133) // #3A2A22 深棕底色
    private let warmYellowBrown = Color(red: 0.545, green: 0.431, blue: 0.310) // #8B6E4F 暖黄棕
    private let brownYellowTransition = Color(red: 0.416, green: 0.329, blue: 0.243) // #6A543E 棕黄过渡
    
    // 光影参数
    private let centerGlowDiameterRatio: CGFloat = 0.65 // 中心光晕直径占屏幕宽度65%
    private let edgeBlurRadius: CGFloat = 22 // 边缘模糊半径22pt
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 背景底层：深棕底色
                deepBrown
                    .ignoresSafeArea()
                
                // 中心光晕系统
                RadialGradient(
                    gradient: Gradient(colors: [
                        warmYellowBrown.opacity(breathingOpacity), // 中心光晕
                        brownYellowTransition.opacity(breathingOpacity * 0.7), // 过渡层
                        deepBrown.opacity(0.1) // 边缘融合
                    ]),
                    center: .center,
                    startRadius: 0,
                    endRadius: geometry.size.width * centerGlowDiameterRatio / 2
                )
                .scaleEffect(breathingScale)
                .blur(radius: edgeBlurRadius) // 光学聚焦模糊效果
                .animation(
                    Animation.easeInOut(duration: 15)
                        .repeatForever(autoreverses: true),
                    value: breathingOpacity
                )
            }
        }
        .onAppear {
            startBreathingAnimation()
        }
    }
    
    // 呼吸式光波动画
    private func startBreathingAnimation() {
        // 15秒循环呼吸动效
        let breathingAnimation = Animation
            .easeInOut(duration: 15)
            .repeatForever(autoreverses: true)
        
        // 透明度动效：35% → 40% → 35%
        withAnimation(breathingAnimation) {
            breathingOpacity = 0.40
        }
        
        // 缩放动效：100% → 102.5% → 100%（控制在5%以内）
        withAnimation(breathingAnimation.delay(2)) {
            breathingScale = 1.025
        }
    }
}

#Preview {
    WarmFocusBackgroundView()
}