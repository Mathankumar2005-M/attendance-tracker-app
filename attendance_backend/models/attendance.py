from sqlalchemy import Column, Integer, String, DateTime, ForeignKey
from sqlalchemy.sql import func
from database import Base

class ClassSession(Base):
    __tablename__ = "class_sessions"

    id = Column(Integer, primary_key=True, index=True)
    subject = Column(String)
    professor_id = Column(Integer, ForeignKey("users.id"))
    status = Column(String, default="active")
    start_time = Column(DateTime, default=func.now())

class Attendance(Base):
    __tablename__ = "attendance"

    id = Column(Integer, primary_key=True, index=True)
    class_id = Column(Integer, ForeignKey("class_sessions.id"))
    student_id = Column(Integer, ForeignKey("users.id"))
    student_name = Column(String)
    status = Column(String, default="present")
    marked_time = Column(DateTime, default=func.now())