<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Welcome - Employee Portal</title>
    <link rel="stylesheet" href="<c:url value='/resources/css/style.css'/>"/>
</head>
<body>
<header class="topbar">
    <a class="brand" href="<c:url value='/welcome'/>">
        <span class="brand-mark">EP</span>
        <span>Employee Portal</span>
    </a>
    <nav class="topnav">
        <a class="nav-link nav-link-active" href="<c:url value='/welcome'/>">Directory</a>
        <a class="nav-link" href="<c:url value='/register'/>">Register Employee</a>
        <a class="nav-link nav-link-danger" href="<c:url value='/logout'/>">Sign out</a>
    </nav>
</header>

<main class="page-shell">
    <section class="welcome-banner">
        <div>
            <h1 class="welcome-title">Hello, <c:out value="${loggedInUser.name}"/></h1>
            <p class="welcome-meta">
                Signed in as <span class="mono"><c:out value="${loggedInUser.loginId}"/></span>
                &middot; <c:out value="${loggedInUser.city}"/>, <c:out value="${loggedInUser.state}"/>
            </p>
        </div>
        <div>
            <a class="btn btn-primary" href="<c:url value='/register'/>">Register New Employee</a>
        </div>
    </section>

    <section class="stats-row">
        <div class="stat-card">
            <div class="stat-label">Registered Employees</div>
            <div class="stat-value"><c:out value="${jdbcStatus.employeeRowCount}"/></div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Database Engine</div>
            <div class="stat-value"><c:out value="${jdbcStatus.databaseProduct}"/></div>
        </div>
        <div class="stat-card">
            <div class="stat-label">Active Schema</div>
            <div class="stat-value mono"><c:out value="${jdbcStatus.schemaName}"/></div>
        </div>
    </section>

    <section class="table-card">
        <div class="table-header">
            <h2 class="table-title">All Registered Employees</h2>
            <span class="table-count">${employees.size()} total records</span>
        </div>

        <div class="table-scroll">
            <table class="data-table">
                <thead>
                <tr>
                    <th>ID</th>
                    <th>Name</th>
                    <th>Date Of Birth</th>
                    <th>Gender</th>
                    <th>Address</th>
                    <th>City</th>
                    <th>State</th>
                    <th>Login ID</th>
                    <th>Registered On</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${employees}" var="emp">
                    <tr class="${emp.id == loggedInUser.id ? 'row-current' : ''}">
                        <td class="mono"><c:out value="${emp.id}"/></td>
                        <td>
                            <c:out value="${emp.name}"/>
                            <c:if test="${emp.id == loggedInUser.id}">
                                <span class="badge-self">You</span>
                            </c:if>
                        </td>
                        <td class="mono"><c:out value="${emp.formattedDob}"/></td>
                        <td><c:out value="${emp.gender}"/></td>
                        <td><c:out value="${emp.address}"/></td>
                        <td><c:out value="${emp.city}"/></td>
                        <td><c:out value="${emp.state}"/></td>
                        <td class="mono"><c:out value="${emp.loginId}"/></td>
                        <td class="mono"><c:out value="${emp.formattedCreatedAt}"/></td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
    </section>
</main>
</body>
</html>
