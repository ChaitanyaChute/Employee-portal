package com.oakland.employee.service;

import com.oakland.employee.dao.EmployeeDao;
import com.oakland.employee.dto.JdbcStatus;
import com.oakland.employee.model.Employee;
import com.oakland.employee.util.PasswordUtil;
import org.hibernate.exception.ConstraintViolationException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

/**
 * Transactional business logic for employee onboarding, login verification, and listing.
 */
@Service
@Transactional
public class EmployeeServiceImpl implements EmployeeService {

    private final EmployeeDao employeeDao;

    @Autowired
    public EmployeeServiceImpl(EmployeeDao employeeDao) {
        this.employeeDao = employeeDao;
    }

    @Override
    public Employee registerEmployee(Employee employee) {
        normalizeEmployeeFields(employee);
        if (employeeDao.existsByLoginId(employee.getLoginId())) {
            throw new DuplicateLoginIdException(employee.getLoginId());
        }
        employee.setPassword(PasswordUtil.hash(employee.getPassword()));
        try {
            Long id = employeeDao.save(employee);
            employee.setId(id);
            return employee;
        } catch (ConstraintViolationException ex) {
            throw new DuplicateLoginIdException(employee.getLoginId());
        }
    }

    @Override
    @Transactional(readOnly = true)
    public Optional<Employee> authenticate(String loginId, String rawPassword) {
        if (loginId == null || rawPassword == null) {
            return Optional.empty();
        }
        String normalizedLoginId = loginId.trim();
        if (normalizedLoginId.isEmpty() || rawPassword.isEmpty()) {
            return Optional.empty();
        }
        return employeeDao.findByLoginId(normalizedLoginId)
                .filter(emp -> PasswordUtil.matches(rawPassword, emp.getPassword()));
    }

    @Override
    @Transactional(readOnly = true)
    public List<Employee> getAllRegisteredEmployees() {
        return employeeDao.findAllOrderByIdAsc();
    }

    @Override
    @Transactional(readOnly = true)
    public JdbcStatus getJdbcStatus() {
        return employeeDao.fetchJdbcStatus();
    }

    private void normalizeEmployeeFields(Employee employee) {
        employee.setName(trimSafe(employee.getName()));
        employee.setGender(trimSafe(employee.getGender()));
        employee.setAddress(trimSafe(employee.getAddress()));
        employee.setCity(trimSafe(employee.getCity()));
        employee.setState(trimSafe(employee.getState()));
        employee.setLoginId(trimSafe(employee.getLoginId()));
    }

    private String trimSafe(String value) {
        return value == null ? null : value.trim();
    }
}
