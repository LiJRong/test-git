//
//  SleepSettingsEntryView.swift
//  好梦·Good_night
//
//  睡眠设置入口组件
//

import SwiftUI

struct SleepSettingsEntryView: View {
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                // 极简时钟线条图标
                Image(systemName: "clock")
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? 
                        Color(red: 0.878, green: 0.906, blue: 1.0) : // 高亮时月光黄 #E0E7FF
                        Color.white.opacity(0.6) // 默认半透明白色 #FFFFFF60
                    )
                    .frame(width: 24, height: 24)
                
                // 文字 "睡眠设置"
                Text("睡眠设置")
                    .font(.system(size: 14, weight: .regular, design: .default))
                    .foregroundColor(isSelected ? 
                        Color(red: 0.878, green: 0.906, blue: 1.0) : // 高亮时月光黄 #E0E7FF
                        Color.white.opacity(0.6) // 默认半透明白色 #FFFFFF60
                    )
                    .multilineTextAlignment(.center)
            }
            .frame(width: 70) // 单个功能区总宽 70pt
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? 
                        Color.white.opacity(0.1) : // 选中时有轻微背景
                        Color.clear
                    )
            )
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        SleepSettingsEntryView(isSelected: false) {
            print("睡眠设置点击")
        }
        
        SleepSettingsEntryView(isSelected: true) {
            print("睡眠设置点击")
        }
    }
    .padding()
    .background(Color(red: 0.102, green: 0.169, blue: 0.294))
}