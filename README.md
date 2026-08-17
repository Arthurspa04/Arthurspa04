# Andar e pular (mobile) — Godot 4

Scripts em GDScript para movimento lateral + pulo com controles touch.

| Arquivo | O que faz |
| --- | --- |
| `scripts/player.gd` | `CharacterBody2D` com aceleração/atrito, pulo de altura controlada, coyote time, jump buffer e jump cut. |
| `scripts/virtual_joystick.gd` | Joystick virtual analógico (`get_direction() -> Vector2`). |
| `scripts/touch_button.gd` | Botão touch que dispara uma ação do Input Map (ex.: `jump`). |

## 1. Input Map

Em **Project → Project Settings → Input Map**, crie as ações:

- `move_left` → tecla `A` / seta esquerda
- `move_right` → tecla `D` / seta direita
- `jump` → tecla `Espaço`

No mobile o joystick e o botão fazem o papel dessas ações, então dá para testar tudo no teclado.

## 2. Cena

```
Game (Node2D)
├── Player (CharacterBody2D)      → scripts/player.gd
│   ├── CollisionShape2D
│   └── Sprite2D
├── TileMapLayer / chão
└── UI (CanvasLayer)
    ├── VirtualJoystick (Control) → scripts/virtual_joystick.gd
    │   ├── Base (TextureRect)
    │   └── Knob (TextureRect)
    └── JumpButton (Control)      → scripts/touch_button.gd
```

No `Player`, no inspetor, ligue **Joystick** no nó `VirtualJoystick` e **Sprite** no `Sprite2D`.
No `JumpButton`, deixe **Action** como `jump`.
No `VirtualJoystick`, ligue **Base** e **Knob** nos nós filhos.

O `Control` do joystick precisa ter área suficiente para receber o toque (ex.: ancorado no canto inferior esquerdo, 300x300) e **Mouse → Filter = Stop**.

## 3. Ajustes de sensação (inspetor do Player)

- `speed` — velocidade máxima horizontal.
- `acceleration` / `friction` — quão "escorregadio" é o personagem.
- `jump_height`, `jump_time_to_peak`, `jump_time_to_descent` — altura do pulo em pixels e tempos de subida/descida (a gravidade é calculada a partir deles).
- `coyote_time` / `jump_buffer_time` — tolerância que faz o pulo parecer justo no toque.
- `jump_cut` — toque curto = pulo curto.

## 4. Configurações recomendadas para mobile

Project Settings:

- **Display → Window → Stretch Mode**: `canvas_items`, **Aspect**: `expand`
- **Display → Window → Handheld → Orientation**: `landscape` (ou `portrait`)
- **Input Devices → Pointing → Emulate Mouse From Touch**: ligado
