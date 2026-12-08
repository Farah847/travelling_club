from datetime import date
from pydantic import BaseModel, ConfigDict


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