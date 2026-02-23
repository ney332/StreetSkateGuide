Boa pergunta! Vou explicar exatamente como substituir cada placeholder por imagens reais no código.

---

## 🖼️ Como substituir os placeholders por sprites reais

### 1. Preparar as imagens no Xcode

Arraste suas imagens para o **Assets.xcassets** do projeto ou coloque-as soltas na pasta do projeto marcando **"Add to target"**.

Formatos suportados: `.png` (recomendado), `.jpg`, `.gif`

---

### 2. Substituir o personagem pixel art (frames de corrida e pulo)

No código atual, os frames são gerados por `pixelTexture()`. Para usar imagens reais:

**Nomeie seus arquivos assim no Assets:**
```
run_0, run_1, run_2, run_3   ← 4 frames de corrida
jump_0, jump_1, jump_2, jump_3 ← 4 frames de pulo
```

**Substitua as funções `makeRunTexture` e `makeJumpTexture`:**

```swift
func makeRunTexture(frameIndex: Int) -> SKTexture {
    // ANTES (pixel art gerado):
    // let pixels = runFrames[frameIndex % runFrames.count]
    // return pixelTexture(pixels: pixels, ...)

    // DEPOIS (imagem real):
    return SKTexture(imageNamed: "run_\(frameIndex % 4)")
}

func makeJumpTexture(frameIndex: Int) -> SKTexture {
    return SKTexture(imageNamed: "jump_\(frameIndex % 4)")
}
```

**Ou use `SKAction.animate` para carregar todos de uma vez:**

```swift
func buildSkater() {
    // Pré-carregar todos os frames de corrida
    let runTextures = (0..<4).map { SKTexture(imageNamed: "run_\($0)") }
    let jumpTextures = (0..<4).map { SKTexture(imageNamed: "jump_\($0)") }

    bodySprite = SKSpriteNode(texture: runTextures[0])
    bodySprite.setScale(1.0) // ajuste a escala para o tamanho da sua imagem

    // Guardar referência para usar no update
    self.runTextures  = runTextures
    self.jumpTextures = jumpTextures
}
```

Declare as propriedades na classe:
```swift
var runTextures:  [SKTexture] = []
var jumpTextures: [SKTexture] = []
```

No `update()`, onde faz o swap de frame:
```swift
// Corrida
bodySprite.texture = runTextures[frameIndex % runTextures.count]

// Pulo
bodySprite.texture = jumpTextures[jumpAnimIndex % jumpTextures.count]
```

---

### 3. Substituir o skateboard

Encontre a função `buildSkateboardSprite()` e substitua por:

```swift
func buildSkateboardSprite() -> SKNode {
    // ANTES: shapes manuais (deck + rodas + trucks)

    // DEPOIS:
    let sprite = SKSpriteNode(imageNamed: "skateboard")
    sprite.setScale(0.5) // ajuste conforme o tamanho da imagem
    return sprite
}
```

---

### 4. Substituir os obstáculos

Encontre `makeConeObstacle()`, `makeRailObstacle()`, `makeRampObstacle()` e substitua:

```swift
func makeConeObstacle() -> SKNode {
    let sprite = SKSpriteNode(imageNamed: "obstacle_cone")
    sprite.setScale(0.6)
    // ⚠️ Mantenha o physicsBody — ele é adicionado externamente em spawnObstacle()
    return sprite
}

func makeRailObstacle() -> SKNode {
    let sprite = SKSpriteNode(imageNamed: "obstacle_rail")
    sprite.setScale(0.6)
    return sprite
}

func makeRampObstacle() -> SKNode {
    let sprite = SKSpriteNode(imageNamed: "obstacle_ramp")
    sprite.setScale(0.6)
    return sprite
}
```

---

### 5. Ajustar o physicsBody ao tamanho real da imagem

Quando você troca para imagens reais, o hitbox precisa bater com o sprite. Em `buildSkater()`:

```swift
// Pega o tamanho real da textura carregada
let tex    = SKTexture(imageNamed: "run_0")
let width  = tex.size().width  * bodySprite.xScale
let height = tex.size().height * bodySprite.yScale

let pBody = SKPhysicsBody(
    rectangleOf: CGSize(width: width * 0.6,   // 60% da largura = hitbox mais justo
                        height: height * 0.9),
    center: CGPoint(x: 0, y: height / 2)
)
```

> **Dica:** Use `0.6–0.8` da largura/altura para um hitbox mais generoso e justo para o jogador.

---

### 6. Preview da intro (PixelSkaterPreview)

Na `IntroScreenView`, substitua o `PixelGrid` por uma imagem:

```swift
// ANTES:
PixelGrid(pixels: frames[frame], ...)
    .frame(width: 64, height: 64)

// DEPOIS:
Image("run_\(frame)")
    .interpolation(.none) // mantém pixel art nítido sem blur
    .resizable()
    .frame(width: 80, height: 80)
```

---

### 7. Tamanhos recomendados para os sprites

| Asset | Tamanho sugerido | Observação |
|---|---|---|
| `run_0` ... `run_3` | 64×80 px ou múltiplos | PNG transparente |
| `jump_0` ... `jump_3` | 64×80 px | PNG transparente |
| `skateboard` | 96×32 px | PNG transparente |
| `obstacle_cone` | 48×64 px | PNG transparente |
| `obstacle_rail` | 100×48 px | PNG transparente |
| `obstacle_ramp` | 80×56 px | PNG transparente |

> Use sempre **PNG com fundo transparente** para que o sprite apareça sem borda estranha sobre o cenário.

---

### 8. Onde encontrar sprites grátis

Se precisar de assets prontos para testar:
- **itch.io** → busque "pixel art skater sprite sheet" (muitos gratuitos)
- **OpenGameArt.org** → assets CC0 (domínio público)
- **Kenney.nl** → packs completos gratuitos para jogos
