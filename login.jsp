<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8" />
  <title>QuickMart — Login</title>
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <style>
    body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
    header{padding:18px 24px;background:#111;color:#fff}
    main{max-width:720px;margin:32px auto;padding:0 16px}
    h1{font-size:24px;margin:8px 0 0}
    .card{background:#fff;border:1px solid #e8e8ef;border-radius:12px;padding:20px;box-shadow:0 1px 2px rgba(0,0,0,.04)}
    label{display:block;font-weight:600;margin:12px 0 6px}
    input{width:95%;padding:10px 12px;border:1px solid #d8d8e0;border-radius:10px;font-size:16px}
    .row{display:grid;gap:16px}
    .btn{display:inline-block;background:#111;color:#fff;border:none;padding:10px 16px;border-radius:10px;cursor:pointer}
    .muted{color:#666;font-size:14px}
    .link{color:#0a58ca;text-decoration:none}
    .actions{display:flex;gap:12px;align-items:center;justify-content:flex-start;margin-top:16px}
  </style>
</head>
<body>
  <%@page import="java.sql.*,java.io.*"%>
  <%
  Class.forName("com.mysql.cj.jdbc.Driver");
    String id=request.getParameter("id");
    String password=request.getParameter("password");
     try{
        Class.forName("com.mysql.cj.jdbc.Driver");
        Connection
       con=DriverManager.getConnection("jdbc:mysql://localhost:3306/project","root","1234");
       PreparedStatement st=con.prepareStatement("select * from login where id=? and password=?");
       st.setString(1,id);
       st.setString(2,password);
       ResultSet rs=st.executeQuery();
       if(rs.next())
       {
        session.setAttribute("id",id);
        String loginCode = rs.getString("login_code");
        if (!rs.wasNull()) {
           response.sendRedirect("advf.jsp");
        } else {
          session.setAttribute("id",id);
           response.sendRedirect("Shop.jsp");
        }
       }
    } catch(Exception e)
    {
        out.println("Some Exception here..."+e);

    }
    %>
  <header><h1>QuickMart</h1></header>
  <main>
    <div class="card">
      <h2 style="margin:0 0 12px">Login</h2>
      <form action="login.jsp" method="post">
        <div class="row">
          <div>
            <label for="login-id">ID</label>
            <input id="login-id" name="id" placeholder="Enter your ID" required/>
          </div>
          <div>
            <label for="login-pass">Password</label>
            <input id="login-pass" name="password" type="password" placeholder="Enter your password" required />
          </div>
        </div>
        <div class="actions">
          <button class="btn" type="submit">Submit</button>
          Don’t have an account? <a class="link" href="signup.jsp">Signup</a>
        </div>
      </form>
    </div>
  </main>
</body>
</html>