# Rollbook | Student Performance & Attendance Dashboard

**Project #12** — An end-to-end Education Analytics & Business Intelligence solution that validates and merges student marks and attendance records in Python, loads them into Oracle Database with PL/SQL automated grading, and surfaces insights through Power BI and an interactive offline dashboard (`Dashboard.html`).

> Open `Dashboard.html` in any browser for the interactive offline dashboard. Select **Section A → Toppers → S002** to see why a tied rank-1 topper still needs attendance follow-up. See `Demo.mp4` for the walkthrough.

## Architecture

```mermaid
flowchart LR
    CSV["Students / Marks / Attendance CSVs"] --> PY["Python Pipeline (run.py)"]
    PY --> OUT["Results, Toppers, Intervention & Quality Reports"]
    PY --> HTML["Offline Dashboard (Dashboard.html)"]
    PY --> ORA["Oracle DDL, Inserts & PL/SQL (oracle/)"]
    ORA --> BI["Power BI 5-Page Report (powerbi/)"]
```

## Quick Start (Python 3.11+)

No third-party packages are required. From the `Campus` directory:

```bash
py run.py
py test_project.py -v
```

On macOS/Linux use `python3` instead of `py`.

- `data/sample.py` regenerates the synthetic 60-student dataset (`students.csv`, `marks.csv`, `attendance.csv`).
- `run.py` validates all three CSVs, joins them by `ID`, computes grades, dense section ranks, attendance categories, and risk levels, and regenerates `Dashboard.html`, `output/` reports, and `oracle/load.sql`.
- `test_project.py` verifies grading rules, tied ranks, attendance alerts, risk classification, 20-student manual audit (`expected.csv`), and invalid-input rejection.

## Data Model

```mermaid
erDiagram
    SP_STUDENTS ||--|| SP_MARKS : takes
    SP_STUDENTS ||--|| SP_ATTENDANCE : attends
    SP_STUDENTS ||--|| SP_GRADES : receives
```

## Grading, Attendance & Risk Rules

- **Score & Grade:** Average of five equally weighted subjects (`Python`, `SQL`, `Maths`, `English`, `Statistics`). `AB` contributes `0` and overrides the grade to `AB`. Any numeric mark below `40` yields `F` unless `AB` applies. Passing grade lower bounds: `A+` ≥ 90, `A` ≥ 80, `B` ≥ 70, `C` ≥ 60, `D` ≥ 50, `E` ≥ 40.
- **Pass Rate:** Passing students divided by total filtered students (including absentees).
- **Attendance Categories:** `Excellent` (90–100%), `Satisfactory` (75–<90%), `Warning` (60–<75%), `Critical` (<60%). Values below `75%` trigger a low-attendance flag without altering the grade.
- **Ranking:** Dense rank per section among passing students only (ties share rank with no gaps).
- **Student Risk Classification:**
  - `Low Risk`: Attendance ≥ 75% and Score ≥ 60% (Passed)
  - `Attendance Risk`: Attendance < 75% and Score ≥ 60% (Passed)
  - `Academic Risk`: Attendance ≥ 75% and (Failed or Score < 60%)
  - `High Risk`: Attendance < 75% and (Failed or Score < 60%)

## Oracle & Power BI

- **Oracle (`oracle/`):** In a fresh schema with table, view, and procedure privileges, open `oracle/setup.sql` in SQL Developer and run as script (`F5`) with `load.sql` and `checks.sql` in the same folder. Run `oracle/analytics.sql` for 17 analytical queries (section performance, subject difficulty, toppers, risk breakdown, attendance correlation).
- **Power BI (`powerbi/`):** Follow `powerbi/Build.md` and `powerbi/Measures.dax` to build the 5-page report from `output/Results.csv` or `SP_RESULTS`.

## Output Reports (`output/`)

- `Results.csv` — Full merged student dataset with grades, ranks, attendance categories, and risk levels
- `Toppers.csv` — Section rank-1 toppers (including tied ranks)
- `LowAttendance.csv` — Students below 75% attendance
- `InterventionList.csv` — Students flagged for Attendance, Academic, or High Risk support
- `GradeCheck.csv` — Automated comparison against the 20 manual audit cases in `expected.csv`
- `DataQualityReport.md` & `Insights.md` — Validation summary and key analytical findings
