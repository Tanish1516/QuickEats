<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*, java.util.*" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>QuickMart — Order Summary</title>
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <style>
    body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
    header {
      padding: 18px 24px; background: #111; color: #fff;
      display: flex; justify-content: space-between; align-items: center;
    }
    main {
      max-width: 1000px; margin: 32px auto; padding: 0 16px;
    }
    .card {
      background: #fff; border: 1px solid #e8e8ef; border-radius: 12px;
      padding: 20px;
    }
    table {
      width: 100%; border-collapse: collapse;
    }
    th, td {
      border-bottom: 1px solid #eee; padding: 12px; text-align: left;
    }
    th {
      background-color: #f8f9fa; font-weight: bold;
    }
    .btn {
      background: #111; color: #fff; border: none;
      padding: 12px 20px; border-radius: 10px; cursor: pointer;
      text-decoration: none; display: inline-block; font-size: 14px;
    }
    .btn:hover {
      background: #333;
    }
    .btn.secondary {
      background: #6c757d;
    }
    .btn.secondary:hover {
      background: #545b62;
    }
    .btn-success {
      background: #28a745;
    }
    .btn-success:hover {
      background: #218838;
    }
    .toolbar {
      display: flex; gap: 10px; flex-wrap: wrap;
    }
    .success-message {
      background: #d4edda; color: #155724; padding: 16px;
      border: 1px solid #c3e6cb; border-radius: 8px; margin-bottom: 24px;
      text-align: center;
    }
    .error {
      background: #f8d7da; color: #721c24; padding: 12px;
      border: 1px solid #f5c6cb; border-radius: 8px; margin: 12px 0;
    }
    .customer-info {
      background: #f8f9fa; padding: 16px; border-radius: 8px; margin-bottom: 24px;
    }
    .total-row {
      background: #e9ecef; font-weight: bold; font-size: 18px;
    }
    .current-order {
      background: #fff3cd; color: #856404; padding: 12px;
      border: 1px solid #ffeaa7; border-radius: 8px; margin-bottom: 20px;
      font-weight: bold;
    }
  </style>
</head>
<body>
<%
  String userId = (String)session.getAttribute("id");
  if(userId == null) {
    response.sendRedirect("login.jsp");
    return;
  }

  // Handle logout
  String logout = request.getParameter("logout");
  if(logout != null) {
    session.invalidate();
    response.sendRedirect("login.jsp");
    return;
  }

  // Get current order details from session (set by Cart.jsp checkout)
  Double orderTotal = (Double)session.getAttribute("orderTotal");
  Integer orderCustomerId = (Integer)session.getAttribute("orderCustomerId");
  boolean isFreshCheckout = request.getParameter("success") != null;
  
  // Clear session attributes after displaying
  session.removeAttribute("orderTotal");
  session.removeAttribute("orderCustomerId");

  Connection conn = null;
  PreparedStatement pstmt = null;
  ResultSet rs = null;
  List<Map<String, Object>> currentOrderItems = new ArrayList<>();
  String customerName = "";
  String deliveryAddress = "";
  String contactNumber = "";
  double grandTotal = 0;
  Integer currentOrderId = null;
  
  try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/project", "root", "1234");
    
    // Get customer details
    pstmt = conn.prepareStatement(
      "SELECT CONCAT(first_name, ' ', COALESCE(middle_name, ''), ' ', last_name) as customer_name, " +
      "residential_address as delivery_address, mobile_number, customer_id " +
      "FROM customer WHERE login_id = ?"
    );
    pstmt.setString(1, userId);
    rs = pstmt.executeQuery();
    int customerId = 0;
    if(rs.next()) {
      customerName = rs.getString("customer_name");
      deliveryAddress = rs.getString("delivery_address");
      contactNumber = rs.getString("mobile_number");
      customerId = rs.getInt("customer_id");
    }
    rs.close(); pstmt.close();
    
    // **DISPLAY ONLY MOST RECENT ORDER** - Get the latest order only
    pstmt = conn.prepareStatement(
      "SELECT order_id, product_name, quantity, total_cost, order_date " +
      "FROM orders WHERE customer_id = ? " +
      "ORDER BY order_date DESC LIMIT 1"
    );
    pstmt.setInt(1, customerId);
    rs = pstmt.executeQuery();
    
    if(rs.next()) {
      currentOrderId = rs.getInt("order_id");
      do {
        Map<String, Object> item = new HashMap<>();
        item.put("orderId", rs.getInt("order_id"));
        item.put("productName", rs.getString("product_name"));
        item.put("quantity", rs.getInt("quantity"));
        item.put("totalCost", rs.getDouble("total_cost"));
        item.put("orderDate", rs.getTimestamp("order_date"));
        currentOrderItems.add(item);
        grandTotal += rs.getDouble("total_cost");
      } while(rs.next());
    }
    
  } catch(Exception e) {
%>
  <div class="error">Error loading order summary: <%= e.getMessage() %></div>
<%
  } finally {
    if(rs != null) try { rs.close(); } catch(Exception e) {}
    if(pstmt != null) try { pstmt.close(); } catch(Exception e) {}
    if(conn != null) try { conn.close(); } catch(Exception e) {}
  }
%>

  <header>
    <h1>QuickMart</h1>
    <nav class="toolbar">
      <a class="btn" href="Shop.jsp">Continue Shopping</a>
      <form action="<%= request.getRequestURI() %>" method="post" style="display:inline;">
        <input type="hidden" name="logout" value="1">
        <input type="submit" class="btn secondary" value="Logout">
      </form>
    </nav>
  </header>

  <main>
    <div class="card">
      <h2>Order Summary</h2>
      
<%
      if(currentOrderItems.isEmpty()) {
%>
      <div style="text-align:center; padding:40px; color:#666;">
        <h3>No orders found</h3>
        <a href="Shop.jsp" class="btn btn-success">Start Shopping</a>
      </div>
<%
      } else {
%>
      <% if(isFreshCheckout) { %>
      <div class="success-message">
        <strong>✅ Order placed successfully!</strong><br>
        Thank you for your purchase, <%= customerName %>!<br>
        <strong>Order ID: #<%= currentOrderId %></strong>
      </div>
      <% } %>
      
      <div class="current-order">
        <strong>Current Order #<%= currentOrderId %> </strong> 
        <span style="float:right; font-size:12px; color:#666;">
          Placed: <%= new java.text.SimpleDateFormat("MMM dd, yyyy HH:mm").format(currentOrderItems.get(0).get("orderDate")) %>
        </span>
      </div>
      
      <div class="customer-info">
        <h4><strong>Customer Details:</strong></h4>
        <p><strong>Name:</strong> <%= customerName %></p>
        <p><strong>Contact:</strong> <%= contactNumber %></p>
        <p><strong>Delivery Address:</strong> <%= deliveryAddress != null ? deliveryAddress : "Not specified" %></p>
      </div>
      
      <table aria-label="Current Order Summary">
        <thead>
          <tr>
            <th>Product Name</th>
            <th>Quantity</th>
            <th>Unit Price (₹)</th>
            <th>Total Cost (₹)</th>
          </tr>
        </thead>
        <tbody>
<%
        for(Map<String, Object> item : currentOrderItems) {
          double unitPrice = ((Double)item.get("totalCost")) / ((Integer)item.get("quantity"));
%>
          <tr>
            <td><%= item.get("productName") %></td>
            <td><%= item.get("quantity") %></td>
            <td>₹<%= String.format("%.2f", unitPrice) %></td>
            <td>₹<%= String.format("%.2f", item.get("totalCost")) %></td>
          </tr>
<%
        }
%>
        </tbody>
        <tfoot>
          <tr class="total-row">
            <td colspan="3"><strong>GRAND TOTAL</strong></td>
            <td><strong>₹<%= String.format("%.2f", grandTotal) %></strong></td>
          </tr>
        </tfoot>
      </table>
      
      <div class="toolbar" style="margin-top:24px;">
        <a href="Shop.jsp" class="btn btn-success">Continue Shopping</a>
        <a href="Cart.jsp" class="btn secondary">View Cart</a>
      </div>
<%
      }
%>
    </div>
  </main>
</body>
</html>
