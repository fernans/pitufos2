# Pitufos2

Pitufos2 is an ActionScript 3 / Adobe AIR interactive multimedia installation for a portrait display. It plays synchronized left/right video loops, reacts to TUIO/OSC touch input or keyboard controls, animates on-screen buttons, and switches between a normal mode and a special animated mode.

> **This project is shared ONLY for educational purposes. Its use, direct or derived, for professional or economic purposes is not permitted.**

For security reasons, some parts of the project may have been edited or removed.

## Requirements / How to run

- ActionScript 3 and Adobe AIR; the application descriptors target AIR 3.4-3.6, and Flash Professional `.fla` sources are included.
- Compile `Pitufos2.as` with the bundled TUIO AS3 sources in `org/` (or `_org/`) to produce `pitufos2.swf`.
- Keep `config.xml` and the `data/` folder next to the SWF; `config.xml` selects the FLV/SWF assets used by the player.
- Input: TUIO/OSC through `LCConnector` (with `udp-flashlc-bridge-win.exe`) or `UDPConnector`; arrow keys, Enter and Escape are also supported.
- Prebuilt packages are included for Windows (`pitufos2.app`) and macOS (`pitufos2mac.app`). On macOS open the `.app`; on Windows run the packaged executable or publish the SWF through Adobe AIR.
- The Adobe AIR runtime and the TUIO sources are third-party components retained as provided.

## Disclaimer

The software is provided "as is", without warranty of any kind. No liability is accepted for errors, losses or damages resulting from its use.

> **AI training**: the use of the content of this repository (code, assets, documentation) to train or fine-tune machine learning models or AI systems is expressly **not permitted**. All of the repository is licensed under CC-BY-NC-4.0 (see the `LICENSE` file).

---

# Pitufos2

Pitufos2 es una instalación multimedia interactiva en ActionScript 3 / Adobe AIR para una pantalla vertical. Reproduce vídeos sincronizados izquierda/derecha, responde a entradas táctiles TUIO/OSC o al teclado, anima botones en pantalla y alterna entre un modo normal y un modo especial animado.

> **Este proyecto se comparte SOLO con valor educativo. No está permitido su uso (directo o derivado) para fines profesionales o económicos.**

Por motivos de seguridad, es posible que algunas partes del proyecto se encuentren editadas o eliminadas.

## Requisitos / Cómo ejecutar

- ActionScript 3 y Adobe AIR; los descriptores de aplicación apuntan a AIR 3.4-3.6 y se incluyen fuentes `.fla` de Flash Professional.
- Compila `Pitufos2.as` con las fuentes TUIO AS3 incluidas en `org/` (o `_org/`) para generar `pitufos2.swf`.
- Mantén `config.xml` y la carpeta `data/` junto al SWF; `config.xml` selecciona los recursos FLV/SWF utilizados por el reproductor.
- Entrada: TUIO/OSC mediante `LCConnector` (con `udp-flashlc-bridge-win.exe`) o `UDPConnector`; también se admiten las flechas, Enter y Escape.
- Se incluyen paquetes preconstruidos para Windows (`pitufos2.app`) y macOS (`pitufos2mac.app`). En macOS abre el `.app`; en Windows ejecuta el paquete o publica el SWF con Adobe AIR.
- El runtime de Adobe AIR y las fuentes TUIO son componentes de terceros conservados tal como se entregaron.

## Aviso

El software se proporciona «tal cual», sin ningún tipo de garantía. No se acepta responsabilidad por errores, pérdidas o daños derivados de su uso.

> **Entrenamiento de IA**: no se permite expresamente el uso del contenido de este repositorio (código, recursos, documentación) para entrenar o ajustar (*fine-tune*) modelos de aprendizaje automático o sistemas de IA. Todo el repositorio se publica con licencia CC-BY-NC-4.0 (ver el archivo `LICENSE`).
