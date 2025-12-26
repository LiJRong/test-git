//
//  SleepSettingsFeedbackView.swift
//  好梦·Good_night
//
//  睡眠时间设置结果反馈显示
//

import SwiftUI

struct SleepSettingsFeedbackView: View {
    let bedtime: String
    let wakeupTime: String
    let selectedDays: [String]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 4) {
                Text("就寝")
                    .font(.system(size: 14, weight: .light))
                    .foregroundColor(Color.white.opacity(0.5)) // #FFFFFF50
                
                Text(bedtime)
                    .font(.system(size: 14, weight: .light))
                    .foregroundColor(Color.white.opacity(0.5)) // #FFFFFF50
                
                Text("- 起床")
                    .font(.system(size: 14, weight: .light))
                    .foregroundColor(Color.white.opacity(0.5)) // #FFFFFF50
                
                Text(wakeupTime)
                    .font(.system(size: 14, weight: .light))
                    .foregroundColor(Color.white.opacity(0.5)) // #FFFFFF50
                
                Text("|")
                    .font(.system(size: 14, weight: .light))
                    .foregroundColor(Color.white.opacity(0.3)) // 分隔符更淡
                
                Text(selectedDays.joined(separator: "、"))
                    .font(.system(size: 14, weight: .light))
                    .foregroundColor(Color.white.opacity(0.5)) // #FFFFFF50
            }
        }
        .padding(.top, 8) // 距离 "今日睡眠目标" 下方 8pt
    }
}

#Preview {
    VStack {
        SleepSettingsFeedbackView(
            bedtime: "23:00",
            wakeupTime: "07:30",
            selectedDays: ["周一", "周二", "周三", "周四", "周五"]
        )
    }
    .padding()
    .background(Color(red: 0.102, green: 0.169, blue: 0.294))
}