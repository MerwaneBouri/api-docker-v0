from fastapi import FastAPI
from pydantic import BaseModel


class Item(BaseModel):
    name: str

app = FastAPI()

items: list[dict] = []
next_id = 1

@app.get("/items")
async def get_items():
    return items 

@app.get("/health", status_code=200)
async def get_health():
    return {"status": "ok"}

@app.post("/items", status_code=201)
async def post_items(item: Item):
    global next_id
    record = {"id": next_id, "name": item.name}
    next_id += 1
    items.append(record)
    return record
