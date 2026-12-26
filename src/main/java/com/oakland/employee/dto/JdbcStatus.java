package com.oakland.employee.dto;

/**
 * Metadata retrieved directly over JDBC from the active MySQL connection.
 */
public class JdbcStatus {

    private final String databaseProduct;
    private final String schemaName;
    private final String driverName;
    private final long employeeRowCount;

    public JdbcStatus(String databaseProduct, String schemaName, String driverName, long employeeRowCount) {
        this.databaseProduct = databaseProduct;
        this.schemaName = schemaName;
        this.driverName = driverName;
        this.employeeRowCount = employeeRowCount;
    }

    public String getDatabaseProduct() {
        return databaseProduct;
    }

    public String getSchemaName() {
        return schemaName;
    }

    public String getDriverName() {
        return driverName;
    }

    public long getEmployeeRowCount() {
        return employeeRowCount;
    }
}
