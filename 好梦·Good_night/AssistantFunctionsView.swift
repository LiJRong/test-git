//
//  AssistantFunctionsView.swift
//  好梦·Good_night
//
//  辅助功能入口：白噪音、睡眠报告、睡前准备、睡眠设置
//

import SwiftUI

struct AssistantFunctionsView: View {
    @State private var selectedFunction: AssistantFunction? = nil
    
    enum AssistantFunction {
        case whiteNoise
        case sleepReport
        case bedtimePreparation
    }
    
    var body: some View {
        HStack(spacing: 20) { // 间距调整为20pt，适应三个功能入口
            // 白噪音入口
            FunctionButton(
                icon: "waveform.path.ecg",
                title: "白噪音",
                isSelected: selectedFunction == .whiteNoise
            ) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    selectedFunction = .whiteNoise
                }
            }
            
            // 睡眠报告入口
            FunctionButton(
                icon: "chart.bar.fill",
                title: "睡眠报告",
                isSelected: selectedFunction == .sleepReport
            ) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    selectedFunction = .sleepReport
                }
            }
            
            // 睡前准备入口
            FunctionButton(
                icon: "bed.double.fill",
                title: "睡前准备",
                isSelected: selectedFunction == .bedtimePreparation
            ) {
                withAnimation(.easeInOut(duration: 0.3)) {
                    selectedFunction = .bedtimePreparation
                }
            }
        }
        .padding(.leading, 20) // 与"就寝"主按钮左对齐
    }
}

struct FunctionButton: View {
    let icon: String
    let title: String
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                // 图标
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(isSelected ? 
                        Color(red: 0.941, green: 0.902, blue: 0.824) : // 高亮时月光黄
                        Color.white.opacity(0.6) // 默认半透明白色
                    )
                    .frame(width: 24, height: 24)
                
                // 文字
                Text(title)
                    .font(.system(size: 14, weight: .regular, design: .default))
                    .foregroundColor(isSelected ? 
                        Color(red: 0.941, green: 0.902, blue: 0.824) : // 高亮时月光黄
                        Color.white.opacity(0.6) // 默认半透明白色
                    )
                    .multilineTextAlignment(.center)
            }
            .frame(width: 80) // 单个功能区总宽80pt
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
    AssistantFunctionsView()
        .padding()
        .background(Color(red: 0.102, green: 0.169, blue: 0.294))
}