<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>QuickMart — Signup</title>
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <style>
    body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
    header{padding:18px 24px;background:#111;color:#fff}
    main{max-width:720px;margin:32px auto;padding:0 16px}
    .card{background:#fff;border:1px solid #e8e8ef;border-radius:12px;padding:20px}
    label{display:block;font-weight:600;margin:12px 0 6px}
    input{width:95%;padding:10px 12px;border:1px solid #d8d8e0;border-radius:10px;font-size:16px}
    .grid{display:grid;gap:16px}
    .btn{background:#111;color:#fff;border:none;padding:10px 16px;border-radius:10px;cursor:pointer}
    .link{color:#0a58ca;text-decoration:none}
    .bar{display:flex;gap:12px;align-items:center;margin-top:16px}
    .message{padding:12px;margin:16px 0;border-radius:8px;}
    .success{background:#d4edda;color:#155724;border:1px solid #c3e6cb;}
    .error{background:#f8d7da;color:#721c24;border:1px solid #f5c6cb;}
  </style>
</head>
<body>
  <%@page import="java.sql.*,java.io.*"%>
  <%
  String message = "";
  Connection con = null;
  PreparedStatement st = null;
  
  String inputId = request.getParameter("id");
  String password = request.getParameter("password");
  String confirmPassword = request.getParameter("confirm_password");
  
  if(inputId!=null && password!=null && confirmPassword!=null){
    try{
      Class.forName("com.mysql.cj.jdbc.Driver");
      con=DriverManager.getConnection("jdbc:mysql://localhost:3306/project","root","1234");
      
      if(!password.equals(confirmPassword)){
        message = "Passwords do not match!";
      } else {
        st=con.prepareStatement("INSERT INTO login(id,password) VALUES(?,?)");
        st.setString(1,inputId);
        st.setString(2,password);
        int r=st.executeUpdate();
        if(r>0){
          response.sendRedirect("custInfo.jsp");
          session.setAttribute("id",inputId);
        } else {
          message = "ID already exists!";
        }
      }
    } catch(Exception e){
      message = "Error: "+e.getMessage();
    } finally {
      if(st!=null) try{st.close();}catch(Exception ignore){}
      if(con!=null) try{con.close();}catch(Exception ignore){}
    }
  }
  %>
  <header><h1>Quick Mart</h1></header>
  <main>
    <div class="card">
      <h2 style="margin:0 0 12px">Signup</h2>
      <% if(!message.isEmpty()) { %>
        <div class="message <%=message.contains("successful") ? "success" : "error" %>"><%=message%></div>
      <% } %>
      <form action="signup.jsp" method="post">
        <div class="grid">
         <div>
           <label for="sid">ID</label>
           <input id="sid" name="id" value="<%=inputId!=null ? inputId : ""%>" required />
         </div>
         <div>
           <label for="spw">Password</label>
           <input id="spw" name="password" type="password" required />
         </div>
         <div>
           <label for="scpw">Confirm Password</label>
           <input id="scpw" name="confirm_password" type="password" required />
         </div>
        </div>
        <div class="bar">
         <button class="btn" type="submit">Submit</button>
         Have an account? <a class="link" href="login.jsp">Login</a>
        </div>
      </form>
    </div>
  </main>
</body>
</html>
