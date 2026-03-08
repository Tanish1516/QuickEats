<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>QuickMart — Add Stock</title>
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <style>
    body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
    header{padding:18px 24px;background:#111;color:#fff}
    main{max-width:720px;margin:32px auto;padding:0 16px}
    .card{background:#fff;border:1px solid #e8e8ef;border-radius:12px;padding:20px}
    label{display:block;font-weight:600;margin:12px 0 6px}
    select,input{width:100%;padding:10px 12px;border:1px solid #d8d8e0;border-radius:10px;font-size:16px}
    .row{display:grid;gap:16px}
    .bar{display:flex;gap:12px;align-items:center;margin-top:16px}
    .btn{background:#111;color:#fff;border:none;padding:10px 16px;border-radius:10px;cursor:pointer}
    .btn.light{background:#2f2f2f}
    .message{padding:12px;margin:16px 0;border-radius:8px;background:#d4edda;color:#155724;border:1px solid #c3e6cb;display:none;}
    .error{padding:12px;margin:16px 0;border-radius:8px;background:#f8d7da;color:#721c24;border:1px solid #f5c6cb;display:none;}
  </style>
</head>
<body>
  <%@page import="java.sql.*,java.io.*"%>
  <%
  String id = (String)session.getAttribute("id");
  String message = "";
  String errorMsg = "";
  ResultSet rs1 = null;
  Connection con = null;
  Statement s = null;
  
  if(id!=null){
    try{
      Class.forName("com.mysql.cj.jdbc.Driver");
      con=DriverManager.getConnection("jdbc:mysql://localhost:3306/project","root","1234");
      s=con.createStatement();
      
      String pname=request.getParameter("item");
      String qty=request.getParameter("qty");
      
      // Handle form submission FIRST
      if(pname!=null && qty!=null && !pname.trim().isEmpty() && !qty.trim().isEmpty())
      {
        PreparedStatement st=con.prepareStatement("update product set quantity_in_stock=quantity_in_stock+? where product_id=?");
        st.setInt(1,Integer.parseInt(qty));
        st.setInt(2,Integer.parseInt(pname));
        int r=st.executeUpdate();
        if(r>0){
          message="Stock updated successfully!!!";
          response.sendRedirect("admdsb.jsp");
        } else {
          errorMsg="No stock updated! Product not found.";
        }
      }
      
      // ALWAYS populate dropdown AFTER processing form
      rs1=s.executeQuery("select product_id,item_name from product");
      
    } catch(Exception e){
      errorMsg="Some Exception here...."+e.getMessage();
      rs1 = null; // Prevent ResultSet usage on error
    }
  }
  %>
  <header><h1>QuickMart</h1></header>
  <main>
    <div class="card">
      <h2>Add Stock</h2>
      <% if(!message.isEmpty()) { %><div class="message" style="display:block;"><%=message%></div><% } %>
      <% if(!errorMsg.isEmpty()) { %><div class="error" style="display:block;"><%=errorMsg%></div><% } %>
      <% if(id!=null){ %>
      <form action="addStk.jsp" method="post">
        <div class="row">
         <div>
           <label for="item">Item</label>
           <select id="item" name="item" required>
             <option value="">Select Item</option>
             <% 
             if(rs1!=null && !rs1.isClosed()){
               while(rs1.next()){%>
                 <option value="<%=rs1.getInt("product_id")%>"><%=rs1.getString("item_name")%></option>
             <%   }
             } else { %>
               <option>No products available</option>
             <% } %>
           </select>
         </div>
         <div>
           <label for="qty">Quantity</label>
           <select id="qty" name="qty" required>
            <%
            int ctr=1;
            while(ctr<51)
            {%>
              <option value=<%=ctr %>><%=ctr%></option><%
              ctr=ctr+1;
            }%>
           </select>
         </div>
        </div>
        <div class="bar">
         <button class="btn" type="submit">Update Inventory</button>
         <a class="btn light" href="admdsb.jsp">Cancel</a>
         <a class="btn light" href="NewItem.jsp">Add New Item</a>
        </div>
      </form>
      <% }%>
    </div>
  </main>
</body>
</html>
