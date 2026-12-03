from fastapi import FastAPI, Depends, HTTPException
from sqlalchemy.orm import Session

import models
import schemas
from database import get_db

app = FastAPI(title="Travelling Club API")


@app.get("/")
def home():
    return {"message": "Travelling Club API is running"}


@app.get("/members", response_model=list[schemas.MemberOut])
def get_members(db: Session = Depends(get_db)):
    return db.query(models.Member).all()


@app.get("/members/{member_id}", response_model=schemas.MemberOut)
def get_member(member_id: int, db: Session = Depends(get_db)):
    member = db.query(models.Member).filter(models.Member.id == member_id).first()
    if member is None:
        raise HTTPException(status_code=404, detail="Member not found")
    return member


@app.post("/members", response_model=schemas.MemberOut, status_code=201)
def create_member(member: schemas.MemberCreate, db: Session = Depends(get_db)):
    existing = db.query(models.Member).filter(models.Member.cnic == member.cnic).first()
    if existing:
        raise HTTPException(status_code=400, detail="CNIC already exists")
    new_member = models.Member(**member.model_dump())
    db.add(new_member)
    db.commit()
    db.refresh(new_member)
    return new_member