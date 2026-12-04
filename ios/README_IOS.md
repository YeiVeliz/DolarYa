# Guía rápida para compilar y correr en iOS (Mac + Xcode)

El proyecto Dart y los archivos nativos de iOS (`Runner` y `TasasWidget`) ya están preparados. Como los targets de Xcode (`WidgetKit Extension`) deben vincularse con tu equipo de firma (Apple Developer Team) desde macOS, sigue estos pasos al pasar el proyecto a tu Mac:

## 1. Instalar dependencias y CocoaPods
En la raíz de `tasas_widget_app/`:
```bash
flutter pub get
cd ios
pod install
cd ..
```

## 2. Abrir el workspace en Xcode
```bash
open ios/Runner.xcworkspace
```
*(Importante: abre `.xcworkspace`, no `.xcodeproj`.)*

## 3. Agregar el target `TasasWidget` en Xcode
1. En Xcode: **File → New → Target…** → elige **Widget Extension** (iOS).
2. Configura:
   - **Product Name:** `TasasWidget`
   - **Bundle Identifier:** `com.tuapp.tasasWidgetApp.TasasWidget`
   - Desmarca *Include Live Activity* e *Include Configuration App Intent*.
3. Si Xcode crea archivos nuevos dentro de `TasasWidget/`, asegúrate de usar los archivos ya preparados en `ios/TasasWidget/`:
   - `ios/TasasWidget/TasasWidget.swift`
   - `ios/TasasWidget/Info.plist`
   - `ios/TasasWidget/TasasWidget.entitlements`

## 4. Configurar App Groups y firma (Signing & Capabilities)
1. Selecciona el target **Runner** → **Signing & Capabilities**:
   - Elige tu **Team** de Apple.
   - Haz clic en **+ Capability → App Groups** y marca `group.com.tuapp.tasasWidgetApp` (ya está definido en `ios/Runner/Runner.entitlements`).
2. Selecciona el target **TasasWidget** → **Signing & Capabilities**:
   - Elige el mismo **Team** de Apple.
   - Haz clic en **+ Capability → App Groups** y marca `group.com.tuapp.tasasWidgetApp` (ya está definido en `ios/TasasWidget/TasasWidget.entitlements`).

## 5. Ejecutar en iPhone o Simulador
```bash
flutter run
```
Para añadir el widget en iOS: mantén presionada la pantalla de inicio → toca **+** (o *Editar → Añadir widget*) → busca **Tasas VE** y selecciona el tamaño mediano.
