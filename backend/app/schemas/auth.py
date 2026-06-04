from pydantic import BaseModel, EmailStr
from typing import Optional


class UserRegister(BaseModel):
	email: EmailStr
	password: str
	full_name: Optional[str] = None


class UserLogin(BaseModel):
	email: EmailStr
	password: str


class Token(BaseModel):
	access_token: str
	refresh_token: Optional[str]
	token_type: str
	expires_in: int


class TokenRefresh(BaseModel):
	refresh_token: str


class UserResponse(BaseModel):
	id: Optional[str]
	email: EmailStr
	full_name: Optional[str] = None
	is_verified: bool = False

	class Config:
		orm_mode = True
