import sys
from getpass import getpass

import models
from database import SessionLocal
from security import hash_password

if len(sys.argv) != 2:
    print("Usage: python set_password.py <username>")
    sys.exit(1)

username = sys.argv[1]
password = getpass(f"New password for '{username}': ")

if len(password) < 6 or len(password.encode("utf-8")) > 72:
    print("Password must be between 6 and 72 characters.")
    sys.exit(1)

db = SessionLocal()
user = db.query(models.User).filter(models.User.username == username).first()
if user is None:
    print(f"User '{username}' not found.")
else:
    user.password_hash = hash_password(password)
    db.commit()
    print(f"Password updated for '{username}'.")
db.close()