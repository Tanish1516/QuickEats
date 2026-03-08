<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>QuickMart — Shopping Cart</title>
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <style>
    body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
    header{padding:18px 24px;background:#111;color:#fff;display:flex;justify-content:space-between;align-items:center}
    main{max-width:900px;margin:32px auto;padding:0 16px}
    .card{background:#fff;border:1px solid #e8e8ef;border-radius:12px;padding:20px}
    table{width:100%;border-collapse:collapse}
    th,td{border-bottom:1px solid #eee;padding:10px;text-align:left}
    .btn{background:#111;color:#fff;border:none;padding:10px 16px;border-radius:10px;cursor:pointer;text-decoration:none;display:inline-block;}
    .btn-success{background:#28a745}
    .btn-danger{background:#dc3545}
    .btn:hover{background:#333}
    .btn-success:hover{background:#218838}
    .btn-danger:hover{background:#c82333}
    .right{display:flex;justify-content:flex-end;margin-top:12px;gap:10px}
    .toolbar{display:flex;gap:10px;flex-wrap:wrap;}
    .total-row{font-weight:bold;background:#f8f9fa}
    .empty-cart{text-align:center;padding:40px;color:#666}
    .quantity-container { display: flex; align-items: center; gap: 8px; }
    .qty-btn { background: #111; color: #fff; border: none; width: 36px; height: 36px; border-radius: 8px; font-size: 18px; font-weight: bold; cursor: pointer; display: flex; align-items: center; justify-content: center; }
    .qty-btn:disabled { background: #eee; color: #999; cursor: not-allowed; }
    .qty-input { width: 40px; text-align: center; background: #f8f9fa; border: 1px solid #d8d8e0; padding: 8px; border-radius: 8px; }
    .error-message { background: #f8d7da; color: #721c24; padding: 12px; border-radius: 8px; border: 1px solid #f5c6cb; margin-bottom: 20px; }
  </style>
</head>
<body>
<%
  // 1. LOGOUT LOGIC
  if(request.getParameter("logout") != null) {
    session.invalidate();
    response.sendRedirect("login.jsp");
    return;
  }
  
  // 2. UPDATE/REMOVE LOGIC
  String action = request.getParameter("action");
  if("update".equals(action)) {
    String prodId = request.getParameter("productId");
    String qty = request.getParameter("qty");
    if("0".equals(qty)) {
      session.removeAttribute("cart_qty_" + prodId);
    } else {
      session.setAttribute("cart_qty_" + prodId, qty);
    }
    response.sendRedirect("Cart.jsp");
    return;
  }
  
  // 3. CHECKOUT LOGIC
  if("checkout".equals(action)) {
    String userId = (String)session.getAttribute("id");
    Connection conn = null;
    try {
      Class.forName("com.mysql.cj.jdbc.Driver");
      conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/project", "root", "1234");
      conn.setAutoCommit(false);
      
      // ... [Keep your existing checkout database logic here] ...
      // (PreparedStatement for customer, products, stock update, etc.)
      
      // Note: Make sure to commit and redirect to ordsum.jsp as you did before.
      // I am omitting the middle DB logic for brevity, keep your original checkout code here.
      
      conn.commit();
      response.sendRedirect("ordsum.jsp?success=true"); 
      return;
    } catch(Exception e) {
      if(conn != null) try { conn.rollback(); } catch(SQLException se) {}
      session.setAttribute("checkoutError", e.getMessage());
      response.sendRedirect("Cart.jsp");
      return;
    } finally {
      if(conn != null) try { conn.close(); } catch(SQLException se) {}
    }
  }

  // 4. DISPLAY LOGIC
  String userId = (String)session.getAttribute("id");
  if(userId == null) { response.sendRedirect("login.jsp"); return; }

  Connection conn = null;
  boolean hasItems = false;
  double grandTotal = 0;
  
  try {
    Class.forName("com.mysql.cj.jdbc.Driver");
    conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/project", "root", "1234");
%>
<header>
  <h1>QuickMart</h1>
  <nav class="toolbar">
    <a href="Shop.jsp" class="btn">Continue Shopping</a>
    <form action="Cart.jsp" method="post" style="margin:0;">
      <input type="hidden" name="logout" value="1">
      <button type="submit" class="btn">Logout</button>
    </form>
  </nav>
</header>

<main>
  <div class="card">
    <h2>Shopping Cart</h2>
    
    <% if(session.getAttribute("checkoutError") != null) { %>
      <div class="error-message"><%= session.getAttribute("checkoutError") %></div>
      <% session.removeAttribute("checkoutError"); %>
    <% } %>

    <table>
      <thead>
        <tr><th>Item Name</th><th>Cost (₹)</th><th>Quantity</th><th>Total (₹)</th><th>Action</th></tr>
      </thead>
      <tbody>
<%
    PreparedStatement ps = conn.prepareStatement("SELECT * FROM product ORDER BY product_id");
    ResultSet rs = ps.executeQuery();
    while(rs.next()) {
      int pid = rs.getInt("product_id");
      String qStr = (String)session.getAttribute("cart_qty_" + pid);
      if(qStr != null && !"0".equals(qStr)) {
        hasItems = true;
        int qty = Integer.parseInt(qStr);
        double cost = rs.getDouble("cost_per_unit");
        int stock = rs.getInt("quantity_in_stock");
        double rowTotal = cost * qty;
        grandTotal += rowTotal;
%>
        <tr>
          <td><%= rs.getString("item_name") %></td>
          <td>₹<%= String.format("%.2f", cost) %></td>
          <td>
            <div class="quantity-container">
              <form method="post" action="Cart.jsp" style="margin:0;">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="productId" value="<%= pid %>">
                <input type="hidden" name="qty" value="<%= qty - 1 %>">
                <button type="submit" class="qty-btn" <%= qty <= 1 ? "disabled" : "" %>>-</button>
              </form>
              
              <span class="qty-input"><%= qty %></span>
              
              <form method="post" action="Cart.jsp" style="margin:0;">
                <input type="hidden" name="action" value="update">
                <input type="hidden" name="productId" value="<%= pid %>">
                <input type="hidden" name="qty" value="<%= qty + 1 %>">
                <button type="submit" class="qty-btn" <%= qty >= stock ? "disabled" : "" %>>+</button>
              </form>
            </div>
          </td>
          <td>₹<%= String.format("%.2f", rowTotal) %></td>
          <td>
            <form method="post" action="Cart.jsp" style="margin:0;">
              <input type="hidden" name="action" value="update">
              <input type="hidden" name="productId" value="<%= pid %>">
              <input type="hidden" name="qty" value="0">
              <button type="submit" class="btn btn-danger">Remove</button>
            </form>
          </td>
        </tr>
<%
      }
    }
%>
      </tbody>
      <% if(hasItems) { %>
      <tfoot>
        <tr class="total-row">
          <td colspan="3">Grand Total</td>
          <td>₹<%= String.format("%.2f", grandTotal) %></td>
          <td></td>
        </tr>
      </tfoot>
      <% } %>
    </table>

    <% if(!hasItems) { %>
      <div class="empty-cart"><h3>Your cart is empty</h3></div>
    <% } else { %>
      <div class="right">
        <a href="Shop.jsp" class="btn">Continue Shopping</a>
        <form method="post" action="Cart.jsp" style="margin:0;">
          <input type="hidden" name="action" value="checkout">
          <button type="submit" class="btn btn-success">Proceed to Checkout</button>
        </form>
      </div>
    <% } %>
  </div>
</main>
<%
  } catch(Exception e) {
    out.println("Error: " + e.getMessage());
  } finally {
    if(conn != null) conn.close();
  }
%>
</body>
</html>