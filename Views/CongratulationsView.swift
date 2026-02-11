import SwiftUI

struct CongratulationsView: View {
    let onPlayGame: () -> Void
    let onBack: () -> Void
    @State private var showContent = false
    @State private var confettiAnimation = false
    @State private var starScale: CGFloat = 0
    
    var body: some View {
        ZStack {
            // Fundo
            Image("CongratBack")
                .resizable()
                .scaledToFill()
                
                .ignoresSafeArea()
            
            // Confetes
            ForEach(0..<30, id: \.self) { index in
                ConfettiPiece(index: index)
                    .opacity(confettiAnimation ? 1 : 0)
            }
            
            VStack(spacing: 40) {
                Spacer()
                
                // Estrela de conquista
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [.yellow, .orange],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 150, height: 150)
                        .shadow(color: .yellow.opacity(0.5), radius: 20, x: 0, y: 10)
                    
                    Image(systemName: "star.fill")
                        .font(.system(size: 70))
                        .foregroundColor(.white)
                }
                .scaleEffect(starScale)
                .rotationEffect(.degrees(confettiAnimation ? 360 : 0))
                
                // Mensagem
                VStack(spacing: 15) {
                    Text("PARABÉNS!")
                        .font(.system(size: 48, weight: .black, design: .rounded))
                        .foregroundColor(Color(red: 244/255, green: 227/255, blue: 178/255))
                        .padding(6)
                        .shadow(color: .black, radius: 1)
                    
                    Text("Você aprendeu as 3 manobras básicas!")
                        .font(.system(size: 22, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    // Lista de conquistas
                    VStack(spacing: 12) {
                        AchievementRow(text: "Ollie", emoji: "🛹", color: .blue)
                        AchievementRow(text: "Shove-it", emoji: "🔄", color: .purple)
                        AchievementRow(text: "Kickflip", emoji: "✨", color: .pink)
                    }
                    .padding(.top, 10)
                }
                .opacity(showContent ? 1 : 0)
                .offset(y: showContent ? 0 : 30)
                
                Spacer()
                
                // Mensagem do jogo
                VStack(spacing: 20) {
                    Text("Agora é hora de praticar!")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    // Botão do jogo
                    Button(action: {
                        onPlayGame()
                    }) {
                        HStack(spacing: 15) {
                            Image(systemName: "gamecontroller.fill")
                                .font(.system(size: 24))
                            Text("JOGAR AGORA")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.system(size: 24))
                        }
                        .foregroundColor(.white)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 20)
                        .background(
                            LinearGradient(
                                colors: [.green, .blue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(30)
                        .shadow(color: .green.opacity(0.5), radius: 15, x: 0, y: 8)
                    }
                    .scaleEffect(showContent ? 1 : 0.8)
                }
                .opacity(showContent ? 1 : 0)
                
                Spacer()
            }
            .padding()
        }
        .onAppear {
            // Animação da estrela
            withAnimation(.spring(response: 0.6, dampingFraction: 0.6).delay(0.2)) {
                starScale = 1.0
            }
            
            // Confetes
            withAnimation(.easeOut(duration: 0.8).delay(0.5)) {
                confettiAnimation = true
            }
            
            // Rotação contínua da estrela
            withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false).delay(0.8)) {
                confettiAnimation = true
            }
            
            // Conteúdo
            withAnimation(.easeOut(duration: 0.6).delay(0.8)) {
                showContent = true
            }
        }
    }
}

struct AchievementRow: View {
    let text: String
    let emoji: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 15) {
            Text(emoji)
                .font(.system(size: 28))
            
            Text(text)
                .font(.system(size: 20, weight: .semibold, design: .rounded))
                .foregroundColor(.primary)
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 24))
                .foregroundColor(color)
        }
        .padding(.horizontal, 25)
        .padding(.vertical, 15)
        .frame(width: 800)
        .background(
            RoundedRectangle(cornerRadius: 15)
                .fill(Color(.systemBackground))
                .shadow(color: color.opacity(0.2), radius: 8, x: 0, y: 4)
        )
    }
}

struct ConfettiPiece: View {
    let index: Int
    @State private var yOffset: CGFloat = -100
    @State private var rotation: Double = 0
    @State private var xOffset: CGFloat = 0
    
    let colors: [Color] = [.red, .blue, .green, .yellow, .pink, .purple, .orange]
    
    var body: some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(colors[index % colors.count])
            .frame(width: 10, height: 20)
            .rotationEffect(.degrees(rotation))
            .offset(x: xOffset, y: yOffset)
            .onAppear {
                let randomX = CGFloat.random(in: -200...200)
                let randomDelay = Double.random(in: 0...0.5)
                let randomDuration = Double.random(in: 2...4)
                
                withAnimation(.linear(duration: randomDuration).delay(randomDelay)) {
                    yOffset = 1000
                    xOffset = randomX
                    rotation = Double.random(in: 0...720)
                }
            }
    }
}

#if swift(>=5.9)
import SwiftUI
#endif

#if canImport(SwiftUI)
@available(iOS 17.0, *)

#Preview() {
    IntroductionView(onContinue: {}, onBack:  {})
        .previewDevice("iPad Pro (13-inch) (M5)")
        .previewInterfaceOrientation(.landscapeLeft)
}
#endif


