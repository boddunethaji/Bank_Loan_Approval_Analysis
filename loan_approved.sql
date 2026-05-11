create database project1;
use project1;
select * from loan_approved_clean;	

-- SECTION 1 — Basic SQL Queries
-- 1.view first 10 records from the table
select * from loan_approved_clean limit 10;

-- 2.count the total number of loan applications
select count(Loan_ID) as Total_Loan_Applications from loan_approved_clean;

-- 3.list all unique property areas
select distinct(Property_Area) as Unique_Property_Areas from loan_approved_clean;

-- 4.show all applicants who are self-employed and have an income above 5000
select * from loan_approved_clean where Self_Employed = "Yes" and ApplicantIncome > 5000;

-- 5.find the total number of approved loans
select count(*) from loan_approved_clean where Loan_Status = "Y";

-- SECTION 2 — Aggregation & Grouping
-- 6.find the average loan amount by the education level
select Education, round(avg(LoanAmount),2) from loan_approved_clean group by Education;

-- 7.find the average total income (Applicant + Coapplicant) by the martial Status
select 
	Married, round(avg(ApplicantIncome + CoapplicantIncome),2) as Avg_Total_Income 
from loan_approved_clean group by Married;

-- 8. show average loan amount by credit history
select Credit_History, round(avg(LoanAmount),2) as Avg_Loan_Amount from loan_approved_clean group by Credit_History;

-- 9. find the total applications and approval rate by gender
select Gender,count(*) as Total_Applications, 
sum(case when Loan_Status = "Y" then 1 else 0 end) as Approvals,
round(sum(case when Loan_Status = "Y" then 1 else 0 end) * 100 / count(*),2) as Approval_Rate
from loan_approved_clean group by Gender;

-- 10. show approval rate by property area
select Property_Area, count(*) as Total_Applications,
sum(case when Loan_Status = "Y" then 1 else 0 end) as Approvals,
round(sum(case when Loan_Status = "Y" then 1 else 0 end) * 100 / count(*),2) as Approval_Rate from loan_approved_clean
group by Property_Area;

-- SECTION 3 — Filtering & Conditions
-- 11. Show applicants who are graduates, not self-employed, and have loan amount greater than 150
select * from loan_approved_clean where Education = "Graduate" and Self_Employed <> "Yes" and LoanAmount > 150;

-- 12. Display approved loans from urban area with good credit history.
select * from loan_approved_clean where Property_Area = "Urban" and Credit_History = "1";

-- 13. List top 5 applicants with highest total income.
select * , ApplicantIncome + CoapplicantIncome as Total_Income from loan_approved_clean order by Total_Income desc limit 5;

-- SECTION 4 — Derived Columns & CASE WHEN
-- 14. Create derived columns for total income for each applicant.
select * , ApplicantIncome + CoapplicantIncome as Total_Income from loan_approved_clean;

-- 15. Classify applicants into income groups (Low, Medium, High) based on applicant income.
select 
*,
ApplicantIncome + CoapplicantIncome as Total_Income,
case 
	when ApplicantIncome + CoapplicantIncome > 6000 then 'High Income'
	when ApplicantIncome + CoapplicantIncome between 3000 and 6000 then 'Medium Income'
    else 'Low Income'
end as Income_Groups from loan_approved_clean;

-- 16. Find average loan amount for each income group.
select 
	case 
		when ApplicantIncome + CoapplicantIncome > 6000 then 'High Income'
		when ApplicantIncome + CoapplicantIncome between 3000 and 6000 then 'Medium Income'
		else 'Low Income' end as Income_Group, 
        round(avg(LoanAmount),2) as Avg_Loan_Amount 
from loan_approved_clean group by Income_Group;

-- SECTION 5 — Subqueries & Nested Analysis
-- 17. Find applicants whose loan amount is greater than the overall average loan amount.
select * from loan_approved_clean where LoanAmount > (select avg(LoanAmount) from loan_approved_clean);

-- 18. Identify the property area with the highest average total income.
select Property_Area from loan_approved_clean where ApplicantIncome + CoapplicantIncome > (select avg(ApplicantIncome + CoapplicantIncome) from loan_approved_clean) 
order by ApplicantIncome + CoapplicantIncome desc limit 1;
-- or
Select Property_Area, round(avg(coapplicantincome+applicantincome),2)  from loan_approved_clean group by property_area order by avg(coapplicantincome+applicantincome) desc limit 1;

-- 19. List all applicants whose income is above the average income of their education category.
select * from loan_approved_clean where ApplicantIncome > (select avg(ApplicantIncome) from loan_approved_clean);

-- SECTION 6 — Window Functions
-- 20. Rank applicants based on total income (highest income rank = 1).
select *, 
	ApplicantIncome + CoapplicantIncome as Total_Income,
    rank() over(order by ApplicantIncome + CoapplicantIncome desc) as Rank_number from loan_approved_clean;

-- 21. Show average loan amount per property area using a window function.
select *, round(avg(LoanAmount) over(partition by Property_Area),2) as Avg_Loan_Amount from loan_approved_clean;
-- or
select distinct(Property_Area), round(avg(LoanAmount) over(partition by Property_Area),2) as Avg_Loan_Amount from loan_approved_clean;

-- 22. Calculate approval rate by education using grouping or window function.
select Education,count(*) as Total_Applications, 
sum(case when Loan_Status = "Y" then 1 else 0 end) as Approvals,
round(sum(case when Loan_Status = "Y" then 1 else 0 end) * 100 / count(*),2) as Approval_Rate
from loan_approved_clean group by Education;
-- or
select Education,count(*) over(partition by Education) as Total_Applications, 
sum(case when Loan_Status = "Y" then 1 else 0 end) as Approvals,
round(sum(case when Loan_Status = "Y" then 1 else 0 end) * 100 / count(*),2) as Approval_Rate
from loan_approved_clean group by Education;

-- SECTION 7 — Business Insights & Combined Analysis
-- 23. Compare approval rate by credit history and education level to find which combination performs best.
select Credit_History,Education, count(*) as Total_Applications,
sum(case when Loan_Status = "Y" then 1 else 0 end) as Approvals,
round(sum(case when Loan_Status = "Y" then 1 else 0 end) * 100 / count(*),2) as Approval_Rate
from loan_approved_clean group by Education,Credit_History order by Approval_Rate desc;

-- 24. Find the combination of property area and education with the highest approval rate.
select Property_Area, Education, count(*) as Total_Applications,
sum(case when Loan_Status = "Y" then 1 else 0 end) as Approvals,
round(sum(case when Loan_Status = "Y" then 1 else 0 end) * 100 / count(*),2) as Approval_Rate
from loan_approved_clean group by Property_Area,Education order by Approval_Rate desc;

-- 25. Compare approval rate for self-employed vs non-self-employed applicants by credit history.
select Self_Employed, Credit_History, count(*) as Total_Applications,
sum(case when Loan_Status = "Y" then 1 else 0 end) as Approvals,
round(sum(case when Loan_Status = "Y" then 1 else 0 end) * 100 / count(*),2) as Approval_Rate
from loan_approved_clean group by Self_Employed, Credit_History order by Approval_Rate desc;
