from fastapi import APIRouter, Depends, WebSocket, WebSocketDisconnect
from sqlalchemy.orm import Session
from pydantic import BaseModel
from typing import List, Dict
from database import get_db
from models.attendance import ClassSession

router = APIRouter()

class ConnectionManager:
    def __init__(self):
        self.active_connections: Dict[int, List[WebSocket]] = {}

    async def connect(self, websocket: WebSocket, class_id: int):
        await websocket.accept()
        if class_id not in self.active_connections:
            self.active_connections[class_id] = []
        self.active_connections[class_id].append(websocket)

    def disconnect(self, websocket: WebSocket, class_id: int):
        if class_id in self.active_connections:
            self.active_connections[class_id].remove(websocket)

    async def broadcast(self, class_id: int, message: dict):
        if class_id in self.active_connections:
            for connection in self.active_connections[class_id]:
                await connection.send_json(message)

manager = ConnectionManager()

class StartClassRequest(BaseModel):
    subject: str
    professor_id: int

@router.post("/class/start")
async def start_class(req: StartClassRequest, db: Session = Depends(get_db)):
    new_class = ClassSession(
        subject=req.subject,
        professor_id=req.professor_id,
        status="active"
    )
    db.add(new_class)
    db.commit()
    db.refresh(new_class)

    await manager.broadcast(new_class.id, {
        "type": "CLASS_STARTED",
        "class_id": new_class.id,
        "subject": req.subject,
        "message": f"{req.subject} class started! Mark attendance now!"
    })

    return {"class_id": new_class.id, "status": "started"}

@router.post("/class/stop/{class_id}")
async def stop_class(class_id: int, db: Session = Depends(get_db)):
    class_session = db.query(ClassSession).filter(
        ClassSession.id == class_id).first()

    if class_session:
        class_session.status = "completed"
        db.commit()

    await manager.broadcast(class_id, {
        "type": "CLASS_ENDED",
        "class_id": class_id,
        "message": "Class ended!"
    })

    return {"status": "completed"}

@router.websocket("/ws/{class_id}")
async def websocket_endpoint(websocket: WebSocket, class_id: int):
    await manager.connect(websocket, class_id)
    try:
        while True:
            data = await websocket.receive_text()
            await manager.broadcast(class_id, {
                "type": "STUDENT_MARKED",
                "message": data
            })
    except WebSocketDisconnect:
        manager.disconnect(websocket, class_id)