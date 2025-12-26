//
//  ReportButtonView.swift
//  好梦·Good_night
//
//  右上角报告按钮：液态玻璃质感，极简柱状图icon
//

import SwiftUI

struct ReportButtonView: View {
    @State private var isPressed = false
    @State private var showRipple = false
    
    // 适配暖焦光晕背景的液态玻璃配色系统
    private let glassBackground = Color.white.opacity(0.15) // #FFFFFF15
    private let glassBlurRadius: CGFloat = 8 // 高斯模糊半径8pt
    private let glassBorderColor = Color.white.opacity(0.25) // #FFFFFF25 描边
    private let iconColor = Color(red: 0.961, green: 0.941, blue: 0.922) // #F5F0EB 暖白
    private let rippleColor = Color.white.opacity(0.08) // #FFFFFF8 波纹效果
    
    var body: some View {
        Button(action: {
            // iOS 26风格交互动效：更流畅的弹性动画
            withAnimation(.spring(response: 0.25, dampingFraction: 0.7)) {
                isPressed = true
                showRipple = true
            }
            
            // 延迟恢复状态（更自然的弹性动画）
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                    isPressed = false
                }
            }
            
            // 波纹扩散效果持续时间0.45秒（更长的动画）
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                withAnimation(.easeOut(duration: 0.25)) {
                    showRipple = false
                }
            }
            
            // 跳转到睡眠报告页面
            // TODO: 实现页面跳转逻辑
        }) {
            ZStack {
                // iOS 16液态玻璃背景
                Circle()
                    .fill(glassBackground)
                    .frame(width: 36, height: 36)
                    .overlay(
                        // 高斯模糊效果
                        Circle()
                            .fill(Color.white.opacity(0.08))
                            .blur(radius: glassBlurRadius)
                    )
                    .overlay(
                        // 半透明描边
                        Circle()
                            .stroke(glassBorderColor, lineWidth: 1)
                    )
                
                // 波纹扩散动效
                if showRipple {
                    Circle()
                        .fill(rippleColor)
                        .frame(width: 36, height: 36)
                        .scaleEffect(showRipple ? 1.1 : 1.0)
                        .opacity(showRipple ? 0 : 1)
                        .animation(.easeOut(duration: 0.4), value: showRipple)
                }
                
                // 极简柱状图icon - 统一月光黄配色
                HStack(spacing: 1.5) {
                    ForEach(0..<3, id: \.self) { index in
                        Rectangle()
                            .fill(iconColor)
                            .frame(width: 1.5, height: index == 1 ? 10 : 6)
                            .cornerRadius(0.75)
                    }
                }
                .padding(6) // 与按钮边缘间距6pt
            }
        }
        .scaleEffect(isPressed ? 1.05 : 1.0)
        .animation(.easeInOut(duration: 0.3), value: isPressed)
    }
}

#Preview {
    ReportButtonView()
        .padding()
        .background(Color(red: 0.122, green: 0.161, blue: 0.216)) // #1F2937 深灰蓝
}