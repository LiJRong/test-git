//
//  TopInfoAreaView.swift
//  好梦·Good_night
//
//  顶部基础信息区域：时间、用户昵称与睡眠时间设定入口
//

import SwiftUI

struct TopInfoAreaView: View {
    let currentTime: Date
    let userName: String
    @Binding var hasSleepSettings: Bool
    @Binding var bedtime: String
    @Binding var wakeupTime: String
    @Binding var selectedDays: [String]
    @Binding var showSleepSettingsPanel: Bool
    
    private let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // 睡眠时间设定入口（左上角）
            SleepTimeEntryView(
                hasSleepSettings: $hasSleepSettings,
                bedtime: $bedtime,
                wakeupTime: $wakeupTime,
                selectedDays: $selectedDays,
                showSleepSettingsPanel: $showSleepSettingsPanel
            )
            
            HStack {
                // 左侧：当前时间
                VStack(alignment: .leading, spacing: 4) {
                    Text(timeFormatter.string(from: currentTime))
                        .font(.system(size: 32, weight: .light, design: .default))
                        .foregroundColor(Color(red: 0.941, green: 0.902, blue: 0.824)) // #F0E6D2
                }
                
                Spacer()
                
                // 右侧：用户昵称和报告按钮
                HStack(spacing: 16) { // 与报告按钮水平间距16pt
                    // 用户昵称
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("晚安，\(userName)")
                            .font(.system(size: 14, weight: .regular, design: .default))
                            .foregroundColor(Color(red: 0.941, green: 0.902, blue: 0.824)) // #F0E6D2
                    }
                    
                    // 报告按钮
                    ReportButtonView()
                }
            }
        }
    }
}

#Preview {
    TopInfoAreaView(
        currentTime: Date(),
        userName: "小A",
        hasSleepSettings: .constant(false),
        bedtime: .constant("23:00"),
        wakeupTime: .constant("07:30"),
        selectedDays: .constant(["周一", "周二", "周三", "周四", "周五"]),
        showSleepSettingsPanel: .constant(false)
    )
    .padding()
    .background(Color(red: 0.227, green: 0.165, blue: 0.133)) // #3A2A22
}