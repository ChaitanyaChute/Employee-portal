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
        <span class="brand-icon" aria-hidden="true">
            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round">
                <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1 0-5H20"/>
                <path d="M8 7h8"/><path d="M8 11h6"/>
            </svg>
        </span>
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
            <h1 class="card-title">Employee registration</h1>
            <p class="card-subtitle">Create a staff profile and portal sign-in</p>
        </div>

        <c:url var="registerAction" value="/register"/>
        <form:form method="post" action="${registerAction}" modelAttribute="employee">
            <div class="form-grid">
                <div class="form-group">
                    <label class="form-label" for="name">Name</label>
                    <form:input path="name" id="name" cssClass="form-control" placeholder="Enter your name" autofocus="autofocus"/>
                    <form:errors path="name" cssClass="field-error"/>
                </div>

                <div class="form-group">
                    <label class="form-label" for="dob">Date of birth</label>
                    <form:input path="dob" id="dob" type="date" cssClass="form-control"/>
                    <form:errors path="dob" cssClass="field-error"/>
                </div>

                <div class="form-group">
                    <span class="form-label">Gender</span>
                    <div class="segmented-group">
                        <label class="segmented-option">
                            <form:radiobutton path="gender" value="Male"/>
                            <span class="segmented-label">Male</span>
                        </label>
                        <label class="segmented-option">
                            <form:radiobutton path="gender" value="Female"/>
                            <span class="segmented-label">Female</span>
                        </label>
                        <label class="segmented-option">
                            <form:radiobutton path="gender" value="Other"/>
                            <span class="segmented-label">Other</span>
                        </label>
                    </div>
                    <form:errors path="gender" cssClass="field-error"/>
                </div>

                <div class="form-group">
                    <label class="form-label" for="loginId">Login ID</label>
                    <form:input path="loginId" id="loginId" cssClass="form-control" placeholder="Enter your ID" autocomplete="username"/>
                    <form:errors path="loginId" cssClass="field-error"/>
                </div>

                <div class="form-group form-group-full">
                    <label class="form-label" for="address">Address</label>
                    <form:input path="address" id="address" cssClass="form-control" placeholder="Enter your address"/>
                    <form:errors path="address" cssClass="field-error"/>
                </div>

                <div class="form-group">
                    <label class="form-label" for="city">City</label>
                    <form:input path="city" id="city" cssClass="form-control" placeholder="Enter your city"/>
                    <form:errors path="city" cssClass="field-error"/>
                </div>

                <div class="form-group">
                    <label class="form-label" for="state">State</label>
                    <form:input path="state" id="state" list="state-options" cssClass="form-control" placeholder="Enter your state"/>
                    <datalist id="state-options">
                        <option value="Andhra Pradesh"/>
                        <option value="Delhi"/>
                        <option value="Gujarat"/>
                        <option value="Karnataka"/>
                        <option value="Kerala"/>
                        <option value="Maharashtra"/>
                        <option value="Rajasthan"/>
                        <option value="Tamil Nadu"/>
                        <option value="Telangana"/>
                        <option value="Uttar Pradesh"/>
                        <option value="West Bengal"/>
                    </datalist>
                    <form:errors path="state" cssClass="field-error"/>
                </div>

                <div class="form-group form-group-full">
                    <label class="form-label" for="password">Password</label>
                    <div class="input-wrap">
                        <form:password path="password" id="password" cssClass="form-control" placeholder="At least 6 characters" autocomplete="new-password"/>
                        <button type="button" class="toggle-btn" onclick="togglePassword('password', this)" aria-label="Show password">Show</button>
                    </div>
                    <form:errors path="password" cssClass="field-error"/>
                </div>
            </div>

            <div class="form-actions">
                <a class="btn btn-secondary" href="<c:url value='/login'/>">Back to sign in</a>
                <button type="submit" class="btn btn-primary">Register employee</button>
            </div>
        </form:form>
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
