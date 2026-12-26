package com.oakland.employee.service;

import com.oakland.employee.dao.EmployeeDao;
import com.oakland.employee.dto.JdbcStatus;
import com.oakland.employee.model.Employee;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicLong;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class EmployeeServiceImplTest {

    private EmployeeService employeeService;

    @BeforeEach
    void setUp() {
        employeeService = new EmployeeServiceImpl(new InMemoryEmployeeDao());
    }

    @Test
    void registersEmployeeHashesPasswordAndAuthenticates() {
        Employee employee = buildEmployee("  Aarav Sharma  ", " aarav.sharma ", "SecurePass1");

        Employee saved = employeeService.registerEmployee(employee);

        assertEquals(1L, saved.getId());
        assertEquals("Aarav Sharma", saved.getName());
        assertEquals("aarav.sharma", saved.getLoginId());
        assertNotEquals("SecurePass1", saved.getPassword());
        assertTrue(saved.getPassword().startsWith("pbkdf2$"));

        Optional<Employee> validAuth = employeeService.authenticate("aarav.sharma", "SecurePass1");
        assertTrue(validAuth.isPresent());
        assertEquals("Aarav Sharma", validAuth.get().getName());

        Optional<Employee> wrongPass = employeeService.authenticate("aarav.sharma", "WrongPass");
        assertTrue(wrongPass.isEmpty());
    }

    @Test
    void duplicateLoginIdThrowsException() {
        employeeService.registerEmployee(buildEmployee("Priya Nair", "priya.nair", "Pass1234"));

        Employee duplicate = buildEmployee("Priya Duplicate", "priya.nair", "Pass5678");
        assertThrows(DuplicateLoginIdException.class, () -> employeeService.registerEmployee(duplicate));
    }

    private Employee buildEmployee(String name, String loginId, String password) {
        Employee emp = new Employee();
        emp.setName(name);
        emp.setDob(LocalDate.of(1996, 8, 14));
        emp.setGender("Female");
        emp.setAddress("42 MG Road");
        emp.setCity("Bengaluru");
        emp.setState("Karnataka");
        emp.setLoginId(loginId);
        emp.setPassword(password);
        return emp;
    }

    private static class InMemoryEmployeeDao implements EmployeeDao {
        private final AtomicLong seq = new AtomicLong(0);
        private final Map<String, Employee> byLoginId = new LinkedHashMap<>();

        @Override
        public Long save(Employee employee) {
            long id = seq.incrementAndGet();
            employee.setId(id);
            byLoginId.put(employee.getLoginId(), employee);
            return id;
        }

        @Override
        public Optional<Employee> findByLoginId(String loginId) {
            return Optional.ofNullable(byLoginId.get(loginId));
        }

        @Override
        public boolean existsByLoginId(String loginId) {
            return byLoginId.containsKey(loginId);
        }

        @Override
        public List<Employee> findAllOrderByIdAsc() {
            return new ArrayList<>(byLoginId.values());
        }

        @Override
        public JdbcStatus fetchJdbcStatus() {
            return new JdbcStatus("MySQL 8.0", "employee_portal_db", "MySQL Connector/J", byLoginId.size());
        }
    }
}
