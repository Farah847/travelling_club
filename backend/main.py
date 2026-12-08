from fastapi import FastAPI

from routers import members, fees

app = FastAPI(title="Travelling Club API")


@app.get("/")
def home():
    return {"message": "Travelling Club API is running"}


app.include_router(members.router)
app.include_router(fees.router)