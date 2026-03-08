<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>QuickMart — Add New Item</title>
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <style>
    body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
    header{padding:18px 24px;background:#111;color:#fff}
    main{max-width:720px;margin:32px auto;padding:0 16px}
    .card{background:#fff;border:1px solid #e8e8ef;border-radius:12px;padding:20px}
    label{display:block;font-weight:600;margin:12px 0 6px}
    input{width:95%;padding:10px 12px;border:1px solid #d8d8e0;border-radius:10px;font-size:16px;margin-bottom:8px;}
    .bar{display:flex;gap:12px;align-items:center;margin-top:16px}
    .btn{background:#111;color:#fff;border:none;padding:10px 16px;border-radius:10px;cursor:pointer}
    .btn.light{background:#2f2f2f}
    .success-message {
      background: #d4edda;
      color: #155724;
      padding: 12px;
      border-radius: 8px;
      border: 1px solid #c3e6cb;
      margin-bottom: 20px;
    }
    .error-message {
      background: #f8d7da;
      color: #721c24;
      padding: 12px;
      border-radius: 8px;
      border: 1px solid #f5c6cb;
      margin-bottom: 20px;
    }
  </style>
</head>
<body>
<%
  String message = null;
  String messageType = null;
  String itemNameValue = "";
  String categoryValue = "";
  String priceValue = "";
  String qtyValue = "";
  
  // Handle form submission
  if("POST".equalsIgnoreCase(request.getMethod())) {
    String itemName = request.getParameter("Name");
    String category = request.getParameter("Catagory");
    String priceStr = request.getParameter("Prize");
    String qtyStr = request.getParameter("qty");
    
    Connection conn = null;
    PreparedStatement pstmt = null;
    
    try {
      // Validate inputs
      if(itemName == null || itemName.trim().isEmpty()) {
        throw new Exception("Item name is required");
      }
      if(priceStr == null || priceStr.trim().isEmpty()) {
        throw new Exception("Price is required");
      }
      if(qtyStr == null || qtyStr.trim().isEmpty()) {
        throw new Exception("Quantity is required");
      }
      
      double price = Double.parseDouble(priceStr);
      int quantity = Integer.parseInt(qtyStr);
      
      if(price <= 0) {
        throw new Exception("Price must be greater than 0");
      }
      if(quantity <= 0) {
        throw new Exception("Quantity must be greater than 0");
      }
      
      // Database connection
      Class.forName("com.mysql.cj.jdbc.Driver");
      conn = DriverManager.getConnection("jdbc:mysql://localhost:3306/project", "root", "1234");
      
      // Check if item name already exists (UNIQUE constraint)
      PreparedStatement checkStmt = conn.prepareStatement("SELECT COUNT(*) FROM product WHERE item_name = ?");
      checkStmt.setString(1, itemName.trim());
      ResultSet rs = checkStmt.executeQuery();
      rs.next();
      if(rs.getInt(1) > 0) {
        throw new Exception("Item name already exists");
      }
      rs.close();
      checkStmt.close();
      
      // Insert into product table
      pstmt = conn.prepareStatement(
        "INSERT INTO product (item_name, category, cost_per_unit, quantity_in_stock) VALUES (?, ?, ?, ?)"
      );
      pstmt.setString(1, itemName.trim());
      pstmt.setString(2, category != null && !category.trim().isEmpty() ? category.trim() : null);
      pstmt.setDouble(3, price);
      pstmt.setInt(4, quantity);
      
      int rowsAffected = pstmt.executeUpdate();
      
      if(rowsAffected > 0) {
        message = "Item '" + itemName.trim() + "' added successfully!";
        messageType = "success";
        // Clear form values on success
        itemNameValue = "";
        categoryValue = "";
        priceValue = "";
        qtyValue = "";
      } else {
        throw new Exception("Failed to add item");
      }
      
    } catch(Exception e) {
      message = e.getMessage();
      messageType = "error";
      // Keep form values on error
      itemNameValue = request.getParameter("Name") != null ? request.getParameter("Name") : "";
      categoryValue = request.getParameter("Catagory") != null ? request.getParameter("Catagory") : "";
      priceValue = request.getParameter("Prize") != null ? request.getParameter("Prize") : "";
      qtyValue = request.getParameter("qty") != null ? request.getParameter("qty") : "";
    } finally {
      try {
        if(pstmt != null) pstmt.close();
        if(conn != null) conn.close();
      } catch(SQLException se) {
        se.printStackTrace();
      }
    }
  }
%>
  <header><h1>QuickMart</h1></header>
  <main>
    <div class="card">
      <h2>Add New Item</h2>
      
      <!-- Display messages using simple if blocks -->
      <% if(message != null) { %>
        <% if("success".equals(messageType)) { %>
          <div class="success-message">
            <%= message %>
          </div>
          <% response.sendRedirect("admdsb.jsp"); %>
        <% } else { %>
          <div class="error-message">
            <%= message %>
          </div>
        <% } %>
      <% } %>
      
      <form action="NewItem.jsp" method="post">
        <label for="Name">Item Name</label>
        <input type="text" id="Name" name="Name" value="<%= itemNameValue %>" required>
        
        <label for="Catagory">Category</label>
        <input type="text" id="Catagory" name="Catagory" value="<%= categoryValue %>">
        
        <label for="Prize">Price (per unit)</label>
        <input type="number" id="Prize" name="Prize" step="0.01" min="0.01" value="<%= priceValue %>" required>
        
        <label for="qty">Quantity</label>
        <input type="number" id="qty" name="qty" min="1" value="<%= qtyValue %>" required>
        
        <div class="bar">
          <button class="btn" type="submit">Add New Item</button>
          <a class="btn light" href="admdsb.jsp">Cancel</a>
        </div>
      </form>
    </div>
  </main>
</body>
</html>
