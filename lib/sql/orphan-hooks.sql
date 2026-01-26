pragma foreign_keys = on;

select 
p.name,
count(r.id) as repo_count
from projects p
left join repos r on r.project_id = p.id
group by p.name
order by repo_count desc
