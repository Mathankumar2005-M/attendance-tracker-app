from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from database import engine, Base
from routers import auth, classes, attendance

# DB tables create
Base.metadata.create_all(bind=engine)

app = FastAPI(title="Attendance Tracker API")

# CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Routers
app.include_router(auth.router)
app.include_router(classes.router)
app.include_router(attendance.router)

@app.get("/")
def root():
    return {"message": "Attendance Tracker API Running! 🚀"}