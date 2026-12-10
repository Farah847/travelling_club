from fastapi import APIRouter, Depends, HTTPException, Response
from sqlalchemy import or_
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

import models
import schemas
from database import get_db
from dependencies import check_self_or_admin, get_current_user, require_admin

router = APIRouter(prefix="/members", tags=["Members"])


def get_member_or_404(member_id: int, db: Session):
    member = db.query(models.Member).filter(models.Member.id == member_id).first()
    if member is None:
        raise HTTPException(status_code=404, detail="Member not found")
    return member


@router.get("", response_model=list[schemas.MemberOut], dependencies=[Depends(require_admin)])
def get_members(search: str | None = None, db: Session = Depends(get_db)):
    query = db.query(models.Member)
    if search:
        like = f"%{search}%"
        query = query.filter(
            or_(
                models.Member.name.like(like),
                models.Member.cnic.like(like),
                models.Member.phone.like(like),
            )
        )
    return query.order_by(models.Member.id).all()


@router.get("/{member_id}", response_model=schemas.MemberOut)
def get_member(
    member_id: int,
    db: Session = Depends(get_db),
    user: models.User = Depends(get_current_user),
):
    check_self_or_admin(user, member_id)
    return get_member_or_404(member_id, db)


@router.post("", response_model=schemas.MemberOut, status_code=201,
             dependencies=[Depends(require_admin)])
def create_member(member: schemas.MemberCreate, db: Session = Depends(get_db)):
    new_member = models.Member(**member.model_dump())
    db.add(new_member)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=400, detail="CNIC or email already exists")
    db.refresh(new_member)
    return new_member


@router.put("/{member_id}", response_model=schemas.MemberOut,
            dependencies=[Depends(require_admin)])
def update_member(member_id: int, data: schemas.MemberUpdate, db: Session = Depends(get_db)):
    member = get_member_or_404(member_id, db)
    changes = data.model_dump(exclude_unset=True)

    for key in ("name", "cnic", "phone", "join_date"):
        if key in changes and changes[key] is None:
            raise HTTPException(status_code=400, detail=f"{key} cannot be empty")

    for field, value in changes.items():
        setattr(member, field, value)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=400, detail="CNIC or email already exists")
    db.refresh(member)
    return member


@router.delete("/{member_id}", status_code=204, dependencies=[Depends(require_admin)])
def delete_member(member_id: int, db: Session = Depends(get_db)):
    member = get_member_or_404(member_id, db)
    try:
        db.delete(member)
        db.commit()
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=400,
            detail="Cannot delete: this member has payment records",
        )
    return Response(status_code=204)