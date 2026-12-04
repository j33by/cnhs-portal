-- Moves 24 student accounts to device IDs 2-25. All or nothing: any problem stops it and changes nothing.
do $$
declare bad text;
begin
  create temp table _m (old_id int primary key, new_id int unique, name text) on commit drop;
  insert into _m values
    (44, 2, 'Jeany Quino'),
    (45, 3, 'Jessabel Ytac'),
    (46, 4, 'Joniel Mata'),
    (47, 5, 'Rica Mae Sepe'),
    (48, 6, 'Jessabel Ytac'),
    (49, 7, 'Aries James Gonzaga'),
    (50, 8, 'Erica Debalucos'),
    (51, 9, 'Jaymart Cuario'),
    (52, 10, 'John lester Jubahib'),
    (53, 11, 'James Brylle Garay'),
    (54, 12, 'Jonavee Cua'),
    (55, 13, 'Jonavee Cua'),
    (56, 14, 'Merry Joy Villorejo'),
    (57, 15, 'Jiah Jane Malbasias'),
    (58, 16, 'Rhea Mae Cruda'),
    (59, 17, 'Gabriel Boni'),
    (60, 18, 'Gian Vincent Roluna'),
    (61, 19, 'Vince Rendal'),
    (62, 20, 'Jessabel Ytac'),
    (64, 21, 'Merry Joy Villorejo'),
    (65, 22, 'Ethel Anora'),
    (66, 23, 'Aubry Mae Batario'),
    (67, 24, 'Mary Rose Cruda'),
    (68, 25, 'Maye Steffany Jariolne');

  select string_agg(m.old_id || ' ' || m.name, ', ') into bad from _m m
   where not exists (select 1 from students s where s.biometric_id = m.old_id
     and lower(trim(left(regexp_replace(trim(translate(s.first_name || ' ' || s.last_name, U&'\00F1\00D1\00E1\00E9\00ED\00F3\00FA\00C1\00C9\00CD\00D3\00DA\0303\0301', 'nNaeiouAEIOU')), '\s+', ' ', 'g'), 24))) = lower(m.name));
  if bad is not null then raise exception 'Database does not match the file for: %', bad; end if;

  select string_agg(biometric_id::text, ', ') into bad from students where biometric_id in (select new_id from _m);
  if bad is not null then raise exception 'These new IDs already belong to a student: %', bad; end if;

  select string_agg(biometric_id::text, ', ') into bad from device_people
   where has_fingerprint and biometric_id in (select old_id from _m union select new_id from _m);
  if bad is not null then raise exception 'These IDs have a fingerprint: %', bad; end if;

  select string_agg(distinct biometric_id::text, ', ') into bad from attendance
   where biometric_id in (select old_id from _m union select new_id from _m);
  if bad is not null then raise exception 'These IDs have attendance punches: %', bad; end if;

  update students s set biometric_id = m.new_id from _m m where s.biometric_id = m.old_id;

  insert into device_people (biometric_id, name, dept_no, has_fingerprint, on_device, ignored)
  select m.new_id, m.name, sec.biometric_dept_no, false, true, false
    from _m m join students s on s.biometric_id = m.new_id left join sections sec on sec.id = s.section_id
  on conflict (biometric_id) do update set name = excluded.name, dept_no = excluded.dept_no, on_device = true, ignored = false;

  update device_people set on_device = false where biometric_id in (select old_id from _m);
end $$;

select biometric_id, first_name, last_name from students where biometric_id between 2 and 25 order by biometric_id;
