//
//  SleepTimeSettingsPanelView.swift
//  好梦·Good_night
//
//  睡眠时段设置面板：iOS底部弹出式面板设计
//

import SwiftUI

struct SleepTimeSettingsPanelView: View {
    @Binding var isPresented: Bool
    @Binding var bedtime: String
    @Binding var wakeupTime: String
    @Binding var selectedDays: [String]
    
    @State private var localBedtime: String
    @State private var localWakeupTime: String
    @State private var localSelectedDays: [String]
    
    // 配色系统
    private let moonlightYellow = Color(red: 0.941, green: 0.902, blue: 0.824) // #F0E6D2 月光黄
    private let starPurple = Color(red: 0.420, green: 0.361, blue: 0.647) // #6B5CA5 星云紫
    private let wheelBackground = Color(red: 0.176, green: 0.231, blue: 0.376) // #2D3B60 滚轮背景
    private let primaryText = Color.white.opacity(0.8) // #FFFFFF80 主要文字
    private let secondaryText = Color.white.opacity(0.6) // #FFFFFF60 次要文字
    private let overlayBackground = Color.black.opacity(0.3) // #00000030 背景蒙层
    
    // 日期选项
    private let weekDays = ["周一", "周二", "周三", "周四", "周五", "周六", "周日"]
    
    init(isPresented: Binding<Bool>, bedtime: Binding<String>, wakeupTime: Binding<String>, selectedDays: Binding<[String]>) {
        self._isPresented = isPresented
        self._bedtime = bedtime
        self._wakeupTime = wakeupTime
        self._selectedDays = selectedDays
        self._localBedtime = State(initialValue: bedtime.wrappedValue)
        self._localWakeupTime = State(initialValue: wakeupTime.wrappedValue)
        self._localSelectedDays = State(initialValue: selectedDays.wrappedValue)
    }
    
    var body: some View {
        ZStack {
            // 背景蒙层
            Color.black.opacity(0.3)
                .ignoresSafeArea()
                .onTapGesture {
                    dismissPanel()
                }
            
            // 底部面板
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 0) {
                    // 顶部标题区
                    VStack(spacing: 16) {
                        Text("睡眠时段设置")
                            .font(.system(size: 16, weight: .semibold, design: .default))
                            .foregroundColor(moonlightYellow)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 24)
                    .padding(.horizontal, 20)
                    
                    // 时间设置区
                    VStack(spacing: 20) {
                        HStack(spacing: 20) {
                            // 入睡时间
                            VStack(spacing: 8) {
                                Text("入睡时间")
                                    .font(.system(size: 14, weight: .regular, design: .default))
                                    .foregroundColor(secondaryText)
                                
                                TimePickerView(selectedTime: $localBedtime)
                            }
                            
                            // 起床时间
                            VStack(spacing: 8) {
                                Text("起床时间")
                                    .font(.system(size: 14, weight: .regular, design: .default))
                                    .foregroundColor(secondaryText)
                                
                                TimePickerView(selectedTime: $localWakeupTime)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // 日期范围区
                    VStack(spacing: 12) {
                        Text("应用日期")
                            .font(.system(size: 14, weight: .regular, design: .default))
                            .foregroundColor(secondaryText)
                        
                        HStack(spacing: 8) {
                            ForEach(weekDays, id: \.self) { day in
                                DayOptionButton(
                                    day: day,
                                    isSelected: localSelectedDays.contains(day),
                                    onTap: {
                                        toggleDaySelection(day)
                                    }
                                )
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    
                    // 底部操作区
                    HStack(spacing: 20) {
                        // 取消按钮
                        Button(action: {
                            dismissPanel()
                        }) {
                            Text("取消")
                                .font(.system(size: 16, weight: .regular, design: .default))
                                .foregroundColor(secondaryText)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(ScaleButtonStyle())
                        
                        // 确认按钮
                        Button(action: {
                            confirmSettings()
                        }) {
                            Text("确认")
                                .font(.system(size: 16, weight: .medium, design: .default))
                                .foregroundColor(moonlightYellow)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(ScaleButtonStyle())
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 24)
                    .padding(.bottom, 34)
                }
                .background(wheelBackground)
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
                .offset(y: isPresented ? 0 : UIScreen.main.bounds.height)
            }
        }
        .transition(.opacity)
        .animation(.easeInOut(duration: 0.3), value: isPresented)
    }
    
    private func dismissPanel() {
        withAnimation(.easeInOut(duration: 0.3)) {
            isPresented = false
        }
    }
    
    private func confirmSettings() {
        // 更新设置
        bedtime = localBedtime
        wakeupTime = localWakeupTime
        selectedDays = localSelectedDays
        
        // 发送设置更新通知
        NotificationCenter.default.post(
            name: NSNotification.Name("SleepSettingsUpdated"),
            object: nil,
            userInfo: [
                "bedtime": bedtime,
                "wakeupTime": wakeupTime,
                "selectedDays": selectedDays
            ]
        )
        
        dismissPanel()
    }
    
    private func toggleDaySelection(_ day: String) {
        withAnimation(.easeInOut(duration: 0.2)) {
            if localSelectedDays.contains(day) {
                localSelectedDays.removeAll { $0 == day }
            } else {
                localSelectedDays.append(day)
            }
        }
    }
}

// 时间选择器组件
struct TimePickerView: View {
    @Binding var selectedTime: String
    
    @State private var selectedHour = 0
    @State private var selectedMinute = 0
    
    private let hours = Array(0...23)
    private let minutes = Array(0...59)
    
    private let wheelBackground = Color(red: 0.176, green: 0.231, blue: 0.376) // #2D3B60
    private let selectedText = Color(red: 0.941, green: 0.902, blue: 0.824) // #F0E6D2
    private let unselectedText = Color.white.opacity(0.6) // #FFFFFF60
    
    var body: some View {
        HStack(spacing: 4) {
            // 小时选择器
            Picker("", selection: $selectedHour) {
                ForEach(hours, id: \.self) { hour in
                    Text(String(format: "%02d", hour))
                        .font(.system(size: 18, weight: .regular, design: .default))
                        .foregroundColor(selectedHour == hour ? selectedText : unselectedText)
                }
            }
            .pickerStyle(WheelPickerStyle())
            .frame(width: 60)
            .onChange(of: selectedHour) { _ in
                updateSelectedTime()
            }
            
            Text(":")
                .font(.system(size: 18, weight: .regular, design: .default))
                .foregroundColor(unselectedText)
            
            // 分钟选择器
            Picker("", selection: $selectedMinute) {
                ForEach(minutes, id: \.self) { minute in
                    Text(String(format: "%02d", minute))
                        .font(.system(size: 18, weight: .regular, design: .default))
                        .foregroundColor(selectedMinute == minute ? selectedText : unselectedText)
                }
            }
            .pickerStyle(WheelPickerStyle())
            .frame(width: 60)
            .onChange(of: selectedMinute) { _ in
                updateSelectedTime()
            }
        }
        .padding(8)
        .background(wheelBackground)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .onAppear {
            parseSelectedTime()
        }
    }
    
    private func parseSelectedTime() {
        let components = selectedTime.split(separator: ":")
        if components.count == 2 {
            if let hour = Int(components[0]), let minute = Int(components[1]) {
                selectedHour = hour
                selectedMinute = minute
            }
        }
    }
    
    private func updateSelectedTime() {
        selectedTime = String(format: "%02d:%02d", selectedHour, selectedMinute)
    }
}

// 日期选项按钮组件
struct DayOptionButton: View {
    let day: String
    let isSelected: Bool
    let onTap: () -> Void
    
    private let selectedColor = Color(red: 0.420, green: 0.361, blue: 0.647).opacity(0.2) // #6B5CA520
    private let unselectedBorder = Color.white.opacity(0.3) // #FFFFFF30
    private let textColor = Color.white.opacity(0.8) // #FFFFFF80
    
    var body: some View {
        Button(action: onTap) {
            Text(day)
                .font(.system(size: 12, weight: .regular, design: .default))
                .foregroundColor(textColor)
                .frame(width: 30, height: 30)
                .background(isSelected ? selectedColor : Color.clear)
                .overlay(
                    Circle()
                        .stroke(unselectedBorder, lineWidth: 1)
                )
                .clipShape(Circle())
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// 缩放按钮样式
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 1.05 : 1.0)
            .animation(.easeInOut(duration: 0.2), value: configuration.isPressed)
    }
}

#Preview {
    SleepTimeSettingsPanelView(
        isPresented: .constant(true),
        bedtime: .constant("23:00"),
        wakeupTime: .constant("07:30"),
        selectedDays: .constant(["周一", "周二", "周三", "周四", "周五"])
    )
}