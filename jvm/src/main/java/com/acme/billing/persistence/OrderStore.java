package com.acme.billing.persistence;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class OrderStore {
    public boolean exists(Connection connection, String orderId) throws SQLException {
        try (PreparedStatement stmt = connection.prepareStatement("SELECT 1 FROM orders WHERE id = ?")) {
            stmt.setString(1, orderId);
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }
        }
    }
}
