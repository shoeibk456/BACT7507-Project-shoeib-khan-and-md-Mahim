# BACT7507-Project-shoeib-khan-and-md-Mahim
# ASSESSMENT_02

# LibConnect
 
**A simple, secure library management system for students and librarians.**
 
![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-backend-000000?logo=flask&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-database-4479A1?logo=mysql&logoColor=white)
![Chart.js](https://img.shields.io/badge/Chart.js-dashboard-FF6384?logo=chartdotjs&logoColor=white)
![Tests](https://img.shields.io/badge/tests-6%20of%206%20passing-brightgreen)
![License](https://img.shields.io/badge/license-MIT-blue)
 
BACT7507 Assessment 2, built by **The Binary Duo**: Shoeib Khan (20260166) and Md Abtahi Shahriar Mahim (20251583).
 
## What is LibConnect?
 
LibConnect replaces paper records and spreadsheets in a small library. **Students** search the catalogue, borrow and return books themselves, see their due dates and search for eBooks. The **librarian (admin)** manages books, students and categories, sees every borrow record and watches a live dashboard.
 
## Features
 
- 🔐 **Login with roles:** admin and student accounts, hashed passwords, pages protected by role
- 📚 **Book management:** add, edit, delete and search books, with cover image upload
- 🎓 **Student management:** add, edit and delete student accounts
- 🔄 **Borrow and return:** 14-day loans, overdue marking, available copies update automatically
- 🌐 **eBook search:** search millions of titles with the Google Books API
- 📊 **Dashboard and categories:** live Chart.js charts, category pages and filterable borrow records
 
## Built with
 
Python, Flask, MySQL, HTML, CSS, JavaScript, Chart.js, requests, Werkzeug
 
## Getting started
 
You need Python 3.10 or newer, MySQL Server and MySQL Workbench.
 
```bash
git clone https://github.com/shoeibk456/BACT7507-Project-shoeib-khan-and-md-Mahim.git
cd BACT7507-Project-shoeib-khan-and-md-Mahim
 
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```
 
**Create the database.** In MySQL Workbench choose *File > Open SQL Script*, open `database/libconnect_schema.sql` and click the lightning bolt. It creates `libconnect_db` with 24 books, 7 accounts and 10 loans. Run it again any time to reset.
 
**Add your secrets (if needed).** If your MySQL root user has a password, create a file called `secret_keys.py` next to `app.py`:
 
```python
DB_PASSWORD = "your-mysql-password"
GOOGLE_API_KEY = "your-google-books-key"   # optional
```
 
This file is ignored by Git. Never commit it.
 
**Run the app.**
 
```bash
python app.py
```
 
Then open http://127.0.0.1:5000
 
## Demo accounts
 
| Role | Email | Student ID | Password |
|---|---|---|---|
| Admin | admin@libconnect.com | – | `admin123` |
| Student | ali.khan@email.com | STU001 | `student123` |
| Student | sara.ahmed@email.com | STU002 | `student123` |
| Student | usman.raza@email.com | STU003 | `student123` |
| Student | priya.patel@email.com | STU004 | `student123` |
| Student | hana.takahashi@email.com | STU006 | `student123` |
| Student (inactive) | john.doe@email.com | STU005 | `student123` (cannot log in) |
 
You can log in with the email or the Student ID.
 
## Tests
 
With MySQL running:
 
```bash
python tests/run_tests.py
```
 
Six short tests check admin login, wrong password, page protection, role protection, borrowing and returning. Each prints PASS or FAIL, and the test data is left as it was.
 
## Security
 
- Passwords are hashed with Werkzeug (pbkdf2:sha256), never stored as plain text
- All SQL uses parameterised queries (`%s`), so user input cannot change a query
- Wrong email and wrong password give the same message
- Every page is protected by a `login_required` decorator that checks the role
- Borrowing uses a database transaction with a row lock, so two students cannot take the last copy
- Secrets (database password, API key) live in `secret_keys.py`, which Git ignores
 
## Project structure
 
```
app.py                 routes and logic
database.py            MySQL connection helpers
database/              schema and sample data (SQL)
templates/             HTML pages (Jinja)
static/                CSS, JavaScript, images
tests/run_tests.py     automated tests
progress_evidence/     development evidence
requirements.txt       Python packages
```
 
## Known limitations
 
No CSRF protection yet, a fixed 14-day loan period, no pagination, no fines or reservations, and the eBook search needs internet and is limited by Google's daily quota. Future ideas: CSRF tokens, reservations, due-date reminders and QR codes.
 
## Team
 
| Name | Student ID | Main work |
|---|---|---|
| Shoeib Khan | 20260166 | Flask backend, borrow and return, eBook search, student and loan admin pages, testing, GitHub |
| Md Abtahi Shahriar Mahim | 20251583 | Database schema, HTML and CSS, admin dashboard, books and categories pages |
 
 
## Licence
 
Released under the [MIT Licence](LICENSE).