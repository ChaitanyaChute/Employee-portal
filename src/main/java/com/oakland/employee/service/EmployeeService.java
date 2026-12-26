package com.oakland.employee.service;

import com.oakland.employee.dto.JdbcStatus;
import com.oakland.employee.model.Employee;

import java.util.List;
import java.util.Optional;

/**
 * Service contract for employee registration, authentication, and directory retrieval.
 */
public interface EmployeeService {

    Employee registerEmployee(Employee employee);

    Optional<Employee> authenticate(String loginId, String rawPassword);

    List<Employee> getAllRegisteredEmployees();

    JdbcStatus getJdbcStatus();
}
