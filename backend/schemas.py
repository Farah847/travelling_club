from datetime import date
from pydantic import BaseModel, ConfigDict
from datetime import date
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


# ---------- Members ----------
class MemberCreate(BaseModel):
    name: str
    cnic: str
    phone: str
    email: str | None = None
    address: str | None = None
    join_date: date


class MemberUpdate(BaseModel):
    # sab optional: jo cheez badalni ho sirf wahi bhejein
    name: str | None = None
    cnic: str | None = None
    phone: str | None = None
    email: str | None = None
    address: str | None = None
    join_date: date | None = None


class MemberOut(MemberCreate):
    id: int
    model_config = ConfigDict(from_attributes=True)


# ---------- Membership fees ----------
class FeeCreate(BaseModel):
    year: int
    amount: float
    paid_date: date


class FeeOut(FeeCreate):
    id: int
    member_id: int
    model_config = ConfigDict(from_attributes=True)


class MemberStatus(BaseModel):
    member_id: int
    name: str
    year: int
    status: str  # Active ya Expired

    # ---------- Login / Users ----------
class Token(BaseModel):
    access_token: str
    token_type: str


class UserCreate(BaseModel):
    username: str
    password: str = Field(min_length=6, max_length=72)
    role: Literal["Admin", "Member"] = "Member"
    member_id: int | None = None


class UserOut(BaseModel):
    id: int
    username: str
    role: str
    member_id: int | None = None
    model_config = ConfigDict(from_attributes=True)