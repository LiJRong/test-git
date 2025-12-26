//
//  SleepPreparationPanelView.swift
//  好梦·Good_night
//
//  睡眠准备面板：起床时间设置 + 睡前准备选择 + 行动按钮
//

import SwiftUI

struct SleepPreparationPanelView: View {
    @Binding var isPresented: Bool
    let onSleepStart: (Date, SleepPreparationOption) -> Void
    
    @State private var wakeUpTime = Date()
    @State private var selectedOption: SleepPreparationOption = .whiteNoise
    @State private var isButtonPressed = false
    @State private var showRipple = false
    
    // 动画状态
    @State private var titleOpacity: Double = 0
    @State private var timePickerOpacity: Double = 0
    @State private var optionsOpacity: Double = 0
    @State private var buttonOpacity: Double = 0
    
    // 视觉参数 - 适配极简分层背景
    private let panelBackground = LinearGradient(
        colors: [
            Color(red: 0.122, green: 0.161, blue: 0.216), // #1F2937 深灰蓝
            Color(red: 0.094, green: 0.133, blue: 0.188)   // #18222F 更深灰蓝
        ],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    private let starColor = Color(red: 0.941, green: 0.902, blue: 0.824).opacity(0.1) // #F0E6D210 月光黄半透明
    private let titleColor = Color(red: 0.941, green: 0.902, blue: 0.824) // #F0E6D2 月光黄，确保对比度≥4.5:1
    
    var body: some View {
        ZStack {
            // 半透明蒙版背景
            Color.black.opacity(0.3) // #00000030
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isPresented = false
                    }
                }
            
            // 睡眠准备面板主体
            VStack(spacing: 0) {
                // 标题区域
                HStack {
                    Text("准备睡觉！")
                        .font(.system(size: 18, weight: .semibold, design: .default))
                        .foregroundColor(titleColor)
                    Spacer()
                }
                .padding(.top, 20)
                .padding(.leading, 20)
                .opacity(titleOpacity)
                
                // 起床时间设置
                VStack(spacing: 8) {
                    Text("起床时间")
                        .font(.system(size: 16, weight: .medium, design: .default))
                        .foregroundColor(Color(red: 0.941, green: 0.902, blue: 0.824)) // #F0E6D2
                    
                    // iOS 原生滚轮式时间选择器
                    ZStack {
                        // 液态玻璃背景
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.15)) // #FFFFFF15
                            .frame(height: 120)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                                    .blur(radius: 8) // 高斯模糊8pt
                            )
                        
                        DatePicker("", selection: $wakeUpTime, displayedComponents: .hourAndMinute)
                            .datePickerStyle(WheelDatePickerStyle())
                            .labelsHidden()
                            .colorScheme(.dark)
                            .accentColor(titleColor)
                            .padding(.horizontal, 8)
                    }
                    .frame(height: 120)
                }
                .padding(.top, 30)
                .opacity(timePickerOpacity)
                
                // 睡前准备选择
                VStack(spacing: 16) {
                    Text("睡前准备")
                        .font(.system(size: 16, weight: .medium, design: .default))
                        .foregroundColor(Color(red: 0.941, green: 0.902, blue: 0.824)) // #F0E6D2
                    
                    // 横向滚动选项卡
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 20) {
                            ForEach(SleepPreparationOption.allCases, id: \.self) { option in
                                SleepOptionCard(
                                    option: option,
                                    isSelected: selectedOption == option,
                                    onSelect: { selectedOption = option }
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.top, 24)
                .opacity(optionsOpacity)
                
                Spacer()
                
                // 底部行动按钮
                Button(action: {
                    // 点击交互反馈
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isButtonPressed = true
                        showRipple = true
                    }
                    
                    // 执行睡眠开始操作
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                        onSleepStart(wakeUpTime, selectedOption)
                        withAnimation(.easeInOut(duration: 0.3)) {
                            isPresented = false
                        }
                    }
                    
                    // 波纹扩散效果
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        withAnimation(.easeOut(duration: 0.3)) {
                            showRipple = false
                            isButtonPressed = false
                        }
                    }
                }) {
                    ZStack {
                        // 液态玻璃圆形按钮
                        Circle()
                            .fill(Color.white.opacity(0.18)) // #FFFFFF18
                            .frame(width: 80, height: 80)
                            .overlay(
                                Circle()
                                    .fill(Color.white.opacity(0.12))
                                    .blur(radius: 10) // 高斯模糊10pt
                            )
                            .scaleEffect(isButtonPressed ? 0.97 : 1.0) // 点击时收缩3%
                        
                        // 波纹扩散动效
                        if showRipple {
                            Circle()
                                .fill(Color.white.opacity(0.08)) // #FFFFFF8
                                .frame(width: 80, height: 80)
                                .scaleEffect(showRipple ? 1.1 : 1.0)
                                .opacity(showRipple ? 0 : 1)
                                .animation(.easeOut(duration: 0.4), value: showRipple)
                        }
                        
                        Text("现在就躺下")
                            .font(.system(size: 20, weight: .bold, design: .default))
                            .foregroundColor(titleColor)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .frame(width: 60)
                    }
                }
                .padding(.bottom, 20)
                .opacity(buttonOpacity)
            }
            .frame(width: UIScreen.main.bounds.width - 40, height: 500)
            .background(
                ZStack {
                    // 极淡极光渐变背景
                    panelBackground
                    
                    // 半透明星星点缀
                    ForEach(0..<5, id: \.self) { index in
                        Circle()
                            .fill(starColor)
                            .frame(width: CGFloat.random(in: 2...4), height: CGFloat.random(in: 2...4))
                            .position(
                                x: CGFloat.random(in: 20...(UIScreen.main.bounds.width - 60)),
                                y: CGFloat.random(in: 50...450)
                            )
                    }
                }
            )
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
            .offset(y: isPresented ? 0 : UIScreen.main.bounds.height)
            .animation(.easeInOut(duration: 0.3), value: isPresented)
        }
        .onAppear {
            // 启动分层加载动画
            startStaggeredAnimation()
        }
    }
    
    // 分层加载动画
    private func startStaggeredAnimation() {
        withAnimation(.easeInOut(duration: 0.3).delay(0.1)) {
            titleOpacity = 1
        }
        
        withAnimation(.easeInOut(duration: 0.3).delay(0.2)) {
            timePickerOpacity = 1
        }
        
        withAnimation(.easeInOut(duration: 0.3).delay(0.3)) {
            optionsOpacity = 1
        }
        
        withAnimation(.easeInOut(duration: 0.3).delay(0.4)) {
            buttonOpacity = 1
        }
    }
}

// 睡前准备选项枚举
enum SleepPreparationOption: CaseIterable {
    case whiteNoise, podcast, music
    
    var iconName: String {
        switch self {
        case .whiteNoise: return "waveform"
        case .podcast: return "mic.fill"
        case .music: return "music.note"
        }
    }
    
    var title: String {
        switch self {
        case .whiteNoise: return "白噪音"
        case .podcast: return "播客"
        case .music: return "音乐"
        }
    }
}

// 睡前选项卡片组件
struct SleepOptionCard: View {
    let option: SleepPreparationOption
    let isSelected: Bool
    let onSelect: () -> Void
    
    private let cardColor = Color.white.opacity(0.15) // #FFFFFF15
    private let selectedColor = Color(red: 0.941, green: 0.902, blue: 0.824) // #F0E6D2 月光黄
    private let textColor = Color.white.opacity(0.6) // #FFFFFF60
    
    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 8) {
                // 图标
                Image(systemName: option.iconName)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(isSelected ? selectedColor : Color(red: 0.961, green: 0.941, blue: 0.922)) // #F5F0EB
                
                // 文字
                Text(option.title)
                    .font(.system(size: 14, weight: .regular, design: .default))
                    .foregroundColor(isSelected ? selectedColor : textColor)
            }
            .frame(width: 60, height: 60)
            .background(
                Circle()
                    .fill(cardColor)
                    .overlay(
                        Circle()
                            .fill(Color.white.opacity(0.1))
                            .blur(radius: 8)
                    )
            )
            .scaleEffect(isSelected ? 1.05 : 1.0) // 选中时放大1.05倍
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isSelected)
        }
    }
}

#Preview {
    SleepPreparationPanelView(isPresented: .constant(true)) { wakeUpTime, option in
        print("开始睡眠，起床时间：\(wakeUpTime)，选项：\(option)")
    }
}