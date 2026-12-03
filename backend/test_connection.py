from sqlalchemy import text
from database import engine

with engine.connect() as conn:
    count = conn.execute(text("SELECT COUNT(*) FROM members")).scalar()
    print("Connected! Total members:", count)