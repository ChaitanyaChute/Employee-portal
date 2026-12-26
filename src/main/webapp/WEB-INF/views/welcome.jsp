<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Directory - Employee Portal</title>
    <link rel="stylesheet" href="<c:url value='/resources/css/style.css'/>"/>
</head>
<body>
<header class="topbar">
    <a class="brand" href="<c:url value='/welcome'/>">
        <span class="brand-icon" aria-hidden="true">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
                <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20"/>
                <path d="M8 7h8"/><path d="M8 11h6"/>
            </svg>
        </span>
        <span>Employee Portal</span>
    </a>
    <nav class="topnav">
        <a class="nav-link nav-link-active" href="<c:url value='/welcome'/>">Directory</a>
        <a class="nav-link" href="<c:url value='/register'/>">Register</a>
        <a class="nav-link nav-link-danger" href="<c:url value='/logout'/>">Sign out</a>
    </nav>
</header>

<main class="page-shell">
    <section class="welcome-header">
        <div>
            <h1 class="welcome-title">Hello, <c:out value="${loggedInUser.name}"/></h1>
            <p class="welcome-meta">
                Signed in as <span class="mono"><c:out value="${loggedInUser.loginId}"/></span>
                &middot; <c:out value="${loggedInUser.city}"/>, <c:out value="${loggedInUser.state}"/>
            </p>
        </div>
        <div>
            <a class="btn btn-primary" href="<c:url value='/register'/>">Add employee</a>
        </div>
    </section>

    <section class="table-card">
        <div class="table-toolbar">
            <div class="table-heading-group">
                <h2 class="table-title">Registered employees</h2>
                <span class="table-count" id="visible-count">${employees.size()} of ${employees.size()}</span>
            </div>

            <div class="filter-box">
                <span class="filter-icon" aria-hidden="true">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
                        <circle cx="11" cy="11" r="8"/><path d="m21 21-4.3-4.3"/>
                    </svg>
                </span>
                <input type="search" id="directory-filter" class="filter-input" placeholder="Search name, city, state, or ID" oninput="filterEmployees()" aria-label="Filter employees"/>
            </div>
        </div>

        <div class="table-scroll">
            <table class="data-table" id="employees-table">
                <thead>
                <tr>
                    <th>ID</th>
                    <th>Name</th>
                    <th>Date of birth</th>
                    <th>Gender</th>
                    <th>Address</th>
                    <th>City</th>
                    <th>State</th>
                    <th>Login ID</th>
                    <th>Registered</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach items="${employees}" var="emp">
                    <tr class="emp-row ${emp.id == loggedInUser.id ? 'row-current' : ''}">
                        <td class="mono nowrap"><c:out value="${emp.id}"/></td>
                        <td class="nowrap">
                            <c:out value="${emp.name}"/>
                            <c:if test="${emp.id == loggedInUser.id}">
                                <span class="badge-self">You</span>
                            </c:if>
                        </td>
                        <td class="mono nowrap"><c:out value="${emp.formattedDob}"/></td>
                        <td class="nowrap"><c:out value="${emp.gender}"/></td>
                        <td><c:out value="${emp.address}"/></td>
                        <td class="nowrap"><c:out value="${emp.city}"/></td>
                        <td class="nowrap"><c:out value="${emp.state}"/></td>
                        <td class="mono nowrap"><c:out value="${emp.loginId}"/></td>
                        <td class="mono"><c:out value="${emp.formattedCreatedAt}"/></td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
        </div>
        <div class="empty-state" id="empty-filter-state">No employees match your filter.</div>
    </section>

    <footer class="db-strip">
        <span>MySQL (<c:out value="${jdbcStatus.schemaName}"/>) &middot; <c:out value="${jdbcStatus.databaseProduct}"/></span>
        <span>${jdbcStatus.employeeRowCount} total records</span>
    </footer>
</main>

<script>
    function filterEmployees() {
        var query = document.getElementById('directory-filter').value.trim().toLowerCase();
        var rows = document.querySelectorAll('#employees-table tbody .emp-row');
        var shown = 0;

        for (var i = 0; i < rows.length; i++) {
            var match = !query || rows[i].textContent.toLowerCase().indexOf(query) !== -1;
            rows[i].style.display = match ? '' : 'none';
            if (match) {
                shown++;
            }
        }

        document.getElementById('visible-count').textContent = shown + ' of ' + rows.length;
        document.getElementById('empty-filter-state').style.display = shown === 0 ? 'block' : 'none';
    }
</script>
</body>
</html>
