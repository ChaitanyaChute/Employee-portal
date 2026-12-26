package com.oakland.employee.controller;

import com.oakland.employee.dto.JdbcStatus;
import com.oakland.employee.dto.LoggedInUser;
import com.oakland.employee.model.Employee;
import com.oakland.employee.service.EmployeeService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.servlet.view.InternalResourceViewResolver;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;

class EmployeeControllerTest {

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        Employee sample = new Employee();
        sample.setId(1L);
        sample.setName("Rohan Verma");
        sample.setDob(LocalDate.of(1995, 5, 20));
        sample.setGender("Male");
        sample.setAddress("18 Park Street");
        sample.setCity("Kolkata");
        sample.setState("West Bengal");
        sample.setLoginId("rohan.v");

        EmployeeService stubService = new EmployeeService() {
            @Override
            public Employee registerEmployee(Employee employee) {
                employee.setId(2L);
                return employee;
            }

            @Override
            public Optional<Employee> authenticate(String loginId, String rawPassword) {
                if ("rohan.v".equals(loginId) && "Welcome@123".equals(rawPassword)) {
                    return Optional.of(sample);
                }
                return Optional.empty();
            }

            @Override
            public List<Employee> getAllRegisteredEmployees() {
                return List.of(sample);
            }

            @Override
            public JdbcStatus getJdbcStatus() {
                return new JdbcStatus("MySQL 8.0", "employee_portal_db", "MySQL Connector/J", 1);
            }
        };

        InternalResourceViewResolver viewResolver = new InternalResourceViewResolver();
        viewResolver.setPrefix("/WEB-INF/views/");
        viewResolver.setSuffix(".jsp");

        mockMvc = MockMvcBuilders.standaloneSetup(new EmployeeController(stubService))
                .setViewResolvers(viewResolver)
                .build();
    }

    @Test
    void welcomeRedirectsToLoginWithoutActiveSession() throws Exception {
        MvcResult result = mockMvc.perform(get("/welcome")).andReturn();
        assertEquals(302, result.getResponse().getStatus());
        assertEquals("/login", result.getResponse().getRedirectedUrl());
    }

    @Test
    void validLoginStoresSessionAndRendersWelcomeWithEmployees() throws Exception {
        MvcResult loginResult = mockMvc.perform(post("/login")
                        .param("loginId", "rohan.v")
                        .param("password", "Welcome@123"))
                .andReturn();

        assertEquals(302, loginResult.getResponse().getStatus());
        assertEquals("/welcome", loginResult.getResponse().getRedirectedUrl());

        MockHttpSession session = (MockHttpSession) loginResult.getRequest().getSession(false);
        assertNotNull(session);
        LoggedInUser user = (LoggedInUser) session.getAttribute(EmployeeController.SESSION_USER_KEY);
        assertNotNull(user);
        assertEquals("Rohan Verma", user.getName());

        MvcResult welcomeResult = mockMvc.perform(get("/welcome").session(session)).andReturn();
        assertEquals(200, welcomeResult.getResponse().getStatus());
        assertNotNull(welcomeResult.getModelAndView());
        assertEquals("welcome", welcomeResult.getModelAndView().getViewName());
        assertNotNull(welcomeResult.getModelAndView().getModel().get("loggedInUser"));
        assertNotNull(welcomeResult.getModelAndView().getModel().get("employees"));
        assertNotNull(welcomeResult.getModelAndView().getModel().get("jdbcStatus"));
    }
}
