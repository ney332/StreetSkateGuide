import SwiftUI

struct TrickSelectionView: View {
    let onTrickSelected: (SkateTrick) -> Void
    let onBack: () -> Void
    @State private var showTricks = false

    var body: some View {
        ZStack {
            // Fundo
            LinearGradient(
                colors: [
                    Color(red: 244/255, green: 227/255, blue: 178/255).opacity(0.35),
                    Color(red: 255/255, green: 181/255, blue: 105/255).opacity(0.45),
                    Color(red: 255/255, green: 153/255, blue: 53/255).opacity(0.55)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack {
                VStack(spacing: 30) {
                                HStack {
                                    Button(action: onBack) {
                                        HStack(spacing: 8) {
                                            Image(systemName: "chevron.left")
                                                .font(.system(size: 18, weight: .semibold))
                                            Text("Voltar")
                                                .font(.system(size: 17, weight: .semibold, design: .rounded))
                                        }
                                        .foregroundColor(.black)
                                        .padding(12)
                                        .padding(.top, 40)
                                    }
                                    Spacer()
                                }
                                .padding(.horizontal, 20)

            }
            
                

                // Título
                VStack(spacing: 10) {
                    Text("ESCOLHA UMA MANOBRA")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.purple, .pink],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .multilineTextAlignment(.center)
                    
                    Text("Aprenda as 3 manobras fundamentais")
                        .font(.system(size: 18, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .padding(.top, 50)
                
                Spacer()
                
                // Botões das manobras
                VStack(spacing: 25) {
                    ForEach(Array(SkateTrick.allCases.enumerated()), id: \.element) { index, trick in
                        TrickButton(
                            trick: trick,
                            delay: Double(index) * 0.15
                        ) {
                            onTrickSelected(trick)
                        }
                        .opacity(showTricks ? 1 : 0)
                        .offset(x: showTricks ? 0 : -50)
                    }
                }
                .padding(.horizontal, 30)
                
                Spacer()
                
                SpeechBubble(text: """
                Olá! Eu sou a Luna! 🌙
                
                Vou te ensinar as manobras básicas do skate!
                
                Você vai aprender 3 manobras incríveis:
                • Ollie - o salto fundamental
                • Shove-it - o giro mágico
                • Kickflip - a manobra clássica
                
                Depois, vamos praticar tudo em um jogo super divertido! 🛹✨
                """
                )
                .frame(width: 500, height: 300)
                .offset(x: 140, y: 100)

                
                Spacer()
                
                HStack(alignment: .bottom) {
                    Image("SkaterTrick")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 400, height: 700)
                        .offset(x: 10, y: -170)
                    Spacer()
                }
                .frame(maxWidth: .infinity)
                .frame(height: 240)

                // Dica
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.yellow)
                    Text("Comece pelo Ollie!")
                        .font(.system(size: 16, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                }
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
                showTricks = true
            }
        }
    }
}

struct TrickButton: View {
    let trick: SkateTrick
    let delay: Double
    let action: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        Button(action: {
            action()
        }) {
            HStack(spacing: 20) {
                // Ícone
                ZStack {
                    Circle()
                        .fill(.black.opacity(0.2))
                        .frame(width: 70, height: 70)
                    
                    Text(trick.emoji)
                        .font(.system(size: 35))
                }
                
                // Informações
                VStack(alignment: .leading, spacing: 8) {
                    Text(trick.rawValue)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(.primary)
                    
                    Text(getDifficultyText(for: trick))
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Seta
                Image(systemName: "chevron.right")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.black)
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemBackground))
                    .shadow(color: .black.opacity(0.3), radius: isPressed ? 5 : 15, x: 0, y: isPressed ? 2 : 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(trick.color.opacity(0.3), lineWidth: 2)
            )
            .scaleEffect(isPressed ? 0.95 : 1.0)
        }
        .buttonStyle(PlainButtonStyle())
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = true
                    }
                }
                .onEnded { _ in
                    withAnimation(.easeInOut(duration: 0.1)) {
                        isPressed = false
                    }
                }
        )
    }
    
    func getDifficultyText(for trick: SkateTrick) -> String {
        switch trick {
        case .ollie:
            return "Nível Iniciante • Fundamental"
        case .shoveIt:
            return "Nível Intermediário • Giro"
        case .kickflip:
            return "Nível Avançado • Clássico"
        }
    }
}

