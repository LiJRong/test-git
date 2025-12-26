//
//  SleepModeTransitionView.swift
//  好梦·Good_night
//
//  三阶段强制流程动画：触发锁定→过渡安抚→深度锁定
//

import SwiftUI

struct SleepModeTransitionView: View {
    @Binding var isSleepModeActive: Bool
    @State private var currentStage: SleepStage = .idle
    @State private var screenBrightness: Double = 1.0
    @State private var appIconsOpacity: Double = 1.0
    @State private var appIconsScale: Double = 1.0
    @State private var appIconsBlur: Double = 0.0
    @State private var themeRippleProgress: Double = 0.0
    @State private var waveVolume: Double = 0.0
    @State private var isFrozen = false
    @State private var dragOffset: CGSize = .zero
    
    enum SleepStage {
        case idle
        case stage1_trigger  // 0-5秒
        case stage2_transition // 5-20秒
        case stage3_deep      // 20秒+
    }
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 覆盖层
                Color.black
                    .opacity(0.8)
                    .ignoresSafeArea()
                    .allowsHitTesting(true)
                
                // 阶段1：溶解淡出效果
                if currentStage == .stage1_trigger || currentStage == .stage2_transition {
                    AppIconsDissolveView(
                        opacity: appIconsOpacity,
                        scale: appIconsScale,
                        blur: appIconsBlur
                    )
                }
                
                // 阶段2：催眠主题涟漪展开
                if currentStage == .stage2_transition || currentStage == .stage3_deep {
                    ThemeRippleView(progress: themeRippleProgress)
                        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                }
                
                // 阶段3：冻结状态指示
                if currentStage == .stage3_deep {
                    FrozenStateIndicatorView()
                        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                }
                
                // 手势边界反馈
                if isFrozen {
                    DragBoundaryFeedbackView(offset: dragOffset)
                        .position(x: geometry.size.width / 2, y: geometry.size.height / 2)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    handleDragGesture(value: value, geometry: geometry)
                                }
                                .onEnded { _ in
                                    resetDragOffset()
                                }
                        )
                }
            }
            .brightness(1.0 - screenBrightness)
            .onAppear {
                startSleepSequence()
            }
            .onDisappear {
                resetSleepSequence()
            }
        }
    }
    
    private func startSleepSequence() {
        // 阶段1：触发锁定（0-5秒）
        currentStage = .stage1_trigger
        
        // 屏幕亮度线性降低至40%（5秒）
        withAnimation(.linear(duration: 5.0)) {
            screenBrightness = 0.4
        }
        
        // 应用图标溶解淡出
        withAnimation(.easeOut(duration: 2.0)) {
            appIconsOpacity = 0.0
            appIconsScale = 0.9
            appIconsBlur = 4.0
        }
        
        // 5秒后进入阶段2
        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
            startTransitionStage()
        }
    }
    
    private func startTransitionStage() {
        // 阶段2：过渡安抚（5-20秒）
        currentStage = .stage2_transition
        
        // 催眠主题从中心点涟漪展开
        withAnimation(.easeOut(duration: 3.0)) {
            themeRippleProgress = 1.0
        }
        
        // 白噪音波形从静默渐强
        withAnimation(.easeIn(duration: 2.0)) {
            waveVolume = 0.6
        }
        
        // 15秒后进入阶段3
        DispatchQueue.main.asyncAfter(deadline: .now() + 15.0) {
            startDeepLockStage()
        }
    }
    
    private func startDeepLockStage() {
        // 阶段3：深度锁定（20秒+）
        currentStage = .stage3_deep
        
        // 界面进入冻结状态
        withAnimation(.easeInOut(duration: 2.0)) {
            isFrozen = true
        }
        
        // 完全锁定交互
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            completeLockSequence()
        }
    }
    
    private func completeLockSequence() {
        // 锁定完成，保持冻结状态
        print("深度锁定完成 - 所有交互动画停止")
    }
    
    private func resetSleepSequence() {
        currentStage = .idle
        screenBrightness = 1.0
        appIconsOpacity = 1.0
        appIconsScale = 1.0
        appIconsBlur = 0.0
        themeRippleProgress = 0.0
        waveVolume = 0.0
        isFrozen = false
        dragOffset = .zero
    }
    
    private func handleDragGesture(value: DragGesture.Value, geometry: GeometryProxy) {
        let translation = value.translation
        let maxOffset: CGFloat = 8  // 弹性边界8px
        
        // 计算弹性效果
        let limitedOffset = CGSize(
            width: min(max(translation.width, -maxOffset), maxOffset),
            height: min(max(translation.height, -maxOffset), maxOffset)
        )
        
        dragOffset = limitedOffset
    }
    
    private func resetDragOffset() {
        withAnimation(.interpolatingSpring(stiffness: 300, damping: 20)) {
            dragOffset = .zero
        }
    }
}

// 应用图标溶解视图
struct AppIconsDissolveView: View {
    let opacity: Double
    let scale: Double
    let blur: Double
    
    var body: some View {
        // 模拟其他应用图标的溶解效果
        VStack(spacing: 20) {
            ForEach(0..<3, id: \.self) { row in
                HStack(spacing: 20) {
                    ForEach(0..<4, id: \.self) { col in
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 60, height: 60)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.1), lineWidth: 1)
                            )
                    }
                }
            }
        }
        .opacity(opacity)
        .scaleEffect(scale)
        .blur(radius: blur)
        .allowsHitTesting(false)
    }
}

// 主题涟漪视图
struct ThemeRippleView: View {
    let progress: Double
    
    var body: some View {
        ZStack {
            // 多层涟漪效果
            ForEach(0..<3, id: \.self) { index in
                Circle()
                    .stroke(
                        Color(red: 0.48, green: 0.48, blue: 0.78).opacity(0.2 - Double(index) * 0.05),
                        lineWidth: 2
                    )
                    .frame(width: 200 + CGFloat(index) * 100, height: 200 + CGFloat(index) * 100)
                    .scaleEffect(progress * (1.0 - Double(index) * 0.2))
                    .opacity(1.0 - progress)
            }
        }
    }
}

// 冻结状态指示器
struct FrozenStateIndicatorView: View {
    @State private var lockScale: CGFloat = 1.0
    
    var body: some View {
        Image(systemName: "lock.fill")
            .font(.system(size: 48))
            .foregroundColor(Color(red: 0.48, green: 0.48, blue: 0.78))
            .scaleEffect(lockScale)
            .onAppear {
                withAnimation(
                    Animation.easeInOut(duration: 2.0)
                        .repeatForever(autoreverses: true)
                ) {
                    lockScale = 1.1
                }
            }
    }
}

// 拖拽边界反馈视图
struct DragBoundaryFeedbackView: View {
    let offset: CGSize
    
    var body: some View {
        RoundedRectangle(cornerRadius: 24)
            .stroke(
                Color(red: 0.48, green: 0.48, blue: 0.78).opacity(0.3),
                lineWidth: 2
            )
            .frame(width: 200, height: 100)
            .offset(offset)
    }
}

#Preview {
    SleepModeTransitionView(isSleepModeActive: .constant(true))
}