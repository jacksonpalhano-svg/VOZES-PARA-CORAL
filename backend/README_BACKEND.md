# 🚀 Backend - Vocal Separator AI

**Criador:** Jackson Palhano Santos Gomes

## 📋 Visão Geral

API REST para processamento de áudio com separação de vozes usando IA (Spleeter).

---

## ⚙️ Tecnologias

- **FastAPI**: Framework web moderno
- **Spleeter**: Separação de vozes com IA
- **Pydub**: Processamento de áudio
- **Uvicorn**: Servidor ASGI

---

## 🔧 Instalação Local

### 1. Instalar Dependências

```bash
cd backend
pip install -r requirements.txt
```

### 2. Instalar FFmpeg (necessário para Pydub)

**Ubuntu/Debian:**
```bash
sudo apt-get install ffmpeg
```

**macOS:**
```bash
brew install ffmpeg
```

**Windows:**
Baixar de https://ffmpeg.org/download.html

### 3. Executar Servidor

```bash
python main.py
```

API disponível em: http://localhost:8000

---

## 🌐 Deploy em Produção

### **Opção 1: Railway** (Recomendado)

1. Criar conta em [railway.app](https://railway.app)
2. Conectar repositório GitHub
3. Railway detecta automaticamente `railway.json`
4. Deploy automático ✅

**Configuração:**
- Arquivo: `railway.json` ✅ (já criado)
- Build: automático
- Variáveis: não necessárias

**URL gerada:** `https://vocal-separator-api-production.up.railway.app`

---

### **Opção 2: Render**

1. Criar conta em [render.com](https://render.com)
2. New > Web Service
3. Conectar repositório GitHub
4. Render detecta `render.yaml`
5. Deploy automático ✅

**Configuração:**
- Arquivo: `render.yaml` ✅ (já criado)
- Plano gratuito: sim
- Cold start: ~30s

---

### **Opção 3: Heroku**

```bash
# Instalar Heroku CLI
heroku login
heroku create vocal-separator-api
git push heroku main
```

**Configuração:**
- Arquivo: `Procfile` ✅ (já criado)
- Buildpack: Python automático

---

## 📡 Endpoints

### **Health Check**
```
GET /health
```

### **Processar Áudio**
```
POST /api/v1/audio/process
Content-Type: multipart/form-data

{
  "audio_file": [FILE],
  "user_id": "string",
  "quality": 192,
  "custom_file_name": "minha_musica"
}
```

### **Status do Processamento**
```
GET /api/v1/audio/{audio_id}/status
```

### **Download de Faixa**
```
GET /api/v1/audio/download/{filename}
```

### **Listar Arquivos do Usuário**
```
GET /api/v1/audio/user/{user_id}
```

### **Deletar Arquivo**
```
DELETE /api/v1/audio/{audio_id}
```

---

## 🔐 Configuração de Segurança

### 1. Variáveis de Ambiente (`.env`)

```env
# API
SECRET_KEY=your-secret-key-here
API_VERSION=v1

# Firebase (opcional)
FIREBASE_CREDENTIALS_PATH=./firebase-credentials.json

# Armazenamento (opcional)
AWS_ACCESS_KEY_ID=your-aws-key
AWS_SECRET_ACCESS_KEY=your-aws-secret
S3_BUCKET_NAME=vocal-separator-files
```

### 2. CORS

Editar `main.py`:

```python
app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "https://seu-app.com",  # Produção
        "http://localhost:3000",  # Desenvolvimento
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
```

---

## 🧪 Testes

```bash
# Instalar pytest
pip install pytest pytest-asyncio httpx

# Executar testes
pytest tests/
```

---

## 📊 Monitoramento

### Logs no Railway
```bash
railway logs
```

### Logs no Render
- Dashboard > Logs (real-time)

### Métricas
- Railway: Dashboard > Metrics
- Render: Dashboard > Metrics

---

## 🚀 Conectar ao App Flutter

1. Deploy do backend (Railway/Render)
2. Copiar URL gerada (ex: `https://vocal-separator-api.up.railway.app`)
3. Atualizar `lib/services/api_service.dart`:

```dart
class ApiService {
  static const String BASE_URL = 'https://vocal-separator-api.up.railway.app';
  // ... resto do código
}
```

4. Rebuild do app Flutter

---

## 🔄 Processamento Real com Spleeter

### Ativar Processamento Real:

1. Descomentar em `requirements.txt`:
```
spleeter==2.4.0
pydub==0.25.1
```

2. Descomentar código em `main.py` (linha 145):
```python
# === PROCESSAMENTO REAL ===
from spleeter.separator import Separator
# ... código de processamento
```

3. Instalar dependências:
```bash
pip install -r requirements.txt
```

4. Redeploy

**ATENÇÃO:** Spleeter requer mais recursos:
- RAM: mínimo 2GB
- CPU: processamento intensivo
- Custo: planos pagos recomendados

---

## 💰 Custos Estimados

| Serviço | Gratuito | Pago |
|---------|----------|------|
| **Railway** | 500h/mês | $5/mês (hobby) |
| **Render** | 750h/mês | $7/mês (starter) |
| **Heroku** | Eco $5/mês | $25/mês (basic) |

**Recomendação:** Railway (melhor custo-benefício)

---

## 🐛 Troubleshooting

### Erro: "ModuleNotFoundError: No module named 'spleeter'"
**Solução:** Instalar spleeter: `pip install spleeter`

### Erro: "FFmpeg not found"
**Solução:** Instalar ffmpeg conforme instruções acima

### Erro 502 Bad Gateway
**Solução:** Aumentar timeout em `render.yaml` ou `railway.json`

### Processamento lento
**Solução:** Upgrade para plano pago com mais CPU/RAM

---

## 📚 Recursos Adicionais

- [Documentação FastAPI](https://fastapi.tiangolo.com)
- [Spleeter GitHub](https://github.com/deezer/spleeter)
- [Railway Docs](https://docs.railway.app)
- [Render Docs](https://render.com/docs)

---

## 👤 Suporte

**Criador:** Jackson Palhano Santos Gomes  
**Versão:** 1.0.0  
**Data:** 2026

---

## 📝 Licença

Este projeto foi desenvolvido exclusivamente para **Jackson Palhano Santos Gomes**.
