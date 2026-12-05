\set ON_ERROR_STOP on
CREATE SUBSCRIPTION tm_sub_otros CONNECTION :'origen_conn' PUBLICATION tm_tesis_otros WITH (copy_data=true, create_slot=true, enabled=true, synchronous_commit=off);
