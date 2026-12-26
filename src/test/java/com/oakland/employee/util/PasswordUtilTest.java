package com.oakland.employee.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class PasswordUtilTest {

    @Test
    void hashProducesSaltedPbkdf2StringAndMatchesOriginalPassword() {
        String hash1 = PasswordUtil.hash("Secret@123");
        String hash2 = PasswordUtil.hash("Secret@123");

        assertTrue(hash1.startsWith("pbkdf2$"));
        assertNotEquals(hash1, hash2, "Random salt should yield unique hashes");
        assertTrue(PasswordUtil.matches("Secret@123", hash1));
        assertTrue(PasswordUtil.matches("Secret@123", hash2));
        assertFalse(PasswordUtil.matches("WrongPassword", hash1));
        assertFalse(PasswordUtil.matches("Secret@123", "invalid-format"));
    }

    @Test
    void hashRejectsNullOrBlankPassword() {
        assertThrows(IllegalArgumentException.class, () -> PasswordUtil.hash(""));
        assertThrows(IllegalArgumentException.class, () -> PasswordUtil.hash(null));
    }
}
