package com.acme.billing.persistence;

import com.acme.billing.domain.Order;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class OrderStore {
    public boolean exists(Connection connection, Order order) throws SQLException {
        try (PreparedStatement stmt = connection.prepareStatement("SELECT 1 FROM orders WHERE id = ?")) {
            stmt.setString(1, order.id());
            try (ResultSet rs = stmt.executeQuery()) {
                return rs.next();
            }
        }
    }
}
