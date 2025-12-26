//
//  ContentView.swift
//  好梦·Good_night
//
//  睡眠模式应用主界面：基于行动引导的四层级信息架构设计
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var items: [Item]
    
    // 状态管理
    @State private var isSleepModeActive = false
    @State private var currentTime = Date()
    @State private var sleepDuration: TimeInterval = 27000  // 默认7.5小时
    @State private var bedtimeTime = Date().addingTimeInterval(3600) // 默认1小时后就寝
    @State private var userName = "小A"
    
    // 睡眠设置相关状态
    @State private var showSleepSettingsPanel = false
    @State private var sleepSettingsBedtime = "23:00"
    @State private var sleepSettingsWakeupTime = "07:30"
    @State private var sleepSettingsDays = ["周一", "周二", "周三", "周四", "周五"]
    @State private var hasSleepSettings = false
    
    // 睡眠准备面板状态
    @State private var showSleepPreparationPanel = false
    
    // 配色系统（基于夜晚呼吸感设计）
    private let deepIndigo = Color(red: 0.102, green: 0.169, blue: 0.294) // #1A2B4B 深靛蓝
    private let darkPurpleBlue = Color(red: 0.176, green: 0.169, blue: 0.333) // #2D2B55 暗紫蓝
    private let moonlightYellow = Color(red: 0.941, green: 0.902, blue: 0.824) // #F0E6D2 月光黄
    private let starPurple = Color(red: 0.420, green: 0.361, blue: 0.647) // #6B5CA5 星云紫
    
    // 文字颜色系统
    private let primaryText = Color.white.opacity(0.8) // #FFFFFF80 主要文字
    private let secondaryText = Color.white.opacity(0.6) // #FFFFFF60 次要文字
    private let tertiaryText = Color.white.opacity(0.4) // #FFFFFF40 基础信息
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // 极简分层背景：低饱和质感 + 轻量动态 + 呼吸感氛围
                MinimalLayeredBackgroundView()
                    .ignoresSafeArea()
                
                // 主界面内容：终极精简优化 - 仅保留核心就寝功能
                ZStack {
                    // 左上角问候文案（第二层级信息）
                    VStack {
                        HStack {
                            Text(getGreetingText())
                                .font(.system(size: 16, weight: .medium, design: .default)) // SF Pro Medium 16pt
                                .foregroundColor(moonlightYellow) // #F0E6D2 月光黄
                                .padding(EdgeInsets(top: 20, leading: 20, bottom: 0, trailing: 0)) // 左上角位置
                            
                            Spacer()
                        }
                        Spacer()
                    }
                    
                    // 核心行动按钮（屏幕垂直+水平双居中）
                    VStack {
                        Spacer()
                        
                        SleepActionButtonView(isSleepModeActive: $isSleepModeActive) {
                            // 显示睡眠准备面板
                            withAnimation(.easeInOut(duration: 0.3)) {
                                showSleepPreparationPanel = true
                            }
                        }
                        
                        Spacer()
                    }
                    
                    // 右上角报告按钮（次要功能入口）
                    VStack {
                        HStack {
                            Spacer()
                            
                            ReportButtonView()
                                .padding(EdgeInsets(top: 20, leading: 0, bottom: 0, trailing: 20)) // 右上角位置
                            
                        }
                        Spacer()
                    }
                }
                
                // 睡眠模式覆盖层
                if isSleepModeActive {
                    SleepModeTransitionView(isSleepModeActive: $isSleepModeActive)
                        .transition(.opacity)
                }
                
                // 睡眠时段设置面板
                if showSleepSettingsPanel {
                    SleepTimeSettingsPanelView(
                        isPresented: $showSleepSettingsPanel,
                        bedtime: $sleepSettingsBedtime,
                        wakeupTime: $sleepSettingsWakeupTime,
                        selectedDays: $sleepSettingsDays
                    )
                    .zIndex(1)
                }
                
                // 睡眠准备面板
                if showSleepPreparationPanel {
                    SleepPreparationPanelView(isPresented: $showSleepPreparationPanel) { wakeUpTime, option in
                        // 用户确认开始睡眠，设置起床时间和睡前准备选项
                        setupSleepWithPreparation(wakeUpTime: wakeUpTime, option: option)
                    }
                    .zIndex(2)
                }
            }
        }
        .onAppear {
        setupInitialState()
        startTimeUpdates()
        setupSleepSettingsListener()
    }
    .onDisappear {
        cleanup()
        removeSleepSettingsListener()
    }
    }
    
    private func setupInitialState() {
        // 设置动画帧率限制为30fps，降低视觉皮层刺激
        AnimationProvider.setMaxFrameRate(30.0)
        
        // 注意：在SwiftUI中，屏幕亮度设置需要额外的权限和API
        // 这里暂时注释掉，实际应用中需要实现相应的亮度控制逻辑
        // UIScreen.main.brightness = 0.4  // 初始亮度40%
    }
    
    private func startTimeUpdates() {
        // 每秒更新时间
        Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
            currentTime = Date()
        }
    }
    
    private func startSleepMode() {
        // 开始睡眠模式
        withAnimation(.easeInOut(duration: 0.5)) {
            isSleepModeActive = true
        }
        
        // 注意：在SwiftUI中，屏幕亮度设置需要额外的权限和API
        // 这里暂时注释掉，实际应用中需要实现相应的亮度控制逻辑
        // UIScreen.main.brightness = 0.02
    }
    
    private func cleanup() {
        // 注意：在SwiftUI中，屏幕亮度设置需要额外的权限和API
        // 这里暂时注释掉，实际应用中需要实现相应的亮度控制逻辑
        // UIScreen.main.brightness = 1.0
    }
    
    private func setupSleepSettingsListener() {
        // 监听睡眠设置更新通知
        NotificationCenter.default.addObserver(
            forName: NSNotification.Name("SleepSettingsUpdated"),
            object: nil,
            queue: .main
        ) { notification in
            if let userInfo = notification.userInfo {
                if let bedtime = userInfo["bedtime"] as? String,
                   let wakeupTime = userInfo["wakeupTime"] as? String,
                   let selectedDays = userInfo["selectedDays"] as? [String] {
                    
                    // 更新睡眠设置
                    withAnimation(.easeInOut(duration: 0.3)) {
                        self.sleepSettingsBedtime = bedtime
                        self.sleepSettingsWakeupTime = wakeupTime
                        self.sleepSettingsDays = selectedDays
                        self.hasSleepSettings = true
                    }
                    
                    // 更新倒计时时间
                    self.updateBedtimeFromSettings(bedtime: bedtime)
                }
            }
        }
    }
    
    private func removeSleepSettingsListener() {
        // 移除通知监听器
        NotificationCenter.default.removeObserver(
            self,
            name: NSNotification.Name("SleepSettingsUpdated"),
            object: nil
        )
    }
    
    private func updateBedtimeFromSettings(bedtime: String) {
        // 解析时间字符串并更新bedtimeTime
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        if let time = formatter.date(from: bedtime) {
            let calendar = Calendar.current
            let components = calendar.dateComponents([.hour, .minute], from: time)
            let now = Date()
            
            // 设置今天的就寝时间
            var todayComponents = calendar.dateComponents([.year, .month, .day], from: now)
            todayComponents.hour = components.hour
            todayComponents.minute = components.minute
            
            if let todayBedtime = calendar.date(from: todayComponents) {
                if todayBedtime > now {
                    // 如果今天的就寝时间还没到
                    bedtimeTime = todayBedtime
                } else {
                    // 如果今天的就寝时间已过，设置为明天的
                    if let tomorrow = calendar.date(byAdding: .day, value: 1, to: now) {
                        var tomorrowComponents = calendar.dateComponents([.year, .month, .day], from: tomorrow)
                        tomorrowComponents.hour = components.hour
                        tomorrowComponents.minute = components.minute
                        bedtimeTime = calendar.date(from: tomorrowComponents) ?? now.addingTimeInterval(3600)
                    }
                }
            }
        }
    }
    
    // 获取问候文案（根据时间自动切换）
    private func getGreetingText() -> String {
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: currentTime)
        
        // 凌晨时段（00:00-05:00）显示"凌晨好！"
        if hour >= 0 && hour < 5 {
            return "凌晨好！"
        }
        
        // 其他时段显示"晚上好！"
        return "晚上好！"
    }
    
    // 设置睡眠准备参数并开始睡眠模式
    private func setupSleepWithPreparation(wakeUpTime: Date, option: SleepPreparationOption) {
        // 设置起床时间
        let calendar = Calendar.current
        let wakeUpComponents = calendar.dateComponents([.hour, .minute], from: wakeUpTime)
        
        // 计算睡眠时长（当前时间到起床时间）
        let now = Date()
        var sleepDuration: TimeInterval = 0
        
        if let wakeUpToday = calendar.date(bySettingHour: wakeUpComponents.hour ?? 7, 
                                         minute: wakeUpComponents.minute ?? 30, 
                                         second: 0, of: now) {
            if wakeUpToday > now {
                sleepDuration = wakeUpToday.timeIntervalSince(now)
            } else {
                // 如果今天的时间已过，设置为明天
                if let wakeUpTomorrow = calendar.date(byAdding: .day, value: 1, to: wakeUpToday) {
                    sleepDuration = wakeUpTomorrow.timeIntervalSince(now)
                }
            }
        }
        
        // 保存睡眠设置
        self.sleepDuration = sleepDuration
        
        // 根据选择的睡前准备选项设置音频播放
        switch option {
        case .whiteNoise:
            print("开始播放白噪音")
        case .podcast:
            print("开始播放播客")
        case .music:
            print("开始播放音乐")
        }
        
        // 延迟0.5秒后开始睡眠模式，让面板动画完成
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            startSleepMode()
        }
    }
}

#Preview {
    ContentView()
}
