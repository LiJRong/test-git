//
//  NightSkyBackgroundView.swift
//  好梦·Good_night
//
//  夜空动态背景：星星闪烁与云朵移动效果
//

import SwiftUI

struct NightSkyBackgroundView: View {
    @State private var starOpacity: [Double] = Array(repeating: 0.2, count: 15)
    @State private var cloudOffset: CGFloat = 1000 // 使用固定值，实际应用中可以使用GeometryReader获取屏幕尺寸
    @State private var cloudOpacity: Double = 0.1
    
    // 星星位置（随机分布在屏幕上半部分）
    private let starPositions: [CGPoint] = [
        CGPoint(x: 0.2, y: 0.1), CGPoint(x: 0.8, y: 0.15), CGPoint(x: 0.4, y: 0.2),
        CGPoint(x: 0.6, y: 0.25), CGPoint(x: 0.3, y: 0.3), CGPoint(x: 0.7, y: 0.35),
        CGPoint(x: 0.1, y: 0.4), CGPoint(x: 0.9, y: 0.45), CGPoint(x: 0.5, y: 0.5),
        CGPoint(x: 0.2, y: 0.55), CGPoint(x: 0.8, y: 0.6), CGPoint(x: 0.4, y: 0.65),
        CGPoint(x: 0.6, y: 0.7), CGPoint(x: 0.3, y: 0.75), CGPoint(x: 0.7, y: 0.8)
    ]
    
    // 星星大小（2-6pt）
    private let starSizes: [CGFloat] = [2, 3, 4, 5, 6, 2, 3, 4, 5, 6, 2, 3, 4, 5, 6]
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 星星层
                ForEach(0..<15, id: \.self) { index in
                    Circle()
                        .fill(Color.white.opacity(starOpacity[index]))
                        .frame(width: starSizes[index], height: starSizes[index])
                        .position(
                            x: geometry.size.width * starPositions[index].x,
                            y: geometry.size.height * starPositions[index].y
                        )
                }
                
                // 云朵层
                CloudShape()
                    .fill(Color.white.opacity(cloudOpacity))
                    .frame(width: 120, height: 40)
                    .offset(x: cloudOffset, y: geometry.size.height * 0.3)
                    .blur(radius: 8)
            }
        }
        .onAppear {
            startStarAnimations()
            startCloudAnimation()
        }
    }
    
    private func startStarAnimations() {
        // 随机启动星星闪烁动画
        for i in 0..<15 {
            let delay = Double.random(in: 0...5)
            let duration = Double.random(in: 0.5...1.0)
            
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                withAnimation(.easeInOut(duration: duration).repeatForever(autoreverses: true)) {
                    starOpacity[i] = 0.4
                }
            }
        }
    }
    
    private func startCloudAnimation() {
        // 云朵从左向右移动，15秒完成一次
        withAnimation(.linear(duration: 15).repeatForever(autoreverses: false)) {
            cloudOffset = -1000 - 120 // 使用固定值，实际应用中可以使用GeometryReader获取屏幕尺寸
        }
        
        // 云朵透明度轻微变化
        withAnimation(.easeInOut(duration: 3).repeatForever(autoreverses: true)) {
            cloudOpacity = 0.15
        }
    }
}

// 云朵形状
struct CloudShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        
        let width = rect.width
        let height = rect.height
        
        // 云朵主体
        path.addEllipse(in: CGRect(x: width * 0.2, y: height * 0.3, width: width * 0.3, height: height * 0.6))
        path.addEllipse(in: CGRect(x: width * 0.4, y: height * 0.1, width: width * 0.4, height: height * 0.8))
        path.addEllipse(in: CGRect(x: width * 0.6, y: height * 0.3, width: width * 0.3, height: height * 0.6))
        
        return path
    }
}

#Preview {
    NightSkyBackgroundView()
        .background(Color(red: 0.102, green: 0.169, blue: 0.294))
}