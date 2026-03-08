<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*, java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>QuickMart — Sales Month Wise</title>
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <style>
    body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
    header{padding:18px 24px;background:#111;color:#fff;display:flex;justify-content:space-between;align-items:center}
    main{max-width:1200px;margin:32px auto;padding:0 16px}
    .card{background:#fff;border:1px solid #e8e8ef;border-radius:12px;padding:20px}
    table{width:100%;border-collapse:collapse}
    th,td{border-bottom:1px solid #eee;padding:10px;text-align:left;font-size:14px}
    th{background:#f8f9fa;font-weight:600}
    .btn{background:#111;color:#fff;border:none;padding:10px 16px;border-radius:10px;cursor:pointer;text-decoration:none;display:inline-block}
    .toolbar{display:flex;gap:10px;flex-wrap:wrap}
    .filters{display:flex;gap:10px;flex-wrap:wrap;margin-bottom:16px}
    select,input{padding:8px 10px;border:1px solid #d8d8e0;border-radius:8px}
    h2{margin:0 0 12px}
    .total-row{font-weight:bold;background:#e9ecef}
    .no-data{text-align:center;padding:40px;color:#666}
  </style>
</head>
<body>
<%
  Connection conn = null;
  PreparedStatement pstmt = null;
  ResultSet rs = null;
  Map<String, Object[]> monthWiseSales = new TreeMap<>();
  
  try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/project", "root", "1234");
    
    // Query to get month-wise sales summary from orders table
    String sql = "SELECT DATE_FORMAT(order_date, '%Y-%m') as sale_month, " +
                 "SUM(quantity) as total_quantity, " +
                 "SUM(total_cost) as total_sales " +
                 "FROM orders " +
                 "GROUP BY DATE_FORMAT(order_date, '%Y-%m') " +
                 "ORDER BY sale_month DESC";
    
    pstmt = conn.prepareStatement(sql);
    rs = pstmt.executeQuery();
    
    while(rs.next()) {
      String month = rs.getString("sale_month");
      int totalQty = rs.getInt("total_quantity");
      double totalSales = rs.getDouble("total_sales");
      
      monthWiseSales.put(month, new Object[]{totalQty, totalSales});
    }
    
  } catch(Exception e) {
    e.printStackTrace();
  } finally {
    try {
      if(rs != null) rs.close();
      if(pstmt != null) pstmt.close();
      if(conn != null) conn.close();
    } catch(SQLException se) {
      se.printStackTrace();
    }
  }
%>
  <header>
    <h1>QuickMart</h1>
    <nav class="toolbar">
      <a class="btn" href="admdsb.jsp">Back to Dashboard</a>
    </nav>
  </header>

  <main>
    <div class="card">
      <h2>Sales Month Wise</h2>
      
      <% if(monthWiseSales.isEmpty()) { %>
        <div class="no-data">
          <h3>No sales data available</h3>
          <p>No orders found in the database.</p>
        </div>
      <% } else { %>
        <table aria-label="Sales Month Wise Table">
          <thead>
            <tr>
              <th>Month</th>
              <th>Total Quantity Sold</th>
              <th>Total Sales (₹)</th>
            </tr>
          </thead>
          <tbody>
          <%
            double grandTotalSales = 0;
            int grandTotalQty = 0;
            for(Map.Entry<String, Object[]> entry : monthWiseSales.entrySet()) {
              String month = entry.getKey();
              Object[] values = entry.getValue();
              int totalQty = (Integer)values[0];
              double totalSales = (Double)values[1];
              grandTotalSales += totalSales;
              grandTotalQty += totalQty;
          %>
            <tr>
              <td><%= month %></td>
              <td><%= totalQty %></td>
              <td>₹<%= String.format("%.2f", totalSales) %></td>
            </tr>
          <% 
            } 
          %>
          </tbody>
          <tfoot>
            <tr class="total-row">
              <td><strong>Total</strong></td>
              <td><strong><%= grandTotalQty %></strong></td>
              <td><strong>₹<%= String.format("%.2f", grandTotalSales) %></strong></td>
            </tr>
          </tfoot>
        </table>
      <% } %>
    </div>
  </main>
</body>
</html>
