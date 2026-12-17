create table if not exists cases(id integer primary key,
vendor integer not null check(vendor>=0),
invoice integer not null check(invoice>=0),
ordered integer not null check(ordered>=0),
received integer not null check(received>=0),
billed integer not null check(billed>=0),
unit_price integer not null check(unit_price>=0),
total integer not null check(total>=0));
create table if not exists changes(stamp text, case_id int, action text, payload text);
create trigger if not exists log_insert after insert on cases
begin
  insert into changes values(datetime('now'),new.id,'insert',json_array(new.vendor,new.invoice,new.ordered,new.received,new.billed,new.unit_price,new.total));
end;
create trigger if not exists log_update after update on cases
begin
  insert into changes values(datetime('now'),new.id,'update',json_array(new.vendor,new.invoice,new.ordered,new.received,new.billed,new.unit_price,new.total));
end;
create view if not exists report as
with checks as (select *,count(*) over(partition by vendor,invoice) copies,billed*unit_price expected from cases)
select *,total-expected variance,case when copies>1 then 'Duplicate' when billed>received or received>ordered then 'Quantity hold' when abs(total-expected)*100>expected then 'Price hold' else 'Payable' end status from checks;
