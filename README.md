# Miga

Miga es una mascota virtual tipo tamagotchi para **iPhone y Apple Watch**, hecha con **SwiftUI**.

Hay que cuidarla: darle de comer, hacerle mimos y conversar. Cada día te da un consejo, y mientras más le hablas, más cariño te tiene. Puedes hablarle desde la app del iPhone o desde el reloj.

## Estado

Fase 1 en desarrollo: la vida de Miga, los consejos diarios y la conversación funcionan con reglas, sin inteligencia artificial. Más adelante se le conectará un modelo de lenguaje que corre en el teléfono.

- [x] Paso 1: Miga en pantalla (iPhone y reloj) con pancita, ánimo y cariño; botones Comer y Mimar.
- [ ] Paso 2: avisos de hambre.
- [ ] Paso 3: cerebro de reglas y conversación por texto.
- [ ] Paso 4: voz en el iPhone.
- [ ] Paso 5: voz en el reloj y sincronización con el iPhone.
- [ ] Paso 6: tips diarios, complicación y Siri.
- [ ] Paso 7: animaciones y expresiones.

## Cómo está organizado

- `MigaKit/`: la lógica de Miga (hambre, ánimo, cariño, niveles, frases). No depende de pantallas y tiene pruebas.
- `App/Shared/`: lo que comparten el iPhone y el reloj (dibujo de Miga, medidores, guardado).
- `App/iOS/` y `App/Watch/`: las pantallas de cada dispositivo.
- `project.yml`: describe el proyecto de Xcode; el `.xcodeproj` se genera con XcodeGen.

## Cómo abrirlo en tu Mac

1. Instala XcodeGen (una sola vez): `brew install xcodegen`
2. En la carpeta del repo: `xcodegen generate`
3. Copia `Config/Local.example.xcconfig` como `Config/Local.xcconfig` y pon tu Team ID.
4. Abre `Miga.xcodeproj`, elige el esquema **Miga** y tu iPhone, y dale a Run. La app del reloj se instala con la del iPhone.

Cada vez que cambien archivos (por ejemplo, al bajar cambios nuevos), vuelve a correr `xcodegen generate`.

Para correr las pruebas de la lógica: `swift test --package-path MigaKit`

## Requisitos

- Xcode 16 o posterior
- iPhone con iOS 18 o posterior y Apple Watch con watchOS 11 o posterior

> Repositorio público: aquí no se suben claves ni datos personales.
