//
//  BackgroundElementsView.swift
//  好梦·Good_night
//
//  背景元素：极光呼吸层和星尘粒子系统
//

import SwiftUI

struct BackgroundElementsView: View {
    @State private var auroraOffset: CGFloat = 0
    @State private var particlePositions: [CGPoint] = []
    @State private var particleVelocities: [CGPoint] = []
    @State private var strictMode = false
    
    // 配色系统
    private let auroraColors = [
        Color(red: 0.48, green: 0.48, blue: 0.78).opacity(0.15),  // 静谧紫 #7A7AC8，透明度15%
        Color(red: 0.39, green: 0.39, blue: 0.55).opacity(0.1)   // #63638F，透明度10%
    ]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 极光呼吸层：屏幕顶部1/5区域
                AuroraLayerView()
                    .frame(height: geometry.size.height / 5)
                    .position(x: geometry.size.width / 2, y: geometry.size.height / 10)
                    .offset(x: auroraOffset, y: 0)
                    .blur(radius: 60)  // blur(60px)
                    .opacity(0.8)
                
                // 星尘粒子系统
                ParticleSystemView(
                    particlePositions: $particlePositions,
                    particleVelocities: $particleVelocities,
                    strictMode: strictMode,
                    containerSize: geometry.size
                )
                
                // 抽象声波背景：3层同心圆
                SoundWaveBackgroundView()
                    .position(x: geometry.size.width / 2, y: geometry.size.height * 0.7)
                    .opacity(0.3)
            }
        }
        .onAppear {
            setupInitialState()
            startAnimations()
        }
    }
    
    private func setupInitialState() {
        // 初始化粒子位置（15个或5个，基于严格模式）
        let particleCount = strictMode ? 5 : 15
        particlePositions = (0..<particleCount).map { _ in
            CGPoint(
                x: CGFloat.random(in: 0...1000), // 使用固定范围，实际应用中可以使用GeometryReader获取屏幕尺寸
                y: CGFloat.random(in: 0...1000)
            )
        }
        
        // 初始化粒子速度（布朗运动，速度<15px/s）
        particleVelocities = (0..<particleCount).map { _ in
            CGPoint(
                x: CGFloat.random(in: -15...15),
                y: CGFloat.random(in: -15...15)
            )
        }
    }
    
    private func startAnimations() {
        // 极光流动动画：周期120秒，移动速度<5px/s
        withAnimation(
            Animation.linear(duration: 120.0)
                .repeatForever(autoreverses: true)
        ) {
            auroraOffset = 100  // 控制流动幅度
        }
        
        // 粒子布朗运动动画
        Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            updateParticlePositions()
        }
    }
    
    private func updateParticlePositions() {
        for i in 0..<particlePositions.count {
            // 布朗运动更新位置
            var newPosition = particlePositions[i]
            newPosition.x += particleVelocities[i].x * 0.1
            newPosition.y += particleVelocities[i].y * 0.1
            
            // 边界检测和反弹
            if newPosition.x < 0 || newPosition.x > 1000 {
                particleVelocities[i].x *= -1
                newPosition.x = max(0, min(1000, newPosition.x))
            }
            if newPosition.y < 0 || newPosition.y > 1000 {
                particleVelocities[i].y *= -1
                newPosition.y = max(0, min(1000, newPosition.y))
            }
            
            particlePositions[i] = newPosition
        }
    }
}

// 极光层组件
struct AuroraLayerView: View {
    @State private var breathingOpacity: Double = 0.3
    
    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.48, green: 0.48, blue: 0.78).opacity(0.2),
                Color(red: 0.30, green: 0.30, blue: 0.46).opacity(0.15),
                Color.clear
            ],
            startPoint: .top,
            endPoint: .bottom
        )
        .opacity(breathingOpacity)
        .onAppear {
            // 呼吸效果
            withAnimation(
                Animation.easeInOut(duration: 8.0)
                    .repeatForever(autoreverses: true)
            ) {
                breathingOpacity = 0.5
            }
        }
    }
}

// 粒子系统组件
struct ParticleSystemView: View {
    @Binding var particlePositions: [CGPoint]
    @Binding var particleVelocities: [CGPoint]
    let strictMode: Bool
    let containerSize: CGSize
    
    private let particleColor = Color(red: 0.39, green: 0.39, blue: 0.56).opacity(0.15)  // #63638F，透明度15%
    
    var body: some View {
        ForEach(0..<particlePositions.count, id: \.self) { index in
            Circle()
                .fill(particleColor)
                .frame(width: 1, height: 1)  // 1px微光点
                .position(particlePositions[index])
                .animation(
                    .linear(duration: 0.1),
                    value: particlePositions[index]
                )
        }
    }
}

// 声波背景组件
struct SoundWaveBackgroundView: View {
    @State private var pulseScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            // 第1层同心圆
            Circle()
                .stroke(
                    Color(red: 0.37, green: 0.37, blue: 0.55).opacity(0.1),
                    lineWidth: 1
                )
                .frame(width: 120, height: 120)
                .scaleEffect(pulseScale)
            
            // 第2层同心圆
            Circle()
                .stroke(
                    Color(red: 0.37, green: 0.37, blue: 0.55).opacity(0.08),
                    lineWidth: 1
                )
                .frame(width: 160, height: 160)
                .scaleEffect(pulseScale * 0.8)
            
            // 第3层同心圆
            Circle()
                .stroke(
                    Color(red: 0.37, green: 0.37, blue: 0.55).opacity(0.06),
                    lineWidth: 1
                )
                .frame(width: 200, height: 200)
                .scaleEffect(pulseScale * 0.6)
        }
        .onAppear {
            // 脉冲动画
            withAnimation(
                Animation.easeInOut(duration: 6.0)
                    .repeatForever(autoreverses: true)
            ) {
                pulseScale = 1.1
            }
        }
    }
}

#Preview {
    BackgroundElementsView()
}