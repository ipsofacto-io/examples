package com.acme.billing.persistence;

import com.acme.billing.domain.Order;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class OrderStore {
    // Intentional violation of 0002-sql-no-string-query:
    // SQL built by string concatenation.
    public boolean exists(Connection connection, Order order) throws SQLException {
        try (Statement stmt = connection.createStatement();
             ResultSet rs = stmt.executeQuery("SELECT 1 FROM orders WHERE id = '" + order.id() + "'")) {
            return rs.next();
        }
    }
}
