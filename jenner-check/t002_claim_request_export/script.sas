/* mock stand-in for the prepared claim_request table */
data claim_request;
format pay_date_min registration_date_cr confirm_date_min refuse_date target_time yymmdd10.;
input claim_id request_id insr_type cover_type :$10. reserve_obj pay_date_min :yymmdd10. registration_date_cr :yymmdd10. confirm_date_min :yymmdd10. refuse_date :yymmdd10. target_time :yymmdd10.;
datalines;
1 1 1001 MTPL 120.4 2020-01-05 2020-01-01 2020-01-03 . 2020-01-03
2 1 1001 CSC_FULL 0.5 . 2020-02-10 2020-02-20 . 2020-02-20
3 1 3001 HOME 33.0 . 2020-03-15 . 2020-03-18 2020-03-18
4 2 2101 PA 8.9 2020-04-02 2020-03-28 2020-04-01 . 2020-04-01
;
run;

proc sql;
create table claim_request_export as 
select case when cover_type like 'CSC%' then 'CASCO' 
			when insr_type=3001 then 'HOME' 
		else cover_type end as cover_type2, catt(claim_id,'_',request_id) as claim_no,
		case when insr_type=1001 then 'MOTOR'
			 when insr_type =3001 then 'HOME'
			 when insr_type =4001 then 'SME'
			 when insr_type =1201 then 'KOMIS'
			 when insr_type =2101 then 'NNW' end as insr_type_desc,
substr(put(pay_date_min,yymmdd10.),1,10) as pay_date_min,
substr(put(confirm_date_min,yymmdd10.),1,10) as confirm_date_min,
substr(put(registration_date_cr,yymmdd10.),1,10) as registration_date_cr,
substr(put(refuse_date,yymmdd10.),1,10) as refuse_date,
floor(reserve_obj)+1 as reserve_obj_zaokr, 
put(target_time,yymmd.) as targent_month,
substr(put(target_time,yymmdd10.),1,10) as target_time
from claim_request c
;quit;

proc print data=claim_request_export; run;
