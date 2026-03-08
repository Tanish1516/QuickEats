<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<%
  // 1. SESSION & LOGOUT CHECK
  String userId = (String)session.getAttribute("id");
  if(userId == null) {
    response.sendRedirect("login.jsp");
    return;
  }

  if(request.getParameter("logout") != null) {
    session.invalidate();
    response.sendRedirect("login.jsp");
    return;
  }

  // 2. LOGIC: REDIRECT TO CART
  // Since we update the session on every click, we just need to redirect
  if("1".equals(request.getParameter("goToCart"))) {
    response.sendRedirect("Cart.jsp");
    return;
  }

  // 3. LOGIC: UPDATE QUANTITY
  String action = request.getParameter("action");
  if("update".equals(action)) {
    String pId = request.getParameter("productId");
    String qVal = request.getParameter("qty");
    if(pId != null && qVal != null) {
      // Update Shop Display session
      session.setAttribute("qty_" + pId, qVal);
      
      // Update Cart session simultaneously
      if(!"0".equals(qVal)) {
        session.setAttribute("cart_qty_" + pId, qVal);
      } else {
        session.removeAttribute("cart_qty_" + pId);
      }
    }
    response.sendRedirect("Shop.jsp");
    return;
  }

  // 4. DATABASE CONNECTION
  Connection conn = null;
  PreparedStatement pstmt = null;
  ResultSet rs = null;
%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>QuickMart — Order Here</title>
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <style>
    body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
    header{padding:18px 24px;background:#111;color:#fff;display:flex;justify-content:space-between;align-items:center}
    main{max-width:900px;margin:32px auto;padding:0 16px}
    .card{background:#fff;border:1px solid #e8e8ef;border-radius:12px;padding:20px}
    table{width:100%;border-collapse:collapse}
    th,td{border-bottom:1px solid #eee;padding:10px;text-align:left}
    .btn{background:#111;color:#fff;border:none;padding:10px 16px;border-radius:10px;cursor:pointer; text-decoration: none; font-size: 14px;}
    .right{display:flex;justify-content:flex-end;margin-top:20px;gap:10px}
    .toolbar{display:flex;gap:10px;flex-wrap:wrap;}
    
    .quantity-container {
      display: flex;
      align-items: center;
      gap: 8px;
    }
    .qty-btn {
      background: #111;
      color: #fff;
      border: none;
      width: 32px;
      height: 32px;
      border-radius: 6px;
      font-weight: bold;
      cursor: pointer;
    }
    .qty-btn:disabled { background: #eee; color: #999; cursor: not-allowed; }
    .qty-input {
      width: 45px;
      text-align: center;
      border: 1px solid #ddd;
      padding: 5px;
      border-radius: 4px;
    }
  </style>
</head>
<body>
  <header>
    <h1>QuickMart</h1>
    <nav class="toolbar">
      <form method="post">
        <input type="submit" name="logout" class="btn" value="Logout">
      </form>
    </nav>
  </header>

  <main>
    <div class="card">
      <h2>Order Here</h2>
      <table aria-label="Order items">
        <thead>
          <tr>
            <th>Item Name</th>
            <th>Cost (₹)</th>
            <th>Quantity</th>
          </tr>
        </thead>
        <tbody>
<%
    try {
      Class.forName("com.mysql.cj.jdbc.Driver");
      conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/project", "root", "1234");
      pstmt = conn.prepareStatement("SELECT product_id, item_name, cost_per_unit, quantity_in_stock FROM product");
      rs = pstmt.executeQuery();

      while(rs.next()) {
        int productId = rs.getInt("product_id");
        String itemName = rs.getString("item_name");
        double cost = rs.getDouble("cost_per_unit");
        int maxQty = rs.getInt("quantity_in_stock");
        
        String currentQtyStr = (String)session.getAttribute("qty_" + productId);
        int currentQty = (currentQtyStr != null) ? Integer.parseInt(currentQtyStr) : 0;
%>
          <tr>
            <td><%= itemName %></td>
            <td>₹<%= cost %></td>
            <td>
              <div class="quantity-container">
                <form method="post" style="display:inline;">
                  <input type="hidden" name="action" value="update">
                  <input type="hidden" name="productId" value="<%= productId %>">
                  <input type="hidden" name="qty" value="<%= currentQty - 1 %>">
                  <button type="submit" class="qty-btn" <%= currentQty <= 0 ? "disabled" : "" %>>-</button>
                </form>

                <input type="text" class="qty-input" value="<%= currentQty %>" readonly>

                <form method="post" style="display:inline;">
                  <input type="hidden" name="action" value="update">
                  <input type="hidden" name="productId" value="<%= productId %>">
                  <input type="hidden" name="qty" value="<%= currentQty + 1 %>">
                  <button type="submit" class="qty-btn" <%= currentQty >= maxQty ? "disabled" : "" %>>+</button>
                </form>
              </div>
            </td>
          </tr>
<%
      }
    } catch(Exception e) {
      out.println("<tr><td colspan='3' style='color:red;'>Error: " + e.getMessage() + "</td></tr>");
    } finally {
      if(rs != null) rs.close();
      if(pstmt != null) pstmt.close();
      if(conn != null) conn.close();
    }
%>
        </tbody>
      </table>

      <div class="right">
        <form method="post">
          <button type="submit" name="goToCart" value="1" class="btn" style="background: #28a745;">View Cart & Checkout</button>
        </form>
      </div>
    </div>
  </main>
</body>
</html>