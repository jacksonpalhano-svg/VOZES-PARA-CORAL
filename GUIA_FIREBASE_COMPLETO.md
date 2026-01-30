# 🔥 Guia Completo - Firebase Setup

**Criador:** Jackson Palhano Santos Gomes  
**Projeto:** Vocal Separator AI

---

## 📋 O QUE É FIREBASE?

Firebase é uma plataforma do Google que oferece:
- ✅ Autenticação (Login com Email, Google, Facebook, etc.)
- ✅ Banco de dados em tempo real (Cloud Firestore)
- ✅ Armazenamento de arquivos (Firebase Storage)
- ✅ Analytics
- ✅ Notificações Push

**Plano Gratuito:** Suficiente para começar!

---

## 🚀 PASSO A PASSO - CONFIGURAÇÃO FIREBASE

### **ETAPA 1: Criar Projeto no Firebase**

1. Acesse: https://console.firebase.google.com
2. Clique em **"Adicionar projeto"**
3. Nome do projeto: `vocal-separator-ai`
4. Desabilitar Google Analytics (opcional para início)
5. Clique em **"Criar projeto"**

**Tempo:** ~2 minutos ⏱️

---

### **ETAPA 2: Adicionar App Android**

1. No console Firebase, clique no ícone **Android**
2. **Nome do pacote Android:** `com.jacksonpalhano.vocal_separator_app`
   - ⚠️ IMPORTANTE: Copiar exatamente este nome!
   - Localização: `android/app/build.gradle` (linha `applicationId`)
3. **Apelido do app:** Vocal Separator (opcional)
4. **SHA-1** (para login com Google):
   
   **Como obter SHA-1:**
   
   ```bash
   cd android
   ./gradlew signingReport
   ```
   
   Copiar o valor de **SHA-1** que aparece.
   
   **Alternativa (se não funcionar):**
   
   ```bash
   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
   ```

5. Clique em **"Registrar app"**

---

### **ETAPA 3: Baixar google-services.json**

1. Firebase Console > Seu projeto > Configurações do app
2. Baixar `google-services.json`
3. **Copiar para:** `android/app/google-services.json`
   
   ⚠️ ATENÇÃO: Arquivo deve ficar em `android/app/` (não `android/`)

---

### **ETAPA 4: Adicionar App iOS** (Opcional)

1. No console Firebase, clique no ícone **iOS**
2. **ID do pacote:** `com.jacksonpalhano.vocalSeparatorApp`
   - Localização: `ios/Runner.xcodeproj/project.pbxproj`
3. Baixar `GoogleService-Info.plist`
4. **Copiar para:** `ios/Runner/GoogleService-Info.plist`

---

### **ETAPA 5: Ativar Authentication**

1. Console Firebase > **Authentication**
2. Clique em **"Começar"**
3. Habilitar provedores:

   **📧 Email/Senha:**
   - Clique em **"Email/Password"**
   - Ativar **"Email/senha"**
   - Salvar

   **🔵 Google Sign-In:**
   - Clique em **"Google"**
   - Ativar
   - Email de suporte: seu-email@gmail.com
   - Salvar

**Tempo:** ~3 minutos ⏱️

---

### **ETAPA 6: Ativar Cloud Firestore**

1. Console Firebase > **Firestore Database**
2. Clique em **"Criar banco de dados"**
3. **Modo:**
   - Modo de produção (recomendado)
   - OU Modo de teste (apenas desenvolvimento)
4. **Localização:** `southamerica-east1` (São Paulo)
5. Clique em **"Ativar"**

**Regras de Segurança (Modo Produção):**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Usuários podem ler/escrever apenas seus próprios dados
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Arquivos de áudio
    match /audio_files/{audioId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == resource.data.userId;
    }
  }
}
```

**Tempo:** ~2 minutos ⏱️

---

### **ETAPA 7: Configurar Build do Android**

#### 7.1. Atualizar `android/build.gradle`:

```gradle
buildscript {
    ext.kotlin_version = '1.9.0'
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath 'com.android.tools.build:gradle:8.3.0'
        classpath "org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version"
        classpath 'com.google.gms:google-services:4.4.0'  // <-- ADICIONAR ESTA LINHA
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}
```

#### 7.2. Atualizar `android/app/build.gradle`:

No **FINAL** do arquivo, adicionar:

```gradle
apply plugin: 'com.google.gms.google-services'  // <-- ADICIONAR ESTA LINHA
```

**Tempo:** ~2 minutos ⏱️

---

### **ETAPA 8: Atualizar pubspec.yaml**

Adicionar dependências Firebase:

```yaml
dependencies:
  flutter:
    sdk: flutter
  
  # Dependências existentes
  provider: ^6.0.5
  http: ^1.1.0
  file_picker: ^8.1.6
  audioplayers: ^6.1.0
  path_provider: ^2.1.0
  shared_preferences: ^2.2.0
  flutter_launcher_icons: ^0.13.1
  permission_handler: ^11.3.0
  dio: ^5.4.0
  path: ^1.8.3
  share_plus: ^7.2.1
  animated_text_kit: ^4.2.2
  flutter_secure_storage: ^9.0.0
  
  # ===== FIREBASE (ADICIONAR) =====
  firebase_core: ^2.24.0
  firebase_auth: ^4.15.0
  cloud_firestore: ^4.13.0
  google_sign_in: ^6.1.6
  # ================================
```

**Instalar dependências:**

```bash
flutter pub get
```

**Tempo:** ~3 minutos ⏱️

---

### **ETAPA 9: Inicializar Firebase no App**

Atualizar `lib/main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';  // <-- ADICIONAR
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();  // <-- ADICIONAR
  await Firebase.initializeApp();  // <-- ADICIONAR
  
  runApp(const MyApp());
}

// ... resto do código
```

**Tempo:** ~1 minuto ⏱️

---

### **ETAPA 10: Atualizar Telas de Login/Registro**

#### Atualizar `lib/screens/login_screen.dart`:

Substituir método `_login`:

```dart
import '../services/firebase_auth_service.dart';  // <-- ADICIONAR NO TOPO

// ... dentro da classe _LoginScreenState:

final FirebaseAuthService _authService = FirebaseAuthService();  // <-- ADICIONAR

Future<void> _login() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() => _isLoading = true);

  try {
    // Login com Firebase
    final user = await _authService.signInWithEmail(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (user != null) {
      // Salvar sessão local
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userEmail', user.email);
      await prefs.setString('userName', user.name);

      if (_rememberMe) {
        await _storage.write(key: 'email', value: _emailController.text);
      }

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Login realizado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ Erro no login: ${e.toString()}'),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    setState(() => _isLoading = false);
  }
}
```

#### Atualizar `lib/screens/register_screen.dart`:

Substituir método `_register`:

```dart
import '../services/firebase_auth_service.dart';  // <-- ADICIONAR NO TOPO

// ... dentro da classe _RegisterScreenState:

final FirebaseAuthService _authService = FirebaseAuthService();  // <-- ADICIONAR

Future<void> _register() async {
  if (!_formKey.currentState!.validate()) return;
  if (!_acceptedTerms) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Aceite os termos para continuar')),
    );
    return;
  }

  setState(() => _isLoading = true);

  try {
    // Registrar com Firebase
    final user = await _authService.registerWithEmail(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (user != null && mounted) {
      // Salvar sessão local
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('userEmail', user.email);
      await prefs.setString('userName', user.name);

      Navigator.pushReplacementNamed(context, '/home');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Cadastro realizado com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('❌ Erro no cadastro: ${e.toString()}'),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    setState(() => _isLoading = false);
  }
}
```

**Tempo:** ~5 minutos ⏱️

---

### **ETAPA 11: Testar**

1. **Compilar app:**
   ```bash
   flutter clean
   flutter pub get
   flutter build apk --debug
   ```

2. **Instalar no dispositivo:**
   ```bash
   flutter install
   ```

3. **Testar funcionalidades:**
   - ✅ Registro de novo usuário
   - ✅ Login com credenciais
   - ✅ Verificar no Firebase Console > Authentication > Users

**Tempo:** ~5 minutos ⏱️

---

## ✅ CHECKLIST COMPLETO

- [ ] Criar projeto no Firebase Console
- [ ] Adicionar app Android
- [ ] Copiar `google-services.json` para `android/app/`
- [ ] (Opcional) Adicionar app iOS
- [ ] Ativar Authentication (Email/Password + Google)
- [ ] Ativar Cloud Firestore
- [ ] Atualizar `android/build.gradle`
- [ ] Atualizar `android/app/build.gradle`
- [ ] Atualizar `pubspec.yaml` com dependências Firebase
- [ ] Executar `flutter pub get`
- [ ] Inicializar Firebase em `main.dart`
- [ ] Atualizar telas de Login/Registro
- [ ] Compilar e testar app

---

## 🐛 Problemas Comuns

### ❌ "google-services.json not found"
**Solução:** Verificar se o arquivo está em `android/app/google-services.json`

### ❌ "SHA-1 mismatch" (Login com Google)
**Solução:** Adicionar SHA-1 correto no Firebase Console

### ❌ "FirebaseException: PERMISSION_DENIED"
**Solução:** Verificar regras de segurança no Firestore

### ❌ "Gradle sync failed"
**Solução:**
```bash
cd android
./gradlew clean
./gradlew build
```

---

## 📚 Recursos Adicionais

- [Firebase Console](https://console.firebase.google.com)
- [FlutterFire Docs](https://firebase.flutter.dev)
- [Firebase Auth Docs](https://firebase.google.com/docs/auth)
- [Firestore Docs](https://firebase.google.com/docs/firestore)

---

## 👤 Suporte

**Criador:** Jackson Palhano Santos Gomes  
**Versão:** 1.0.0  
**Data:** 2026

---

## ⏱️ TEMPO TOTAL ESTIMADO

**Setup completo:** ~30 minutos

Boa sorte! 🚀🔥
