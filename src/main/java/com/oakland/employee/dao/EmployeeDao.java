package com.oakland.employee.dao;

import com.oakland.employee.dto.JdbcStatus;
import com.oakland.employee.model.Employee;

import java.util.List;
import java.util.Optional;

/**
 * Data Access Object contract for {@link Employee} persistence via Hibernate and JDBC diagnostics.
 */
public interface EmployeeDao {

    Long save(Employee employee);

    Optional<Employee> findByLoginId(String loginId);

    boolean existsByLoginId(String loginId);

    List<Employee> findAllOrderByIdAsc();

    JdbcStatus fetchJdbcStatus();
}
