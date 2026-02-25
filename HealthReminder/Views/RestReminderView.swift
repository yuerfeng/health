import SwiftUI

struct RestReminderView: View {
    @ObservedObject var viewModel: TimerViewModel
    var onSkip: () -> Void
    
    var body: some View {
        ZStack {
            Color.black.opacity(0.85)
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                Text("该休息了")
                    .font(.system(size: 56, weight: .medium))
                    .foregroundColor(.white)
                
                Text("休息一下，保护眼睛")
                    .font(.system(size: 24))
                    .foregroundColor(.white.opacity(0.8))
                
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.2), lineWidth: 12)
                        .frame(width: 200, height: 200)
                    
                    Circle()
                        .trim(from: 0, to: viewModel.progress)
                        .stroke(
                            LinearGradient(
                                colors: [.blue, .cyan],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            style: StrokeStyle(lineWidth: 12, lineCap: .round)
                        )
                        .frame(width: 200, height: 200)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 1), value: viewModel.progress)
                    
                    Text(viewModel.formattedRemainingTime)
                        .font(.system(size: 48, weight: .light, design: .monospaced))
                        .foregroundColor(.white)
                }
                
                Spacer()
                
                Button(action: onSkip) {
                    Text("跳过休息")
                        .font(.system(size: 18))
                        .foregroundColor(.white.opacity(0.9))
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.15))
                        .cornerRadius(25)
                }
                .buttonStyle(.plain)
                .onHover { hovering in
                    if hovering {
                        NSCursor.pointingHand.push()
                    } else {
                        NSCursor.pop()
                    }
                }
                
                Spacer()
                    .frame(height: 60)
            }
        }
    }
}
