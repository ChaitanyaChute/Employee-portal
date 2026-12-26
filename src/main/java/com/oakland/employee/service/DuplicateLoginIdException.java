package com.oakland.employee.service;

/**
 * Thrown when an employee tries to register with a login ID that already exists.
 */
public class DuplicateLoginIdException extends RuntimeException {

    private static final long serialVersionUID = 1L;

    public DuplicateLoginIdException(String loginId) {
        super("Login ID '" + loginId + "' is already registered");
    }
}
