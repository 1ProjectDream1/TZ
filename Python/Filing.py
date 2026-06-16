import pandas as pd
from sqlalchemy import create_engine, text
from datetime import datetime

sql = create_engine('postgresql://postgres:7753191@localhost:5432/Newland')

try:
    with sql.connect() as conn:
        print('Yes')
except Exception as e:
    print(e)

"""counter_types = pd.DataFrame([
    {'type_': 'Электрический', 'unit': 'кВт⋅ч'},
    {'type_': 'Холодная вода', 'unit': 'м^3'},
    {'type_': 'Горячая вода', 'unit': 'м^3'},
    {'type_': 'Газ', 'unit': 'м^3'}
])"""

"""locations = pd.DataFrame([
    {'full_address': 'г.Минск, ул.Кижеватова, д.10, кв.45'},
    {'full_address': 'г.Минск, ул.Кижеватова, д.10, кв.46'},
    {'full_address': 'г.Минск, ул.Кижеватова, д.10, кв.47'},
    {'full_address': 'г.Минск, ул.Кижеватова, д.10, кв.78'},
    {'full_address': 'г.Минск, ул.Кижеватова, д.15, кв.12'},
    {'full_address': 'г.Минск, ул.Кижеватова, д.10,'}
])"""

"""counter = pd.DataFrame([
    {'serial_number': '02157392', 'create_at': '2020-01-01 10:00:00'},
    {'serial_number': '02157303', 'create_at': '2021-06-15 14:30:00'},
    {'serial_number': '02157455', 'create_at': '2019-03-10 09:00:00'},
    {'serial_number': '02158888', 'create_at': '2022-11-01 16:20:00'},
    {'serial_number': '02999999', 'create_at': '2020-07-20 11:45:00'},
    {'serial_number': '02123123', 'create_at': '2023-01-15 08:00:00'},
    {'serial_number': '03423422', 'create_at': '2018-12-01 12:00:00'},
    {'serial_number': '09802379', 'create_at': '2025-01-01 00:00:00'}
])"""

counter_placing = pd.DataFrame([
    {'counter_id': 1, 'location_id': 1, 'counter_type_id': 1, 
     'date_instal': '2020-01-01', 'date_remove': '01.01.3001', 'opening_reading': 0},
    {'counter_id': 5, 'location_id': 1, 'counter_type_id': 4, 
     'date_instal': '2020-07-20', 'date_remove': '01.01.3001', 'opening_reading': 0},
    {'counter_id': 3, 'location_id': 2, 'counter_type_id': 1, 
     'date_instal': '2019-03-10', 'date_remove': '2023-12-31', 'opening_reading': 100},
    {'counter_id': 8, 'location_id': 2, 'counter_type_id': 1, 
     'date_instal': '2024-01-01', 'date_remove': '01.01.3001', 'opening_reading': 0},
    {'counter_id': 4, 'location_id': 3, 'counter_type_id': 3, 
     'date_instal': '2022-11-01', 'date_remove': '2025-01-14', 'opening_reading': 0},
    {'counter_id': 4, 'location_id': 3, 'counter_type_id': 2, 
     'date_instal': '2025-01-15', 'date_remove': '01.01.3001', 'opening_reading': 500},
    {'counter_id': 2, 'location_id': 4, 'counter_type_id': 1, 
     'date_instal': '2021-06-15', 'date_remove': '01.01.3001', 'opening_reading': 0},
    {'counter_id': 6, 'location_id': 5, 'counter_type_id': 4, 
     'date_instal': '2023-01-15', 'date_remove': '01.01.3001', 'opening_reading': 0},
    {'counter_id': 7, 'location_id': 6, 'counter_type_id': 1, 
     'date_instal': '2018-12-01', 'date_remove': '2024-12-31', 'opening_reading': 100},
])
indications = pd.DataFrame([
    {'counter_id': 1, 'date_': '2025-01-25', 'value_counter': 112},
    {'counter_id': 1, 'date_': '2025-01-31', 'value_counter': 115},
    {'counter_id': 1, 'date_': '2025-02-01', 'value_counter': 115},
    {'counter_id': 1, 'date_': '2025-02-05', 'value_counter': 115},
    {'counter_id': 1, 'date_': '2025-02-10', 'value_counter': 100},
    {'counter_id': 5, 'date_': '2025-01-01', 'value_counter': 500},
    {'counter_id': 5, 'date_': '2025-01-10', 'value_counter': 510},
    {'counter_id': 5, 'date_': '2025-01-20', 'value_counter': 520},
    {'counter_id': 5, 'date_': '2025-01-31', 'value_counter': 535},
    {'counter_id': 4, 'date_': '2025-01-20', 'value_counter': 510}, 
    {'counter_id': 4, 'date_': '2025-01-25', 'value_counter': 525},
    {'counter_id': 4, 'date_': '2025-01-31', 'value_counter': 540},
    {'counter_id': 8, 'date_': '2024-01-15', 'value_counter': 100},
    {'counter_id': 8, 'date_': '2024-02-15', 'value_counter': 150},
    {'counter_id': 8, 'date_': '2025-01-31', 'value_counter': 600},
    {'counter_id': 2, 'date_': '2025-01-01', 'value_counter': 200},
    {'counter_id': 2, 'date_': '2025-01-10', 'value_counter': 250},
    {'counter_id': 2, 'date_': '2025-01-20', 'value_counter': 210},
    {'counter_id': 2, 'date_': '2025-01-31', 'value_counter': 210},
    {'counter_id': 2, 'date_': '2025-02-28', 'value_counter': 230},
    {'counter_id': 7, 'date_': '2021-01-01', 'value_counter': 100},
    {'counter_id': 7, 'date_': '2021-06-01', 'value_counter': 150},
    {'counter_id': 7, 'date_': '2022-01-01', 'value_counter': 200},
    {'counter_id': 7, 'date_': '2022-12-31', 'value_counter': 300},
])
create_partitions_query = """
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
                for values from (%L) to (%L)',
                to_char(d, 'yyyy_mm'), d, d + interval '1 month'
            );
        exception when duplicate_table then
        end;
    end loop;
end;
$$;
"""
with sql.connect() as conn:
    conn.execute(text(create_partitions_query))
    conn.commit()
    #counter_types.to_sql('counter_types', conn, if_exists='append', index=False)
    #locations.to_sql('locations', conn, if_exists='append', index=False)
    #counter.to_sql('counter', conn, if_exists='append', index=False)
    counter_placing.to_sql('counter_placing', conn, if_exists='append', index=False)
    indications.to_sql('indications', conn, if_exists='append', index=False)
    conn.commit()