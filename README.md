# Rollbook | Student Performance & Attendance Dashboard

Rollbook helps a class adviser identify students who need attendance follow-up, spot missed exams, and recognise tied section toppers. Open `Dashboard.html` in any browser for the interactive offline dashboard (select **Section A → Toppers → S002** to see a top scorer who still needs attendance follow-up).

## Rebuild & Run Tests (Python 3.11+)

No third-party packages are required. From the `Campus` directory:

```bash
py run.py
py test_project.py
```

On macOS/Linux use `python3` instead of `py`.

- `data/sample.py` regenerates the synthetic dataset (`students.csv`, `marks.csv`, `attendance.csv`).
- `run.py` validates all three CSVs, joins them by `ID`, and regenerates `Dashboard.html`, `output/` reports, and `oracle/load.sql`. Invalid input halts execution before writing outputs.
- `test_project.py` verifies grading rules, dense section rankings, attendance flags, and invalid-input rejection against `expected.csv`.

## Data Model

```mermaid
erDiagram
    SP_STUDENTS ||--|| SP_MARKS : takes
    SP_STUDENTS ||--|| SP_ATTENDANCE : attends
    SP_STUDENTS ||--|| SP_GRADES : receives
```

Each CSV contains one row per student keyed by `ID` (`S` followed by three digits), with single uppercase `Section` letters and integer marks (or `AB` for confirmed absence).

## Grading & Attendance Rules

- **Score & Grade:** Average of five equally weighted subjects. `AB` contributes `0` and overrides the grade to `AB`. Any numeric mark below `40` yields `F` unless `AB` applies. Passing grade lower bounds: `A+` ≥ 90, `A` ≥ 80, `B` ≥ 70, `C` ≥ 60, `D` ≥ 50, `E` ≥ 40.
- **Pass Rate:** Passing students divided by total filtered students (including absentees).
- **Attendance Alert:** `100 × present / held`. Values below `75%` trigger a low-attendance flag without altering the grade.
- **Ranking:** Dense rank per section among passing students only (ties share rank with no gaps).

## Oracle & Power BI

- **Oracle:** In a fresh schema with table, view, and procedure privileges, open `oracle/setup.sql` in SQL Developer and run as script (`F5`) with `load.sql` and `checks.sql` in the same folder. The final comparison query in `checks.sql` should return zero rows.
- **Power BI:** Follow `powerbi/Build.md` and `powerbi/Measures.dax` to build the report from `output/Results.csv` or `SP_RESULTS`.
