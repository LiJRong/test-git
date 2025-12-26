//
//  SleepActionButtonView.swift
//  好梦·Good_night
//
//  核心行动按钮：睡觉主按钮，第一层级视觉焦点（尺寸增大 + 呼吸动效）
//

import SwiftUI

struct SleepActionButtonView: View {
    @Binding var isSleepModeActive: Bool
    let onTap: () -> Void
    
    @State private var isPressed = false
    @State private var showRipple = false
    @State private var breathingScale: CGFloat = 1.0
    @State private var breathingOpacity: Double = 0.8
    
    // 按钮尺寸与视觉风格参数
    private let buttonSize: CGFloat = 120 // 直径120pt
    private let shadowBlur: CGFloat = 12 // 阴影模糊12pt
    private let shadowOffset: CGFloat = 3 // 阴影偏移3pt
    
    // iOS 26液态玻璃质感配色系统
    private let glassBackground = Color.white.opacity(0.2) // #FFFFFF20 半透明模糊层
    private let glassBlurRadius: CGFloat = 15 // 高斯模糊半径15pt
    private let glassBorderColor = Color.white.opacity(0.25) // #FFFFFF25 1pt半透明描边
    private let iconColor = Color(red: 0.961, green: 0.941, blue: 0.922) // #F5F0EB 暖白色
    private let shadowColor = Color.black.opacity(0.25) // #00000025 阴影
    private let rippleColor = Color.white.opacity(0.1) // #FFFFFF10 波纹效果
    
    // 内容样式参数
    private let iconSize: CGFloat = 36 // 月亮图标大小
    private let textSize: CGFloat = 30 // 文字大小30pt
    private let contentSpacing: CGFloat = 10 // 图标与文字间距10pt
    
    var body: some View {
        Button(action: {
            // 点击交互反馈
            withAnimation(.easeInOut(duration: 0.3)) {
                isPressed = true
                showRipple = true
            }
            
            // 执行点击操作
            onTap()
            
            // 恢复按钮状态
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    isPressed = false
                }
            }
            
            // 波纹扩散效果持续时间0.4秒
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.easeOut(duration: 0.3)) {
                    showRipple = false
                }
            }
        }) {
            ZStack {
                // 立体阴影效果
                Circle()
                    .fill(shadowColor)
                    .frame(width: buttonSize, height: buttonSize)
                    .blur(radius: shadowBlur)
                    .offset(y: shadowOffset)
                
                // 液态玻璃按钮主体（参与呼吸动效）
                Circle()
                    .fill(glassBackground)
                    .frame(width: buttonSize, height: buttonSize)
                    .overlay(
                        // 高斯模糊效果
                        Circle()
                            .fill(Color.white.opacity(0.15))
                            .blur(radius: glassBlurRadius)
                    )
                    .overlay(
                        // 1pt半透明描边
                        Circle()
                            .stroke(glassBorderColor, lineWidth: 1)
                    )
                    .scaleEffect(isPressed ? 0.95 : breathingScale) // 点击时收缩5%，平时呼吸动效
                    .opacity(isPressed ? 0.9 : breathingOpacity) // 点击时透明度变化
                
                // 波纹扩散动效（模拟玻璃轻触反馈）
                if showRipple {
                    Circle()
                        .fill(rippleColor)
                        .frame(width: buttonSize, height: buttonSize)
                        .scaleEffect(showRipple ? 1.1 : 1.0)
                        .opacity(showRipple ? 0 : 1)
                        .animation(.easeOut(duration: 0.4), value: showRipple)
                }
                
                // 按钮内容（不参与呼吸动效，保持稳定）
                VStack(spacing: contentSpacing) {
                    // 月亮图标（线条粗细4pt）
                    Image(systemName: "moon.fill")
                        .font(.system(size: iconSize, weight: .bold))
                        .foregroundColor(iconColor)
                    
                    // "睡觉"文字（SF Pro Bold 30pt）
                    Text("睡觉")
                        .font(.system(size: textSize, weight: .bold, design: .default))
                        .foregroundColor(iconColor)
                }
            }
        }
        .onAppear {
            // 启动呼吸动效
            startBreathingAnimation()
        }
    }
    
    // 呼吸动效实现
    private func startBreathingAnimation() {
        // 1.5秒循环呼吸动效
        let breathingAnimation = Animation
            .easeInOut(duration: 1.5)
            .repeatForever(autoreverses: true)
        
        // 缩放动效：100% → 105% → 100%
        withAnimation(breathingAnimation) {
            breathingScale = 1.05
        }
        
        // 透明度动效：80% → 85% → 80%
        withAnimation(breathingAnimation.delay(0.1)) {
            breathingOpacity = 0.85
        }
    }
}

#Preview {
    SleepActionButtonView(isSleepModeActive: .constant(false)) {
        print("开始睡眠")
    }
    .padding()
    .background(Color(red: 0.122, green: 0.161, blue: 0.216)) // #1F2937 深灰蓝深棕背景
}