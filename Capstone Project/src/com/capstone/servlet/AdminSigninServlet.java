package com.capstone.servlet;

import java.io.IOException;
import java.sql.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/AdminSigninServlet")
public class AdminSigninServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String village = request.getParameter("village");
        String password = request.getParameter("password");

        try {
            Class.forName("com.mysql.jdbc.Driver");
            Connection con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/capstone", "root", ""
            );

            // check if village already exists
            String checkSql = "SELECT * FROM admin WHERE village_name=?";
            PreparedStatement checkPs = con.prepareStatement(checkSql);
            checkPs.setString(1, village);
            ResultSet rs = checkPs.executeQuery();

            if (rs.next()) {
                // village already registered
                response.sendRedirect("adminsignin.jsp?error=exists");
                return;
            }

            // INSERT admin into database
            String sql = "INSERT INTO admin (village_name, password) VALUES (?, ?)";
            PreparedStatement ps = con.prepareStatement(sql);
            ps.setString(1, village);
            ps.setString(2, password);

            int rows = ps.executeUpdate();

            if (rows > 0) {
                response.sendRedirect("index.jsp?success=1");
            } else {
                response.sendRedirect("adminsignin.jsp?error=1");
            }

            con.close();

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("adminsignin.jsp?error=1");
        }
    }
}
