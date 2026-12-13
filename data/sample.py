"""Rebuild the fictional input files. Overwrites the three CSVs in this folder."""
from pathlib import Path
import csv, random
r=random.Random(42)
p=Path(__file__).parent
names="Aanya Aarav Aditi Arjun Diya Dev Ishita Kabir Kavya Krish Meera Naman Nisha Om Priya Rohan Riya Samar Tara Yash".split()
# Deliberately chosen cases for the manual audit.
cases=[
([98,97,96,95,94],98,'A+'),([94,95,96,97,98],74,'A+'),
([90]*5,75,'A+'),([89]*5,80,'A'),([80]*5,85,'A'),
([79]*5,90,'B'),([70]*5,92,'B'),([69]*5,83,'C'),
([60]*5,78,'C'),([59]*5,71,'D'),([50]*5,89,'D'),
([49]*5,82,'E'),([40]*5,75,'E'),([39,99,99,99,99],99,'F'),
(['AB',80,70,90,60],68,'AB'),([0,60,50,70,80],72,'F'),
([82,77,70,81,89],84,'B'),([55,62,78,45,60],76,'C'),
([43,41,42,40,40],74,'E'),([85,84,92,90,99],95,'A+')]
students=[]; marks=[]; attendance=[]
for i in range(60):
    sid=f'S{i+1:03}'
    students.append([sid,names[i%20]+' '+['Sharma','Khan','Verma'][(i//20+i)%3],'ABC'[i//20]])
    if i<20:
        m,a,_=cases[i]
    else:
        a=r.randint(63,100)
        base=r.randint(43,87)
        m=[min(99,base+r.randint(-16,12)) for _ in range(5)]
        if i in (29,55): m[2]='AB'
    marks.append([sid,*m])
    attendance.append([sid,a,100])
for name,head,rows in [('students','ID Name Section',students),('marks','ID Python SQL Maths English Statistics',marks),('attendance','ID Present Held',attendance)]:
    with (p/(name+'.csv')).open('w',newline='') as f:
        w=csv.writer(f);w.writerow(head.split());w.writerows(rows)
