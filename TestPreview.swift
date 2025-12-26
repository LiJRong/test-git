import SwiftUI

struct TestPreview: View {
    var body: some View {
        VStack {
            Text("好梦·Good_night 预览测试")
                .font(.title)
                .foregroundColor(.white)
            
            Rectangle()
                .fill(LinearGradient(
                    colors: [Color(red: 0.06, green: 0.06, blue: 0.12), 
                            Color(red: 0.10, green: 0.10, blue: 0.18)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .frame(width: 200, height: 200)
                .cornerRadius(20)
            
            Text("UI组件测试通过")
                .foregroundColor(.white.opacity(0.8))
        }
        .padding()
        .background(Color.black)
    }
}

#Preview {
    TestPreview()
}