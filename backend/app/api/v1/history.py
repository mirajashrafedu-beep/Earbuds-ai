from fastapi import APIRouter, Depends, HTTPException, status, Query
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List, Optional
from uuid import UUID
from datetime import datetime

from app.database import get_db
from app.models.user import User
from app.schemas.history import (
    TranslationHistoryResponse,
    ConversationResponse,
    ConversationCreate,
    ConversationListResponse
)
from app.services.history_service import HistoryService
from app.api.v1.auth import get_current_user

router = APIRouter()


@router.get("/translations", response_model=List[TranslationHistoryResponse])
async def get_translation_history(
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    source_language: Optional[str] = None,
    target_language: Optional[str] = None,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Get translation history for current user"""
    history_service = HistoryService(db)
    translations = await history_service.get_user_translations(
        user_id=current_user.id,
        skip=skip,
        limit=limit,
        source_language=source_language,
        target_language=target_language
    )
    return translations


@router.get("/conversations", response_model=ConversationListResponse)
async def get_conversations(
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Get conversations for current user"""
    history_service = HistoryService(db)
    conversations = await history_service.get_user_conversations(
        user_id=current_user.id,
        skip=skip,
        limit=limit
    )
    return {
        "conversations": conversations,
        "count": len(conversations)
    }


@router.post("/conversations", response_model=ConversationResponse, status_code=status.HTTP_201_CREATED)
async def create_conversation(
    conversation_data: ConversationCreate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Create a new conversation"""
    history_service = HistoryService(db)
    conversation = await history_service.create_conversation(
        user_id=current_user.id,
        conversation_data=conversation_data
    )
    return conversation


@router.get("/conversations/{conversation_id}", response_model=ConversationResponse)
async def get_conversation(
    conversation_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Get conversation by ID"""
    history_service = HistoryService(db)
    conversation = await history_service.get_conversation(conversation_id)
    
    if not conversation or conversation.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Conversation not found"
        )
    
    return conversation


@router.delete("/conversations/{conversation_id}")
async def delete_conversation(
    conversation_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Delete conversation"""
    history_service = HistoryService(db)
    conversation = await history_service.get_conversation(conversation_id)
    
    if not conversation or conversation.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Conversation not found"
        )
    
    await history_service.delete_conversation(conversation_id)
    return {"message": "Conversation deleted successfully"}


@router.delete("/translations/{translation_id}")
async def delete_translation(
    translation_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Delete translation"""
    history_service = HistoryService(db)
    translation = await history_service.get_translation(translation_id)
    
    if not translation or translation.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Translation not found"
        )
    
    await history_service.delete_translation(translation_id)
    return {"message": "Translation deleted successfully"}


@router.post("/search")
async def search_history(
    query: str,
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Search translation history"""
    history_service = HistoryService(db)
    results = await history_service.search_translations(
        user_id=current_user.id,
        query=query,
        skip=skip,
        limit=limit
    )
    return results
