# Sam_Puzzle Infinix — prototipo Flutter

## Incluye en esta primera base
- Pantalla principal con cuatro modos.
- Selector de tema claro, oscuro y automático.
- Puzzle deslizante 3x3 con mezcla solucionable.
- Rompecabezas de fichas numeradas intercambiables.
- Tablero de bloques 8x8 con eliminación de filas/columnas.
- Juego de combinación de colores con detección de grupos.
- Puntuación, nivel y guardado local mediante SharedPreferences.
- Funciona sin conexión una vez instalada.

## Requisitos
- Flutter SDK 3.3 o superior.
- Android Studio o VS Code con extensiones Flutter/Dart.

## Ejecutar
1. Crea un proyecto Flutter: `flutter create sam_puzzle_infinix`
2. Reemplaza `pubspec.yaml` y `lib/main.dart` por los de este paquete.
3. Ejecuta `flutter pub get`
4. Ejecuta `flutter run`

## Generar APK de prueba
`flutter build apk --release`

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`.

## Pendiente antes de publicar
- Probar y equilibrar dificultad/puntuación en dispositivos reales.
- Mejorar el rompecabezas con imágenes y piezas visuales reales.
- Añadir piezas de varias formas y bandeja de piezas al modo bloques.
- Añadir animaciones, efectos de sonido y accesibilidad.
- Integrar AdMob y compras premium con configuración de cuentas y políticas.
- Preparar icono, splash screen, privacidad, pruebas y firma de publicación.
- Probar iOS en macOS con Xcode.

Esta entrega es código fuente inicial, no un APK firmado ni una publicación en tiendas.

## Compilación desde un celular Android (GitHub Actions)
1. Crea un repositorio vacío en GitHub llamado `Sam_Puzzle_Infinix`.
2. Sube el contenido de esta carpeta al repositorio (no solamente el ZIP).
3. Abre la pestaña **Actions** del repositorio.
4. Ejecuta **Build Android APK** con **Run workflow** (o espera a que termine el flujo tras subir a `main`).
5. Abre la ejecución completada, entra en **Artifacts** y descarga `sam-puzzle-infinix-apk`.
6. Extrae el APK del ZIP descargado e instálalo en Android. Puede ser necesario permitir instalaciones desde esa fuente.

Nota: el APK de Actions es una compilación de prueba. No está firmado para publicación en Google Play.
