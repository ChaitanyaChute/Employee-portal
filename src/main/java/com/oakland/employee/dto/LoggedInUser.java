package com.oakland.employee.dto;

import java.io.Serializable;

/**
 * Session-scoped projection of the authenticated employee without exposing credentials.
 */
public class LoggedInUser implements Serializable {

    private static final long serialVersionUID = 1L;

    private final Long id;
    private final String name;
    private final String loginId;
    private final String city;
    private final String state;

    public LoggedInUser(Long id, String name, String loginId, String city, String state) {
        this.id = id;
        this.name = name;
        this.loginId = loginId;
        this.city = city;
        this.state = state;
    }

    public Long getId() {
        return id;
    }

    public String getName() {
        return name;
    }

    public String getLoginId() {
        return loginId;
    }

    public String getCity() {
        return city;
    }

    public String getState() {
        return state;
    }
}
