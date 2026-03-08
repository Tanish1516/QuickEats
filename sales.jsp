<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>QuickMart — All Orders</title>
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <style>
    body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
    header{padding:18px 24px;background:#111;color:#fff;display:flex;justify-content:space-between;align-items:center}
    main{max-width:1200px;margin:32px auto;padding:0 16px}
    .card{background:#fff;border:1px solid #e8e8ef;border-radius:12px;padding:20px}
    table{width:100%;border-collapse:collapse}
    th,td{border-bottom:1px solid #eee;padding:10px;text-align:left;font-size:14px}
    .btn{background:#111;color:#fff;border:none;padding:10px 16px;border-radius:10px;cursor:pointer;text-decoration:none}
    .toolbar{display:flex;gap:10px;flex-wrap:wrap}
    .filters{display:flex;gap:10px;flex-wrap:wrap;margin-bottom:16px}
    select,input{padding:8px 10px;border:1px solid #d8d8e0;border-radius:8px}
    h2{margin:0 0 12px}
    .error{padding:12px;margin:16px 0;border-radius:8px;background:#f8d7da;color:#721c24;border:1px solid #f5c6cb;}
    .no-data{text-align:center;padding:40px;color:#666;}
  </style>
</head>
<body>
  <%@page import="java.sql.*,java.io.*"%>
  <%
  String id = (String)session.getAttribute("id");
  String errorMsg = "";
  ResultSet rs = null;
  Connection con = null;
  PreparedStatement st = null;
  
  if(id!=null){
    try{
      Class.forName("com.mysql.cj.jdbc.Driver");
      con=DriverManager.getConnection("jdbc:mysql://localhost:3306/project","root","1234");
      st=con.prepareStatement("SELECT order_id, customer.first_name, product_name product, quantity, delivery_address address, contact_number contact, total_cost cost FROM orders INNER JOIN customer ON orders.customer_id = customer.customer_id WHERE customer.first_name IS NOT NULL order by order_id");
      rs=st.executeQuery();
    %>
  <header>
    <h1>QuickMart</h1>
    <nav class="toolbar">
      <a class="btn" href="admdsb.jsp">Back to Dashboard</a>
    </nav>
  </header>

  <main>
    <div class="card">
      <h2>All Orders</h2>
      <div class="filters" aria-label="Order views">
        <a class="btn" href="category.jsp">View Category Wise Orders</a>
        <a class="btn" href="date.jsp">View Date Wise Orders</a>
        <a class="btn" href="month.jsp">View Month Wise Orders</a>
        <a class="btn" href="year.jsp">View Year Wise Orders</a>
      </div>

      <table aria-label="Sales table">
        <thead>
          <tr>
            <th>Order Id</th>
            <th>Customer Name</th>
            <th>Product</th>
            <th>Quantity</th>
            <th>Address</th>
            <th>Contact</th>
            <th>Cost</th>
          </tr>
        </thead>
        <tbody>
          <% while(rs.next()){%>
          <tr>
            <td><%=rs.getInt("order_id")%></td>
            <td><%=rs.getString("customer.first_name")%></td>
            <td><%=rs.getString("product")%></td>
            <td><%=rs.getInt("quantity")%></td>
            <td><%=rs.getString("address")%></td>
            <td><%=rs.getString("contact")%></td>
            <td>₹<%=rs.getDouble("cost")%></td>
          </tr>
          <% } %>
          <% if(rs!=null && !rs.next()) { %>
          <tr><td colspan="7" class="no-data">No orders found</td></tr>
          <% } %>
        </tbody>
      </table>
    </div>
  </main>
  <% 
    } catch(Exception e){
      errorMsg="Database error: "+e.getMessage();
    }
  }
  %>
  
  <% if(!errorMsg.isEmpty()) { %>
    <div style="max-width:1200px;margin:32px auto;padding:0 16px;">
      <div class="card">
        <div class="error"><%=errorMsg%></div>
      </div>
    </div>
  <% } %>
  
  <% if(id==null) { %>
    <div style="max-width:1200px;margin:32px auto;padding:0 16px;">
      <div class="card">
        <div class="no-data">Please <a href="login.jsp">login</a> to view orders.</div>
      </div>
    </div>
  <% } %>
  
</body>
</html>
