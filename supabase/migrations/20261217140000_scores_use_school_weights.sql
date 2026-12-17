-- Applied 2026-12-17 to project efgckodcvtzrjiabcktf.
-- The scores screen saves class_score already scaled to the school's CA weight and exam_score out of 100.
-- The old trigger used class_score*0.3 + exam_score*0.7, so saved totals differed from the screen (84.0 -> 63.2).
create or replace function public.compute_score()
returns trigger language plpgsql
set search_path to 'public'
as $function$
declare fs numeric; g text; ew numeric;
begin
  if new.ca_components is not null and new.ca_components <> '{}'::jsonb then
    select exam_weight into ew from grading_config where institution_id = new.institution_id;
    ew := coalesce(ew, 50);
    fs := round((coalesce(new.class_score,0) + coalesce(new.exam_score,0) * ew / 100.0)::numeric, 1);
  else
    fs := round((coalesce(new.class_score,0) * 0.3 + coalesce(new.exam_score,0) * 0.7)::numeric, 1);
  end if;
  new.final_score := fs;
  new.updated_at  := now();
  if    fs >= 80 then g := 'A1';
  elsif fs >= 70 then g := 'B2';
  elsif fs >= 60 then g := 'B3';
  elsif fs >= 55 then g := 'C4';
  elsif fs >= 50 then g := 'C5';
  elsif fs >= 45 then g := 'C6';
  elsif fs >= 40 then g := 'D7';
  elsif fs >= 35 then g := 'E8';
  else                 g := 'F9'; end if;
  new.grade := g;
  return new;
end;
$function$;
-- Then every score entered with CA components was re-saved so it recalculated
-- (GREENWOOD 240 rows, 239 changed; DEMO 5 rows).
