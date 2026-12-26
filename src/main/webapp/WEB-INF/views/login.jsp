<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Sign in - Employee Portal</title>
    <link rel="stylesheet" href="<c:url value='/resources/css/style.css'/>"/>
</head>
<body>
<header class="topbar">
    <a class="brand" href="<c:url value='/login'/>">
        <span class="brand-icon" aria-hidden="true">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
                <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20"/>
                <path d="M8 7h8"/><path d="M8 11h6"/>
            </svg>
        </span>
        <span>Employee Portal</span>
    </a>
    <nav class="topnav">
        <a class="nav-link" href="<c:url value='/register'/>">Register</a>
        <a class="nav-link nav-link-active" href="<c:url value='/login'/>">Sign in</a>
    </nav>
</header>

<main class="auth-shell">
    <section class="card card-auth">
        <div class="card-header">
            <h1 class="card-title">Sign in</h1>
            <p class="card-subtitle">Enter your employee login ID and password</p>
        </div>

        <c:if test="${not empty successMessage}">
            <div class="alert alert-success"><c:out value="${successMessage}"/></div>
        </c:if>
        <c:if test="${not empty infoMessage}">
            <div class="alert alert-info"><c:out value="${infoMessage}"/></div>
        </c:if>
        <c:if test="${not empty errorMessage}">
            <div class="alert alert-error"><c:out value="${errorMessage}"/></div>
        </c:if>

        <c:url var="loginAction" value="/login"/>
        <form:form method="post" action="${loginAction}" modelAttribute="loginRequest">
            <div class="form-group">
                <label class="form-label" for="loginId">Login ID</label>
                <form:input path="loginId" id="loginId" cssClass="form-control" placeholder="Enter your login ID" autofocus="autofocus" autocomplete="username"/>
                <form:errors path="loginId" cssClass="field-error"/>
            </div>

            <div class="form-group">
                <label class="form-label" for="password">Password</label>
                <div class="input-wrap">
                    <form:password path="password" id="password" cssClass="form-control" placeholder="Password" autocomplete="current-password"/>
                    <button type="button" class="toggle-btn" onclick="togglePassword('password', this)" aria-label="Show password">Show</button>
                </div>
                <form:errors path="password" cssClass="field-error"/>
            </div>

            <button type="submit" class="btn btn-primary btn-block">Sign in</button>
        </form:form>

        <div class="auth-footer">
            New employee? <a href="<c:url value='/register'/>">Register a profile</a>
        </div>
    </section>
</main>

<script>
    function togglePassword(inputId, btn) {
        var input = document.getElementById(inputId);
        var show = input.type === 'password';
        input.type = show ? 'text' : 'password';
        btn.textContent = show ? 'Hide' : 'Show';
        btn.setAttribute('aria-label', show ? 'Hide password' : 'Show password');
    }
</script>
</body>
</html>
