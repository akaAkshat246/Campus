select "Section", count(*) students, round(100*avg("Passed"),2) pass_pct, sum("Low") low_count
from sp_results group by "Section" order by 1;
select * from sp_results where "RankInClass"=1 order by "Section","ID";
select * from sp_results where "Low"=1 order by "Attendance";
-- Expected zero rows for the Python comparison.
select r."ID",e.sid,r."Grade",e.grade from sp_results r full outer join sp_expected e on e.sid=r."ID"
where r."ID" is null or e.sid is null or e.grade<>r."Grade" or e.low_flag<>r."Low"
or e.class_rank<>nvl(r."RankInClass",0);
