package com.oakland.employee.controller;

import com.oakland.employee.dto.JdbcStatus;
import com.oakland.employee.dto.LoggedInUser;
import com.oakland.employee.dto.LoginRequest;
import com.oakland.employee.model.Employee;
import com.oakland.employee.service.DuplicateLoginIdException;
import com.oakland.employee.service.EmployeeService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;
import javax.validation.Valid;
import java.util.List;
import java.util.Optional;

/**
 * Spring MVC controller handling Employee Registration, Login, Welcome Directory, and Logout.
 */
@Controller
public class EmployeeController {

    public static final String SESSION_USER_KEY = "loggedInUser";

    private final EmployeeService employeeService;

    @Autowired
    public EmployeeController(EmployeeService employeeService) {
        this.employeeService = employeeService;
    }

    @GetMapping("/")
    public String index(HttpSession session) {
        if (session.getAttribute(SESSION_USER_KEY) != null) {
            return "redirect:/welcome";
        }
        return "redirect:/login";
    }

    @GetMapping("/register")
    public String showRegistrationPage(Model model) {
        if (!model.containsAttribute("employee")) {
            model.addAttribute("employee", new Employee());
        }
        return "register";
    }

    @PostMapping("/register")
    public String handleRegistration(
            @Valid @ModelAttribute("employee") Employee employee,
            BindingResult bindingResult,
            RedirectAttributes redirectAttributes) {
        if (bindingResult.hasErrors()) {
            return "register";
        }

        try {
            employeeService.registerEmployee(employee);
        } catch (DuplicateLoginIdException ex) {
            bindingResult.rejectValue("loginId", "duplicate.loginId", ex.getMessage());
            return "register";
        }

        redirectAttributes.addFlashAttribute(
                "successMessage",
                "Employee registered successfully for " + employee.getName()
                        + ". Sign in with Login ID '" + employee.getLoginId() + "'."
        );
        return "redirect:/login";
    }

    @GetMapping("/login")
    public String showLoginPage(Model model) {
        if (!model.containsAttribute("loginRequest")) {
            model.addAttribute("loginRequest", new LoginRequest());
        }
        return "login";
    }

    @PostMapping("/login")
    public String handleLogin(
            @Valid @ModelAttribute("loginRequest") LoginRequest loginRequest,
            BindingResult bindingResult,
            HttpSession session,
            Model model) {
        if (bindingResult.hasErrors()) {
            return "login";
        }

        Optional<Employee> authenticated = employeeService.authenticate(
                loginRequest.getLoginId(),
                loginRequest.getPassword()
        );

        if (authenticated.isEmpty()) {
            model.addAttribute("errorMessage", "Invalid Login ID or Password. Please try again.");
            return "login";
        }

        Employee emp = authenticated.get();
        LoggedInUser sessionUser = new LoggedInUser(
                emp.getId(),
                emp.getName(),
                emp.getLoginId(),
                emp.getCity(),
                emp.getState()
        );
        session.setAttribute(SESSION_USER_KEY, sessionUser);
        return "redirect:/welcome";
    }

    @GetMapping("/welcome")
    public String showWelcomePage(HttpSession session, Model model) {
        LoggedInUser loggedInUser = (LoggedInUser) session.getAttribute(SESSION_USER_KEY);
        if (loggedInUser == null) {
            return "redirect:/login";
        }

        List<Employee> employees = employeeService.getAllRegisteredEmployees();
        JdbcStatus jdbcStatus = employeeService.getJdbcStatus();

        model.addAttribute("loggedInUser", loggedInUser);
        model.addAttribute("employees", employees);
        model.addAttribute("jdbcStatus", jdbcStatus);
        return "welcome";
    }

    @GetMapping("/logout")
    public String handleLogout(HttpSession session, RedirectAttributes redirectAttributes) {
        session.invalidate();
        redirectAttributes.addFlashAttribute("infoMessage", "You have been signed out.");
        return "redirect:/login";
    }
}
