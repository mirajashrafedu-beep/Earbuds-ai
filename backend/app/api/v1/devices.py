from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.ext.asyncio import AsyncSession
from typing import List
from uuid import UUID

from app.database import get_db
from app.models.user import User
from app.schemas.device import (
    DeviceRegister,
    DeviceUpdate,
    DeviceResponse,
    DeviceListResponse
)
from app.services.device_service import DeviceService
from app.api.v1.auth import get_current_user

router = APIRouter()


@router.get("/", response_model=DeviceListResponse)
async def get_my_devices(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Get all devices for current user"""
    device_service = DeviceService(db)
    devices = await device_service.get_user_devices(current_user.id)
    
    return {
        "devices": devices,
        "count": len(devices)
    }


@router.post("/", response_model=DeviceResponse, status_code=status.HTTP_201_CREATED)
async def register_device(
    device_data: DeviceRegister,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Register a new device"""
    device_service = DeviceService(db)
    
    # Check if device already registered
    existing_device = await device_service.get_device_by_serial(
        device_data.device_serial
    )
    if existing_device:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Device already registered"
        )
    
    # Register device
    device = await device_service.register_device(
        user_id=current_user.id,
        device_data=device_data
    )
    
    return device


@router.get("/{device_id}", response_model=DeviceResponse)
async def get_device(
    device_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Get device by ID"""
    device_service = DeviceService(db)
    device = await device_service.get_device(device_id)
    
    if not device or device.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Device not found"
        )
    
    return device


@router.put("/{device_id}", response_model=DeviceResponse)
async def update_device(
    device_id: UUID,
    device_data: DeviceUpdate,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Update device information"""
    device_service = DeviceService(db)
    device = await device_service.get_device(device_id)
    
    if not device or device.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Device not found"
        )
    
    updated_device = await device_service.update_device(device_id, device_data)
    return updated_device


@router.delete("/{device_id}")
async def delete_device(
    device_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Delete device"""
    device_service = DeviceService(db)
    device = await device_service.get_device(device_id)
    
    if not device or device.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Device not found"
        )
    
    await device_service.delete_device(device_id)
    return {"message": "Device deleted successfully"}


@router.post("/{device_id}/connect")
async def connect_device(
    device_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Mark device as connected"""
    device_service = DeviceService(db)
    device = await device_service.get_device(device_id)
    
    if not device or device.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Device not found"
        )
    
    await device_service.update_connection_status(device_id, connected=True)
    return {"message": "Device connected"}


@router.post("/{device_id}/disconnect")
async def disconnect_device(
    device_id: UUID,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Mark device as disconnected"""
    device_service = DeviceService(db)
    device = await device_service.get_device(device_id)
    
    if not device or device.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Device not found"
        )
    
    await device_service.update_connection_status(device_id, connected=False)
    return {"message": "Device disconnected"}


@router.post("/{device_id}/battery")
async def update_battery_level(
    device_id: UUID,
    battery_level: int,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db)
):
    """Update device battery level"""
    device_service = DeviceService(db)
    device = await device_service.get_device(device_id)
    
    if not device or device.user_id != current_user.id:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Device not found"
        )
    
    if battery_level < 0 or battery_level > 100:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Battery level must be between 0 and 100"
        )
    
    await device_service.update_battery_level(device_id, battery_level)
    return {"message": "Battery level updated"}
