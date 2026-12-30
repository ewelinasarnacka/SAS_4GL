%macro change_datetime_format(table,variable);
data &table;
set &table;
&variable=datepart(&variable);
format &variable yymmdd10.;
run;
%mend;

/* mock stand-in for baza.claim_request */
data claim_request;
input claim_id request_id pay_date_min :datetime20. confirm_date_min :datetime20. registration_date_cr :datetime20. refuse_date :datetime20. claim_state cover_type :$10. insr_type time_to_confirm LIKWIDACJA_BEZPO_REDNIA s_d;
format pay_date_min confirm_date_min registration_date_cr refuse_date datetime20.;
datalines;
1 1 05JAN2020:10:00:00 03JAN2020:09:00:00 01JAN2020:08:00:00 . 5 MTPL 1001 12 . .
2 1 . 20FEB2020:09:30:00 10FEB2020:08:00:00 . 5 CSC_FULL 1001 8 0 0
3 1 . . 15MAR2020:08:00:00 18MAR2020:12:00:00 10 HOME 3001 20 . 1
4 2 02APR2020:10:00:00 01APR2020:09:00:00 28MAR2020:08:00:00 . 5 PA 2101 15 1 .
;
run;

%change_datetime_format(claim_request,pay_date_min);
%change_datetime_format(claim_request,confirm_date_min);
%change_datetime_format(claim_request,registration_date_cr);
%change_datetime_format(claim_request,refuse_date);

data  claim_request;
set claim_request;
if LIKWIDACJA_BEZPO_REDNIA = . then LIKWIDACJA_BEZPO_REDNIA=0;
if s_d=. then s_d=0;
registration_month = catt(year(registration_date_cr), '/', month(registration_date_cr));
confirm_month = catt(year(confirm_date_min), '/', month(confirm_date_min));
pay_month = catt(year(pay_date_min), '/', month(pay_date_min));
run;

proc sql;
create table claim_request2 as
select cp.*,
case when cp.claim_state=10 then cp.refuse_date else cp.confirm_date_min end as TARGET_TIME format yymmdd10.,
case when cp.cover_type='MTPL' and time_to_confirm<=20 then 1
     when cp.insr_type=3001 and time_to_confirm<=17 then 1
     when cp.cover_type like 'CSC%' and time_to_confirm<=10 then 1
	when  (cp.cover_type='PA_MOTOR' or cp.cover_type='PA') and time_to_confirm<=14 then 1
		else 0 end as IN_TARGET_TIME
  from claim_request cp
order by claim_id, request_id
;quit;

proc print data=claim_request2; run;
