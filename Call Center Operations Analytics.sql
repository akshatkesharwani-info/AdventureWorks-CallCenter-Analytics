USE AdventureWorksDW2019;
GO


--Q1: Overall Call Centre KPIs

select
SUM(Calls) AS TotalCalls,
SUM(AutomaticResponses) AS AutoResponses,
SUM(Orders) AS TotalOrders,
SUM(IssuesRaised) AS TotalIssues,
ROUND(AVG(CAST(ServiceGrade AS FLOAT)),4) AS AvgServiceGrade,
ROUND(AVG(CAST(AverageTimePerIssue AS FLOAT)),2) AS AvgHandleTimeSec
FROM dbo.FactCallCenter;

--Q2: Performance by Shift


SELECT
Shift,
COUNT(*) AS DaysRecorded,
SUM(Calls) AS TotalCalls,
ROUND(AVG(CAST(Calls AS FLOAT)),1) AS AvgDailyCalls,
SUM(Orders) AS TotalOrders,
ROUND(AVG(CAST(ServiceGrade AS FLOAT)),4) AS AvgServiceGrade
FROM dbo.FactCallCenter
GROUP BY Shift
ORDER BY TotalCalls DESC;

--Q3: Monthly Call Volume Trend

SELECT
d.CalendarYear,
d.MonthNumberOfYear AS Month,
DATENAME(MONTH, d.FullDateAlternateKey) AS MonthName,
SUM(c.Calls) AS TotalCalls,
SUM(c.Orders) AS TotalOrders,
ROUND(AVG(CAST(c.ServiceGrade AS FLOAT)),4) AS AvgServiceGrade
FROM dbo.FactCallCenter c
JOIN dbo.DimDate d ON c.DateKey = d.DateKey
GROUP BY d.CalendarYear, d.MonthNumberOfYear,
DATENAME(MONTH, d.FullDateAlternateKey)
ORDER BY d.CalendarYear, d.MonthNumberOfYear;

--Q4: Operator Productivity (Calls per Operator)


select
Shift,
ROUND(AVG(CAST(TotalOperators AS FLOAT)),1) AS AvgOperators,
ROUND(AVG(CAST(Calls AS FLOAT)),1) AS AvgCalls,
ROUND(AVG(CAST(Calls AS FLOAT))
/ NULLIF(AVG(CAST(TotalOperators AS FLOAT)),0),2) AS CallsPerOperator,
ROUND(AVG(CAST(Orders AS FLOAT))
/ NULLIF(AVG(CAST(Calls AS FLOAT)),0)*100,2) AS OrderConversionPct
FROM dbo.FactCallCenter
GROUP BY Shift
ORDER BY CallsPerOperator DESC;

--Q5: Abandoned Call Rate (AutomaticResponses = abandoned proxy)


SELECT
Shift,
SUM(Calls) AS TotalCalls,
SUM(AutomaticResponses) AS AutoResponses,
ROUND(100.0 * SUM(AutomaticResponses)
/ NULLIF(SUM(Calls), 0), 2) AS AutoResponseRatePct
FROM dbo.FactCallCenter
GROUP BY Shift
ORDER BY AutoResponseRatePct DESC;


--Q6: Day-of-Week Call Volume Heatmap


SELECT
d.DayNumberOfWeek,
DATEPART(WEEKDAY, d.FullDateAlternateKey) AS DayNum,
SUM(c.Calls) AS TotalCalls,
ROUND(AVG(CAST(c.Calls AS FLOAT)),1) AS AvgDailyCalls
FROM dbo.FactCallCenter c
JOIN dbo.DimDate d ON c.DateKey = d.DateKey
GROUP BY d.DayNumberOfWeek, DATEPART(WEEKDAY, d.FullDateAlternateKey)
ORDER BY DayNum;



--Q7: Orders per Call Ratio (Handle Effectiveness)



SELECT
d.CalendarYear,
c.Shift,
SUM(c.Calls) AS Calls,
SUM(c.Orders) AS Orders,
ROUND(100.0 * SUM(c.Orders)
/ NULLIF(SUM(c.Calls),0),2) AS OrderPerCallPct
FROM dbo.FactCallCenter c
JOIN dbo.DimDate d ON c.DateKey = d.DateKey
GROUP BY d.CalendarYear, c.Shift
ORDER BY d.CalendarYear, OrderPerCallPct DESC;

--Q8: Service Grade Trend Over Time (Window Function)



SELECT
d.CalendarYear,
d.MonthNumberOfYear AS Month,
ROUND(AVG(CAST(c.ServiceGrade AS FLOAT)),4) AS MonthlyServiceGrade,
ROUND(AVG(AVG(CAST(c.ServiceGrade AS FLOAT))) OVER (
ORDER BY d.CalendarYear, d.MonthNumberOfYear
ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
),4) AS RollingAvg3Month
FROM dbo.FactCallCenter c
JOIN dbo.DimDate d ON c.DateKey = d.DateKey
GROUP BY d.CalendarYear, d.MonthNumberOfYear
ORDER BY d.CalendarYear, d.MonthNumberOfYear