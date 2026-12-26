<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Employee Login - Employee Portal</title>
    <link rel="stylesheet" href="<c:url value='/resources/css/style.css'/>"/>
</head>
<body>
<header class="topbar">
    <a class="brand" href="<c:url value='/login'/>">
        <span class="brand-mark">EP</span>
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
            <h1 class="card-title">Employee Sign in</h1>
            <p class="card-subtitle">Authenticate with your registered Login ID and Password</p>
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
                <form:input path="loginId" id="loginId" cssClass="form-control" placeholder="Enter your Login ID"/>
                <form:errors path="loginId" cssClass="field-error"/>
            </div>

            <div class="form-group">
                <label class="form-label" for="password">Password</label>
                <form:password path="password" id="password" cssClass="form-control" placeholder="Enter your password"/>
                <form:errors path="password" cssClass="field-error"/>
            </div>

            <button type="submit" class="btn btn-primary btn-block">Sign in</button>
        </form:form>

        <div class="auth-footer">
            New employee? <a href="<c:url value='/register'/>">Create an account</a>
        </div>
    </section>
</main>
</body>
</html>
