"""
Backend API - Vocal Separator AI
Criador: Jackson Palhano Santos Gomes

FUNCIONALIDADES:
- Upload de arquivos de áudio
- Processamento com Spleeter
- Separação por tipo de voz (Soprano, Contralto, Tenor, Mezzo)
- Conversão para MP3 com qualidades configuráveis
- Armazenamento em nuvem
- API REST com FastAPI

DEPENDÊNCIAS:
pip install fastapi uvicorn spleeter pydub firebase-admin python-multipart

DEPLOY:
Railway: railway init -> railway up
Render: render.yaml configurado
Heroku: Procfile configurado
"""

from fastapi import FastAPI, File, UploadFile, Form, HTTPException, BackgroundTasks
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
import os
import uuid
import shutil
from typing import Optional, List
from datetime import datetime
from pathlib import Path
import logging

# Configurar logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

app = FastAPI(
    title="Vocal Separator AI API",
    description="API para separação e processamento de vozes com IA",
    version="1.0.0",
)

# CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Em produção, especificar domínios permitidos
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Diretórios
UPLOAD_DIR = Path("uploads")
PROCESSED_DIR = Path("processed")
UPLOAD_DIR.mkdir(exist_ok=True)
PROCESSED_DIR.mkdir(exist_ok=True)

# Modelos de dados
from pydantic import BaseModel

class AudioProcessRequest(BaseModel):
    user_id: str
    quality: int = 192
    custom_file_name: Optional[str] = None

class VocalTrackResponse(BaseModel):
    id: str
    type: str
    fileName: str
    downloadUrl: str
    fileSizeBytes: int

class AudioFileResponse(BaseModel):
    id: str
    userId: str
    originalFileName: str
    customFileName: Optional[str]
    quality: int
    createdAt: str
    status: str
    tracks: List[VocalTrackResponse]

# Health check
@app.get("/health")
async def health_check():
    return {
        "status": "healthy",
        "version": "1.0.0",
        "timestamp": datetime.now().isoformat()
    }

@app.get("/")
async def root():
    return {
        "message": "Vocal Separator AI API",
        "creator": "Jackson Palhano Santos Gomes",
        "version": "1.0.0",
        "endpoints": {
            "POST /api/v1/audio/process": "Processar arquivo de áudio",
            "GET /api/v1/audio/{audio_id}/status": "Verificar status do processamento",
            "GET /api/v1/audio/user/{user_id}": "Listar arquivos do usuário",
            "DELETE /api/v1/audio/{audio_id}": "Deletar arquivo",
        }
    }

# Processar áudio (DEMO - sem Spleeter instalado)
@app.post("/api/v1/audio/process", response_model=AudioFileResponse)
async def process_audio(
    background_tasks: BackgroundTasks,
    audio_file: UploadFile = File(...),
    user_id: str = Form(...),
    quality: int = Form(192),
    custom_file_name: Optional[str] = Form(None),
):
    """
    Endpoint para processar arquivo de áudio
    
    NOTA: Esta é uma versão DEMO. Para processamento real:
    1. Instalar Spleeter: pip install spleeter
    2. Instalar ffmpeg: apt-get install ffmpeg
    3. Descomentar código de processamento real abaixo
    """
    try:
        # Gerar ID único
        audio_id = str(uuid.uuid4())
        timestamp = datetime.now()
        
        # Salvar arquivo original
        file_extension = os.path.splitext(audio_file.filename)[1]
        original_path = UPLOAD_DIR / f"{audio_id}{file_extension}"
        
        with original_path.open("wb") as buffer:
            shutil.copyfileobj(audio_file.file, buffer)
        
        logger.info(f"Arquivo recebido: {audio_file.filename} ({original_path.stat().st_size} bytes)")
        
        # === PROCESSAMENTO DEMO ===
        # Criar arquivos fictícios para demonstração
        tracks = []
        vocal_types = [
            ("soprano", "Soprano"),
            ("contralto", "Contralto"),
            ("tenor", "Tenor"),
            ("mezzo", "Mezzo"),
        ]
        
        base_name = custom_file_name or audio_file.filename.rsplit('.', 1)[0]
        
        for vocal_type, display_name in vocal_types:
            track_id = str(uuid.uuid4())
            track_filename = f"{base_name}_{vocal_type}_{quality}kbps_{int(timestamp.timestamp())}.mp3"
            track_path = PROCESSED_DIR / track_filename
            
            # Criar arquivo fictício (em produção, aqui seria o processamento real)
            track_path.write_bytes(b"MP3 FILE DATA PLACEHOLDER")
            
            tracks.append(VocalTrackResponse(
                id=track_id,
                type=f"VocalType.{vocal_type}",
                fileName=track_filename,
                downloadUrl=f"/api/v1/audio/download/{track_filename}",
                fileSizeBytes=track_path.stat().st_size,
            ))
        
        # === PROCESSAMENTO REAL (COMENTADO) ===
        # Para ativar o processamento real, descomente abaixo e instale dependências
        """
        from spleeter.separator import Separator
        from pydub import AudioSegment
        import numpy as np
        
        # Separar vozes com Spleeter
        separator = Separator('spleeter:4stems')
        prediction = separator.separate_to_file(
            str(original_path),
            str(PROCESSED_DIR),
            codec='mp3',
            bitrate=f'{quality}k',
        )
        
        # Processar cada tipo de voz
        tracks = []
        vocal_configs = {
            'soprano': {'freq_range': (261, 1046), 'color': 'pink'},
            'contralto': {'freq_range': (174, 698), 'color': 'purple'},
            'tenor': {'freq_range': (131, 523), 'color': 'blue'},
            'mezzo': {'freq_range': (82, 330), 'color': 'indigo'},
        }
        
        for vocal_type, config in vocal_configs.items():
            # Carregar áudio vocal
            vocals = AudioSegment.from_file(
                f"{PROCESSED_DIR}/{audio_id}/vocals.mp3"
            )
            
            # Aplicar filtro de frequência (simplificado)
            # Em produção, usar filtros mais sofisticados
            
            # Exportar
            track_filename = f"{base_name}_{vocal_type}_{quality}kbps_{int(timestamp.timestamp())}.mp3"
            track_path = PROCESSED_DIR / track_filename
            vocals.export(track_path, format='mp3', bitrate=f'{quality}k')
            
            tracks.append(VocalTrackResponse(
                id=str(uuid.uuid4()),
                type=f"VocalType.{vocal_type}",
                fileName=track_filename,
                downloadUrl=f"/api/v1/audio/download/{track_filename}",
                fileSizeBytes=track_path.stat().st_size,
            ))
        """
        
        # Resposta
        response = AudioFileResponse(
            id=audio_id,
            userId=user_id,
            originalFileName=audio_file.filename,
            customFileName=custom_file_name,
            quality=quality,
            createdAt=timestamp.isoformat(),
            status="AudioProcessingStatus.completed",
            tracks=tracks,
        )
        
        logger.info(f"Processamento concluído: {audio_id}")
        return response
        
    except Exception as e:
        logger.error(f"Erro no processamento: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

# Download de arquivo
@app.get("/api/v1/audio/download/{filename}")
async def download_track(filename: str):
    """Download de arquivo processado"""
    file_path = PROCESSED_DIR / filename
    
    if not file_path.exists():
        raise HTTPException(status_code=404, detail="Arquivo não encontrado")
    
    return FileResponse(
        path=str(file_path),
        media_type="audio/mpeg",
        filename=filename,
    )

# Status do processamento
@app.get("/api/v1/audio/{audio_id}/status")
async def get_status(audio_id: str):
    """Verificar status do processamento"""
    # Em produção, consultar banco de dados
    return {
        "id": audio_id,
        "status": "completed",
        "progress": 100,
    }

# Listar arquivos do usuário
@app.get("/api/v1/audio/user/{user_id}")
async def list_user_files(user_id: str):
    """Listar arquivos processados do usuário"""
    # Em produção, consultar banco de dados
    return {"files": []}

# Deletar arquivo
@app.delete("/api/v1/audio/{audio_id}")
async def delete_audio(audio_id: str):
    """Deletar arquivo processado"""
    # Em produção, deletar do armazenamento e banco de dados
    return {"message": "Arquivo deletado com sucesso"}

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
