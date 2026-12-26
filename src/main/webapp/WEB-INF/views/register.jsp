<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="form" uri="http://www.springframework.org/tags/form" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>Employee Registration - Employee Portal</title>
    <link rel="stylesheet" href="<c:url value='/resources/css/style.css'/>"/>
</head>
<body>
<header class="topbar">
    <a class="brand" href="<c:url value='/login'/>">
        <span class="brand-mark">EP</span>
        <span>Employee Portal</span>
    </a>
    <nav class="topnav">
        <a class="nav-link nav-link-active" href="<c:url value='/register'/>">Register</a>
        <a class="nav-link" href="<c:url value='/login'/>">Sign in</a>
    </nav>
</header>

<main class="auth-shell">
    <section class="card card-register">
        <div class="card-header">
            <h1 class="card-title">Employee Registration</h1>
            <p class="card-subtitle">Enter employee profile and login credentials to persist in MySQL via Hibernate</p>
        </div>

        <c:url var="registerAction" value="/register"/>
        <form:form method="post" action="${registerAction}" modelAttribute="employee">
            <div class="form-grid">
                <div class="form-group">
                    <label class="form-label" for="name">Name</label>
                    <form:input path="name" id="name" cssClass="form-control" placeholder="Aarav Sharma"/>
                    <form:errors path="name" cssClass="field-error"/>
                </div>

                <div class="form-group">
                    <label class="form-label" for="dob">Date Of Birth</label>
                    <form:input path="dob" id="dob" type="date" cssClass="form-control"/>
                    <form:errors path="dob" cssClass="field-error"/>
                </div>

                <div class="form-group">
                    <span class="form-label">Gender</span>
                    <div class="radio-group">
                        <label class="radio-option">
                            <form:radiobutton path="gender" value="Male"/> Male
                        </label>
                        <label class="radio-option">
                            <form:radiobutton path="gender" value="Female"/> Female
                        </label>
                        <label class="radio-option">
                            <form:radiobutton path="gender" value="Other"/> Other
                        </label>
                    </div>
                    <form:errors path="gender" cssClass="field-error"/>
                </div>

                <div class="form-group">
                    <label class="form-label" for="loginId">Login ID</label>
                    <form:input path="loginId" id="loginId" cssClass="form-control" placeholder="aarav.sharma"/>
                    <form:errors path="loginId" cssClass="field-error"/>
                </div>

                <div class="form-group form-group-full">
                    <label class="form-label" for="address">Address</label>
                    <form:input path="address" id="address" cssClass="form-control" placeholder="42 Residency Road, Indiranagar"/>
                    <form:errors path="address" cssClass="field-error"/>
                </div>

                <div class="form-group">
                    <label class="form-label" for="city">City</label>
                    <form:input path="city" id="city" cssClass="form-control" placeholder="Bengaluru"/>
                    <form:errors path="city" cssClass="field-error"/>
                </div>

                <div class="form-group">
                    <label class="form-label" for="state">State</label>
                    <form:input path="state" id="state" cssClass="form-control" placeholder="Karnataka"/>
                    <form:errors path="state" cssClass="field-error"/>
                </div>

                <div class="form-group form-group-full">
                    <label class="form-label" for="password">Password</label>
                    <form:password path="password" id="password" cssClass="form-control" placeholder="Minimum 6 characters"/>
                    <form:errors path="password" cssClass="field-error"/>
                </div>
            </div>

            <div class="form-actions">
                <a class="btn btn-secondary" href="<c:url value='/login'/>">Back to Sign in</a>
                <button type="submit" class="btn btn-primary">Register Employee</button>
            </div>
        </form:form>
    </section>
</main>
</body>
</html>
