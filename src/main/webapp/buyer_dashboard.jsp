<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Buyer Dashboard - NESTIQ</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600&display=swap" rel="stylesheet"/>
    <style>
        /* ── PREMIUM NESTIQ VARIABLES ── */
        :root {
            --bg: #ffffff; --bg2: #f7f8fa; --ink: #0f1117; --line: #e8eaee;
            --accent: #1a56db; --font-sans: 'Outfit', sans-serif; --r: 10px;
            --green: #0d9e6e; --red: #e02828;
        }
        [data-theme="dark"] {
            --bg: #0f1117; --bg2: #1a1d27; --ink: #ffffff; --line: #232736;
        }
        body { font-family: var(--font-sans); background: var(--bg2); color: var(--ink); margin: 0; padding: 40px; transition: background 0.3s, color 0.3s; }

        .dashboard-container { max-width: 1100px; margin: 0 auto; }
        .header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 30px; }

        .card { background: var(--bg); border: 1px solid var(--line); border-radius: var(--r); padding: 30px; margin-bottom: 30px; box-shadow: 0 4px 16px rgba(0,0,0,.04); }
        .card-header { display: flex; justify-content: space-between; align-items: center; margin-bottom: 20px; }
        .card-title { font-size: 1.2rem; font-weight: 600; margin: 0; }

        /* Forms & Toolbars */
        .toolbar { display: flex; gap: 15px; align-items: center; }
        input, select { padding: 10px 15px; border: 1.5px solid var(--line); border-radius: 6px; background: var(--bg); color: var(--ink); font-family: var(--font-sans); outline: none; transition: 0.2s; }
        input:focus, select:focus { border-color: var(--accent); }
        .btn { background: var(--accent); color: white; padding: 10px 20px; border: none; border-radius: 6px; font-weight: 600; cursor: pointer; transition: 0.2s; }
        .btn:hover { opacity: 0.9; }
        .btn-outline { background: transparent; border: 1.5px solid var(--line); color: var(--ink); }
        .btn-outline:hover { border-color: var(--accent); color: var(--accent); }

        /* The Data Table */
        table { width: 100%; border-collapse: collapse; text-align: left; font-size: 0.95rem; }
        th, td { padding: 16px; border-bottom: 1px solid var(--line); vertical-align: middle; }
        th { font-weight: 600; color: var(--ink); opacity: 0.7; font-size: 0.85rem; text-transform: uppercase; letter-spacing: 0.5px; }

        /* Thumbnail Image for Saved Properties */
        .prop-thumb { width: 60px; height: 45px; border-radius: 4px; object-fit: cover; }
        .prop-title-cell { display: flex; align-items: center; gap: 15px; font-weight: 500; }

        .status-badge { padding: 4px 10px; border-radius: 20px; font-size: 0.8rem; font-weight: 600; }
        .badge-pending { background: rgba(26, 86, 219, 0.1); color: var(--accent); }
        .badge-viewed { background: rgba(13, 158, 110, 0.1); color: var(--green); }

        .btn-action { background: none; border: 1px solid var(--line); color: var(--ink); padding: 8px 12px; border-radius: 4px; cursor: pointer; font-size: 0.85rem; font-weight: 500; transition: 0.2s;}
        .btn-action:hover { border-color: var(--red); color: var(--red); }

        /* ── TELEGRAM STYLE THEME TOGGLE ── */
        .theme-switch {
            position: relative; width: 54px; height: 30px; background-color: var(--line);
            border-radius: 30px; cursor: pointer; display: flex; align-items: center;
            padding: 4px; transition: background-color 0.4s ease; box-sizing: border-box;
        }
        .theme-switch-thumb {
            width: 22px; height: 22px; background-color: white; border-radius: 50%;
            box-shadow: 0 2px 5px rgba(0,0,0,0.2); display: flex; align-items: center;
            justify-content: center; font-size: 0.75rem;
            transition: transform 0.4s cubic-bezier(0.34, 1.56, 0.64, 1);
        }
        [data-theme="dark"] .theme-switch { background-color: var(--accent); }
        [data-theme="dark"] .theme-switch-thumb { transform: translateX(24px); background-color: var(--bg2); }

        /* Container styling to match your dark theme */
        /* Container styling adapting to Light/Dark Mode */
                .profile-section {
                    background: var(--bg); /* Automatically shifts between light/dark background */
                    border: 1px solid var(--line); /* Adds a subtle, elegant outline */
                    box-shadow: 0 4px 16px rgba(0,0,0,.04); /* Soft shadow to lift it off the page */
                    padding: 25px;
                    border-radius: var(--r);
                    margin-bottom: 30px;
                    color: var(--ink); /* Automatically shifts text color */
                    max-width: 400px;
                }

                .profile-header {
                    display: flex;
                    justify-content: space-between;
                    align-items: center;
                    margin-bottom: 20px;
                }

                .profile-header h3 {
                    margin: 0;
                    font-size: 1.2rem;
                }

                /* Vertical stacking for the form */
                .form-group {
                    margin-bottom: 15px;
                    display: flex;
                    flex-direction: column;
                }

                .form-group label {
                    margin-bottom: 5px;
                    color: var(--ink4); /* Adaptive gray */
                    font-size: 0.85rem;
                    text-transform: uppercase;
                    letter-spacing: 0.5px;
                }

                /* 1. How it looks normally (Read-Only) */
                .readonly-input {
                    background-color: transparent;
                    border: 1px solid transparent;
                    color: var(--ink); /* Adaptive text */
                    font-size: 1rem;
                    padding: 5px 0;
                    outline: none;
                }

                /* 2. How it looks when editing */
                .editable-input {
                    background-color: var(--bg2); /* Adaptive input background */
                    border: 1px solid var(--line);
                    border-radius: 4px;
                    color: var(--ink); /* Adaptive text */
                    padding: 10px;
                    font-size: 1rem;
                    outline: none;
                }

                .editable-input:focus {
                    border-color: var(--accent); /* Nestiq Blue highlight when typing */
                }

        /* Button Styling */
        .edit-btn, .save-btn {
            background-color: #3b82f6;
            color: white;
            border: none;
            padding: 8px 16px;
            border-radius: 5px;
            cursor: pointer;
            font-weight: bold;
            transition: 0.2s;
        }

        .edit-btn:hover, .save-btn:hover {
            background-color: #2563eb;
        }

        .save-btn {
            width: 100%;
            margin-top: 10px;
            background-color: #10b981; /* Green color for saving */
        }

        .save-btn:hover {
            background-color: #059669;
        }

        /* ── INQUIRY CHAT MODAL (WhatsApp-like) ── */
        .chat-overlay { position: fixed; inset: 0; background: rgba(0,0,0,0.6); display: none; align-items: center; justify-content: center; z-index: 1200; padding: 18px; }
        .chat-overlay.open { display: flex; }
        .chat-box { background: var(--bg); border: 1px solid var(--line); border-radius: var(--r); width: 100%; max-width: 920px; height: min(78vh, 620px); box-shadow: 0 20px 70px rgba(0,0,0,.25); overflow: hidden; display: grid; grid-template-columns: 320px 1fr; }
        .chat-left { border-right: 1px solid var(--line); background: var(--bg2); padding: 18px; overflow-y: auto; }
        .chat-right { display: flex; flex-direction: column; height: 100%; min-height: 0; }
        .chat-top { padding: 16px 18px; border-bottom: 1px solid var(--line); display: flex; align-items: center; justify-content: space-between; gap: 10px; }
        .chat-peer { display: flex; align-items: center; gap: 10px; }
        .avatar { width: 34px; height: 34px; border-radius: 50%; background: var(--line); display: flex; align-items: center; justify-content: center; color: var(--ink); font-weight: 700; }
        .peer-name { font-weight: 700; }
        .peer-sub { font-size: 0.8rem; opacity: 0.75; }
        .chat-msgs { flex: 1; padding: 18px; overflow-y: auto; background: var(--bg); min-height: 0; }
        .bubble { max-width: 72%; padding: 10px 12px; border-radius: 12px; margin: 8px 0; border: 1px solid var(--line); }
        .bubble-left { background: var(--bg2); margin-right: auto; border-top-left-radius: 6px; }
        .bubble-right { background: rgba(26,86,219,0.10); margin-left: auto; border-top-right-radius: 6px; }
        .bubble-meta { font-size: 0.72rem; opacity: 0.75; margin-bottom: 4px; }
        .chat-compose { border-top: 1px solid var(--line); padding: 12px; display: flex; gap: 10px; background: var(--bg2); }
        .chat-input { flex: 1; resize: none; min-height: 42px; max-height: 110px; padding: 10px 12px; border-radius: 8px; border: 1.5px solid var(--line); background: var(--bg); color: var(--ink); }
        .chat-send { background: var(--accent); color: white; padding: 10px 16px; border-radius: 8px; font-weight: 700; }

        /* Small right-side scroll bar (chat messages) */
        .chat-msgs { scrollbar-width: thin; scrollbar-color: rgba(145,152,168,.8) transparent; }
        .chat-msgs::-webkit-scrollbar { width: 6px; }
        .chat-msgs::-webkit-scrollbar-track { background: transparent; }
        .chat-msgs::-webkit-scrollbar-thumb { background: rgba(145,152,168,.75); border-radius: 10px; }
        .chat-msgs::-webkit-scrollbar-thumb:hover { background: rgba(145,152,168,.95); }

    </style>
</head>
<body>

<div class="dashboard-container">
    <div class="header">
        <div>
            <h2 style="margin: 0; font-size: 1.8rem;">👋 Welcome back, ${sessionScope.loggedUser}</h2>
            <p style="margin: 5px 0 0 0; color: var(--ink); opacity: 0.7;">Ready to find your dream home in Sri Lanka?</p>
        </div>
        <div style="display: flex; align-items: center; gap: 15px;">
            <div class="theme-switch" onclick="toggleTheme()" title="Toggle Dark Mode">
                <div class="theme-switch-thumb" id="theme-toggle">🌙</div>
            </div>
            <button class="btn btn-outline" onclick="window.location.href='properties'">🏠 Browse Properties</button>
            <form action="logout" method="post" style="display:inline;">
                <button type="submit" class="btn" style="background: var(--red);">Logout</button>
            </form>
        </div>
    </div>

    <div class="profile-section">
        <div class="profile-header">
            <h3>Personal Information</h3>
            <button type="button" id="superEditBtn" class="edit-btn" onclick="toggleEditMode()">Edit</button>
        </div>

        <form action="UpdateProfileServlet" method="POST" id="profileForm">
            <input type="hidden" name="oldEmail" value="<%= session.getAttribute("loggedEmail") %>">

            <div class="form-group">
                <label>NAME</label>
                <input type="text" name="newName" value="<%= session.getAttribute("loggedUser") %>" readonly class="readonly-input">
            </div>

            <div class="form-group">
                <label>EMAIL</label>
                <input type="email" name="newEmail" value="<%= session.getAttribute("loggedEmail") %>" readonly class="readonly-input">
            </div>

            <div class="form-group" style="position: relative;">
                <label>PASSWORD</label>
                <input type="password" id="pwdInput" name="newPassword" value="<%= session.getAttribute("loggedPassword") %>" readonly class="readonly-input" style="padding-right: 35px;">

                <span onclick="togglePassword()" style="position: absolute; right: 10px; top: 32px; cursor: pointer; color: #a0aabf; transition: 0.2s;">
                    <svg id="eyeOpen" xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"></path>
                        <circle cx="12" cy="12" r="3"></circle>
                    </svg>
                    <svg id="eyeClosed" xmlns="http://www.w3.org/2000/svg" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" style="display: none;">
                        <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24"></path>
                        <line x1="1" y1="1" x2="23" y2="23"></line>
                    </svg>
                </span>
            </div>

            <button type="submit" id="saveProfileBtn" class="save-btn" style="display: none;">Save Changes</button>
        </form>
        <div style="margin-top: 30px; padding-top: 20px; border-top: 1px solid var(--line); text-align: center;">
                    <form action="DeleteAccountServlet" method="POST" style="margin: 0;" onsubmit="return confirm('⚠️ WARNING: Are you absolutely sure you want to permanently delete your account? This action cannot be undone and you will lose all saved properties.');">
                        <input type="hidden" name="userEmail" value="<%= session.getAttribute("loggedEmail") %>">
                        <button type="submit" style="background: transparent; color: var(--red); border: none; font-size: 0.85rem; font-weight: 600; cursor: pointer; text-decoration: underline;">
                            Delete My Account
                        </button>
                    </form>
        </div>
    </div>

    <%-- ═══ MY RESERVATIONS ═══ --%>
    <div class="card">
        <h3 class="card-title">📅 My Property Reservations</h3>
        <c:if test="${param.booking == 'success'}">
            <p style="color:#0d9e6e; font-weight:600; margin-bottom:16px;">✅ Your reservation has been submitted successfully!</p>
        </c:if>
        <c:if test="${param.booking == 'duplicate'}">
            <p style="color:#e02828; font-weight:600; margin-bottom:16px;">⚠️ You already have an active reservation for this property.</p>
        </c:if>
        <c:if test="${param.cancel == 'success'}">
            <p style="color:#0d9e6e; font-weight:600; margin-bottom:16px;">✅ Reservation cancelled successfully.</p>
        </c:if>
        <c:choose>
            <c:when test="${not empty myBookings}">
                <div style="overflow-x:auto;">
                <table>
                    <thead>
                        <tr>
                            <th>Property</th>
                            <th>Seller</th>
                            <th>Booked On</th>
                            <th>Return / Expiry Date</th>
                            <th>Status</th>
                            <th>Penalty Fee</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="bk" items="${myBookings}">
                        <tr>
                            <td style="font-weight:500;">${bk.propertyTitle}</td>
                            <td>${bk.sellerName}</td>
                            <td>${bk.bookingDate}</td>
                            <td><strong>${bk.returnDate}</strong></td>
                            <td>
                                <c:choose>
                                    <c:when test="${bk.status == 'COMPLETED'}">
                                        <span style="background:rgba(13,158,110,0.12); color:#0d9e6e; padding:3px 10px; border-radius:12px; font-size:0.8rem; font-weight:600;">✅ COMPLETED</span>
                                    </c:when>
                                    <c:when test="${bk.status == 'OVERDUE'}">
                                        <span style="background:rgba(224,40,40,0.1); color:#e02828; padding:3px 10px; border-radius:12px; font-size:0.8rem; font-weight:600;">⚠️ OVERDUE</span>
                                    </c:when>
                                    <c:when test="${bk.status == 'CANCELLED'}">
                                        <span style="background:rgba(0,0,0,0.05); color:var(--ink); opacity:0.5; padding:3px 10px; border-radius:12px; font-size:0.8rem; font-weight:600;">CANCELLED</span>
                                    </c:when>
                                    <c:otherwise>
                                        <span style="background:rgba(26,86,219,0.1); color:var(--accent); padding:3px 10px; border-radius:12px; font-size:0.8rem; font-weight:600;">RESERVED</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <c:choose>
                                    <c:when test="${bk.penaltyFee != '0.00'}">
                                        <span style="color:#e02828; font-weight:700;">${bk.penaltyFee} USD</span>
                                        <div style="font-size:0.75rem; color:#e02828; opacity:0.8;">($100 / overdue day)</div>
                                    </c:when>
                                    <c:otherwise>
                                        <span style="color:var(--ink); opacity:0.4;">—</span>
                                    </c:otherwise>
                                </c:choose>
                            </td>
                            <td>
                                <c:if test="${bk.status != 'COMPLETED' && bk.status != 'CANCELLED'}">
                                    <form action="cancelBooking" method="post" style="margin:0;"
                                          onsubmit="return confirm('Cancel this reservation? This cannot be undone.');">
                                        <input type="hidden" name="bookingId" value="${bk.bookingId}">
                                        <button type="submit" class="btn-action"
                                                style="color:#e02828; border-color:#e02828;">✕ Cancel</button>
                                    </form>
                                </c:if>
                                <c:if test="${bk.status == 'COMPLETED' || bk.status == 'CANCELLED'}">
                                    <span style="color:var(--ink); opacity:0.35; font-size:0.85rem;">—</span>
                                </c:if>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
                </div>
            </c:when>
            <c:otherwise>
                <p style="color:var(--ink); opacity:0.5; text-align:center; padding:20px 0;">
                    You have not reserved any properties yet.<br>
                    <small>Browse properties and click <strong>"Book Property"</strong> to reserve one.</small>
                </p>
            </c:otherwise>
        </c:choose>
    </div>

    <div class="card">
        <div class="card-header">
            <h3 class="card-title">❤️ My Saved Properties</h3>

            <div class="toolbar">
                <form action="searchSaved" method="get" style="display: flex; gap: 8px;">
                    <input type="text" name="query" placeholder="Search by ID or City..." style="width: 200px;">
                    <button type="submit" class="btn btn-outline">🔍</button>
                </form>

                <form action="sortSaved" method="get">
                    <select name="sortOrder" onchange="this.form.submit()">
                        <option value="default">Sort by: Default</option>
                        <option value="priceLow">Price: Low to High (QuickSort)</option>
                        <option value="priceHigh">Price: High to Low (QuickSort)</option>
                    </select>
                </form>
            </div>
        </div>

        <table>
            <thead>
                <tr>
                    <th>Property</th>
                    <th>Location</th>
                    <th>Price</th>
                    <th>Type</th>
                    <th>Beds</th>
                    <th>Baths</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <c:choose>
                    <c:when test="${not empty savedProperties}">
                        <c:forEach var="p" items="${savedProperties}">
                            <tr>
                                <td class="prop-title-cell">
                                    <img src="${p.imageUrl}" class="prop-thumb" alt="House">
                                    <div>
                                        <div style="font-weight: 600;">${p.title}</div>
                                        <div style="font-size: 0.8rem; opacity: 0.7;">ID: ${p.id}</div>
                                    </div>
                                </td>
                                <td>📍 ${p.location}</td>
                                <td style="font-weight: 600; color: var(--accent);">$<fmt:formatNumber value="${p.price}" pattern="#,##0.00" /></td>
                                <td>${p.type}</td>
                                <td>${p.bedrooms}</td>
                                <td>${p.bathrooms}</td>
                                <td style="display: flex; gap: 10px; align-items: center;">
                                    <button class="btn" style="padding: 8px 15px; font-size: 0.85rem;" onclick="window.location.href='properties?viewId=${p.id}'">View</button>

                                    <form action="removeFavorite" method="post" style="margin: 0;">
                                        <input type="hidden" name="propertyId" value="${p.id}">
                                        <button type="submit" class="btn-action" style="padding: 8px 12px; font-size: 0.85rem; height: 100%;" onsubmit="return confirm('Remove this property from your saved list?');">❌ Remove</button>
                                    </form>
                                </td>
                            </tr>
                        </c:forEach>
                    </c:when>
                    <c:otherwise>
                        <tr><td colspan="7" style="text-align:center; padding: 40px; color: var(--ink); opacity: 0.6;">You haven't saved any properties yet. Go browse the listings!</td></tr>
                    </c:otherwise>
                </c:choose>
            </tbody>
        </table>
    </div>

    <div class="card">
        <div class="card-header">
            <h3 class="card-title">💬 My Inquiries</h3>
        </div>
        <table>
            <thead>
                <tr>
                    <th>Sent To</th>
                    <th>Property Title</th>
                    <th>Date Sent</th>
                    <th>Status</th>
                    <th>Chat</th>
                </tr>
            </thead>
            <tbody>
                <c:choose>
                    <c:when test="${not empty myInquiries}">
                        <c:forEach var="inq" items="${myInquiries}">
                            <tr>
                                <td><span style="font-weight: 500;">${inq.agentName}</span></td>
                                <td>${inq.propertyTitle}</td>
                                <td>${inq.date}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${inq.status == 'Pending'}"><span class="status-badge badge-pending">Pending Reply</span></c:when>
                                        <c:otherwise><span class="status-badge badge-viewed">Agent Responded</span></c:otherwise>
                                    </c:choose>
                                </td>
                                <td>
                                    <c:choose>
                                        <c:when test="${not empty inq.threadId}">
                                            <button type="button" class="btn" style="padding: 8px 12px; font-size: 0.85rem;" onclick="openBuyerChat('${inq.threadId}')">Open</button>
                                        </c:when>
                                        <c:otherwise>
                                            <span style="opacity: 0.6;">—</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                            </tr>
                        </c:forEach>
                    </c:when>
                    <c:otherwise>
                        <tr><td colspan="5" style="text-align:center; padding: 30px; color: var(--ink); opacity: 0.6;">No pending inquiries.</td></tr>
                    </c:otherwise>
                </c:choose>
            </tbody>
        </table>
    </div>
</div>

<script>
    // Bulletproof direct function - customized for superEditBtn and emoji-free text!
    function toggleEditMode() {
        const btn = document.getElementById('superEditBtn'); // Ensure ID matches!
        const inputs = document.querySelectorAll('#profileForm input[type="text"], #profileForm input[type="email"], #profileForm input[type="password"]');
        const saveBtn = document.getElementById('saveProfileBtn');

        // Check if the save button is currently visible
        const isEditing = saveBtn.style.display === 'block';

        if (!isEditing) {
            // Switch TO Edit Mode
            inputs.forEach(input => {
                input.removeAttribute('readonly');
                input.classList.remove('readonly-input');
                input.classList.add('editable-input');
            });
            saveBtn.style.display = 'block';
            btn.innerHTML = 'Cancel'; // Emoji-free text!
            btn.style.backgroundColor = '#ef4444'; // Make button red
        } else {
            // Switch BACK to Read-Only Mode
            inputs.forEach(input => {
                input.setAttribute('readonly', true);
                input.classList.remove('editable-input');
                input.classList.add('readonly-input');
            });
            saveBtn.style.display = 'none';
            btn.innerHTML = 'Edit'; // Emoji-free text!
            btn.style.backgroundColor = '#3b82f6'; // Make button blue

            // Revert changes if they click cancel without saving
            document.getElementById('profileForm').reset();
        }
    }
    // Show/Hide Password Toggle
        function togglePassword() {
            const pwdInput = document.getElementById('pwdInput');
            const eyeOpen = document.getElementById('eyeOpen');
            const eyeClosed = document.getElementById('eyeClosed');

            // If it's currently hidden, reveal it!
            if (pwdInput.type === 'password') {
                pwdInput.type = 'text';
                eyeOpen.style.display = 'none';
                eyeClosed.style.display = 'block';
            }
            // If it's revealed, hide it!
            else {
                pwdInput.type = 'password';
                eyeOpen.style.display = 'block';
                eyeClosed.style.display = 'none';
            }
        }
</script>

<script src="app.js"></script>

<script>
    window.currentUser = "${sessionScope.loggedUser}";
    window.currentRole = "${sessionScope.loggedRole}";
</script>

<!-- Buyer Inquiry Chat Modal -->
<div class="chat-overlay" id="buyerChatOverlay" onclick="closeBuyerChatIfOutside(event)">
    <div class="chat-box" onclick="event.stopPropagation()">
        <div class="chat-left">
            <div style="font-weight: 800; margin-bottom: 12px;">Inquiry Details</div>
            <div style="display:flex; flex-direction:column; gap: 10px;">
                <div>
                    <div style="font-size:0.75rem; opacity:0.7; text-transform: uppercase; letter-spacing: .6px;">Seller</div>
                    <div id="bchatSellerName" style="font-weight:700;"></div>
                </div>
                <div style="padding-top: 10px; border-top: 1px solid var(--line);">
                    <div style="font-size:0.75rem; opacity:0.7; text-transform: uppercase; letter-spacing: .6px;">Property</div>
                    <div id="bchatPropTitle" style="font-weight:700;"></div>
                    <div id="bchatPropId" style="font-size:0.85rem; opacity:0.8;"></div>
                </div>
                <div style="padding-top: 10px; border-top: 1px solid var(--line);">
                    <div style="font-size:0.75rem; opacity:0.7; text-transform: uppercase; letter-spacing: .6px;">Thread</div>
                    <div id="bchatThreadId" style="font-size:0.85rem; opacity:0.85; word-break: break-all;"></div>
                </div>
            </div>
        </div>

        <div class="chat-right">
            <div class="chat-top">
                <div class="chat-peer">
                    <div class="avatar">👤</div>
                    <div>
                        <div class="peer-name" id="bchatHeaderName">Seller</div>
                        <div class="peer-sub" id="bchatHeaderSub">Inquiry chat</div>
                    </div>
                </div>
                <button class="btn" type="button" style="background: var(--line); color: var(--ink);" onclick="closeBuyerChat()">Close</button>
            </div>

            <div class="chat-msgs" id="bchatMsgs"></div>

            <form class="chat-compose" action="replyInquiry" method="post" onsubmit="return validateBuyerChatSend();">
                <input type="hidden" name="threadId" id="bchatThreadIdInput">
                <textarea class="chat-input" name="message" id="bchatInput" placeholder="Type a message..." required></textarea>
                <button class="chat-send" type="submit">Send</button>
            </form>
        </div>
    </div>
</div>

<script>
    window.buyerThreads = {};
    <c:forEach var="t" items="${buyerThreads}">
        window.buyerThreads["${t.id}"] = {
            id: "${t.id}",
            propertyId: "${t.propertyId}",
            propertyTitle: "${t.propertyTitle}",
            sellerName: "${t.sellerName}",
            createdDate: "${t.createdDate}",
            status: "${t.status}"
        };
    </c:forEach>

    function openBuyerChat(threadId) {
        const t = window.buyerThreads ? window.buyerThreads[threadId] : null;
        if (!t) return;

        document.getElementById('bchatSellerName').innerText = t.sellerName || '(No seller)';
        document.getElementById('bchatPropTitle').innerText = t.propertyTitle || '(No title)';
        document.getElementById('bchatPropId').innerText = t.propertyId ? ('Property ID: ' + t.propertyId) : '';
        document.getElementById('bchatThreadId').innerText = t.id;
        document.getElementById('bchatHeaderName').innerText = t.sellerName || 'Seller';
        document.getElementById('bchatHeaderSub').innerText = (t.createdDate ? ('Created: ' + t.createdDate) : 'Inquiry chat');
        document.getElementById('bchatThreadIdInput').value = t.id;

        const msgs = document.getElementById('bchatMsgs');
        const container = document.getElementById('bthread-msgs-' + threadId);
        msgs.innerHTML = container ? container.innerHTML : '';

        document.getElementById('buyerChatOverlay').classList.add('open');
        setTimeout(() => { msgs.scrollTop = msgs.scrollHeight; }, 50);
        setTimeout(() => { document.getElementById('bchatInput').focus(); }, 80);

        // Mark as read so the bell bubble decreases
        try {
            fetch('markInquiryRead', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-form-urlencoded' },
                body: 'threadId=' + encodeURIComponent(threadId)
            }).catch(() => {});
        } catch (e) {}
    }

    function closeBuyerChat() {
        document.getElementById('buyerChatOverlay').classList.remove('open');
        document.getElementById('bchatInput').value = '';
    }

    function closeBuyerChatIfOutside(event) {
        if (event.target && event.target.id === 'buyerChatOverlay') closeBuyerChat();
    }

    function validateBuyerChatSend() {
        const text = document.getElementById('bchatInput').value;
        return text && text.trim().length > 0;
    }

    // Auto-open from notification bell (buyerDashboard?threadId=...)
    document.addEventListener("DOMContentLoaded", () => {
        const params = new URLSearchParams(window.location.search);
        const threadId = params.get('threadId');
        if (threadId) {
            setTimeout(() => openBuyerChat(threadId), 150);
        }
    });
</script>

<!-- Hidden rendered messages per thread -->
<div style="display:none;">
    <c:forEach var="t" items="${buyerThreads}">
        <div id="bthread-msgs-${t.id}">
            <c:forEach var="m" items="${t.messages}">
                <c:choose>
                    <c:when test="${m.senderRole == 'BUYER'}">
                        <div class="bubble bubble-right">
                            <div class="bubble-meta">
                                <strong><c:out value="${m.senderName}"/></strong>
                                · <c:out value="${m.timestamp}"/>
                            </div>
                            <div style="white-space: pre-wrap;"><c:out value="${m.content}"/></div>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <div class="bubble bubble-left">
                            <div class="bubble-meta">
                                <strong><c:out value="${m.senderName}"/></strong>
                                · <c:out value="${m.timestamp}"/>
                            </div>
                            <div style="white-space: pre-wrap;"><c:out value="${m.content}"/></div>
                        </div>
                    </c:otherwise>
                </c:choose>
            </c:forEach>
        </div>
    </c:forEach>
</div>

</body>
</html>