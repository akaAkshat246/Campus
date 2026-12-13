# Data Quality Report

| Check | Records Checked | Issues Found | Action Taken |
| :--- | :---: | :---: | :--- |
| Unique Student IDs (`S001`–`S060`) | 60 | 0 | Verified 1:1 key match across all 3 CSVs |
| Missing / Blank Marks | 300 | 0 | Halts pipeline if any blank is found |
| Out-of-Range Marks (`<0` or `>100`) | 300 | 0 | Halts pipeline on invalid mark |
| Confirmed Exam Absences (`AB`) | 300 | 3 | Flagged as `AB` (score contribution `0`) |
| Attendance Bounds (`0 <= Present <= Held`) | 60 | 0 | Halts pipeline on invalid counts |
| Manual Audit (`expected.csv`) | 20 | 0 | 20/20 matched (100% accuracy) |
