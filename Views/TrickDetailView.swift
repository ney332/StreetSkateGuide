import SwiftUI

struct TrickDetailView: View {
    let trick: SkateTrick
    let onNext: () -> Void
    let onBack: () -> Void
    
    @State private var showContent = false
    @State private var completedSteps: Set<Int> = []
    
    var body: some View {
        ZStack {
            // Fundo
            LinearGradient(
                colors: [trick.color.opacity(0.2), Color(.systemBackground)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                TrickHeader(trick: trick, onBack: onBack)
                
                ScrollView {
                    VStack(spacing: 30) {
                        // Descrição
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Image(systemName: "info.circle.fill")
                                    .foregroundColor(trick.color)
                                    .font(.system(size: 22))
                                Text("O que é?")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                            }
                            
                            Text(trick.description)
                                .font(.system(size: 17, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)
                                .lineSpacing(5)
                        }
                        .padding(25)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.05), radius: 10)
                        )
                        .padding(.horizontal, 20)
                        .opacity(showContent ? 1 : 0)
                        .offset(y: showContent ? 0 : 20)
                        
                        // Passos
                        VStack(alignment: .leading, spacing: 15) {
                            HStack {
                                Image(systemName: "list.number")
                                    .foregroundColor(trick.color)
                                    .font(.system(size: 22))
                                Text("Como fazer")
                                    .font(.system(size: 24, weight: .bold, design: .rounded))
                            }
                            .padding(.horizontal, 25)
                            
                            VStack(spacing: 12) {
                                ForEach(Array(trick.steps.enumerated()), id: \.offset) { index, step in
                                    StepRow(
                                        step: step,
                                        stepNumber: index + 1,
                                        color: trick.color,
                                        isCompleted: completedSteps.contains(index)
                                    ) {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                                            if completedSteps.contains(index) {
                                                completedSteps.remove(index)
                                            } else {
                                                completedSteps.insert(index)
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, 15)
                        }
                        .padding(.vertical, 25)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemBackground))
                                .shadow(color: .black.opacity(0.05), radius: 10)
                        )
                        .padding(.horizontal, 20)
                        .opacity(showContent ? 1 : 0)
                        .offset(y: showContent ? 0 : 20)
                        
                        // Dica
                        HStack(spacing: 15) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)
                                .font(.system(size: 20))
                            
                            Text("Pratique cada passo separadamente antes de juntar tudo!")
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .foregroundColor(.secondary)
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.yellow.opacity(0.1))
                        )
                        .padding(.horizontal, 20)
                        .opacity(showContent ? 1 : 0)
                        
                        // Botão
                        Button(action: onNext) {
                            HStack {
                                Text(trick == .kickflip ? "FINALIZAR" : "VOLTAR AO MENU")
                                    .font(.system(size: 20, weight: .bold, design: .rounded))
                                Image(systemName: trick == .kickflip ? "checkmark.circle.fill" : "arrow.left.circle.fill")
                                    .font(.system(size: 20))
                            }
                            .foregroundColor(.white)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 18)
                            .background(
                                LinearGradient(
                                    colors: [trick.color, trick.color.opacity(0.7)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(25)
                            .shadow(color: trick.color.opacity(0.4), radius: 10, x: 0, y: 5)
                        }
                        .padding(.top, 10)
                        .padding(.bottom, 30)
                        .opacity(showContent ? 1 : 0)
                    }
                    .padding(.top, 20)
                }
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.5).delay(0.2)) {
                showContent = true
            }
        }
    }
}

struct TrickHeader: View {
    let trick: SkateTrick
    let onBack: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onBack) {
                HStack(spacing: 8) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                    Text("Voltar")
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                }
                .foregroundColor(trick.color)
                .padding(12)
            }
            
            Spacer()
            
            // Título
            HStack(spacing: 12) {
                Text(trick.emoji)
                    .font(.system(size: 30))
                Text(trick.rawValue)
                    .font(.system(size: 28, weight: .black, design: .rounded))
                    .foregroundColor(trick.color)
            }
            
            Spacer()
            
            // Espaço para balancear
            Color.clear
                .frame(width: 100)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 15)
        .background(Color(.systemBackground).opacity(0.95))
    }
}

struct StepRow: View {
    let step: String
    let stepNumber: Int
    let color: Color
    let isCompleted: Bool
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 15) {
                // Número ou check
                ZStack {
                    Circle()
                        .fill(isCompleted ? color : color.opacity(0.2))
                        .frame(width: 35, height: 35)
                    
                    if isCompleted {
                        Image(systemName: "checkmark")
                            .foregroundColor(.white)
                            .font(.system(size: 16, weight: .bold))
                    } else {
                        Text("\(stepNumber)")
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(color)
                    }
                }
                
                // Texto do passo
                Text(step)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.primary)
                    .strikethrough(isCompleted, color: .secondary)
                    .opacity(isCompleted ? 0.6 : 1.0)
                    .multilineTextAlignment(.leading)
                
                Spacer()
            }
            .padding(15)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isCompleted ? color.opacity(0.1) : Color(.secondarySystemBackground))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}
