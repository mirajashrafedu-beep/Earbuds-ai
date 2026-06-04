from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List

from app.database import get_db
from app.models.user import User
from app.schemas.user import UserUpdate, UserResponse, SubscriptionUpdate
from app.services.user_service import UserService
from app.api.v1.auth import get_current_user

router = APIRouter()


@router.get("/me", response_model=UserResponse)
async def get_my_profile(
    current_user: User = Depends(get_current_user)
):
    """Get current user profile"""
    return current_user


@router.put("/me", response_model=UserResponse)
async def update_my_profile(
    user_data: UserUpdate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Update current user profile"""
    user_service = UserService(db)
    updated_user = await user_service.update_user(current_user.id, user_data)
    return updated_user


@router.delete("/me")
async def delete_my_account(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Delete current user account"""
    user_service = UserService(db)
    await user_service.delete_user(current_user.id)
    return {"message": "Account deleted successfully"}


@router.get("/me/subscription")
async def get_my_subscription(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Get current user subscription details"""
    user_service = UserService(db)
    subscription = await user_service.get_user_subscription(current_user.id)
    return subscription


@router.put("/me/subscription")
async def update_my_subscription(
    subscription_data: SubscriptionUpdate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Update user subscription"""
    user_service = UserService(db)
    subscription = await user_service.update_subscription(
        current_user.id,
        subscription_data
    )
    return subscription


@router.get("/me/usage")
async def get_my_usage(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Get current user usage statistics"""
    user_service = UserService(db)
    usage = await user_service.get_user_usage(current_user.id)
    return usage


@router.post("/me/preferences")
async def update_preferences(
    preferences: dict,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Update user preferences"""
    user_service = UserService(db)
    updated_user = await user_service.update_preferences(
        current_user.id,
        preferences
    )
    return {"message": "Preferences updated successfully"}
