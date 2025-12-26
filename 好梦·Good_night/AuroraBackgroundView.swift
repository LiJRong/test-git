//
//  AuroraBackgroundView.swift
//  好梦·Good_night
//
//  远景极光背景：低饱和冷调色彩与45秒舒缓流动动画
//

import SwiftUI

struct AuroraBackgroundView: View {
    @State private var gradientOffset: CGFloat = 0
    @State private var screenHeight: CGFloat = 0
    @State private var screenWidth: CGFloat = 0
    @State private var auroraOpacity: Double = 0.12 // 初始透明度12%
    @State private var blurRadius: CGFloat = 15 // 初始模糊半径15pt
    @State private var starOffset: CGFloat = 0 // 星星微动偏移
    
    // 色彩体系：低饱和冷调为主
    private let nightSkyColor = Color(red: 18/255, green: 26/255, blue: 41/255) // #121A29 深灰蓝
    private let auroraMainColor = Color(red: 74/255, green: 128/255, blue: 168/255, opacity: 0.12) // #4A80A8 淡青蓝 12%
    private let auroraSecondaryColor = Color(red: 106/255, green: 106/255, blue: 200/255, opacity: 0.10) // #6A6AC8 浅紫 10%
    
    // 雪地反光层颜色
    private let snowReflectionColor = Color.white.opacity(0.05) // #FFFFFF5%
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 获取屏幕尺寸用于动态计算
                Color.clear
                    .onAppear {
                        screenHeight = geometry.size.height
                        screenWidth = geometry.size.width
                    }
                
                // 背景底层：深灰蓝夜空
                nightSkyColor
                    .ignoresSafeArea()
                
                // 雪地反光层：屏幕下半部分20%
                Rectangle()
                    .fill(snowReflectionColor)
                    .frame(height: screenHeight * 0.2)
                    .position(x: screenWidth / 2, y: screenHeight * 0.9)
                
                // 极光主光带：宽幅弥散光带（占屏幕水平30%-40%）
                Rectangle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                auroraMainColor,
                                auroraSecondaryColor,
                                auroraMainColor
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: screenWidth * 0.35, height: screenHeight * 0.3) // 宽幅光带
                    .offset(y: gradientOffset)
                    .opacity(auroraOpacity)
                    .blur(radius: blurRadius) // 高斯模糊边缘
                    .mask(
                        // 光带边缘遮罩，增强弥散效果
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    gradient: Gradient(colors: [
                                        .black.opacity(0.8),
                                        .black.opacity(0.3),
                                        .black.opacity(0.8)
                                    ]),
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    )
                
                // 星光点缀：纯白8%-10%透明度，大小2-3pt随机分布
                ForEach(0..<20, id: \.self) { index in
                    Circle()
                        .fill(Color.white.opacity(Double.random(in: 0.08...0.10))) // #FFFFFF8%-10%
                        .frame(width: CGFloat.random(in: 2...3), height: CGFloat.random(in: 2...3))
                        .position(
                            x: screenWidth * CGFloat.random(in: 0.05...0.95),
                            y: screenHeight * CGFloat.random(in: 0.05...0.85)
                        )
                        .offset(x: starOffset * 0.5, y: starOffset * 0.5) // 星星微动
                }
            }
        }
        .onAppear {
            startAuroraAnimation()
            startOpacityAnimation()
            startBlurAnimation()
            startStarAnimation()
        }
    }
    
    // 极光流动动画：45秒完成一次位移，流动幅度6%
    private func startAuroraAnimation() {
        let flowAmplitude = screenHeight * 0.06 // 屏幕高度的6%
        withAnimation(.easeInOut(duration: 45).repeatForever(autoreverses: true)) {
            gradientOffset = -flowAmplitude // 轻微漂移
        }
    }
    
    // 透明度波动动画：10%-18%循环变化
    private func startOpacityAnimation() {
        withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
            auroraOpacity = 0.10 // 最低透明度10%
        }
        
        // 延迟启动反向动画
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            withAnimation(.easeInOut(duration: 8).repeatForever(autoreverses: true)) {
                auroraOpacity = 0.18 // 最高透明度18%
            }
        }
    }
    
    // 模糊半径动画：5-15pt缓慢变化，每10秒一次循环
    private func startBlurAnimation() {
        withAnimation(.easeInOut(duration: 10).repeatForever(autoreverses: true)) {
            blurRadius = 5 // 最小模糊半径5pt
        }
        
        // 延迟启动反向动画
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
            withAnimation(.easeInOut(duration: 10).repeatForever(autoreverses: true)) {
                blurRadius = 15 // 最大模糊半径15pt
            }
        }
    }
    
    // 星星微动动画：0.5pt以内的微小位移
    private func startStarAnimation() {
        withAnimation(.easeInOut(duration: 20).repeatForever(autoreverses: true)) {
            starOffset = 0.5 // 最大偏移0.5pt
        }
        
        // 延迟启动反向动画
        DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
            withAnimation(.easeInOut(duration: 20).repeatForever(autoreverses: true)) {
                starOffset = -0.5 // 反向偏移
            }
        }
    }
}

#Preview {
    AuroraBackgroundView()
        .frame(width: 400, height: 800)
}