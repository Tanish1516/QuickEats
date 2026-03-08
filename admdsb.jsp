<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<html>
<head>
  <meta charset="utf-8" />
  <title>QuickMart — Stock</title>
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <style>
    body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
    header{padding:18px 24px;background:#111;color:#fff;display:flex;justify-content:space-between;align-items:center}
    main{max-width:1000px;margin:32px auto;padding:0 16px}
    .card{background:#fff;border:1px solid #e8e8ef;border-radius:12px;padding:20px}
    table{width:100%;border-collapse:collapse}
    th,td{border-bottom:1px solid #eee;padding:10px;text-align:left}
    .btn{background:#111;color:#fff;border:none;padding:10px 16px;border-radius:10px;cursor:pointer;text-decoration:none}
    .btn.secondary{background:#2f2f2f}
    .toolbar{display:flex;gap:10px;flex-wrap:wrap}
  </style>
</head>
<body>
  <%@page import="java.sql.*,java.io.*"%>
  <%
  Class.forName("com.mysql.cj.jdbc.Driver");
  String id = (String)session.getAttribute("id");
  String lg = request.getParameter("logout");
  if(id!=null){
    try{
      Connection
            con=DriverManager.getConnection("jdbc:mysql://localhost:3306/project","root","1234");
            PreparedStatement st=con.prepareStatement("select item_name,cost_per_unit,quantity_in_stock from product");
            ResultSet rs=st.executeQuery();
  %>
  <header>
    <h1>QuickMart</h1>
    <nav class="toolbar">
      <a class="btn" href="addStk.jsp">Add Stock</a>
      <a class="btn secondary" href="sales.jsp">View Sales</a>
      <form action="admdsb.jsp" method="post">
      <input type="submit" name="logout" class="btn" value="Logout">
    </nav>
  </header>

  <main>
    <div class="card">
      <h2>Stock</h2>
      <table aria-label="Stock table">
        <thead>
          <tr><th>Item Name</th><th>Cost (Rs)</th><th>Quantity</th></tr>
        </thead>
        <tbody>
          <%while(rs.next()){%>
            <tr><td><%=rs.getString(1)%></td><td><%=rs.getInt(2)%></td><td><%=rs.getInt(3)%></td></tr>
            <%}%>
        </tbody>
      </table>
      <%
      if(lg!=null)
      {
        session.invalidate();
        response.sendRedirect("login.jsp");
      }
        }catch(Exception e)
        {
            out.println("Some Exception here...."+e);
        }

    }%>
    </div>
  </main>
</form>
</body>
</html>
