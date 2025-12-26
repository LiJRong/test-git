//
//  SleepStatusView.swift
//  好梦·Good_night
//
//  睡眠状态与倒计时显示：第二层级信息
//

import SwiftUI

struct SleepStatusView: View {
    let bedtimeTime: Date
    let sleepDuration: TimeInterval
    
    @State private var currentTime = Date()
    
    private let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
    
    var body: some View {
        VStack(spacing: 8) {
            // 倒计时显示
            Text(timeRemainingText)
                .font(.system(size: 28, weight: .semibold, design: .default))
                .foregroundColor(Color(red: 0.941, green: 0.902, blue: 0.824)) // #E0E7FF 月光黄
                .multilineTextAlignment(.center)
            
            // 睡眠目标提示
            Text("今日睡眠目标：\(formattedSleepDuration)")
                .font(.system(size: 16, weight: .regular, design: .default))
                .foregroundColor(Color.white.opacity(0.8)) // #FFFFFF80
        }
        .onAppear {
            // 每秒更新倒计时
            Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                currentTime = Date()
            }
        }
    }
    
    private var timeRemainingText: String {
        let timeInterval = bedtimeTime.timeIntervalSince(currentTime)
        
        if timeInterval <= 0 {
            return "就寝时间到"
        }
        
        let hours = Int(timeInterval) / 3600
        let minutes = (Int(timeInterval) % 3600) / 60
        
        return "距离就寝还有 \(hours) 小时 \(minutes) 分"
    }
    
    private var formattedSleepDuration: String {
        let hours = Int(sleepDuration) / 3600
        let minutes = (Int(sleepDuration) % 3600) / 60
        return "\(hours) 小时 \(minutes) 分"
    }
}

#Preview {
    SleepStatusView(
        bedtimeTime: Date().addingTimeInterval(3600), // 1小时后
        sleepDuration: 27000 // 7.5小时
    )
    .padding()
    .background(Color(red: 0.102, green: 0.169, blue: 0.294))
}