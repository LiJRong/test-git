//
//  SleepTimeEntryView.swift
//  好梦·Good_night
//
//  睡眠时间设定入口组件
//

import SwiftUI

struct SleepTimeEntryView: View {
    @Binding var hasSleepSettings: Bool
    @Binding var bedtime: String
    @Binding var wakeupTime: String
    @Binding var selectedDays: [String]
    @Binding var showSleepSettingsPanel: Bool
    
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.3)) {
                showSleepSettingsPanel = true
            }
        }) {
            HStack(spacing: 8) {
                // 睡眠图标
                Image(systemName: "moon.zzz.fill")
                    .font(.system(size: 14))
                    .foregroundColor(Color(red: 0.961, green: 0.941, blue: 0.922).opacity(0.8)) // #F5F0EB80
                
                // 睡眠时间显示
                if hasSleepSettings {
                    Text("\(bedtime) - \(wakeupTime)")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(red: 0.941, green: 0.902, blue: 0.824)) // #F0E6D2 月光黄
                } else {
                    Text("设置睡眠时间")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Color(red: 0.941, green: 0.902, blue: 0.824)) // #F0E6D2 月光黄
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(Color.white.opacity(0.15)) // #FFFFFF15 半透明白色填充
                    .overlay(
                        Capsule()
                            .stroke(Color.white.opacity(0.25), lineWidth: 1) // #FFFFFF25 半透明白色描边
                    )
            )
        }
    }
}

#Preview {
    SleepTimeEntryView(
        hasSleepSettings: .constant(true),
        bedtime: .constant("23:00"),
        wakeupTime: .constant("07:30"),
        selectedDays: .constant(["周一", "周二", "周三", "周四", "周五"]),
        showSleepSettingsPanel: .constant(false)
    )
    .padding()
    .background(Color(red: 0.227, green: 0.165, blue: 0.133)) // #3A2A22
}