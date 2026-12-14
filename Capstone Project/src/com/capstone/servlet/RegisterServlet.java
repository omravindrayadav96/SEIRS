package com.capstone.servlet;

import java.io.IOException;
import java.sql.*;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

@WebServlet("/RegisterServlet")
public class RegisterServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String name = request.getParameter("name");
        String mobile = request.getParameter("mobile");
        String password = request.getParameter("password");

        Connection conn = null;
        PreparedStatement ps = null;

        try {
            Class.forName("com.mysql.cj.jdbc.Driver"); // Updated latest driver
            conn = DriverManager.getConnection(
                    "jdbc:mysql://localhost:3306/capstone", "root", "");

            String sql = "INSERT INTO users (name, mobile, password) VALUES (?, ?, ?)";
            ps = conn.prepareStatement(sql);

            ps.setString(1, name);
            ps.setString(2, mobile);
            ps.setString(3, password);

            int result = ps.executeUpdate();

            if (result > 0) {

                // Create Session For Logged User
                HttpSession session = request.getSession();
                session.setAttribute("userName", name);
                session.setAttribute("userMobile", mobile);

                response.sendRedirect("index.jsp?regSuccess=true");
            } else {
                response.sendRedirect("signin.jsp?error=true");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("signin.jsp?error=true");
        }
    }
}
