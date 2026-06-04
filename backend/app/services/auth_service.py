from typing import Optional, Dict, Any
from datetime import datetime, timedelta
import os
import base64
import hashlib

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.models.user import User
from app.config import settings

# Try to import PyJWT; if not available, token methods will fall back to a simple opaque token.
try:
	import jwt  # PyJWT
	_HAS_JWT = True
except Exception:
	jwt = None
	_HAS_JWT = False


class AuthService:
	"""Authentication helper used by API routes.

	This class keeps implementations lightweight so the app can run without
	extra dependencies. It expects an AsyncSession or None (when using the
	lightweight DB shim in development).
	"""

	def __init__(self, db: Optional[AsyncSession]):
		self.db = db

	# --- Password helpers -------------------------------------------------
	def _hash_password(self, password: str) -> str:
		salt = os.urandom(16)
		dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt, 100_000)
		return base64.b64encode(salt + dk).decode("utf-8")

	def _verify_password(self, password: str, stored: str) -> bool:
		try:
			data = base64.b64decode(stored.encode("utf-8"))
			salt = data[:16]
			dk = data[16:]
			new_dk = hashlib.pbkdf2_hmac("sha256", password.encode("utf-8"), salt, 100_000)
			return hashlib.compare_digest(new_dk, dk)
		except Exception:
			return False

	# --- User / DB operations ----------------------------------------------
	async def get_user_by_email(self, email: str) -> Optional[User]:
		if not self.db:
			return None
		stmt = select(User).where(User.email == email)
		result = await self.db.execute(stmt)
		return result.scalar_one_or_none()

	async def create_user(self, user_data) -> User:
		"""Create a new user from a pydantic model with at least 'email' and 'password'."""
		password = getattr(user_data, "password", None) or ""
		user = User(
			email=user_data.email,
			password_hash=self._hash_password(password),
			full_name=getattr(user_data, "full_name", None),
			is_verified=False,
		)

		if not self.db:
			return user

		self.db.add(user)
		try:
			await self.db.flush()
			await self.db.refresh(user)
		except Exception:
			# Let outer dependency handler manage transactions/rollbacks
			pass
		return user

	async def authenticate_user(self, email: str, password: str) -> Optional[User]:
		user = await self.get_user_by_email(email)
		if not user:
			return None
		if not self._verify_password(password, user.password_hash):
			return None

		# Update last login timestamp if DB session is available
		try:
			user.last_login_at = datetime.utcnow()
			if self.db:
				self.db.add(user)
				await self.db.flush()
		except Exception:
			pass

		return user

	# --- Token helpers ----------------------------------------------------
	def create_access_token(self, data: Dict[str, Any], expires_delta: Optional[timedelta] = None) -> str:
		to_encode = data.copy()
		if expires_delta:
			expire = datetime.utcnow() + expires_delta
		else:
			expire = datetime.utcnow() + timedelta(minutes=settings.ACCESS_TOKEN_EXPIRE_MINUTES)
		to_encode.update({"exp": expire})

		if _HAS_JWT:
			return jwt.encode(to_encode, settings.SECRET_KEY, algorithm=settings.ALGORITHM)

		# Fallback: return a base64 encoded JSON-ish payload (NOT secure). This
		# is only acceptable for local development without PyJWT installed.
		raw = f"{to_encode.get('sub','')}.{int(expire.timestamp())}"
		return base64.urlsafe_b64encode(raw.encode("utf-8")).decode("utf-8")

	def _decode_token(self, token: str) -> Optional[Dict[str, Any]]:
		if _HAS_JWT:
			try:
				return jwt.decode(token, settings.SECRET_KEY, algorithms=[settings.ALGORITHM])
			except Exception:
				return None

		try:
			payload = base64.urlsafe_b64decode(token.encode("utf-8")).decode("utf-8")
			parts = payload.split(".")
			return {"sub": parts[0], "exp": int(parts[1])}
		except Exception:
			return None

	async def get_current_user(self, token: str) -> Optional[User]:
		payload = self._decode_token(token)
		if not payload:
			return None

		# Prefer email (sub) then user_id
		email = payload.get("sub")
		user_id = payload.get("user_id")

		if email:
			user = await self.get_user_by_email(email)
			return user

		if user_id and self.db:
			stmt = select(User).where(User.id == user_id)
			result = await self.db.execute(stmt)
			return result.scalar_one_or_none()

		return None

	# --- Email verification / password reset (placeholders) --------------
	async def verify_email(self, token: str) -> bool:
		payload = self._decode_token(token)
		if not payload:
			return False
		email = payload.get("sub")
		if not email:
			return False
		user = await self.get_user_by_email(email)
		if not user:
			return False
		try:
			user.is_verified = True
			user.email_verified_at = datetime.utcnow()
			if self.db:
				self.db.add(user)
				await self.db.flush()
			return True
		except Exception:
			return False

	async def send_password_reset_email(self, email: str) -> None:
		# In a real app this would send an email. Here we simply ensure the
		# user exists (no-op otherwise) so callers behave the same.
		await self.get_user_by_email(email)
		return None

	async def reset_password(self, token: str, new_password: str) -> bool:
		payload = self._decode_token(token)
		if not payload:
			return False
		email = payload.get("sub")
		if not email:
			return False
		user = await self.get_user_by_email(email)
		if not user:
			return False
		try:
			user.password_hash = self._hash_password(new_password)
			if self.db:
				self.db.add(user)
				await self.db.flush()
			return True
		except Exception:
			return False
