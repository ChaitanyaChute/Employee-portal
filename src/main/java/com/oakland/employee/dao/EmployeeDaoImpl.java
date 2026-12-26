package com.oakland.employee.dao;

import com.oakland.employee.dto.JdbcStatus;
import com.oakland.employee.model.Employee;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.DatabaseMetaData;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;
import java.util.Optional;

/**
 * Hibernate-backed {@link EmployeeDao} implementation using Spring {@link SessionFactory}
 * alongside direct JDBC {@link DataSource} metadata verification.
 */
@Repository
public class EmployeeDaoImpl implements EmployeeDao {

    private final SessionFactory sessionFactory;
    private final DataSource dataSource;

    @Autowired
    public EmployeeDaoImpl(SessionFactory sessionFactory, DataSource dataSource) {
        this.sessionFactory = sessionFactory;
        this.dataSource = dataSource;
    }

    @Override
    public Long save(Employee employee) {
        Session session = sessionFactory.getCurrentSession();
        return (Long) session.save(employee);
    }

    @Override
    public Optional<Employee> findByLoginId(String loginId) {
        Session session = sessionFactory.getCurrentSession();
        Employee result = session.createQuery(
                        "FROM Employee e WHERE e.loginId = :loginId", Employee.class)
                .setParameter("loginId", loginId)
                .uniqueResult();
        return Optional.ofNullable(result);
    }

    @Override
    public boolean existsByLoginId(String loginId) {
        Session session = sessionFactory.getCurrentSession();
        Long count = session.createQuery(
                        "SELECT COUNT(e.id) FROM Employee e WHERE e.loginId = :loginId", Long.class)
                .setParameter("loginId", loginId)
                .uniqueResult();
        return count != null && count > 0;
    }

    @Override
    public List<Employee> findAllOrderByIdAsc() {
        Session session = sessionFactory.getCurrentSession();
        return session.createQuery(
                        "FROM Employee e ORDER BY e.id ASC", Employee.class)
                .getResultList();
    }

    @Override
    public JdbcStatus fetchJdbcStatus() {
        try (Connection connection = dataSource.getConnection();
             PreparedStatement stmt = connection.prepareStatement("SELECT COUNT(*) FROM employees");
             ResultSet rs = stmt.executeQuery()) {
            DatabaseMetaData meta = connection.getMetaData();
            long count = rs.next() ? rs.getLong(1) : 0L;
            String product = meta.getDatabaseProductName() + " " + meta.getDatabaseProductVersion();
            String schema = connection.getCatalog() != null ? connection.getCatalog() : "employee_portal_db";
            String driver = meta.getDriverName() + " " + meta.getDriverVersion();
            return new JdbcStatus(product, schema, driver, count);
        } catch (SQLException ex) {
            throw new IllegalStateException("Failed to read JDBC metadata from MySQL", ex);
        }
    }
}
