package com.realestate.portal.controller;

import java.io.BufferedReader;
import java.io.FileReader;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import com.realestate.portal.model.Property;
import com.realestate.portal.model.User;

@WebServlet("/adminDashboard")
public class AdminDashboardServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        HttpSession session = request.getSession();
        String loggedRole = (String) session.getAttribute("loggedRole");
        String loggedUser = (String) session.getAttribute("loggedUser");

        // ═════════════════════════════════════════════════════════════
        // ADMIN ONLY ACCESS CONTROL
        // ═════════════════════════════════════════════════════════════
        if (loggedRole == null || !loggedRole.equalsIgnoreCase("ADMIN")) {
            System.out.println("⚠️ UNAUTHORIZED ACCESS ATTEMPT TO ADMIN DASHBOARD!");
            response.sendRedirect("properties");
            return;
        }

        System.out.println("✅ ADMIN LOGGED IN: " + loggedUser);

        // Load all users from file
        List<User> allUsers = new ArrayList<>();
        String usersFilePath = getServletContext().getRealPath("/WEB-INF/users.txt");

        try (BufferedReader br = new BufferedReader(new FileReader(usersFilePath))) {
            String line;
            while ((line = br.readLine()) != null) {
                String[] userDetails = line.split(",");
                if (userDetails.length == 5) {
                    User user = new User(userDetails[0], userDetails[1], userDetails[2], userDetails[3], userDetails[4].trim());
                    allUsers.add(user);
                } else if (userDetails.length == 4) {
                    // Backwards compatibility for old user records without phone number
                    User user = new User(userDetails[0], userDetails[1], "", userDetails[2], userDetails[3].trim());
                    allUsers.add(user);
                }
            }
        } catch (IOException e) {
            System.out.println("Error reading users.txt: " + e.getMessage());
        }

        // Load all properties from file
        List<Property> allProperties = new ArrayList<>();
        String propertiesFilePath = getServletContext().getRealPath("/WEB-INF/properties.txt");

        try (BufferedReader br = new BufferedReader(new FileReader(propertiesFilePath))) {
            String line;
            while ((line = br.readLine()) != null) {
                String[] propDetails = line.split(",");
                if (propDetails.length >= 6) {
                    Property prop = new Property();
                    prop.setId(propDetails[0]);
                    prop.setTitle(propDetails[1]);
                    prop.setPrice(Double.parseDouble(propDetails[2]));
                    prop.setLocation(propDetails[3]);
                    prop.setType(propDetails[4]);
                    prop.setStatus(propDetails[5]);
                    if (propDetails.length > 6) {
                        prop.setSellerName(propDetails[6]);
                    }
                    allProperties.add(prop);
                }
            }
        } catch (IOException | NumberFormatException e) {
            System.out.println("Error reading properties.txt: " + e.getMessage());
        }

        // Calculate statistics
        int totalUsers = allUsers.size();
        int totalBuyers = (int) allUsers.stream().filter(u -> "BUYER".equalsIgnoreCase(u.getRole())).count();
        int totalSellers = (int) allUsers.stream().filter(u -> "SELLER".equalsIgnoreCase(u.getRole())).count();
        int totalAdmins = (int) allUsers.stream().filter(u -> "ADMIN".equalsIgnoreCase(u.getRole())).count();
        int totalProperties = allProperties.size();
        double totalPropertyValue = allProperties.stream().mapToDouble(Property::getPrice).sum();

        // Set attributes for JSP
        request.setAttribute("allUsers", allUsers);
        request.setAttribute("allProperties", allProperties);
        request.setAttribute("totalUsers", totalUsers);
        request.setAttribute("totalBuyers", totalBuyers);
        request.setAttribute("totalSellers", totalSellers);
        request.setAttribute("totalAdmins", totalAdmins);
        request.setAttribute("totalProperties", totalProperties);
        request.setAttribute("totalPropertyValue", totalPropertyValue);

        // ── BOOKINGS (platform-wide) ──────────────────────────────────────────
        List<java.util.Map<String, String>> allBookings = new ArrayList<>();
        int totalReserved = 0, totalCompleted = 0, totalOverdue = 0, totalCancelled = 0;
        double totalPenalties = 0.0;

        java.time.format.DateTimeFormatter dtf = java.time.format.DateTimeFormatter.ofPattern("yyyy-MM-dd");
        java.time.LocalDate today = java.time.LocalDate.now();
        final double PENALTY_PER_DAY = 100.0;

        String bookingsFilePath = getServletContext().getRealPath("/WEB-INF/bookings.txt");
        try (java.io.BufferedReader br = new java.io.BufferedReader(
                new java.io.InputStreamReader(
                        new java.io.FileInputStream(bookingsFilePath), java.nio.charset.StandardCharsets.UTF_8))) {
            String line;
            while ((line = br.readLine()) != null) {
                if (line.trim().isEmpty() || line.trim().startsWith("#")) continue;
                String[] d = line.split("\\|", -1);
                if (d.length < 11) continue;

                java.util.Map<String, String> bk = new java.util.HashMap<>();
                bk.put("bookingId",     d[0]);
                bk.put("propertyId",    d[1]);
                bk.put("propertyTitle", d[2]);
                bk.put("sellerName",    d[3]);
                bk.put("buyerUsername", d[4]);
                bk.put("buyerName",     d[5]);
                bk.put("buyerEmail",    d[6]);
                bk.put("bookingDate",   d[8]);
                bk.put("returnDate",    d[9]);
                bk.put("status",        d[10]);

                double penalty = 0.0;
                String status  = d[10];
                try {
                    java.time.LocalDate returnDate = java.time.LocalDate.parse(d[9], dtf);
                    if (!"COMPLETED".equalsIgnoreCase(status) && !"CANCELLED".equalsIgnoreCase(status)
                            && today.isAfter(returnDate)) {
                        long days = java.time.temporal.ChronoUnit.DAYS.between(returnDate, today);
                        penalty = days * PENALTY_PER_DAY;
                        status  = "OVERDUE";
                        bk.put("status", "OVERDUE");
                    }
                } catch (Exception ignored) {}
                bk.put("penaltyFee", String.format("%.2f", penalty));
                totalPenalties += penalty;

                switch (status.toUpperCase()) {
                    case "COMPLETED":  totalCompleted++;  break;
                    case "OVERDUE":    totalOverdue++;    break;
                    case "CANCELLED":  totalCancelled++;  break;
                    default:           totalReserved++;   break;
                }

                allBookings.add(bk);
            }
        } catch (java.io.FileNotFoundException ignored) {
            // No bookings yet
        } catch (Exception e) {
            System.out.println("Error reading bookings.txt: " + e.getMessage());
        }

        request.setAttribute("allBookings",     allBookings);
        request.setAttribute("totalReserved",   totalReserved);
        request.setAttribute("totalCompleted",  totalCompleted);
        request.setAttribute("totalOverdue",    totalOverdue);
        request.setAttribute("totalCancelled",  totalCancelled);
        request.setAttribute("totalPenalties",  totalPenalties);
        // ─────────────────────────────────────────────────────────────────────

        // Forward to admin dashboard JSP
        request.getRequestDispatcher("/admin_dashboard.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // This is good practice: have doPost call doGet to handle both request types
        doGet(request, response);
    }
}