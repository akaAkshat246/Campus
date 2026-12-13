-- Run once in an empty project schema using SQL Developer Run Script.
whenever sqlerror exit failure rollback
set define off
create table sp_students (
 sid varchar2(4) primary key, student_name varchar2(70) not null, section_code char(1) not null
);
create table sp_marks (
 sid varchar2(4) primary key references sp_students(sid),
 python_mark varchar2(3) not null, sql_mark varchar2(3) not null,
 maths_mark varchar2(3) not null, english_mark varchar2(3) not null, stats_mark varchar2(3) not null
);
create table sp_attendance (
 sid varchar2(4) primary key references sp_students(sid),
 present_count number(6) not null, held_count number(6) not null,
 check (held_count>0 and present_count between 0 and held_count)
);
create table sp_grades (
 sid varchar2(4) primary key references sp_students(sid),
 score number(5,2) not null, grade varchar2(2) not null
);
create table sp_expected (
 sid varchar2(4) primary key, grade varchar2(2), low_flag number, class_rank number
);
create or replace procedure sp_compute_grades as
  function mark_value(m varchar2) return number is
  begin
    if m='AB' then return 0; end if;
    if not regexp_like(m,'^(100|[0-9]{1,2})$') then
      raise_application_error(-20001,'Invalid mark '||m);
    end if;
    return to_number(m);
  end;
begin
  delete from sp_grades;
  for r in (select * from sp_marks) loop
    declare
      p number := mark_value(r.python_mark);
      s number := mark_value(r.sql_mark);
      m number := mark_value(r.maths_mark);
      e number := mark_value(r.english_mark);
      t number := mark_value(r.stats_mark);
      v number := (p+s+m+e+t)/5;
      g varchar2(2);
    begin
      g := case when 'AB' in (r.python_mark,r.sql_mark,r.maths_mark,r.english_mark,r.stats_mark) then 'AB'
                when least(p,s,m,e,t)<40 then 'F'
                when v>=90 then 'A+' when v>=80 then 'A' when v>=70 then 'B'
                when v>=60 then 'C' when v>=50 then 'D' else 'E' end;
      insert into sp_grades values (r.sid,v,g);
    end;
  end loop;
end;
/
show errors
create or replace view sp_results as
select a.*, case when "Passed"=1 then dense_rank() over
(partition by "Section","Passed" order by "Score" desc) end "RankInClass"
from (
 select s.sid "ID",s.student_name "Name",s.section_code "Section",
 m.python_mark "Python",m.sql_mark "SQL",m.maths_mark "Maths",m.english_mark "English",m.stats_mark "Statistics",
 h.present_count "Present",h.held_count "Held",g.grade "Grade",g.score "Score",
 round(100*h.present_count/h.held_count,4) "Attendance",
 case when 4*h.present_count<3*h.held_count then 1 else 0 end "Low",
 case when g.grade in ('AB','F') then 0 else 1 end "Passed"
 from sp_students s join sp_marks m on m.sid=s.sid
 join sp_attendance h on h.sid=s.sid join sp_grades g on g.sid=s.sid
) a;
@@load.sql
execute sp_compute_grades
@@checks.sql
commit;
