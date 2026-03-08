<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8" />
<title>QuickMart — Admin Verification</title>
<meta name="viewport" content="width=device-width,initial-scale=1" />
<style>
body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
header{padding:18px 24px;background:#111;color:#fff}
main{max-width:400px;margin:100px auto;padding:0 16px}
.card{background:#fff;border:1px solid #e8e8ef;border-radius:12px;padding:20px;box-shadow:0 5px 15px rgba(0,0,0,.1)}
h2{margin:0 0 12px;text-align:center}
label{display:block;font-weight:600;margin:12px 0 6px}
input{width:95%;padding:10px 12px;border:1px solid #d8d8e0;border-radius:10px;font-size:16px;text-align:center}
.btn{display:block;width:100%;background:#111;color:#fff;border:none;padding:10px 16px;border-radius:10px;cursor:pointer;margin-top:20px}
.error{color:red;text-align:center;margin-top:10px}
</style>
</head>
<body>
<%@page import="java.sql.*,java.io.*"%>
<%
Class.forName("com.mysql.cj.jdbc.Driver");
  String id = (String)session.getAttribute("id");
  String lc = request.getParameter("loginCode");
  String errorMsg = "";
  
  // Only process form submission (when loginCode parameter exists)
  if (lc != null && !lc.trim().isEmpty()) {
    try {
      Class.forName("com.mysql.cj.jdbc.Driver");
      Connection con = DriverManager.getConnection("jdbc:mysql://localhost:3306/project","root","1234");
      PreparedStatement st = con.prepareStatement("select * from login where login_code=?");
      st.setString(1, lc);
      ResultSet rs = st.executeQuery();
      
      if (rs.next()) {
        // Valid admin code found - redirect to dashboard
        con.close();
        response.sendRedirect("admdsb.jsp");
        return; // Stop further execution
      } else {
        errorMsg = "Invalid admin code. Please try again.";
      }
      con.close();
    } catch(Exception e) {
      errorMsg = "Database error: " + e.getMessage();
    }
  }
%>

<header><h1>QuickMart</h1></header>
<main>
<div class="card">
<h2>Admin Verification</h2>
<p style="text-align:center; margin-bottom: 20px;">Please enter your secret administration code.</p>

<% if (!errorMsg.isEmpty()) { %>
  <p class="error"><%= errorMsg %></p>
<% } %>

<form action="advf.jsp" method="post">     
  <div>
    <label for="code">Admin Code</label>
    <input id="code" name="loginCode" type="text" pattern="\d{5}" required maxlength="5" />
  </div>
  <button type="submit" class="btn">Verify and Login</button>
</form>
</div>
</main>
</body>
</html>
