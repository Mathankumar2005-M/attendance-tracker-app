from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.orm import Session
from pydantic import BaseModel
from database import get_db
from models.attendance import Attendance, ClassSession

router = APIRouter()

class MarkAttendanceRequest(BaseModel):
    class_id: int
    student_id: int
    student_name: str

@router.post("/attendance/mark")
def mark_attendance(req: MarkAttendanceRequest, db: Session = Depends(get_db)):
    class_session = db.query(ClassSession).filter(
        ClassSession.id == req.class_id,
        ClassSession.status == "active"
    ).first()

    if not class_session:
        raise HTTPException(status_code=400, detail="Class not active!")

    existing = db.query(Attendance).filter(
        Attendance.class_id == req.class_id,
        Attendance.student_id == req.student_id
    ).first()

    if existing:
        raise HTTPException(status_code=400, detail="Already marked!")

    attendance = Attendance(
        class_id=req.class_id,
        student_id=req.student_id,
        student_name=req.student_name,
        status="present"
    )
    db.add(attendance)
    db.commit()
    return {"message": "Attendance marked successfully!"}

@router.get("/attendance/student/{student_id}")
def get_student_attendance(student_id: int, db: Session = Depends(get_db)):
    records = db.query(Attendance).filter(
        Attendance.student_id == student_id
    ).all()
    return [{"class_id": r.class_id, "status": r.status,
             "marked_time": str(r.marked_time)} for r in records]

@router.get("/attendance/percentage/{student_id}")
def get_percentage(student_id: int, db: Session = Depends(get_db)):
    total = db.query(ClassSession).filter(
        ClassSession.status == "completed").count()
    attended = db.query(Attendance).filter(
        Attendance.student_id == student_id,
        Attendance.status == "present"
    ).count()

    if total == 0:
        return {"percentage": 0, "attended": 0, "total": 0}

    percentage = (attended / total) * 100
    return {
        "percentage": round(percentage, 1),
        "attended": attended,
        "total": total,
        "is_low": percentage < 75,
        "warning": "Below 75%!" if percentage < 75 else "Good attendance!"
    }