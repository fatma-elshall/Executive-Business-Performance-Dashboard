create view v_Executive_Business_Performance as
select 
--1-orderdetails and dates
   SOD.SalesOrderDetailID as OrderDetailID ,
   SOH.SalesOrderID as OrderID,
   SOH.OrderDate ,
   SOH.DueDate,
   SOH.ShipDate,
   SOH.Status as StatusID,
   case SOH.status
        when 1 then 'In Process'
        when 2 then 'Approved'
        when 3 then 'Backordered'
        when 4 then 'Rejected'
        when 5 then 'Shipped'
        Else 'Canceled'
   End as [Status] , 
   SOH.OnlineOrderFlag, 

   -- 2. Customer & Demographics
    SOH.CustomerID,
    SOH.SalesPersonID,

   --3-tritorry and Regional data
   SOH.TerritoryID ,
   ST.Name as Territory ,
   ST.[Group] as TerritoryGroup,

   --4-shipping and Logistics
   SOH.ShipMethodID ,
   SM.Name as ShipMethod , 

   --5-Product specification 
   P.ProductID,
   P.Name as Product ,
   PC.Name as ProductCategory , 
   PSC.Name AS ProductSubCategory,

   -- 6. Sales Metrics & Line Financials
   SOD.OrderQty,
   SOD.UnitPrice,
   SOD.LineTotal, -- Net revenue per line item after discounts

   -- 7. Prorated Tax & Freight Allocation per Line Item
   SOH.TaxAmt/count(*) over (partition by SOH.SalesOrderID) as LineTaxAmt,
   SOH.Freight/count(*) over (partition by SOH.SalesOrderID) as LineFreight,
    
  -- 8. Advanced Business Intelligence & Profitability Metrics
   -- Cost of Goods Sold (COGS)
   (SOD.OrderQty *P.StandardCost) as TotalProductCost, 

   -- Simulated Operational Expenses (OPEX set at 12% of line total for marketing & administrative overhead)
  ( SOD.LineTotal*0.12) as  OperationalExpenses , 

  -- Row-Level Net Profit Calculation
  (SOD.LineTotal -(( SOH.TaxAmt/count(*) over (partition by SOH.SalesOrderID))  +
                   (SOH.Freight/count(*) over (partition by SOH.SalesOrderID)) +
                   ( SOD.LineTotal*0.12))) as RowNetProfit

from sales.SalesOrderHeader as SOH 
inner join sales.SalesOrderDetail as SOD on SOH.SalesOrderID = SOD.SalesOrderID 
inner join Production.Product as P on  SOD.ProductID =P.ProductID 
inner join Production.ProductSubcategory as PSC on P.ProductSubcategoryID =PSC.ProductSubcategoryID
inner join Production.ProductCategory as PC on PSC.ProductCategoryID =PC.ProductCategoryID
inner join Sales.SalesTerritory as ST on SOH.TerritoryID =ST.TerritoryID
inner join Purchasing .ShipMethod as SM on SOH.ShipMethodID =SM.ShipMethodID;