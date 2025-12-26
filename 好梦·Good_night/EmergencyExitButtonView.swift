//
//  EmergencyExitButtonView.swift
//  好梦·Good_night
//
//  紧急退出按钮：10秒长按触发，带圆形进度环
//

import SwiftUI

struct EmergencyExitButtonView: View {
    let onExit: () -> Void
    @State private var isLongPressing = false
    @State private var longPressProgress: Double = 0.0
    @State private var showWarningIcon = false
    @State private var warningCount = 0
    @State private var showReminderText = false
    @State private var reminderTimer: Timer?
    
    // 配色系统
    private let exitTextColor = Color(red: 0.29, green: 0.29, blue: 0.42)  // #4A4A6A
    private let warningColor = Color(red: 0.72, green: 0.52, blue: 0.48)   // 珊瑚橙 #B8847A
    
    var body: some View {
        ZStack {
            // 长按进度环
            if isLongPressing {
                Circle()
                    .stroke(
                        AngularGradient(
                            colors: [exitTextColor.opacity(0.3), exitTextColor],
                            center: .center
                        ),
                        lineWidth: 2
                    )
                    .frame(width: 40, height: 40)
                    .rotationEffect(.degrees(-90))
                    .overlay(
                        Circle()
                            .trim(from: 0, to: longPressProgress)
                            .stroke(
                                exitTextColor,
                                lineWidth: 2
                            )
                            .rotationEffect(.degrees(-90))
                            .animation(.easeInOut(duration: 0.1), value: longPressProgress)
                    )
                    .scaleEffect(1.2)
                    .animation(.easeInOut(duration: 0.2), value: isLongPressing)
            }
            
            // 警告图标（第3次强制退出后显示）
            if showWarningIcon {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 24))
                    .foregroundColor(warningColor)
                    .position(x: 12, y: -12)
                    .transition(.scale.combined(with: .opacity))
            }
            
            // 退出按钮文字
            Text("长按退出")
                .font(.custom("PingFang SC Regular", size: 12))
                .foregroundColor(exitTextColor)
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.black.opacity(0.2))
                        .background(.ultraThinMaterial)
                )
                .scaleEffect(isLongPressing ? 0.95 : 1.0)
                .animation(.easeInOut(duration: 0.2), value: isLongPressing)
                .onLongPressGesture(
                    minimumDuration: 10.0,
                    pressing: { pressing in
                        withAnimation(.easeInOut(duration: 0.2)) {
                            isLongPressing = pressing
                            if pressing {
                                startLongPress()
                            } else {
                                cancelLongPress()
                            }
                        }
                    },
                    perform: {
                        completeLongPress()
                    }
                )
            
            // 提醒文案
            if showReminderText {
                Text("坚持早睡，健康回归")
                    .font(.custom("PingFang SC Regular", size: 10))
                    .foregroundColor(exitTextColor.opacity(0.8))
                    .padding(6)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.black.opacity(0.3))
                    )
                    .position(x: 0, y: 30)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .onAppear {
            loadWarningCount()
        }
    }
    
    private func startLongPress() {
        longPressProgress = 0.0
        
        // 每2秒显示一次提醒文案
        reminderTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.3)) {
                showReminderText = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    showReminderText = false
                }
            }
        }
        
        // 进度动画（10秒）
        withAnimation(.linear(duration: 10.0)) {
            longPressProgress = 1.0
        }
    }
    
    private func cancelLongPress() {
        reminderTimer?.invalidate()
        reminderTimer = nil
        
        withAnimation(.easeInOut(duration: 0.3)) {
            longPressProgress = 0.0
            showReminderText = false
        }
    }
    
    private func completeLongPress() {
        reminderTimer?.invalidate()
        reminderTimer = nil
        
        // 更新警告次数
        warningCount += 1
        saveWarningCount()
        
        // 第3次后显示警告图标
        if warningCount >= 3 {
            withAnimation(.easeInOut(duration: 0.5)) {
                showWarningIcon = true
            }
        }
        
        // 执行退出
        onExit()
        
        // 重置状态
        withAnimation(.easeInOut(duration: 0.3)) {
            longPressProgress = 0.0
            isLongPressing = false
            showReminderText = false
        }
    }
    
    private func loadWarningCount() {
        // 从UserDefaults加载警告次数
        warningCount = UserDefaults.standard.integer(forKey: "emergency_exit_count")
        showWarningIcon = warningCount >= 3
    }
    
    private func saveWarningCount() {
        // 保存警告次数到UserDefaults
        UserDefaults.standard.set(warningCount, forKey: "emergency_exit_count")
    }
}

#Preview {
    EmergencyExitButtonView {
        print("Emergency exit triggered")
    }
}