import SwiftUI

enum SkateTrick: String, CaseIterable, Identifiable {
    case ollie = "Ollie"
    case shoveIt = "Shove-it"
    case kickflip = "Kickflip"
    
    var id: String { rawValue }
    
    var description: String {
        switch self {
        case .ollie:
            return "O Ollie é a manobra fundamental do skate! É o salto básico onde você e o skate decolam do chão juntos."
        case .shoveIt:
            return "O Shove-it é uma manobra onde o skate gira 180° no ar enquanto você permanece na mesma posição!"
        case .kickflip:
            return "O Kickflip é uma das manobras mais icônicas! O skate gira completamente em torno do eixo longitudinal."
        }
    }
    
    var steps: [String] {
        switch self {
        case .ollie:
            return [
                "1. Posicione o pé traseiro na tail (parte de trás)",
                "2. Pé dianteiro no meio do shape",
                "3. Flexione os joelhos",
                "4. Bata a tail no chão com força",
                "5. Deslize o pé dianteiro para frente",
                "6. Nivele o skate no ar",
                "7. Aterrisse com os dois pés nos parafusos"
            ]
        case .shoveIt:
            return [
                "1. Posicione os pés como no Ollie",
                "2. Flexione os joelhos",
                "3. Empurre a tail para trás com o pé traseiro",
                "4. Faça o shape girar 180°",
                "5. Mantenha os ombros alinhados",
                "6. Aguarde o skate completar o giro",
                "7. Aterrisse com firmeza"
            ]
        case .kickflip:
            return [
                "1. Pé traseiro na tail, ligeiramente diagonal",
                "2. Pé dianteiro mais próximo do meio",
                "3. Execute o movimento do Ollie",
                "4. Durante o slide, chute a borda do shape",
                "5. O skate girará no ar",
                "6. Observe o giro completo",
                "7. Pegue o shape com os pés e aterrisse"
            ]
        }
    }
    
    var emoji: String {
        switch self {
        case .ollie: return "🛹"
        case .shoveIt: return "🛹"
        case .kickflip: return "🛹"
        }
    }
    
    var color: Color {
        switch self {
        case .ollie: return .black
        case .shoveIt: return .black
        case .kickflip: return .black
        }
    }
}
