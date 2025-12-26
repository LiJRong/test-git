//
//  SleepSettingsPanelView.swift
//  好梦·Good_night
//
//  睡眠时间设置面板
//

import SwiftUI

struct SleepSettingsPanelView: View {
    @Binding var isPresented: Bool
    @State private var bedtime: Date
    @State private var wakeupTime: Date
    @State private var selectedDays: Set<Weekday>
    
    enum Weekday: String, CaseIterable {
        case monday = "周一"
        case tuesday = "周二"
        case wednesday = "周三"
        case thursday = "周四"
        case friday = "周五"
        case saturday = "周六"
        case sunday = "周日"
    }
    
    init(isPresented: Binding<Bool>, initialBedtime: Date = Date(), initialWakeupTime: Date = Date()) {
        self._isPresented = isPresented
        
        // 设置默认时间（23:00 和 07:30）
        var bedtimeComponents = Calendar.current.dateComponents([.year, .month, .day], from: initialBedtime)
        bedtimeComponents.hour = 23
        bedtimeComponents.minute = 0
        self._bedtime = State(initialValue: Calendar.current.date(from: bedtimeComponents) ?? initialBedtime)
        
        var wakeupComponents = Calendar.current.dateComponents([.year, .month, .day], from: initialWakeupTime)
        wakeupComponents.hour = 7
        wakeupComponents.minute = 30
        self._wakeupTime = State(initialValue: Calendar.current.date(from: wakeupComponents) ?? initialWakeupTime)
        
        // 默认选中周一到周五
        self._selectedDays = State(initialValue: Set([.monday, .tuesday, .wednesday, .thursday, .friday]))
    }
    
    var body: some View {
        ZStack {
            // 半透明蒙版
            Color.black.opacity(0.3)
                .edgesIgnoringSafeArea(.all)
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        isPresented = false
                    }
                }
            
            // 设置面板
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 0) {
                    // 面板背景装饰 - 星云纹理
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.122, green: 0.184, blue: 0.314), // 深靛蓝 #1F2F50
                                    Color(red: 0.122, green: 0.184, blue: 0.314).opacity(0.95)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .overlay(
                            // 星云纹理（透明度5%）
                            Rectangle()
                                .fill(Color.white.opacity(0.05))
                                .mask(
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 200))
                                        .opacity(0.1)
                                )
                        )
                        .overlay(
                            // 顶部渐变边
                            Rectangle()
                                .fill(Color.white.opacity(0.1))
                                .frame(height: 1)
                                .offset(y: -0.5)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .overlay(
                            VStack(spacing: 0) {
                                // 顶部标题区
                                HStack {
                                    Text("睡眠设置")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(Color(red: 0.878, green: 0.906, blue: 1.0)) // #E0E7FF
                                    
                                    Spacer()
                                    
                                    Button("完成") {
                                        saveSettings()
                                        withAnimation(.easeInOut(duration: 0.25)) {
                                            isPresented = false
                                        }
                                    }
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(Color(red: 0.878, green: 0.906, blue: 1.0)) // #E0E7FF
                                    .scaleEffect(1.0)
                                    .onTapGesture {
                                        // 点击时轻微放大效果
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                            // 动画效果在按钮样式中实现
                                        }
                                    }
                                }
                                .padding(.horizontal, 24)
                                .padding(.top, 16)
                                .padding(.bottom, 20)
                                
                                // 时间段设置区
                                HStack(spacing: 20) {
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("就寝时间")
                                            .font(.system(size: 16, weight: .regular))
                                            .foregroundColor(Color.white.opacity(0.8)) // #FFFFFF80
                                        
                                        DatePicker("", selection: $bedtime, displayedComponents: .hourAndMinute)
                                            .labelsHidden()
                                            .colorMultiply(Color(red: 0.176, green: 0.231, blue: 0.376)) // 背景 #2D3B60
                                    }
                                    
                                    VStack(alignment: .leading, spacing: 8) {
                                        Text("起床时间")
                                            .font(.system(size: 16, weight: .regular))
                                            .foregroundColor(Color.white.opacity(0.8)) // #FFFFFF80
                                        
                                        DatePicker("", selection: $wakeupTime, displayedComponents: .hourAndMinute)
                                            .labelsHidden()
                                            .colorMultiply(Color(red: 0.176, green: 0.231, blue: 0.376)) // 背景 #2D3B60
                                    }
                                }
                                .frame(height: 120)
                                .padding(.horizontal, 24)
                                .padding(.bottom, 20)
                                
                                // 日期范围设置区
                                VStack(alignment: .leading, spacing: 12) {
                                    Text("应用日期")
                                        .font(.system(size: 16, weight: .regular))
                                        .foregroundColor(Color.white.opacity(0.8)) // #FFFFFF80
                                    
                                    HStack(spacing: 12) {
                                        ForEach(Weekday.allCases, id: \.self) { weekday in
                                            WeekdayButton(
                                                weekday: weekday,
                                                isSelected: selectedDays.contains(weekday)
                                            ) {
                                                toggleDaySelection(weekday)
                                            }
                                        }
                                    }
                                }
                                .padding(.horizontal, 24)
                                .padding(.bottom, 32)
                            }
                        )
                }
                .frame(height: 400) // 固定高度，实际应用中可以使用GeometryReader获取屏幕尺寸
            }
            .edgesIgnoringSafeArea(.bottom)
        }
        .transition(.move(edge: .bottom))
        .animation(.easeInOut(duration: 0.3), value: isPresented)
    }
    
    private func toggleDaySelection(_ weekday: Weekday) {
        withAnimation(.easeInOut(duration: 0.2)) {
            if selectedDays.contains(weekday) {
                selectedDays.remove(weekday)
            } else {
                selectedDays.insert(weekday)
            }
        }
    }
    
    private func saveSettings() {
        // 保存设置到UserDefaults或数据模型
        let bedtimeFormatter = DateFormatter()
        bedtimeFormatter.dateFormat = "HH:mm"
        
        let bedtimeString = bedtimeFormatter.string(from: bedtime)
        let wakeupString = bedtimeFormatter.string(from: wakeupTime)
        
        let selectedDaysText = selectedDays.map { $0.rawValue }.sorted().joined(separator: "、")
        
        print("睡眠设置已保存：就寝时间 \(bedtimeString)，起床时间 \(wakeupString)，应用日期：\(selectedDaysText)")
        
        // 发送通知更新首屏显示
        NotificationCenter.default.post(
            name: NSNotification.Name("SleepSettingsUpdated"),
            object: nil,
            userInfo: [
                "bedtime": bedtimeString,
                "wakeupTime": wakeupString,
                "selectedDays": selectedDays.map { $0.rawValue }
            ]
        )
    }
}

struct WeekdayButton: View {
    let weekday: SleepSettingsPanelView.Weekday
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            Text(weekday.rawValue)
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(isSelected ? 
                    Color(red: 0.941, green: 0.902, blue: 0.824) : // 选中时月光黄 #F0E6D2
                    Color.white.opacity(0.6) // 未选中 #FFFFFF60
                )
                .frame(width: 30, height: 30)
                .background(
                    Circle()
                        .fill(isSelected ? 
                            Color(red: 0.420, green: 0.361, blue: 0.647).opacity(0.5) : // 选中填充 #6B5CA5 半透明
                            Color.clear
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: isSelected ? 0 : 2) // 未选中时边框
                        )
                )
        }
        .scaleEffect(isSelected ? 1.1 : 1.0)
        .animation(.easeInOut(duration: 0.2), value: isSelected)
    }
}

// 圆角扩展 - 使用SwiftUI原生方式实现圆角

#Preview {
    SleepSettingsPanelView(isPresented: .constant(true))
}