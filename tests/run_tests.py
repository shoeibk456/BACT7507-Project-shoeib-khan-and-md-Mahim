import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from app import app
from database import fetch_one

app.config["TESTING"] = True
results = []                       # a list of True / False answers


def show(name, passed):
    """Print one result and remember it."""
    results.append(passed)
    print(name, "->", "PASS" if passed else "FAIL")


print("LibConnect tests")
print("=" * 50)

# ---- Test 1: admin logs in with the right password ----
browser = app.test_client()        # a pretend browser
r = browser.post("/", data={"identifier": "admin@libconnect.com", "password": "admin123"})
show("Test 1  Admin login goes to the admin dashboard",
     r.status_code == 302 and "/admin/home" in r.headers["Location"])

# ---- Test 2: wrong password shows an error ----
r = app.test_client().post("/", data={"identifier": "admin@libconnect.com", "password": "wrong"})
show("Test 2  Wrong password shows an error message",
     "Invalid email or password." in r.get_data(as_text=True))

# ---- Test 3: admin page without logging in ----
r = app.test_client().get("/admin/home")
show("Test 3  Admin page is blocked when not logged in", r.status_code == 302)

# ---- Test 4: a student cannot open an admin page ----
student = app.test_client()
student.post("/", data={"identifier": "ali.khan@email.com", "password": "student123"})
r = student.get("/admin/home")
show("Test 4  A student is blocked from the admin page",
     r.status_code == 302 and "/student/home" in r.headers["Location"])

# ---- Test 5: student borrows a book (book 1) ----
before = fetch_one("SELECT available_copies FROM book_catalog WHERE catalog_id = 1")["available_copies"]
r = student.post("/student/borrow/1", follow_redirects=True)
after = fetch_one("SELECT available_copies FROM book_catalog WHERE catalog_id = 1")["available_copies"]
show("Test 5  Borrowing a book works and copies go down by 1",
     "You borrowed" in r.get_data(as_text=True) and after == before - 1)

# ---- Test 6: student returns the same book ----
loan = fetch_one("SELECT loan_id FROM loan_records WHERE account_id = 2 AND catalog_id = 1 AND loan_status != 'Returned'")
r = student.post(f"/student/return/{loan['loan_id']}", follow_redirects=True)
back = fetch_one("SELECT available_copies FROM book_catalog WHERE catalog_id = 1")["available_copies"]
show("Test 6  Returning a book works and copies go back up by 1",
     "Book returned successfully" in r.get_data(as_text=True) and back == before)

# ---- summary ----
print("=" * 50)
print("RESULT:", sum(results), "of", len(results), "tests passed")
