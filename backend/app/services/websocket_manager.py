"""
WebSocket Manager
Handles real-time audio streaming and translation
"""
from fastapi import WebSocket
from typing import Dict, List, Optional
import logging
import json
import asyncio
from datetime import datetime

logger = logging.getLogger(__name__)


class ConnectionManager:
    """Manages WebSocket connections"""
    
    def __init__(self):
        """Initialize connection manager"""
        self.active_connections: Dict[str, WebSocket] = {}
        self.sessions: Dict[str, Dict] = {}
    
    async def connect(self, websocket: WebSocket, client_id: str):
        """
        Accept new WebSocket connection
        
        Args:
            websocket: WebSocket connection
            client_id: Unique client identifier
        """
        await websocket.accept()
        self.active_connections[client_id] = websocket
        self.sessions[client_id] = {
            "connected_at": datetime.utcnow(),
            "source_language": None,
            "target_language": None,
            "mode": "conversation",
            "audio_buffer": []
        }
        logger.info(f"Client {client_id} connected. Total connections: {len(self.active_connections)}")
    
    def disconnect(self, client_id: str):
        """
        Remove WebSocket connection
        
        Args:
            client_id: Client identifier
        """
        if client_id in self.active_connections:
            del self.active_connections[client_id]
        if client_id in self.sessions:
            del self.sessions[client_id]
        logger.info(f"Client {client_id} disconnected. Total connections: {len(self.active_connections)}")
    
    async def send_message(self, client_id: str, message: Dict):
        """
        Send message to specific client
        
        Args:
            client_id: Client identifier
            message: Message dict
        """
        if client_id in self.active_connections:
            try:
                await self.active_connections[client_id].send_json(message)
            except Exception as e:
                logger.error(f"Error sending message to {client_id}: {e}")
                self.disconnect(client_id)
    
    async def broadcast(self, message: Dict, exclude: Optional[List[str]] = None):
        """
        Broadcast message to all connected clients
        
        Args:
            message: Message dict
            exclude: List of client IDs to exclude
        """
        exclude = exclude or []
        for client_id, websocket in self.active_connections.items():
            if client_id not in exclude:
                try:
                    await websocket.send_json(message)
                except Exception as e:
                    logger.error(f"Error broadcasting to {client_id}: {e}")
    
    def get_session(self, client_id: str) -> Optional[Dict]:
        """
        Get session data for client
        
        Args:
            client_id: Client identifier
        
        Returns:
            Session dict or None
        """
        return self.sessions.get(client_id)
    
    def update_session(self, client_id: str, data: Dict):
        """
        Update session data
        
        Args:
            client_id: Client identifier
            data: Data to update
        """
        if client_id in self.sessions:
            self.sessions[client_id].update(data)
    
    def get_active_connections_count(self) -> int:
        """Get number of active connections"""
        return len(self.active_connections)


class TranslationWebSocketManager:
    """Manages real-time translation WebSocket sessions"""
    
    def __init__(
        self,
        whisper_service,
        translation_service,
        tts_service
    ):
        """
        Initialize translation WebSocket manager
        
        Args:
            whisper_service: Whisper STT service
            translation_service: Translation service
            tts_service: TTS service
        """
        self.connection_manager = ConnectionManager()
        self.whisper_service = whisper_service
        self.translation_service = translation_service
        self.tts_service = tts_service
    
    async def handle_connection(self, websocket: WebSocket, client_id: str):
        """
        Handle WebSocket connection lifecycle
        
        Args:
            websocket: WebSocket connection
            client_id: Client identifier
        """
        await self.connection_manager.connect(websocket, client_id)
        
        try:
            while True:
                # Receive message
                data = await websocket.receive_json()
                
                # Handle message
                await self.handle_message(client_id, data)
        
        except Exception as e:
            logger.error(f"WebSocket error for {client_id}: {e}")
        
        finally:
            self.connection_manager.disconnect(client_id)
    
    async def handle_message(self, client_id: str, data: Dict):
        """
        Handle incoming WebSocket message
        
        Args:
            client_id: Client identifier
            data: Message data
        """
        message_type = data.get("type")
        
        try:
            if message_type == "start_session":
                await self.start_session(client_id, data)
            
            elif message_type == "audio_chunk":
                await self.process_audio_chunk(client_id, data)
            
            elif message_type == "end_session":
                await self.end_session(client_id)
            
            elif message_type == "ping":
                await self.connection_manager.send_message(client_id, {"type": "pong"})
            
            else:
                await self.connection_manager.send_message(client_id, {
                    "type": "error",
                    "message": f"Unknown message type: {message_type}"
                })
        
        except Exception as e:
            logger.error(f"Error handling message from {client_id}: {e}")
            await self.connection_manager.send_message(client_id, {
                "type": "error",
                "message": str(e)
            })
    
    async def start_session(self, client_id: str, data: Dict):
        """
        Start translation session
        
        Args:
            client_id: Client identifier
            data: Session configuration
        """
        source_language = data.get("source_language")
        target_language = data.get("target_language")
        mode = data.get("mode", "conversation")
        
        self.connection_manager.update_session(client_id, {
            "source_language": source_language,
            "target_language": target_language,
            "mode": mode,
            "started_at": datetime.utcnow()
        })
        
        await self.connection_manager.send_message(client_id, {
            "type": "session_started",
            "source_language": source_language,
            "target_language": target_language,
            "mode": mode
        })
        
        logger.info(f"Session started for {client_id}: {source_language} -> {target_language}")
    
    async def process_audio_chunk(self, client_id: str, data: Dict):
        """
        Process audio chunk and return translation
        
        Args:
            client_id: Client identifier
            data: Audio chunk data
        """
        import base64
        
        session = self.connection_manager.get_session(client_id)
        if not session:
            raise Exception("No active session")
        
        # Get audio data
        audio_base64 = data.get("audio_data")
        if not audio_base64:
            raise Exception("No audio data provided")
        
        audio_bytes = base64.b64decode(audio_base64)
        
        # Send processing status
        await self.connection_manager.send_message(client_id, {
            "type": "processing",
            "stage": "transcribing"
        })
        
        # Step 1: Speech-to-Text
        stt_result = await self.whisper_service.transcribe(
            audio_bytes,
            language=session.get("source_language")
        )
        
        source_text = stt_result["text"]
        detected_language = stt_result["language"]
        
        # Send transcription
        await self.connection_manager.send_message(client_id, {
            "type": "transcription",
            "text": source_text,
            "language": detected_language
        })
        
        # Step 2: Translation
        await self.connection_manager.send_message(client_id, {
            "type": "processing",
            "stage": "translating"
        })
        
        translation_result = await self.translation_service.translate(
            source_text,
            detected_language,
            session.get("target_language")
        )
        
        translated_text = translation_result["translated_text"]
        
        # Send translation
        await self.connection_manager.send_message(client_id, {
            "type": "translation",
            "original_text": source_text,
            "translated_text": translated_text,
            "source_language": detected_language,
            "target_language": session.get("target_language")
        })
        
        # Step 3: Text-to-Speech
        await self.connection_manager.send_message(client_id, {
            "type": "processing",
            "stage": "synthesizing"
        })
        
        audio_bytes = await self.tts_service.synthesize(
            translated_text,
            language=session.get("target_language")
        )
        
        # Send audio
        audio_base64 = base64.b64encode(audio_bytes).decode('utf-8')
        await self.connection_manager.send_message(client_id, {
            "type": "audio",
            "audio_data": audio_base64,
            "format": "mp3"
        })
        
        # Send completion
        await self.connection_manager.send_message(client_id, {
            "type": "complete",
            "original_text": source_text,
            "translated_text": translated_text
        })
    
    async def end_session(self, client_id: str):
        """
        End translation session
        
        Args:
            client_id: Client identifier
        """
        session = self.connection_manager.get_session(client_id)
        if session:
            duration = (datetime.utcnow() - session.get("started_at")).total_seconds()
            
            await self.connection_manager.send_message(client_id, {
                "type": "session_ended",
                "duration": duration
            })
            
            logger.info(f"Session ended for {client_id}. Duration: {duration}s")
