from fastapi import FastAPI, HTTPException, Depends
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from pydantic import BaseModel
from typing import Optional, List
import sqlite3
import hashlib
import jwt
import datetime
import os

app = FastAPI(title="FRONESIS AI Backend")
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)
security = HTTPBearer()

GROQ_API_KEY = os.getenv("GROQ_API_KEY")
JWT_SECRET     = os.getenv("JWT_SECRET", "fronesis-secret-key")
DB_PATH           = "fronesis.db"

def get_db():
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    try:
        yield conn
    finally:
        conn.close()

def init_db():
    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()
    cur.executescript("""
    CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL, email TEXT UNIQUE NOT NULL, password TEXT NOT NULL,
        grade TEXT DEFAULT 'Grade 10', track TEXT DEFAULT 'ALS Track',
        created_at TEXT DEFAULT (datetime('now'))
    );
    CREATE TABLE IF NOT EXISTS progress (
        id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER,
        subject TEXT NOT NULL, modules_done INTEGER DEFAULT 0,
        total_modules INTEGER DEFAULT 8, avg_score REAL DEFAULT 0,
        UNIQUE(user_id, subject)
    );
    CREATE TABLE IF NOT EXISTS quizzes (
        id INTEGER PRIMARY KEY AUTOINCREMENT, subject TEXT NOT NULL,
        question TEXT NOT NULL, option_a TEXT NOT NULL, option_b TEXT NOT NULL,
        option_c TEXT NOT NULL, option_d TEXT NOT NULL,
        correct_answer INTEGER NOT NULL, module_number INTEGER DEFAULT 1
    );
    CREATE TABLE IF NOT EXISTS quiz_results (
        id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER,
        subject TEXT NOT NULL, score REAL NOT NULL,
        taken_at TEXT DEFAULT (datetime('now'))
    );
    CREATE TABLE IF NOT EXISTS daily_activity (
        id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER,
        activity_date TEXT DEFAULT (date('now')), UNIQUE(user_id, activity_date)
    );
    """)
    cur.execute("SELECT COUNT(*) FROM quizzes")
    if cur.fetchone()[0] == 0:
        quizzes = [
            ("Mathematics","What is 15 x 8?","100","110","120","130",2,1),
            ("Mathematics","What is the square root of 144?","10","11","12","13",2,1),
            ("Mathematics","Solve: 3x + 6 = 21. What is x?","3","4","5","6",2,2),
            ("Mathematics","What is 25% of 200?","25","50","75","100",1,2),
            ("Mathematics","What is the area of a rectangle with length 8 and width 5?","30","35","40","45",2,3),
            ("Mathematics","What is 2 to the power of 5?","16","32","64","128",1,3),
            ("Mathematics","Simplify: 4/8","1/4","1/2","2/3","3/4",1,1),
            ("Mathematics","What is the value of pi approximately?","3.14","3.41","2.14","4.13",0,1),
            ("Mathematics","What is -5 + 12?","5","6","7","8",2,2),
            ("Mathematics","What is the perimeter of a square with side 7?","21","28","35","49",1,3),
            ("Science","What is the chemical symbol for water?","WA","H2O","HO2","W2O",1,1),
            ("Science","How many planets are in our solar system?","7","8","9","10",1,1),
            ("Science","What gas do plants absorb during photosynthesis?","Oxygen","Nitrogen","Carbon Dioxide","Hydrogen",2,2),
            ("Science","What is the powerhouse of the cell?","Nucleus","Ribosome","Mitochondria","Vacuole",2,2),
            ("Science","What force keeps us on the ground?","Magnetism","Friction","Gravity","Tension",2,3),
            ("Science","Which planet is known as the Red Planet?","Venus","Mars","Jupiter","Saturn",1,1),
            ("Science","What is H2O commonly known as?","Salt","Sugar","Water","Acid",2,1),
            ("Science","How many bones are in the adult human body?","196","206","216","226",1,4),
            ("Science","What is the boiling point of water in Celsius?","90","95","100","105",2,1),
            ("Science","What is the speed of light?","3x10^6 m/s","3x10^7 m/s","3x10^8 m/s","3x10^9 m/s",2,3),
            ("English","Which of the following is a noun?","Run","Quickly","Beautiful","School",3,1),
            ("English","What is the plural of child?","Childs","Childen","Children","Childes",2,1),
            ("English","Which sentence is correct?","She go to school.","She goes to school.","She going to school.","She gone to school.",1,2),
            ("English","What does the word benevolent mean?","Cruel","Kind and generous","Angry","Sad",1,3),
            ("English","Identify the verb in: The dog runs fast.","dog","the","runs","fast",2,1),
            ("English","What punctuation ends a question?","Period","Comma","Question mark","Exclamation mark",2,1),
            ("English","What is the past tense of eat?","Eated","Eaten","Ate","Eating",2,2),
            ("English","Which word is an adjective?","Swim","Quickly","Happy","Them",2,1),
            ("English","What is a synonym for happy?","Sad","Angry","Joyful","Tired",2,1),
            ("English","Which is an example of a simile?","The moon is a silver coin.","He is as brave as a lion.","The wind whispered.","Time is money.",1,4),
            ("Araling Panlipunan","What is the capital of the Philippines?","Cebu","Davao","Manila","Quezon City",2,1),
            ("Araling Panlipunan","Who is the national hero of the Philippines?","Andres Bonifacio","Emilio Aguinaldo","Jose Rizal","Apolinario Mabini",2,1),
            ("Araling Panlipunan","What body of water surrounds the Philippines?","Indian Ocean","Pacific Ocean","Atlantic Ocean","Arctic Ocean",1,1),
            ("Araling Panlipunan","What is the currency of the Philippines?","Dollar","Yen","Peso","Ringgit",2,1),
            ("Araling Panlipunan","How many islands does the Philippines have?","Over 5,000","Over 6,000","Over 7,000","Over 8,000",2,2),
            ("Araling Panlipunan","Who wrote Lupang Hinirang?","Jose Palma","Julian Felipe","Emilio Aguinaldo","Leon Guinto",0,3),
            ("Araling Panlipunan","What is the official language of the Philippines?","English only","Spanish","Filipino and English","Cebuano",2,1),
            ("Araling Panlipunan","Which country colonized the Philippines for 333 years?","Portugal","Spain","England","France",1,2),
            ("Araling Panlipunan","What is the largest island in the Philippines?","Visayas","Mindanao","Luzon","Palawan",2,1),
            ("Araling Panlipunan","What year did the Philippines gain independence?","1944","1945","1946","1947",2,2),
        ]
        cur.executemany("INSERT INTO quizzes (subject,question,option_a,option_b,option_c,option_d,correct_answer,module_number) VALUES (?,?,?,?,?,?,?,?)", quizzes)
    conn.commit()
    conn.close()
    print("✅ Database ready: fronesis.db")

init_db()

class RegisterRequest(BaseModel):
    name: str; email: str; password: str
    grade: Optional[str] = "Grade 10"; track: Optional[str] = "ALS Track"

class LoginRequest(BaseModel):
    email: str; password: str

class ChatRequest(BaseModel):
    message: str; subject: Optional[str] = "General"
    conversation_history: Optional[List[dict]] = []

class ProgressUpdate(BaseModel):
    subject: str; module_number: int; score: Optional[float] = None

class QuizSubmit(BaseModel):
    subject: str; quiz_id: int; answers: List[int]

def hash_password(p): return hashlib.sha256(p.encode()).hexdigest()

def create_token(user_id, email):
    return jwt.encode({"user_id": user_id, "email": email,
        "exp": datetime.datetime.utcnow() + datetime.timedelta(days=7)}, JWT_SECRET, algorithm="HS256")

def verify_token(credentials: HTTPAuthorizationCredentials = Depends(security)):
    try:
        return jwt.decode(credentials.credentials, JWT_SECRET, algorithms=["HS256"])
    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Token expired")
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid token")

@app.post("/auth/register")
def register(req: RegisterRequest, db=Depends(get_db)):
    cur = db.cursor()
    cur.execute("SELECT id FROM users WHERE email = ?", (req.email,))
    if cur.fetchone(): raise HTTPException(status_code=400, detail="Email already registered")
    cur.execute("INSERT INTO users (name, email, password, grade, track) VALUES (?, ?, ?, ?, ?)",
                (req.name, req.email, hash_password(req.password), req.grade, req.track))
    user_id = cur.lastrowid
    for s in ["Mathematics", "Science", "English", "Araling Panlipunan"]:
        cur.execute("INSERT OR IGNORE INTO progress (user_id, subject) VALUES (?, ?)", (user_id, s))
    db.commit()
    return {"token": create_token(user_id, req.email),
            "user": {"id": user_id, "name": req.name, "email": req.email, "grade": req.grade, "track": req.track}}

@app.post("/auth/login")
def login(req: LoginRequest, db=Depends(get_db)):
    cur = db.cursor()
    cur.execute("SELECT * FROM users WHERE email = ?", (req.email,))
    user = cur.fetchone()
    if not user or user["password"] != hash_password(req.password):
        raise HTTPException(status_code=401, detail="Invalid email or password")
    return {"token": create_token(user["id"], user["email"]),
            "user": {"id": user["id"], "name": user["name"], "email": user["email"], "grade": user["grade"], "track": user["track"]}}

@app.get("/auth/me")
def get_me(token=Depends(verify_token), db=Depends(get_db)):
    cur = db.cursor()
    cur.execute("SELECT id, name, email, grade, track, created_at FROM users WHERE id = ?", (token["user_id"],))
    user = cur.fetchone()
    if not user: raise HTTPException(status_code=404, detail="User not found")
    return dict(user)

@app.post("/ai/chat")
def chat_with_ai(req: ChatRequest, token=Depends(verify_token)):
    import urllib.request
    import json as json_lib

    system_prompt = f"""You are FRONESIS AI, an educational AI tutor for Filipino students aged 12-24,
    especially those in underserved communities and out-of-school youth in the Philippines.
    Currently helping with: {req.subject}.
    - Explain clearly and simply
    - Use Filipino cultural examples when helpful
    - Be encouraging and patient
    - Support both English and Tagalog questions
    - Keep responses concise"""

    messages = [{"role": "system", "content": system_prompt}]
    for msg in req.conversation_history[-10:]:
        if msg.get("role") in ["user", "assistant"] and msg.get("content"):
            messages.append({"role": msg["role"], "content": msg["content"]})
    messages.append({"role": "user", "content": req.message})

    payload = json_lib.dumps({
        "model": "llama-3.1-8b-instant",
        "messages": messages,
        "max_tokens": 1024,
        "temperature": 0.7
    }).encode("utf-8")

    request = urllib.request.Request(
        "https://api.groq.com/openai/v1/chat/completions",
        data=payload,
        headers={
            "Content-Type": "application/json",
            "Authorization": f"Bearer {GROQ_API_KEY}"
        },
        method="POST"
    )

    try:
        with urllib.request.urlopen(request) as response:
            data = json_lib.loads(response.read().decode("utf-8"))
            text = data["choices"][0]["message"]["content"]
            return {"response": text}
    except urllib.error.HTTPError as e:
        error_body = e.read().decode("utf-8")
        print(f"Groq API Error: {error_body}")
        raise HTTPException(status_code=500, detail=f"Groq error: {error_body}")
    except Exception as e:
        print(f"Unexpected error: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/progress")
def get_progress(token=Depends(verify_token), db=Depends(get_db)):
    cur = db.cursor()
    cur.execute("SELECT * FROM progress WHERE user_id = ?", (token["user_id"],))
    progress = [dict(r) for r in cur.fetchall()]
    cur.execute("SELECT COUNT(*) as streak FROM daily_activity WHERE user_id = ? AND activity_date >= date('now', '-7 days')", (token["user_id"],))
    streak = cur.fetchone()["streak"]
    scores = [p["avg_score"] for p in progress if p["avg_score"] > 0]
    return {"subjects": progress, "total_modules_done": sum(p["modules_done"] for p in progress),
            "overall_avg": round(sum(scores)/len(scores)) if scores else 0, "streak_days": streak}

@app.post("/progress/update")
def update_progress(req: ProgressUpdate, token=Depends(verify_token), db=Depends(get_db)):
    cur = db.cursor()
    cur.execute("UPDATE progress SET modules_done = MAX(modules_done, ?) WHERE user_id = ? AND subject = ?",
                (req.module_number, token["user_id"], req.subject))
    if req.score is not None:
        cur.execute("UPDATE progress SET avg_score = ? WHERE user_id = ? AND subject = ?",
                    (req.score, token["user_id"], req.subject))
    cur.execute("INSERT OR IGNORE INTO daily_activity (user_id) VALUES (?)", (token["user_id"],))
    db.commit()
    return {"message": "Progress updated"}

@app.get("/quiz/{subject}")
def get_quiz(subject: str, token=Depends(verify_token), db=Depends(get_db)):
    cur = db.cursor()
    cur.execute("SELECT * FROM quizzes WHERE subject = ? ORDER BY RANDOM() LIMIT 10", (subject,))
    rows = cur.fetchall()
    if not rows: raise HTTPException(status_code=404, detail=f"No quiz found for {subject}")
    questions = [{k: v for k, v in dict(r).items() if k != "correct_answer"} for r in rows]
    return {"subject": subject, "questions": questions}

@app.post("/quiz/submit")
def submit_quiz(req: QuizSubmit, token=Depends(verify_token), db=Depends(get_db)):
    cur = db.cursor()
    cur.execute("SELECT id, correct_answer FROM quizzes WHERE subject = ? LIMIT ?", (req.subject, len(req.answers)))
    questions = cur.fetchall()
    correct = sum(1 for i, q in enumerate(questions) if i < len(req.answers) and req.answers[i] == q["correct_answer"])
    score = round((correct / len(questions)) * 100) if questions else 0
    cur.execute("INSERT INTO quiz_results (user_id, subject, score) VALUES (?, ?, ?)", (token["user_id"], req.subject, score))
    cur.execute("SELECT AVG(score) as avg FROM quiz_results WHERE user_id = ? AND subject = ?", (token["user_id"], req.subject))
    avg = cur.fetchone()["avg"] or 0
    cur.execute("UPDATE progress SET avg_score = ? WHERE user_id = ? AND subject = ?", (round(avg), token["user_id"], req.subject))
    db.commit()
    return {"score": score, "correct": correct, "total": len(questions), "passed": score >= 75}

@app.get("/")
def root():
    return {"status": "FRONESIS AI Backend is running", "database": "SQLite"}