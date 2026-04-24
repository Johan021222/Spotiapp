# 🎵 Spotiapp Mobile — Instrucciones de Instalación

## Requisitos Previos

- Flutter SDK >= 3.0.0 instalado
- Dart SDK >= 3.0.0
- Android Studio o VS Code con extensión Flutter
- Un dispositivo/emulador Android o iOS

---

## Pasos para Ejecutar

### 1. Navegar al directorio del proyecto
```bash
cd spotiapp
```

### 2. Instalar dependencias
```bash
flutter pub get
```

### 3. Ejecutar la aplicación
```bash
flutter run
```

---

## Configuración Adicional para Android

Si hay problemas de red en Android, agrega en `android/app/src/main/AndroidManifest.xml` dentro de `<application>`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

Para permitir HTTP en Android (si aplica), agrega en `<application>`:
```xml
android:usesCleartextTraffic="true"
```

## Configuración para iOS

En `ios/Runner/Info.plist`, si hay problemas de red:
```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
```

---

## Estructura del Proyecto

```
spotiapp/
├── lib/
│   ├── main.dart                   # Entrada de la app
│   ├── pages/
│   │   ├── home_page.dart          # Nuevos lanzamientos
│   │   ├── search_page.dart        # Búsqueda de artistas
│   │   └── artist_page.dart        # Canciones del artista + preview
│   ├── services/
│   │   └── spotify_service.dart    # Llamadas a la API de Spotify
│   ├── models/
│   │   ├── album_model.dart
│   │   ├── artist_model.dart
│   │   └── track_model.dart
│   ├── widgets/
│   │   ├── album_card.dart
│   │   ├── artist_card.dart
│   │   └── loading_widget.dart
│   └── utils/
│       └── image_helper.dart
├── assets/
│   └── img/
│       └── noimage.png             # Placeholder de imagen
└── pubspec.yaml
```

---

## Funcionalidades

| Función              | Descripción                                               |
|---------------------|-----------------------------------------------------------|
| 🏠 Home             | Nuevos lanzamientos en GridView (2 columnas)              |
| 🔍 Buscar           | Búsqueda de artistas en tiempo real                       |
| 🎤 Artista          | Top 10 canciones más populares                            |
| ▶️ Preview          | Reproducción de 30 segundos con just_audio                |
| 🖼️ Imágenes         | cached_network_image con placeholder automático           |
| ⚡ Errores          | Manejo completo con botón de reintento                    |

---

## Dependencias Utilizadas

| Paquete                 | Versión   | Uso                         |
|------------------------|-----------|-----------------------------|
| `http`                 | ^1.2.0    | Peticiones a la API         |
| `just_audio`           | ^0.9.36   | Reproducción de audio       |
| `cached_network_image` | ^3.3.1    | Imágenes con caché          |

---

## Notas

- Usa **Client Credentials Flow** — no requiere login del usuario
- El token se renueva automáticamente cuando expira
- Las canciones sin preview_url muestran botón deshabilitado
- Región configurada en `CO` (Colombia) para mejores resultados
