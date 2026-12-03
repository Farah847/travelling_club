from datetime import date
from pydantic import BaseModel, ConfigDict


class MemberCreate(BaseModel):
    name: str
    cnic: str
    phone: str
    email: str | None = None
    address: str | None = None
    join_date: date


class MemberOut(MemberCreate):
    id: int
    model_config = ConfigDict(from_attributes=True)