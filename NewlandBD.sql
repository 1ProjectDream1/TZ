create table dual(
	dummy varchar(1) DEFAULT 'X'
);

create sequence counter_type_id_seq start 1 increment 1 
create table counter_types (
    id int default nextval('counter_type_id_seq') primary key, 
    type_ varchar(50) not null,
    unit varchar(20) not null
);
comment on column counter_types.type_ is 'Тип электрический, газовый, холодной, горячей воды'
comment on column counter_types.unit is 'Еденица измерения'

create sequence location_id_seq start 1 increment 1 
CREATE TABLE locations (
    id int default nextval('location_id_seq') primary key,
    full_address varchar(200)
);
comment on column locations.full_address is 'Полный адрес'


create sequence coumter_id_seq start 1 increment 1
create table counter(
	id int default nextval('coumter_id_seq') primary key,
	serial_number varchar(100) unique not null,
	create_at timestamp(6) default now()
)
comment on column counter.serial_number is 'Серийный номер счетчика'
comment on column counter.create_at is 'Дата создания'
create index idx_sr_numb_create_at on counter (serial_number, create_at)

create sequence counter_pla_id_seq start 1 increment 1 
create table counter_placing(
	id int default nextval('counter_pla_id_seq') primary key,
	counter_type_id int not null references counter_types(id),
	location_id int not null references locations(id),
	counter_id int not null references counter(id),
	date_instal date not null check (date_instal <= date_remove),
	date_remove date default '01.01.3001',
	opening_reading numeric(6,3) not null default 0, 
	is_active boolean generated always as (date_remove = '01.01.3001')
)
comment on column counter_placing.date_instal is 'Дата установки'
comment on column counter_placing.date_remove is 'Дата демондажа'
comment on column counter_placing.opening_reading is 'Показхания'
comment on column counter_placing.is_active is '0 - Нет, 1 - Да'
create index idx_counter_date_instal on counter_placing(counter_id, date_instal)


create sequence ndications_id_seq start 1 increment 1
create table indications(
	id int default nextval('ndications_id_seq'),
	counter_id int not null references counter(id),
	date_ date not null,
	value_counter numeric(6,3) not null,
	primary key (id, date_)
)partition by range (date_)
comment on column indications.date_ is 'Дата снфтия показаний'
comment on column indications.value_counter is 'Значение счетчика'
create index idx_indications_date on indications(counter_id, date_ desc)
do $$
declare
    d date;
begin
    for d in select generate_series(
        '2021-01-01'::date,
        '2026-12-31'::date,
        '1 month'
    ) loop
        begin
            execute format('
                create table if not exists indications_%s partition of indications
                for values from (%l) to (%l)',
                to_char(d, 'yyyy_mm'), d, d + interval '1 month'
            );
        exception when duplicate_table then
        end;
    end loop;
end;
$$

create or replace function create_next_partition(date_ date)
returns void as $$
declare 
	strat_d date := date_trunc('month', date_ + interval '1 month') :: date;
	end_d  date := date_trunc('month', date_ + interval '2 month') :: date;
	name_p text := 'indications_' || to_char(strat_d, 'yyyy_mm');
begin 
	execute format(
		'create table if not exists %I partition of indications for values from (%L) to (%L)', name_p, strat_d, end_d
	);
end;
$$ language plpgsql;

create or replace function public.f_counter_report(f_location_id int, f_rep_period date)
	returns table (
		serial_number varchar(100),
		type_ varchar(50),
		value_counter numeric,
		value_counter_end numeric,
		expense numeric,
		opening_reading numeric,
		full_address varchar(200)
	) as $$
declare
	start_d date:= date_trunc('month', f_rep_period)::date;
	end_d date:= (date_trunc('month', f_rep_period) + interval '1 month'):: date;
begin 
	return query
	select res.serial_number,
		   res.type_,
		   res.st_r,
		   res.ed_r,
		   res.ed_r - res.st_r as result,
		   res.opening_reading,
		   res.full_address
		from(
		select c.serial_number,
			   ct.type_,
			   f_last_r(cp.counter_id, cp.date_instal, cp.opening_reading) as st_r,
			   f_last_r(cp.counter_id, cp.date_remove, cp.opening_reading) as ed_r,
			   cp.opening_reading,
			   l.full_address
			from counter_placing as cp
				join counter as c
					on c.id = cp.counter_id
				join locations l
					on l.id = cp.location_id
				join counter_types ct
					on ct.id = cp.counter_type_id
				where cp.location_id = f_location_id
				and cp.date_instal <= end_d
				and cp.date_remove >= start_d)res;
end;
$$ language plpgsql;

create or replace function public.f_last_r(f_counter_id int, f_date date, f_value_counter numeric(6,3) default 0)
	returns numeric(6,3) as $$
declare
	r_value_counter numeric(6,3);
begin 
	select i.value_counter
    		into r_value_counter
    	from indications i
    	where i.counter_id = f_counter_id
      		and i.date_ <= f_date
    	order by i.date_ desc
    	limit 1;
    return coalesce(r_value_counter, f_value_counter);
end;
$$language plpgsql;

select public.f_counter_report(1, '2026-01-06')

create schema arc_public
create table arc_public.arc_counter_pla_id_seq(
	id int not null,
	data_counter text
)

select * from counter_placing

create or replace function arc_public.arc_counter_placing(f_counter_id int)
	returns void as $$
declare
	data_c cursor for 
	select xmlelement(name "ARC", xmlagg(xmlRes)) as b
		from (select xmlelement(name "counter_param", 
				xmlattributes(cp.id as id_counter_p),
					xmlagg(xmlforest(cp.date_instal,
									 cp.date_remove,
									 cp.opening_reading,
									 cp.is_active))) as xmlRes
			from public.counter_placing cp
				where cp.counter_id = f_counter_id
				and cp.date_instal <= now() - interval '3 year'
			group by cp.id);
	cnt int;
begin
/*if data_c is null then 
	return;
end if;*/
for i in data_c loop
	insert into arc_public.arc_counter_pla_id_seq
	values(f_counter_id, i.xmlRes::text);
	select count(*) into cnt from arc_public.arc_counter_pla_id_seq acp where acp.id = f_counter_id;
	if cnt > 0 then 
		delete from public.counter_placing cp where cp.counter_id = f_counter_id;
	end if;
end loop;
end;
$$ language plpgsql;

select xmlelement(name "ARC", xmlagg(xmlRes)) as b
		from (select xmlelement(name "counter_param", 
				xmlattributes(cp.id as id_counter_p),
					xmlagg(xmlforest(cp.date_instal,
									 cp.date_remove,
									 cp.opening_reading,
									 cp.is_active))) as xmlRes
			from public.counter_placing cp
				where cp.date_instal <= now() - interval '3 year'
				and cp.counter_id = 3
			group by cp.id)

select arc_public.arc_counter_placing(7)
select *
from public.counter_placing cp
				where cp.date_instal <= now() - interval '3 year'

select * from arc_public.arc_counter_pla_id_seq

delete from arc_public.arc_counter_pla_id_seq s where s.id = 7


select * from information_schema."tables"
where "tables".table_schema = 'public'

select * from locations
