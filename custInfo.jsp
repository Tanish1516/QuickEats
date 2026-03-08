<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html>
<head>
  <meta charset="utf-8" />
  <title>QuickMart — Your Information</title>
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <style>
    body{font-family:system-ui,Segoe UI,Roboto,Arial,sans-serif;margin:0;background: linear-gradient(135deg, #e8e8e8 0%, #6c6c6c 50%, #504f4f 100%);color:#111;min-height: 100vh;}
    header{padding:18px 24px;background:#111;color:#fff}
    main{max-width:900px;margin:32px auto;padding:0 16px}
    .card{background:#fff;border:1px solid #e8e8ef;border-radius:12px;padding:20px}
    h2{margin:0 0 12px}
    label{display:block;font-weight:600;margin:12px 0 6px}
    input, textarea{width:95%;padding:10px 12px;border:1px solid #d8d8e0;border-radius:10px;font-size:16px}
    .grid{display:grid;gap:16px;grid-template-columns:repeat(3,minmax(0,1fr))}
    .grid2{display:grid;gap:16px;grid-template-columns:repeat(2,minmax(0,1fr))}
    .full{grid-column:1/-1}
    .btn{background:#111;color:#fff;border:none;padding:10px 16px;border-radius:10px;cursor:pointer}
    .message{padding:12px;margin:16px 0;border-radius:8px;}
    .success{background:#d4edda;color:#155724;border:1px solid #c3e6cb;}
    .error{background:#f8d7da;color:#721c24;border:1px solid #f5c6cb;}
  </style>
</head>
<body>
  <%@page import="java.sql.*,java.io.*"%>
  <%
  String message = "";
  String loginId = (String)session.getAttribute("id");
  Connection con = null;
  PreparedStatement st = null;
  
  String fname = request.getParameter("fname");
  String mname = request.getParameter("mname");
  String lname = request.getParameter("lname");
  String mobile = request.getParameter("mobile");
  String email = request.getParameter("email");
  String addr1 = request.getParameter("addr1");
  String state = request.getParameter("state");
  String city = request.getParameter("city");
  String pin = request.getParameter("pin");
  
  if(fname!=null && lname!=null && mobile!=null && email!=null && addr1!=null && state!=null && city!=null && pin!=null){
    try{
      Class.forName("com.mysql.cj.jdbc.Driver");
      con=DriverManager.getConnection("jdbc:mysql://localhost:3306/project","root","1234");
      
      // FIXED: 10 columns = 10 parameters
      st=con.prepareStatement("INSERT INTO customer(login_id,first_name,middle_name,last_name,mobile_number,email_address,residential_address,state,city,pin_code) VALUES(?,?,?,?,?,?,?,?,?,?)");
      st.setString(1, loginId);
      st.setString(2, fname);
      st.setString(3, mname != null ? mname : "");
      st.setString(4, lname);
      st.setString(5, mobile);
      st.setString(6, email);
      st.setString(7, addr1);
      st.setString(8, state);
      st.setString(9, city);
      st.setString(10, pin);
      
      int r=st.executeUpdate();
      if(r>0){
        message = "Customer information saved successfully! Redirecting to shop...";
        response.setHeader("Refresh","2;url=Shop.jsp");
      } else {
        message = "Failed to save information!";
      }
    } catch(Exception e){
      message = "Error: "+e.getMessage();
    } 
  }
  %>
  <header><h1>QuickMart</h1></header>
  <main>
    <div class="card">
      <h2>Your Information</h2>
      <% if(!message.isEmpty()) { %>
        <div class="message <%=message.contains("successfully") ? "success" : "error" %>"><%=message%></div>
      <% } %>
      <form action="custInfo.jsp" method="post">
        <div class="grid">
         <div>
           <label for="fname">First Name</label>
           <input id="fname" name="fname" value="<%=fname!=null ? fname : ""%>" required />
         </div>
         <div>
           <label for="mname">Middle Name</label>
           <input id="mname" name="mname" value="<%=mname!=null ? mname : ""%>"/>
         </div>
         <div>
           <label for="lname">Last Name</label>
           <input id="lname" name="lname" value="<%=lname!=null ? lname : ""%>" required />
         </div>
         <div class="full">
           <label for="mobile">Mobile Number</label>
           <input id="mobile" name="mobile" type="text" value="<%=mobile!=null ? mobile : ""%>" placeholder="10-digit number" pattern="[7-9][0-9]{9}" required/>
         </div>
         <div class="full">
           <label for="email">E-mail Address</label>
           <input id="email" name="email" type="email" value="<%=email!=null ? email : ""%>" required/>
         </div>
         <div class="full">
           <label for="addr1">Residential Address</label>
           <textarea id="addr1" name="addr1" rows="3" placeholder="Line 1&#10;Line 2&#10;Line 3"><%=addr1!=null ? addr1 : ""%></textarea>
         </div>
         <div>
           <label for="state">State</label>
           <input id="state" name="state" value="<%=state!=null ? state : ""%>" required/>
         </div>
         <div>
           <label for="city">City</label>
           <input id="city" name="city" value="<%=city!=null ? city : ""%>" required/>
         </div>
         <div>
           <label for="pin">Pin Code</label>
           <input id="pin" name="pin" type="text" value="<%=pin!=null ? pin : ""%>" pattern="[0-9]{6}" required/>
         </div>
        </div>
        <div style="margin-top:16px">
         <button class="btn" type="submit">Submit</button>
        </div>
      </form>
    </div>
  </main>
</body>
</html>
