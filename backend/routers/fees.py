from datetime import date

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy import select
from sqlalchemy.orm import Session

import models
import schemas
from database import get_db
from dependencies import check_self_or_admin, get_current_user, require_admin
from routers.members import get_member_or_404

router = APIRouter(tags=["Membership Fees"])


@router.post("/members/{member_id}/fees", response_model=schemas.FeeOut, status_code=201,
             dependencies=[Depends(require_admin)])
def add_fee(member_id: int, fee: schemas.FeeCreate, db: Session = Depends(get_db)):
    get_member_or_404(member_id, db)

    existing = (
        db.query(models.MembershipFee)
        .filter(models.MembershipFee.member_id == member_id,
                models.MembershipFee.year == fee.year)
        .first()
    )
    if existing:
        raise HTTPException(status_code=400, detail="Fee for this year is already recorded")

    new_fee = models.MembershipFee(member_id=member_id, **fee.model_dump())
    db.add(new_fee)
    db.commit()
    db.refresh(new_fee)
    return new_fee


@router.get("/members/{member_id}/fees", response_model=list[schemas.FeeOut])
def get_fees(
    member_id: int,
    db: Session = Depends(get_db),
    user: models.User = Depends(get_current_user),
):
    check_self_or_admin(user, member_id)
    get_member_or_404(member_id, db)
    return (
        db.query(models.MembershipFee)
        .filter(models.MembershipFee.member_id == member_id)
        .order_by(models.MembershipFee.year.desc())
        .all()
    )


@router.get("/members/{member_id}/status", response_model=schemas.MemberStatus)
def get_member_status(
    member_id: int,
    db: Session = Depends(get_db),
    user: models.User = Depends(get_current_user),
):
    check_self_or_admin(user, member_id)
    member = get_member_or_404(member_id, db)
    year = date.today().year
    paid = (
        db.query(models.MembershipFee)
        .filter(models.MembershipFee.member_id == member_id,
                models.MembershipFee.year == year)
        .first()
    )
    return {
        "member_id": member.id,
        "name": member.name,
        "year": year,
        "status": "Active" if paid else "Expired",
    }


@router.get("/fees/defaulters", response_model=list[schemas.MemberOut],
            dependencies=[Depends(require_admin)])
def get_defaulters(db: Session = Depends(get_db)):
    year = date.today().year
    paid_ids = select(models.MembershipFee.member_id).where(models.MembershipFee.year == year)
    return db.query(models.Member).filter(~models.Member.id.in_(paid_ids)).all()