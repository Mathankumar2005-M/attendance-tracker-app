import requests

BASE_URL = "http://localhost:8000"

# Student register
res1 = requests.post(f"{BASE_URL}/auth/register", json={
    "name": "Mathan Kumar",
    "email": "mathan@college.edu",
    "password": "mathan123",
    "role": "student"
})
print("Student:", res1.json())

# Professor register
res2 = requests.post(f"{BASE_URL}/auth/register", json={
    "name": "Prof Kumar",
    "email": "prof@college.edu",
    "password": "prof123",
    "role": "professor"
})
print("Professor:", res2.json())

# Login test
res3 = requests.post(f"{BASE_URL}/auth/login", json={
    "email": "mathan@college.edu",
    "password": "mathan123"
})
print("Login:", res3.json())